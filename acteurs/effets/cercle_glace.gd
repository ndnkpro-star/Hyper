# cercle_glace.gd
# Le CERCLE DE GLACE de la Valseuse de givre (étape 636, idée du 30/12/2026) : le rempart qu'elle
# trace en patinant pendant sa Ronde de glace (RondeDeGlace), et derrière lequel elle s'enferme.
# C'est une FrappeAuSol qui dure :
# - son « annonce » : le rond s'allume au sol, puis les blocs de glace sortent l'un après l'autre,
#   juste derrière elle. Le héros qui est dedans est doucement poussé dehors ;
# - sa « frappe » : le cercle est fermé, plus rien n'entre (ni le héros, ni ses tirs).
# RIEN ne le casse (ni les coups, ni le feu) : « Bloqué ». Chaque danseuse vaincue en fissure un
# quart (fissurer), et la dernière le fait voler en éclats (se_briser).
# Coop : chaque téléphone a sa copie ; elle suit la Valseuse, dont l'état dit où en est la ronde.
class_name CercleDeGlace
extends FrappeAuSol

const GROUPE: StringName = &"cercles_glace"
const COULEUR := Color(0.72, 0.9, 1.0)
const COULEUR_FISSUREE := Color(0.95, 0.99, 1.0)
const SCENE_BRIS: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
## Les blocs du rempart, les cristaux plantés entre eux, et les quarts (un par danseuse).
const BLOCS: int = 28
const CRISTAUX: int = 21
const QUARTS: int = 4
const HAUTEUR: float = 1.7
const EPAISSEUR: float = 0.45
# Pendant qu'il se trace, ce nombre de blocs sort de terre en même temps.
const BLOCS_QUI_MONTENT: float = 3.0
# Il reste debout tant que les danseuses sont là.
const SANS_FIN: float = 99999.0
# Le héros est gardé à cette distance (m) au-delà du cercle, poussé à cette vitesse (m/s) ; une fois
# le cercle fermé, celui qui est resté dedans est sorti plus vite.
const MARGE_DEHORS: float = 0.75
const VITESSE_DEHORS: float = 7.0
const VITESSE_SORTIE: float = 16.0
# Au-dessus de cette hauteur (m), le héros passe par les airs : on le laisse faire.
const HAUTEUR_LIBRE: float = 1.2
const DUREE_ECLATS: float = 0.55
const INTERVALLE_BLOQUE: float = 0.35

static var _materiau: StandardMaterial3D = null

## Là où elle commence à patiner (radians), et le sens (1 ou -1).
var angle_depart: float = 0.0
var sens: float = 1.0

var quarts_debout: int = QUARTS
var ferme: bool = false
var brise: bool = false
var avancement: float = 0.0
var temps_brise: float = 0.0
var temps_avant_bloque: float = 0.0
# Où en est l'affaissement de chaque quart fissuré (0 = intact, 1 = affaissé).
var affaissement := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var corps_cercle: StaticBody3D = null
var blocs: MultiMesh = null
var cristaux: MultiMesh = null
# Le modèle de l'atelier 3D (null : les blocs et les cristaux dessinés ici le remplacent).
var rempart: RempartDeGlace = null


func _init() -> void:
	scene_impact = null
	visible_pendant_attente = true
	duree_effacement = SANS_FIN
	couleur = COULEUR


func _ready() -> void:
	super()
	add_to_group(GROUPE)
	# La portée des coups du héros compte l'épaisseur du cercle.
	set_meta(Attaque.META_RAYON, rayon)
	_creer_la_glace()
	_dessiner()


func reglages_coop() -> Dictionary:
	return {"angle": angle_depart, "sens": sens}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	angle_depart = float(reglages.get("angle", angle_depart))
	sens = float(reglages.get("sens", sens))


func _physics_process(delta: float) -> void:
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	if brise:
		temps_brise += delta
		_dessiner()
		if temps_brise >= DUREE_ECLATS:
			queue_free()
		return
	super(delta)
	_garder_dehors(delta)
	if ferme:
		_suivre_la_valseuse()
		_affaisser(delta)


# Les blocs sortent de terre l'un après l'autre, derrière elle.
func _pendant_l_annonce(ecoule: float) -> void:
	avancement = clampf(ecoule / maxf(delai, 0.01), 0.0, 1.0)
	_dessiner()


