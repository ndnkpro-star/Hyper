# theatre_loterie.gd
# Le petit THÉÂTRE qui entoure la grande roue de la Loterie (étape 519, demande du 24/12/2026 :
# « plus belle et plus théâtrale ») : cadre de laque noire et d'or, fond bleu nuit à rayons, rideaux
# de velours, anneau d'ampoules qui courent autour de la roue, deux projecteurs et une pluie d'or.
# Il est penché comme la roue (il est posé dans le « pivot » de RoueLoterie) : tout se place dans
# son repère à lui, le centre de la roue en (0, 0, 0), z vers le public.
# - ouvrir() / fermer() : les rideaux glissent ;
# - commencer_le_spectacle() / finir_le_spectacle() : projecteurs et lumière dorée ;
# - « allure » : la vitesse des ampoules ; feter() : tout s'allume, pluie d'or.
# Chaque partie est UNE seule forme (FormesDecor) : peu de dessins, même avec beaucoup de détails.
class_name TheatreLoterie
extends Node3D

const NOIR := Color(0.115, 0.09, 0.135)
const NOIR_CLAIR := Color(0.19, 0.14, 0.2)
const OR := Color(0.93, 0.7, 0.29)
const OR_SOMBRE := Color(0.62, 0.41, 0.15)
const VELOURS := Color(0.56, 0.05, 0.1)
const VELOURS_SOMBRE := Color(0.2, 0.015, 0.045)
const NUIT := Color(0.075, 0.07, 0.17)
const NUIT_CLAIRE := Color(0.15, 0.125, 0.3)
const RUBIS := Color(0.85, 0.09, 0.14)
const AMPOULE_ALLUMEE := Color(1.0, 0.93, 0.62)
const AMPOULE_ETEINTE := Color(0.5, 0.24, 0.1)
# Le cadre : demi-largeur, bas et haut (m), dans le plan penché.
const DEMI_LARGEUR: float = 2.72
const BAS: float = -2.42
const HAUT: float = 2.72
# Les rideaux : la moitié de la scène chacun quand ils sont fermés, leur largeur une fois ouverts.
const LARGEUR_FERME: float = 2.62
const LARGEUR_OUVERT: float = 0.6
const PLIS: int = 9
const PROFONDEUR_PLI: float = 0.075
# L'anneau fixe autour de la roue, et ses ampoules (3 groupes qui s'allument tour à tour).
const RAYON_ANNEAU: float = 1.9
const AMPOULES_ANNEAU: int = 30
const GROUPES: int = 3
const POLICE_TITRE: String = "res://interface/polices/titres.ttf"
const SHADER_FAISCEAU: Shader = preload("res://systemes/visuel/projecteur_faisceau.gdshader")
const FORCE_FAISCEAU: float = 0.34
const LONGUEUR_FAISCEAU: float = 4.6

# Nombre de pas de la course des ampoules par seconde.
var allure: float = 2.5
var tout_allume: bool = false
var ouvert: bool = false
var rideaux: Array[Node3D] = []
var ampoules: Array[StandardMaterial3D] = []
var faisceaux: Array[Node3D] = []
var matieres_faisceaux: Array[ShaderMaterial] = []
var lumiere := OmniLight3D.new()
var fond_rayons: MeshInstance3D = null
var en_spectacle: bool = false
var animation_rideaux: Tween = null
var _temps: float = 0.0
var _course: float = 0.0
var _pas: int = -1


func _ready() -> void:
	_construire_le_fond()
	_construire_le_cadre()
	_construire_les_ampoules()
	for cote: float in [-1.0, 1.0]:
		_construire_un_rideau(cote)
		_construire_un_projecteur(cote)
	_construire_le_titre()
	lumiere.position = Vector3(0.0, 0.3, 2.3)
	lumiere.light_color = Color(1.0, 0.82, 0.5)
	lumiere.light_energy = 0.0
	lumiere.omni_range = 6.5
	lumiere.visible = false
	add_child(lumiere)


