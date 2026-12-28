# esquive_ame.gd
# L'ESQUIVE d'Âme sœur (étape 292, demande du 17/12/2026). Ce petit script regarde ce qui
# menace la magicienne et lui dit OÙ aller ; c'est elle (AmeSoeur) qui bouge ou se téléporte.
# - Une attaque arrive sur elle : un ennemi tout près prépare (ou porte) un coup qui peut
#   l'atteindre, un tireur la vise, un tir ennemi fonce vers elle, ou une frappe annoncée au sol
#   (FrappeAuSol des boss) va tomber sous ses pieds : sens_d_esquive() rend la direction où fuir.
# - Elle préfère tirer de loin : ennemi_trop_pres() rend l'ennemi qui la serre de trop près
#   (elle recule avant de tirer) et point_de_recul() le point où reculer.
# Tout est « static » : il n'y a rien à garder d'une image à l'autre.
class_name EsquiveAme
extends RefCounted

## Marge (m) ajoutée à la portée du coup d'un ennemi : en deçà, elle esquive.
const MARGE_COUP: float = 1.2
## Elle ne regarde pas les coups des ennemis plus loin que ça (m).
const DISTANCE_COUP_MAX: float = 7.0
## Un tireur qui la vise compte comme une menace jusqu'à cette distance (m).
const DISTANCE_TIREUR: float = 13.0
## Un tir ennemi plus proche que ça (m), qui passe à moins de LARGEUR_TIR (m) d'elle : esquive.
const DISTANCE_TIR: float = 5.0
const LARGEUR_TIR: float = 1.1
## Marge (m) autour d'une frappe annoncée au sol.
const MARGE_FRAPPE: float = 0.6
## Un ennemi plus proche que ça (m) : elle recule avant de tirer.
const DISTANCE_RECUL: float = 4.0
## Elle recule de cette distance (m) à la fois.
const PAS_RECUL: float = 3.0
## Plus loin que ça (m) du héros, elle recule plutôt vers lui (7 avant l'étape 581 : elle est
## plus indépendante).
const DISTANCE_HEROS_MAX: float = 18.0


# La direction (à plat, longueur 1) où fuir la menace la plus pressante ; ZERO = aucune menace.
static func sens_d_esquive(ame: AmeSoeur) -> Vector3:
	var sens := _fuir_les_tirs(ame)
	if sens == Vector3.ZERO:
		sens = _fuir_les_frappes_au_sol(ame)
	if sens == Vector3.ZERO:
		sens = _fuir_les_coups(ame)
	return sens


# L'ennemi le plus proche à moins de DISTANCE_RECUL m d'elle (null s'il n'y en a pas).
static func ennemi_trop_pres(ame: AmeSoeur) -> Ennemi:
	var plus_proche: Ennemi = null
	var distance_min := DISTANCE_RECUL
	for noeud in ame.get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		var distance := _a_plat(ennemi.global_position - ame.global_position).length()
		if distance < distance_min:
			plus_proche = ennemi
			distance_min = distance
	return plus_proche


# Le point où reculer loin de cet ennemi (vers le héros si elle s'en est trop éloignée).
static func point_de_recul(ame: AmeSoeur, ennemi: Ennemi) -> Vector3:
	var fuite := _a_plat(ame.global_position - ennemi.global_position)
	if fuite.length() < 0.01:
		fuite = Vector3.BACK
	fuite = fuite.normalized()
	var vers_heros := _a_plat(ame.joueur.global_position - ame.global_position)
	if vers_heros.length() > DISTANCE_HEROS_MAX:
		fuite = (fuite + vers_heros.normalized() * 1.5).normalized()
	return ame.global_position + fuite * PAS_RECUL


# --- Les menaces -------------------------------------------------------------------------

# Un tir ennemi qui fonce vers elle : elle s'écarte sur le côté (hors de sa ligne).
static func _fuir_les_tirs(ame: AmeSoeur) -> Vector3:
	for noeud in ame.get_tree().get_nodes_in_group(Projectile.GROUPE):
		var tir := noeud as Projectile
		if tir == null or tir.groupe_cibles != Ennemi.GROUPE_CIBLES or tir.a_touche:
			continue
		var vers_elle := _a_plat(ame.global_position - tir.global_position)
		if vers_elle.length() > DISTANCE_TIR:
			continue
		var sens_tir := _a_plat(tir.direction)
		if sens_tir.length() < 0.01:
			continue
		sens_tir = sens_tir.normalized()
		var devant := vers_elle.dot(sens_tir)
		if devant <= 0.0:
			continue  # Il s'éloigne (déjà passé).
		var ecart := vers_elle - sens_tir * devant
		if ecart.length() > LARGEUR_TIR:
			continue
		return _de_cote(ame, sens_tir, ecart)
	return Vector3.ZERO


# Une frappe annoncée au sol (cercle des boss) va tomber sous ses pieds : elle en sort.
static func _fuir_les_frappes_au_sol(ame: AmeSoeur) -> Vector3:
	for noeud in ame.get_tree().get_nodes_in_group(Ennemi.GROUPE_EFFETS):
		var frappe := noeud as FrappeAuSol
		if frappe == null or frappe.a_frappe:
			continue
		var dehors := _a_plat(ame.global_position - frappe.global_position)
		if dehors.length() > frappe.rayon + MARGE_FRAPPE:
			continue
		if dehors.length() < 0.01:
			dehors = _a_plat(ame.joueur.global_position - ame.global_position)
		return dehors.normalized() if dehors.length() > 0.01 else Vector3.BACK
	return Vector3.ZERO


# Un ennemi prépare (ou porte) un coup qui peut l'atteindre : elle s'éloigne de lui ; un tireur
# qui la vise : elle s'écarte sur le côté.
static func _fuir_les_coups(ame: AmeSoeur) -> Vector3:
	for noeud in ame.get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or ennemi.attaque_en_cours == null:
			continue
		if ennemi.etat != Ennemi.Etat.PREPARATION and ennemi.etat != Ennemi.Etat.ACTIVE:
			continue
		var depuis := _a_plat(ame.global_position - ennemi.global_position)
		var attaque := ennemi.attaque_en_cours
		if attaque.scene_projectile != null:
			if ennemi.cible == ame and depuis.length() < DISTANCE_TIREUR:
				return _de_cote(ame, depuis.normalized(), Vector3.ZERO)
			continue
		var portee := minf(maxf(attaque.portee, attaque.rayon_explosion) + MARGE_COUP,
			DISTANCE_COUP_MAX)
		if depuis.length() < portee:
			return depuis.normalized() if depuis.length() > 0.01 else Vector3.BACK
	return Vector3.ZERO


# Une direction à angle droit de « ligne » : du côté de « ecart » (le côté où elle est déjà),
# sinon du côté du héros.
static func _de_cote(ame: AmeSoeur, ligne: Vector3, ecart: Vector3) -> Vector3:
	# cross() : une direction à angle droit (sur le côté), d'un côté ou de l'autre.
	var cote := ligne.cross(Vector3.UP).normalized()
	var choix := ecart
	if choix.length() < 0.2:
		choix = _a_plat(ame.joueur.global_position - ame.global_position)
	return cote if cote.dot(choix) >= 0.0 else -cote


static func _a_plat(vecteur: Vector3) -> Vector3:
	return Vector3(vecteur.x, 0.0, vecteur.z)
