# coups_elementaires.gd
# Les COUPS IMPRÉGNÉS D'UN ÉLÉMENT (atelier 3D, point 12 du 28/12/2026) : pendant un coup de
# l'arme qui porte un élément, l'élément s'enroule autour de la lame, du poing ou du pied (niveau
# 1 : l'enveloppe) ;
# au niveau 2, il laisse aussi derrière lui le sillage du coup.
# - Le héros : CoupsElementaires.poser(joueur) une fois ; ensuite il regarde tout seul le coup en
# cours (joueur/Combat).
# - Un projectile de l'arme : CoupsElementaires.habiller(projectile), dans son _ready().
# - Le niveau : 0 = rien, 1 = l'enveloppe, 2 et plus = l'enveloppe et le sillage. Sans réglage : 1.
# Il passe à 2 dès que le joueur prend une carte d'élément du COMBO (« Combo de feu 1 »...), pour
# toute la partie : BonusElement.appliquer appelle allumer_le_sillage() (étape 603).
class_name CoupsElementaires
extends Node

const FORMES: PackedScene = preload("elements_coups.glb")
const MATIERE: Shader = preload("element_coup.gdshader")
const NIVEAU: StringName = &"maitrise_elementaire"
const ELEMENTS: PackedStringArray = ["feu", "foudre", "eau", "vent"]
## Un coup peut porter plusieurs éléments : on en montre deux au plus. Au niveau 1 : deux
## enveloppes, l'une autour de l'autre ; ensuite : l'enveloppe du dernier reçu, le sillage de
## l'autre.
const ELEMENTS_MAX: int = 2
const ALLUMAGE: float = 0.07
const EXTINCTION: float = 0.12
## L'enveloppe d'une lame est dessinée pour une lame de 0,75 m.
const LAME: float = 0.75
const DEMI_LARGEUR: float = 0.30
## Ces projectiles ont déjà leurs effets à eux, ou sont posés au sol.
const SANS_ENVELOPPE: PackedStringArray = [
	"onde_tranchante", "piege_kunai", "parchemin_explosif", "buche_substitution"
]
## La taille de l'élément autour d'un projectile (étape 622, demande du 30/12/2026 : il était deux
## fois trop gros, on ne voyait plus le kunai).
const TAILLE_DES_TIRS: float = 0.5
## La taille du héros pour laquelle tout est dessiné (l'échelle du chevalier dans le jeu).
const TAILLE_DU_HEROS: float = 0.82

# Ce qui frappe dans chaque animation à mains nues (le reste : le poing droit). « d » et « g » :
# droit, gauche.
const QUI_FRAPPE: Dictionary = {
	"Taijutsu_Pied": ["pied_d"],
	"Taijutsu_Pied_Volant": ["pied_d"],
	"Taijutsu_Balayage": ["pied_d"],
	"Taijutsu_Retourne": ["pied_d"],
	"Taijutsu_Rush_Coup": ["pied_d"],
	"Taijutsu_Bicyclette": ["pied_d", "pied_g"],
	"Taijutsu_Lotus_Fin": ["pied_d", "pied_g"],
	"Taijutsu_Double_Jab": ["poing_d", "poing_g"],
	"Taijutsu_Rafale": ["poing_d", "poing_g"],
	"Taijutsu_Charge_Tigre": ["poing_d", "poing_g"],
	"Taijutsu_Foo_Fighter": ["poing_d", "poing_g"],
	"Taijutsu_Prise": ["poing_d", "poing_g"],
	"Taijutsu_Prise_Lancer": ["poing_d", "poing_g"],
	"Taijutsu_Ippon": ["poing_d", "poing_g"],
}
# Où ils sont : l'os, puis le point dans les axes de l'os (squelette du chevalier).
const MORCEAUX: Dictionary = {
	"lame": [&"handslot.r", Vector3(0.0, 0.62, 0.0), Vector3(0.0, 1.42, 0.0)],
	"poing_d": [&"hand.r", Vector3(0.0, 0.073, 0.0)],
	"poing_g": [&"hand.l", Vector3(0.0, 0.073, 0.0)],
	"pied_d": [&"foot.r", Vector3(0.0, 0.185, -0.098)],
	"pied_g": [&"foot.l", Vector3(0.0, 0.185, -0.098)],
}

