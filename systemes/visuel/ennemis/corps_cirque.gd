# corps_cirque.gd
# Les corps PROVISOIRES des ennemis du Cirque des cauchemars (étape 466), faits de formes simples
# en attendant les modèles de l'atelier 3D (liste : docs/MODELES_ENNEMIS.md). Leur avant est vers
# -Z, leur origine entre leurs pieds. Voir CorpsProvisoire, qui les anime.
class_name CorpsCirque
extends RefCounted

const ROUGE := DessinsCirque.ROUGE
const CREME := DessinsCirque.CREME
const OR := DessinsCirque.OR
const VIOLET := DessinsCirque.VIOLET
const NUIT := DessinsCirque.NUIT
const TURQUOISE := DessinsCirque.TURQUOISE
const IVOIRE := DessinsCirque.IVOIRE
const BOIS := DessinsCirque.BOIS
const ACIER := Color(0.7, 0.74, 0.82)
const PEAU := Color(0.9, 0.68, 0.54)
const MAUVE := Color(0.55, 0.32, 0.68)

## La longueur (m) des échasses de l'Échassier : son corps est posé dessus.
const LONGUEUR_ECHASSE: float = 1.7


## Le corps de cet ennemi (null si le nom est inconnu).
static func creer(nom: StringName) -> FormesDecor:
	var f := FormesDecor.new()
	match nom:
		&"illusionniste":
			_illusionniste(f)
		&"echassier":
			_echassier(f)
		&"imitateur":
			_imitateur(f)
		&"lanceur_couteaux":
			_lanceur(f)
		&"acrobate":
			_acrobate(f)
		_:
			return null
	return f


## Son bras droit, une forme à part qui se lève et frappe (son origine : l'épaule).
static func creer_bras(nom: StringName) -> FormesDecor:
	var f := FormesDecor.new()
	match nom:
		&"illusionniste":
			_membre(f, Vector3.ZERO, Vector3(0.08, -0.34, -0.18), 0.075, NUIT)
			f.boule(Vector3(0.09, -0.38, -0.22), Vector3.ONE * 0.075, IVOIRE)
			# La baguette, un bout blanc et une étoile.
			_membre(f, Vector3(0.09, -0.38, -0.2), Vector3(0.09, -0.3, -0.66), 0.025, NUIT)
			_membre(f, Vector3(0.09, -0.3, -0.64), Vector3(0.09, -0.285, -0.76), 0.03, IVOIRE)
			f.profil(DessinsCirque.etoile(0.13), 0.05, _en(0.09, -0.27, -0.84), OR)
		&"echassier":
			_membre(f, Vector3.ZERO, Vector3(0.12, -0.36, -0.1), 0.09, TURQUOISE)
			f.boule(Vector3(0.13, -0.42, -0.12), Vector3.ONE * 0.1, IVOIRE)
			# Son klaxon.
			_membre(f, Vector3(0.13, -0.42, -0.1), Vector3(0.13, -0.42, -0.42), 0.04, OR)
			f.cone(Vector3.ZERO, 0.05, 0.16, 0.2, 8, OR,
				Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0.13, -0.42, -0.4)))
		&"imitateur":
			_membre(f, Vector3.ZERO, Vector3(0.1, -0.3, -0.12), 0.07, IVOIRE)
			f.boule(Vector3(0.12, -0.34, -0.2), Vector3(0.1, 0.12, 0.07), IVOIRE)
		&"lanceur_couteaux":
			_membre(f, Vector3.ZERO, Vector3(0.08, -0.36, -0.1), 0.08, IVOIRE)
			f.boule(Vector3(0.09, -0.41, -0.13), Vector3.ONE * 0.085, PEAU)
			# Trois couteaux en éventail.
			for k in 3:
				var tour := Basis(Vector3.UP, 0.45 * (k - 1))
				f.boite(Transform3D(tour, Vector3(0.09, -0.41, -0.13)) * _en(0.0, 0.0, -0.32),
					Vector3(0.06, 0.03, 0.4), ACIER)
		&"acrobate":
			_membre(f, Vector3.ZERO, Vector3(0.12, -0.3, -0.05), 0.055, PEAU)
			f.boule(Vector3(0.13, -0.33, -0.06), Vector3.ONE * 0.06, OR)
		_:
			return null
	return f


## La place de l'épaule de ce bras.
static func place_du_bras(nom: StringName) -> Vector3:
	match nom:
		&"echassier":
			return Vector3(0.34, 1.0, 0.0)
		&"acrobate":
			return Vector3(0.22, 1.0, 0.0)
		&"imitateur":
			return Vector3(0.25, 1.14, 0.0)
	return Vector3(0.29, 1.24, 0.0)


