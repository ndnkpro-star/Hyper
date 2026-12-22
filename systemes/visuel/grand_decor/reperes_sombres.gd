# reperes_sombres.gd
# Les grands REPÈRES provisoires des mondes sombres (étape 458, demande du 22/12/2026 : des
# arrière-plans plus variés) : ce qu'on voit derrière le mur du fond ; chaque salle en tire un au
# hasard (GrandDecor.reperes).
# Crypte : une cathédrale, une colline de tombes, un clocher brisé, une faucheuse géante.
# Volcan : une forge de titan, un crâne de dragon, une citadelle noire, des orgues de basalte.
# Versions faites en code, en attendant celles de l'atelier 3D (docs/MODELES_DECORS.md) : même
# nom, même taille, même repère (l'origine au sol, au milieu ; le devant vers +Z).
class_name ReperesSombres
extends RefCounted

const PIERRE := Color(0.46, 0.42, 0.58)
const PIERRE_SOMBRE := Color(0.34, 0.31, 0.45)
const PIERRE_CLAIRE := Color(0.58, 0.54, 0.7)
const ARDOISE := Color(0.3, 0.22, 0.45)
const FER := Color(0.2, 0.19, 0.26)
const BRONZE := Color(0.72, 0.52, 0.28)
const BOIS := Color(0.32, 0.23, 0.26)
const HERBE := Color(0.26, 0.31, 0.38)
const TERRE := Color(0.29, 0.25, 0.35)
const COULEUR_OS := Color(0.86, 0.83, 0.74)
const NOIR := Color(0.1, 0.08, 0.13)
const ROCHE := Color(0.24, 0.17, 0.17)
const ROCHE_CLAIRE := Color(0.4, 0.27, 0.24)
const OBSIDIENNE := Color(0.2, 0.16, 0.22)
const ACIER := Color(0.42, 0.37, 0.4)
const LAVE_VIVE := Color(1.0, 0.72, 0.24)
const LAVE := Color(1.0, 0.45, 0.1)
const BLANC := Color(1.0, 1.0, 1.0)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var lave := FormesDecor.new()
	var lueur := FormesDecor.new()
	match nom:
		"cathedrale":
			_cathedrale(f, lueur)
		"colline_tombes":
			_colline_aux_tombes(f, lueur)
		"clocher_brise":
			_clocher(f, lueur)
		"faucheuse":
			_faucheuse(f, lueur)
		"forge_titan":
			_forge(f, lave, lueur)
		"crane_dragon":
			_crane_de_dragon(f, lave, lueur)
		"citadelle_noire":
			_citadelle(f, lave, lueur)
		"orgues_basalte":
			_orgues(f, lave)
		_:
			return {}
	var parties: Dictionary = {"": f}
	if not lave.points.is_empty():
		parties["Lave"] = lave
	if not lueur.points.is_empty():
		parties["Lueur"] = lueur
	return parties


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Une flèche carrée au toit pointu (« taille » : largeur, hauteur du mur, hauteur du toit).
static func _fleche(f: FormesDecor, place: Transform3D, taille: Vector3, mur: Color,
		toit: Color) -> void:
	f.boite(place, Vector3(taille.x, taille.y, taille.x), mur, 0.94)
	f.boite(place * _en(0.0, taille.y, 0.0), Vector3(taille.x * 1.18, 0.22, taille.x * 1.18),
			mur.darkened(0.2))
	f.cone(Vector3(0.0, taille.y + 0.22, 0.0), taille.x * 0.72, 0.0, taille.z, 4, toit,
			place * _en(0.0, 0.0, 0.0, PI / 4.0))


# --- Crypte -----------------------------------------------------------------------------

