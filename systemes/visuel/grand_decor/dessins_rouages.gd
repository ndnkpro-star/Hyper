# dessins_rouages.gd
# De quoi fabriquer des engrenages et des cadrans d'horloge avec FormesDecor (étape 460, le monde
# de l'Horlogerie) : partagés par les pièces provisoires, les grands repères, les rouages qui
# tournent derrière les murs et les grandes roues du sol (GrandeRoue).
class_name DessinsRouages
extends RefCounted

const LAITON := Color(0.8, 0.57, 0.26)
const CUIVRE := Color(0.7, 0.39, 0.24)
const ACIER := Color(0.44, 0.53, 0.57)
const EMAIL := Color(0.96, 0.92, 0.8)
const ENCRE := Color(0.16, 0.12, 0.14)


## Le contour d'un engrenage vu de face : « dents » dents, hautes de « creux » m.
static func dessin(rayon: float, dents: int, creux: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var pas := TAU / dents
	for k in dents:
		var angle := pas * k
		points.append(Vector2.from_angle(angle - pas * 0.3) * (rayon - creux))
		points.append(Vector2.from_angle(angle - pas * 0.17) * rayon)
		points.append(Vector2.from_angle(angle + pas * 0.17) * rayon)
		points.append(Vector2.from_angle(angle + pas * 0.3) * (rayon - creux))
	return points


## Un polygone régulier (un disque à « cotes » côtés).
static func disque(rayon: float, cotes: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in cotes:
		points.append(Vector2.from_angle(TAU * (k + 0.5) / cotes) * rayon)
	return points


## Un engrenage plein, debout (il regarde vers +Z de « place », son milieu à l'origine de
## « place ») : la roue dentée, un disque plus sombre dessus, des rayons et un moyeu.
static func engrenage(f: FormesDecor, place: Transform3D, rayon: float, dents: int,
		epaisseur: float, couleur: Color) -> void:
	f.profil(dessin(rayon, dents, rayon * 0.16), epaisseur, place, couleur)
	var devant := place * Transform3D(Basis(), Vector3(0.0, 0.0, epaisseur * 0.5))
	f.profil(disque(rayon * 0.66, 12), 0.03, devant, couleur.darkened(0.42))
	for k in 3:
		var tour := Transform3D(Basis(Vector3.BACK, PI * k / 3.0), Vector3.ZERO)
		var pied := devant * tour * Transform3D(Basis(), Vector3(0.0, -rayon * 0.66, 0.0))
		f.boite(pied, Vector3(rayon * 0.16, rayon * 1.32, 0.07), couleur)
	f.profil(disque(rayon * 0.24, 8), 0.12, devant, couleur.lightened(0.18))


## Un cadran d'horloge (il regarde vers +Z) : le cercle de métal, l'émail (dans « face » : la
## partie qui brille, ou la même que « f »), douze traits et deux aiguilles.
static func cadran(f: FormesDecor, face: FormesDecor, place: Transform3D, rayon: float,
		heure: float) -> void:
	f.profil(disque(rayon * 1.14, 16), 0.16, place, LAITON)
	var devant := place * Transform3D(Basis(), Vector3(0.0, 0.0, 0.085))
	face.profil(disque(rayon, 16), 0.03, devant, EMAIL)
	for k in 12:
		var tour := Transform3D(Basis(Vector3.BACK, TAU * k / 12.0), Vector3(0.0, 0.0, 0.02))
		var trait_long := 0.24 if k % 3 == 0 else 0.13
		var pied := devant * tour * Transform3D(Basis(),
			Vector3(0.0, rayon * (0.92 - trait_long), 0.0))
		f.boite(pied, Vector3(rayon * 0.07, rayon * trait_long, 0.03), ENCRE)
	aiguille(f, devant, rayon * 0.52, rayon * 0.12, -TAU * heure / 12.0)
	aiguille(f, devant, rayon * 0.8, rayon * 0.075, -TAU * fmod(heure, 1.0))
	f.profil(disque(rayon * 0.1, 8), 0.09, devant, LAITON)


## Une aiguille pointue, tournée de « angle » (0 = midi).
static func aiguille(f: FormesDecor, place: Transform3D, longueur: float, largeur: float,
		angle: float) -> void:
	var forme := PackedVector2Array([
		Vector2(-largeur * 0.4, -longueur * 0.18), Vector2(largeur * 0.4, -longueur * 0.18),
		Vector2(largeur * 0.5, longueur * 0.7), Vector2(0.0, longueur),
		Vector2(-largeur * 0.5, longueur * 0.7),
	])
	var tour := Transform3D(Basis(Vector3.BACK, angle), Vector3(0.0, 0.0, 0.04))
	f.profil(forme, 0.03, place * tour, ENCRE)
