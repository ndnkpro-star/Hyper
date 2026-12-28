# visuel_arc.gd
# Dessine au sol, en transparence, la zone touchée par une attaque
# (une part de « camembert » devant le personnage).
# Sert au joueur (voir où frappe son coup) et aux ennemis (prévenir
# de leur attaque pour qu'on puisse l'esquiver). Pour une attaque qui fait
# avancer (une charge), on peut aussi dessiner le couloir parcouru.
# Étape 209 : la zone peut être agrandie (« echelle », Surcharge du joueur) et s'illuminer
# de petits éclairs (electrifier()).
class_name VisuelArc
extends MeshInstance3D

# Les petits éclairs : un toutes les INTERVALLE_PETITS_ECLAIRS secondes, et quelques-uns d'un
# coup quand la zone apparaît ; leur longueur (en mètres, au hasard entre x et y).
const INTERVALLE_PETITS_ECLAIRS: float = 0.04
const PETITS_ECLAIRS_AU_DEBUT: int = 4
const LONGUEUR_PETIT_ECLAIR := Vector2(0.4, 1.0)

var materiau := MateriauZone.new()
# La forme montrée : portée, angle, couloir, largeur du rectangle, rayon autour.
var forme_montree: Array = []
# La couleur des petits éclairs (transparente : pas d'éclairs).
var couleur_eclairs := Color.TRANSPARENT
var attente_petit_eclair: float = 0.0
# Vrai tant que la zone est montrée avec ses éclairs (pour la salve du début).
var eclairs_en_cours: bool = false
# La zone montrée (pour placer les éclairs dedans) : portée, angle, largeur (rectangle).
var portee_montree: float = 0.0
var angle_montre: float = 0.0
var largeur_montree: float = 0.0


func _ready() -> void:
	material_override = materiau
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false
	# Pas d'éclairs au départ : _process() ne sert à rien.
	set_process(false)


# Affiche la zone de « attaque », avec une opacité de 0 (invisible) à 1 (opaque).
# avec_couloir : ajoute le couloir que l'attaque va parcourir (charge) ou tirer (projectile).
# echelle : la zone est agrandie d'autant (2 pendant la Surcharge du joueur) ; la forme n'est
# pas refaite, le nœud est simplement « étiré » à plat (scale sur X et Z).
# avancement : où en est le front de lumière (0 à 1 : quand il touche le bord, le coup part) ;
# -1 : pas de front.
func montrer(
	attaque: Attaque, opacite: float, avec_couloir: bool = false, echelle: float = 1.0,
	avancement: float = -1.0
) -> void:
	var couloir := attaque.longueur_couloir() if avec_couloir else 0.0
	# La forme ne change que si l'attaque change (la matière la dessine elle-même sur une plaque).
	var cle := [
		attaque.portee, attaque.angle, couloir, attaque.largeur_rectangle, attaque.rayon_autour
	]
	if cle != forme_montree:
		forme_montree = cle
		if attaque.largeur_rectangle > 0.0:
			materiau.rectangle(attaque.largeur_rectangle, attaque.portee, attaque.rayon_autour)
		else:
			materiau.part(attaque.portee, attaque.angle, couloir)
		mesh = materiau.plaque()
	materiau.avancement = avancement
	scale = Vector3(echelle, 1.0, echelle)
	portee_montree = attaque.portee
	angle_montre = attaque.angle
	largeur_montree = attaque.largeur_rectangle
	var couleur := attaque.couleur_affichee()
	couleur.a = opacite
	if couleur_eclairs.a > 0.0:
		# Électrifiée : la zone prend la couleur des éclairs, éclaircie, et clignote un peu
		# (une opacité un peu différente à chaque image).
		couleur = couleur.lerp(couleur_eclairs.lerp(Color.WHITE, 0.35), 0.7)
		couleur.a = minf(opacite * randf_range(1.2, 1.8), 0.85)
	materiau.albedo_color = couleur
	visible = true


func cacher() -> void:
	visible = false


# La zone s'illumine de petits éclairs de cette couleur chaque fois qu'elle est montrée
# (Surcharge). Color.TRANSPARENT (ou une couleur d'opacité 0) : plus d'éclairs.
# À appeler AVANT montrer().
func electrifier(couleur: Color) -> void:
	couleur_eclairs = couleur
	# Plus d'éclairs : la prochaine fois, la salve du début repartira.
	if couleur.a <= 0.0:
		eclairs_en_cours = false
	set_process(couleur.a > 0.0)


# Les petits éclairs : une salve quand la zone apparaît, puis un à intervalles réguliers
# tant qu'elle est visible.
func _process(delta: float) -> void:
	if not visible or couleur_eclairs.a <= 0.0:
		eclairs_en_cours = false
		return
	if not eclairs_en_cours:
		eclairs_en_cours = true
		attente_petit_eclair = INTERVALLE_PETITS_ECLAIRS
		for i in PETITS_ECLAIRS_AU_DEBUT:
			_petit_eclair()
	attente_petit_eclair -= delta
	while attente_petit_eclair <= 0.0:
		attente_petit_eclair += INTERVALLE_PETITS_ECLAIRS
		_petit_eclair()


# Un petit éclair qui part d'un point au hasard de la zone, au ras du sol, et file un peu plus
# loin (en montant un peu). Ajouté à la scène (pas à la zone : il ne doit pas disparaître
# avec elle quand elle se cache).
func _petit_eclair() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var point := Vector3.ZERO
	if largeur_montree > 0.0:
		point = Vector3(
			randf_range(-largeur_montree, largeur_montree) / 2.0, 0.0, -randf() * portee_montree
		)
	else:
		# Un angle au hasard dans l'arc ; la racine carrée répartit les points sur toute la
		# surface (sinon ils seraient serrés près du centre).
		var demi_angle := deg_to_rad(angle_montre) / 2.0
		var angle := randf_range(-demi_angle, demi_angle)
		point = Vector3(-sin(angle), 0.0, -cos(angle)) * portee_montree * sqrt(randf())
	# to_global() tient compte de la position, de l'orientation et de l'échelle de la zone.
	var depart := to_global(point) + Vector3(0.0, 0.05, 0.0)
	var direction := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	var longueur := randf_range(LONGUEUR_PETIT_ECLAIR.x, LONGUEUR_PETIT_ECLAIR.y)
	var arrivee := depart + direction * longueur + Vector3(0.0, randf_range(0.05, 0.4), 0.0)
	TraitLumineux.petit_eclair(scene, depart, arrivee, couleur_eclairs)

