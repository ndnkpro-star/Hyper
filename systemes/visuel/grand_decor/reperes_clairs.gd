# reperes_clairs.gd
# Les grands REPÈRES provisoires des mondes clairs (étape 458, demande du 22/12/2026 : des
# arrière-plans plus variés) : ce qu'on voit derrière le mur du fond, à la place du temple des
# Ruines ou des blocs du Glacier. Chaque salle en tire un au hasard (GrandDecor.reperes).
# Ruines : une tour de guet éventrée, un moulin à eau, un amphithéâtre, un colosse tombé.
# Glacier : un phare gelé, un village d'igloos, un palais de glace, un dragon dans la glace.
# Versions faites en code, en attendant celles de l'atelier 3D (docs/MODELES_DECORS.md) : même
# nom, même taille, même repère (l'origine au sol, au milieu ; le devant vers +Z).
class_name ReperesClairs
extends RefCounted

const PIERRE := Color(0.68, 0.66, 0.6)
const PIERRE_SOMBRE := Color(0.55, 0.54, 0.5)
const MOUSSE := Color(0.42, 0.56, 0.22)
const BOIS := Color(0.45, 0.3, 0.19)
const BOIS_CLAIR := Color(0.6, 0.43, 0.27)
const CREPI := Color(0.88, 0.8, 0.64)
const TUILE := Color(0.74, 0.36, 0.24)
const TUILE_SOMBRE := Color(0.6, 0.27, 0.19)
const TOILE := Color(0.8, 0.22, 0.2)
const NOIR := Color(0.16, 0.14, 0.16)
const NEIGE := Color(0.95, 0.98, 1.0)
const GLACE := Color(0.6, 0.82, 0.98)
const GLACE_SOMBRE := Color(0.38, 0.62, 0.88)
const GLACE_PALE := Color(0.82, 0.94, 1.0)
const ROCHE := Color(0.42, 0.5, 0.66)
const IVOIRE := Color(0.93, 0.89, 0.79)
const BLANC := Color(1.0, 1.0, 1.0)


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var glace := FormesDecor.new()
	var lueur := FormesDecor.new()
	match nom:
		"tour_guet":
			_tour_de_guet(f)
		"moulin_ruine":
			_moulin(f)
		"roue_moulin":
			_roue(f)
		"amphitheatre":
			_amphitheatre(f)
		"colosse_tombe":
			_colosse(f)
		"phare_gele":
			_phare(f, glace, lueur)
		"village_igloos":
			_igloos(f, lueur)
		"palais_glace":
			_palais(f, glace, lueur)
		"dragon_gele":
			_dragon(f, glace)
		_:
			return {}
	var parties: Dictionary = {"": f}
	if not glace.points.is_empty():
		parties["Glace"] = glace
	if not lueur.points.is_empty():
		parties["Lueur"] = lueur
	return parties


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Un point sur un cercle (angle 0 = vers +x, PI / 2 = vers +z, le devant), et l'orientation d'une
# pierre posée là, son devant vers le dehors.
static func _autour(angle: float, rayon: float, y: float = 0.0) -> Transform3D:
	var sens := Vector3(cos(angle), 0.0, sin(angle))
	return Transform3D(Basis(Vector3(sens.z, 0.0, -sens.x), Vector3.UP, sens), sens * rayon
			+ Vector3.UP * y)


# --- Ruines -----------------------------------------------------------------------------