# Une cathédrale gothique : deux flèches, une grande rosace allumée, une nef au toit d'ardoise.
static func _cathedrale(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, -0.1, -0.6), Vector3(9.0, 0.5, 6.4), PIERRE_SOMBRE)
	# La nef : ses murs, puis son toit en pente (un profil triangulaire couché vers le fond).
	f.boite(_en(0.0, 0.4, -1.4), Vector3(3.4, 3.6, 4.6), PIERRE)
	var pignon := PackedVector2Array([Vector2(-1.95, 0.0), Vector2(1.95, 0.0), Vector2(0.0, 2.3)])
	f.profil(pignon, 4.8, _en(0.0, 4.0, -1.5), ARDOISE)
	f.profil(pignon, 0.4, _en(0.0, 4.02, 1.0), PIERRE_CLAIRE)
	# Les bas-côtés et leurs arcs-boutants.
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 2.55, 0.4, -1.6), Vector3(1.7, 1.9, 4.0), PIERRE_SOMBRE)
		f.boite(_en(cote * 2.55, 2.3, -1.6, 0.0, -0.35 * cote), Vector3(1.95, 0.22, 4.2), ARDOISE)
		for i in 3:
			var z := 0.0 - 1.5 * i
			f.boite(_en(cote * 3.75, 0.0, z), Vector3(0.5, 3.0, 0.5), PIERRE)
			f.cone(Vector3(cote * 3.75, 3.0, z), 0.34, 0.0, 0.9, 4, PIERRE_CLAIRE)
			f.tube(PackedVector3Array([Vector3(cote * 3.7, 2.7, z), Vector3(cote * 2.7, 3.5, z),
				Vector3(cote * 1.6, 3.7, z)]), PackedFloat32Array([0.16, 0.14, 0.14]), 5, PIERRE)
		# Une des deux tours a perdu sa flèche.
		_fleche(f, _en(cote * 2.35, 0.3, 1.0), Vector3(1.5, 5.2 if cote < 0.0 else 4.3,
				3.6 if cote < 0.0 else 0.05), PIERRE, ARDOISE)
		for y: float in [1.2, 3.1]:
			lueur.profil(FormesDecor.dessin_ogive_pleine(0.36, 0.62), 0.1,
					_en(cote * 2.35, y, 1.75), BLANC)
		for x: float in [-0.62, 0.62]:
			f.cone(Vector3(cote * 2.35 + x, 5.6 if cote < 0.0 else 4.7, 1.6), 0.16, 0.0, 0.85, 4,
					PIERRE_CLAIRE)
	for i in 3:
		f.boite(_en(1.75 + 0.55 * i, 4.75, 0.7, 0.3 * i), Vector3(0.45, 0.55 - 0.12 * i, 0.5),
				PIERRE)
	# La façade : la rosace, ses rayons de pierre, le portail et ses marches.
	f.boite(_en(0.0, 0.4, 0.95), Vector3(3.2, 3.7, 0.5), PIERRE)
	var rosace := PackedVector2Array()
	for k in 16:
		rosace.append(Vector2.from_angle(TAU * k / 16.0) * 1.02)
	lueur.profil(rosace, 0.1, _en(0.0, 3.35, 1.22), BLANC)
	for k in 8:
		var tour := Basis(Vector3.BACK, TAU * k / 8.0)
		var pied := Vector3(0.0, 3.35, 1.26)
		f.boite(Transform3D(tour, pied), Vector3(0.09, 1.04, 0.12), PIERRE_SOMBRE)
		f.boite(Transform3D(tour, pied + tour * Vector3(0.0, 1.0, 0.0)), Vector3(0.88, 0.17, 0.24),
				PIERRE_CLAIRE)
	f.profil(FormesDecor.dessin_ogive(1.0, 0.85, 0.28), 0.5, _en(0.0, 0.4, 1.3), PIERRE_CLAIRE)
	lueur.profil(FormesDecor.dessin_ogive_pleine(0.86, 0.75), 0.08, _en(0.0, 0.4, 1.24), BLANC)
	for i in 3:
		f.boite(_en(0.0, 0.26 - 0.13 * i, 1.7 + 0.36 * i), Vector3(1.9 + 0.4 * i, 0.14, 0.4),
				PIERRE_SOMBRE if i % 2 == 0 else PIERRE)


