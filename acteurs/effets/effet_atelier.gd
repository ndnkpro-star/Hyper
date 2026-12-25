# effet_atelier.gd
# Un effet visuel d'un instant fait dans l'atelier 3D (étape 434) : l'impact de la Boule de feu,
# la gerbe du Torrent, l'éclair de la Surcharge... C'est un EffetPonctuel : il compte dans
# EffetPonctuel.NOMBRE_MAX, disparaît seul, et la coop le recrée chez les coéquipiers
# (Reseau._effet_allie). Sa scène (acteurs/effets/sorts/*.tscn) peut garder en plus l'éclair, la
# lueur et les enfants d'un EffetPonctuel (ex. la BouleExplosion de l'impact de feu).
# - Le fichier de l'atelier est posé par un ModeleEffet ; SEUL lui grandit avec la taille de l'effet
#   (les enfants de la scène suivent eux-mêmes EffetPonctuel.taille).
# - « objets_fixes » : ce qui reste après l'animation (une trace au sol), puis fond.
# - Effets étirés (fils, traits, sillons : longs de 1 m le long de +Z dans le fichier) :
#   etirer(depart, arrivee), juste après poser().
# - Fichier absent : seul le reste de la scène se voit (le jeu ne plante pas).
class_name EffetAtelier
extends EffetPonctuel

## Hauteur des traces au sol (m) : juste au-dessus, pour ne pas clignoter avec lui.
const HAUTEUR_TRACE: float = 0.02

@export_group("Fichier de l'atelier")
## Le fichier .glb (chemin TEXTE, chargé pendant le jeu : rien n'est montré s'il manque).
@export_file("*.glb") var fichier: String = ""
## Le nom de l'animation à jouer.
@export var animation: String = ""
## Sa durée voulue (s) : 0 = sa durée dans le fichier.
@export var duree_animation: float = 0.0
## Force de la lueur des formes (× celle du fichier).
@export var force_lueur: float = 1.0
## Les objets du fichier qui restent après l'animation (traces au sol) : ils fondent ensuite.
@export var objets_fixes: PackedStringArray = []
## Une trace reste entière ce temps (s, depuis le début), puis fond en « duree_fonte » s.
@export var attente_fonte: float = 0.6
@export var duree_fonte: float = 2.4
## Leur hauteur (m) au-dessus du sol. (Les dalles des Ruines dépassent de 5 cm.)
@export var hauteur_trace: float = HAUTEUR_TRACE

var modele: ModeleEffet = null


# Pose l'effet de cette scène dans « parent » (la salle) au point « lieu » (dans le monde) :
# comme EffetPonctuel.creer(), avec en plus la durée voulue de l'animation (0 = celle de la scène).
static func poser(
	scene: PackedScene, parent: Node, lieu: Vector3, nouvelle_taille: float = -1.0,
	duree_voulue: float = 0.0
) -> EffetAtelier:
	if scene == null or parent == null or not parent.is_inside_tree():
		return null
	if nombre_actifs >= NOMBRE_MAX:
		return null
	var noeud := scene.instantiate()
	var effet := noeud as EffetAtelier
	if effet == null:
		noeud.free()
		return null
	effet.taille = nouvelle_taille
	if duree_voulue > 0.0:
		effet.duree_animation = duree_voulue
	effet.top_level = true
	effet.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	effet.position = lieu
	parent.add_child(effet)
	return effet


func _ready() -> void:
	var taille_voulue := taille if taille > 0.0 else taille_reference
	modele = ModeleEffet.creer(self, fichier, force_lueur)
	if modele != null:
		modele.scale = Vector3.ONE * taille_voulue / maxf(taille_reference, 0.01)
		duree = maxf(duree, modele.jouer(animation, duree_animation) + 0.05)
		if not objets_fixes.is_empty():
			modele.faire_fondre(objets_fixes, attente_fonte, duree_fonte)
			duree = maxf(duree, attente_fonte + duree_fonte + 0.05)
			_poser_les_traces_au_sol()
	super._ready()


# Une boule qui éclate en l'air (à hauteur de main) laisse quand même sa trace SUR le sol, pas
# à l'endroit où elle a éclaté (étape 459 : la tache noire flottait à un mètre de haut).
func _poser_les_traces_au_sol() -> void:
	for nom in objets_fixes:
		var trace := modele.find_child(nom, true, false) as Node3D
		if trace != null and trace.global_position.y > hauteur_trace:
			trace.global_position.y = hauteur_trace


# Étire l'effet de « depart » à « arrivee » (son +Z vers l'arrivée, longueur = la distance ;
# la largeur et la hauteur ne changent pas).
func etirer(depart: Vector3, arrivee: Vector3) -> void:
	var trajet := arrivee - depart
	var longueur := trajet.length()
	global_position = depart
	if longueur < 0.05:
		visible = false
		return
	var haut := Vector3.UP if absf(trajet.y) < 0.98 * longueur else Vector3.FORWARD
	var base := Basis.looking_at(trajet, haut, true)
	base.z *= longueur
	basis = base


# Pas de trace au sol cette fois (ex. un jet continu : une seule flaque à la fois).
func sans_traces() -> void:
	if modele != null:
		modele.cacher(objets_fixes)