## Une échasse : son origine est en haut (le pied de l'Échassier), elle descend jusqu'au sol.
static func echasse() -> FormesDecor:
	var f := FormesDecor.new()
	var pas := LONGUEUR_ECHASSE / 5.0
	for k in 5:
		f.cone(Vector3(0.0, -LONGUEUR_ECHASSE + pas * k, 0.0), 0.075, 0.075, pas, 6,
			ROUGE if k % 2 == 0 else CREME)
	f.boite(_en(0.0, -LONGUEUR_ECHASSE, -0.02), Vector3(0.2, 0.1, 0.28), OR, 0.8)
	f.boite(_en(0.0, -0.06, -0.04), Vector3(0.22, 0.07, 0.34), BOIS)
	return f


## Le miroir de l'Imitateur, vu de face (vers -Z) : le cadre, puis la glace (à part : elle prend la
## couleur du sort recopié).
static func cadre_du_miroir() -> FormesDecor:
	var f := FormesDecor.new()
	f.profil(DessinsCirque.disque(0.4, 14), 0.06, _en(0.0, 0.0, 0.0), OR)
	f.profil(DessinsCirque.etoile(0.13), 0.09, _en(0.0, 0.43, 0.0), OR)
	_membre(f, Vector3(0.0, -0.38, 0.0), Vector3(0.0, -0.72, 0.02), 0.045, OR)
	return f


static func glace_du_miroir() -> FormesDecor:
	var f := FormesDecor.new()
	f.profil(DessinsCirque.disque(0.33, 14), 0.1, _en(0.0, 0.0, 0.0), Color.WHITE)
	return f


# --- Les corps -------------------------------------------------------------------------------

# Un magicien : longue cape doublée de rouge, plastron blanc, masque pâle, haut-de-forme immense.
static func _illusionniste(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.12, 0.0, -0.06), Vector3(0.17, 0.12, 0.34), NUIT, 0.8)
		_membre(f, Vector3(cote * 0.12, 0.1, 0.0), Vector3(cote * 0.1, 0.62, 0.0), 0.085, NUIT)
	f.cone(Vector3(0.0, 0.56, 0.0), 0.2, 0.26, 0.74, 8, VIOLET)
	f.boite(_en(0.0, 0.68, -0.2), Vector3(0.24, 0.56, 0.1), IVOIRE, 1.15)
	for k in 3:
		f.boule(Vector3(0.0, 0.76 + 0.15 * k, -0.27), Vector3.ONE * 0.03, OR)
	# La cape : un grand cône fendu devant, rouge dedans, au col dressé.
	for k in 9:
		var debut := PI * 0.1 + PI * 0.8 * k / 9.0 + PI
		var fin := PI * 0.1 + PI * 0.8 * (k + 1) / 9.0 + PI
		var a := Vector3(-cos(debut), 0.0, -sin(debut))
		var b := Vector3(-cos(fin), 0.0, -sin(fin))
		var bas := Vector3.UP * (0.1 if k % 2 == 0 else 0.2)
		var haut := Vector3.UP * 1.36
		var bord_a := a * 0.52 + bas
		var bord_b := b * 0.52 + Vector3.UP * (0.2 if k % 2 == 0 else 0.1)
		f.carre(bord_a, bord_b, b * 0.24 + haut, a * 0.24 + haut, a + b,
			MAUVE if k % 2 == 0 else MAUVE.darkened(0.15))
		f.carre(bord_a, bord_b, b * 0.24 + haut, a * 0.24 + haut, -a - b, ROUGE)
	for cote: float in [-1.0, 1.0]:
		f.boite(Transform3D(Basis(Vector3.BACK, cote * -0.4), Vector3(cote * 0.19, 1.24, 0.08)),
			Vector3(0.06, 0.34, 0.3), ROUGE, 0.7)
	_membre(f, Vector3(-0.29, 1.24, 0.0), Vector3(-0.4, 0.86, -0.14), 0.075, NUIT)
	f.boule(Vector3(-0.41, 0.81, -0.17), Vector3.ONE * 0.075, IVOIRE)
	# Le masque et le chapeau.
	f.boule(Vector3(0.0, 1.47, 0.0), Vector3(0.18, 0.2, 0.18), IVOIRE, 0.0, true)
	for cote: float in [-1.0, 1.0]:
		f.profil(DessinsCirque.losange(0.04, 0.08), 0.03, _en(cote * 0.075, 1.5, -0.175), NUIT)
		f.boite(Transform3D(Basis(Vector3.BACK, cote * 0.5), Vector3(cote * 0.07, 1.38, -0.18)),
			Vector3(0.13, 0.03, 0.03), NUIT)
	f.cone(Vector3(0.0, 1.62, 0.0), 0.36, 0.36, 0.05, 12, NUIT)
	f.cone(Vector3(0.0, 1.66, 0.0), 0.2, 0.26, 0.58, 10, NUIT.lightened(0.06))
	f.cone(Vector3(0.0, 1.67, 0.0), 0.215, 0.225, 0.12, 10, ROUGE)