func _process(delta: float) -> void:
	_temps += delta
	_course += delta * allure
	if int(_course) != _pas:
		_pas = int(_course)
		_allumer_les_ampoules()
	# Le fond tourne lentement derrière la roue, plus vite pendant le tirage.
	fond_rayons.rotation.z += delta * (0.35 if en_spectacle else 0.04)
	if en_spectacle:
		for i in faisceaux.size():
			var balancement := sin(_temps * 1.7 + i * PI) * 0.16
			faisceaux[i].rotation.z = float(faisceaux[i].get_meta(&"angle")) + balancement


# --- Ce qu'il joue ---------------------------------------------------------------------------

func ouvrir(duree: float = 1.1) -> void:
	ouvert = true
	_glisser(LARGEUR_OUVERT, duree)


func fermer(duree: float = 0.6) -> void:
	ouvert = false
	_glisser(LARGEUR_FERME, duree)


func _glisser(largeur: float, duree: float) -> void:
	if animation_rideaux != null:
		animation_rideaux.kill()
	animation_rideaux = create_tween().set_parallel(true)
	for rideau in rideaux:
		animation_rideaux.tween_property(rideau, "scale:x", largeur, duree) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func commencer_le_spectacle() -> void:
	en_spectacle = true
	lumiere.visible = true
	var animation := create_tween().set_parallel(true)
	animation.tween_property(lumiere, "light_energy", 1.5, 0.5)
	for i in faisceaux.size():
		faisceaux[i].visible = true
		animation.tween_method(_regler_un_faisceau.bind(i), 0.0, FORCE_FAISCEAU, 0.35) \
			.set_delay(0.25 + 0.3 * i)


func finir_le_spectacle(duree: float) -> void:
	var animation := create_tween().set_parallel(true)
	animation.tween_property(lumiere, "light_energy", 0.0, duree)
	for i in faisceaux.size():
		animation.tween_method(_regler_un_faisceau.bind(i), FORCE_FAISCEAU, 0.0, duree)
	animation.chain().tween_callback(func() -> void:
		en_spectacle = false
		lumiere.visible = false
		for faisceau in faisceaux:
			faisceau.visible = false
	)


func _regler_un_faisceau(force: float, i: int) -> void:
	matieres_faisceaux[i].set_shader_parameter(&"force", force)


# Le lot est tiré : toutes les ampoules s'allument, et une pluie d'or tombe du cadre.
func feter() -> void:
	tout_allume = true
	_allumer_les_ampoules()
	var pluie := CPUParticles3D.new()
	pluie.emitting = false
	pluie.one_shot = true
	pluie.amount = 110
	pluie.lifetime = 2.8
	pluie.explosiveness = 0.75
	pluie.local_coords = false
	pluie.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	pluie.emission_box_extents = Vector3(2.3, 0.1, 0.2)
	pluie.direction = Vector3(0.0, 0.6, 1.0)
	pluie.spread = 50.0
	pluie.initial_velocity_min = 1.2
	pluie.initial_velocity_max = 4.2
	pluie.gravity = Vector3(0.0, -4.2, 0.0)
	pluie.damping_min = 0.6
	pluie.damping_max = 1.6
	pluie.angle_max = 360.0
	pluie.angular_velocity_min = -260.0
	pluie.angular_velocity_max = 260.0
	pluie.scale_amount_min = 0.6
	pluie.scale_amount_max = 1.3
	var teintes := Gradient.new()
	teintes.offsets = PackedFloat32Array([0.0, 0.45, 0.6, 0.8])
	teintes.colors = PackedColorArray([OR, AMPOULE_ALLUMEE, Color(0.98, 0.97, 0.9), RUBIS])
	teintes.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	pluie.color_initial_ramp = teintes
	var papier := QuadMesh.new()
	papier.size = Vector2(0.13, 0.075)
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.vertex_color_use_as_albedo = true
	matiere.vertex_color_is_srgb = true
	matiere.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	papier.material = matiere
	pluie.mesh = papier
	pluie.position = Vector3(0.0, HAUT - 0.1, 0.7)
	add_child(pluie)
	pluie.emitting = true


