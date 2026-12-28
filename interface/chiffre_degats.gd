# chiffre_degats.gd
# Un chiffre qui saute au-dessus d'un personnage touché, puis retombe. (Label3D : un texte placé
# dans le monde 3D.) Depuis l'étape 485 (demande du 23/12/2026), il ÉCLATE :
# - il surgit trop gros, reprend sa taille, saute d'un côté, retombe et disparaît en rétrécissant ;
# - un COUP (reçu ou donné) saute haut ; les petits dégâts qui se répètent (brûlure, soins...)
#   font un tout petit saut, pour que l'écran reste lisible ;
# - un gros coup sans élément devient doré, et un TRÈS gros coup a sa propre forme : une étoile
#   effilée s'ouvre derrière lui ;
# - un TEXTE (« Immunisé », « Bloqué »...) monte tout droit, sans sauter.
# Étape 517 (demande du 24/12/2026) : un coup donné a la couleur de son ÉLÉMENT (feu : orange,
# eau : bleu...). Deux éléments : le chiffre a la couleur du premier, son contour celle du second.
class_name ChiffreDegats
extends Label3D

const DUREE: float = 0.8
## Où l'on en est (0 = début, 1 = fin) quand il a fini de grossir, quand il a repris sa taille, et
## quand il commence à rétrécir pour disparaître.
const FIN_DU_GONFLEMENT: float = 0.1
const TAILLE_REPRISE: float = 0.28
const DEBUT_DU_RETRAIT: float = 0.8
## Sa taille au plus gros du surgissement : un petit coup, puis un très gros.
const GONFLEMENT: float = 1.3
const GONFLEMENT_MAX: float = 1.75
## Le saut d'un coup : hauteur (m), distance sur le côté (m), et moment du plus haut (0 à 1).
const HAUTEUR_SAUT: float = 0.75
const ECART_SAUT: float = 0.85
const SOMMET_DU_SAUT: float = 0.36
## Les petits dégâts qui se répètent sautent moins : cette part du saut d'un coup.
const PART_PETIT_SAUT: float = 0.4
## Un texte monte de cette hauteur (m).
const MONTEE_TEXTE: float = 0.8
# Taille du texte : normale jusqu'à DEGATS_NORMAUX, puis de plus en plus grande, jusqu'à
# TAILLE_MAX fois plus grande pour DEGATS_ENORMES ou plus (les gros coups se voient).
const TAILLE_POLICE: int = 48
const TAILLE_BLOQUE: int = 92
const DEGATS_NORMAUX: float = 20.0
const DEGATS_ENORMES: float = 150.0
const TAILLE_MAX: float = 2.2
## Un coup sans élément (blanc) devient de plus en plus doré quand il est gros.
const COULEUR_GROS_COUP: Color = Color(1.0, 0.85, 0.54)
## À partir de ces dégâts, l'étoile s'ouvre derrière le chiffre ; sa demi-largeur (m) ; et pas deux
## étoiles à moins de ce temps (ms) l'une de l'autre (attaques à plusieurs frappes).
const DEGATS_ETOILE: float = 100.0
const TAILLE_ETOILE: float = 2.3
const ECART_ETOILES: int = 180
## La couleur d'un élément est un peu éclaircie, pour rester lisible sur un sol sombre ; le
## contour (noir d'habitude) prend la couleur du 2e élément, assombrie.
const PART_DE_BLANC: float = 0.18
const CONTOUR_ASSOMBRI: float = 0.5
const COULEUR_CONTOUR: Color = Color.BLACK
const COULEUR_ETOILE: Color = Color(1.0, 0.55, 0.12)
## Taille de police VRAIMENT utilisée (une seule) : la taille voulue se fait en agrandissant le
## dessin (pixel_size). Godot garde en mémoire les lettres de chaque taille de police utilisée,
## pour toujours : avec une taille par montant de dégâts, la mémoire montait sans fin pendant
## les combats, et l'iPhone rechargeait la page vers le 3e monde (étape 325).
const POLICE_UNIQUE: int = 64
const TAILLE_POINT: float = 0.01

