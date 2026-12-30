# malus_elementaires.gd
# Les ennemis sous un MALUS ÉLÉMENTAIRE (étape 598, atelier 3D, livraison du 28/12/2026) : brûlure,
# foudre, mouillé, « En l'air ». Plus l'ennemi a de charges, plus l'élément couvre son corps ; au
# maximum, il a l'allure de l'image choisie par la personne. Étape 614 : à la première charge, il
# est petit (la moitié) et presque transparent ; sa taille et son opacité montent avec les charges.
# Un nœud par ennemi : MalusElementaires.poser(ennemi), une fois (Ennemi._ready). Il regarde tout
# seul ses statuts (ceux de la coop aussi), et se met à la taille de l'ennemi.
class_name MalusElementaires
extends Node3D

const FORMES: PackedScene = preload("malus.glb")
const MATIERE: Shader = preload("malus.gdshader")
const MATIERE_AU_SOL: Shader = preload("malus_au_sol.gdshader")
const TAGS: Dictionary = {
	"feu": &"brulure", "foudre": &"foudre", "eau": &"mouille", "vent": &"en_l_air"
}
## Le voile de couleur du corps à la dernière charge (le jeu teintait à 0,35 dès la première) :
## roussi, électrisé, trempé.
const TEINTES: Dictionary = {
	"feu": Color(0.35, 0.10, 0.05, 0.42),
	"foudre": Color(0.70, 0.60, 1.0, 0.38),
	"eau": Color(0.12, 0.35, 0.80, 0.38),
	"vent": Color(0.70, 1.0, 0.85, 0.25)
}
## Le squelette du jeu : c'est pour lui que tout est dessiné (demi-largeur et hauteur du corps, en
## mètres).
const LARGEUR: float = 0.47
const HAUTEUR: float = 1.95
## Les morceaux, un peu plus gros que sur l'image : vus d'en haut, les casques et les épaules en
## cachent une partie.
const GROSSEUR: float = 1.3
const HAUTEUR_DU_SOL: float = 0.072
## En secondes : le temps d'une charge de plus, et le temps de disparaître.
const MONTEE: float = 0.25
const EXTINCTION: float = 0.3

static var _maillages: Dictionary = {}

var ennemi: Ennemi = null
# Par malus : la part des charges montrée en ce moment, et ses formes ([l'élément, le sol]).
var parts: Dictionary = {}
var formes: Dictionary = {}
# Le corps de l'ennemi : demi-largeur, demi-longueur, hauteur (m).
var corps := Vector3.ZERO


static func poser(cible: Ennemi) -> MalusElementaires:
	var malus := MalusElementaires.new()
	malus.name = "MalusElementaires"
	malus.ennemi = cible
	malus.top_level = true
	malus.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cible.add_child(malus)
	return malus


## Le voile de couleur du corps de cet ennemi : celui de son malus élémentaire s'il en a un, sinon
## « sinon » (la couleur de son statut). Pas pendant qu'il prépare son coup (l'alerte rouge).
static func voile_de(cible: Ennemi, sinon: Color) -> Color:
	var malus := cible.get_node_or_null("MalusElementaires") as MalusElementaires
	if malus == null or cible.etat == Ennemi.Etat.PREPARATION:
		return sinon
	var voile := malus.teinte()
	return voile if voile.a > 0.0 else sinon


## La part des charges d'un malus (0 à 1). La foudre et le mouillé se déclenchent à leur maximum
## et disparaissent aussitôt : l'allure complète est donc à la dernière charge AVANT.
func part_de(element: String) -> float:
	var actif := ennemi.statuts.actifs.get(TAGS[element]) as Statuts.StatutActif
	if actif == null:
		return 0.0
	if element == "vent":
		return 1.0
	var maximum: int = ennemi.statuts._cumuls_max_pour(actif.statut, actif.source)
	if actif.statut.statut_au_max != null or actif.statut.scene_eclatement != null:
		maximum -= 1
	return clampf(float(actif.cumuls) / maxi(maximum, 1), 0.0, 1.0)


## Le voile de couleur à mettre sur son corps (transparent : aucun malus élémentaire).
func teinte() -> Color:
	var voile := Color.TRANSPARENT
	for element: String in parts:
		var couleur: Color = TEINTES[element]
		var force := couleur.a * float(parts[element])
		if force > voile.a:
			voile = Color(couleur, force)
	return voile


func _process(delta: float) -> void:
	if parts.is_empty() and ennemi.statuts.actifs.is_empty():
		return
	# (Sous le sol, au plafond, en nuée... : intouchable, on ne montre rien.)
	var present := ennemi.peut_etre_touche()
	for element: String in TAGS:
		var voulue := part_de(element) if present else 0.0
		var part: float = parts.get(element, 0.0)
		if voulue <= 0.0 and part <= 0.0:
			continue
		part = move_toward(part, voulue, delta / (MONTEE if voulue > part else EXTINCTION))
		if part <= 0.0:
			parts.erase(element)
			for forme: MeshInstance3D in formes[element]:
				forme.visible = false
			continue
		parts[element] = part
		_montrer(element, part)