# --- Sa construction --------------------------------------------------------------------------

# Le fond de la scène : un disque bleu nuit à rayons, qui tourne lentement derrière la roue.
func _construire_le_fond() -> void:
	var etabli := FormesDecor.new()
	var rayons := 28
	for i in rayons:
		var a := TAU * i / rayons
		var b := TAU * (i + 1) / rayons
		var teinte := NUIT_CLAIRE if i % 2 == 0 else NUIT
		etabli.triangle_degrade(
			Vector3.ZERO, Vector3(cos(a), sin(a), 0.0) * 2.6, Vector3(cos(b), sin(b), 0.0) * 2.6,
			Vector3.BACK, teinte.lightened(0.12), teinte, teinte
		)
	fond_rayons = FormesDecor.montrer(self, etabli.fermer(FormesDecor.materiau_toon(false)))
	fond_rayons.position.z = -0.22


# Le cadre : colonnes, poutres, fronton en demi-lune, moulures d'or, lambrequin de velours.
func _construire_le_cadre() -> void:
	var etabli := FormesDecor.new()
	# Le panneau derrière les rayons.
	etabli.boite(_a(Vector3(0.0, BAS, -0.42)), Vector3(DEMI_LARGEUR * 2.0, HAUT - BAS, 0.12), NUIT)
	# Le fronton : une demi-lune noire bordée d'or, derrière la poutre du haut.
	etabli.profil(_demi_lune(1.98, 1.0), 0.16, _a(Vector3(0.0, HAUT, -0.05)), OR)
	etabli.profil(_demi_lune(1.84, 0.87), 0.2, _a(Vector3(0.0, HAUT, -0.04)), NOIR)
	# Une étoile de laiton au sommet.
	etabli.profil(_etoile(8, 0.36, 0.13), 0.12, _a(Vector3(0.0, HAUT + 1.08, 0.02)), OR)
	etabli.boule(Vector3(0.0, HAUT + 1.08, 0.1), Vector3.ONE * 0.1, RUBIS)
	for y: float in [HAUT, BAS]:
		_poser_une_poutre(etabli, y)
	for cote: float in [-1.0, 1.0]:
		_poser_une_colonne(etabli, cote * DEMI_LARGEUR)
	# L'anneau fixe autour de la roue : un jonc d'or, la laque noire des ampoules, un jonc d'or.
	_anneau(etabli, RAYON_ANNEAU - 0.17, RAYON_ANNEAU - 0.11, 0.2, OR)
	_anneau(etabli, RAYON_ANNEAU - 0.11, RAYON_ANNEAU + 0.11, 0.13, NOIR_CLAIR)
	_anneau(etabli, RAYON_ANNEAU + 0.11, RAYON_ANNEAU + 0.18, 0.2, OR)
	_poser_le_lambrequin(etabli)
	FormesDecor.montrer(self, etabli.fermer(FormesDecor.materiau_toon(false)), true)


func _a(place: Vector3) -> Transform3D:
	return Transform3D(Basis.IDENTITY, place)


func _poser_une_poutre(etabli: FormesDecor, y: float) -> void:
	var longueur := DEMI_LARGEUR * 2.0 + 0.62
	etabli.boite(_a(Vector3(0.0, y - 0.15, 0.1)), Vector3(longueur, 0.32, 0.7), NOIR)
	for cote: float in [-0.19, 0.15]:
		etabli.boite(
			_a(Vector3(0.0, y + cote, 0.1)), Vector3(longueur + 0.08, 0.06, 0.78),
			OR if cote > 0.0 else OR_SOMBRE
		)


