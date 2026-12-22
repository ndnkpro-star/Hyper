# corps_horlogerie.gd
# Les corps PROVISOIRES des ennemis de l'Horlogerie (étape 462), faits de formes simples en
# attendant les modèles de l'atelier 3D (liste : docs/MODELES_ENNEMIS.md). Leur avant est vers -Z,
# leur origine entre leurs pieds. Voir CorpsProvisoire, qui les anime.
class_name CorpsHorlogerie
extends RefCounted

const LAITON: Color = Color(0.86, 0.63, 0.27)
const CUIVRE: Color = Color(0.72, 0.4, 0.24)
const ACIER: Color = Color(0.56, 0.6, 0.67)
const EMAIL: Color = Color(0.95, 0.9, 0.78)
const ENCRE: Color = Color(0.16, 0.14, 0.18)
const ROUGE: Color = Color(0.74, 0.16, 0.17)
const BLEU: Color = Color(0.2, 0.28, 0.5)
const VERT: Color = Color(0.22, 0.47, 0.34)
const CUIR: Color = Color(0.42, 0.26, 0.17)
const BOIS: Color = Color(0.45, 0.28, 0.18)
const JOUES: Color = Color(0.9, 0.5, 0.45)
const LUEUR: Color = Color(1.0, 0.88, 0.45)


## Le corps de cet ennemi (null si le nom est inconnu).
static func creer(nom: StringName) -> FormesDecor:
	var f := FormesDecor.new()
	match nom:
		&"soldat_cle":
			_soldat(f)
		&"garde_cuivre":
			_garde(f)
		&"arbaletrier":
			_arbaletrier(f)
		&"remonteur":
			_remonteur(f)
		&"coucou":
			_coucou(f)
		_:
			return null
	return f


## Son bras armé, s'il en a un : une forme à part, qui se lève et frappe (son origine : l'épaule).
static func creer_bras(nom: StringName) -> FormesDecor:
	var f := FormesDecor.new()
	match nom:
		&"soldat_cle":
			_membre(f, Vector3.ZERO, Vector3(0.05, -0.42, -0.12), 0.085, ROUGE)
			f.boule(Vector3(0.05, -0.46, -0.14), Vector3.ONE * 0.09, EMAIL)
			# Le sabre, pointe en avant.
			f.boite(_en(0.05, -0.5, -0.2), Vector3(0.2, 0.07, 0.07), LAITON)
			f.boite(_en(0.05, -0.49, -0.62), Vector3(0.04, 0.09, 0.85), ACIER)
		&"garde_cuivre":
			f.boule(Vector3.ZERO, Vector3(0.24, 0.22, 0.24), LAITON)
			_membre(f, Vector3.ZERO, Vector3(0.1, -0.5, -0.12), 0.14, CUIVRE)
			f.boule(Vector3(0.1, -0.55, -0.15), Vector3.ONE * 0.15, ACIER)
			# La hallebarde, plus haute que lui.
			_membre(f, Vector3(0.1, -1.05, -0.2), Vector3(0.1, 1.05, -0.2), 0.04, BOIS)
			f.cone(Vector3(0.1, 1.0, -0.2), 0.08, 0.0, 0.4, 6, ACIER)
			f.boite(_en(0.1, 0.62, -0.42), Vector3(0.06, 0.42, 0.42), ACIER)
			f.boite(_en(0.1, 0.72, -0.02), Vector3(0.05, 0.12, 0.28), ACIER)
		&"remonteur":
			# Sa grande clé, tenue comme une lance.
			_membre(f, Vector3.ZERO, Vector3(0.0, -0.18, -0.26), 0.06, CUIR)
			_membre(f, Vector3(0.0, -0.2, 0.3), Vector3(0.0, -0.2, -0.75), 0.045, LAITON)
			f.boite(_en(0.0, -0.3, -0.8), Vector3(0.16, 0.2, 0.12), LAITON)
			f.boule(Vector3(0.0, -0.2, 0.42), Vector3(0.06, 0.2, 0.17), LAITON)
			f.boule(Vector3(0.0, -0.2, 0.42), Vector3(0.07, 0.09, 0.07), ENCRE)
		_:
			return null
	return f


