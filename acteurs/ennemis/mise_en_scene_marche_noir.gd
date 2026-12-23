# mise_en_scene_marche_noir.gd
# La MISE EN SCÈNE du combat contre le Marché noir (étapes 409 et suivantes, demande du 19/12/2026 :
# « rendre le combat plus théâtral et magistral »). Ce nœud est un enfant du boss
# (MarcheNoirBoss l'ajoute dans son _ready) : il ne change rien aux règles du combat, il ne fait
# que ce qu'on voit.
# - L'ENTRÉE EN SCÈNE (presenter) : tout se fige (le héros ne bouge plus, le boss attend), la
#   caméra s'approche de lui, la salle s'assombrit, ses yeux s'allument en violet, et un grand
#   titre traverse l'écran : « LE MARCHÉ NOIR — Tout a un prix ». Puis le combat commence.
# - Ses YEUX VIOLETS restent allumés pendant tout le combat (accrochés à l'os de sa tête).
# - Le NOM DE SES ATTAQUES s'écrit en grand au-dessus de lui (nommer), comme dans un RPG
#   japonais : « Pluie de feu ! », « Pierre traqueuse ! »... (étape 410).
# - L'ENVOL de la Boule de feu niv. 3 (étape 410) : une ombre ronde au sol sous lui, un cercle
#   magique de feu qui tourne, la caméra qui recule pendant les tirs, et une onde de choc quand
#   il se pose (rien qu'à voir : elle ne fait pas de dégâts), l'écran tremble.
# - Le BREAK MAGISTRAL (montrer_le_break, étape 411) : une demi-seconde de ralenti, la caméra
#   zoome sur lui, l'écran tremble et un énorme « BREAK ! » frappe l'écran (le nuage de Kirin,
#   lui, éclate en gouttes : KirinMarcheNoir).
class_name MiseEnSceneMarcheNoir
extends Node3D

const COULEUR := Color(0.75, 0.45, 1.0)
const COULEUR_YEUX := Color(0.88, 0.6, 1.0)
const TITRE: String = "Le Marché noir"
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
## Le nom des attaques : à cette hauteur (m) au-dessus de lui, pendant ce temps (s).
const HAUTEUR_NOM: float = 3.3
const DUREE_NOM: float = 1.3
const TAILLE_LETTRES_NOM: float = 0.009
const COULEUR_CONTOUR := Color(0.08, 0.02, 0.1, 1.0)
## L'envol : le cercle magique (diamètre en m), sa couleur, et le recul de la caméra.
const TAILLE_CERCLE: float = 4.6
const COULEUR_FEU := Color(1.0, 0.5, 0.12)
const ZOOM_ENVOL: float = 1.3
## Le break : ralenti (vitesse du jeu, durée en temps réel), zoom, et temps sur lui (s).
const RALENTI_BREAK: float = 0.25
const DUREE_RALENTI_BREAK: float = 0.5
const ZOOM_BREAK: float = 0.65
const DUREE_ZOOM_BREAK: float = 1.0
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

# Les formes et les matériaux des yeux, partagés.
static var _forme_oeil: SphereMesh = null
static var _forme_halo: QuadMesh = null
static var _materiau_oeil: StandardMaterial3D = null
static var _materiau_halo: StandardMaterial3D = null
static var _materiau_anneau: StandardMaterial3D = null
static var _materiau_bande: StandardMaterial3D = null
static var _materiau_point: StandardMaterial3D = null

## Le boss mis en scène (le parent de ce nœud).
var boss: MarcheNoirBoss = null
var en_presentation: bool = false
var joueur_fige: Joueur = null
var point_camera := Node3D.new()
var yeux: Node3D = null
var nom := Label3D.new()
var animation_nom: Tween = null
var ombre := MeshInstance3D.new()
var materiau_ombre := StandardMaterial3D.new()
var cercle := Node3D.new()
var anneau_interieur := Node3D.new()
var animation_cercle: Tween = null
var en_envol: bool = false
# Le cercle magique sous la cible de ses tirs, pendant l'envol (étape 416).
var cercle_cible: CercleCanalisation = null
var hauteur_avant: float = 0.0


func _ready() -> void:
	boss = get_parent() as MarcheNoirBoss
	point_camera.position = Vector3.UP * 1.1
	add_child(point_camera)
	_creer_le_nom()
	_creer_l_ombre()
	_creer_le_cercle()


func _exit_tree() -> void:
	# Le boss disparaît en pleine entrée en scène (on quitte la partie...) : tout revient.
	if en_presentation:
		_finir_la_presentation(0.0)
	# (La caméra revient toujours à son zoom normal : envol, break... Le point qu'elle suivait,
	# enfant de ce nœud, disparaît avec lui : elle revient alors d'elle-même sur le héros.)
	if is_inside_tree():
		CameraSuiveuse.zoomer(self, 1.0, 0.0)