static var _maillages: Dictionary = {}

var joueur: Node3D = null
var combat: Node = null
var squelette: Skeleton3D = null
var coup: Attaque = null
var geste: String = ""
var allume: bool = false
# Les morceaux déjà préparés : {"lame:feu:0:eau": Morceau} (la lame, enveloppe de feu, sillage
# d'eau)
var morceaux: Dictionary = {}


# Un morceau du corps (ou la lame) et un élément : son enveloppe, son sillage, où il était à
# l'image d'avant.
class Morceau:
	var nom: String
	var os: int = -1
	var enveloppe: MeshInstance3D
	var sillage: SillageElement
	var presence: float = 0.0
	var actif: bool = false
	var avant := Vector3.ZERO
	var sens := Vector3.FORWARD
	var connu: bool = false
	var gros: float = 1.0


static func poser(heros: Node3D) -> CoupsElementaires:
	var coups := CoupsElementaires.new()
	coups.name = "CoupsElementaires"
	coups.joueur = heros
	coups.combat = heros.get_node("Combat")
	heros.add_child(coups)
	return coups


static func niveau_de(qui: Node) -> int:
	return int(qui.get_meta(NIVEAU, 1)) if qui != null and is_instance_valid(qui) else 1


## Le joueur vient de prendre une carte d'élément du combo : ses coups laissent un sillage.
static func allumer_le_sillage(heros: Node) -> void:
	heros.set_meta(NIVEAU, maxi(niveau_de(heros), 2))


## Les noms des éléments d'une attaque que l'atelier sait dessiner (le dernier reçu d'abord, deux
## au plus). « heros » : un élément retiré de son arme (le feu, avec le Blaster) ne se voit pas.
static func noms_des_elements(attaque: Attaque, heros: Node = null) -> PackedStringArray:
	var noms := PackedStringArray()
	var retires: Array[Element] = []
	if heros is Joueur:
		retires = (heros as Joueur).elements_retires_de_l_arme
	for k in range(attaque.elements.size() - 1, -1, -1):
		if attaque.elements[k] in retires:
			continue
		var nom := attaque.elements[k].resource_path.get_file().get_basename()
		if nom in ELEMENTS and not nom in noms and noms.size() < ELEMENTS_MAX:
			noms.append(nom)
	return noms


## Une forme de l'atelier (« enveloppe_coup_feu »...), avec sa matière à elle.
static func forme(nom: String, fuite: Vector3) -> MeshInstance3D:
	if _maillages.is_empty():
		var scene := FORMES.instantiate()
		for trouve in scene.find_children("*", "MeshInstance3D", true, false):
			_maillages[String(trouve.name)] = (trouve as MeshInstance3D).mesh
		scene.free()
	var objet := MeshInstance3D.new()
	objet.mesh = _maillages[nom] as Mesh
	objet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	objet.lod_bias = 100.0
	var matiere := ShaderMaterial.new()
	matiere.shader = MATIERE
	matiere.set_shader_parameter("fuite", fuite)
	matiere.set_shader_parameter("decalage", randf() * 10.0)
	objet.material_override = matiere
	return objet