## Au plus ce nombre de chiffres à la fois (étape 249 : dans une salle pleine, avec les
## brûlures et les coups multiples, des dizaines de textes 3D ralentissaient le jeu) : au-delà,
## le plus ancien s'efface tout de suite.
const NOMBRE_MAX: int = 24

# Les chiffres affichés en ce moment, du plus ancien au plus récent. (Array[Node] et pas
# Array[ChiffreDegats] : jamais de liste de son propre type dans un script, voir CLAUDE.md.)
static var en_vol: Array[Node] = []
# Un chiffre saute à droite, le suivant à gauche : ils ne se cachent pas l'un l'autre.
static var prochain_cote: float = 1.0
static var derniere_etoile: int = -100000
# Le contour du prochain chiffre (noir, sauf pour un coup à deux éléments).
static var couleur_du_contour: Color = COULEUR_CONTOUR
# La forme de l'étoile (une seule pour tout le jeu).
static var forme_etoile: ArrayMesh = null

var taille_police: int = TAILLE_POLICE
# Le saut (en part de celui d'un coup ; 0 = un texte, qui monte tout droit) et son côté.
var saut: float = 0.0
var cote: float = 1.0
# Sa force : 0 = dégâts normaux, 1 = dégâts énormes.
var force: float = 0.0
var depart: Vector3 = Vector3.ZERO
var etoile: MeshInstance3D = null


# « static » : on appelle cette fonction sur la classe elle-même, sans avoir
# besoin d'un chiffre déjà existant : ChiffreDegats.afficher(ennemi, 10, Color.WHITE)
# Plus le montant est gros, plus le chiffre est grand (dégâts faits ou reçus).
# « coup » : c'est un vrai coup (il saute haut, et peut avoir son étoile), pas une brûlure.
static func afficher(cible: Node3D, montant: float, couleur: Color, coup: bool = false) -> void:
	var ecart := DEGATS_ENORMES - DEGATS_NORMAUX
	var avancement := clampf((montant - DEGATS_NORMAUX) / ecart, 0.0, 1.0)
	var chiffre := _nouveau(cible, str(roundi(montant)))
	chiffre.taille_police = roundi(TAILLE_POLICE * lerpf(1.0, TAILLE_MAX, avancement))
	chiffre.modulate = couleur
	if couleur == Color.WHITE:
		chiffre.modulate = couleur.lerp(COULEUR_GROS_COUP, avancement)
	chiffre.force = avancement
	chiffre.saut = 1.0 if coup else PART_PETIT_SAUT
	prochain_cote = -prochain_cote
	chiffre.cote = prochain_cote * randf_range(0.6, 1.0)
	_lancer(chiffre, cible)
	var maintenant := Time.get_ticks_msec()
	if coup and montant >= DEGATS_ETOILE and maintenant - derniere_etoile > ECART_ETOILES:
		derniere_etoile = maintenant
		chiffre.ouvrir_l_etoile()


# Un coup donné par le héros ou un allié : le chiffre prend la couleur de l'élément du coup.
static func afficher_coup(cible: Node3D, coup: Coup) -> void:
	var couleur := Color.WHITE
	if not coup.elements.is_empty():
		couleur = coup.elements[0].couleur.lerp(Color.WHITE, PART_DE_BLANC)
	couleur_du_contour = COULEUR_CONTOUR
	if coup.elements.size() > 1:
		couleur_du_contour = coup.elements[1].couleur.darkened(CONTOUR_ASSOMBRI)
	afficher(cible, coup.degats, couleur, true)
	couleur_du_contour = COULEUR_CONTOUR