# Une tour ronde dont le devant est tombé : on voit dedans (un plancher, un escalier qui monte), les
# créneaux encore debout derrière, un vieux drapeau, les pierres tombées au pied.
static func _tour_de_guet(f: FormesDecor) -> void:
	var nombre := 14
	f.cone(Vector3.ZERO, 3.0, 2.8, 0.7, nombre, PIERRE_SOMBRE)
	for k in nombre:
		var angle := TAU * (k + 0.5) / nombre
		# 1 derrière, 0 devant : le mur descend vers le devant, en dents de scie.
		var fond := (1.0 - sin(angle)) / 2.0
		var haut := 1.5 + 5.6 * pow(fond, 1.3) + 0.45 * sin(k * 4.3)
		var rangs := maxi(roundi(haut / 1.1), 1)
		for rang in rangs:
			var place := _autour(angle, 2.35 + 0.05 * ((rang + k) % 2), 0.7 + haut * rang / rangs)
			var couleur := PIERRE if (rang + k) % 3 != 0 else PIERRE_SOMBRE
			f.boite(place, Vector3(1.13, haut / rangs + 0.02, 0.62), couleur)
		if fond > 0.55:
			# La corniche et les créneaux.
			f.boite(_autour(angle, 2.5, 0.7 + haut), Vector3(1.2, 0.34, 0.95), PIERRE_SOMBRE)
			if k % 2 == 0:
				f.boite(_autour(angle, 2.62, 1.04 + haut), Vector3(0.78, 0.75, 0.6), PIERRE)
	# Dedans : un plancher de bois à demi tombé, et l'escalier en colimaçon.
	for i in 5:
		f.boite(_en(-1.35 + 0.55 * i, 3.1, -0.75), Vector3(0.46, 0.14, 2.3 - 0.3 * i), BOIS)
	for i in 9:
		var marche := _autour(0.5 - 0.42 * i, 1.55, 0.75 + 0.3 * i)
		f.boite(marche, Vector3(0.62, 0.22, 1.0), PIERRE_SOMBRE if i % 2 == 0 else PIERRE)
	# Le drapeau : un mât penché, une toile rouge déchirée.
	f.tube(PackedVector3Array([Vector3(0.3, 7.6, -2.3), Vector3(0.6, 10.6, -2.2)]),
			PackedFloat32Array([0.1, 0.06]), 6, BOIS)
	f.profil(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(2.0, 0.25), Vector2(1.55, 0.6), Vector2(2.3, 0.85),
		Vector2(1.7, 1.15), Vector2(0.1, 1.4)
	]), 0.05, _en(0.5, 9.1, -2.2, -0.25), TOILE)
	# Les restes de rempart de chaque côté, et les pierres tombées.
	for cote: float in [-1.0, 1.0]:
		for i in 3:
			var haut := 2.6 - 0.75 * i - 0.2 * cote
			f.boite(_en(cote * (3.3 + 1.25 * i), 0.0, -0.5, 0.05 * cote), Vector3(1.24, haut, 0.9),
					PIERRE if i % 2 == 0 else PIERRE_SOMBRE)
	for bloc: Vector4 in [Vector4(-1.2, 3.6, 0.7, 0.4), Vector4(0.7, 4.0, 0.9, -0.5),
		Vector4(2.1, 3.0, 0.6, 0.9), Vector4(-2.9, 2.6, 0.55, 0.2)]:
		f.boite(_en(bloc.x, 0.0, bloc.y, bloc.w, 0.1), Vector3(bloc.z, bloc.z * 0.7, bloc.z),
				PIERRE)
	for place: Vector3 in [Vector3(-2.2, 2.2, 0.9), Vector3(1.9, 2.4, 0.8), Vector3(-3.5, 2.75,
			-0.5),
		Vector3(3.5, 2.4, -0.4), Vector3(0.2, 0.75, 1.4)]:
		f.boule(place, Vector3(0.6, 0.16, 0.45), MOUSSE, 0.15)