## La place de l'épaule du bras armé.
static func place_du_bras(nom: StringName) -> Vector3:
	match nom:
		&"garde_cuivre":
			return Vector3(0.52, 1.28, 0.0)
		&"remonteur":
			return Vector3(0.26, 0.72, -0.05)
		&"soldat_cle":
			return Vector3(0.33, 1.16, 0.0)
	return Vector3.ZERO


## La clé plantée dans le dos des automates : elle tourne autour de son axe (Z), l'anneau dehors.
static func cle(taille: float) -> ArrayMesh:
	var f := FormesDecor.new()
	var place := Transform3D(Basis.from_scale(Vector3.ONE * taille), Vector3.ZERO)
	f.tube(PackedVector3Array([Vector3(0, 0, -0.05), Vector3(0, 0, 0.3)]),
		PackedFloat32Array([0.045, 0.045]), 6, LAITON, place)
	for cote: float in [-1.0, 1.0]:
		var boucle := PackedVector3Array()
		var rayons := PackedFloat32Array()
		for i in 9:
			var angle := TAU * i / 8.0
			boucle.append(Vector3(cote * 0.17 + cos(angle) * 0.13, sin(angle) * 0.13, 0.3))
			rayons.append(0.045)
		f.tube(boucle, rayons, 5, LAITON, place)
	return f.fermer(FormesDecor.materiau_toon(true))


# --- Les corps -------------------------------------------------------------------------------

# Un soldat de plomb : veste rouge, bretelles blanches, haut bonnet noir à plumet, moustache.
static func _soldat(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.13, 0.0, -0.05), Vector3(0.19, 0.16, 0.32), ENCRE, 0.85)
		_membre(f, Vector3(cote * 0.13, 0.12, 0.0), Vector3(cote * 0.12, 0.52, 0.0), 0.09, BLEU)
		f.boule(Vector3(cote * 0.31, 1.2, 0.0), Vector3(0.14, 0.09, 0.14), LAITON)
	f.cone(Vector3(0.0, 0.46, 0.0), 0.31, 0.25, 0.14, 8, ROUGE.darkened(0.15))
	f.cone(Vector3(0.0, 0.58, 0.0), 0.25, 0.29, 0.66, 8, ROUGE)
	f.cone(Vector3(0.0, 0.62, 0.0), 0.275, 0.275, 0.09, 8, ENCRE)
	f.boite(_en(0.0, 0.62, -0.27), Vector3(0.13, 0.1, 0.05), LAITON)
	for cote: float in [-1.0, 1.0]:
		var penche := Basis(Vector3.BACK, cote * 0.5)
		f.boite(Transform3D(penche, Vector3(cote * 0.13, 0.7, -0.265)), Vector3(0.07, 0.5, 0.05), EMAIL)
	# Le bras gauche, raide le long du corps.
	_membre(f, Vector3(-0.33, 1.16, 0.0), Vector3(-0.38, 0.72, -0.04), 0.085, ROUGE)
	f.boule(Vector3(-0.38, 0.67, -0.05), Vector3.ONE * 0.09, EMAIL)
	# La tête de porcelaine, les joues rouges, la moustache, les yeux.
	f.boule(Vector3(0.0, 1.42, 0.0), Vector3(0.21, 0.2, 0.2), EMAIL, 0.0, true)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.13, 1.37, -0.14), Vector3(0.045, 0.035, 0.03), JOUES)
		f.boule(Vector3(cote * 0.075, 1.46, -0.18), Vector3(0.025, 0.04, 0.02), ENCRE)
		f.boite(Transform3D(Basis(Vector3.BACK, cote * 0.35), Vector3(cote * 0.07, 1.36, -0.2)),
			Vector3(0.13, 0.035, 0.03), ENCRE)
	# Le bonnet, sa plaque et son plumet.
	f.cone(Vector3(0.0, 1.53, 0.0), 0.21, 0.24, 0.42, 8, ENCRE)
	f.boite(_en(0.0, 1.5, -0.2), Vector3(0.26, 0.03, 0.12), LAITON)
	f.boite(_en(0.0, 1.62, -0.215), Vector3(0.13, 0.18, 0.04), LAITON, 0.6)
	f.cone(Vector3(0.0, 1.93, -0.12), 0.05, 0.08, 0.2, 6, ROUGE)