# Même chose avec un texte quelconque (par exemple « Immunisé »). Elle rend le texte affiché, pour
# qui voudrait le retirer avant la fin.
static func afficher_texte(
	cible: Node3D, texte: String, couleur: Color, taille: int = TAILLE_POLICE
) -> ChiffreDegats:
	var chiffre := _nouveau(cible, texte)
	chiffre.taille_police = taille
	chiffre.modulate = couleur
	_lancer(chiffre, cible)
	return chiffre


# Le mot « Bloqué » (étape 578, demande du 28/12/2026) : plus gros que les autres textes, pour qu'on
# voie tout de suite que le coup n'a rien fait. Tout nouvel ennemi protégé passe par ici.
static func afficher_bloque(cible: Node3D, couleur: Color, texte: String = "Bloqué") -> void:
	afficher_texte(cible, texte, couleur.lerp(Color.WHITE, 0.25), TAILLE_BLOQUE)


# Un nouveau chiffre, pas encore dans la salle (le plus ancien laisse sa place s'il y en a trop).
static func _nouveau(cible: Node3D, texte: String) -> ChiffreDegats:
	while en_vol.size() >= NOMBRE_MAX:
		var ancien: Node = en_vol.pop_front()
		if is_instance_valid(ancien):
			ancien.queue_free()
	var chiffre := ChiffreDegats.new()
	en_vol.append(chiffre)
	chiffre.text = texte
	chiffre.outline_modulate = couleur_du_contour
	# top_level : le chiffre ne suit pas les mouvements de son parent.
	chiffre.top_level = true
	# (Un ennemi en l'air : au-dessus de lui, là où il est.)
	var haut := 2.2 + ProjectionEnnemi.hauteur_de(cible as Ennemi)
	chiffre.depart = cible.global_position + Vector3(randf_range(-0.3, 0.3), haut, 0.0)
	return chiffre


# On l'ajoute à la salle (et pas à la cible, qui peut disparaître).
static func _lancer(chiffre: ChiffreDegats, cible: Node3D) -> void:
	var salle: Node = cible.get_tree().current_scene
	if salle == null:
		salle = cible.get_parent()
	chiffre.position = chiffre.depart
	chiffre.scale = Vector3.ONE * 0.3
	salle.add_child(chiffre)
	chiffre.animer()


func _ready() -> void:
	billboard = BaseMaterial3D.BILLBOARD_ENABLED  # toujours tourné vers la caméra
	no_depth_test = true  # visible même derrière un mur
	font = StyleVerre.police_titres()
	font_size = POLICE_UNIQUE
	outline_size = roundi(10.0 * POLICE_UNIQUE / TAILLE_POLICE)
	# La taille à l'écran = font_size × pixel_size : même résultat qu'avant, police unique.
	pixel_size = TAILLE_POINT * taille_police / POLICE_UNIQUE
	# Il est animé hors du rythme de la physique : on ne le lisse pas.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _exit_tree() -> void:
	en_vol.erase(self)


func animer() -> void:
	# Un « tween » fait avancer une valeur en douceur : ici, _avancer reçoit 0, puis... jusqu'à 1.
	var animation := create_tween()
	animation.tween_method(_avancer, 0.0, 1.0, DUREE)
	animation.tween_callback(queue_free)


# Sa place et sa taille à ce moment de son vol (0 = début, 1 = fin).
# (On change « scale », jamais la transparence : changer la couleur d'un texte 3D oblige Godot à
# refaire tout son dessin à chaque image.)
func _avancer(t: float) -> void:
	if saut > 0.0:
		# Une cloche : elle monte jusqu'au sommet, puis redescend plus bas que son départ.
		var ecart := (t - SOMMET_DU_SAUT) / SOMMET_DU_SAUT
		var hauteur := HAUTEUR_SAUT * saut * (1.0 - ecart * ecart)
		position = depart + Vector3(cote * ECART_SAUT * saut * t, hauteur, 0.0)
	else:
		position = depart + Vector3.UP * MONTEE_TEXTE * (1.0 - (1.0 - t) * (1.0 - t))
	scale = Vector3.ONE * maxf(_taille_a(t), 0.01)
	if etoile != null:
		_animer_l_etoile(t)