func _process(delta: float) -> void:
	if boss == null:
		return
	var hauteur := boss.hauteur_actuelle
	nom.position.y = HAUTEUR_NOM + hauteur
	_suivre_l_envol(hauteur)
	if cercle.visible:
		cercle.rotation.y += 1.1 * delta
		anneau_interieur.rotation.y -= 2.6 * delta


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
	suite.tween_callback(_montrer_le_titre)
	suite.tween_interval(DUREE_PRESENTATION - 0.65)
	suite.tween_callback(_finir_la_presentation.bind(0.6))


func _montrer_le_titre() -> void:
	TexteEcran.titre(self, TITRE, SOUS_TITRE, StyleVerre.DORE, DUREE_PRESENTATION - 1.6)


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


# --- Le break ---------------------------------------------------------------------------------

# La barre de break est pleine : le temps ralentit, la caméra plonge sur lui, l'écran tremble, et
# « BREAK ! » frappe l'écran. Une seconde plus tard, la caméra revient sur le héros.
func montrer_le_break() -> void:
	if not is_inside_tree():
		return
	Ressenti.ralenti(RALENTI_BREAK, DUREE_RALENTI_BREAK)
	Ressenti.secouer(0.9)
	TexteEcran.choc(self, "BREAK !", KirinMarcheNoir.COULEUR_BREAK.lightened(0.2))
	CameraSuiveuse.suivre_un_point(self, point_camera)
	CameraSuiveuse.zoomer(self, ZOOM_BREAK, 0.2)
	var suite := create_tween().set_ignore_time_scale(true)
	suite.tween_interval(DUREE_ZOOM_BREAK)
	suite.tween_callback(_revenir_sur_le_heros.bind(0.5))


# La caméra quitte le boss et revient sur le héros, à son zoom normal.
func _revenir_sur_le_heros(duree: float) -> void:
	CameraSuiveuse.suivre_un_point(self, null)
	CameraSuiveuse.zoomer(self, 1.0, duree)


# --- Le nom des attaques --------------------------------------------------------------------

# Le nom s'écrit en grand au-dessus de lui : il surgit (un peu trop gros, puis à sa taille),
# reste un instant, et s'efface. Un nouveau nom remplace le précédent.
func nommer(texte: String, couleur: Color) -> void:
	nom.text = texte
	nom.modulate = Color(couleur.lightened(0.3), 1.0)
	nom.outline_modulate = COULEUR_CONTOUR
	nom.visible = true
	if animation_nom != null:
		animation_nom.kill()
	nom.scale = Vector3.ONE * 0.3
	animation_nom = create_tween().set_ignore_time_scale(true)
	animation_nom.tween_property(nom, "scale", Vector3.ONE * 1.15, 0.12) \
		.set_ease(Tween.EASE_OUT)
	animation_nom.tween_property(nom, "scale", Vector3.ONE, 0.08)
	animation_nom.tween_interval(DUREE_NOM)
	animation_nom.tween_property(nom, "modulate:a", 0.0, 0.35)
	animation_nom.parallel().tween_property(nom, "outline_modulate:a", 0.0, 0.35)
	animation_nom.tween_callback(nom.hide)


# Taille de police unique (celle des chiffres de dégâts) : la taille à l'écran vient de pixel_size.
func _creer_le_nom() -> void:
	nom.font = StyleVerre.police_titres()
	nom.font_size = ChiffreDegats.POLICE_UNIQUE
	nom.outline_size = 16
	nom.pixel_size = TAILLE_LETTRES_NOM
	nom.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nom.no_depth_test = true
	nom.render_priority = 10
	nom.outline_render_priority = 9
	nom.position = Vector3.UP * HAUTEUR_NOM
	nom.visible = false
	add_child(nom)


# --- L'envol ---------------------------------------------------------------------------------

# Chaque image : le cercle magique pendant l'envol et les tirs, l'ombre tant qu'il est en l'air,
# la caméra qui recule, et l'onde de choc quand il touche le sol.
func _suivre_l_envol(hauteur: float) -> void:
	var envol := boss.etat != Ennemi.Etat.MORT and boss.attaque_en_cours != null \
		and boss.attaque_en_cours == boss.attaque_boule_de_feu \
		and (boss.etat == Ennemi.Etat.PREPARATION or boss.etat == Ennemi.Etat.ACTIVE)
	if envol != en_envol:
		en_envol = envol
		_montrer_le_cercle(envol)
		CercleCanalisation.enlever(cercle_cible)
		cercle_cible = null
		if envol and is_instance_valid(boss.cible):
			cercle_cible = CercleCanalisation.poser(boss.cible, COULEUR_FEU,
				CercleCanalisation.DIAMETRE_HEROS, self)
		CameraSuiveuse.zoomer(self, ZOOM_ENVOL if envol else 1.0, 0.9 if envol else 0.7)
	ombre.visible = hauteur > 0.05
	if ombre.visible:
		var part := clampf(hauteur / maxf(boss.hauteur_vol, 0.1), 0.0, 1.0)
		ombre.scale = Vector3.ONE * lerpf(1.0, 0.6, part)
		materiau_ombre.albedo_color.a = lerpf(0.6, 0.35, part)
	if hauteur_avant > 0.5 and hauteur <= 0.01:
		_atterrir()
	hauteur_avant = hauteur


