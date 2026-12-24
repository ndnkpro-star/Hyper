# colere_boss.gd
# La CINÉMATIQUE DE COLÈRE d'un boss (étape 442, demande du 22/12/2026) : quand il passe en phase
# « énervé » (la moitié de ses points de vie), une petite scène de théâtre, comme à son entrée
# (EntreeBoss) :
# 1. LA TENSION (≈ 1,2 s) : la caméra plonge sur lui, la salle s'assombrit, il tremble de rage,
#    des braises de sa couleur montent autour de lui, et le bord de l'écran bat comme un cœur ;
# 2. LE RUGISSEMENT (≈ 1,9 s) : un flash, deux ondes au sol, l'écran tremble, il lève les bras, il
#    se met à briller, et un grand titre traverse l'écran : son nom et Boss.phrase_colere ;
# 3. LE RETOUR (≈ 0,5 s) : la caméra revient sur le héros, la lumière revient.
# TOUT LE JEU EST EN PAUSE pendant la scène (get_tree().paused) : ni les ennemis, ni les tirs, ni
# les zones, ni les malus, ni les recharges n'avancent ; personne ne peut frapper ni être blessé.
# Seuls bougent les nœuds réglés sur PROCESS_MODE_ALWAYS (cette scène, la caméra, le modèle du
# boss, le titre). Quand le jeu repart, le héros ne peut pas être touché pendant PROTECTION s.
# Pour qui : les boss de monde (salle du boss) et ceux de la salle d'essai. Pas en coop (le
# serveur fait vivre les boss, et chacun verrait la scène à un moment différent) : il reste
# l'annonce simple, comme pour les mini-boss.
class_name ColereBoss
extends Node3D

enum Etape { ATTENTE, TENSION, RUGISSEMENT, RETOUR, FINIE }

## Durée (s, temps réel) de chaque moment.
const DUREE_TENSION: float = 1.2
const DUREE_RUGISSEMENT: float = 1.9
const DUREE_RETOUR: float = 0.5
## Le boss est parfois intouchable (sous la lave, en nuée...) : on attend qu'il réapparaisse, ce
## temps-là au plus (s).
const ATTENTE_MAX: float = 4.0
## Le héros ne peut pas être touché pendant ce temps (s) quand le jeu repart.
const PROTECTION: float = 1.0
## La caméra : presque deux fois plus près, et la salle à 30 % de sa lumière.
const ZOOM: float = 0.5
const LUMIERE: float = 0.3
const HAUTEUR_CAMERA: float = 1.2
## Le tremblement de rage du boss (m, au plus fort), et les battements du bord de l'écran.
const TREMBLEMENT: float = 0.09
const BATTEMENTS: int = 3
## Les ondes au sol : leur taille (m), leur durée (s) et l'écart entre les deux (s).
const TAILLE_ONDE: float = 11.0
const DUREE_ONDE: float = 0.7
const ECART_ONDES: float = 0.18
## Au-dessus du HUD, sous le grand titre (TexteEcran : 5).
const COUCHE: int = 4
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

## Vrai pendant toute la scène (le jeu est figé, mais le corps d'un boss fait en code bouge encore).
static var en_cours: bool = false

var boss: Boss = null
var etape: Etape = Etape.ATTENTE
var temps: float = 0.0
var joueur: Joueur = null
var couleur: Color = Color.RED
var point_camera := Node3D.new()
var ecran := CanvasLayer.new()
var flash := ColorRect.new()
var bord := TextureRect.new()
var braises: CPUParticles3D = null
# Le dessin du boss (son modèle, sinon son corps) et le décalage posé par le tremblement.
var dessin: Node3D = null
var decalage: Vector3 = Vector3.ZERO
# La caméra, et ses réglages d'avant (rendus à la fin).
var camera: CameraSuiveuse = null
var mode_camera: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var zoom_avant: float = 1.0
var point_avant: Node3D = null
var assombrie: bool = false


