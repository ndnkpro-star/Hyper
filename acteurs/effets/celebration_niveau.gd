# celebration_niveau.gd
# Le héros monte de niveau (étape 488, demande du 23/12/2026) : une colonne de lumière dorée jaillit
# sous lui, une ONDE part de ses pieds et repousse les ennemis proches (sans dégâts), et son corps
# rebondit. Il est protégé pendant ce temps ; les cartes à choisir s'ouvrent juste après (HUD).
# Si le niveau est gagné sur le dernier ennemi, on attend d'abord la fin de l'image figée en noir et
# blanc (Ressenti) : la colonne naît quand la couleur revient.
# Tout est animé en temps RÉEL, même en pause : le ralenti et l'écran de choix ne figent rien.
class_name CelebrationNiveau
extends Node3D

## Le temps (s) entre le début de la colonne et l'ouverture des cartes.
const AVANT_LES_CARTES: float = 0.55
## Durée totale (s), et celles de la colonne et des ondes.
const DUREE: float = 1.3
const DUREE_COLONNE: float = 0.8
const DUREE_ONDE: float = 0.45
## L'onde : jusqu'où elle va (m), et de combien elle repousse un ennemi tout proche, puis un ennemi
## au bord (m).
const RAYON: float = 5.0
const POUSSEE_PRES: float = 3.5
const POUSSEE_LOIN: float = 1.2
const HAUTEUR_COLONNE: float = 7.0
const RAYON_COLONNE: float = 1.15
const COULEUR: Color = Color(1.0, 0.8, 0.35)
## La première onde recouvre le sol (elle se voit même sur un sol clair), la seconde l'éclaire.
const COULEUR_ONDE: Color = Color(1.0, 0.7, 0.16)
const COLONNE_DE_LUMIERE: Shader = preload("res://systemes/visuel/colonne_lumiere.gdshader")

# Les formes, faites une seule fois.
static var _cylindre: CylinderMesh = null
static var _plaque: PlaneMesh = null
static var _carre: QuadMesh = null

var debut_ms: int = 0
var colonnes: Array[MeshInstance3D] = []
var ondes: Array[MeshInstance3D] = []
var flash: MeshInstance3D = null


# Joue la fête, et rend la main quand on peut montrer les cartes.
static func jouer(joueur: Joueur) -> void:
	var arbre := joueur.get_tree()
	# Le niveau vient d'un ennemi vaincu : la salle dira au pas suivant si c'était le dernier.
	joueur.protection_restante = maxf(joueur.protection_restante, 1.0)
	await arbre.physics_frame
	await arbre.physics_frame
	var attente := Ressenti.attente_du_coup_final()
	if attente > 0.0:
		await arbre.create_timer(attente, true, false, true).timeout
	if not is_instance_valid(joueur) or not joueur.is_inside_tree():
		return
	joueur.protection_restante = maxf(joueur.protection_restante, 1.0)
	joueur.elastique.rebondir(1.5)
	var fete := CelebrationNiveau.new()
	fete.process_mode = Node.PROCESS_MODE_ALWAYS
	fete.position = joueur.global_position
	joueur.get_parent().add_child(fete)
	repousser(joueur)
	await arbre.create_timer(AVANT_LES_CARTES, true, false, true).timeout
	# Le ralenti du coup final va jusqu'au bout avant les cartes (étape 517).
	await Ressenti.attendre_la_fin_du_ralenti()
	# Le jeu s'est mis en pause entre-temps (menu Pause, colère d'un boss) : on attend la suite.
	while arbre.paused:
		await arbre.process_frame


# L'onde repousse les ennemis proches, d'autant plus qu'ils sont près (les boss, presque pas : leur
# résistance au recul).
static func repousser(joueur: Joueur) -> void:
	for noeud in joueur.get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		var ecart := ennemi.global_position - joueur.global_position
		ecart.y = 0.0
		var distance := ecart.length()
		if distance > RAYON or distance < 0.01:
			continue
		var poussee := lerpf(POUSSEE_PRES, POUSSEE_LOIN, distance / RAYON)
		# La vitesse qu'il faut pour glisser de cette distance (le recul freine tout seul).
		ennemi.repousser(ecart / distance * sqrt(2.0 * Ennemi.FREINAGE_RECUL * poussee))


func _ready() -> void:
	debut_ms = Time.get_ticks_msec()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_faire_les_formes()
	# Un halo doré assez large, et un cœur presque blanc.
	colonnes.append(_colonne(Color(COULEUR, 0.5)))
	colonnes.append(_colonne(Color(1.0, 0.97, 0.86, 0.7)))
	ondes.append(_forme(_plaque, MateriauxEffets.image_anneau(), COULEUR_ONDE, false, false))
	ondes.append(_forme(_plaque, MateriauxEffets.image_anneau(), COULEUR, true, false))
	flash = _forme(_carre, MateriauxEffets.image_ronde(), Color(1.0, 0.93, 0.7), true, true)
	flash.position.y = 1.0
	_lancer_les_etincelles()
	_process(0.0)


