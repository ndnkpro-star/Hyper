# sol_echiquier.gd
# Le sol de l'Échiquier (étape 509) : un grand échiquier de pierre en ruine. De grandes dalles
# ivoire et bleu nuit, posées sur de la terre ; certaines manquent, d'autres sont fendues ou ont
# perdu un coin ; des chemins de terre traversent la salle, là où les dalles ont été enlevées ; et
# çà et là, un trou d'obus.
# Tout est fait en code, dans UNE seule forme : un seul dessin par image pour tout le sol.
# Rien de tout cela ne change le jeu : on marche dessus comme sur un sol plat.
class_name SolEchiquier
extends RefCounted

## Le côté d'une case (m), et la moitié du joint entre deux dalles.
const COTE: float = 2.0
const JOINT: float = 0.03
## Le dessus des dalles et la terre, par rapport au sol de la salle (m). Les ronds rouges des
## attaques sont dessinés à 0,03 m : les dalles restent en dessous.
const HAUT_DALLE: float = 0.006
const BAS_TERRE: float = -0.05
## Un chemin de terre : la moitié de sa largeur (m). Une dalle dont le milieu est à moins de
## DALLE_ENLEVEE du milieu du chemin a disparu ; un peu plus loin, elle est cassée.
const DEMI_CHEMIN: float = 0.85
const DALLE_ENLEVEE: float = 0.95
## Chance qu'une dalle manque, soit fendue en deux ou trois, ait perdu un coin, ait une fissure.
const CHANCE_TROU: float = 0.05
const CHANCE_FENDUE: float = 0.26
const CHANCE_COIN: float = 0.2
const CHANCE_FISSURE: float = 0.45
## Autour du milieu de la salle (coffre, fontaine, marchand), aucune dalle ne manque par hasard.
const RAYON_MILIEU: float = 2.4

const IVOIRE := Color(0.8, 0.78, 0.74)
const IVOIRE_USE := Color(0.7, 0.68, 0.65)
const NUIT := Color(0.165, 0.165, 0.205)
const NUIT_USEE := Color(0.215, 0.215, 0.26)
const JOINTS := Color(0.12, 0.115, 0.13)
const TERRE := Color(0.35, 0.34, 0.34)
const TERRE_SOMBRE := Color(0.27, 0.26, 0.27)
const TERRE_CLAIRE := Color(0.43, 0.42, 0.41)
const FOND := Color(0.1, 0.095, 0.11)
const SUIE := Color(0.17, 0.16, 0.19)
const FENTE := Color(0.17, 0.16, 0.18)
const FENTE_CLAIRE := Color(0.42, 0.42, 0.47)
## Les anneaux d'un trou d'obus, du dehors au dedans : rayon (part), hauteur (m), couleur.
const ANNEAUX: Array[Array] = [
	[1.5, 0.008, Color(0.39, 0.38, 0.375)], [1.14, 0.11, Color(0.43, 0.42, 0.41)],
	[0.94, 0.08, Color(0.31, 0.3, 0.305)], [0.68, -0.02, Color(0.18, 0.17, 0.185)],
	[0.36, -0.045, Color(0.1, 0.095, 0.11)],
]
const COTES_CRATERE: int = 16

# Le sol vu de dessus (x, z), sa hauteur, son milieu.
var sols: Array[Rect2] = []
var haut: float = 0.0
var milieu := Vector2.ZERO
var hasard: RandomNumberGenerator
# Les chemins de terre (des points x, z) et les trous d'obus (x, z, rayon).
var chemins: Array[PackedVector2Array] = []
var crateres: Array[Vector3] = []
# Le milieu des dalles qui sont là (pour ne rien faire pousser dessus).
var dalles_posees: Array[Vector2] = []
var formes := FormesDecor.new()


func _init(morceaux: Array[Rect2], centre: Vector3, tirage: RandomNumberGenerator) -> void:
	sols = morceaux
	haut = centre.y
	milieu = Vector2(centre.x, centre.z)
	hasard = tirage


## Construit tout le sol et rend l'établi (FormesDecor), prêt à être fermé.
func construire() -> FormesDecor:
	for sol in sols:
		var large := sol.grow(0.5)
		_quadrilatere(large.position, large.end, BAS_TERRE, TERRE)
	for chemin in chemins:
		_battre_le_chemin(chemin)
	for sol in sols:
		_paver(sol)
	for cratere in crateres:
		_creuser(cratere)
	return formes


