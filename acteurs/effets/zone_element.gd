# zone_element.gd
# Une zone au sol qui pose un élément sur les ennemis qui s'y trouvent
# (ex. la traînée de feu des Bottes de braise), puis disparaît.
# Étape 597 : une zone de FEU montre un vrai feu, fait dans l'atelier 3D (« modele_feu ») : il
# naît, brûle, puis s'éteint pendant sa dernière demi-seconde.
# Étape 615 : TOUTE zone de feu a un vrai feu, à sa forme : celle qui n'est pas un petit rond (une
# traînée, un très grand rond), et les feux en trop (voir FEUX_MAX), ont celui de FeuAuSol, dessiné
# par le jeu pour remplir exactement la zone. Les autres éléments gardent le disque de couleur.
class_name ZoneElement
extends Area3D

# Toutes les zones sont dans ce groupe (pour savoir si le joueur se tient dans une zone de feu).
const GROUPE: StringName = &"zones_element"
## Au plus tant de feux de l'atelier à la fois (au-delà, celui de FeuAuSol, bien plus léger).
const FEUX_MAX: int = 26
## Le temps (s) que met une zone à s'éteindre.
const DUREE_FIN: float = 0.5

# Vrai pendant qu'une zone pose son élément (étape 255) : la Sangsue ne soigne pas ces malus-là
# (posés par un effet au sol, pas par un coup).
static var pose_en_cours: bool = false
# Combien de feux de l'atelier brûlent en ce moment.
static var _feux: int = 0

## Durée de vie de la zone, en secondes.
@export var duree: float = 2.0
## Temps (s) entre deux applications de l'élément sur les ennemis présents.
## (Ex. la zone du Tourbillon de feu : 2 s, pour une brûlure qui monte 4 fois moins vite.)
@export var intervalle: float = 0.5
## Temps (s) entre deux « le joueur est dans la zone » (objets : l'Écaille de dragon soigne).
@export var intervalle_joueur: float = 0.5
## Le feu de l'atelier 3D, si l'élément est le Feu (vide : celui de FeuAuSol, à la forme de la
## zone), et le rayon (m) pour lequel il est dessiné.
@export_file("*.glb") var modele_feu: String = ""
@export var rayon_du_feu: float = 0.8

# Réglés par celui qui crée la zone, avant de l'ajouter.
var element: Element
var source: Node3D

var temps_restant: float = 0.0
var temps_avant_effet: float = 0.0
var temps_avant_joueur: float = 0.0
var materiau := StandardMaterial3D.new()
# Les feux de l'atelier de cette zone, et s'ils sont en train de s'éteindre.
var feux: Array[ModeleEffet] = []
var feu_au_sol: FeuAuSol = null
var s_eteint: bool = false

@onready var forme: MeshInstance3D = $Forme
@onready var collision: CollisionShape3D = $Collision


func _ready() -> void:
	add_to_group(GROUPE)
	collision_mask |= Projectile.COUCHE_DES_MAINS
	temps_restant = duree
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var couleur := element.couleur if element != null else Color.WHITE
	materiau.albedo_color = Color(couleur, 0.45)
	forme.material_override = materiau
	if element != null and _est_du_feu(element):
		_poser_les_feux()


func _exit_tree() -> void:
	_feux -= feux.size()
	feux.clear()


static func _est_du_feu(quoi: Element) -> bool:
	return quoi.resource_path.get_file() == "feu.tres"


# Le feu de cette zone, à la place du disque.
func _poser_les_feux() -> void:
	forme.visible = false
	if not modele_feu.is_empty() and _poser_un_feu(Vector3.ZERO, rayon()):
		return
	feu_au_sol = FeuAuSol.new()
	_donner_la_forme(feu_au_sol)
	add_child(feu_au_sol)


# La forme du feu : exactement celle de la zone (ici un rond ; une traînée : des rectangles).
func _donner_la_forme(feu: FeuAuSol) -> void:
	feu.ajouter_un_rond(Vector2.ZERO, rayon())


# Un feu de l'atelier, à cet endroit de la zone, de ce rayon (m). Faux : il y en a déjà trop.
func _poser_un_feu(place: Vector3, grand: float) -> bool:
	if _feux >= FEUX_MAX:
		return false
	var feu := ModeleEffet.creer(self, modele_feu)
	if feu == null:
		return false
	_feux += 1
	feux.append(feu)
	feu.position = place
	# Tourné au hasard : deux feux côte à côte ne se ressemblent pas.
	feu.rotation.y = randf() * TAU
	feu.scale = Vector3.ONE * grand / maxf(rayon_du_feu, 0.1)
	feu.enchainer("Naissance", "Brule")
	return true


func _physics_process(delta: float) -> void:
	temps_restant -= delta
	temps_avant_effet -= delta
	temps_avant_joueur -= delta
	# Deux comptes à rebours séparés : l'élément posé sur les ennemis, et le joueur prévenu.
	if temps_avant_effet <= 0.0:
		temps_avant_effet = intervalle
		_appliquer_aux_ennemis()
	if temps_avant_joueur <= 0.0:
		temps_avant_joueur = intervalle_joueur
		_prevenir_le_joueur()
	# La zone pâlit pendant sa dernière demi-seconde.
	materiau.albedo_color.a = 0.45 * clampf(temps_restant / DUREE_FIN, 0.0, 1.0)
	if temps_restant <= DUREE_FIN and not s_eteint:
		s_eteint = true
		for feu in feux:
			feu.jouer("Fin", DUREE_FIN)
		if feu_au_sol != null:
			feu_au_sol.s_eteindre(DUREE_FIN)
	if temps_restant <= 0.0:
		queue_free()


# Le rayon de la zone (celui de sa forme de collision, un cylindre).
func rayon() -> float:
	var cylindre := collision.shape as CylinderShape3D
	return cylindre.radius if cylindre != null else 0.8


# Ce point est-il dans la zone ? (vu de dessus : on ignore la hauteur)
func contient(point: Vector3) -> bool:
	var ecart := point - global_position
	ecart.y = 0.0
	return ecart.length() <= rayon()


# Le joueur se tient-il dans une zone de cet élément (ex. une zone de feu) ?
static func joueur_dans_zone(joueur: Node3D, element_voulu: Element) -> bool:
	for noeud in joueur.get_tree().get_nodes_in_group(GROUPE):
		var zone := noeud as ZoneElement
		if zone != null and zone.element == element_voulu and zone.contient(joueur.global_position):
			return true
	return false


# Le joueur est dans la zone : ses objets peuvent réagir (ex. l'Écaille de dragon soigne).
func _prevenir_le_joueur() -> void:
	var joueur := get_tree().get_first_node_in_group(&"joueur") as Joueur
	if joueur != null and contient(joueur.global_position):
		Objet.notifier_joueur_dans_zone(joueur, element)
		# Exploits : le temps passé dans une zone de cet élément (ex. « temps_zone_feu »).
		Exploits.ajouter(Exploits.cle("temps_zone_", element), intervalle_joueur)


func _appliquer_aux_ennemis() -> void:
	if element == null:
		return
	var lanceur: Node3D = source if is_instance_valid(source) else null
	pose_en_cours = true
	for corps in get_overlapping_bodies():
		if corps is Ennemi:
			(corps as Ennemi).appliquer_element(element, lanceur)
	pose_en_cours = false