# Il surgit (0,3 → trop gros), reprend sa taille, puis rétrécit à la fin.
func _taille_a(t: float) -> float:
	var gros := lerpf(GONFLEMENT, GONFLEMENT_MAX, force)
	if t < FIN_DU_GONFLEMENT:
		return lerpf(0.3, gros, t / FIN_DU_GONFLEMENT)
	if t < TAILLE_REPRISE:
		var avance := (t - FIN_DU_GONFLEMENT) / (TAILLE_REPRISE - FIN_DU_GONFLEMENT)
		return lerpf(gros, 1.0, 1.0 - (1.0 - avance) * (1.0 - avance))
	if t > DEBUT_DU_RETRAIT:
		var reste := (1.0 - t) / (1.0 - DEBUT_DU_RETRAIT)
		return reste * reste * (3.0 - 2.0 * reste)
	return 1.0


# --- L'étoile d'un très gros coup ------------------------------------------------------

# Une étoile à quatre branches effilées, derrière le chiffre : elle s'ouvre d'un coup, puis se
# referme en s'étirant sur les côtés.
func ouvrir_l_etoile() -> void:
	etoile = MeshInstance3D.new()
	etoile.mesh = _etoile_partagee()
	etoile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	etoile.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	etoile.scale = Vector3.ONE * 0.01
	add_child(etoile)


func _animer_l_etoile(t: float) -> void:
	# (Le chiffre grossit et rétrécit : on compense, l'étoile a sa propre taille.)
	var ouverture := minf(t / 0.09, 1.0)
	var fermeture := clampf(1.0 - (t - 0.16) / 0.3, 0.0, 1.0)
	etoile.visible = fermeture > 0.0
	var taille := TAILLE_ETOILE * ouverture / maxf(scale.x, 0.01)
	etoile.scale = Vector3(
		maxf(taille * lerpf(1.35, 1.0, fermeture), 0.01),
		maxf(taille * fermeture, 0.01), 1.0
	)


# La forme : le cœur presque blanc, des creux dorés, des pointes orange. Un seul dessin, un seul
# matériau, partagés par toutes les étoiles.
static func _etoile_partagee() -> ArrayMesh:
	if forme_etoile != null:
		return forme_etoile
	var points := PackedVector3Array()
	var couleurs := PackedColorArray()
	var branches := 8
	for i in branches:
		for angle_et_rang: int in [i, i + 1]:
			var angle := TAU * angle_et_rang / branches
			var pointe := angle_et_rang % 2 == 0
			# Les pointes de gauche et de droite sont plus longues que celles du haut et du bas.
			var longueur := (1.0 if absf(cos(angle)) > 0.5 else 0.68) if pointe else 0.3
			points.append(Vector3(cos(angle), sin(angle), 0.0) * longueur)
			couleurs.append(COULEUR_ETOILE if pointe else COULEUR_GROS_COUP)
		points.append(Vector3.ZERO)
		couleurs.append(Color(1.0, 0.97, 0.85))
	var tableaux := []
	tableaux.resize(Mesh.ARRAY_MAX)
	tableaux[Mesh.ARRAY_VERTEX] = points
	tableaux[Mesh.ARRAY_COLOR] = couleurs
	forme_etoile = ArrayMesh.new()
	forme_etoile.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tableaux)
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.vertex_color_use_as_albedo = true
	materiau.vertex_color_is_srgb = true
	materiau.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	materiau.billboard_keep_scale = true
	materiau.cull_mode = BaseMaterial3D.CULL_DISABLED
	materiau.no_depth_test = true
	# Dessinée avant les lettres (0) et leur contour (-1) : elle reste derrière.
	materiau.render_priority = -2
	forme_etoile.surface_set_material(0, materiau)
	GardeMateriaux.garder(materiau)
	return forme_etoile
