# objet_degats_a_terre.gd
# Objet NEUTRE « Talon d'Achille » (étape 591, demande du 28/12/2026) : le héros fait
# « multiplicateur » (× 1,5) fois plus de dégâts aux ennemis À TERRE (projetés, étourdis, brisés :
# ProjectionEnnemi.est_a_terre), boss compris.
# Ses coups et ses sorts (lu par Ennemi._multiplicateur_degats_recus), et aussi ses malus qui
# durent, comme la Brûlure (lu par Statuts._infliger_degats).
# Un ennemi encore en l'air ne compte pas.
# Fichier : donnees/objets/talon_d_achille.tres.
class_name ObjetDegatsATerre
extends Objet

## Les dégâts sont multipliés par ce nombre (1,5 = + 50 %).
@export var multiplicateur: float = 1.5


## Le facteur des dégâts de ce héros contre cet ennemi, en ce moment (1 = rien de plus).
static func facteur(joueur: Joueur, ennemi: Ennemi) -> float:
	var total := 1.0
	for objet in joueur.objets:
		var talon := objet as ObjetDegatsATerre
		if talon != null:
			total *= talon.multiplicateur
	return total if total > 1.0 and ProjectionEnnemi.est_a_terre(ennemi) else 1.0