## La distance (m) de ce point au chemin le plus proche (INF s'il n'y en a pas).
func distance_aux_chemins(point: Vector2) -> float:
	return point.distance_to(_sur_un_chemin(point))


# --- Les dalles --------------------------------------------------------------------------

# Toutes les cases sont sur la même grille (celle du premier morceau du sol) : le damier continue
# d'un morceau à l'autre.
func _paver(sol: Rect2) -> void:
	var grille := sols[0]
	var pas := Vector2(
		grille.size.x / maxf(roundf(grille.size.x / COTE), 1.0),
		grille.size.y / maxf(roundf(grille.size.y / COTE), 1.0)
	)
	var debut := ((sol.position - grille.position) / pas).floor()
	var fin := ((sol.end - grille.position) / pas).ceil()
	for i in range(int(debut.x), int(fin.x)):
		for j in range(int(debut.y), int(fin.y)):
			var case := Rect2(grille.position + Vector2(i, j) * pas, pas).intersection(sol)
			if case.size.x > 0.25 and case.size.y > 0.25:
				_poser_la_dalle(case, posmod(i + j, 2) == 0)


func _poser_la_dalle(case: Rect2, claire: bool) -> void:
	var lieu := case.get_center()
	if _est_enlevee(lieu):
		_montrer_le_trou(case)
		return
	dalles_posees.append(lieu)
	var bord := case.grow(-JOINT)
	var entiere := _coins_de(bord)
	var morceaux: Array[PackedVector2Array] = [entiere]
	morceaux = _casser_au_bord(morceaux, lieu)
	if hasard.randf() < CHANCE_FENDUE:
		for _i in hasard.randi_range(1, 2):
			morceaux = _fendre(morceaux, lieu)
	if hasard.randf() < CHANCE_COIN:
		morceaux = _perdre_un_coin(morceaux, entiere, lieu)
	var teinte := IVOIRE if claire else NUIT
	teinte = teinte.lerp(IVOIRE_USE if claire else NUIT_USEE, hasard.randf())
	for morceau in morceaux:
		if morceau.size() > 2 and _aire(morceau) > 0.03:
			_dessiner_la_dalle(morceau, teinte, claire, morceaux.size() > 1)
	if morceaux.size() == 1 and hasard.randf() < CHANCE_FISSURE:
		_fissurer(bord, FENTE if claire else FENTE_CLAIRE)


# Vrai si la dalle de cette case n'est plus là.
func _est_enlevee(lieu: Vector2) -> bool:
	if distance_aux_chemins(lieu) < DALLE_ENLEVEE:
		return true
	for cratere in crateres:
		if lieu.distance_to(Vector2(cratere.x, cratere.y)) < cratere.z * 0.85:
			return true
	return lieu.distance_to(milieu) > RAYON_MILIEU and hasard.randf() < CHANCE_TROU


# Une dalle au bord d'un chemin ou d'un trou d'obus : il en reste ce qui est de l'autre côté.
func _casser_au_bord(
	morceaux: Array[PackedVector2Array], lieu: Vector2
) -> Array[PackedVector2Array]:
	var chemin := _sur_un_chemin(lieu)
	if chemin.is_finite() and lieu.distance_to(chemin) < DEMI_CHEMIN + COTE * 0.7:
		var vers := (lieu - chemin).normalized()
		var bord := chemin + vers * DEMI_CHEMIN * hasard.randf_range(0.8, 1.1)
		morceaux = _couper(morceaux, bord, vers.rotated(hasard.randf_range(-0.25, 0.25)))
	for cratere in crateres:
		var trou := Vector2(cratere.x, cratere.y)
		if lieu.distance_to(trou) < cratere.z * 1.2 + COTE * 0.7:
			var vers := (lieu - trou).normalized()
			morceaux = _couper(morceaux, trou + vers * cratere.z * 1.18, vers)
	return morceaux


# Une fente qui traverse toute la dalle.
func _fendre(morceaux: Array[PackedVector2Array], lieu: Vector2) -> Array[PackedVector2Array]:
	var sens := Vector2.from_angle(hasard.randf_range(0.0, TAU))
	var point := lieu + sens * hasard.randf_range(-0.45, 0.45)
	var resultat := _couper(morceaux, point + sens * 0.028, sens)
	resultat.append_array(_couper(morceaux, point - sens * 0.028, -sens))
	return resultat


