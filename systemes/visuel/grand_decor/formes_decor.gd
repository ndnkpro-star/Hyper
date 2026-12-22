# formes_decor.gd
# Un petit « établi » pour fabriquer des formes 3D en code (étape 446) : on y pose des boîtes, des
# boules, des tubes, des profils découpés..., chacun avec sa couleur, puis fermer() en fait UNE
# seule forme (ArrayMesh). Une seule forme = un seul dessin par image, même avec 50 morceaux.
# Sert aux ombres de contact, aux silhouettes de l'horizon, et aux versions provisoires des
# modèles commandés à l'atelier 3D (docs/MODELES_DECORS.md).
# Chaque triangle a sa propre normale (la direction dans laquelle il regarde) : des facettes
# nettes, comme les pièces des kits.
class_name FormesDecor
extends RefCounted

# Les 12 points et les 20 triangles d'un icosaèdre (un dé à 20 faces) : la base des boules.
const NOMBRE_OR: float = 1.618034
const POINTS_BOULE: Array[Vector3] = [
	Vector3(-1, NOMBRE_OR, 0), Vector3(1, NOMBRE_OR, 0), Vector3(-1, -NOMBRE_OR, 0),
	Vector3(1, -NOMBRE_OR, 0), Vector3(0, -1, NOMBRE_OR), Vector3(0, 1, NOMBRE_OR),
	Vector3(0, -1, -NOMBRE_OR), Vector3(0, 1, -NOMBRE_OR), Vector3(NOMBRE_OR, 0, -1),
	Vector3(NOMBRE_OR, 0, 1), Vector3(-NOMBRE_OR, 0, -1), Vector3(-NOMBRE_OR, 0, 1),
]
const FACES_BOULE: Array[int] = [
	0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6,
	7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7,
	9, 8, 1,
]
# Les 6 faces d'une boîte (4 coins chacune ; coins 0 à 3 = dessous, 4 à 7 = dessus).
const FACES_BOITE: Array[int] = [
	0, 1, 5, 4, 1, 2, 6, 5, 2, 3, 7, 6, 3, 0, 4, 7, 4, 5, 6, 7, 0, 1, 2, 3,
]

# Les matériaux partagés par toutes les formes faites ici (avec et sans contour, sans lumière).
static var _toon: StandardMaterial3D = null
static var _toon_sans_contour: StandardMaterial3D = null
static var _aplat: StandardMaterial3D = null

var points := PackedVector3Array()
var normales := PackedVector3Array()
var couleurs := PackedColorArray()
var images := PackedVector2Array()


## Le matériau des formes solides : style toon, la couleur vient de chaque morceau.
static func materiau_toon(contour: bool = true) -> StandardMaterial3D:
	if _toon == null:
		_toon = _nouveau_toon()
		StyleToon.habiller(_toon)
		_toon_sans_contour = _nouveau_toon()
		StyleToon.rendre_toon(_toon_sans_contour)
	return _toon if contour else _toon_sans_contour


## Le matériau des silhouettes lointaines : la couleur telle quelle, sans lumière ni brume.
static func materiau_aplat() -> StandardMaterial3D:
	if _aplat == null:
		_aplat = StandardMaterial3D.new()
		_aplat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_aplat.vertex_color_use_as_albedo = true
		_aplat.vertex_color_is_srgb = true
		_aplat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_aplat.disable_fog = true
	return _aplat


static func _nouveau_toon() -> StandardMaterial3D:
	var materiau := StandardMaterial3D.new()
	materiau.vertex_color_use_as_albedo = true
	materiau.vertex_color_is_srgb = true
	return materiau


# --- Les morceaux ------------------------------------------------------------------------

## Un triangle. « dehors » : à peu près la direction dans laquelle il doit regarder.
func triangle(a: Vector3, b: Vector3, c: Vector3, dehors: Vector3, couleur: Color) -> void:
	triangle_degrade(a, b, c, dehors, couleur, couleur, couleur)