func _poser_une_colonne(etabli: FormesDecor, x: float) -> void:
	var bas := Vector3(x, BAS + 0.18, 0.22)
	var hauteur := HAUT - BAS - 0.4
	# Le fût à huit pans, plus fin en haut.
	etabli.cone(bas, 0.2, 0.16, hauteur, 8, NOIR_CLAIR)
	for part: float in [0.0, 0.08, 0.5, 0.92, 1.0]:
		var gros := part == 0.0 or part == 1.0
		var rayon := 0.29 if gros else 0.235
		var epaisseur := 0.14 if gros else 0.06
		etabli.cone(bas + Vector3.UP * (hauteur * part - epaisseur / 2.0), rayon, rayon, epaisseur,
			10, OR)
	# Un ruban d'or qui monte en spirale.
	var chemin := PackedVector3Array()
	var epaisseurs := PackedFloat32Array()
	for i in 33:
		var part := lerpf(0.1, 0.9, i / 32.0)
		var angle := part * TAU * 3.0
		var rayon := lerpf(0.2, 0.16, part) + 0.01
		chemin.append(bas + Vector3(cos(angle) * rayon, hauteur * part, sin(angle) * rayon))
		epaisseurs.append(0.022)
	etabli.tube(chemin, epaisseurs, 4, OR_SOMBRE)
	# Une boule d'or au-dessus de la poutre.
	etabli.cone(Vector3(x, HAUT + 0.18, 0.1), 0.14, 0.08, 0.14, 8, OR_SOMBRE)
	etabli.boule(Vector3(x, HAUT + 0.47, 0.1), Vector3.ONE * 0.19, OR, 0.0, true)


# Le velours en festons sous la poutre du haut, avec son galon d'or.
func _poser_le_lambrequin(etabli: FormesDecor) -> void:
	var festons := 5
	var pas := 14
	var largeur := (DEMI_LARGEUR - 0.16) * 2.0
	for i in festons * pas:
		var points: Array[Vector3] = []
		for k: int in [i, i + 1]:
			var part := float(k) / pas
			var creux := absf(sin(part * PI))
			var x := -largeur / 2.0 + largeur * part / festons
			var bombe := 0.42 + 0.1 * creux
			points.append(Vector3(x, HAUT - 0.18, 0.4))
			points.append(Vector3(x, HAUT - 0.3 - 0.36 * creux, bombe))
			points.append(Vector3(x, HAUT - 0.38 - 0.36 * creux, bombe + 0.02))
		# Des plis : une bande sur deux est plus sombre.
		var teinte := VELOURS if i % 4 < 2 else VELOURS.darkened(0.35)
		etabli.carre_degrade(points[0], points[3], points[4], points[1], Vector3.BACK,
			teinte.darkened(0.4), teinte)
		etabli.carre(points[1], points[4], points[5], points[2], Vector3.BACK, OR)


# Un rideau : une bande de velours plissé d'1 m de large, qu'on élargit (fermé) ou qu'on serre
# (ouvert) : ses plis se resserrent alors tout seuls.
func _construire_un_rideau(cote: float) -> void:
	var etabli := FormesDecor.new()
	var pas := PLIS * 6
	var bas := BAS + 0.16
	var haut := HAUT - 0.2
	for i in pas:
		var places := PackedVector2Array()
		var teintes: Array[Color] = []
		for k: int in [i, i + 1]:
			var part := float(k) / pas
			var vague := cos(part * PLIS * TAU)
			places.append(Vector2(part, vague * PROFONDEUR_PLI))
			teintes.append(VELOURS_SOMBRE.lerp(VELOURS, vague * 0.5 + 0.5))
		var a := places[0]
		var b := places[1]
		for etage in 3:
			var y0: float = [bas, bas + 0.16, bas + 0.26][etage]
			var y1: float = [bas + 0.16, bas + 0.26, haut][etage]
			var debut := teintes[0]
			var fin := teintes[1]
			if etage == 1:
				# Le galon d'or, un peu plus sombre au creux des plis.
				debut = OR_SOMBRE.lerp(OR, debut.r / VELOURS.r)
				fin = OR_SOMBRE.lerp(OR, fin.r / VELOURS.r)
			etabli.carre_degrade(
				Vector3(a.x, y0, a.y), Vector3(a.x, y1, a.y),
				Vector3(b.x, y1, b.y), Vector3(b.x, y0, b.y), Vector3.BACK, debut, fin
			)
	var matiere := StandardMaterial3D.new()
	matiere.vertex_color_use_as_albedo = true
	matiere.vertex_color_is_srgb = true
	matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	StyleToon.rendre_toon(matiere)
	var rideau := Node3D.new()
	rideau.position = Vector3(cote * (DEMI_LARGEUR - 0.1), 0.0, 0.3)
	# Accroché au bord : celui de droite est retourné (il s'étend vers la gauche).
	rideau.rotation.y = 0.0 if cote < 0.0 else PI
	rideau.scale.x = LARGEUR_FERME
	add_child(rideau)
	FormesDecor.montrer(rideau, etabli.fermer(matiere))
	rideaux.append(rideau)