func _perdre_un_coin(
	morceaux: Array[PackedVector2Array], entiere: PackedVector2Array, lieu: Vector2
) -> Array[PackedVector2Array]:
	var coin := entiere[hasard.randi_range(0, 3)]
	var sens := (lieu - coin).normalized().rotated(hasard.randf_range(-0.4, 0.4))
	var point := coin + sens * hasard.randf_range(0.25, 0.75)
	var resultat := _couper(morceaux, point, sens)
	# Une fois sur deux, le bout cassé est encore là, un peu écarté.
	if hasard.randf() < 0.5:
		resultat.append_array(_couper(morceaux, point - sens * 0.07, -sens))
	return resultat


# Ce qui reste de ces morceaux du côté de « sens » (la droite de coupe passe par « point »).
func _couper(
	morceaux: Array[PackedVector2Array], point: Vector2, sens: Vector2
) -> Array[PackedVector2Array]:
	var resultat: Array[PackedVector2Array] = []
	for morceau in morceaux:
		var reste := PackedVector2Array()
		for i in morceau.size():
			var a := morceau[i]
			var b := morceau[(i + 1) % morceau.size()]
			var da := (a - point).dot(sens)
			var db := (b - point).dot(sens)
			if da >= 0.0:
				reste.append(a)
			if da * db < 0.0:
				reste.append(a.lerp(b, da / (da - db)))
		if reste.size() > 2:
			resultat.append(reste)
	return resultat


static func _aire(morceau: PackedVector2Array) -> float:
	var somme := 0.0
	for i in morceau.size():
		somme += morceau[i].cross(morceau[(i + 1) % morceau.size()])
	return absf(somme) / 2.0


# Un morceau de dalle : le dessus, son bord usé, et ses côtés sombres (on les voit comme un trait
# noir entre les dalles). Un morceau cassé penche un peu.
func _dessiner_la_dalle(
	contour: PackedVector2Array, teinte: Color, claire: bool, cassee: bool
) -> void:
	var coeur := Vector2.ZERO
	for point in contour:
		coeur += point / contour.size()
	var pente := Vector2.ZERO
	if cassee:
		pente = Vector2(hasard.randf_range(-0.014, 0.014), hasard.randf_range(-0.014, 0.014))
	var niveau := haut + HAUT_DALLE + hasard.randf_range(-0.008, 0.008)
	var bord := teinte.lightened(0.1) if not claire else teinte.darkened(0.12)
	var dessus := PackedVector3Array()
	var dedans := PackedVector3Array()
	for point in contour:
		var y := niveau + (point - coeur).dot(pente)
		dessus.append(Vector3(point.x, y, point.y))
		var ecart := (coeur - point).limit_length(0.075)
		dedans.append(Vector3(point.x + ecart.x, y, point.y + ecart.y))
	for i in range(1, contour.size() - 1):
		formes.triangle_degrade(dedans[0], dedans[i], dedans[i + 1], Vector3.UP,
			_noircir(dedans[0], teinte), _noircir(dedans[i], teinte),
			_noircir(dedans[i + 1], teinte))
	for i in contour.size():
		var s := (i + 1) % contour.size()
		var a := dessus[i]
		var b := dessus[s]
		var ca := _noircir(a, bord)
		var cb := _noircir(b, bord)
		formes.triangle_degrade(a, b, dedans[s], Vector3.UP, ca, cb, cb)
		formes.triangle_degrade(a, dedans[s], dedans[i], Vector3.UP, ca, cb, ca)
		var bas_a := Vector3(a.x, haut + BAS_TERRE, a.z)
		var bas_b := Vector3(b.x, haut + BAS_TERRE, b.z)
		var dehors := Vector3((a.x + b.x) / 2.0 - coeur.x, 0.0, (a.z + b.z) / 2.0 - coeur.y)
		formes.carre(a, b, bas_b, bas_a, dehors, JOINTS)


# Près d'un trou d'obus, la pierre est noire de suie.
func _noircir(point: Vector3, teinte: Color) -> Color:
	for cratere in crateres:
		var distance := Vector2(point.x, point.z).distance_to(Vector2(cratere.x, cratere.y))
		var part := 1.0 - smoothstep(cratere.z * 1.2, cratere.z * 1.2 + 1.7, distance)
		if part > 0.0:
			teinte = teinte.lerp(SUIE, part * 0.75)
	return teinte