# Une butte couverte de tombes de travers, un arbre mort tordu, un petit mausolée, des lanternes.
static func _colline_aux_tombes(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.6, 0.0), Vector3(4.9, 1.9, 3.7), HERBE, 0.06, true)
	f.boule(Vector3(1.3, 0.0, -1.0), Vector3(2.9, 2.0, 2.2), HERBE.darkened(0.12), 0.06, true)
	# L'arbre mort, tout en haut.
	var pied := Vector3(1.5, 1.7, -1.2)
	f.tube(PackedVector3Array([pied, pied + Vector3(-0.25, 1.3, 0.1), pied + Vector3(0.15, 2.6,
			0.0),
		pied + Vector3(-0.2, 3.7, 0.2)]), PackedFloat32Array([0.55, 0.36, 0.3, 0.18]), 7, BOIS)
	var branches: Array[Array] = [
		[Vector3(-0.1, 1.9, 0.0), Vector3(-1.3, 2.8, 0.3), Vector3(-2.3, 2.7, 0.6)],
		[Vector3(0.1, 2.4, 0.0), Vector3(1.3, 3.2, 0.2), Vector3(1.9, 4.2, 0.0)],
		[Vector3(-0.2, 3.5, 0.2), Vector3(-1.0, 4.4, 0.0), Vector3(-0.9, 5.3, -0.2)],
		[Vector3(-0.2, 3.5, 0.2), Vector3(0.6, 4.3, 0.5), Vector3(0.8, 5.0, 0.9)],
		[Vector3(-1.2, 2.75, 0.3), Vector3(-1.6, 3.5, 0.1), Vector3(-2.2, 3.9, 0.1)],
	]
	for branche in branches:
		f.tube(PackedVector3Array([pied + branche[0], pied + branche[1], pied + branche[2]]),
				PackedFloat32Array([0.2, 0.13, 0.03]), 5, BOIS)
	for k in 5:
		var sens := Vector3(cos(k * 1.3), 0.0, sin(k * 1.3))
		f.tube(PackedVector3Array([pied + Vector3.UP * 0.3 + sens * 0.3, pied + sens * 1.1
				+ Vector3.DOWN * 0.15]), PackedFloat32Array([0.22, 0.05]), 5, BOIS)
	# Une lanterne pendue à une branche, une autre au pied du chemin.
	for lieu: Vector3 in [pied + Vector3(-2.2, 1.75, 0.6), Vector3(-0.6, 1.4, 2.2)]:
		f.boite(Transform3D(Basis(), lieu + Vector3.UP * 0.42), Vector3(0.4, 0.1, 0.4), FER)
		f.boite(Transform3D(Basis(), lieu + Vector3.UP * 0.52), Vector3(0.06, 0.4, 0.06), FER)
		lueur.boite(Transform3D(Basis(), lieu), Vector3(0.28, 0.42, 0.28), BLANC)
		f.boite(Transform3D(Basis(), lieu + Vector3.DOWN * 0.08), Vector3(0.38, 0.09, 0.38), FER)
	# Les tombes : des stèles rondes, des croix, toutes de travers.
	var tombes: Array[Vector4] = [
		Vector4(-3.3, 0.55, 1.2, 0.2), Vector4(-1.9, 0.85, 1.7, -0.14), Vector4(0.4, 0.95, 1.9,
				0.1),
		Vector4(1.8, 1.0, 1.6, -0.22), Vector4(3.4, 0.65, 0.9, 0.24), Vector4(-0.4, 1.35, 0.6,
				0.12),
		Vector4(-3.9, 0.25, 0.1, -0.2), Vector4(3.0, 1.35, -0.3, 0.1)
	]
	for i in tombes.size():
		var t := tombes[i]
		var place := _en(t.x, t.y - 0.35, t.z, 0.25 * sin(i * 2.0), t.w)
		if i % 3 == 1:
			f.boite(place, Vector3(0.26, 1.75, 0.24), PIERRE_CLAIRE)
			f.boite(place * _en(0.0, 1.1, 0.0), Vector3(1.0, 0.26, 0.24), PIERRE_CLAIRE)
			continue
		var stele := PackedVector2Array([Vector2(-0.42, 0.0), Vector2(-0.42, 1.0)])
		for k in range(1, 6):
			stele.append(Vector2(0.0, 1.0) + Vector2.from_angle(PI - PI * k / 6.0) * 0.42)
		stele.append_array(PackedVector2Array([Vector2(0.42, 1.0), Vector2(0.42, 0.0)]))
		f.profil(stele, 0.26, place, PIERRE if i % 2 == 0 else PIERRE_CLAIRE)
		f.boite(place * _en(0.0, 0.0, 0.6), Vector3(0.95, 0.42, 1.1), TERRE, 0.8)
	# Le mausolée, à gauche, sa porte entrouverte sur une lueur.
	f.boite(_en(-2.3, 0.7, -1.2, 0.15), Vector3(2.2, 1.7, 1.9), PIERRE)
	var toit := PackedVector2Array([Vector2(-1.35, 0.0), Vector2(1.35, 0.0), Vector2(0.0, 0.95)])
	f.profil(toit, 2.2, _en(-2.3, 2.4, -1.2, 0.15), ARDOISE)
	for x: float in [-0.85, 0.85]:
		f.cone(Vector3(x, 0.7, 1.05), 0.17, 0.15, 1.7, 7, PIERRE_CLAIRE, _en(-2.3, 0.0, -1.2, 0.15))
	f.boite(_en(-2.3, 0.7, -1.2, 0.15) * _en(0.0, 0.0, 0.93), Vector3(0.8, 1.25, 0.12), NOIR)
	lueur.boite(_en(-2.3, 0.7, -1.2, 0.15) * _en(0.16, 0.0, 0.97), Vector3(0.24, 1.15, 0.12), BLANC)
	# Une grille de fer tordue devant.
	for i in 9:
		var x := -3.8 + 0.9 * i
		f.boite(_en(x, 0.05 + 0.25 * cos(x * 0.33), 2.75 - 0.05 * x * x, 0.0, 0.07 * sin(i * 3.0)),
				Vector3(0.09, 1.25, 0.09), FER)