# Un clown rondouillard : fraise blanche, boutons-pompons, cheveux rouges, petit chapeau pointu.
static func _echassier(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.17, 0.0, -0.1), Vector3(0.22, 0.13, 0.46), ROUGE, 0.85)
		_membre(f, Vector3(cote * 0.17, 0.1, 0.0), Vector3(cote * 0.14, 0.5, 0.0), 0.13,
			CREME if cote < 0.0 else TURQUOISE)
	f.boule(Vector3(0.0, 0.74, 0.0), Vector3(0.36, 0.4, 0.33), TURQUOISE, 0.0, true)
	f.boule(Vector3(0.1, 0.75, -0.03), Vector3(0.29, 0.37, 0.33), CREME, 0.0, true)
	for k in 3:
		f.boule(Vector3(0.0, 0.6 + 0.16 * k, -0.35 + 0.03 * k), Vector3.ONE * 0.07, OR)
	# La fraise : une couronne de plis.
	for k in 10:
		var sens := Vector2.from_angle(TAU * k / 10.0)
		f.boule(Vector3(sens.x * 0.24, 1.1, sens.y * 0.24), Vector3(0.11, 0.07, 0.11), IVOIRE)
	_membre(f, Vector3(-0.34, 1.0, 0.0), Vector3(-0.62, 0.86, -0.06), 0.09, CREME)
	f.boule(Vector3(-0.68, 0.84, -0.07), Vector3.ONE * 0.1, IVOIRE)
	var rien := FormesDecor.new()
	DessinsCirque.clown(f, rien, Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 1.34, 0.0)), 0.21)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.08, 1.4, -0.175), Vector3(0.028, 0.035, 0.02), OR.lightened(0.4))
	f.cone(Vector3(0.0, 1.52, 0.0), 0.14, 0.02, 0.34, 8, VIOLET)
	f.boule(Vector3(0.0, 1.87, 0.0), Vector3.ONE * 0.06, OR)


# Un mime : maillot rayé, bretelles, visage blanc à larmes noires, béret ; un miroir à la main.
static func _imitateur(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.11, 0.0, -0.05), Vector3(0.16, 0.1, 0.3), NUIT, 0.8)
		_membre(f, Vector3(cote * 0.11, 0.08, 0.0), Vector3(cote * 0.09, 0.6, 0.0), 0.09, NUIT)
	for k in 6:
		var bas := 0.56 + 0.115 * k
		f.cone(Vector3(0.0, bas, 0.0), 0.19 + 0.008 * k, 0.198 + 0.008 * k, 0.115, 8,
			IVOIRE if k % 2 == 0 else NUIT)
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.1, 0.56, -0.2), Vector3(0.05, 0.68, 0.05), ROUGE)
	# Le bras gauche tient le miroir devant lui (voir Imitateur).
	_membre(f, Vector3(-0.25, 1.14, 0.0), Vector3(-0.4, 0.86, -0.26), 0.07, IVOIRE)
	f.boule(Vector3(-0.42, 0.83, -0.3), Vector3(0.08, 0.09, 0.08), IVOIRE)
	f.boule(Vector3(0.0, 1.45, 0.0), Vector3(0.19, 0.21, 0.19), IVOIRE, 0.0, true)
	for cote: float in [-1.0, 1.0]:
		f.profil(DessinsCirque.losange(0.035, 0.1), 0.03, _en(cote * 0.075, 1.48, -0.185), NUIT)
	f.boite(_en(0.0, 1.32, -0.19), Vector3(0.1, 0.035, 0.03), ROUGE)
	f.boule(Vector3(0.03, 1.63, 0.02), Vector3(0.24, 0.07, 0.24), ROUGE, 0.0, true)
	f.boule(Vector3(0.03, 1.71, 0.02), Vector3.ONE * 0.035, ROUGE)