# Une armure de cuivre ventrue : cadran sur le ventre, casque à fente lumineuse, rivets.
static func _garde(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.22, 0.0, -0.06), Vector3(0.3, 0.2, 0.44), ACIER, 0.8)
		f.cone(Vector3(cote * 0.22, 0.18, 0.0), 0.15, 0.17, 0.3, 7, CUIVRE.darkened(0.2))
	f.cone(Vector3(0.0, 0.42, 0.0), 0.42, 0.52, 0.32, 10, CUIVRE)
	f.cone(Vector3(0.0, 0.74, 0.0), 0.52, 0.36, 0.6, 10, CUIVRE.lightened(0.06))
	f.cone(Vector3(0.0, 0.7, 0.0), 0.545, 0.545, 0.09, 10, LAITON)
	# Le manomètre sur le ventre.
	var ventre := Transform3D(Basis(Vector3.RIGHT, 0.24), Vector3(0.0, 1.0, -0.47))
	f.profil(DessinsRouages.disque(0.2, 12), 0.08, ventre, LAITON)
	f.profil(DessinsRouages.disque(0.155, 12), 0.1, ventre, EMAIL)
	f.boite(ventre * Transform3D(Basis(Vector3.BACK, 0.7), Vector3(0.0, -0.02, -0.055)),
		Vector3(0.03, 0.14, 0.02), ROUGE)
	# L'épaule et le bras gauche, avec un petit bouclier rond.
	f.boule(Vector3(-0.52, 1.28, 0.0), Vector3(0.24, 0.22, 0.24), LAITON)
	_membre(f, Vector3(-0.52, 1.24, 0.0), Vector3(-0.62, 0.8, -0.16), 0.14, CUIVRE)
	var bouclier := Transform3D(Basis(Vector3.UP, 0.35), Vector3(-0.64, 0.82, -0.36))
	f.profil(DessinsRouages.dessin(0.36, 10, 0.06), 0.1, bouclier, ACIER)
	f.boule(bouclier.origin + Vector3(0.0, 0.0, -0.06), Vector3(0.12, 0.12, 0.08), LAITON)
	# Le casque : une cloche, sa fente qui luit, une crête dentée.
	f.cone(Vector3(0.0, 1.3, 0.0), 0.3, 0.27, 0.26, 8, ACIER)
	f.cone(Vector3(0.0, 1.56, 0.0), 0.27, 0.06, 0.2, 8, ACIER)
	f.boite(_en(0.0, 1.42, -0.265), Vector3(0.34, 0.07, 0.08), ENCRE)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.08, 1.435, -0.3), Vector3(0.09, 0.04, 0.03), LUEUR)
	var crete := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0.0, 1.66, 0.0))
	f.profil(DessinsRouages.dessin(0.24, 10, 0.05), 0.06, crete, LAITON)


