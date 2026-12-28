# objet_force_break.gd
# Objet de FEU (étape 578, demande du 28/12/2026) : les dégâts de feu des SORTS et de la BRÛLURE
# vident la barre de break des boss de monde « facteur » fois plus vite (1,5 = + 50 %). Leurs points
# de vie, eux, ne perdent rien de plus. Lu par BarreBreak (force_du_coup, force_du_statut).
# Fichier : donnees/objets/enclume_d_hephaistos.tres.
class_name ObjetForceBreak
extends Objet

## Les dégâts de feu comptent ce nombre de fois pour la barre de break.
@export var facteur: float = 1.5


# Combien de fois compter ces dégâts de feu (1 si ce héros n'a pas l'objet, ou si « cible » n'est
# pas un boss de monde).
static func facteur_pour(source: Node3D, cible: Ennemi) -> float:
	if not is_instance_valid(source) or cible is Maudit:
		return 1.0
	var joueur := source as Joueur
	if joueur == null:
		# Un allié du héros (la Rouquine...) : l'objet du héros compte.
		joueur = source.get(&"joueur") as Joueur
	if joueur == null:
		return 1.0
	for objet in joueur.objets:
		if objet is ObjetForceBreak:
			return (objet as ObjetForceBreak).facteur
	return 1.0
