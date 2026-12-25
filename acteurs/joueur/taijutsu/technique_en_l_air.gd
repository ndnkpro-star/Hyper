# technique_en_l_air.gd
# Uppercut céleste (étape 419, Taijutsu) : chaque ennemi touché est lancé EN L'AIR (statut « En
# l'air » : il n'agit plus et prend 25 % de dégâts en plus). Les boss et mini-boss restent au sol
# (simple coup), sauf s'ils sont étourdis (étape 440) ; les morceaux de boss, toujours.
# Étape 559 (demande du 25/12/2026) : il monte vraiment, de 1 m par coup qui met en l'air (un ennemi
# déjà en l'air remonte de 1 m de plus), et finit à terre : voir ChuteProjetee.soulever.
# soulever() est LA façon de mettre un ennemi en l'air : tous les coups qui le font passent par là.
class_name TechniqueEnLAir
extends TechniqueCoup

## De combien (m) un coup fait monter l'ennemi.
const HAUTEUR_PAR_COUP: float = 1.0
## Le statut dure un rien de plus que le vol : c'est l'arrivée au sol qui l'enlève.
const MARGE_STATUT: float = 0.1

## Le statut posé (donnees/statuts/en_l_air.tres).
@export var statut: Statut
## Secondes en plus (ou en moins) sur la durée du statut.
@export var duree_en_plus: float = 0.0


func quand_coup_porte(ennemi: Ennemi, _coup: Coup) -> void:
	soulever(ennemi, statut, duree_en_plus)


# Lance cet ennemi en l'air, si on peut (les autres coups qui soulèvent s'en servent aussi).
# « en_plus » : des secondes en l'air en plus. « de_combien » : 0 = il reste à la hauteur où il est
# (les coups suivants d'une même série). Renvoie vrai s'il est bien en l'air.
static func soulever(ennemi: Ennemi, le_statut: Statut, en_plus: float,
		de_combien: float = HAUTEUR_PAR_COUP) -> bool:
	if le_statut == null or ennemi.etat == Ennemi.Etat.MORT:
		return false
	# (Mêmes ennemis que ceux qu'on peut projeter : un boss seulement s'il est étourdi.)
	if not ProjectionEnnemi.peut_projeter(ennemi):
		return false
	var vol := ProjectionEnnemi.soulever(ennemi, de_combien, le_statut.duree + en_plus)
	ennemi.statuts.appliquer(le_statut, null, null, 1, vol + MARGE_STATUT - le_statut.duree)
	return true
