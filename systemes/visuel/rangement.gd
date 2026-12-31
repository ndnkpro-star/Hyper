# rangement.gd
# RANGER EN PARTANT (étape 631). Pour ne pas relire un fichier à chaque ennemi ou à chaque salle,
# le jeu garde en mémoire les modèles et les décors déjà lus. C'est utile tant qu'on est dans le
# même monde ; ensuite, ceux de l'ancien monde ne servent plus à rien, et restaient là jusqu'à la
# fermeture du jeu : chaque monde visité rendait la page un peu plus lourde.
# On les lâche donc tous en changeant de monde, derrière l'écran « Chargement… ». Ce qui sert
# encore (le modèle du héros, celui de Buddy...) est tenu par son personnage : il ne disparaît pas.
# Ce qui resservira sera simplement relu.
class_name Rangement
extends RefCounted


## Lâche les modèles et les décors gardés pour l'ancien lieu.
static func changer_de_lieu() -> void:
	# Les personnages et les ennemis.
	ModeleAnime._scenes_chargees.clear()
	ModeleAnime._animations_chargees.clear()
	# Les pièces des décors, leurs matières, et leurs listes de points.
	ConstructeurDecor._pieces.clear()
	ConstructeurDecor._kits_lus.clear()
	ConstructeurDecor._materiaux.clear()
	MatieresDecor._faites.clear()
	FusionDecor._relues.clear()
	FormeAtelier._formes.clear()
	# Les formes et les matières des grands ennemis d'un seul monde.
	FormesEchecs._formes.clear()
	FormesVeuve._formes.clear()
	NueeVampire._formes.clear()
	RempartDeGlace._scene = null
	RempartDeGlace._matiere = null
	RempartDalle._materiaux.clear()
	RempartDalle._scene_dalle = null
