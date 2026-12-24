# speciale_offerte.gd
# Les utilisations GRATUITES de l'attaque spéciale (étape 518, demande du 24/12/2026), données par
# l'objet Essence de poursuite. C'est un statut du héros (donnees/statuts/speciale_offerte.tres) :
# un cumul = une spéciale gratuite ; elles s'additionnent, et le compte à rebours (3 s) repart à
# chaque nouvelle. Une spéciale gratuite ne touche pas à la recharge de la vraie.
# Appelé par CombatJoueur (tout est « static » : pas besoin d'en créer un exemplaire).
class_name SpecialeOfferte
extends RefCounted

const STATUT: Statut = preload("res://donnees/statuts/speciale_offerte.tres")


static func nombre(joueur: Joueur) -> int:
	return joueur.statuts.cumuls_de(STATUT)


static func donner(joueur: Joueur) -> void:
	joueur.statuts.appliquer(STATUT, joueur)


# Une spéciale part : vrai si elle était gratuite (elle est alors dépensée).
static func depenser(joueur: Joueur) -> bool:
	if nombre(joueur) <= 0:
		return false
	joueur.statuts.retirer_cumuls(STATUT.tag, 1)
	return true
