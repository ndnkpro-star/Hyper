# fauche_maudite.gd
# LE BAL DES FAUX de M le Maudit (étape 583) : un couloir s'allume au sol, un fantôme de M se tient
# au bout, la faux levée ; puis il le traverse d'un trait en fauchant tout sur son passage.
# Le nœud est posé au départ du couloir, tourné vers son avant (-Z).
class_name FaucheMaudite
extends FrappeAuSol

## Le fantôme traverse le couloir en ce temps (s).
const DUREE_TRAIT: float = 0.13

static var _formes_couloir: Dictionary = {}

var longueur: float = 14.0
var largeur: float = 1.8
var angle: float = 0.0
var fantome: FantomeMaudit = null


func _init() -> void:
	couleur = Color(0.95, 0.16, 0.42)
	scene_impact = null
	secousse = false
	duree_effacement = 0.4


func reglages_coop() -> Dictionary:
	return {"longueur": longueur, "largeur": largeur, "angle": angle}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	longueur = float(reglages.get("longueur", longueur))
	largeur = float(reglages.get("largeur", largeur))
	angle = float(reglages.get("angle", 0.0))


func _ready() -> void:
	rotation.y = angle
	super()
	materiau_disque.albedo_color = Color(0.1, 0.0, 0.16, 0.5)
	fantome = FantomeMaudit.creer(get_parent(), _le_maudit(), largeur / 1.8)
	fantome.placer(global_position, angle)


func _exit_tree() -> void:
	if is_instance_valid(fantome):
		fantome.queue_free()


func _le_maudit() -> Ennemi:
	if is_instance_valid(source):
		return source
	for ennemi in get_tree().get_nodes_in_group(&"ennemis"):
		if ennemi is Maudit:
			return ennemi as Ennemi
	return null


## M est tombé avant : les fantômes s'évanouissent sans frapper.
func annuler() -> void:
	if not a_frappe:
		queue_free()


func _creer_disque(hauteur: float, materiau: Material) -> MeshInstance3D:
	var pose := super(hauteur, materiau)
	var cle := Vector2(snappedf(largeur, 0.01), snappedf(longueur, 0.1))
	if not _formes_couloir.has(cle):
		# (Elle ne sert que quelques secondes : on ne garde pas les anciennes sans fin.)
		if _formes_couloir.size() > 24:
			_formes_couloir.clear()
		var boite := BoxMesh.new()
		boite.size = Vector3(largeur, 0.01, longueur)
		var outil := SurfaceTool.new()
		outil.append_from(boite, 0,
			Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -longueur / 2.0)))
		_formes_couloir[cle] = outil.commit()
	pose.mesh = _formes_couloir[cle] as Mesh
	pose.position.y = hauteur + 0.03
	return pose


# Le couloir se remplit depuis le fantôme, qui apparaît la faux levée.
func _pendant_l_annonce(ecoule: float) -> void:
	var part := clampf(ecoule / maxf(delai, 0.01), 0.0, 1.0)
	remplissage.scale = Vector3(1.0, 1.0, maxf(part, 0.01))
	fantome.changer_l_opacite(clampf(ecoule / 0.25, 0.0, 1.0))
	fantome.global_position = global_position + Vector3.UP * 0.12 * sin(ecoule * 6.0)


func _frapper() -> void:
	super()
	remplissage.scale = Vector3.ONE
	materiau_remplissage.albedo_color = Color(1.0, 0.75, 0.85, 0.9)
	Ressenti.secouer(0.28)


func _pendant_l_effacement(fin: float) -> void:
	remplissage.scale = Vector3(1.0 - 0.8 * fin, 1.0, 1.0)
	var passe := clampf(fin * duree_effacement / DUREE_TRAIT, 0.0, 1.0)
	fantome.faucher(passe)
	fantome.global_position = global_position - global_basis.z * longueur * passe
	fantome.changer_l_opacite(1.0 - clampf((fin - 0.45) / 0.55, 0.0, 1.0))


func _peut_toucher(cible: Node3D, marge: float = MARGE_CORPS) -> bool:
	if cible == null or not cible.has_method("recevoir_coup"):
		return false
	if cible.has_method("peut_etre_touche") and not cible.call("peut_etre_touche"):
		return false
	var ici := to_local(cible.global_position)
	return absf(ici.x) <= largeur / 2.0 + marge and ici.z <= marge and ici.z >= -longueur - marge


func _sens_vers(_cible: Node3D) -> Vector3:
	return -global_basis.z