# Un clocher penché dont la chambre des cloches est ouverte : on voit la grosse cloche de bronze.
static func _clocher(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.5, 0.0), Vector3(3.6, 1.0, 2.9), TERRE, 0.1, true)
	var tour := Transform3D(Basis(Vector3.BACK, -0.13), Vector3(0.2, 0.0, -0.3))
	f.boite(tour, Vector3(3.2, 0.7, 3.2), PIERRE_SOMBRE)
	for i in 4:
		f.boite(tour * _en(0.0, 0.7 + 1.0 * i, 0.0), Vector3(2.7 - 0.06 * i, 1.0, 2.7 - 0.06 * i),
				PIERRE if i % 2 == 0 else PIERRE_CLAIRE.darkened(0.1))
	for x: float in [-1.35, 1.35]:
		for z: float in [-1.35, 1.35]:
			f.boite(tour * _en(x, 0.0, z), Vector3(0.55, 4.9, 0.55), PIERRE_SOMBRE, 0.85)
	# Une fenêtre haute et étroite, encore éclairée ; l'horloge arrêtée.
	lueur.profil(FormesDecor.dessin_ogive_pleine(0.42, 0.8), 0.1, tour * _en(0.0, 0.95, 1.35), BLANC)
	var rond := PackedVector2Array()
	for k in 14:
		rond.append(Vector2.from_angle(TAU * k / 14.0) * 0.72)
	f.profil(rond, 0.16, tour * _en(0.0, 3.55, 1.32), COULEUR_OS)
	f.boite(tour * _en(0.0, 3.52, 1.43), Vector3(0.09, 0.56, 0.05), NOIR)
	f.boite(tour * _en(0.0, 3.55, 1.43, 0.0, -1.9), Vector3(0.09, 0.42, 0.05), NOIR)
	# La chambre des cloches : quatre piliers, la cloche, un morceau de toit.
	f.boite(tour * _en(0.0, 4.75, 0.0), Vector3(3.2, 0.28, 3.2), PIERRE_SOMBRE)
	for x: float in [-1.2, 1.2]:
		for z: float in [-1.2, 1.2]:
			var haut := 1.15 if x > 0.0 and z > 0.0 else 2.3
			f.boite(tour * _en(x, 5.0, z), Vector3(0.46, haut, 0.46), PIERRE)
	f.boite(tour * _en(-0.1, 7.1, 0.0), Vector3(2.5, 0.24, 0.3), BOIS)
	f.cone(Vector3(0.0, 5.55, 0.1), 0.95, 0.6, 0.75, 10, BRONZE, tour)
	f.cone(Vector3(0.0, 6.3, 0.1), 0.6, 0.3, 0.6, 10, BRONZE, tour)
	f.cone(Vector3(0.0, 5.42, 0.1), 1.04, 0.96, 0.15, 10, BRONZE.darkened(0.25), tour)
	f.boule(Vector3(0.0, 5.35, 0.1), Vector3(0.2, 0.24, 0.2), FER, 0.0, false, tour)
	var pans: Array[Vector3] = [Vector3(-1.7, 7.3, 1.7), Vector3(-1.7, 7.3, -1.7), Vector3(1.7,
			7.3, -1.7)]
	var pointe := tour * Vector3(-0.1, 10.2, 0.0)
	for i in 2:
		var a := tour * pans[i]
		var b := tour * pans[i + 1]
		f.triangle(a, b, pointe, (a + b) / 2.0 - tour * Vector3(0.0, 7.3, 0.0), ARDOISE)
	f.triangle(tour * pans[0], tour * Vector3(0.1, 7.3, 1.7), pointe, Vector3.BACK,
			ARDOISE.lightened(0.08))
	for bloc: Vector4 in [Vector4(2.4, 1.5, 0.8, 0.4), Vector4(1.4, 2.2, 0.6, -0.5),
		Vector4(-2.3, 1.7, 0.6, 0.9)]:
		f.boite(_en(bloc.x, 0.1, bloc.y, bloc.w, 0.15), Vector3(bloc.z, bloc.z * 0.7, bloc.z),
				PIERRE)
	# Des corbeaux sur le toit cassé.
	for lieu: Vector3 in [Vector3(1.1, 6.3, 1.2), Vector3(1.25, 7.5, -1.2), Vector3(-1.4, 7.55,
			1.6)]:
		var place := tour * _en(lieu.x, lieu.y, lieu.z, lieu.x)
		f.boule(Vector3.ZERO, Vector3(0.17, 0.2, 0.3), NOIR, 0.0, false, place)
		f.boule(Vector3(0.0, 0.22, 0.2), Vector3(0.13, 0.13, 0.14), NOIR, 0.0, false, place)
		f.cone(Vector3.ZERO, 0.05, 0.0, 0.2, 4, BRONZE, place * Transform3D(Basis(Vector3.RIGHT,
				PI / 2.0),
				Vector3(0.0, 0.22, 0.32)))


