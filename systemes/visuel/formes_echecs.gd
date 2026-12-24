# formes_echecs.gd
# Les quatre PIÈCES D'ÉCHECS ENTIÈRES que les Deux Mains abattent (étape 526) : la Tour, le Pion,
# le Fou et la Dame, ivoires ou noires, faites en code. Une pièce d'échecs est « tournée » : on fait
# tourner son profil (une liste de hauteurs et de rayons) autour de son axe, comme sur un tour de
# menuisier. Les profils sont ceux des pièces brisées du décor de l'atelier 3D : mêmes silhouettes.
# Chaque forme n'est faite qu'une fois, puis partagée.
class_name FormesEchecs
extends RefCounted

const TOUR: StringName = &"tour"
const PION: StringName = &"pion"
const FOU: StringName = &"fou"
const DAME: StringName = &"dame"

## Ivoire et noir bleuté : [la pièce, ses anneaux].
const TEINTES: Array = [
	[Color(0.93, 0.91, 0.85), Color(0.25, 0.24, 0.29)],
	[Color(0.24, 0.24, 0.32), Color(0.88, 0.85, 0.78)],
]
const COTES: int = 20
## Les profils sont dessinés pour une pièce d'environ 8 de haut : voici sa taille dans le jeu.
const ECHELLE: float = 0.44
## [hauteur, rayon], de bas en haut.
const PROFILS: Dictionary = {
	TOUR: [
		[0.0, 2.7], [0.6, 2.7], [0.65, 2.4], [1.1, 2.3], [1.15, 2.0], [1.8, 1.85], [3.4, 1.62],
		[5.0, 1.62], [5.05, 2.15], [5.4, 2.2], [6.1, 2.25], [6.1, 0.1],
	],
	PION: [
		[0.0, 1.9], [0.5, 1.9], [0.55, 1.65], [0.95, 1.55], [1.0, 1.3], [1.4, 1.1], [2.3, 0.75],
		[3.1, 0.65], [3.15, 1.15], [3.4, 1.15], [3.45, 0.7], [3.6, 0.85], [4.0, 1.2], [4.5, 1.35],
		[5.0, 1.2], [5.4, 0.75], [5.6, 0.05],
	],
	FOU: [
		[0.0, 2.2], [0.55, 2.2], [0.6, 1.98], [1.05, 1.88], [1.1, 1.62], [1.5, 1.42], [2.2, 1.04],
		[3.4, 0.8], [4.5, 0.74], [4.55, 1.24], [4.85, 1.24], [4.9, 0.88], [5.15, 0.88], [5.4, 1.18],
		[6.0, 1.46], [6.6, 1.4], [7.4, 1.02], [8.1, 0.44], [8.3, 0.05],
	],
	DAME: [
		[0.0, 2.2], [0.6, 2.2], [0.65, 2.0], [1.1, 1.88], [1.15, 1.6], [1.6, 1.4], [2.6, 1.0],
		[4.4, 0.82], [4.45, 1.32], [4.75, 1.32], [4.8, 0.96], [5.1, 0.96], [6.7, 1.45], [6.9, 1.5],
		[6.95, 1.0], [7.3, 0.8], [7.6, 0.05],
	],
}
## Les bouts du profil (leur numéro) peints de l'autre couleur : le bord du socle et le col.
const ANNEAUX: Dictionary = {TOUR: [2, 8], PION: [2, 8], FOU: [2, 9], DAME: [2, 8]}
## La hauteur (m) de chaque pièce, et le rayon (m) de son socle.
const HAUTEURS: Dictionary = {TOUR: 3.1, PION: 2.5, FOU: 3.8, DAME: 3.6}
const RAYONS: Dictionary = {TOUR: 1.18, PION: 0.84, FOU: 0.97, DAME: 0.97}

static var _formes: Dictionary = {}


