# piece_de_scene.gd
# UN EFFET du décor d'une scène de combinaison (étape 630) : quel fichier de l'atelier 3D, quand il
# se joue, où il est posé autour du héros, et combien il y en a. La liste est dans la fiche de la
# combinaison (SceneCombinaison.pieces, donnees/combinaisons/*.tres) ; DecorCombinaison les joue.
class_name PieceDeScene
extends Resource

## Le fichier de l'effet (chemin TEXTE : chargé pendant le jeu ; absent = rien ne se voit).
@export_file("*.glb") var fichier: String = ""
## L'animation à jouer, puis celle qui tourne en boucle après elle (vide = aucune).
@export var animation: String = ""
@export var animation_en_boucle: String = ""
## Moment où il se joue (s, depuis le début du geste ; le COUP tombe à 0,93 s).
@export_range(0.0, 1.8, 0.01) var moment: float = 0.0
## Durée voulue de l'animation (s ; 0 = celle du fichier).
@export var duree: float = 0.0
## Sa taille (× celle du fichier).
@export var taille: float = 1.0
## Sa place autour du héros (m) : x vers la droite de l'écran, y vers le haut, z vers la caméra.
@export var place: Vector3 = Vector3.ZERO
## Plusieurs exemplaires en cercle autour de cette place : combien, le rayon du cercle (m), et le
## temps (s) entre deux.
@export_range(1, 12) var nombre: int = 1
@export var rayon: float = 0.0
@export var ecart: float = 0.0
## La part du cercle laissée vide du côté de la caméra (°) : rien ne passe devant le héros.
@export_range(0.0, 300.0, 1.0) var ouverture: float = 0.0
## D'autres couleurs que celles du fichier (transparent = celles du fichier) : pour ses couleurs
## pâles, puis pour ses couleurs franches.
@export var teinte: Color = Color.TRANSPARENT
@export var teinte_franche: Color = Color.TRANSPARENT
## Des objets du fichier qu'on ne veut pas voir (leurs noms).
@export var objets_caches: PackedStringArray = []
## Il s'en va au moment du coup (un tourbillon qui charge, par exemple).
@export var jusqu_au_coup: bool = false
