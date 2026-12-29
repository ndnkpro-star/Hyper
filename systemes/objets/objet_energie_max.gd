# objet_energie_max.gd
# Objet : la barre d'ÉNERGIE du héros est plus grande jusqu'à la fin de la partie (la place en plus
# arrive pleine). Voir Endurance.
# Ex. la « Pile de Volta » (donnees/objets/pile_de_volta.tres : +100, étape 611, demande du
# 29/12/2026).
class_name ObjetEnergieMax
extends Objet

## Énergie maximale en plus.
@export var energie_max: float = 100.0


func appliquer(joueur: Joueur) -> void:
	super(joueur)
	joueur.endurance.agrandir(energie_max)