## La pièce de cette sorte et de ce camp, son pied à l'origine.
static func piece(sorte: StringName, camp: int) -> ArrayMesh:
	var cle := "%s%d" % [sorte, camp]
	if not _formes.has(cle):
		_formes[cle] = _fabriquer(sorte, TEINTES[clampi(camp, 0, 1)] as Array)
	return _formes[cle] as ArrayMesh


static func _fabriquer(sorte: StringName, teintes: Array) -> ArrayMesh:
	var couleur: Color = teintes[0]
	var anneau: Color = teintes[1]
	var f := FormesDecor.new()
	var dessin: Array = PROFILS[sorte]
	var peints: Array = ANNEAUX[sorte]
	for i in dessin.size() - 1:
		_tourner(f, dessin[i], dessin[i + 1], anneau if i in peints else couleur)
	match sorte:
		TOUR:
			_creneaux(f, couleur, anneau)
		FOU:
			_fente(f, couleur, anneau)
		DAME:
			_couronne(f, couleur, anneau)
	return f.fermer(FormesDecor.materiau_toon())


# Un tour complet entre deux points du profil.
static func _tourner(f: FormesDecor, bas: Array, haut: Array, couleur: Color) -> void:
	for k in COTES:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / COTES)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (k + 1) / COTES)
		var y_bas := Vector3.UP * float(bas[0])
		var y_haut := Vector3.UP * float(haut[0])
		var pente := (float(bas[1]) - float(haut[1])) / maxf(float(haut[0]) - float(bas[0]), 0.01)
		var dehors := (a + b).normalized() + Vector3.UP * pente
		f.carre((a * float(bas[1]) + y_bas) * ECHELLE, (b * float(bas[1]) + y_bas) * ECHELLE,
			(b * float(haut[1]) + y_haut) * ECHELLE, (a * float(haut[1]) + y_haut) * ECHELLE,
			dehors, couleur)


# La Tour : six créneaux, et le creux sombre au milieu.
static func _creneaux(f: FormesDecor, couleur: Color, anneau: Color) -> void:
	for k in 6:
		var tourne := Transform3D(Basis(Vector3.UP, TAU * k / 6.0), Vector3.ZERO)
		var place := tourne * Transform3D(Basis.IDENTITY, Vector3(0.0, 6.05, 1.85) * ECHELLE)
		f.boite(place, Vector3(1.35, 0.95, 0.75) * ECHELLE, couleur)
	f.cone(Vector3(0.0, 6.02, 0.0) * ECHELLE, 1.45 * ECHELLE, 1.45 * ECHELLE, 0.12 * ECHELLE, 14,
		anneau)


# Le Fou : la fente de sa mitre et sa petite boule.
static func _fente(f: FormesDecor, couleur: Color, anneau: Color) -> void:
	var penchee := Basis(Vector3.BACK, deg_to_rad(38.0))
	f.boite(Transform3D(penchee, Vector3(0.75, 6.35, 0.0) * ECHELLE),
		Vector3(0.24, 1.5, 2.5) * ECHELLE, anneau)
	f.boule(Vector3(0.0, 8.45, 0.0) * ECHELLE, Vector3.ONE * 0.36 * ECHELLE, couleur, 0.0, true)


# La Dame : huit pointes évasées et leurs boules, et une grosse boule au milieu.
static func _couronne(f: FormesDecor, couleur: Color, anneau: Color) -> void:
	for k in 8:
		var sens := Vector3.RIGHT.rotated(Vector3.UP, TAU * k / 8.0)
		var pied := sens * 1.25 + Vector3.UP * 6.8
		var bout := sens * 1.66 + Vector3.UP * 7.9
		f.tube(PackedVector3Array([pied * ECHELLE, bout * ECHELLE]),
			PackedFloat32Array([0.4 * ECHELLE, 0.08 * ECHELLE]), 5, couleur)
		f.boule(bout * ECHELLE, Vector3.ONE * 0.2 * ECHELLE, anneau)
	f.boule(Vector3(0.0, 7.7, 0.0) * ECHELLE, Vector3.ONE * 0.48 * ECHELLE, anneau, 0.0, true)