## Le boss s'énerve : a-t-il droit à sa cinématique ? Vrai : elle va se jouer (dès que possible),
## et c'est elle qui le fera briller. Faux : Boss._s_enerver() montre l'annonce simple.
static func preparer(le_boss: Boss) -> bool:
	if le_boss.phrase_colere.is_empty() or le_boss.miroir or Reseau.en_coop():
		return false
	if le_boss.is_in_group(&"invocations"):
		return false
	if not (le_boss.fin_de_salle_a_sa_mort or le_boss.is_in_group(BarreBoss.GROUPE)):
		return false
	var colere := ColereBoss.new()
	colere.boss = le_boss
	le_boss.add_child(colere)
	return true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	couleur = boss.couleur_de_colere()
	point_camera.position = Vector3.UP * HAUTEUR_CAMERA * boss.recul_camera
	add_child(point_camera)


func _exit_tree() -> void:
	# Le boss disparaît en pleine scène (on quitte la partie...) : tout est rendu.
	_liberer()


func _process(delta: float) -> void:
	temps += delta
	match etape:
		Etape.ATTENTE:
			_attendre()
		Etape.TENSION:
			_trembler(clampf(temps / DUREE_TENSION, 0.0, 1.0))


# On commence dès que le jeu tourne (un menu ouvert au même instant ? on attend) et que le boss
# est visible. S'il est vaincu entre-temps, ou le héros : pas de scène.
func _attendre() -> void:
	joueur = get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Joueur
	if boss.etat == Ennemi.Etat.MORT or joueur == null or joueur.est_mort:
		etape = Etape.FINIE
		queue_free()
		return
	if get_tree().paused or (not boss.peut_etre_touche() and temps < ATTENTE_MAX):
		return
	_commencer()


# --- 1. La tension ---------------------------------------------------------------------------

func _commencer() -> void:
	etape = Etape.TENSION
	en_cours = true
	temps = 0.0
	get_tree().paused = true
	_prendre_la_camera()
	if not ObscuriteSalle.est_assombrie(self):
		assombrie = true
		ObscuriteSalle.assombrir(self, LUMIERE, 0.5)
	# (Étourdi, il était couché : il se relève d'un coup.)
	ProjectionEnnemi.arreter(boss)
	dessin = boss.modele_anime if boss.modele_anime != null else boss.corps
	_creer_l_ecran()
	_allumer_les_braises()
	# La suite, au temps réel (un ralenti du jeu ne la ralentit pas).
	var suite := create_tween().set_ignore_time_scale(true)
	for i in BATTEMENTS:
		suite.tween_callback(_battre.bind(float(i + 1) / BATTEMENTS))
		suite.tween_interval(DUREE_TENSION / BATTEMENTS)
	suite.tween_callback(_rugir)
	suite.tween_interval(DUREE_RUGISSEMENT)
	suite.tween_callback(_revenir)
	suite.tween_interval(DUREE_RETOUR)
	suite.tween_callback(_finir)


func _prendre_la_camera() -> void:
	camera = get_viewport().get_camera_3d() as CameraSuiveuse
	if camera == null:
		return
	mode_camera = camera.process_mode
	# Le zoom où elle allait, pas celui de cet instant : elle revient peut-être d'un autre effet.
	zoom_avant = camera.zoom_voulu
	point_avant = camera.point_suivi
	camera.process_mode = Node.PROCESS_MODE_ALWAYS
	camera.point_suivi = point_camera
	CameraSuiveuse.zoomer(self, ZOOM * boss.recul_camera, 0.7)


# Il tremble de rage, de plus en plus fort (son dessin seulement).
func _trembler(force: float) -> void:
	_poser_le_decalage(Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		* TREMBLEMENT * force)


func _poser_le_decalage(nouveau: Vector3) -> void:
	if is_instance_valid(dessin):
		dessin.position += nouveau - decalage
	decalage = nouveau