# Un automate maigre au chapeau à plume ; ses deux mains tiennent une arbalète d'acier.
static func _arbaletrier(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.12, 0.0, -0.05), Vector3(0.16, 0.12, 0.3), CUIR, 0.85)
		_membre(f, Vector3(cote * 0.12, 0.1, 0.0), Vector3(cote * 0.09, 0.6, 0.0), 0.06, LAITON)
		f.boule(Vector3(cote * 0.115, 0.34, -0.01), Vector3.ONE * 0.08, CUIVRE)
	f.cone(Vector3(0.0, 0.52, 0.0), 0.26, 0.17, 0.22, 7, VERT.darkened(0.2))
	f.cone(Vector3(0.0, 0.72, 0.0), 0.17, 0.25, 0.48, 7, VERT)
	f.boite(_en(0.0, 0.7, -0.17), Vector3(0.1, 0.1, 0.06), LAITON)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.26, 1.13, 0.0), Vector3.ONE * 0.1, LAITON)
		_membre(f, Vector3(cote * 0.26, 1.12, 0.0), Vector3(cote * 0.09, 0.98, -0.36), 0.055, LAITON)
	# L'arbalète : le fût, l'arc, un carreau prêt.
	f.boite(_en(0.0, 0.93, -0.42), Vector3(0.09, 0.09, 0.62), BOIS)
	_membre(f, Vector3(0.0, 0.99, -0.62), Vector3(0.38, 0.99, -0.42), 0.035, ACIER)
	_membre(f, Vector3(0.0, 0.99, -0.62), Vector3(-0.38, 0.99, -0.42), 0.035, ACIER)
	f.boite(_en(0.0, 1.02, -0.55), Vector3(0.035, 0.035, 0.55), LUEUR)
	# La tête, un gros œil de verre, le chapeau pointu et sa plume.
	f.boule(Vector3(0.0, 1.36, 0.0), Vector3(0.18, 0.18, 0.18), EMAIL, 0.0, true)
	f.boule(Vector3(0.07, 1.38, -0.15), Vector3(0.07, 0.07, 0.05), LAITON)
	f.boule(Vector3(0.07, 1.38, -0.19), Vector3(0.045, 0.045, 0.03), LUEUR)
	f.boule(Vector3(-0.08, 1.38, -0.16), Vector3(0.025, 0.035, 0.02), ENCRE)
	f.cone(Vector3(0.0, 1.45, 0.0), 0.3, 0.22, 0.05, 8, VERT.darkened(0.25))
	f.tube(PackedVector3Array([Vector3(0, 1.49, 0), Vector3(0, 1.66, 0.03), Vector3(0, 1.74, 0.22)]),
		PackedFloat32Array([0.2, 0.1, 0.02]), 7, VERT)
	_membre(f, Vector3(-0.17, 1.5, 0.02), Vector3(-0.28, 1.85, 0.18), 0.03, ROUGE)


# Un petit mécanicien tout rond : tablier de cuir, grosses lunettes, casquette, sac d'outils.
static func _remonteur(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.13, 0.0, -0.05), Vector3(0.2, 0.14, 0.32), ENCRE, 0.85)
	f.boule(Vector3(0.0, 0.48, 0.0), Vector3(0.33, 0.38, 0.3), BLEU, 0.0, true)
	f.boite(_en(0.0, 0.2, -0.28), Vector3(0.4, 0.45, 0.07), CUIR, 0.8)
	f.boite(_en(0.0, 0.32, -0.33), Vector3(0.22, 0.14, 0.05), LAITON)
	_membre(f, Vector3(-0.28, 0.72, 0.0), Vector3(-0.34, 0.45, -0.14), 0.07, BLEU)
	f.boite(_en(0.0, 0.42, 0.3), Vector3(0.4, 0.36, 0.2), CUIR.lightened(0.1))
	f.boule(Vector3(0.0, 0.98, -0.02), Vector3(0.23, 0.21, 0.21), Color(0.93, 0.7, 0.55), 0.0, true)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.09, 1.02, -0.2), Vector3(0.085, 0.085, 0.05), LAITON)
		f.boule(Vector3(cote * 0.09, 1.02, -0.235), Vector3(0.055, 0.055, 0.03), LUEUR)
	f.boule(Vector3(0.0, 0.93, -0.23), Vector3(0.06, 0.05, 0.05), JOUES)
	f.boite(_en(0.0, 0.84, -0.18), Vector3(0.24, 0.06, 0.08), EMAIL)
	f.boule(Vector3(0.0, 1.13, 0.0), Vector3(0.23, 0.11, 0.22), ROUGE)
	f.boite(_en(0.0, 1.09, -0.24), Vector3(0.24, 0.035, 0.18), ROUGE.darkened(0.2))