func _process(_delta: float) -> void:
	var temps := (Time.get_ticks_msec() - debut_ms) / 1000.0
	if temps >= DUREE:
		queue_free()
		return
	_animer_les_colonnes(minf(temps / DUREE_COLONNE, 1.0))
	for i in ondes.size():
		# La seconde onde part un peu après la première.
		_animer_l_onde(ondes[i], clampf((temps - 0.09 * i) / DUREE_ONDE, 0.0, 1.0))
	var t := minf(temps / 0.22, 1.0)
	flash.visible = t < 1.0
	flash.scale = Vector3.ONE * lerpf(1.2, 3.4, t)
	(flash.material_override as StandardMaterial3D).albedo_color.a = 0.85 * (1.0 - t)


# La colonne s'ouvre d'un coup, puis s'affine en montant.
func _animer_les_colonnes(t: float) -> void:
	var ouverture := minf(t / 0.14, 1.0)
	var fermeture := 1.0 - maxf((t - 0.3) / 0.7, 0.0)
	for i in colonnes.size():
		var largeur := RAYON_COLONNE * (1.0 if i == 0 else 0.42)
		largeur = maxf(largeur * (1.25 - 0.25 * ouverture) * ouverture * fermeture, 0.01)
		var haut := lerpf(0.35, 1.0, ouverture)
		colonnes[i].visible = t < 1.0
		colonnes[i].scale = Vector3(largeur, haut, largeur)
		colonnes[i].position.y = HAUTEUR_COLONNE * haut * 0.5


func _animer_l_onde(onde: MeshInstance3D, t: float) -> void:
	var avance := 1.0 - (1.0 - t) * (1.0 - t)
	onde.visible = t > 0.0 and t < 1.0
	onde.scale = Vector3.ONE * RAYON * maxf(avance, 0.05)
	(onde.material_override as StandardMaterial3D).albedo_color.a = 1.0 - t * t


static func _faire_les_formes() -> void:
	if _cylindre != null:
		return
	_cylindre = CylinderMesh.new()
	_cylindre.top_radius = 1.0
	_cylindre.bottom_radius = 1.0
	_cylindre.height = HAUTEUR_COLONNE
	_cylindre.radial_segments = 20
	_cylindre.rings = 1
	_cylindre.cap_top = false
	_cylindre.cap_bottom = false
	_plaque = PlaneMesh.new()
	_plaque.size = Vector2.ONE * 2.0 / MateriauxEffets.PLACE_ANNEAU
	_carre = QuadMesh.new()


func _colonne(couleur: Color) -> MeshInstance3D:
	var materiau := ShaderMaterial.new()
	materiau.shader = COLONNE_DE_LUMIERE
	materiau.set_shader_parameter(&"couleur", couleur)
	materiau.set_shader_parameter(&"hauteur", HAUTEUR_COLONNE)
	return _ajouter(_cylindre, materiau)


func _forme(
	forme: PrimitiveMesh, image: Texture2D, couleur: Color, additif: bool, face_camera: bool
) -> MeshInstance3D:
	var materiau := MateriauxEffets.materiau_lumineux(image, couleur, additif, face_camera)
	var instance := _ajouter(forme, materiau)
	if not face_camera:
		instance.position.y = EffetPonctuel.HAUTEUR_SOL
	return instance


func _ajouter(forme: Mesh, materiau: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = forme
	instance.material_override = materiau
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance


# Des étincelles dorées qui montent autour du héros.
func _lancer_les_etincelles() -> void:
	var etincelles := CPUParticles3D.new()
	etincelles.amount = 18
	etincelles.lifetime = 0.9
	etincelles.one_shot = true
	etincelles.explosiveness = 0.85
	etincelles.lifetime_randomness = 0.4
	etincelles.mesh = _carre
	etincelles.material_override = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(1.0, 0.88, 0.5), true, true
	)
	etincelles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	etincelles.emission_sphere_radius = 0.7
	etincelles.direction = Vector3.UP
	etincelles.spread = 25.0
	etincelles.gravity = Vector3(0.0, -2.0, 0.0)
	etincelles.initial_velocity_min = 3.0
	etincelles.initial_velocity_max = 6.5
	etincelles.scale_amount_min = 0.14
	etincelles.scale_amount_max = 0.3
	etincelles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	etincelles.position.y = 0.4
	add_child(etincelles)