## Un triangle avec une couleur par coin (le jeu fait le dégradé entre les coins).
func triangle_degrade(
	a: Vector3, b: Vector3, c: Vector3, dehors: Vector3, ca: Color, cb: Color, cc: Color
) -> void:
	# Pour Godot, on voit une face quand ses coins tournent dans le sens des aiguilles d'une montre.
	var normale := (a - c).cross(a - b)
	if normale.length_squared() < 0.0000001:
		return
	normale = normale.normalized()
	if normale.dot(dehors) < 0.0:
		normale = -normale
		var echange := b
		b = c
		c = echange
		var autre := cb
		cb = cc
		cc = autre
	for point in [a, b, c]:
		points.append(point as Vector3)
		normales.append(normale)
		images.append(Vector2.ZERO)
	couleurs.append(ca)
	couleurs.append(cb)
	couleurs.append(cc)


## Un carré (4 coins qui se suivent).
func carre(
	a: Vector3, b: Vector3, c: Vector3, d: Vector3, dehors: Vector3, couleur: Color
) -> void:
	triangle(a, b, c, dehors, couleur)
	triangle(a, c, d, dehors, couleur)


## Un carré en dégradé : a et b d'une couleur, c et d d'une autre.
func carre_degrade(
	a: Vector3, b: Vector3, c: Vector3, d: Vector3, dehors: Vector3, debut: Color, fin: Color
) -> void:
	triangle_degrade(a, b, c, dehors, debut, debut, fin)
	triangle_degrade(a, c, d, dehors, debut, fin, fin)


## Un carré qui porte une image (« zone » : la partie de l'image, de 0 à 1) : a = en haut à
## gauche, b = en haut à droite, c = en bas à droite, d = en bas à gauche.
func image(
	a: Vector3, b: Vector3, c: Vector3, d: Vector3, zone: Rect2, couleurs_coins: Array[Color]
) -> void:
	var normale := (a - c).cross(a - b).normalized()
	var coins: Array[Vector3] = [a, b, c, a, c, d]
	var haut_droite := Vector2(zone.end.x, zone.position.y)
	var bas_gauche := Vector2(zone.position.x, zone.end.y)
	var reperes: Array[Vector2] = [
		zone.position, haut_droite, zone.end, zone.position, zone.end, bas_gauche
	]
	var rangs: Array[int] = [0, 1, 2, 0, 2, 3]
	for i in 6:
		points.append(coins[i])
		normales.append(normale)
		couleurs.append(couleurs_coins[rangs[i]])
		images.append(reperes[i])


## Une boîte : « place » = le milieu de son DESSOUS et son orientation, « taille » = largeur,
## hauteur, profondeur. « pincement » : le dessus est plus petit (0,8 = 80 % du dessous).
func boite(place: Transform3D, taille: Vector3, couleur: Color, pincement: float = 1.0) -> void:
	var coins: Array[Vector3] = []
	for haut in [0.0, 1.0]:
		var part := lerpf(1.0, pincement, haut)
		for coin: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			coins.append(place * Vector3(
				coin.x * taille.x * 0.5 * part, haut * taille.y, coin.y * taille.z * 0.5 * part
			))
	var milieu := place * Vector3(0.0, taille.y * 0.5, 0.0)
	for i in range(0, FACES_BOITE.size(), 4):
		var a := coins[FACES_BOITE[i]]
		var b := coins[FACES_BOITE[i + 1]]
		var c := coins[FACES_BOITE[i + 2]]
		var d := coins[FACES_BOITE[i + 3]]
		carre(a, b, c, d, (a + b + c + d) / 4.0 - milieu, couleur)