# Une statue géante de la Mort : une robe à capuche, une faux, une lanterne verte.
static func _faucheuse(f: FormesDecor, lueur: FormesDecor) -> void:
	f.cone(Vector3(0.0, -0.1, 0.0), 2.5, 2.3, 0.6, 8, PIERRE_SOMBRE)
	f.cone(Vector3(0.0, 0.5, 0.0), 2.0, 1.85, 0.5, 8, PIERRE)
	# La robe, aux plis droits, et les épaules.
	f.cone(Vector3(0.0, 1.0, 0.0), 1.65, 1.05, 3.0, 9, PIERRE)
	for k in 9:
		var angle := TAU * k / 9.0
		var bas := Vector3(cos(angle) * 1.62, 1.0, sin(angle) * 1.62)
		var haut := Vector3(cos(angle) * 1.0, 4.0, sin(angle) * 1.0)
		f.tube(PackedVector3Array([bas, haut]), PackedFloat32Array([0.24, 0.13]), 5, PIERRE_CLAIRE)
	f.boule(Vector3(0.0, 4.25, 0.0), Vector3(1.55, 0.85, 1.05), PIERRE, 0.0, true)
	# La capuche, penchée vers la salle, et le visage dans l'ombre (deux yeux verts).
	var tete := Transform3D(Basis(Vector3.RIGHT, 0.32), Vector3(0.0, 5.25, 0.35))
	f.boule(Vector3.ZERO, Vector3(0.92, 1.12, 1.0), PIERRE, 0.0, true, tete)
	f.cone(Vector3(0.0, 0.55, -0.45), 0.55, 0.0, 1.25, 7, PIERRE, tete
			* Transform3D(Basis(Vector3.RIGHT, -0.55), Vector3.ZERO))
	f.boule(Vector3(0.0, -0.12, 0.45), Vector3(0.64, 0.8, 0.62), NOIR, 0.0, true, tete)
	for x: float in [-0.24, 0.24]:
		lueur.boule(Vector3(x, 0.0, 1.02), Vector3(0.12, 0.09, 0.07), BLANC, 0.0, false, tete)
	# Les bras, la faux à droite, la lanterne tendue à gauche.
	f.tube(PackedVector3Array([Vector3(1.25, 4.3, 0.1), Vector3(1.9, 3.5, 0.7), Vector3(1.75, 3.5,
			1.3)]),
			PackedFloat32Array([0.5, 0.42, 0.5]), 7, PIERRE)
	f.tube(PackedVector3Array([Vector3(-1.25, 4.3, 0.1), Vector3(-1.9, 3.7, 0.9), Vector3(-2.1,
			3.9, 1.7)]),
			PackedFloat32Array([0.5, 0.42, 0.5]), 7, PIERRE)
	f.tube(PackedVector3Array([Vector3(1.6, 0.3, 1.6), Vector3(1.75, 3.5, 1.4), Vector3(1.95, 7.2,
			1.0)]),
			PackedFloat32Array([0.12, 0.12, 0.1]), 6, BOIS.lightened(0.12))
	var lame := PackedVector2Array([
		Vector2(0.15, 0.1), Vector2(-0.9, 0.62), Vector2(-2.1, 0.55), Vector2(-3.4, -0.35),
		Vector2(-2.2, 0.05), Vector2(-1.1, 0.1), Vector2(0.1, -0.35)
	])
	f.profil(lame, 0.16, _en(1.95, 7.0, 1.0), PIERRE_CLAIRE.lightened(0.2))
	f.boite(_en(-2.1, 3.35, 1.85), Vector3(0.07, 0.5, 0.07), FER)
	f.boite(_en(-2.1, 3.2, 1.85), Vector3(0.72, 0.16, 0.72), FER)
	lueur.boite(_en(-2.1, 2.55, 1.85), Vector3(0.5, 0.65, 0.5), BLANC)
	f.boite(_en(-2.1, 2.4, 1.85), Vector3(0.68, 0.15, 0.68), FER)
	for k in 4:
		var coin := Vector2.from_angle(PI / 4.0 + PI * k / 2.0) * 0.42
		f.boite(_en(-2.1 + coin.x, 2.5, 1.85 + coin.y), Vector3(0.08, 0.72, 0.08), FER)
	# Des crânes et des cierges éteints à ses pieds.
	for i in 5:
		var angle := 0.45 + 0.55 * i
		var lieu := Vector3(cos(angle) * 2.15, 0.62, sin(angle) * 2.15)
		f.boule(lieu, Vector3(0.26, 0.24, 0.27), COULEUR_OS, 0.0, true)
		for x: float in [-0.09, 0.09]:
			f.boite(Transform3D(Basis(), lieu + Vector3(x, -0.02, 0.23)), Vector3(0.09, 0.09,
					0.06), NOIR)