func _montrer_le_cercle(montrer: bool) -> void:
	if animation_cercle != null:
		animation_cercle.kill()
	animation_cercle = create_tween()
	if montrer:
		cercle.visible = true
		cercle.scale = Vector3.ONE * 0.05
		animation_cercle.tween_property(cercle, "scale", Vector3.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		animation_cercle.tween_property(cercle, "scale", Vector3.ONE * 0.05, 0.3)
		animation_cercle.tween_callback(cercle.hide)


# Il se pose : une onde de feu au sol, de la poussière, et l'écran tremble (pas de dégâts).
func _atterrir() -> void:
	var lieu := boss.get_parent()
	if lieu == null:
		return
	var centre := boss.global_position
	var onde := MeshInstance3D.new()
	var forme := PlaneMesh.new()
	forme.size = Vector2.ONE
	onde.mesh = forme
	var materiau := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_anneau(), COULEUR_FEU,
		true, false)
	GardeMateriaux.garder(materiau)
	onde.material_override = materiau
	onde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	onde.top_level = true
	onde.position = Vector3(centre.x, 0.08, centre.z)
	onde.scale = Vector3.ONE * 0.8
	lieu.add_child(onde)
	var animation := onde.create_tween().set_parallel(true)
	animation.tween_property(onde, "scale", Vector3.ONE * 8.0, 0.5).set_ease(Tween.EASE_OUT)
	animation.tween_property(materiau, "albedo_color:a", 0.0, 0.5).set_ease(Tween.EASE_IN)
	animation.chain().tween_callback(onde.queue_free)
	DisqueExplosion.afficher(lieu, centre, 2.0, COULEUR_FEU)
	EffetPonctuel.creer(SCENE_POUSSIERE, lieu, centre + Vector3.UP * 0.3, 2.4,
		Color(0.55, 0.5, 0.45))
	Ressenti.secouer(0.55)


# Une tache sombre et ronde au sol, sous lui (plus petite et plus pâle quand il est haut).
func _creer_l_ombre() -> void:
	var forme := PlaneMesh.new()
	forme.size = Vector2.ONE * 1.6
	ombre.mesh = forme
	materiau_ombre.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_ombre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau_ombre.albedo_texture = MateriauxEffets.image_ronde()
	materiau_ombre.albedo_color = Color(0.0, 0.0, 0.0, 0.6)
	GardeMateriaux.garder(materiau_ombre)
	ombre.material_override = materiau_ombre
	ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ombre.position.y = 0.03
	ombre.visible = false
	add_child(ombre)


# Le cercle magique : deux anneaux de feu (celui du milieu tourne dans l'autre sens), une étoile
# à cinq branches et huit points lumineux. Tout est posé à plat sur le sol, sous lui.
func _creer_le_cercle() -> void:
	_preparer_les_formes()
	cercle.position.y = 0.05
	cercle.visible = false
	add_child(cercle)
	cercle.add_child(_plaque(TAILLE_CERCLE, _materiau_anneau))
	cercle.add_child(anneau_interieur)
	anneau_interieur.add_child(_plaque(TAILLE_CERCLE * 0.7, _materiau_anneau))
	var rayon_etoile := TAILLE_CERCLE * 0.3
	for i in 5:
		var a := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5.0) * rayon_etoile
		var b := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 2) / 5.0) * rayon_etoile
		var bande := _plaque(1.0, _materiau_bande)
		bande.scale = Vector3(0.07, 1.0, a.distance_to(b))
		bande.position = (a + b) / 2.0
		bande.rotation.y = atan2(b.x - a.x, b.z - a.z)
		anneau_interieur.add_child(bande)
	for i in 8:
		var point := _plaque(0.5, _materiau_point)
		point.position = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0) * TAILLE_CERCLE * 0.43
		cercle.add_child(point)


# Une plaque carrée posée à plat (« taille » m de côté).
func _plaque(taille: float, materiau: StandardMaterial3D) -> MeshInstance3D:
	var forme := PlaneMesh.new()
	forme.size = Vector2.ONE * taille
	var plaque := MeshInstance3D.new()
	plaque.mesh = forme
	plaque.material_override = materiau
	plaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return plaque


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
	_materiau_anneau = MateriauxEffets.materiau_lumineux(MateriauxEffets.image_anneau(),
		COULEUR_FEU, true, false)
	GardeMateriaux.garder(_materiau_anneau)
	_materiau_point = MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(),
		COULEUR_FEU, true, false)
	GardeMateriaux.garder(_materiau_point)
	_materiau_bande = StandardMaterial3D.new()
	_materiau_bande.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiau_bande.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_materiau_bande.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_materiau_bande.albedo_color = Color(COULEUR_FEU, 0.85)
	GardeMateriaux.garder(_materiau_bande)
