# scene_combinaison.gd
# La fiche de la petite scène d'une COMBINAISON ÉLÉMENTAIRE (étape 541, demande du 24/12/2026) :
# quand elle se déclenche, le jeu s'arrête un instant et le héros fait son grand geste
# (CinematiqueCombinaison joue la scène). Une fiche par combinaison : donnees/combinaisons/*.tres.
# POUR RÉGLER LA FRÉQUENCE d'une scène : ouvrir sa fiche dans l'éditeur Godot et cocher ou
# décocher « A Chaque Fois ».
class_name SceneCombinaison
extends Resource

## Ce que fait pendant la scène celui qui la déclenche (le nuage de Kirin, un compagnon...).
enum Role { AUCUN, FOUDRE, ARRIVEE }

## Coché : la scène à CHAQUE fois. Décoché : la scène une fois par salle, puis le geste seul (sans
## arrêter le jeu). Ne compte que tant que le héros n'a qu'UNE combinaison (étape 607) : avec
## plusieurs, c'est toujours une scène par salle et par combinaison.
@export var a_chaque_fois: bool = true
## Le nom de la combinaison, si elle a PLUSIEURS fiches, qui partagent alors leur scène par salle
## (Ébullition : la flèche, l'arrivée et la mort d'un compagnon). Vide = le nom de ce fichier.
@export var combinaison: String = ""
## Le geste du héros : une animation de modeles/animations/combinaisons.glb.
@export var animation: String = ""
## Les deux couleurs de la scène : celles de l'élément de la combinaison (recopiées ici : une fiche
## qui citerait l'élément chargerait tous ses effets, qui citent eux-mêmes cette fiche).
@export var couleur: Color = Color.WHITE
@export var couleur_bis: Color = Color.WHITE
## Le grand titre, et la phrase écrite dessous.
@export var titre: String = ""
@export var phrase: String = ""
## De combien il se tourne de côté (degrés) au lieu de faire face à la caméra.
@export_range(-90.0, 90.0) var biais: float = 22.0
## La caméra : sa distance (× la normale : 0,5 = deux fois plus près), et de combien de degrés elle
## descend (téléphone debout). Chaque combinaison a sa vue.
@export_range(0.25, 1.0) var zoom: float = 0.4
@export_range(-50.0, 0.0) var descente: float = -36.0
## Ses effets autour du héros, dans l'ordre où ils se jouent (DecorCombinaison).
@export var pieces: Array[PieceDeScene] = []
## FOUDRE : un éclair tombe du nuage dans sa main. ARRIVEE : le compagnon apparaît au coup.
@export var role: Role = Role.AUCUN
## Le héros roule, vole, est à terre... : la scène l'attend ce temps au plus (s de jeu). Après, il
## n'y a pas de scène cette fois (l'effet de la combinaison, lui, a bien lieu).
@export var attente_max: float = 3.0