# Un battement de cœur : le bord de l'écran s'allume de sa couleur, puis pâlit.
func _battre(force: float) -> void:
	Ressenti.secouer(0.2 + 0.25 * force)
	bord.modulate.a = 0.45 + 0.45 * force
	var animation := bord.create_tween().set_ignore_time_scale(true)
	animation.tween_property(bord, "modulate:a", 0.2 * force, DUREE_TENSION / BATTEMENTS * 0.9)


# --- 2. Le rugissement -----------------------------------------------------------------------

func _rugir() -> void:
	etape = Etape.RUGISSEMENT
	_poser_le_decalage(Vector3.ZERO)
	boss.montrer_la_colere()
	if boss.modele_anime != null:
		boss.modele_anime.process_mode = Node.PROCESS_MODE_ALWAYS
		_lever_les_bras(boss.modele_anime)
	Ressenti.secouer(1.0)
	flash.color = Color(couleur.lightened(0.35), 0.75)
	var animation := create_tween().set_ignore_time_scale(true).set_parallel(true)
	animation.tween_property(flash, "color:a", 0.0, 0.45).set_ease(Tween.EASE_OUT)
	bord.modulate.a = 1.0
	animation.tween_property(bord, "modulate:a", 0.0, DUREE_RUGISSEMENT)
	poser_une_onde(self, couleur, TAILLE_ONDE, 0.0)
	poser_une_onde(self, couleur, TAILLE_ONDE, ECART_ONDES)
	var poussiere := EffetPonctuel.creer(SCENE_POUSSIERE, boss.get_parent(),
		boss.global_position + Vector3.UP * 0.3, 2.8, Color(0.55, 0.5, 0.45))
	if poussiere != null:
		poussiere.process_mode = Node.PROCESS_MODE_ALWAYS
	# Le titre : 0,4 s pour arriver, le temps de lire, 0,4 s pour repartir.
	var titre := TexteEcran.titre(self, boss.nom_annonce.to_upper(), boss.phrase_colere, couleur,
		DUREE_RUGISSEMENT - 0.8)
	if titre != null:
		titre.process_mode = Node.PROCESS_MODE_ALWAYS


# Il lève les bras au ciel (sinon, un modèle sans cette pose fait son geste de sort).
func _lever_les_bras(modele: ModeleAnime) -> void:
	if modele.a_l_animation(modele.description.anim_bras_leves) \
			or modele.a_l_animation(ModeleAnime.POSE_BRAS_LEVES_SECOURS):
		modele.lever_les_bras(DUREE_RUGISSEMENT)
	else:
		modele.jouer_action(modele.description.anim_sort, 1.2)


## Une onde de cette couleur, à plat sur le sol sous « parent », qui s'étend jusqu'à « taille »
## mètres et s'efface (aussi pour les scènes des combinaisons, étape 541).
static func poser_une_onde(parent: Node3D, sa_couleur: Color, taille: float,
		attente: float) -> void:
	var onde := MeshInstance3D.new()
	var forme := PlaneMesh.new()
	forme.size = Vector2.ONE
	onde.mesh = forme
	var materiau := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_anneau(), sa_couleur,
		true, false)
	GardeMateriaux.garder(materiau)
	onde.material_override = materiau
	onde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	onde.position.y = 0.08
	onde.scale = Vector3.ONE * 0.6
	onde.visible = false
	parent.add_child(onde)
	var animation := onde.create_tween().set_ignore_time_scale(true)
	animation.tween_interval(attente)
	animation.tween_callback(onde.show)
	animation.tween_property(onde, "scale", Vector3.ONE * taille, DUREE_ONDE) \
		.set_ease(Tween.EASE_OUT)
	animation.parallel().tween_property(materiau, "albedo_color:a", 0.0, DUREE_ONDE)
	animation.tween_callback(onde.queue_free)


