# lumiere_au_sol.gd
# Une frappe de LUMIÈRE (l'Échiquier, étape 512) : elle s'annonce au sol comme toutes les frappes,
# puis une colonne de lumière dorée en jaillit. Deux formes :
# - un cercle (le pouce baissé de l'Impératrice) ;
# - une CROIX en diagonale (l'Augure, qui est le Fou du jeu d'échecs) : il faut sortir par les
#   côtés, pas par les coins.
# Tout est fabriqué par le code ; les formes sont partagées.
class_name LumiereAuSol
extends FrappeAuSol

const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/impact_lumiere.tscn")
const COULEUR := Color(1.0, 0.82, 0.38)
const HAUTEUR: float = 2.8

# { « croix|rayon|largeur|hauteur » -> Mesh }
static var _formes: Dictionary = {}

## Vrai : une croix en diagonale, de « rayon » m par branche et « largeur » m de large.
var en_croix: bool = false
var largeur: float = 1.3

var colonne: MeshInstance3D = null
var materiau_colonne := StandardMaterial3D.new()


func _init() -> void:
	scene_impact = SCENE_ECLAT
	couleur = COULEUR
	duree_effacement = 0.5
	secousse = false


func _ready() -> void:
	super()
	materiau_colonne.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_colonne.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau_colonne.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	materiau_colonne.cull_mode = BaseMaterial3D.CULL_DISABLED
	materiau_colonne.albedo_color = Color(couleur, 0.0)
	GardeMateriaux.garder(materiau_colonne)
	colonne = MeshInstance3D.new()
	colonne.mesh = _forme(HAUTEUR, 0.88)
	colonne.material_override = materiau_colonne
	colonne.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	colonne.visible = false
	add_child(colonne)


# Une croix : le disque de l'annonce est remplacé par deux bandes en diagonale.
func _creer_disque(hauteur: float, materiau: Material) -> MeshInstance3D:
	var disque_pose := super(hauteur, materiau)
	if en_croix:
		(materiau as MateriauZone).croix(largeur, rayon, PI / 4.0)
		disque_pose.mesh = _forme(0.01, 1.0)
	return disque_pose


# La lumière jaillit d'un coup, puis s'amincit et s'éteint.
func _frapper() -> void:
	super()
	colonne.visible = true


func _pendant_l_effacement(fin: float) -> void:
	var montee := clampf(fin * 6.0, 0.05, 1.0)
	var mince := 1.0 - 0.35 * fin
	colonne.scale = Vector3(mince, montee, mince)
	materiau_colonne.albedo_color.a = 0.75 * (1.0 - fin) * (1.0 - fin)


func _peut_toucher(cible: Node3D, marge: float = MARGE_CORPS) -> bool:
	if not super(cible, marge):
		return false
	if not en_croix:
		return true
	# La distance aux deux diagonales : il suffit d'être sur l'une des deux.
	var ecart := cible.global_position - global_position
	var une := absf(ecart.x - ecart.z) / sqrt(2.0)
	var autre := absf(ecart.x + ecart.z) / sqrt(2.0)
	return minf(une, autre) <= largeur / 2.0 + marge


func reglages_coop() -> Dictionary:
	return {"en_croix": en_croix, "largeur": largeur}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	en_croix = bool(reglages.get("en_croix", false))
	largeur = float(reglages.get("largeur", largeur))


# La forme pleine, posée au sol : un cylindre, ou une croix (cinq boîtes qui ne se chevauchent pas).
func _forme(hauteur: float, part: float) -> Mesh:
	var cle := "%s|%.2f|%.2f|%.2f" % [en_croix, rayon * part, largeur * part, hauteur]
	if _formes.has(cle):
		return _formes[cle] as Mesh
	var forme: Mesh = null
	if en_croix:
		forme = _croix(rayon * part, largeur * part, hauteur)
	else:
		var cylindre := CylinderMesh.new()
		cylindre.top_radius = rayon * part
		cylindre.bottom_radius = rayon * part
		cylindre.height = hauteur
		cylindre.radial_segments = 24
		cylindre.rings = 1
		var outil := SurfaceTool.new()
		outil.append_from(cylindre, 0, Transform3D(Basis.IDENTITY, Vector3.UP * hauteur / 2.0))
		forme = outil.commit()
	_formes[cle] = forme
	return forme


static func _croix(longueur: float, epaisseur: float, hauteur: float) -> Mesh:
	var outil := SurfaceTool.new()
	var centre := BoxMesh.new()
	centre.size = Vector3(epaisseur, hauteur, epaisseur)
	var branche := BoxMesh.new()
	var reste := maxf(longueur - epaisseur / 2.0, 0.1)
	branche.size = Vector3(epaisseur, hauteur, reste)
	var tour := Basis(Vector3.UP, PI / 4.0)
	outil.append_from(centre, 0, Transform3D(tour, Vector3.UP * hauteur / 2.0))
	for i in 4:
		var sens := Basis(Vector3.UP, PI / 4.0 + TAU * i / 4.0)
		var place := sens * Vector3(0.0, 0.0, (epaisseur + reste) / 2.0)
		outil.append_from(branche, 0, Transform3D(sens, place + Vector3.UP * hauteur / 2.0))
	return outil.commit()
