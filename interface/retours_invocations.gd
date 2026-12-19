# retours_invocations.gd
# Les INVOCATIONS du héros qui sont mortes et attendent de revenir (étape 405, demande du
# 19/12/2026) : un carré de leur couleur, avec les secondes qui restent, est dessiné à côté des
# carrés des statuts du héros (StatutsHeros).
# On les demande à chaque image (rien à prévenir) :
# - Buddy K.O. (Buddy.temps_avant_retour, sur « duree_retour ») ;
# - le compagnon d'Ébullition mort (The Lover, The Loved : AppelCompagnon.avant_retour) ;
# - Âme sœur tombée (son sort se recharge : LanceurSort.recharge_restante).
# Une nouvelle invocation qui revient après sa mort : l'ajouter dans du_heros().
class_name RetoursInvocations
extends RefCounted


# La liste des retours en attente : un dictionnaire par invocation (nom, couleur, restant, duree).
static func du_heros(joueur: Joueur) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	if not is_instance_valid(joueur):
		return liste
	var buddy := Buddy.de(joueur)
	if buddy != null and buddy.etat == Buddy.Etat.KO and buddy.reglages != null:
		_ajouter(liste, "Buddy", Buddy.COULEUR, buddy.temps_avant_retour, buddy.reglages.duree_retour)
	var appel := AppelCompagnon.de(joueur)
	if appel != null and appel.compagnon == null and appel.reglages != null:
		_ajouter(liste, appel.reglages.nom, appel.reglages.couleur, appel.avant_retour,
			appel.reglages.delai_retour)
	_ajouter_ame_soeur(liste, joueur.lanceur_sort)
	return liste


# Âme sœur : une seule utilisation ; morte, son sort se recharge (pas d'alliée en cours).
static func _ajouter_ame_soeur(liste: Array[Dictionary], lanceur: LanceurSort) -> void:
	if lanceur == null or lanceur.sort == null or not lanceur.sort.une_seule_utilisation:
		return
	if lanceur.charges >= 1 or is_instance_valid(lanceur.effet_en_cours):
		return
	_ajouter(liste, lanceur.sort.nom, lanceur.sort.couleur, lanceur.recharge_restante,
		lanceur.sort.recharge)


static func _ajouter(
	liste: Array[Dictionary], nom: String, couleur: Color, restant: float, duree: float
) -> void:
	if restant <= 0.0:
		return
	liste.append({"nom": nom, "couleur": couleur, "restant": restant, "duree": maxf(duree, restant)})
