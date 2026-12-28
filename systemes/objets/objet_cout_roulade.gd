# objet_cout_roulade.gd
# Objet de roulade : chaque roulade coûte moins d'énergie (voir Endurance et Roulade.cout_reel).
# (Avant l'étape 594 : il donnait une roulade de plus d'affilée.)
# Exemple : la « Plume du vent » (donnees/objets/plume_du_vent.tres), qui divise ce coût par 2.
class_name ObjetCoutRoulade
extends Objet

## L'énergie dépensée par une roulade est multipliée par ce nombre (0,5 = divisée par 2).
@export var facteur_cout: float = 0.5


func appliquer(joueur: Joueur) -> void:
	# super() : d'abord ce que fait tout objet (il rejoint la liste des objets du joueur).
	super(joueur)
	joueur.roulade.facteur_cout *= facteur_cout