# --- Volcan -----------------------------------------------------------------------------

# Un ruisseau de lave qui part de là, va jusqu'au bord du rocher et tombe le long de la falaise.
static func _couler(lave: FormesDecor, x: float, depart: float, large: float) -> void:
	var bord := 3.75
	lave.boite(_en(x, -0.1, (depart + bord) / 2.0), Vector3(large, 0.2, bord - depart), LAVE)
	var chute := Transform3D(Basis(Vector3.RIGHT, PI - 0.24), Vector3(x, 0.1, bord))
	lave.boite(chute, Vector3(large, 7.5, 0.3), LAVE_VIVE)


# La forge d'un titan : une enclume grande comme une maison, le marteau posé dessus, un four
# rougeoyant et ses cheminées, une rigole de lave.
static func _forge(f: FormesDecor, lave: FormesDecor, lueur: FormesDecor) -> void:
	f.boite(_en(0.0, -0.1, 0.0), Vector3(9.4, 0.45, 5.6), ROCHE)
	# Le four : un dôme de pierre, sa gueule de lave, deux cheminées.
	f.cone(Vector3(-2.6, 0.3, -1.2), 2.0, 1.5, 2.3, 10, ROCHE_CLAIRE)
	f.cone(Vector3(-2.6, 2.6, -1.2), 1.5, 0.7, 0.9, 10, ROCHE)
	f.profil(FormesDecor.dessin_plein_cintre(1.5, 0.5, 0.35, 0.3), 0.6, _en(-2.6, 0.35, 0.65),
			ACIER)
	lave.boite(_en(-2.6, 0.35, 0.55), Vector3(1.5, 1.2, 0.2), LAVE_VIVE)
	for cheminee: Vector3 in [Vector3(-3.4, 2.9, -1.7), Vector3(-1.9, 2.9, -1.8)]:
		f.cone(cheminee, 0.5, 0.42, 2.6, 8, ROCHE_CLAIRE)
		f.cone(cheminee + Vector3.UP * 2.6, 0.56, 0.56, 0.24, 8, ROCHE)
		lueur.cone(cheminee + Vector3.UP * 2.8, 0.36, 0.3, 0.08, 8, BLANC)
	# L'enclume : le pied, la taille, la table et sa corne.
	f.boite(_en(1.9, 0.3, 0.0), Vector3(2.7, 0.55, 1.9), OBSIDIENNE)
	f.boite(_en(1.9, 0.85, 0.0), Vector3(2.0, 0.95, 1.2), ACIER, 0.75)
	f.boite(_en(1.9, 1.75, 0.0), Vector3(3.2, 0.85, 1.6), ACIER)
	f.boite(_en(1.9, 2.55, 0.0), Vector3(3.3, 0.12, 1.65), ACIER.lightened(0.22))
	f.tube(PackedVector3Array([Vector3(3.4, 2.2, 0.0), Vector3(4.4, 2.35, 0.0), Vector3(5.1, 2.6,
			0.0)]),
			PackedFloat32Array([0.62, 0.4, 0.05]), 8, ACIER)
	# Une lame rougie sur l'enclume, et le marteau qui repose à côté.
	lueur.boite(_en(1.4, 2.68, 0.2, 0.25), Vector3(2.6, 0.12, 0.42), BLANC)
	f.boite(_en(-0.15, 2.65, 0.45, 0.25), Vector3(0.8, 0.26, 0.26), BOIS)
	var marteau := Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.5), Vector3(3.6,
			0.35, 1.9))
	f.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, 3.9, 0.0)]), PackedFloat32Array([0.2,
			0.17]), 7,
			BOIS, marteau)
	f.boite(marteau * _en(0.0, 3.5, 0.0), Vector3(2.3, 1.2, 1.2), ACIER)
	for x: float in [-1.15, 1.15]:
		f.boite(marteau * _en(x, 3.42, 0.0), Vector3(0.26, 1.36, 1.36), OBSIDIENNE)
	# La rigole de lave, du four au bord, et des chaînes.
	lave.boite(_en(-2.6, 0.36, 1.7), Vector3(0.8, 0.06, 2.2), LAVE)
	_couler(lave, -2.6, 2.7, 0.8)
	for x: float in [-3.15, -2.05]:
		f.boite(_en(x, 0.3, 1.8), Vector3(0.28, 0.26, 2.0), ROCHE_CLAIRE)
	for i in 8:
		f.boite(_en(-0.6 + 0.02 * i, 4.6 - 0.42 * i, -1.6, PI / 2.0 * (i % 2)), Vector3(0.34, 0.46,
				0.12),
				ACIER.darkened(0.2))
	f.boite(_en(-0.6, 0.3, -1.6), Vector3(0.5, 5.2, 0.5), OBSIDIENNE)
	f.boite(_en(0.2, 5.4, -1.6), Vector3(2.2, 0.35, 0.5), OBSIDIENNE)