# Une fissure fine en zigzag, qui part d'un bord et s'arrête en route.
func _fissurer(bord: Rect2, couleur: Color) -> void:
	var angle := hasard.randf_range(0.0, TAU)
	var point := bord.get_center() + Vector2.from_angle(angle) * bord.size * 0.48
	point = point.clamp(bord.position, bord.end)
	var y := haut + HAUT_DALLE + 0.014
	var largeur := 0.042
	for i in 4:
		var vers := angle + PI + hasard.randf_range(-0.9, 0.9)
		var suite := point + Vector2.from_angle(vers) * hasard.randf_range(0.22, 0.42)
		if not bord.has_point(suite):
			return
		var travers := (suite - point).orthogonal().normalized()
		var fin := largeur * 0.72 if i < 3 else 0.006
		formes.carre(
			_a_plat(point + travers * largeur, y), _a_plat(point - travers * largeur, y),
			_a_plat(suite - travers * fin, y), _a_plat(suite + travers * fin, y), Vector3.UP,
			couleur
		)
		point = suite
		largeur = fin


# Une dalle qui manque : l'ombre des dalles voisines sur la terre, et quelques débris.
func _montrer_le_trou(case: Rect2) -> void:
	var y := BAS_TERRE + 0.006
	var dedans := case.grow(-0.26)
	var coins := _coins_de(case)
	var petits := _coins_de(dedans)
	var loin := distance_aux_chemins(case.get_center()) > DALLE_ENLEVEE
	if loin:
		for i in 4:
			var s := (i + 1) % 4
			formes.carre_degrade(_a_plat(coins[i], haut + y), _a_plat(coins[s], haut + y),
				_a_plat(petits[s], haut + y), _a_plat(petits[i], haut + y), Vector3.UP,
				TERRE_SOMBRE.darkened(0.35), TERRE)
	for _i in hasard.randi_range(1, 4):
		var lieu := Vector2(hasard.randf_range(dedans.position.x, dedans.end.x),
			hasard.randf_range(dedans.position.y, dedans.end.y))
		_poser_un_debris(lieu, hasard.randf_range(0.08, 0.22))


# Un petit morceau de dalle ou un caillou posé sur la terre.
func _poser_un_debris(lieu: Vector2, taille: float, penche: float = 0.12) -> void:
	var teintes: Array[Color] = [IVOIRE_USE, NUIT_USEE, TERRE_CLAIRE, IVOIRE]
	var tour := Basis.from_euler(Vector3(hasard.randf_range(-penche, penche),
		hasard.randf_range(0.0, TAU), hasard.randf_range(-penche, penche)))
	var dimensions := Vector3(taille, taille * 0.45, taille * hasard.randf_range(0.6, 0.95))
	formes.boite(Transform3D(tour, _a_plat(lieu, haut + BAS_TERRE + 0.01)), dimensions,
		_noircir(_a_plat(lieu, haut), teintes[hasard.randi_range(0, 3)]), 0.78)


# --- Les chemins de terre -----------------------------------------------------------------

# Le point d'un chemin le plus proche de ce lieu (Vector2.INF s'il n'y a pas de chemin).
func _sur_un_chemin(lieu: Vector2) -> Vector2:
	var meilleur := Vector2.INF
	var distance := INF
	for chemin in chemins:
		for i in chemin.size() - 1:
			var point := Geometry2D.get_closest_point_to_segment(lieu, chemin[i], chemin[i + 1])
			if point.distance_to(lieu) < distance:
				distance = point.distance_to(lieu)
				meilleur = point
	return meilleur


# La terre battue : deux bandes plus claires au bord irrégulier, et deux ornières de char.
func _battre_le_chemin(chemin: PackedVector2Array) -> void:
	_une_bande(chemin, 0.0, DEMI_CHEMIN * 1.05, 0.006, TERRE_CLAIRE.lerp(TERRE, 0.55), 0.22)
	_une_bande(chemin, 0.0, DEMI_CHEMIN * 0.62, 0.012, TERRE_CLAIRE, 0.2)
	for cote: float in [-0.42, 0.42]:
		_une_bande(chemin, cote, 0.085, 0.018, TERRE_SOMBRE, 0.3)
	for i in range(1, chemin.size() - 1):
		if hasard.randf() < 0.45:
			var travers := (chemin[i + 1] - chemin[i]).orthogonal().normalized()
			var cote := -1.0 if hasard.randf() < 0.5 else 1.0
			var ecart := travers * cote * DEMI_CHEMIN * hasard.randf_range(0.75, 1.0)
			_poser_un_debris(chemin[i] + ecart, hasard.randf_range(0.1, 0.26))