# Une maison de meunier : le bas en pierre, le haut à colombages, un toit de tuiles troué. Sa roue
# (« roue_moulin », à part : elle tourne) est devant, dans le ruisseau.
static func _moulin(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(6.4, 0.35, 4.0), PIERRE_SOMBRE)
	f.boite(_en(0.0, 0.35, 0.0), Vector3(6.0, 2.1, 3.6), PIERRE)
	for i in 7:
		f.boite(_en(-2.7 + 0.9 * i, 0.4 + 0.55 * (i % 3), 1.8), Vector3(0.62, 0.36, 0.12),
				PIERRE_SOMBRE)
	f.boite(_en(0.0, 2.45, 0.0), Vector3(6.4, 1.7, 3.9), CREPI)
	for x: float in [-3.1, -1.55, 0.0, 1.55, 3.1]:
		f.boite(_en(x, 2.45, 1.95), Vector3(0.24, 1.7, 0.14), BOIS)
	for y: float in [2.42, 4.02]:
		f.boite(_en(0.0, y, 1.96), Vector3(6.5, 0.24, 0.16), BOIS)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 2.32, 2.5, 1.95, 0.0, 0.62 * cote), Vector3(0.2, 1.75, 0.12), BOIS)
	f.boite(_en(-0.78, 2.85, 1.98), Vector3(0.9, 0.85, 0.12), NOIR)
	f.boite(_en(0.78, 2.85, 1.98), Vector3(0.9, 0.85, 0.12), NOIR)
	# Les pignons, puis les deux pentes du toit, en planches et tuiles (un trou à droite).
	var pignon := PackedVector2Array([Vector2(-1.95, 0.0), Vector2(1.95, 0.0), Vector2(0.0, 2.1)])
	for x: float in [-3.1, 3.1]:
		f.profil(pignon, 0.2, _en(x, 4.15, 0.0, PI / 2.0), CREPI.darkened(0.08))
	for pente: float in [-1.0, 1.0]:
		for rang in 5:
			for colonne in 6:
				if pente > 0.0 and rang in [2, 3] and colonne in [3, 4]:
					continue
				var bas := 0.94 * rang * 0.55
				var lieu := Vector3(-2.95 + 1.18 * colonne, 4.0 + bas,
						pente * (2.2 - 0.92 * rang * 0.55))
				var penche := Basis(Vector3.RIGHT, pente * 0.8)
				f.boite(Transform3D(penche, lieu), Vector3(1.16, 0.16, 0.86),
						TUILE if (rang + colonne) % 2 == 0 else TUILE_SOMBRE)
	f.boite(_en(0.0, 6.28, 0.0), Vector3(7.1, 0.24, 0.4), TUILE_SOMBRE)
	for i in 3:
		f.boite(Transform3D(Basis(Vector3.RIGHT, 0.8), Vector3(0.75 + 0.6 * i, 4.72, 1.35)),
				Vector3(0.14, 0.14, 2.0), BOIS)
	f.boite(_en(-1.9, 5.2, -0.6), Vector3(0.9, 2.4, 0.9), PIERRE_SOMBRE)
	f.boite(_en(-1.9, 7.6, -0.6), Vector3(1.1, 0.25, 1.1), PIERRE)
	# Une charrette abandonnée et des sacs, à gauche ; l'axe de la roue, à droite.
	f.boite(_en(-4.6, 0.5, 1.0, 0.3, 0.12), Vector3(2.0, 0.5, 1.1), BOIS_CLAIR)
	for x: float in [-5.2, -4.0]:
		f.tube(PackedVector3Array([Vector3(x, 0.5, 1.7), Vector3(x, 0.5, 1.85)]),
				PackedFloat32Array([0.5, 0.5]), 9, BOIS)
	f.tube(PackedVector3Array([Vector3(1.4, 1.75, 1.7), Vector3(1.4, 1.75, 3.3)]),
			PackedFloat32Array([0.2, 0.2]), 7, BOIS)
	for place: Vector3 in [Vector3(-2.2, 4.75, 1.75), Vector3(2.7, 5.6, 0.9), Vector3(-2.6, 0.42,
			1.95)]:
		f.boule(place, Vector3(0.75, 0.16, 0.5), MOUSSE, 0.15)


# La roue du moulin (4 m de haut), debout face à la salle ; l'origine est son milieu.
static func _roue(f: FormesDecor) -> void:
	for z: float in [-0.42, 0.42]:
		for k in 12:
			var jante := Basis(Vector3.BACK, TAU * (k + 0.5) / 12.0)
			f.boite(Transform3D(jante, jante * Vector3(1.86, -0.51, z)), Vector3(0.18, 1.02, 0.14),
					BOIS)
	for k in 12:
		var tour := Basis(Vector3.BACK, TAU * k / 12.0)
		f.boite(Transform3D(tour, tour * Vector3(1.55, -0.05, 0.0)), Vector3(0.75, 0.1, 0.95),
				BOIS_CLAIR)
	for k in 6:
		var tour := Basis(Vector3.BACK, PI * k / 6.0)
		for z: float in [-0.42, 0.42]:
			f.boite(Transform3D(tour, tour * Vector3(0.0, -0.06, z)), Vector3(3.7, 0.13, 0.1), BOIS)
	f.tube(PackedVector3Array([Vector3(0.0, 0.0, -0.6), Vector3(0.0, 0.0, 0.65)]),
			PackedFloat32Array([0.34, 0.34]), 8, BOIS)