# Le crâne d'un dragon grand comme une maison, posé au bord : la lave coule de sa gueule.
static func _crane_de_dragon(f: FormesDecor, lave: FormesDecor, lueur: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.5, -0.3), Vector3(4.6, 0.9, 3.0), ROCHE, 0.12, true)
	var clair := COULEUR_OS.darkened(0.12)
	var ombre := COULEUR_OS.darkened(0.32)
	# Le crâne et le museau.
	f.boule(Vector3(0.0, 2.6, -1.1), Vector3(2.0, 1.6, 1.6), clair, 0.0, true)
	f.boite(Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0.0, 1.9, 1.0)), Vector3(2.3, 1.1,
			2.9), clair,
			0.72)
	f.boite(Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0.0, 2.95, 0.7)), Vector3(0.55, 0.3,
			2.5),
			ombre, 0.6)
	for cote: float in [-1.0, 1.0]:
		# L'arcade, l'œil qui brûle encore, la narine.
		f.boite(_en(cote * 1.12, 2.95, 0.15, 0.35 * cote, -0.3 * cote), Vector3(1.2, 0.42, 0.9),
				ombre)
		f.boule(Vector3(cote * 1.12, 2.55, 0.32), Vector3(0.5, 0.42, 0.34), NOIR, 0.0, true)
		lueur.boule(Vector3(cote * 1.12, 2.55, 0.52), Vector3(0.24, 0.24, 0.2), BLANC)
		f.boite(_en(cote * 0.5, 2.45, 2.35, 0.3 * cote), Vector3(0.36, 0.24, 0.24), NOIR)
		# Les crocs du haut et du bas, la mâchoire ouverte.
		for i in 4:
			f.cone(Vector3.ZERO, 0.17, 0.0, 0.72 - 0.07 * i, 5, BLANC.darkened(0.06),
					Transform3D(Basis(Vector3.RIGHT, PI), Vector3(cote * (0.78 + 0.07 * i),
							1.75 + 0.07 * i,
					2.15 - 0.55 * i)))
			f.cone(Vector3(cote * (0.85 + 0.08 * i), 0.55, 2.1 - 0.6 * i), 0.15, 0.0, 0.55, 5,
					BLANC.darkened(0.06))
		f.boite(Transform3D(Basis(Vector3.UP, 0.09 * cote), Vector3(cote * 0.98, 0.12, 0.7)),
				Vector3(0.52, 0.5, 3.4), ombre)
		# Les grandes cornes recourbées.
		f.tube(PackedVector3Array([
			Vector3(cote * 1.3, 3.5, -1.4), Vector3(cote * 2.6, 4.5, -2.0), Vector3(cote * 3.7,
					4.9, -1.5),
			Vector3(cote * 4.3, 4.7, -0.5), Vector3(cote * 4.4, 4.1, 0.4)
		]), PackedFloat32Array([0.55, 0.45, 0.34, 0.2, 0.03]), 7, ROCHE_CLAIRE)
		f.cone(Vector3(cote * 0.8, 3.9, -1.5), 0.3, 0.0, 1.2, 5, ROCHE_CLAIRE)
	f.boite(_en(0.0, 0.1, 2.2), Vector3(1.7, 0.42, 0.6), ombre)
	# La lave : une langue dans la gueule, puis la chute.
	lave.boite(_en(0.0, 0.5, 0.8), Vector3(1.5, 0.24, 3.2), LAVE_VIVE)
	lave.boite(_en(0.0, 0.0, 2.62), Vector3(1.3, 0.72, 0.2), LAVE)
	_couler(lave, 0.0, 2.6, 1.4)
	for i in 5:
		f.boite(Transform3D(Basis(Vector3.RIGHT, 0.4), Vector3(0.0, 3.6 - 0.42 * i,
				-2.3 - 0.5 * i)),
				Vector3(0.7 - 0.06 * i, 0.5, 0.42), ombre)