## Une boule à facettes, étirée (« rayons » en x, y, z), un peu bosselée (« bosses » : 0 = lisse).
func boule(
	centre: Vector3, rayons: Vector3, couleur: Color, bosses: float = 0.0, fine: bool = false,
	place: Transform3D = Transform3D.IDENTITY
) -> void:
	for i in range(0, FACES_BOULE.size(), 3):
		var a := POINTS_BOULE[FACES_BOULE[i]].normalized()
		var b := POINTS_BOULE[FACES_BOULE[i + 1]].normalized()
		var c := POINTS_BOULE[FACES_BOULE[i + 2]].normalized()
		var trio: Array = [[a, b, c]]
		if fine:
			# Chaque triangle est coupé en 4 : la boule est plus ronde.
			var ab := (a + b).normalized()
			var bc := (b + c).normalized()
			var ca := (c + a).normalized()
			trio = [[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]]
		for face: Array in trio:
			var coins: Array[Vector3] = []
			for sens: Vector3 in face:
				# La bosse dépend seulement de la direction : deux triangles voisins restent collés.
				var bosse := 1.0 + bosses * sin(sens.x
						* 7.0 + centre.x) * cos(sens.z * 6.0 + sens.y * 5.0)
				coins.append(place * (centre + sens * rayons * bosse))
			var vers := coins[0] + coins[1] + coins[2] - 3.0 * (place * centre)
			triangle(coins[0], coins[1], coins[2], vers, couleur)


## Un tube qui suit un chemin (racine, branche, colonne, défense...) : un rayon par point.
## Un rayon presque nul au bout = une pointe.
func tube(
	chemin: PackedVector3Array, rayons: PackedFloat32Array, cotes: int, couleur: Color,
	place: Transform3D = Transform3D.IDENTITY
) -> void:
	var anneaux: Array[PackedVector3Array] = []
	for i in chemin.size():
		var avant := chemin[maxi(i - 1, 0)]
		var apres := chemin[mini(i + 1, chemin.size() - 1)]
		var sens := (apres - avant).normalized()
		var repere := Vector3.UP if absf(sens.y) < 0.9 else Vector3.RIGHT
		var x := repere.cross(sens).normalized()
		var y := sens.cross(x)
		var anneau := PackedVector3Array()
		for k in cotes:
			var angle := TAU * k / cotes
			anneau.append(place * (chemin[i] + (x * cos(angle) + y * sin(angle)) * rayons[i]))
		anneaux.append(anneau)
	for i in chemin.size() - 1:
		var milieu := place * ((chemin[i] + chemin[i + 1]) * 0.5)
		for k in cotes:
			var suivant := (k + 1) % cotes
			var a := anneaux[i][k]
			var b := anneaux[i][suivant]
			var c := anneaux[i + 1][suivant]
			var d := anneaux[i + 1][k]
			carre(a, b, c, d, (a + b + c + d) / 4.0 - milieu, couleur)
	for bout: int in [0, chemin.size() - 1]:
		var vers := place.basis * (chemin[bout] - chemin[1 if bout == 0 else bout - 1])
		for k in range(1, cotes - 1):
			triangle(anneaux[bout][0], anneaux[bout][k], anneaux[bout][k + 1], vers, couleur)


## Un tronc de cône debout (colonne, fût, toit pointu si « rayon_haut » vaut 0).
func cone(
	bas: Vector3, rayon_bas: float, rayon_haut: float, hauteur: float, cotes: int, couleur: Color,
	place: Transform3D = Transform3D.IDENTITY
) -> void:
	var chemin := PackedVector3Array([bas, bas + Vector3.UP * hauteur])
	tube(chemin, PackedFloat32Array([rayon_bas, maxf(rayon_haut, 0.001)]), cotes, couleur, place)


## Un profil dessiné à plat (x, y), épaissi vers l'avant et l'arrière (z) : arc, fronton...
func profil(dessin: PackedVector2Array, epaisseur: float, place: Transform3D,
		couleur: Color) -> void:
	var demi := epaisseur * 0.5
	var avant := place.basis.z
	var numeros := Geometry2D.triangulate_polygon(dessin)
	for i in range(0, numeros.size(), 3):
		var a := dessin[numeros[i]]
		var b := dessin[numeros[i + 1]]
		var c := dessin[numeros[i + 2]]
		for z: float in [demi, -demi]:
			triangle(
				place * Vector3(a.x, a.y, z), place * Vector3(b.x, b.y, z),
				place * Vector3(c.x, c.y, z), avant * signf(z), couleur
			)
	var horaire := Geometry2D.is_polygon_clockwise(dessin)
	for i in dessin.size():
		var p := dessin[i]
		var q := dessin[(i + 1) % dessin.size()]
		var le_long := q - p
		var vers := Vector2(le_long.y, -le_long.x) * (-1.0 if horaire else 1.0)
		carre(
			place * Vector3(p.x, p.y, -demi), place * Vector3(q.x, q.y, -demi),
			place * Vector3(q.x, q.y, demi), place * Vector3(p.x, p.y, demi),
			place.basis * Vector3(vers.x, vers.y, 0.0), couleur
		)