# Un costaud aux yeux bandés : gilet rouge à franges d'or, bandoulière de couteaux, moustache.
static func _lanceur(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.15, 0.0, -0.05), Vector3(0.2, 0.3, 0.34), BOIS, 0.85)
		_membre(f, Vector3(cote * 0.15, 0.26, 0.0), Vector3(cote * 0.12, 0.62, 0.0), 0.11, CREME)
	f.cone(Vector3(0.0, 0.56, 0.0), 0.25, 0.25, 0.1, 8, OR)
	f.cone(Vector3(0.0, 0.64, 0.0), 0.24, 0.34, 0.66, 8, ROUGE)
	f.boite(_en(0.0, 0.66, -0.25), Vector3(0.16, 0.62, 0.08), IVOIRE, 1.3)
	# La bandoulière et ses couteaux.
	var bande := Basis(Vector3.BACK, 0.75)
	f.boite(Transform3D(bande, Vector3(0.26, 0.66, -0.29)), Vector3(0.12, 0.76, 0.05), BOIS)
	for k in 4:
		var place := Transform3D(bande, Vector3(0.26, 0.66, -0.29)) * _en(0.0, 0.1 + 0.16 * k, -0.04)
		f.boite(place, Vector3(0.24, 0.04, 0.04), ACIER)
		f.boite(place * _en(0.13, -0.01, 0.0), Vector3(0.09, 0.06, 0.05), OR)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.32, 1.25, 0.0), Vector3(0.13, 0.11, 0.13), OR)
	_membre(f, Vector3(-0.33, 1.22, 0.0), Vector3(-0.46, 0.84, -0.06), 0.085, IVOIRE)
	f.boule(Vector3(-0.47, 0.78, -0.08), Vector3.ONE * 0.09, PEAU)
	# La tête : le bandeau rouge et ses deux pans, la moustache, le crâne rasé.
	f.boule(Vector3(0.0, 1.5, 0.0), Vector3(0.19, 0.21, 0.19), PEAU, 0.0, true)
	f.cone(Vector3(0.0, 1.5, 0.0), 0.205, 0.2, 0.1, 10, ROUGE)
	for cote: float in [-1.0, 1.0]:
		f.boite(Transform3D(Basis(Vector3.BACK, cote * 0.3), Vector3(cote * 0.07, 1.26, 0.23)),
			Vector3(0.08, 0.28, 0.03), ROUGE)
		f.boite(Transform3D(Basis(Vector3.BACK, cote * -0.35), Vector3(cote * 0.09, 1.38, -0.19)),
			Vector3(0.17, 0.05, 0.05), NUIT)


# Un petit acrobate en justaucorps étoilé : collant bicolore, bandeau et houppe dorée.
static func _acrobate(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		f.boite(_en(cote * 0.1, 0.0, -0.04), Vector3(0.13, 0.08, 0.24), OR, 0.85)
		_membre(f, Vector3(cote * 0.1, 0.06, 0.0), Vector3(cote * 0.08, 0.54, 0.0), 0.07,
			ROUGE if cote < 0.0 else TURQUOISE)
	f.cone(Vector3(0.0, 0.5, 0.0), 0.15, 0.21, 0.56, 8, TURQUOISE)
	f.boite(_en(-0.09, 0.52, -0.02), Vector3(0.2, 0.52, 0.36), ROUGE, 1.1)
	f.profil(DessinsCirque.etoile(0.14), 0.06, _en(0.0, 0.84, -0.21), OR)
	f.cone(Vector3(0.0, 0.5, 0.0), 0.17, 0.17, 0.07, 8, OR)
	_membre(f, Vector3(-0.22, 1.0, 0.0), Vector3(-0.34, 0.68, -0.05), 0.055, PEAU)
	f.boule(Vector3(-0.35, 0.65, -0.06), Vector3.ONE * 0.06, OR)
	f.boule(Vector3(0.0, 1.22, 0.0), Vector3(0.17, 0.18, 0.17), PEAU, 0.0, true)
	for cote: float in [-1.0, 1.0]:
		f.boule(Vector3(cote * 0.065, 1.23, -0.155), Vector3(0.025, 0.035, 0.02), NUIT)
	f.cone(Vector3(0.0, 1.3, 0.0), 0.175, 0.15, 0.07, 8, OR)
	f.boule(Vector3(0.0, 1.37, 0.0), Vector3(0.16, 0.08, 0.16), NUIT)
	f.cone(Vector3(0.0, 1.4, 0.02), 0.06, 0.03, 0.14, 6, ROUGE)


# --- Outils ----------------------------------------------------------------------------------

static func _en(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))


# Un membre (bras, jambe, manche) : un tube d'un point à un autre.
static func _membre(f: FormesDecor, debut: Vector3, fin: Vector3, rayon: float,
		couleur: Color) -> void:
	f.tube(PackedVector3Array([debut, fin]), PackedFloat32Array([rayon, rayon * 0.9]), 6, couleur)
