# amelioration_compagnon.gd
# La BASE des deux cartes de l'élément Ébullition (étape 402) : « The Lover » et « The Loved ».
# Chacune fait venir un compagnon (CompagnonAmour) qui reste sur le terrain jusqu'à sa mort,
# puis ne peut pas revenir avant « delai_retour » secondes. Ce fichier garde les réglages
# communs ; le nœud AppelCompagnon (ajouté au joueur) fait venir le compagnon et le fait
# revenir. Chaque carte dit QUAND il vient (au lancer du sort, ou tout de suite) et lequel.
class_name AmeliorationCompagnon
extends Amelioration

@export_group("Le compagnon")
## Ses PV max : cette part des PV max du héros (× l'Os du compagnon).
@export var part_vie: float = 0.4
## Temps (s) après sa mort avant qu'il puisse revenir.
@export var delai_retour: float = 30.0
## Son modèle 3D animé (étapes 424-425, fait par l'atelier 3D). Vide, ou fichier absent : il garde
## ses formes simples.
@export var modele: DescriptionModele
## La petite scène du héros quand le compagnon arrive (étape 541) ; vide : il arrive simplement.
@export var scene_arrivee: SceneCombinaison


func appliquer(joueur: Joueur) -> void:
	# super() : la carte est rangée avec les objets du joueur (inventaire).
	super(joueur)
	AppelCompagnon.ajouter(joueur, self)


# Crochet : vrai s'il vient au lancer du sort du joueur (The Lover), faux s'il vient tout de
# suite et revient seul après sa mort (The Loved).
func vient_au_sort() -> bool:
	return false


# Crochet : un nouveau compagnon (pas encore dans l'arbre des nœuds).
func creer_compagnon() -> CompagnonAmour:
	return null
