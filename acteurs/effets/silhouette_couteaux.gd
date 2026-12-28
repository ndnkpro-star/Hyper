# silhouette_couteaux.gd
# La silhouette dessinée au sol par la Lanceuse de couteaux (étape 466) : une FrappeAuSol qui n'a
# pas la forme d'un disque, mais celle d'un bonhomme bras écartés. Elle se remplit de rouge pendant
# « delai » secondes, puis des couteaux se plantent dedans : il faut être sorti du contour.
class_name SilhouetteCouteaux
extends FrappeAuSol

## La moitié de sa longueur et de sa largeur (m) : on est touché dans ce rectangle.
const DEMI_LONGUEUR: float = 1.3
const DEMI_LARGEUR: float = 0.85
const COULEUR_CRAIE := Color(1.0, 0.95, 0.85, 0.5)
# Les couteaux tombent pendant ce temps (s), depuis cette hauteur (m).
const DUREE_CHUTE: float = 0.16
const HAUTEUR_CHUTE: float = 4.0
## Le couteau de l'atelier 3D (étape 497) : couché, sa pointe vers +Z, son milieu à l'origine.
## Un peu agrandi pour bien se voir, et enfoncé dans le sol : son milieu est à cette hauteur (m).
const FICHIER: String = "res://modeles/effets/projectiles_mondes.glb"
const MATIERE: Material = preload("res://acteurs/projectiles/matiere_projectiles.tres")
const ECHELLE_COUTEAU: float = 1.25
const HAUTEUR_COUTEAU: float = 0.25

static var _forme_silhouette: ArrayMesh = null
static var _forme_contour: ArrayMesh = null
static var _forme_couteaux: ArrayMesh = null

## Vers où pointe sa tête (radians, autour de la verticale).
var orientation: float = 0.0
var couteaux: MeshInstance3D = null


func _init() -> void:
	couleur = Color(0.95, 0.2, 0.2)
	scene_impact = null
	secousse = false
	duree_effacement = 0.7


func _ready() -> void:
	rotation.y = orientation
	super()
	materiau_disque.albedo_color = COULEUR_CRAIE
	couteaux = FormesDecor.montrer(self, _les_couteaux())
	couteaux.material_override = MATIERE
	couteaux.visible = false


# (Remplace les disques de la frappe : d'abord le contour de craie, puis le rouge qui le remplit.)
func _creer_disque(hauteur: float, materiau: Material) -> MeshInstance3D:
	if _forme_silhouette == null:
		_forme_silhouette = _dessin_au_sol(_bonhomme(0.0))
		_forme_contour = _dessin_au_sol(_bonhomme(0.09))
	var forme := _forme_contour if materiau == materiau_disque else _forme_silhouette
	(materiau as MateriauZone).unie()
	var maillage := FormesDecor.montrer(self, forme)
	maillage.material_override = materiau
	maillage.position.y = hauteur
	return maillage


# Est-on dans le contour ? (Dans le repère de la silhouette : z = sa longueur, x = sa largeur.)
func _peut_toucher(cible: Node3D, marge: float = MARGE_CORPS) -> bool:
	if cible == null or not cible.has_method("recevoir_coup"):
		return false
	if cible.has_method("peut_etre_touche") and not cible.call("peut_etre_touche"):
		return false
	var place := to_local(cible.global_position)
	return absf(place.z) <= DEMI_LONGUEUR + marge and absf(place.x) <= DEMI_LARGEUR + marge


func _pendant_l_annonce(ecoule: float) -> void:
	if ecoule > delai - DUREE_CHUTE:
		couteaux.visible = true
		couteaux.position.y = HAUTEUR_CHUTE * clampf((delai - ecoule) / DUREE_CHUTE, 0.0, 1.0)


func _pendant_l_effacement(fin: float) -> void:
	# Plantés, puis avalés par le sol.
	couteaux.position.y = -0.8 * maxf(fin - 0.5, 0.0) * 2.0


# Coop : la copie montrée sur les téléphones est tournée comme l'original.
func reglages_coop() -> Dictionary:
	return {"orientation": orientation}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	orientation = float(reglages.get("orientation", 0.0))


# --- Les formes, partagées par toutes les silhouettes ------------------------------------------

# Le contour d'un bonhomme bras et jambes écartés (x = largeur, y = vers la tête), grossi de
# « marge » m tout autour.
static func _bonhomme(marge: float) -> PackedVector2Array:
	var cote_droit := PackedVector2Array([
		Vector2(0.0, -0.35), Vector2(0.3, -1.25), Vector2(0.6, -1.15), Vector2(0.32, -0.1),
		Vector2(0.3, 0.3), Vector2(0.82, 0.62), Vector2(0.7, 0.84), Vector2(0.2, 0.6),
		Vector2(0.13, 0.68), Vector2(0.27, 0.86), Vector2(0.27, 1.06), Vector2(0.13, 1.23),
		Vector2(0.0, 1.27),
	])
	var points := PackedVector2Array(cote_droit)
	for i in range(cote_droit.size() - 2, 0, -1):
		points.append(Vector2(-cote_droit[i].x, cote_droit[i].y))
	if marge <= 0.0:
		return points
	var agrandi := Geometry2D.offset_polygon(points, marge)
	return agrandi[0] if not agrandi.is_empty() else points


# Une forme plate, couchée au sol : la tête vers -Z.
static func _dessin_au_sol(points: PackedVector2Array) -> ArrayMesh:
	var f := FormesDecor.new()
	f.profil(points, 0.01, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO), Color.WHITE)
	return f.fermer(null)


# Neuf couteaux plantés de travers dans la silhouette, la pointe en bas, collés en une seule forme.
static func _les_couteaux() -> ArrayMesh:
	if _forme_couteaux != null:
		return _forme_couteaux
	var couteau := FormeAtelier.lire(FICHIER, "couteau")
	if couteau == null:
		return null
	var outil := SurfaceTool.new()
	var places := PackedVector2Array([
		Vector2(0.0, 0.95), Vector2(0.6, 0.65), Vector2(-0.6, 0.65), Vector2(0.15, 0.3),
		Vector2(-0.12, 0.05), Vector2(0.18, -0.35), Vector2(-0.25, -0.5), Vector2(0.42, -0.95),
		Vector2(-0.42, -0.95),
	])
	for i in places.size():
		# Un quart de tour met la pointe en bas ; 0,32 de plus le penche.
		var penche := Basis(Vector3.UP, 1.7 * i) * Basis(Vector3.RIGHT, PI / 2.0 + 0.32)
		var pied := Vector3(places[i].x, 0.0, -places[i].y)
		var place := Transform3D(penche * Basis.from_scale(Vector3.ONE * ECHELLE_COUTEAU),
			pied - penche.z * HAUTEUR_COUTEAU)
		outil.append_from(couteau, 0, place)
	_forme_couteaux = outil.commit()
	return _forme_couteaux
