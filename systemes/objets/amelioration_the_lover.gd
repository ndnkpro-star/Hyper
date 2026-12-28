# amelioration_the_lover.gd
# Carte « The Lover » de l'élément Ébullition (Feu 7 + Eau 7, étape 402). Quand le joueur
# lance son sort, The Lover (TheLover, acteurs/allies/the_lover.gd) vient : un petit ange rose
# qui reste jusqu'à sa mort (puis 30 s avant de pouvoir revenir). Il se met à l'abri, puis :
# - LIEN D'AMOUR (2 s de canalisation) : un lien rose le relie pendant 6 s à l'allié le plus
#   blessé ; cet allié et lui regagnent 10 PV par seconde, et l'allié fait +20 % de dégâts ;
# - quand le héros et lui ont tous leurs PV : FLÈCHE DU CATACLYSME (3 s de canalisation), une
#   flèche-cœur de 3 m lancée sur l'ennemi qui a le plus de PV (dégâts = 2 × PV max du héros).
#   Étape 581 : elle a un PRIX (le héros perd la moitié de ses PV quand elle part), elle traverse
#   les boucliers (pas ceux des boss) et fait tomber tous ceux qu'elle touche, même les boss.
# Elle ne peut pas être prise avec The Loved (et inversement).
# Ce fichier ne contient que les RÉGLAGES (lus par The Lover).
class_name AmeliorationTheLover
extends AmeliorationCompagnon

@export_group("Se mettre à l'abri")
## Il se sent à l'abri quand l'ennemi le plus proche est à au moins ... m.
@export var distance_securite: float = 5.0
## Au bout de ... s sans trouver d'abri, il agit quand même.
@export var attente_abri_max: float = 4.0

@export_group("Lien d'amour")
## Temps (s) de canalisation avant que le lien se forme.
@export var canalisation_lien: float = 2.0
## Durée (s) du lien.
@export var duree_lien: float = 6.0
## PV rendus chaque seconde à l'allié lié ET à The Lover.
@export var soin_par_seconde: float = 10.0
## Le statut posé sur l'allié lié (donnees/statuts/lien_d_amour.tres : +20 % de dégâts).
@export var statut_lien: Statut

@export_group("Flèche du cataclysme")
## Temps (s) de canalisation avant le tir.
@export var canalisation_fleche: float = 3.0
## L'attaque de la flèche (donnees/attaques/fleche_cataclysme.tres : feu + eau, recul).
@export var attaque_fleche: Attaque
## Dégâts de la flèche = PV max du héros × ce nombre (étape 404 : 2, soit 200 % de ses PV max ;
## 0 = les dégâts écrits dans l'attaque). × l'Os du compagnon et le Lien d'amour s'il l'a.
@export var part_vie_heros_fleche: float = 2.0
## Le prix de la flèche : part des PV du héros perdue quand elle part (0,5 = la moitié de ce qu'il
## a à ce moment-là : elle ne peut donc pas le tuer).
@export var part_vie_perdue: float = 0.5
## Longueur (m) de la flèche.
@export var longueur_fleche: float = 3.0
## La petite scène du héros, juste avant que la flèche parte (étape 541).
@export var scene_fleche: SceneCombinaison
## Temps (s) de repos après chaque lien ou flèche.
@export var repos: float = 1.0


func vient_au_sort() -> bool:
	return true


func creer_compagnon() -> CompagnonAmour:
	return TheLover.new()