func _une_bande(
	chemin: PackedVector2Array, decalage: float, demi: float, y: float, couleur: Color,
	bruit: float
) -> void:
	var gauche := PackedVector3Array()
	var droite := PackedVector3Array()
	for i in chemin.size():
		var avant := chemin[maxi(i - 1, 0)]
		var apres := chemin[mini(i + 1, chemin.size() - 1)]
		var travers := (apres - avant).orthogonal().normalized()
		var axe := chemin[i] + travers * decalage
		var niveau := haut + BAS_TERRE + y
		var a := demi * (1.0 + hasard.randf_range(-bruit, bruit))
		var b := demi * (1.0 + hasard.randf_range(-bruit, bruit))
		gauche.append(_a_plat(axe + travers * a, niveau))
		droite.append(_a_plat(axe - travers * b, niveau))
	for i in chemin.size() - 1:
		formes.carre(gauche[i], gauche[i + 1], droite[i + 1], droite[i], Vector3.UP, couleur)


# --- Les trous d'obus ---------------------------------------------------------------------

# Un bourrelet de terre autour d'un creux noir. Le bord du fond (au nord) est plus clair que le
# bord de devant : vu de la caméra, on croit à un vrai trou.
func _creuser(cratere: Vector3) -> void:
	var trou := Vector2(cratere.x, cratere.y)
	var bosses := PackedFloat32Array()
	for _k in COTES_CRATERE:
		bosses.append(hasard.randf_range(0.9, 1.1))
	var cercles: Array[PackedVector3Array] = []
	for anneau in ANNEAUX:
		var cercle := PackedVector3Array()
		for k in COTES_CRATERE:
			var sens := Vector2.from_angle(TAU * k / COTES_CRATERE)
			var point := trou + sens * cratere.z * float(anneau[0]) * bosses[k]
			cercle.append(_a_plat(point, haut + float(anneau[1])))
		cercles.append(cercle)
	for i in ANNEAUX.size() - 1:
		var dehors: Color = ANNEAUX[i][2]
		var dedans: Color = ANNEAUX[i + 1][2]
		for k in COTES_CRATERE:
			var s := (k + 1) % COTES_CRATERE
			var nord := -sin(TAU * (k + 0.5) / COTES_CRATERE)
			var jour := 0.16 * nord if i >= 1 else 0.0
			formes.carre_degrade(cercles[i][k], cercles[i][s], cercles[i + 1][s],
				cercles[i + 1][k], Vector3.UP, _eclairer(dehors, jour), _eclairer(dedans, jour))
	for k in COTES_CRATERE:
		formes.triangle(_a_plat(trou, haut - 0.05), cercles[-1][k],
			cercles[-1][(k + 1) % COTES_CRATERE], Vector3.UP, FOND)
	for k in hasard.randi_range(6, 9):
		var sens := Vector2.from_angle(TAU * k / 8.0 + hasard.randf_range(-0.3, 0.3))
		var lieu := trou + sens * cratere.z * hasard.randf_range(1.05, 1.75)
		_poser_un_debris(lieu, hasard.randf_range(0.2, 0.46), 0.6)


static func _eclairer(teinte: Color, part: float) -> Color:
	return teinte.lightened(part) if part > 0.0 else teinte.darkened(-part * 2.0)


# --- Outils ------------------------------------------------------------------------------

func _quadrilatere(debut: Vector2, fin: Vector2, y: float, couleur: Color) -> void:
	formes.carre(_a_plat(debut, haut + y), _a_plat(Vector2(fin.x, debut.y), haut + y),
		_a_plat(fin, haut + y), _a_plat(Vector2(debut.x, fin.y), haut + y), Vector3.UP, couleur)


static func _coins_de(case: Rect2) -> PackedVector2Array:
	return PackedVector2Array([case.position, Vector2(case.end.x, case.position.y), case.end,
		Vector2(case.position.x, case.end.y)])


static func _a_plat(point: Vector2, y: float) -> Vector3:
	return Vector3(point.x, y, point.y)
