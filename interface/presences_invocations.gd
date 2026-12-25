# presences_invocations.gd
# Les INVOCATIONS du héros qui ne restent qu'un moment (étape 571, demande du 25/12/2026) : le temps
# qu'il leur reste est écrit dans un carré, au début de la ligne des bonus (StatutsHeros).
# On les demande à chaque image (rien à prévenir) :
# - la Rouquine (Rouquine.temps_restant, sur le temps qu'elle avait à sa dernière relance).
# Une nouvelle invocation qui part au bout d'un moment : l'ajouter dans du_heros().
# (Celles qui meurent puis reviennent sont dans RetoursInvocations.)
class_name PresencesInvocations
extends RefCounted


# Un dictionnaire par invocation présente (nom, couleur, restant, duree).
static func du_heros(joueur: Joueur) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	if not is_instance_valid(joueur) or joueur.lanceur_sort == null:
		return liste
	var effet: Variant = joueur.lanceur_sort.effet_en_cours
	if is_instance_valid(effet) and effet is Rouquine:
		var fee := effet as Rouquine
		if fee.temps_restant() > 0.0:
			liste.append({
				"nom": "Rouquine", "couleur": Rouquine.COULEUR,
				"restant": fee.temps_restant(), "duree": maxf(fee.temps_plein, fee.temps_restant()),
			})
	return liste