# Le cercle se ferme : il devient solide (un cylindre plein : personne ne peut être dedans).
func _frapper() -> void:
	super()
	avancement = 1.0
	_dessiner()
	ferme = true
	disque.visible = false
	remplissage.visible = false
	var patinoire := MateriauZone.new().part(rayon)
	patinoire.pleine = 0.3
	patinoire.albedo_color = Color(COULEUR, 0.32)
	_creer_disque(0.03, patinoire)
	var forme := CylinderShape3D.new()
	forme.radius = rayon + EPAISSEUR / 2.0
	forme.height = 3.0
	var collision := CollisionShape3D.new()
	collision.shape = forme
	collision.position.y = forme.height / 2.0
	corps_cercle = StaticBody3D.new()
	corps_cercle.name = "CercleDeGlace"
	corps_cercle.add_child(collision)
	add_child(corps_cercle)
	add_to_group(GROUPE_FRAPPABLES)
	var elle := _la_valseuse()
	if elle != null:
		elle.add_collision_exception_with(corps_cercle)


# Un coup du héros : il ne lui fait rien.
func frapper(_attaque_recue: Attaque, _partie: int = -1) -> void:
	if brise or temps_avant_bloque > 0.0:
		return
	temps_avant_bloque = INTERVALLE_BLOQUE
	ChiffreDegats.afficher_bloque(self, COULEUR)


# Un tir du héros s'écrase sur ce corps : si c'est le cercle, il le bloque.
static func bloquer(corps_touche: Node3D) -> void:
	var cercle := corps_touche.get_parent() as CercleDeGlace if corps_touche != null else null
	if cercle != null:
		cercle.frapper(null)


## Il ne reste que « restantes » danseuses : autant de quarts tiennent encore debout.
func fissurer(restantes: int) -> void:
	if brise or restantes >= quarts_debout:
		return
	if rempart != null:
		for quart in range(maxi(restantes, 0), quarts_debout):
			rempart.fissurer(quart)
	quarts_debout = maxi(restantes, 0)
	if quarts_debout > 0:
		ChiffreDegats.afficher_texte(self, "Fissuré !", COULEUR)
		Ressenti.secouer(0.25)


## La dernière danseuse est vaincue : il vole en éclats.
func se_briser() -> void:
	if brise:
		return
	brise = true
	if rempart != null:
		rempart.eclater()
	remove_from_group(GROUPE)
	remove_from_group(GROUPE_FRAPPABLES)
	if corps_cercle != null:
		corps_cercle.queue_free()
		corps_cercle = null
	var milieu := global_position + Vector3.UP * 0.9
	EffetPonctuel.creer(SCENE_BRIS, get_parent(), milieu, rayon * 1.3, COULEUR)
	DisqueExplosion.afficher(get_parent(), global_position + Vector3.UP * 0.05, rayon * 1.5, COULEUR)
	Ressenti.quand_explosion()


# --- Personne dedans ------------------------------------------------------------------------

# Le héros de CET appareil et ses alliés sont repoussés hors du cercle (comme par le blizzard).
func _garder_dehors(delta: float) -> void:
	var limite := rayon + MARGE_DEHORS
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var quelqu_un := noeud as CharacterBody3D
			if quelqu_un == null or quelqu_un is JoueurDistant:
				continue
			var vers := quelqu_un.global_position - global_position
			if vers.y > HAUTEUR_LIBRE:
				continue
			vers.y = 0.0
			var distance := vers.length()
			if distance >= limite:
				continue
			vers = vers / distance if distance > 0.05 else Vector3.BACK
			var heros := quelqu_un as Joueur
			if heros != null and not ferme:
				# (Son recul diminue tout seul : on le compense, voir BlizzardValseuse.pousser.)
				var manque := clampf(VITESSE_DEHORS - heros.recul.dot(vers), 0.0, VITESSE_DEHORS)
				heros.recul += vers * (manque + Joueur.FREINAGE_RECUL * delta)
			elif distance < rayon or not ferme:
				var pas := minf(VITESSE_SORTIE * delta, limite - distance)
				quelqu_un.global_position += vers * pas


# --- Coop : la copie d'un téléphone ----------------------------------------------------------

func _la_valseuse() -> ValseuseGivre:
	if is_instance_valid(source):
		return source as ValseuseGivre
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		if noeud is ValseuseGivre:
			return noeud as ValseuseGivre
	return null


