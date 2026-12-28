# catalogue_bonus.gd
# La liste de tous les bonus qui peuvent être proposés au joueur.
# Ajouter un bonus au jeu = créer son fichier .tres, puis l'ajouter à cette
# liste dans l'Inspecteur (fichier donnees/bonus/catalogue.tres).
class_name CatalogueBonus
extends Resource

@export var bonus: Array[Bonus] = []


# Tire au hasard « nombre » bonus différents, en évitant ceux de « exclus »
# (ceux que le joueur a déjà pris pendant cette partie, sauf les bonus cumulables
# qu'on peut reprendre) et ceux qui ne sont
# pas disponibles pour ce joueur (objet déjà possédé, sort déjà équipé...), ni ceux
# qui n'ont pas encore été débloqués chez la Collectionneuse.
func tirer(nombre: int, exclus: Array[Bonus], joueur: Joueur = null) -> Array[Bonus]:
	var disponibles := disponibles_pour(exclus, joueur)
	var tirage: Array[Bonus] = []
	while tirage.size() < nombre and not disponibles.is_empty():
		tirage.append(disponibles.pop_at(_tirer_un_rang(disponibles)) as Bonus)
	return tirage


# Le rang d'un bonus au hasard. Chacun a un nombre de « tickets » (Objet.chance_de_sortir : 1
# d'habitude, 0,25 pour un objet rare) : on tire un ticket, et on regarde à qui il est.
func _tirer_un_rang(liste: Array[Bonus]) -> int:
	var total := 0.0
	for un_bonus in liste:
		total += Objet.chance_de_sortir(un_bonus)
	var ticket := randf() * total
	for i in liste.size():
		ticket -= Objet.chance_de_sortir(liste[i])
		if ticket < 0.0:
			return i
	return liste.size() - 1


# Tous les bonus qu'on peut proposer à ce joueur (mêmes règles que tirer(), sans hasard).
func disponibles_pour(exclus: Array[Bonus], joueur: Joueur = null) -> Array[Bonus]:
	var disponibles: Array[Bonus] = []
	for un_bonus in bonus:
		if un_bonus == null:
			continue
		if un_bonus in exclus and not un_bonus.est_cumulable():
			continue
		if joueur != null and not un_bonus.est_disponible(joueur):
			continue
		# Prérequis pas encore remplis (ex. Souplesse : il faut d'abord Agilité × 3).
		if joueur != null and not un_bonus.prerequis_remplis(joueur):
			continue
		if not Progression.est_debloque_contenu(un_bonus.contenu_a_debloquer()):
			continue
		# Retiré chez le Voyageur D.D : jamais proposé.
		if ObjetsRetires.est_retire(un_bonus):
			continue
		disponibles.append(un_bonus)
	return disponibles
