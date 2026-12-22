# ombres_contact.gd
# Les OMBRES DE CONTACT (étape 446, idée 1 du 22/12/2026) : un dégradé sombre peint au sol, au pied
# des murs, des piliers et des objets. Sans elles, tout a l'air posé sur le sol comme un autocollant
# ; avec elles, on sent le poids des choses. Elles ne bougent pas et ne dépendent pas du soleil.
# Tout est rassemblé en UNE forme par salle : un seul dessin par image, même pour 60 ombres.
class_name OmbresContact
extends RefCounted

## Largeur (m) du dégradé au pied d'un mur et autour d'un pilier.
const LARGEUR_MUR: float = 1.15
const LARGEUR_PILIER: float = 0.75
## L'ombre ronde d'un objet déborde de sa taille (× ce nombre).
const DEBORD_OBJET: float = 1.45
const COTES_ROND: int = 12

static var _materiau: StandardMaterial3D = null

var formes := FormesDecor.new()
var couleur := Color(0.05, 0.03, 0.1, 0.5)
## La hauteur (m) au-dessus du sol : juste assez pour ne pas se mélanger avec les dalles.
var hauteur: float = 0.015


## Le pied d'un mur : du mur vers la salle. « debut » et « fin » = les bouts de sa face.
func mur(debut: Vector3, fin: Vector3, vers_la_salle: Vector3) -> void:
	var a := _au_sol(debut)
	var b := _au_sol(fin)
	var large := vers_la_salle * LARGEUR_MUR
	# Deux bandes : l'ombre tombe vite près du mur, puis doucement.
	var mi := Color(couleur, couleur.a * 0.42)
	formes.carre_degrade(a, b, b + large * 0.35, a + large * 0.35, Vector3.UP, couleur, mi)
	formes.carre_degrade(
		a + large * 0.35, b + large * 0.35, b + large, a + large, Vector3.UP, mi,
			Color(couleur, 0.0)
	)


## Le tour d'un pilier ou d'un muret (vu de dessus).
func tour(boite: Rect2, sol: float) -> void:
	var vide := Color(couleur, 0.0)
	var coins: Array[Vector2] = [
		boite.position, Vector2(boite.end.x, boite.position.y), boite.end,
		Vector2(boite.position.x, boite.end.y),
	]
	for i in 4:
		var p := coins[i]
		var q := coins[(i + 1) % 4]
		var le_long := (q - p).normalized()
		var dehors := Vector2(le_long.y, -le_long.x) * LARGEUR_PILIER
		formes.carre_degrade(
			_point(p, sol), _point(q, sol), _point(q + dehors, sol), _point(p + dehors, sol),
			Vector3.UP, couleur, vide
		)
		# Le coin, arrondi : 3 petits triangles.
		var suivant := (coins[(i + 2) % 4] - q).normalized()
		var fin := Vector2(suivant.y, -suivant.x) * LARGEUR_PILIER
		for k in 3:
			var r1 := dehors.rotated(dehors.angle_to(fin) * k / 3.0)
			var r2 := dehors.rotated(dehors.angle_to(fin) * (k + 1) / 3.0)
			formes.triangle_degrade(
				_point(q, sol), _point(q + r1, sol), _point(q + r2,
						sol), Vector3.UP, couleur, vide, vide
			)


## Une ombre ronde (ou ovale) sous un objet : « demi » = sa demi-largeur et sa demi-profondeur.
func rond(centre: Vector3, demi: Vector2, force: float = 1.0) -> void:
	var milieu := _au_sol(centre)
	var plein := Color(couleur, couleur.a * force)
	var vide := Color(couleur, 0.0)
	for i in COTES_ROND:
		var a := Vector2.from_angle(TAU * i / COTES_ROND)
		var b := Vector2.from_angle(TAU * (i + 1) / COTES_ROND)
		var da := Vector3(a.x * demi.x, 0.0, a.y * demi.y)
		var db := Vector3(b.x * demi.x, 0.0, b.y * demi.y)
		var pa := milieu + da * 0.7
		var pb := milieu + db * 0.7
		var qa := milieu + da * DEBORD_OBJET
		var qb := milieu + db * DEBORD_OBJET
		formes.triangle(milieu, pa, pb, Vector3.UP, plein)
		formes.carre_degrade(pa, pb, qb, qa, Vector3.UP, plein, vide)


## Pose toutes les ombres dans ce nœud.
func poser(parent: Node3D) -> void:
	var forme := formes.fermer(_materiau_des_ombres())
	if forme != null:
		FormesDecor.montrer(parent, forme).name = "OmbresContact"


func _au_sol(point: Vector3) -> Vector3:
	return Vector3(point.x, point.y + hauteur, point.z)


func _point(point: Vector2, sol: float) -> Vector3:
	return Vector3(point.x, sol + hauteur, point.y)


static func _materiau_des_ombres() -> StandardMaterial3D:
	if _materiau == null:
		_materiau = StandardMaterial3D.new()
		_materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiau.vertex_color_use_as_albedo = true
		_materiau.vertex_color_is_srgb = true
		_materiau.disable_fog = true
		# Dessinées avant toutes les autres choses transparentes : les zones et les cercles des
		# attaques, posés au sol, restent par-dessus et gardent leur couleur.
		_materiau.render_priority = -20
	return _materiau
