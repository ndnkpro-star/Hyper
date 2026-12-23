# force_ennemi.gd
# Par combien multiplier les dégâts d'un ennemi (étape 465) : la difficulté de la salle, fois son
# propre facteur (+20 % pour tous, le double pour M le Maudit), fois ses bonus du moment (la Vedette
# du Cirque : +30 %, quand les projecteurs le suivent). Demandé par tout ce qu'un ennemi peut
# frapper : le héros, Buddy, l'Âme sœur, les compagnons.
class_name ForceEnnemi
extends RefCounted


# 1 si la source n'est pas un ennemi, ou si elle a disparu entre-temps (d'où le « Variant » : un
# objet effacé passé à un paramètre typé ferait planter le script).
static func de(source: Variant) -> float:
	if not is_instance_valid(source) or not source is Ennemi:
		return 1.0
	var ennemi := source as Ennemi
	var facteur := ennemi.multiplicateur_degats * ennemi.facteur_degats
	if ennemi.statuts != null:
		facteur *= ennemi.statuts.produit(&"facteur_degats_infliges")
	return facteur