## Un projectile lancé par l'arme du héros : l'élément l'enveloppe, et sa traînée le suit au
## niveau 2.
static func habiller(projectile: Projectile) -> void:
	# (partie = -1 : une goutte, une orbe... : pas un coup de l'arme.)
	if projectile.groupe_cibles != &"ennemis" or projectile.partie < 0:
		return
	if projectile.par_sort or projectile.attaque == null or not projectile.source is Joueur:
		return
	if projectile.scene_file_path.get_file().get_basename() in SANS_ENVELOPPE:
		return
	var niveau := niveau_de(projectile.source)
	var noms := noms_des_elements(projectile.attaque, projectile.source)
	if niveau < 1 or noms.is_empty():
		return
	var zone := projectile.get_node_or_null("Zone") as CollisionShape3D
	var rayon := 0.3
	if zone != null and zone.shape is SphereShape3D:
		rayon = (zone.shape as SphereShape3D).radius * zone.scale.x
	var taille := clampf(rayon / 0.3, 0.7, 2.5) * TAILLE_DES_TIRS
	for k in 1 if niveau >= 2 else noms.size():
		var gros := taille * (1.0 if k == 0 else 1.25)
		var enveloppe := forme("enveloppe_coup_" + noms[k], Vector3.UP)
		# (Le projectile regarde vers -Z ; l'enveloppe part vers +Y : on la couche vers l'arrière.)
		enveloppe.basis = Basis(Vector3.RIGHT, PI / 2.0).scaled(Vector3.ONE * gros * 1.1)
		projectile.add_child(enveloppe)
		if niveau >= 2:
			var trainee := forme("sillage_tir_" + noms[-1], Vector3.BACK)
			trainee.scale = Vector3(gros, gros, gros * 0.05)
			projectile.add_child(trainee)
			# (Elle s'allonge pendant le premier dixième de seconde : elle ne sort pas dans le dos du héros.)
			trainee.create_tween().tween_property(trainee, "scale", Vector3.ONE * gros, 0.12)


func _process(delta: float) -> void:
	var attaque: Attaque = combat.attaque_en_cours
	# (3 = RECUPERATION, dans l'enum Etat de combat_joueur.gd. L'arme de jet : ce sont ses
	# projectiles qui portent l'élément.)
	var en_coup := (
		attaque != null and int(combat.etat) in [1, 2] and String(combat.arme.identifiant) != "jet"
	)
	if en_coup and (not allume or attaque != coup or _geste_en_cours() != geste):
		_allumer(attaque)
	elif not en_coup and allume:
		allume = false
		for morceau: Morceau in morceaux.values():
			morceau.actif = false
	for morceau: Morceau in morceaux.values():
		if morceau.actif or morceau.presence > 0.0:
			_suivre(morceau, delta)


# L'animation que joue le héros : plusieurs coups du Taijutsu en changent en cours de route.
func _geste_en_cours() -> String:
	var modele: Node = joueur.get("modele_anime")
	return String(modele.get("action")) if modele != null else ""


func _allumer(attaque: Attaque) -> void:
	coup = attaque
	geste = _geste_en_cours()
	allume = true
	for morceau: Morceau in morceaux.values():
		morceau.actif = false
	var niveau := niveau_de(joueur)
	var noms := noms_des_elements(attaque, joueur)
	if niveau < 1 or noms.is_empty() or not _trouver_le_squelette():
		return
	var quoi: Array = (
		QUI_FRAPPE.get(geste, ["poing_d"])
		if String(combat.arme.identifiant) == "taijutsu"
		else ["lame"]
	)
	for nom: String in quoi:
		for k in 1 if niveau >= 2 else noms.size():
			var cle := "%s:%s:%d:%s" % [nom, noms[k], k, noms[-1] if niveau >= 2 else ""]
			if not morceaux.has(cle):
				morceaux[cle] = _preparer(nom, noms[k], k)
			var morceau: Morceau = morceaux[cle]
			morceau.actif = true
			if morceau.presence <= 0.0:
				morceau.connu = false
			if niveau >= 2 and morceau.sillage == null:
				morceau.sillage = SillageElement.creer(
					self, noms[-1], 0.0 if nom == "lame" else DEMI_LARGEUR, morceau.gros
				)


# Le squelette du héros affiché (il change avec sa tenue).
func _trouver_le_squelette() -> bool:
	var modele: Node = joueur.get("modele_anime")
	if modele == null:
		return false
	if squelette != null and is_instance_valid(squelette) and modele.is_ancestor_of(squelette):
		return true
	for morceau: Morceau in morceaux.values():
		morceau.enveloppe.queue_free()
		if morceau.sillage != null:
			morceau.sillage.queue_free()
	morceaux.clear()
	var trouves := modele.find_children("*", "Skeleton3D", true, false)
	squelette = trouves[0] as Skeleton3D if not trouves.is_empty() else null
	return squelette != null