# Les ampoules : autour de la roue, sous la poutre du haut et le long de la rampe. Trois groupes,
# donc trois dessins, qui s'allument l'un après l'autre : la lumière court.
func _construire_les_ampoules() -> void:
	var places: Array[Vector3] = []
	for i in AMPOULES_ANNEAU:
		var angle := TAU * i / AMPOULES_ANNEAU
		places.append(Vector3(sin(angle) * RAYON_ANNEAU, cos(angle) * RAYON_ANNEAU, 0.17))
	for y: float in [HAUT, BAS]:
		for i in 15:
			places.append(Vector3(lerpf(-2.8, 2.8, i / 14.0), y + 0.01, 0.48))
	for i in 12:
		# Le tour du fronton.
		var angle := lerpf(0.12, PI - 0.12, i / 11.0)
		places.append(Vector3(cos(angle) * 1.91, HAUT + 0.06 + sin(angle) * 0.93, 0.1))
	var boule := SphereMesh.new()
	boule.radius = 0.062
	boule.height = 0.124
	boule.radial_segments = 8
	boule.rings = 4
	for groupe in GROUPES:
		var siennes: Array[Vector3] = []
		for i in places.size():
			if i % GROUPES == groupe:
				siennes.append(places[i])
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = boule
		multi.instance_count = siennes.size()
		for i in siennes.size():
			multi.set_instance_transform(i, _a(siennes[i]))
		var matiere := StandardMaterial3D.new()
		matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		matiere.albedo_color = AMPOULE_ETEINTE
		ampoules.append(matiere)
		var montrees := MultiMeshInstance3D.new()
		montrees.multimesh = multi
		montrees.material_override = matiere
		montrees.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(montrees)


func _allumer_les_ampoules() -> void:
	for i in ampoules.size():
		var allumee := tout_allume or i == posmod(_pas, GROUPES)
		ampoules[i].albedo_color = AMPOULE_ALLUMEE if allumee else AMPOULE_ETEINTE


