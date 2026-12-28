# amelioration_the_loved.gd
# Carte « The Loved » de l'élément Ébullition (Feu 7 + Eau 7, étape 403). Dès qu'on la prend,
# The Loved (TheLoved, acteurs/allies/the_loved.gd) arrive à côté du héros : un gardien rose
# qui reste jusqu'à sa mort, puis revient tout seul 30 s plus tard. Toutes les 15 s, dès qu'un
# ennemi est là, il CHARME les ennemis à moins de 16 m pendant 4 s (étape 581 : ils vont 2 fois
# moins vite, marchent jusqu'à lui et ne visent plus que lui ; il prend 50 % de dégâts en moins),
# puis pose une ZONE DE SOIN de 3 m de diamètre qui rend 30 PV par seconde pendant 6 s au héros
# et aux alliés qui sont dedans. Il court se mettre au milieu des ennemis, et explose à sa mort.
# Elle ne peut pas être prise avec The Lover (et inversement : écrit dans the_loved.tres).
# THE LOVED 2 (étape 428, the_loved_2.tres) = même classe, réglages plus forts : la DERNIÈRE
# carte prise règle The Loved. Zone de soin 2 fois plus large, et une CANALISATION : dès qu'il a
# encaissé 200 dégâts, il canalise 3 s sur le héros (rien ne l'interrompt), puis le sort du
# héros est rechargé (recharge réduite de 100 %).
# Ce fichier ne contient que les RÉGLAGES (lus par The Loved).
class_name AmeliorationTheLoved
extends AmeliorationCompagnon

@export_group("Charme")
## Rayon (m) dans lequel les ennemis sont charmés (8 avant l'étape 581).
@export var rayon_provocation: float = 16.0
## Durée (s) du charme.
@export var duree_provocation: float = 4.0
## Part des dégâts qu'il ne prend pas pendant le charme (0,5 = -50 %).
@export var reduction_degats: float = 0.5
## Temps (s) entre le début de deux charmes.
@export var intervalle_cycle: float = 15.0

@export_group("Zone de soin")
## Rayon (m) de la zone (1,5 = 3 m de diamètre).
@export var rayon_soin: float = 1.5
## PV rendus chaque seconde à ceux qui sont dedans.
@export var soin_par_seconde: float = 30.0
## Durée (s) de la zone.
@export var duree_soin: float = 6.0

@export_group("Canalisation (The Loved 2)")
## Dégâts qu'il doit encaisser pour lancer la canalisation (0 = jamais : The Loved 1).
@export var degats_pour_canalisation: float = 0.0
## Durée (s) de la canalisation sur le héros (rien ne l'interrompt).
@export var duree_canalisation: float = 3.0
## Part de la recharge du sort du héros retirée à la fin (1 = sort rechargé d'un coup).
@export var part_recharge_rendue: float = 1.0

@export_group("Sa mort (étape 581)")
## L'attaque de son explosion (rayon dans « rayon_explosion » ; vide : il n'explose pas).
@export var attaque_mort: Attaque
## Ses dégâts : les PV max du héros × ce nombre (× l'Os du compagnon).
@export var part_vie_heros_mort: float = 3.0
## La petite scène du héros à sa mort.
@export var scene_mort: SceneCombinaison


func vient_au_sort() -> bool:
	return false


func creer_compagnon() -> CompagnonAmour:
	return TheLoved.new()