# Des gradins en demi-cercle autour d'une scène ronde, et des arcades derrière, dont deux tombées.
static func _amphitheatre(f: FormesDecor) -> void:
	f.cone(Vector3(0.0, 0.0, 1.0), 2.3, 2.2, 0.22, 16, CREPI.darkened(0.12))
	f.cone(Vector3(0.0, 0.22, 1.0), 1.3, 1.25, 0.12, 12, PIERRE_SOMBRE)
	for tier in 4:
		var rayon := 2.95 + 0.85 * tier
		var haut := 0.55 * (tier + 1)
		var nombre := 9 + 2 * tier
		for k in nombre:
			# Un gradin manque ici et là, à droite.
			if (tier * 5 + k * 3) % 11 == 4:
				continue
			var angle := PI + PI * (k + 0.5) / nombre
			var place := _autour(angle, rayon)
			place.origin.z += 1.0
			var large := PI * (rayon + 0.4) / nombre - 0.05
			f.boite(place, Vector3(large, haut, 0.84), PIERRE
					if (tier + k) % 2 == 0 else PIERRE_SOMBRE)
	var arche := FormesDecor.dessin_plein_cintre(1.25, 1.7, 0.42, 0.45)
	for k in 7:
		var angle := PI + PI * (k + 0.5) / 7.0
		var place := _autour(angle, 6.5)
		place.origin.z += 1.0
		if k in [1, 5]:
			# Une arcade tombée : il en reste un pilier.
			f.boite(place.translated_local(Vector3(-0.8, 0.0, 0.0)), Vector3(0.6, 1.5 + 0.3 * k,
					0.8),
					PIERRE_SOMBRE)
			continue
		f.profil(arche, 0.8, place, PIERRE)
		f.boite(place.translated_local(Vector3(0.0, 2.78, 0.0)), Vector3(2.4, 0.3, 1.0),
				PIERRE_SOMBRE)
	# Sur la scène : une colonne debout, une autre cassée, un masque de pierre tombé.
	f.cone(Vector3(-1.1, 0.22, 0.2), 0.32, 0.28, 2.6, 8, PIERRE)
	f.boite(_en(-1.1, 2.82, 0.2), Vector3(0.8, 0.22, 0.8), PIERRE_SOMBRE)
	f.cone(Vector3(1.1, 0.22, 0.2), 0.32, 0.3, 1.0, 8, PIERRE)
	f.boule(Vector3(0.5, 0.62, 1.9), Vector3(0.5, 0.42, 0.26), CREPI, 0.0, true)
	f.boite(_en(0.32, 0.62, 2.13), Vector3(0.14, 0.12, 0.1), NOIR)
	f.boite(_en(0.68, 0.62, 2.13), Vector3(0.14, 0.12, 0.1), NOIR)
	for place: Vector3 in [Vector3(-3.4, 1.12, -0.6), Vector3(2.6, 1.68, -2.4), Vector3(0.6, 2.24,
			-4.4),
		Vector3(4.3, 1.15, 0.4)]:
		f.boule(place, Vector3(0.7, 0.14, 0.42), MOUSSE, 0.15)


# Un géant de pierre englouti par la prairie : sa tête casquée penchée, une main qui sort de terre,
# et son épée plantée.
static func _colosse(f: FormesDecor) -> void:
	# La tête : le crâne, le casque et sa crête, le visage (l'arcade, le nez, la bouche).
	var tete := Transform3D(Basis(Vector3.BACK, 0.32) * Basis(Vector3.RIGHT, -0.28),
			Vector3(-2.2, 1.5, 0.0))
	f.boule(Vector3.ZERO, Vector3(1.9, 2.25, 1.95), PIERRE, 0.0, true, tete)
	f.boule(Vector3(0.0, 0.75, -0.12), Vector3(2.1, 1.75, 2.1), PIERRE_SOMBRE, 0.0, true, tete)
	for i in 7:
		var angle := -0.5 + 0.42 * i
		f.boite(tete * Transform3D(Basis(Vector3.RIGHT, -angle), Vector3(0.0,
				0.75 + 1.72 * cos(angle),
				-0.12 - 2.05 * sin(angle) + 0.3)), Vector3(0.46, 0.75, 0.9), PIERRE)
	f.boite(tete * _en(0.0, -0.1, 1.72), Vector3(2.5, 0.5, 0.6), PIERRE_SOMBRE)
	f.boite(tete * _en(0.0, -1.05, 1.86), Vector3(0.5, 1.15, 0.6), PIERRE, 0.6)
	for x: float in [-0.68, 0.68]:
		f.boite(tete * _en(x, -0.55, 1.68), Vector3(0.72, 0.36, 0.3), NOIR)
		f.boite(tete * _en(x * 2.35, -1.6, 0.9), Vector3(0.5, 1.7, 1.1), PIERRE_SOMBRE)
	f.boite(tete * _en(0.0, -1.5, 1.62), Vector3(0.95, 0.16, 0.4), NOIR)
	f.boule(Vector3(-2.2, 0.0, 0.2), Vector3(3.0, 0.55, 2.7), MOUSSE, 0.12)
	# La main : la paume, quatre doigts repliés, le pouce.
	f.tube(PackedVector3Array([Vector3(2.0, -0.3, 0.6), Vector3(2.1, 1.0, 0.5), Vector3(2.15, 1.9,
			0.6)]),
			PackedFloat32Array([0.62, 0.55, 0.75]), 8, PIERRE)
	for i in 4:
		var x := 1.5 + 0.43 * i
		var long := 0.9 + 0.22 * (i % 3)
		f.tube(PackedVector3Array([
			Vector3(x, 2.1, 0.6), Vector3(x + 0.04 * (i - 1.5), 2.1 + long, 0.5),
			Vector3(x + 0.08 * (i - 1.5), 2.2 + long * 1.35, 1.0),
			Vector3(x + 0.08 * (i - 1.5), 1.95 + long * 1.2, 1.35)
		]), PackedFloat32Array([0.24, 0.22, 0.19, 0.14]), 6, PIERRE if i % 2 == 0 else PIERRE_SOMBRE)
	f.tube(PackedVector3Array([Vector3(1.55, 1.5, 0.8), Vector3(0.95, 2.1, 1.1), Vector3(1.0, 2.7,
			1.3)]),
			PackedFloat32Array([0.27, 0.24, 0.15]), 6, PIERRE_SOMBRE)
	f.boule(Vector3(2.0, 0.0, 0.6), Vector3(1.3, 0.35, 1.1), MOUSSE, 0.12)
	# L'épée, plantée de travers, plus haute que la tour.
	var epee := Transform3D(Basis(Vector3.BACK, -0.24) * Basis(Vector3.UP, 0.2), Vector3(4.2, -0.4,
			-1.6))
	f.boite(epee, Vector3(1.0, 4.7, 0.24), PIERRE_SOMBRE.lightened(0.12))
	f.boite(epee * _en(0.0, 0.0, 0.1), Vector3(0.26, 4.7, 0.14), PIERRE_SOMBRE)
	f.boite(epee * _en(0.0, 4.7, 0.0), Vector3(2.7, 0.42, 0.55), PIERRE)
	f.boite(epee * _en(0.0, 5.1, 0.0), Vector3(0.4, 1.5, 0.4), BOIS)
	f.boule(epee * Vector3(0.0, 6.85, 0.0), Vector3(0.42, 0.42, 0.42), PIERRE)
	for i in 5:
		f.boule(epee * Vector3(0.34 * sin(i * 2.0), 0.9 + 0.75 * i, 0.16), Vector3(0.34, 0.26,
				0.1), MOUSSE,
				0.1)