# Un projecteur au bout de son bras, en haut du cadre, et son faisceau vers la roue.
func _construire_un_projecteur(cote: float) -> void:
	var lampe := Vector3(cote * 3.0, HAUT + 0.35, 1.35)
	var etabli := FormesDecor.new()
	etabli.tube(
		PackedVector3Array([
			Vector3(cote * 2.9, HAUT, 0.2), Vector3(cote * 3.02, HAUT + 0.5, 0.7), lampe
		]),
		PackedFloat32Array([0.05, 0.05, 0.05]), 6, NOIR_CLAIR
	)
	var vers := (Vector3(0.0, 0.0, 0.2) - lampe).normalized()
	var axe := Transform3D(Basis(Quaternion(Vector3.UP, vers)), lampe - vers * 0.3)
	etabli.cone(Vector3.ZERO, 0.13, 0.24, 0.42, 10, NOIR, axe)
	etabli.cone(Vector3.UP * 0.4, 0.27, 0.27, 0.07, 10, OR, axe)
	FormesDecor.montrer(self, etabli.fermer(FormesDecor.materiau_toon(false)))
	var cone := CylinderMesh.new()
	cone.height = LONGUEUR_FAISCEAU
	cone.top_radius = 0.2
	cone.bottom_radius = 1.25
	cone.radial_segments = 20
	cone.rings = 1
	cone.cap_top = false
	cone.cap_bottom = false
	var matiere := ShaderMaterial.new()
	matiere.shader = SHADER_FAISCEAU
	matiere.set_shader_parameter(&"couleur", Color(1.0, 0.86, 0.52))
	matiere.set_shader_parameter(&"longueur", LONGUEUR_FAISCEAU)
	matiere.set_shader_parameter(&"force", 0.0)
	matieres_faisceaux.append(matiere)
	var pivot := Node3D.new()
	pivot.position = lampe
	pivot.basis = Basis(Quaternion(Vector3.DOWN, vers))
	pivot.set_meta(&"angle", pivot.rotation.z)
	pivot.visible = false
	add_child(pivot)
	var faisceau := FormesDecor.montrer(pivot, cone)
	faisceau.material_override = matiere
	faisceau.position = Vector3.DOWN * LONGUEUR_FAISCEAU / 2.0
	faisceaux.append(pivot)


func _construire_le_titre() -> void:
	var titre := Label3D.new()
	titre.text = "La Loterie"
	titre.font = load(POLICE_TITRE) as Font
	# (Au-dessus de 64, une seule lettre réserve une image quatre fois plus grande : étape 634.)
	titre.font_size = 64
	titre.pixel_size = 0.0084
	titre.outline_size = 9
	titre.modulate = Color(1.0, 0.86, 0.5)
	titre.outline_modulate = Color(0.1, 0.03, 0.05)
	titre.position = Vector3(0.0, HAUT + 0.5, 0.12)
	add_child(titre)


# --- Ses petits dessins ----------------------------------------------------------------------

# Un anneau plat (face avant et ses deux bords), autour du centre de la roue.
func _anneau(etabli: FormesDecor, dedans: float, dehors: float, avant: float,
		couleur: Color) -> void:
	var pas := 60
	for i in pas:
		var a := TAU * i / pas
		var b := TAU * (i + 1) / pas
		var u := Vector3(cos(a), sin(a), 0.0)
		var v := Vector3(cos(b), sin(b), 0.0)
		var devant := Vector3.BACK * avant
		var fond := Vector3.FORWARD * 0.1
		etabli.carre(u * dedans + devant, v * dedans + devant, v * dehors + devant,
			u * dehors + devant, Vector3.BACK, couleur)
		etabli.carre(u * dehors + devant, v * dehors + devant, v * dehors + fond, u * dehors + fond,
			u + v, couleur.darkened(0.25))
		etabli.carre(u * dedans + devant, v * dedans + devant, v * dedans + fond, u * dedans + fond,
			-(u + v), couleur.darkened(0.25))


func _demi_lune(demi_largeur: float, hauteur: float) -> PackedVector2Array:
	var dessin := PackedVector2Array()
	for i in 25:
		var angle := PI * i / 24.0
		dessin.append(Vector2(cos(angle) * demi_largeur, sin(angle) * hauteur))
	return dessin


func _etoile(branches: int, grand: float, petit: float) -> PackedVector2Array:
	var dessin := PackedVector2Array()
	for i in branches * 2:
		var rayon := grand if i % 2 == 0 else petit
		var angle := TAU * i / (branches * 2) + PI / 2.0
		# Une branche sur deux est plus courte.
		if i % 4 == 2:
			rayon *= 0.68
		dessin.append(Vector2(cos(angle), sin(angle)) * rayon)
	return dessin
