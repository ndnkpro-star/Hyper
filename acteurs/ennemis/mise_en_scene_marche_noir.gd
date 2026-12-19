# mise_en_scene_marche_noir.gd
# La MISE EN SCÈNE du duel contre le Marché noir (étapes 409 et suivantes, demande du 19/12/2026 :
# « rendre le combat plus théâtral et magistral »). Ce nœud est un enfant du boss
# (MarcheNoirBoss l'ajoute dans son _ready) : il ne change rien aux règles du combat, il ne fait
# que ce qu'on voit.
# - L'ENTRÉE EN SCÈNE (presenter) : tout se fige (le héros ne bouge plus, le boss attend), la
#   caméra s'approche de lui, la salle s'assombrit, ses yeux s'allument en violet, et un grand
#   titre traverse l'écran : « LE MARCHÉ NOIR — Tout a un prix ». Puis le combat commence.
# - Ses YEUX VIOLETS restent allumés pendant tout le combat (accrochés à l'os de sa tête).
class_name MiseEnSceneMarcheNoir
extends Node3D

const COULEUR := Color(0.75, 0.45, 1.0)
const COULEUR_YEUX := Color(0.88, 0.6, 1.0)
const TITRE: String = "LE MARCHÉ NOIR"
const SOUS_TITRE: String = "Tout a un prix"
## L'entrée en scène dure ce temps (s) en tout.
const DUREE_PRESENTATION: float = 2.6
## Pendant l'entrée en scène, la caméra est deux fois plus près, et la salle à 30 % de sa lumière.
const ZOOM_PRESENTATION: float = 0.5
const LUMIERE_PRESENTATION: float = 0.3
## Les yeux, dans le repère de l'os de la tête du modèle (voleur à capuche) : écartés, à la
## hauteur du visage, juste devant lui (sous la capuche).
const PLACE_OEIL := Vector3(0.13, 0.38, 0.47)
const TAILLE_OEIL: float = 0.07
const TAILLE_HALO: float = 0.42

# Les formes et les matériaux des yeux, partagés.
static var _forme_oeil: SphereMesh = null
static var _forme_halo: QuadMesh = null
static var _materiau_oeil: StandardMaterial3D = null
static var _materiau_halo: StandardMaterial3D = null

## Le boss mis en scène (le parent de ce nœud).
var boss: MarcheNoirBoss = null
var en_presentation: bool = false
var joueur_fige: Joueur = null
var point_camera := Node3D.new()
var yeux: Node3D = null


func _ready() -> void:
	boss = get_parent() as MarcheNoirBoss
	point_camera.position = Vector3.UP * 1.1
	add_child(point_camera)


func _exit_tree() -> void:
	# Le boss disparaît en pleine entrée en scène (on quitte la partie...) : tout revient.
	if en_presentation:
		_finir_la_presentation(0.0)


# --- L'entrée en scène ----------------------------------------------------------------------

func presenter() -> void:
	if boss == null or not is_inside_tree():
		return
	en_presentation = true
	boss.en_presentation = true
	# Le héros se fige (comme tout son nœud : son modèle, ses sorts...).
	joueur_fige = get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Joueur
	if joueur_fige != null:
		joueur_fige.process_mode = Node.PROCESS_MODE_DISABLED
	CameraSuiveuse.suivre_un_point(self, point_camera)
	CameraSuiveuse.zoomer(self, ZOOM_PRESENTATION, 0.7)
	ObscuriteSalle.assombrir(self, LUMIERE_PRESENTATION, 0.6)
	# La suite, au temps réel (le ralenti du jeu ne la ralentit pas).
	var suite := create_tween().set_ignore_time_scale(true)
	suite.tween_interval(0.35)
	suite.tween_callback(allumer_les_yeux)
	suite.tween_interval(0.3)
	suite.tween_callback(func() -> void:
		TexteEcran.titre(self, TITRE, SOUS_TITRE, COULEUR, DUREE_PRESENTATION - 1.6))
	suite.tween_interval(DUREE_PRESENTATION - 0.65)
	suite.tween_callback(_finir_la_presentation.bind(0.6))


# Le combat commence : le héros reprend vie, la caméra revient sur lui, la lumière revient.
func _finir_la_presentation(duree: float) -> void:
	if not en_presentation:
		return
	en_presentation = false
	if is_instance_valid(boss):
		boss.en_presentation = false
	if is_instance_valid(joueur_fige):
		joueur_fige.process_mode = Node.PROCESS_MODE_INHERIT
	joueur_fige = null
	if not is_inside_tree():
		return
	CameraSuiveuse.suivre_un_point(self, null)
	CameraSuiveuse.zoomer(self, 1.0, duree)
	ObscuriteSalle.eclaircir(self, duree * 1.3)


# --- Les yeux violets -----------------------------------------------------------------------

# Deux petites boules violettes avec leur halo, accrochées à l'os de la tête : elles suivent
# tous ses mouvements. Sans modèle 3D (capsule), rien.
func allumer_les_yeux() -> void:
	if yeux != null or boss == null or boss.modele_anime == null:
		return
	var instance := boss.modele_anime.instance_modele
	if instance == null:
		return
	var squelettes := instance.find_children("*", "Skeleton3D", true, false)
	if squelettes.is_empty():
		return
	var squelette := squelettes[0] as Skeleton3D
	var nom_os := boss.modele.os_tete if boss.modele != null else "head"
	if squelette.find_bone(nom_os) < 0:
		return
	_preparer_les_formes()
	var attache := BoneAttachment3D.new()
	attache.bone_name = nom_os
	squelette.add_child(attache)
	yeux = Node3D.new()
	attache.add_child(yeux)
	for cote: float in [-1.0, 1.0]:
		var oeil := MeshInstance3D.new()
		oeil.mesh = _forme_oeil
		oeil.material_override = _materiau_oeil
		oeil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		oeil.position = Vector3(PLACE_OEIL.x * cote, PLACE_OEIL.y, PLACE_OEIL.z)
		yeux.add_child(oeil)
		var halo := MeshInstance3D.new()
		halo.mesh = _forme_halo
		halo.material_override = _materiau_halo
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo.position = oeil.position + Vector3(0.0, 0.0, 0.03)
		yeux.add_child(halo)
	# Ils s'allument d'un coup (ils grossissent un peu trop, puis reviennent).
	yeux.scale = Vector3.ONE * 0.05
	create_tween().set_ignore_time_scale(true).tween_property(yeux, "scale", Vector3.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func _preparer_les_formes() -> void:
	if _forme_oeil != null:
		return
	_forme_oeil = SphereMesh.new()
	_forme_oeil.radius = TAILLE_OEIL / 2.0
	_forme_oeil.height = TAILLE_OEIL
	_forme_oeil.radial_segments = 8
	_forme_oeil.rings = 4
	_materiau_oeil = StandardMaterial3D.new()
	_materiau_oeil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiau_oeil.albedo_color = COULEUR_YEUX.lightened(0.3)
	GardeMateriaux.garder(_materiau_oeil)
	_forme_halo = QuadMesh.new()
	_forme_halo.size = Vector2.ONE * TAILLE_HALO
	_materiau_halo = MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(),
		Color(COULEUR_YEUX, 0.9), true, true)
	GardeMateriaux.garder(_materiau_halo)