# --- 3. Le retour ------------------------------------------------------------------------------

# La caméra et la lumière reviennent ; le jeu, lui, reste figé jusqu'à _finir().
func _revenir() -> void:
	etape = Etape.RETOUR
	if braises != null:
		braises.emitting = false
	_rendre_la_camera(DUREE_RETOUR)
	_rendre_la_lumiere(DUREE_RETOUR)


func _finir() -> void:
	_liberer()
	queue_free()


# Rend tout ce que la scène a pris, et remet le jeu en marche (ne fait rien la 2e fois).
func _liberer() -> void:
	if etape == Etape.ATTENTE or etape == Etape.FINIE:
		return
	etape = Etape.FINIE
	en_cours = false
	_poser_le_decalage(Vector3.ZERO)
	_rendre_la_camera(0.0)
	_rendre_la_lumiere(0.0)
	if is_instance_valid(camera):
		camera.process_mode = mode_camera
	if is_instance_valid(boss) and boss.modele_anime != null:
		boss.modele_anime.process_mode = Node.PROCESS_MODE_INHERIT
		# (Il ne garde pas les bras levés quand le combat reprend.)
		boss.modele_anime.temps_action = 0.0
	if is_instance_valid(joueur):
		joueur.protection_restante = maxf(joueur.protection_restante, PROTECTION)
	get_tree().paused = false


func _rendre_la_camera(duree: float) -> void:
	if not is_instance_valid(camera) or camera.point_suivi != point_camera:
		return
	camera.point_suivi = point_avant if is_instance_valid(point_avant) else null
	if camera.is_inside_tree():
		CameraSuiveuse.zoomer(camera, zoom_avant, duree)


func _rendre_la_lumiere(duree: float) -> void:
	if not assombrie:
		return
	assombrie = false
	ObscuriteSalle.eclaircir(self, duree)


# --- Le décor de la scène ------------------------------------------------------------------

# Le flash (tout l'écran) et le bord qui bat (un dégradé rond : rien au milieu, sa couleur au bord).
func _creer_l_ecran() -> void:
	ecran.layer = COUCHE
	add_child(ecran)
	var degrade := Gradient.new()
	degrade.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	degrade.colors = PackedColorArray([Color(couleur, 0.0), Color(couleur, 0.0),
		Color(couleur.darkened(0.25), 0.85)])
	var image := GradientTexture2D.new()
	image.gradient = degrade
	image.fill = GradientTexture2D.FILL_RADIAL
	image.fill_from = Vector2(0.5, 0.5)
	image.fill_to = Vector2(0.5, -0.15)
	bord.texture = image
	bord.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bord.stretch_mode = TextureRect.STRETCH_SCALE
	bord.modulate.a = 0.0
	flash.color = Color(couleur, 0.0)
	for plaque: Control in [bord, flash]:
		plaque.set_anchors_preset(Control.PRESET_FULL_RECT)
		plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ecran.add_child(plaque)


# Des braises de sa couleur qui montent autour de lui.
func _allumer_les_braises() -> void:
	braises = CPUParticles3D.new()
	braises.amount = 44
	braises.lifetime = 1.1
	braises.preprocess = 0.3
	braises.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	braises.emission_sphere_radius = 1.5
	braises.direction = Vector3.UP
	braises.spread = 12.0
	braises.gravity = Vector3(0.0, 2.5, 0.0)
	braises.initial_velocity_min = 0.8
	braises.initial_velocity_max = 2.6
	braises.scale_amount_min = 0.5
	braises.scale_amount_max = 1.3
	var forme := QuadMesh.new()
	forme.size = Vector2.ONE * 0.16
	braises.mesh = forme
	var materiau := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(),
		couleur.lightened(0.2), true, true)
	GardeMateriaux.garder(materiau)
	braises.material_override = materiau
	braises.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	braises.position.y = 0.6
	add_child(braises)