# --- Glacier ----------------------------------------------------------------------------

# Un phare rayé rouge et blanc sur son rocher, sa lanterne encore allumée, un côté pris dans la
# glace (le rayon de lumière qui tourne est fait par GrandDecorGlacier).
static func _phare(f: FormesDecor, glace: FormesDecor, lueur: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.1, 0.0), Vector3(3.0, 1.0, 2.4), ROCHE, 0.14)
	f.boule(Vector3(0.0, 0.55, 0.0), Vector3(2.5, 0.55, 2.0), NEIGE, 0.12)
	var rayon := 1.35
	for i in 5:
		var suivant := rayon - 0.11
		f.cone(Vector3(0.0, 0.8 + 1.05 * i, 0.0), rayon, suivant, 1.06, 12,
				Color(0.95, 0.95, 0.97) if i % 2 == 0 else Color(0.8, 0.25, 0.26))
		rayon = suivant
	f.boite(_en(0.0, 0.8, 1.2), Vector3(0.7, 1.15, 0.25), BOIS)
	for i in 2:
		lueur.boite(_en(0.0, 3.25 + 1.6 * i, 1.02 - 0.17 * i), Vector3(0.3, 0.5, 0.1), BLANC)
	# La galerie, la lanterne et son toit.
	f.cone(Vector3(0.0, 6.05, 0.0), 1.25, 1.3, 0.22, 12, ROCHE.darkened(0.2))
	for k in 8:
		f.boite(_autour(TAU * k / 8.0, 1.18, 6.27), Vector3(0.09, 0.45, 0.09), NOIR)
	lueur.cone(Vector3(0.0, 6.27, 0.0), 0.62, 0.62, 1.0, 8, BLANC)
	for k in 4:
		f.boite(_autour(TAU * (k + 0.5) / 4.0, 0.66, 6.27), Vector3(0.1, 1.0, 0.1), NOIR)
	f.cone(Vector3(0.0, 7.25, 0.0), 0.98, 0.1, 0.85, 10, Color(0.72, 0.22, 0.24))
	f.cone(Vector3(0.0, 7.62, 0.0), 0.58, 0.02, 0.6, 9, NEIGE)
	# La glace qui monte le long du phare, du côté du vent.
	for i in 6:
		var pied := Vector3(-1.5 - 0.24 * (i % 3), 0.5, 1.2 - 0.52 * i)
		glace.cone(Vector3.ZERO, 0.62 - 0.05 * i, 0.0, 3.8 - 0.42 * absf(i - 2.0), 6, BLANC,
				Transform3D(Basis(Vector3.BACK, -0.16), pied))
	# Une barque renversée au pied.
	f.boule(Vector3(2.1, 0.85, 1.35), Vector3(1.05, 0.42, 0.5), BOIS_CLAIR, 0.0, true)
	f.boite(_en(2.1, 1.24, 1.35), Vector3(1.9, 0.08, 0.14), BOIS)


# Trois igloos autour d'un feu, un totem peint, un traîneau, du poisson qui sèche.
static func _igloos(f: FormesDecor, lueur: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.35, 0.0), Vector3(4.4, 0.6, 3.4), NEIGE, 0.06, true)
	for maison: Vector4 in [Vector4(-2.3, -0.7, 1.55, 0.35), Vector4(1.6, -1.7, 1.8, -0.1),
		Vector4(3.1, 0.7, 1.1, -0.7)]:
		var place := _en(maison.x, 0.1, maison.y, maison.w)
		_un_igloo(f, lueur, place, maison.z)
	# Le feu : des bûches en étoile, une flamme.
	for k in 5:
		var bout := _autour(TAU * k / 5.0, 0.5, 0.25).origin + Vector3(0.0, 0.0, 1.3)
		f.tube(PackedVector3Array([bout, Vector3(0.0, 0.45, 1.3)]), PackedFloat32Array([0.11,
				0.09]), 5,
				BOIS)
	lueur.cone(Vector3(0.0, 0.35, 1.3), 0.3, 0.0, 0.95, 6, BLANC)
	lueur.cone(Vector3(0.17, 0.35, 1.42), 0.18, 0.0, 0.55, 5, BLANC)
	# Le totem : trois têtes peintes, des ailes.
	var teintes: Array[Color] = [Color(0.78, 0.3, 0.26), Color(0.25, 0.5, 0.62), Color(0.9, 0.7,
			0.32)]
	for i in 3:
		var y := 0.2 + 1.15 * i
		f.boite(_en(-0.25, y, -1.0, 0.1), Vector3(0.95, 1.12, 0.9), teintes[i], 0.92)
		for x: float in [-0.22, 0.22]:
			f.boite(_en(-0.2 + x, y + 0.62, -0.55, 0.1), Vector3(0.2, 0.22, 0.12), BLANC)
			f.boite(_en(-0.2 + x, y + 0.66, -0.5, 0.1), Vector3(0.09, 0.11, 0.12), NOIR)
		f.boite(_en(-0.2, y + 0.24, -0.5, 0.1), Vector3(0.6, 0.18, 0.2), NOIR if i != 1 else IVOIRE)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(-0.25 + cote * 0.95, 2.95, -1.0, 0.1, 0.35 * cote), Vector3(1.3, 0.55, 0.16),
				teintes[1])
	f.boule(Vector3(-0.25, 3.68, -1.0), Vector3(0.56, 0.22, 0.54), NEIGE, 0.1)
	# Le traîneau et le séchoir à poissons.
	for z: float in [1.6, 2.15]:
		f.tube(PackedVector3Array([Vector3(-3.6, 0.32, z), Vector3(-1.9, 0.32, z), Vector3(-1.55,
				0.62, z)]),
				PackedFloat32Array([0.06, 0.06, 0.05]), 5, BOIS)
	f.boite(_en(-2.75, 0.45, 1.87), Vector3(1.5, 0.12, 0.62), BOIS_CLAIR)
	f.boite(_en(-2.95, 0.57, 1.87, 0.1), Vector3(0.75, 0.42, 0.5), TOILE)
	for x: float in [0.9, 2.5]:
		f.tube(PackedVector3Array([Vector3(x, 0.1, 2.3), Vector3(x, 1.5, 2.3)]),
				PackedFloat32Array([0.07, 0.06]), 5, BOIS)
	f.tube(PackedVector3Array([Vector3(0.75, 1.45, 2.3), Vector3(2.65, 1.45, 2.3)]),
			PackedFloat32Array([0.05, 0.05]), 5, BOIS)
	for i in 4:
		f.boule(Vector3(1.15 + 0.38 * i, 1.1, 2.3), Vector3(0.1, 0.3, 0.06), ROCHE.lightened(0.25))


# Un igloo : des rangées de blocs de neige en coupole, et son entrée éclairée.
static func _un_igloo(f: FormesDecor, lueur: FormesDecor, place: Transform3D, rayon: float) -> void:
	var rangs := 5
	for rang in rangs:
		var a := PI / 2.0 * rang / rangs
		var b := PI / 2.0 * (rang + 1) / rangs
		var teinte := NEIGE if rang % 2 == 0 else Color(0.8, 0.89, 0.98)
		f.cone(Vector3(0.0, sin(a) * rayon, 0.0), cos(a) * rayon, maxf(cos(b) * rayon, 0.02),
				(sin(b) - sin(a)) * rayon, 12, teinte, place)
	var entree := FormesDecor.dessin_plein_cintre(rayon * 0.62, rayon * 0.25, rayon * 0.16,
			rayon * 0.14)
	f.profil(entree, rayon * 0.75, place * _en(0.0, 0.0, rayon * 0.98), Color(0.86, 0.93, 1.0))
	lueur.boite(place * _en(0.0, 0.0, rayon * 0.86), Vector3(rayon * 0.6, rayon * 0.52, 0.1), BLANC)


# Des flèches de glace serrées autour d'un donjon, un pont-levis gelé, des fenêtres bleues.
static func _palais(f: FormesDecor, glace: FormesDecor, lueur: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.3, 0.2), Vector3(4.6, 0.7, 3.2), NEIGE, 0.08, true)
	var tours: Array[Vector4] = [
		Vector4(0.0, -0.9, 1.15, 5.4), Vector4(-1.9, -0.3, 0.85, 3.9), Vector4(1.9, -0.4, 0.85,
				4.3),
		Vector4(-3.3, 0.5, 0.6, 2.6), Vector4(3.3, 0.45, 0.62, 2.3), Vector4(-0.95, -1.9, 0.6, 4.9),
	]
	for i in tours.size():
		var t := tours[i]
		var teinte := GLACE if i % 2 == 0 else GLACE_PALE.lerp(GLACE, 0.5)
		f.cone(Vector3(t.x, 0.0, t.y), t.z * 1.12, t.z, t.w * 0.62, 6, GLACE_SOMBRE.lerp(teinte,
				0.5))
		f.cone(Vector3(t.x, t.w * 0.62, t.y), t.z * 1.2, t.z * 1.1, 0.22, 6, NEIGE)
		f.cone(Vector3(t.x, t.w * 0.62 + 0.22, t.y), t.z * 0.95, 0.02, t.w * 0.72, 6, teinte)
		f.cone(Vector3(t.x, t.w * 1.0, t.y), t.z * 0.46, 0.0, t.w * 0.345, 6, GLACE_PALE)
		lueur.boite(_en(t.x, t.w * 0.3, t.y + t.z * 0.93), Vector3(t.z * 0.34, t.w * 0.15, 0.12),
				BLANC)
	# Les remparts et la porte, au milieu.
	for x: float in [-1.95, 1.95]:
		f.boite(_en(x, 0.0, 1.0, -0.12 * signf(x)), Vector3(2.5, 1.45, 0.55), GLACE)
		for i in 4:
			f.boite(_en(x - 0.95 + 0.62 * i, 1.45, 1.0, -0.12 * signf(x)), Vector3(0.36, 0.34,
					0.55),
					GLACE_PALE)
	f.profil(FormesDecor.dessin_ogive(1.0, 1.05, 0.3), 0.8, _en(0.0, 0.0, 1.1), GLACE_PALE)
	lueur.boite(_en(0.0, 0.0, 1.0), Vector3(0.95, 1.5, 0.1), BLANC)
	for i in 4:
		f.boite(_en(0.0, 0.32 - 0.1 * i, 1.75 + 0.42 * i), Vector3(1.4 + 0.22 * i, 0.12, 0.42),
				GLACE_PALE if i % 2 == 0 else GLACE)
	# De grands cristaux transparents au pied.
	for cristal: Vector4 in [Vector4(-3.9, 1.6, 1.7, 0.4), Vector4(-3.2, 2.0, 1.1, 0.15),
		Vector4(3.7, 1.7, 1.9, -0.35), Vector4(3.0, 2.1, 1.2, -0.1), Vector4(2.6, -1.6, 2.6, -0.2)]:
		glace.cone(Vector3.ZERO, 0.42, 0.0, cristal.z, 5, BLANC, _en(cristal.x, 0.0, cristal.y, 0.0,
				cristal.w))


# Un dragon mort depuis mille ans : sa colonne, ses côtes, sa tête cornue et une aile sortent d'un
# bloc de glace.
static func _dragon(f: FormesDecor, glace: FormesDecor) -> void:
	f.boule(Vector3(0.0, -0.3, 0.2), Vector3(5.0, 0.6, 3.2), NEIGE, 0.08, true)
	var dos := PackedVector3Array([
		Vector3(-5.0, 0.3, 1.2), Vector3(-4.0, 0.7, 0.2), Vector3(-2.8, 1.5, -0.5),
		Vector3(-1.2, 2.3, -0.6), Vector3(0.4, 2.5, -0.4), Vector3(1.7, 2.5, 0.0),
		Vector3(2.7, 3.2, 0.5), Vector3(3.5, 3.3, 1.2)
	])
	f.tube(dos, PackedFloat32Array([0.08, 0.16, 0.22, 0.28, 0.3, 0.27, 0.24, 0.24]), 7, IVOIRE)
	for i in range(1, 7):
		f.cone(dos[i] + Vector3.UP * 0.15, 0.16, 0.0, 0.6, 4, IVOIRE.darkened(0.15))
	# Les côtes, de chaque côté.
	for i in 6:
		var haut := Vector3(-2.3 + 0.72 * i, 1.75 + 0.2 * minf(i, 3.0), -0.55 + 0.06 * i)
		var large := 1.05 + 0.24 * sin(PI * (i + 0.5) / 6.0)
		for cote: float in [-1.0, 1.0]:
			f.tube(PackedVector3Array([
				haut, haut + Vector3(0.05, -0.25, cote * large * 0.8), haut + Vector3(0.1, -1.05,
						cote * large),
				haut + Vector3(0.2, -1.65, cote * large * 0.55)
			]), PackedFloat32Array([0.13, 0.12, 0.1, 0.04]), 5, IVOIRE if i % 2 == 0
					else IVOIRE.darkened(0.08))
	# La tête : le crâne, le museau, la mâchoire, deux cornes, l'orbite vide.
	var tete := Transform3D(Basis(Vector3.UP, -0.75) * Basis(Vector3.BACK, -0.25), Vector3(3.8,
			3.2, 1.5))
	f.boule(Vector3(0.0, 0.0, 0.0), Vector3(0.72, 0.52, 0.55), IVOIRE, 0.0, true, tete)
	f.boite(tete * _en(0.95, -0.28, 0.0), Vector3(1.3, 0.42, 0.62), IVOIRE, 0.72)
	f.boite(tete * _en(0.8, -0.72, 0.0, 0.0, -0.16), Vector3(1.35, 0.2, 0.5), IVOIRE.darkened(0.12))
	for i in 4:
		for cote: float in [-1.0, 1.0]:
			f.cone(Vector3.ZERO, 0.07, 0.0, 0.26, 4, BLANC, tete * Transform3D(Basis(Vector3.RIGHT,
					PI),
					Vector3(0.55 + 0.3 * i, -0.22, cote * 0.24)))
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(0.28, 0.08, cote * 0.42), Vector3(0.2, 0.17, 0.12), NOIR, 0.0, false, tete)
		f.tube(PackedVector3Array([
			tete * Vector3(-0.35, 0.3, cote * 0.32), tete * Vector3(-1.1, 0.75, cote * 0.55),
			tete * Vector3(-1.75, 0.85, cote * 0.5)
		]), PackedFloat32Array([0.17, 0.12, 0.02]), 6, IVOIRE.darkened(0.25))
	# Une aile dressée : le bras et trois doigts, la peau en lambeaux.
	var epaule := Vector3(0.6, 2.5, -0.6)
	var coude := Vector3(-0.3, 5.0, -1.6)
	f.tube(PackedVector3Array([epaule, coude]), PackedFloat32Array([0.2, 0.14]), 6, IVOIRE)
	var bouts: Array[Vector3] = [Vector3(-4.2, 5.2, -2.0), Vector3(-3.6, 3.7, -1.9), Vector3(-2.2,
			2.9, -1.6)]
	for i in 3:
		f.tube(PackedVector3Array([coude, coude.lerp(bouts[i], 0.5) + Vector3.UP * 0.3, bouts[i]]),
				PackedFloat32Array([0.11, 0.09, 0.02]), 5, IVOIRE)
	var peau := Color(0.42, 0.45, 0.62)
	f.triangle(coude, coude.lerp(bouts[0], 0.72), coude.lerp(bouts[1], 0.6), Vector3.BACK, peau)
	f.triangle(coude, coude.lerp(bouts[1], 0.78), coude.lerp(bouts[2], 0.7), Vector3.BACK, peau)
	f.triangle(coude, coude.lerp(bouts[2], 0.6), epaule, Vector3.BACK, peau.darkened(0.12))
	glace.boite(_en(-2.0, 0.0, 0.1, 0.12), Vector3(4.6, 2.5, 3.0), BLANC, 0.8)
	glace.boite(_en(1.6, 0.0, 0.5, -0.25, -0.1), Vector3(2.6, 1.5, 2.3), BLANC, 0.7)
	glace.boite(_en(-4.4, 0.0, 0.9, 0.5, 0.15), Vector3(1.6, 1.3, 1.6), BLANC, 0.6)
