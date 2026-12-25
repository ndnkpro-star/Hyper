# technique_en_l_air.gd
# Uppercut céleste et Salto fouetté (étape 419, Taijutsu) : chaque ennemi touché est lancé EN L'AIR
# (statut « En l'air » : il n'agit plus pendant 1 s et prend 25 % de dégâts en plus ; son dessin
# monte, voir EnLAir). Les boss et mini-boss restent au sol (simple coup), sauf s'ils sont étourdis
# (étape 440) ; les morceaux de boss, toujours.
class_name TechniqueEnLAir
extends TechniqueCoup

## Le statut posé (donnees/statuts/en_l_air.tres).
@export var statut: Statut
## Secondes en plus (ou en moins) sur la durée du statut.
@export var duree_en_plus: float = 0.0


func quand_coup_porte(ennemi: Ennemi, _coup: Coup) -> void:
	soulever(ennemi, statut, duree_en_plus)


# Lance cet ennemi en l'air, si on peut (les autres coups qui soulèvent s'en servent aussi).
# Renvoie vrai s'il est bien en l'air.
static func soulever(ennemi: Ennemi, le_statut: Statut, en_plus: float) -> bool:
	if le_statut == null or ennemi.etat == Ennemi.Etat.MORT:
		return false
	# (Mêmes ennemis que ceux qu'on peut projeter : un boss seulement s'il est étourdi.)
	if not ProjectionEnnemi.peut_projeter(ennemi):
		return false
	ennemi.statuts.appliquer(le_statut, null, null, 1, en_plus)
	return true