func _montrer(element: String, part: float) -> void:
	if corps == Vector3.ZERO:
		_mesurer()
	if not formes.has(element):
		formes[element] = _creer(element)
	var haut := ProjectionEnnemi.hauteur_de(ennemi)
	global_position = ennemi.global_position
	# L'ellipse du corps, tournée comme lui.
	var base := (
		ennemi.global_basis if ennemi.modele_anime == null else ennemi.modele_anime.global_basis
	)
	var x := Vector2(base.x.x, base.x.z).normalized()
	var z := Vector2(base.z.x, base.z.z).normalized()
	var a := corps.x / LARGEUR
	var b := corps.z / LARGEUR
	var croise := a * x.x * x.y + b * z.x * z.y
	var ellipse := Transform2D(
		Vector2(a * x.x * x.x + b * z.x * z.x, croise),
		Vector2(croise, a * x.y * x.y + b * z.y * z.y),
		Vector2.ZERO
	)
	for forme: MeshInstance3D in formes[element]:
		forme.visible = true
		var matiere := forme.material_override as ShaderMaterial
		matiere.set_shader_parameter("charge", part)
		matiere.set_shader_parameter("ellipse", ellipse)
		matiere.set_shader_parameter("monte", haut)
	# (Les volutes et la flaque restent au sol ; le reste monte avec lui.)
	if element != "vent":
		(formes[element][0] as MeshInstance3D).position.y = haut


func _creer(element: String) -> Array:
	if _maillages.is_empty():
		var scene := FORMES.instantiate()
		for trouve in scene.find_children("*", "MeshInstance3D", true, false):
			_maillages[String(trouve.name)] = (trouve as MeshInstance3D).mesh
		scene.free()
	var liste := []
	for nom: String in [element, "sol_" + element]:
		if not _maillages.has(nom):
			continue
		var forme := MeshInstance3D.new()
		forme.mesh = _maillages[nom] as Mesh
		forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		forme.lod_bias = 100.0
		var matiere := ShaderMaterial.new()
		var au_sol := nom.begins_with("sol_")
		matiere.shader = MATIERE_AU_SOL if au_sol else MATIERE
		matiere.set_shader_parameter("hauteur", corps.y / HAUTEUR)
		matiere.set_shader_parameter(
			"taille",
			(
				GROSSEUR
				* clampf(
					pow((corps.x + corps.z) / 2.0 / LARGEUR * corps.y / HAUTEUR, 0.28), 0.8, 1.6
				)
			)
		)
		matiere.set_shader_parameter("decalage", randf() * 10.0)
		forme.material_override = matiere
		forme.position.y = HAUTEUR_DU_SOL if au_sol else 0.0
		# (La matière déplace les sommets : une boîte à la taille de l'ennemi, pour qu'il ne disparaisse
		# pas au bord de l'écran.)
		var large := maxf(corps.x, corps.z) * 2.5 + 0.5
		forme.custom_aabb = AABB(
			Vector3(-large, -0.5, -large), Vector3(large * 2.0, corps.y * 2.0 + 6.0, large * 2.0)
		)
		add_child(forme)
		liste.append(forme)
	return liste


# La taille du corps : sa capsule pour l'épaisseur, son modèle pour la hauteur et la longueur (un
# loup est long).
func _mesurer() -> void:
	var rayon := 0.36
	var haut := 1.6
	var capsule := ennemi.find_child("CollisionShape3D", false) as CollisionShape3D
	for enfant in ennemi.get_children():
		if capsule == null and enfant is CollisionShape3D:
			capsule = enfant
	if capsule != null and capsule.shape is CapsuleShape3D:
		rayon = (capsule.shape as CapsuleShape3D).radius
		haut = (capsule.shape as CapsuleShape3D).height
	var boite := AABB()
	if ennemi.modele_anime != null and ennemi.modele_anime.instance_modele != null:
		var vers_lui := ennemi.modele_anime.global_transform.affine_inverse()
		for trouve in ennemi.modele_anime.instance_modele.find_children(
			"*", "MeshInstance3D", true, false
		):
			var morceau := trouve as MeshInstance3D
			if morceau.mesh == null or not morceau.visible or _dans_les_mains(morceau):
				continue
			var sa_boite := vers_lui * morceau.global_transform * morceau.mesh.get_aabb()
			boite = sa_boite if boite.size == Vector3.ZERO else boite.merge(sa_boite)
		# (Son échelle normale : il est peut-être encore en train de grandir, à son apparition.)
		var echelle := ennemi.modele_anime.echelle_normale * ennemi.global_basis.get_scale()
		boite = AABB(boite.position * echelle, boite.size * echelle)
	if boite.size == Vector3.ZERO:
		corps = Vector3(rayon * 1.3, haut * 1.2, rayon * 1.3)
		return
	corps = Vector3(
		clampf(boite.size.x * 0.45, rayon, rayon * 1.35),
		clampf(boite.end.y, 0.6, haut * 1.8),
		clampf(boite.size.z * 0.45, rayon, rayon * 3.0)
	)


# Une épée, un bouclier : ils ne comptent pas (un casque, oui).
func _dans_les_mains(morceau: Node) -> bool:
	var parent := morceau.get_parent()
	while parent != null and parent != ennemi:
		if parent is BoneAttachment3D:
			return not (parent as BoneAttachment3D).bone_name.to_lower().contains("head")
		parent = parent.get_parent()
	return false