# Une horloge comtoise coiffée d'un chalet : le cadran, le balancier, la porte ronde de l'oiseau.
static func _coucou(f: FormesDecor) -> void:
	f.boite(_en(0.0, 0.0, 0.0), Vector3(0.95, 0.22, 0.6), BOIS.darkened(0.25), 0.92)
	f.boite(_en(0.0, 0.2, 0.0), Vector3(0.62, 1.0, 0.42), BOIS)
	f.boite(_en(0.0, 0.32, -0.2), Vector3(0.36, 0.74, 0.06), ENCRE)
	_membre(f, Vector3(0.0, 1.05, -0.25), Vector3(0.06, 0.55, -0.25), 0.02, LAITON)
	f.boule(Vector3(0.06, 0.5, -0.25), Vector3(0.1, 0.1, 0.04), LAITON)
	f.boite(_en(0.0, 1.18, 0.0), Vector3(1.0, 0.95, 0.56), BOIS.lightened(0.08))
	var cadran := _en(0.0, 1.47, -0.29)
	f.profil(DessinsRouages.disque(0.27, 14), 0.06, cadran, LAITON)
	f.profil(DessinsRouages.disque(0.22, 14), 0.08, cadran, EMAIL)
	f.boite(_en(0.0, 1.47, -0.345), Vector3(0.03, 0.17, 0.02), ENCRE)
	f.boite(Transform3D(Basis(Vector3.BACK, -1.9), Vector3(0.0, 1.47, -0.345)),
		Vector3(0.03, 0.12, 0.02), ENCRE)
	# Le trou de l'oiseau, noir, bordé de laiton.
	f.profil(DessinsRouages.disque(0.2, 10), 0.05, _en(0.0, 1.95, -0.28), LAITON)
	f.profil(DessinsRouages.disque(0.165, 10), 0.07, _en(0.0, 1.95, -0.28), ENCRE)
	# Le toit pointu du chalet, ses deux pans, et des feuilles de cuivre.
	for cote: float in [-1.0, 1.0]:
		var pan := Transform3D(Basis(Vector3.BACK, cote * -0.72), Vector3(cote * 0.36, 2.12, 0.0))
		f.boite(pan, Vector3(0.95, 0.1, 0.8), ROUGE.darkened(0.25))
		f.boule(Vector3(cote * 0.5, 1.2, -0.3), Vector3(0.13, 0.08, 0.05), CUIVRE)
	f.boite(_en(0.0, 2.1, 0.0), Vector3(0.62, 0.32, 0.5), BOIS.lightened(0.08), 0.2)


## L'oiseau du Coucou, au bout de son ressort (il sort par la porte ronde, vers -Z).
static func oiseau() -> FormesDecor:
	var f := FormesDecor.new()
	var spire := PackedVector3Array()
	var rayons := PackedFloat32Array()
	for i in 15:
		var angle := TAU * i / 4.0
		spire.append(Vector3(cos(angle) * 0.07, sin(angle) * 0.07, 0.75 - i * 0.045))
		rayons.append(0.022)
	f.tube(spire, rayons, 4, ACIER)
	var bleu := Color(0.25, 0.55, 0.75)
	f.boule(Vector3(0.0, 0.0, 0.0), Vector3(0.15, 0.15, 0.2), bleu, 0.0, true)
	f.boule(Vector3(0.0, 0.14, -0.14), Vector3(0.12, 0.12, 0.12), bleu.lightened(0.12), 0.0, true)
	f.boule(Vector3(0.0, -0.05, -0.08), Vector3(0.11, 0.1, 0.14), EMAIL)
	f.cone(Vector3(0.0, 0.0, 0.0), 0.05, 0.0, 0.2, 5, LAITON,
		Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0.0, 0.13, -0.24)))
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.07, 0.18, -0.23), Vector3(0.025, 0.03, 0.02), ENCRE)
		f.boite(Transform3D(Basis(Vector3.BACK, cote * -0.5), Vector3(cote * 0.2, 0.0, 0.02)),
			Vector3(0.22, 0.04, 0.2), bleu.darkened(0.25))
	return f


# --- Outils ----------------------------------------------------------------------------------

static func _en(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))


# Un membre (bras, jambe, manche) : un tube d'un point à un autre.
static func _membre(f: FormesDecor, debut: Vector3, fin: Vector3, rayon: float,
		couleur: Color) -> void:
	f.tube(PackedVector3Array([debut, fin]), PackedFloat32Array([rayon, rayon * 0.9]), 6, couleur)
