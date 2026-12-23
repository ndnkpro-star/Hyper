# piece_geante.gd
# Une pièce géante de la Pluie de pièces du Banquier du temps en colère (étape 503) : une
# frappe annoncée au sol (FrappeAuSol). Le cercle se remplit, la pièce tombe du ciel à plat
# pendant la fin de l'annonce, s'écrase, puis s'enfonce dans le sol.
class_name PieceGeante
extends FrappeAuSol

const SCENE_CHUTE: PackedScene = preload("res://acteurs/effets/sorts/impact_chute.tscn")
const RAYON_PIECE: float = 1.3
const EPAISSEUR: float = 0.35
const DUREE_CHUTE: float = 0.6
## Elle apparaît (en grandissant) sous la caméra : tombée de plus haut, elle remplirait l'écran.
const HAUTEUR_DEPART: float = 6.5

# La forme de la pièce, faite une seule fois.
static var _forme: ArrayMesh = null

var piece: MeshInstance3D = null


func _init() -> void:
	rayon = 1.5
	delai = 1.2
	couleur = Color(1.0, 0.5, 0.16)
	duree_effacement = 0.9
	scene_impact = SCENE_CHUTE


func _ready() -> void:
	super()
	if _forme == null:
		_forme = _fabriquer()
	piece = MeshInstance3D.new()
	piece.mesh = _forme
	piece.material_override = FormesDecor.materiau_toon()
	piece.visible = false
	add_child(piece)


func _teinte_impact() -> Color:
	return ImpactChute.couleur_du_sol(self)


# Elle tombe en accélérant, et en tournoyant de moins en moins.
func _pendant_l_annonce(ecoule: float) -> void:
	var chute := clampf((ecoule - (delai - DUREE_CHUTE)) / DUREE_CHUTE, 0.0, 1.0)
	piece.visible = chute > 0.0
	var reste := 1.0 - chute * chute
	piece.position.y = HAUTEUR_DEPART * reste
	piece.scale = Vector3.ONE * maxf(smoothstep(0.0, 0.4, chute), 0.02)
	piece.rotation = Vector3(sin(ecoule * 13.0) * 0.5, ecoule * 6.0, 0.0) * reste


func _frapper() -> void:
	piece.visible = true
	piece.transform = Transform3D.IDENTITY
	super()


func _pendant_l_effacement(fin: float) -> void:
	piece.position.y = -(EPAISSEUR + 0.1) * smoothstep(0.55, 1.0, fin)


# Une grosse pièce au bord cranté, un sablier gravé dessus.
static func _fabriquer() -> ArrayMesh:
	var f := FormesDecor.new()
	var or_clair := Color(1.0, 0.8, 0.32)
	var or_sombre := Color(0.78, 0.5, 0.16)
	f.cone(Vector3.ZERO, RAYON_PIECE, RAYON_PIECE, EPAISSEUR, 24, or_sombre)
	f.cone(Vector3(0.0, EPAISSEUR - 0.02, 0.0), RAYON_PIECE * 0.86, RAYON_PIECE * 0.84, 0.06, 24,
		or_clair)
	var sablier := PackedVector2Array([Vector2(-0.5, -0.65), Vector2(0.5, -0.65), Vector2(0.1, 0.0),
		Vector2(0.5, 0.65), Vector2(-0.5, 0.65), Vector2(-0.1, 0.0)])
	f.profil(sablier, 0.06, Transform3D(Basis(Vector3.RIGHT, PI / 2.0),
		Vector3(0.0, EPAISSEUR + 0.06, 0.0)), or_sombre)
	return f.fermer(null)