# Une forteresse d'obsidienne : des tours en lame, des meurtrières en feu, un pont sur la lave.
static func _citadelle(f: FormesDecor, lave: FormesDecor, lueur: FormesDecor) -> void:
	f.cone(Vector3(0.0, -2.0, -0.4), 4.9, 4.2, 2.1, 9, ROCHE)
	var tours: Array[Vector4] = [
		Vector4(0.0, -1.5, 1.9, 5.4), Vector4(-2.4, -0.7, 1.35, 3.7), Vector4(2.4, -0.8, 1.35, 4.2),
		Vector4(-3.5, 1.0, 1.0, 2.3), Vector4(3.5, 1.0, 1.0, 2.0),
	]
	for i in tours.size():
		var t := tours[i]
		var mur := OBSIDIENNE.lightened(0.1 if i % 2 == 0 else 0.03)
		f.boite(_en(t.x, 0.0, t.y), Vector3(t.z, t.w, t.z), mur, 0.8)
		f.boite(_en(t.x, t.w, t.y), Vector3(t.z * 1.05, 0.3, t.z * 1.05), ROCHE_CLAIRE)
		# Quatre lames dressées au sommet.
		for k in 4:
			var coin := Vector2.from_angle(PI / 4.0 + PI * k / 2.0) * t.z * 0.55
			f.cone(Vector3(t.x + coin.x, t.w, t.y + coin.y), 0.26 * t.z, 0.0, 0.85 * t.z + 0.5, 4,
					mur)
		for y in 2:
			lueur.boite(_en(t.x, t.w * (0.34 + 0.32 * y), t.y + t.z * (0.475 - 0.035 * y)),
					Vector3(t.z * 0.17, t.w * 0.15, 0.14), BLANC)
	# Le rempart et la porte en gueule.
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 2.1, 0.0, 1.35), Vector3(2.4, 1.5, 0.7), OBSIDIENNE)
		for i in 4:
			f.cone(Vector3(cote * (1.15 + 0.62 * i), 1.5, 1.35), 0.24, 0.0, 0.62, 4, ROCHE_CLAIRE)
	f.profil(FormesDecor.dessin_ogive(1.3, 1.0, 0.36), 1.0, _en(0.0, 0.0, 1.4), ROCHE_CLAIRE)
	lave.boite(_en(0.0, 0.0, 1.25), Vector3(1.2, 1.5, 0.2), LAVE_VIVE)
	# Le pont, et la lave des douves.
	f.boite(_en(0.0, -0.05, 2.9), Vector3(1.4, 0.22, 2.4), ACIER.darkened(0.15))
	for x: float in [-0.7, 0.7]:
		for i in 3:
			f.boite(_en(x, 0.17, 2.0 + 0.85 * i), Vector3(0.16, 0.5, 0.16), OBSIDIENNE)
	for cote: float in [-1.0, 1.0]:
		lave.boite(_en(cote * 2.3, -0.35, 2.35), Vector3(2.9, 0.4, 1.1), LAVE)
		_couler(lave, cote * 2.4, 2.8, 0.9)


# De grandes colonnes de basalte à six pans, serrées comme des tuyaux d'orgue ; la lave coule entre.
static func _orgues(f: FormesDecor, lave: FormesDecor) -> void:
	for rang in 5:
		for colonne in 9:
			var x := -4.4 + 1.1 * colonne + 0.55 * (rang % 2)
			var z := 1.9 - 0.95 * rang
			# Plus haut au fond et au milieu, en escalier.
			var haut := 0.5 + 1.15 * rang + 1.1 * cos(x
					* 0.42) + 0.75 * sin(colonne * 2.7 + rang * 1.9)
			if absf(x - 1.3) < 0.62 and rang < 4:
				continue
			if haut < 0.45 or absf(x) + 0.5 * absf(z) > 5.4:
				continue
			var teinte := ROCHE_CLAIRE if (rang + colonne) % 3 == 0 else ROCHE.lightened(0.05)
			f.cone(Vector3(x, -1.5, z), 0.62, 0.6, haut + 1.5, 6, teinte)
			f.cone(Vector3(x, haut, z), 0.6, 0.5, 0.1, 6, ROCHE_CLAIRE.lightened(0.12))
	# La chute de lave, en marches, dans le creux.
	var marches: Array[Vector3] = [Vector3(4.1, -1.7, 1.6), Vector3(2.7, -0.75, 1.1),
		Vector3(1.5, 0.2, 1.1), Vector3(0.6, 1.15, 1.2)]
	for i in marches.size():
		var m := marches[i]
		lave.boite(_en(1.3, m.x - 1.55, m.y + 0.42), Vector3(0.95, 1.6, 0.12), LAVE_VIVE)
		lave.boite(_en(1.3, m.x - 1.6, m.y + 0.95), Vector3(1.05, 0.12, m.z), LAVE)
	_couler(lave, 1.3, 2.2, 1.1)
	# Un monolithe gravé de runes, planté devant.
	var pierre := _en(-3.3, -0.1, 2.3, 0.3, 0.12)
	f.boite(pierre, Vector3(1.0, 2.7, 0.55), OBSIDIENNE, 0.8)
	for i in 3:
		lave.boite(pierre * _en(0.12 * (i - 1), 0.55 + 0.62 * i, 0.27 - 0.03 * i, 0.0,
				0.7 - 0.7 * i),
				Vector3(0.42, 0.1, 0.05), LAVE_VIVE)