## Le dessin d'un arc brisé (ogive) vu de face : une bande de « bande » m d'épaisseur autour
## d'une ouverture large de « largeur », dont les côtés droits montent jusqu'à « epaule ».
static func dessin_ogive(largeur: float, epaule: float, bande: float) -> PackedVector2Array:
	var dessin := PackedVector2Array()
	var dehors := _ligne_ogive(largeur * 0.5 + bande, epaule)
	var dedans := _ligne_ogive(largeur * 0.5, epaule)
	dehors.reverse()
	dessin.append_array(dedans)
	dessin.append_array(dehors)
	return dessin


## Le dessin d'une fenêtre en arc brisé, pleine, large de « largeur » (étape 458).
static func dessin_ogive_pleine(largeur: float, epaule: float) -> PackedVector2Array:
	return _ligne_ogive(largeur * 0.5, epaule)


## Une arche en demi-cercle vue de face : une ouverture large de « largeur » dont les côtés montent
## jusqu'à « epaule », dans un bloc plus large de « bande » de chaque côté, plus haut de « dessus ».
static func dessin_plein_cintre(
	largeur: float, epaule: float, bande: float, dessus: float
) -> PackedVector2Array:
	var demi := largeur * 0.5
	var haut := epaule + demi + dessus
	var dessin := PackedVector2Array([Vector2(-demi - bande, 0.0), Vector2(-demi - bande, haut)])
	dessin.append(Vector2(demi + bande, haut))
	dessin.append(Vector2(demi + bande, 0.0))
	dessin.append(Vector2(demi, 0.0))
	for i in 9:
		dessin.append(Vector2(0.0, epaule) + Vector2.from_angle(PI * i / 8.0) * demi)
	dessin.append(Vector2(-demi, 0.0))
	return dessin


# De gauche à droite : le bas, l'épaule, l'arc jusqu'à la pointe, puis l'autre côté.
static func _ligne_ogive(demi: float, epaule: float) -> PackedVector2Array:
	var ligne := PackedVector2Array([Vector2(-demi, 0.0)])
	for i in 7:
		var angle := deg_to_rad(60.0 * i / 6.0)
		ligne.append(Vector2(demi - 2.0 * demi * cos(angle), epaule + 2.0 * demi * sin(angle)))
	for i in range(5, -1, -1):
		var angle := deg_to_rad(60.0 * i / 6.0)
		ligne.append(Vector2(-demi + 2.0 * demi * cos(angle), epaule + 2.0 * demi * sin(angle)))
	ligne.append(Vector2(demi, 0.0))
	return ligne


# --- La fin ------------------------------------------------------------------------------

## Tous les morceaux en une seule forme (null s'il n'y en a aucun).
func fermer(materiau: Material) -> ArrayMesh:
	if points.is_empty():
		return null
	var listes: Array = []
	listes.resize(Mesh.ARRAY_MAX)
	listes[Mesh.ARRAY_VERTEX] = points
	listes[Mesh.ARRAY_NORMAL] = normales
	listes[Mesh.ARRAY_COLOR] = couleurs
	listes[Mesh.ARRAY_TEX_UV] = images
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listes)
	forme.surface_set_material(0, materiau)
	# Gardées pour pouvoir la coller à d'autres (FusionDecor) sans relire la carte graphique.
	forme.set_meta(FusionDecor.NOTE, listes)
	return forme


## Un nœud qui montre cette forme (sans ombre portée, sauf si on la demande).
static func montrer(parent: Node3D, forme: Mesh, ombre: bool = false) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = forme
	if not ombre:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance
