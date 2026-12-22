# reperes_cirque.gd
# Les grands REPÈRES provisoires du Cirque des cauchemars (étape 464), derrière le mur du fond ;
# chaque salle en tire un au hasard (GrandDecor.reperes) : un grand chapiteau, une grande roue, des
# montagnes russes, un clown géant.
# Versions faites en code, en attendant celles de l'atelier 3D (docs/MODELES_DECORS.md) : même
# nom, même taille, même repère (l'origine au sol, au milieu ; le devant vers +Z).
class_name ReperesCirque
extends RefCounted

const ROUGE := DessinsCirque.ROUGE
const ROUGE_SOMBRE := DessinsCirque.ROUGE_SOMBRE
const CREME := DessinsCirque.CREME
const OR := DessinsCirque.OR
const VIOLET := DessinsCirque.VIOLET
const NUIT := DessinsCirque.NUIT
const TURQUOISE := DessinsCirque.TURQUOISE
const BOIS := DessinsCirque.BOIS
const IVOIRE := DessinsCirque.IVOIRE
const BLANC := DessinsCirque.BLANC


static func creer(nom: String) -> Dictionary:
	var f := FormesDecor.new()
	var lueur := FormesDecor.new()
	match nom:
		"grand_chapiteau":
			_grand_chapiteau(f, lueur)
		"grande_roue":
			_grande_roue(f, lueur)
		"montagnes_russes":
			_montagnes_russes(f, lueur)
		"clown_geant":
			_clown_geant(f, lueur)
		_:
			return {}
	return {"": f, "Lueur": lueur}


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))


# Un immense chapiteau rouge et crème, ses deux petites tentes, et des guirlandes d'ampoules.
static func _grand_chapiteau(f: FormesDecor, lueur: FormesDecor) -> void:
	DessinsCirque.chapiteau(f, Vector3(0.0, -0.6, 0.0), 3.9, 4.6, 5.6, 14, ROUGE, CREME)
	DessinsCirque.chapiteau(f, Vector3(-4.3, -0.4, 1.2), 1.5, 2.2, 2.8, 8, VIOLET, OR)
	DessinsCirque.chapiteau(f, Vector3(4.2, -0.4, 1.4), 1.3, 1.8, 2.5, 8, TURQUOISE, CREME)
	# L'entrée : un rideau noir entrouvert, une enseigne en étoile.
	f.profil(FormesDecor.dessin_ogive_pleine(1.7, 1.5), 0.4, _en(0.0, 0.0, 3.75), NUIT)
	lueur.profil(DessinsCirque.etoile(0.75), 0.24, _en(0.0, 3.55, 4.15), BLANC)
	for k in 7:
		var angle := PI * (k + 0.5) / 7.0
		var sens := Vector3(cos(angle), 0.0, sin(angle) * 0.8)
		var bas := sens * 4.35 + Vector3.UP * 4.1
		DessinsCirque.guirlande(f, lueur, Vector3(0.0, 9.2, 0.1) + sens * 0.4, bas, 0.35, 6, 0.17)


# Une grande roue arrêtée, une nacelle pend de travers.
static func _grande_roue(f: FormesDecor, lueur: FormesDecor) -> void:
	var centre := Vector3(0.0, 6.6, 0.0)
	var jante := PackedVector3Array()
	var rayons := PackedFloat32Array()
	for k in 19:
		var sens := Vector2.from_angle(TAU * k / 18.0) * 5.4
		jante.append(centre + Vector3(sens.x, sens.y, 0.0))
		rayons.append(0.12)
	for z: float in [-0.65, 0.65]:
		f.tube(jante, rayons, 5, ROUGE, _en(0.0, 0.0, z))
	var couleurs: Array[Color] = [OR, TURQUOISE, VIOLET, CREME]
	for k in 9:
		var angle := TAU * k / 9.0 + 0.1
		var sens := Vector3(cos(angle), sin(angle), 0.0)
		var bout := centre + sens * 5.4
		for z: float in [-0.65, 0.65]:
			f.tube(PackedVector3Array([centre + Vector3(0.0, 0.0, z), bout + Vector3(0.0, 0.0, z)]),
				PackedFloat32Array([0.1, 0.07]), 4, CREME)
			lueur.boite(Transform3D(Basis(), bout + Vector3(0.0, -0.1, z * 1.25)),
				Vector3(0.24, 0.24, 0.2), BLANC)
			lueur.boite(Transform3D(Basis(), centre + sens * 2.8 + Vector3(0.0, -0.08, z * 1.2)),
				Vector3(0.17, 0.17, 0.17), BLANC)
		# La nacelle (l'une d'elles s'est décrochée d'un côté).
		var nacelle := Transform3D(Basis(Vector3.BACK, 0.65 if k == 1 else 0.0), bout)
		f.boite(nacelle * _en(0.0, -1.5, 0.0), Vector3(1.05, 0.62, 0.95), couleurs[k % 4], 1.15)
		f.boite(nacelle * _en(0.0, -0.5, 0.0), Vector3(1.25, 0.32, 1.1), couleurs[(k + 1) % 4], 0.3)
		for cote: float in [-1.0, 1.0]:
			f.boite(nacelle * _en(cote * 0.45, -0.9, 0.0), Vector3(0.06, 0.45, 0.06), OR)
	f.profil(DessinsCirque.etoile(1.0, 8, 0.6), 1.7, Transform3D(Basis(), centre), OR)
	f.profil(DessinsCirque.disque(0.42, 9), 1.9, Transform3D(Basis(), centre), ROUGE)
	for z: float in [-1.0, 1.0]:
		for cote: float in [-1.0, 1.0]:
			f.tube(PackedVector3Array([centre + Vector3(0.0, 0.0, z), Vector3(cote * 2.9, -0.8, z * 1.5)]),
				PackedFloat32Array([0.18, 0.26]), 5, VIOLET)
	f.boite(_en(0.0, -0.4, 0.0), Vector3(7.0, 0.5, 3.6), BOIS)


# Des montagnes russes de bois : une bosse, un creux, un looping, et un wagon arrêté tout en haut.
static func _montagnes_russes(f: FormesDecor, lueur: FormesDecor) -> void:
	var points: Array[Vector3] = [
		Vector3(-6.0, 1.6, 0.2), Vector3(-4.9, 5.2, 0.0), Vector3(-3.7, 8.0, -0.2),
		Vector3(-2.7, 8.1, -0.2), Vector3(-1.6, 5.2, 0.0), Vector3(-0.6, 2.4, 0.2),
		Vector3(0.6, 1.5, 0.4),
	]
	# Le looping (il se décale un peu vers le fond en tournant).
	for k in 11:
		var angle := -PI * 0.5 + TAU * (k + 0.4) / 10.6
		points.append(Vector3(2.3 + 2.1 * cos(angle) * 0.95, 3.7 + 2.35 * sin(angle), 0.6 - 0.16 * k))
	points.append(Vector3(4.6, 1.7, -1.0))
	points.append(Vector3(6.0, 2.6, -0.8))
	for cote: float in [-0.42, 0.42]:
		var rail := PackedVector3Array()
		var rayons := PackedFloat32Array()
		for point in points:
			rail.append(point + Vector3(0.0, 0.0, cote))
			rayons.append(0.11)
		f.tube(rail, rayons, 4, ROUGE)
	for i in points.size() - 1:
		var milieu := (points[i] + points[i + 1]) * 0.5
		f.boite(_en(milieu.x, milieu.y - 0.05, milieu.z), Vector3(0.18, 0.12, 1.15), CREME)
	# Les échafaudages.
	for poteau: Array in [[-5.4, 3.4], [-4.3, 6.5], [-3.2, 7.9], [-2.1, 6.4], [-1.1, 3.7], [5.4, 2.0]]:
		var x: float = poteau[0]
		var haut: float = poteau[1]
		for z: float in [-0.5, 0.5]:
			f.boite(_en(x, -0.8, z), Vector3(0.2, haut + 0.8, 0.2), BOIS)
	for y: float in [1.2, 3.2, 5.4]:
		var large := 4.6 - 0.62 * y
		f.boite(_en(-3.2, y, 0.55), Vector3(large, 0.15, 0.12), BOIS.lightened(0.12))
		f.boite(_en(-3.2, y - 0.9, 0.6, 0.0, 0.42), Vector3(large * 0.8, 0.13, 0.1),
			BOIS.lightened(0.06))
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([
			Vector3(2.3 + cote * 2.0, 3.7, -0.2), Vector3(2.3 + cote * 2.8, -0.8, -0.2),
		]), PackedFloat32Array([0.15, 0.2]), 5, BOIS)
	# Le wagon et son visage, arrêté juste avant la descente.
	f.boite(_en(-3.2, 8.15, -0.2, 0.0, -0.04), Vector3(1.8, 0.75, 1.05), VIOLET, 1.08)
	f.boule(Vector3(-2.25, 8.55, -0.2), Vector3(0.5, 0.5, 0.52), IVOIRE, 0.0, true)
	for z: float in [-0.42, 0.02]:
		lueur.boule(Vector3(-1.86, 8.7, z), Vector3(0.1, 0.13, 0.1), BLANC)
	for i in 9:
		var x := -5.6 + 1.3 * i
		lueur.boite(_en(x, 0.7, 1.5), Vector3(0.22, 0.24, 0.22), BLANC, 0.7)
		f.boite(_en(x, -0.6, 1.5), Vector3(0.1, 1.3, 0.1), VIOLET)
	f.boite(_en(0.0, -0.8, 0.0), Vector3(11.8, 0.6, 3.2), VIOLET)


# Un clown géant penché au-dessus du mur, les mains gantées posées sur le bord : il regarde jouer.
static func _clown_geant(f: FormesDecor, lueur: FormesDecor) -> void:
	# Le buste rayé, la collerette.
	DessinsCirque.fut_raye(f, Vector3(0.0, -1.2, 0.0), 3.0, 2.2, 4.4, 12, VIOLET, TURQUOISE)
	for k in 14:
		var sens := Vector2.from_angle(TAU * k / 14.0)
		f.boite(Transform3D(Basis(Vector3.UP, -TAU * k / 14.0 + PI * 0.5),
			Vector3(sens.x * 2.0, 3.0, sens.y * 1.8)), Vector3(1.0, 0.35, 1.2), CREME, 0.8)
	for i in 2:
		f.boule(Vector3(0.0, 0.9 + 1.2 * i, 2.55 - 0.3 * i), Vector3(0.38, 0.38, 0.3), ROUGE, 0.0, true)
	# La tête, un peu penchée, et son immense sourire.
	var tete := _en(0.0, 5.7, 0.3, 0.0, 0.1)
	DessinsCirque.clown(f, lueur, tete, 2.35)
	DessinsCirque.sourire(f, tete * _en(0.0, -0.55, 1.5), 3.1, 1.15)
	for cote: float in [-1.0, 1.0]:
		f.profil(DessinsCirque.disque(0.36, 9), 0.2, tete * _en(cote * 1.5, -0.45, 1.05),
			ROUGE.lightened(0.2))
	# Le petit chapeau.
	var chapeau := tete * _en(0.7, 2.35, 0.0, 0.0, -0.28)
	f.cone(Vector3.ZERO, 1.1, 1.1, 0.18, 10, NUIT, chapeau)
	f.cone(Vector3(0.0, 0.18, 0.0), 0.7, 0.8, 1.4, 10, NUIT, chapeau)
	f.cone(Vector3(0.0, 0.2, 0.0), 0.76, 0.76, 0.32, 10, ROUGE, chapeau)
	f.profil(DessinsCirque.etoile(0.42), 0.12, chapeau * _en(0.0, 0.95, 0.78), OR)
	# Les deux bras et leurs gros gants blancs.
	for cote: float in [-1.0, 1.0]:
		f.tube(PackedVector3Array([
			Vector3(cote * 2.0, 2.2, 0.3), Vector3(cote * 3.9, 1.2, 1.2), Vector3(cote * 3.7, 0.7, 2.9),
		]), PackedFloat32Array([0.8, 0.75, 0.6]), 7, VIOLET if cote < 0.0 else TURQUOISE)
		f.cone(Vector3.ZERO, 0.75, 0.6, 0.35, 8, CREME,
			Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(cote * 3.7, 0.75, 2.75)))
		f.boule(Vector3(cote * 3.6, 0.8, 3.5), Vector3(0.72, 0.5, 0.65), IVOIRE, 0.0, true)
		for i in 4:
			f.tube(PackedVector3Array([
				Vector3(cote * 3.6 - 0.48 + 0.32 * i, 0.85, 3.8),
				Vector3(cote * 3.6 - 0.54 + 0.36 * i, 0.8, 4.3),
				Vector3(cote * 3.6 - 0.54 + 0.36 * i, 0.3, 4.45),
			]), PackedFloat32Array([0.2, 0.19, 0.15]), 5, IVOIRE)