# (Seule, ou sur le serveur, c'est la ronde elle-même qui le fissure et le brise.)
func _suivre_la_valseuse() -> void:
	if is_instance_valid(source):
		return
	var elle := _la_valseuse()
	if elle == null or elle.ronde.phase == RondeDeGlace.Phase.AUCUNE:
		se_briser()
	else:
		fissurer(elle.ronde.restantes)


# --- Ce qu'on voit --------------------------------------------------------------------------

func _affaisser(delta: float) -> void:
	var change := false
	for quart in range(quarts_debout, QUARTS):
		if affaissement[quart] < 1.0:
			affaissement[quart] = minf(affaissement[quart] + delta * 4.0, 1.0)
			change = true
	if change:
		_dessiner()


# Deux dessins seulement pour tout le cercle : les blocs, et les cristaux.
func _creer_la_glace() -> void:
	rempart = RempartDeGlace.creer(self, angle_depart, sens)
	if rempart != null:
		return
	if _materiau == null:
		_materiau = StandardMaterial3D.new()
		_materiau.albedo_color = Color(1.0, 1.0, 1.0, 0.84)
		_materiau.vertex_color_use_as_albedo = true
		_materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiau.emission_enabled = true
		_materiau.emission = Color(0.35, 0.6, 0.85)
		_materiau.emission_energy_multiplier = 0.35
		StyleToon.rendre_toon(_materiau)
		GardeMateriaux.garder(_materiau)
	var bloc := BoxMesh.new()
	bloc.size = Vector3(TAU * rayon / BLOCS * 1.08, HAUTEUR, EPAISSEUR)
	var cristal := PrismMesh.new()
	cristal.size = Vector3(0.5, HAUTEUR * 1.35, 0.4)
	blocs = _creer_un_lot(bloc, BLOCS)
	cristaux = _creer_un_lot(cristal, CRISTAUX)


func _creer_un_lot(forme: Mesh, nombre: int) -> MultiMesh:
	var lot := MultiMesh.new()
	lot.transform_format = MultiMesh.TRANSFORM_3D
	lot.use_colors = true
	lot.mesh = forme
	lot.instance_count = nombre
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = lot
	instance.material_override = _materiau
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return lot


func _dessiner() -> void:
	if rempart != null:
		if not ferme and not brise:
			rempart.avancer(avancement)
		return
	for i in BLOCS:
		# (Un peu d'irrégularité, toujours la même : hauteur et penché de chaque bloc.)
		var hasard := sin(i * 2.4)
		_poser_un_morceau(blocs, i, BLOCS, HAUTEUR, 0.86 + 0.16 * hasard, 0.07 * hasard, 0.0)
	for i in CRISTAUX:
		var hasard := sin(i * 4.1 + 1.0)
		var penche := 0.24 + 0.14 * hasard
		_poser_un_morceau(cristaux, i, CRISTAUX, HAUTEUR * 1.35, 0.78 + 0.3 * hasard, penche, 0.16)


# « penche » : vers l'extérieur (radians) ; « ecart » : à cette distance (m) en dehors du cercle.
func _poser_un_morceau(lot: MultiMesh, numero: int, nombre: int, haut: float, taille: float,
		penche: float, ecart: float) -> void:
	var part := (numero + 0.5) / nombre
	var angle := angle_depart + sens * TAU * part
	var dehors := Vector3(cos(angle), 0.0, sin(angle))
	var le_long := Vector3(-dehors.z, 0.0, dehors.x)
	# Sorti de terre : de 0,02 (une ligne de givre au sol) à 1.
	var sortie := clampf((avancement - part) * BLOCS / BLOCS_QUI_MONTENT + avancement, 0.02, 1.0)
	var affaisse := affaissement[mini(int(part * QUARTS), QUARTS - 1)]
	var eclats := clampf(temps_brise / DUREE_ECLATS, 0.0, 1.0)
	var hauteur := taille * sortie * (1.0 - 0.45 * affaisse)
	var angle_penche := penche + 0.22 * affaisse + 1.3 * eclats
	var base := Basis(le_long, Vector3.UP, -dehors).rotated(le_long, -angle_penche)
	base = base * Basis.from_scale(Vector3(1.0, hauteur, 1.0) * maxf(1.0 - eclats, 0.01))
	var pied := dehors * (rayon + ecart + 1.8 * eclats)
	lot.set_instance_transform(numero, Transform3D(base, pied + base * Vector3.UP * haut / 2.0))
	lot.set_instance_color(numero, COULEUR.lerp(COULEUR_FISSUREE, maxf(affaisse, eclats)))