func _preparer(nom: String, element: String, rang: int) -> Morceau:
	var morceau := Morceau.new()
	morceau.nom = nom
	morceau.os = squelette.find_bone(MORCEAUX[nom][0])
	morceau.gros = 1.0 if rang == 0 else 1.25
	morceau.enveloppe = forme(
		("enveloppe_lame_" if nom == "lame" else "enveloppe_coup_") + element,
		Vector3.RIGHT if nom == "lame" else Vector3.UP
	)
	morceau.enveloppe.top_level = true
	morceau.enveloppe.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(morceau.enveloppe)
	return morceau


func _suivre(morceau: Morceau, delta: float) -> void:
	morceau.presence = clampf(
		morceau.presence + (delta / ALLUMAGE if morceau.actif else -delta / EXTINCTION), 0.0, 1.0
	)
	morceau.enveloppe.visible = morceau.presence > 0.0
	if morceau.os < 0 or not is_instance_valid(squelette):
		return
	var pose := squelette.global_transform * squelette.get_bone_global_pose(morceau.os)
	var echelle := squelette.global_basis.get_scale().x / TAILLE_DU_HEROS
	var lieu: Array = MORCEAUX[morceau.nom]
	var debut := pose * (lieu[1] as Vector3)
	var bout := pose * (lieu[2] as Vector3) if lieu.size() > 2 else debut
	var pas := (bout - morceau.avant) if morceau.connu else Vector3.ZERO
	morceau.avant = bout
	morceau.connu = true
	(morceau.enveloppe.material_override as ShaderMaterial).set_shader_parameter(
		"presence", morceau.presence
	)
	if morceau.nom == "lame":
		# Le long de la lame ; ses flammes partent à l'opposé du mouvement.
		var axe := (bout - debut).normalized()
		var arriere := -pas - axe * (-pas).dot(axe)
		if arriere.length() > 0.04:
			morceau.sens = (
				morceau.sens.slerp(arriere.normalized(), 0.6).normalized()
				if morceau.sens.dot(arriere) > -0.9 * arriere.length()
				else arriere.normalized()
			)
		var x := morceau.sens - axe * morceau.sens.dot(axe)
		x = x.normalized() if x.length() > 0.05 else axe.cross(Vector3.UP).normalized()
		var gros := (bout - debut).length() / LAME
		morceau.enveloppe.global_transform = Transform3D(
			Basis(x * gros * morceau.gros, axe * gros, x.cross(axe) * gros * morceau.gros), debut
		)
	else:
		# Un poing, un pied : la comète part vers l'arrière de son mouvement (lent : le long du membre).
		var membre := (
			pose.basis.y.normalized()
			if morceau.nom.begins_with("poing")
			else (
				(
					debut
					- (
						(
							squelette.global_transform
							* squelette.get_bone_global_pose(squelette.get_bone_parent(morceau.os))
						)
						. origin
					)
				)
				. normalized()
			)
		)
		var vitesse := pas.length() / maxf(delta, 0.001)
		var voulu := (
			membre.slerp(pas.normalized(), clampf((vitesse - 3.0) / 6.0, 0.0, 1.0))
			if vitesse > 3.0 and membre.dot(pas.normalized()) > -0.95
			else membre
		)
		morceau.sens = (
			morceau.sens.slerp(voulu, 0.5).normalized()
			if morceau.sens.dot(voulu) > -0.95
			else voulu
		)
		var y := -morceau.sens
		var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
		var g := echelle * morceau.gros
		morceau.enveloppe.global_transform = Transform3D(Basis(x * g, y * g, x.cross(y) * g), debut)
	if morceau.sillage != null and morceau.actif:
		morceau.sillage.ajouter(debut, bout, joueur.global_position + Vector3.UP * 1.1)
