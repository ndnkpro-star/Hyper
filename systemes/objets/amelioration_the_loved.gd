# amelioration_the_loved.gd
# Carte « The Loved » de l'élément Ébullition (Feu 7 + Eau 7, étape 403). Dès qu'on la prend,
# The Loved (TheLoved, acteurs/allies/the_loved.gd) arrive à côté du héros : un gardien rose
# qui reste jusqu'à sa mort, puis revient tout seul 30 s plus tard. Toutes les 15 s, dès qu'un
# ennemi est proche, il PROVOQUE les ennemis à moins de 8 m pendant 4 s (ils ne visent plus que
# lui ; il prend 50 % de dégâts en moins), puis pose une ZONE DE SOIN de 3 m de diamètre qui
# rend 30 PV par seconde pendant 6 s au héros et aux alliés qui sont dedans.
# Elle ne peut pas être prise avec The Lover (et inversement : écrit dans the_loved.tres).
# Ce fichier ne contient que les RÉGLAGES (lus par The Loved).
class_name AmeliorationTheLoved
extends AmeliorationCompagnon

@export_group("Provocation")
## Rayon (m) dans lequel les ennemis sont provoqués.
@export var rayon_provocation: float = 8.0
## Durée (s) de la provocation.
@export var duree_provocation: float = 4.0
## Part des dégâts qu'il ne prend pas pendant la provocation (0,5 = -50 %).
@export var reduction_degats: float = 0.5
## Temps (s) entre le début de deux provocations.
@export var intervalle_cycle: float = 15.0

@export_group("Zone de soin")
## Rayon (m) de la zone (1,5 = 3 m de diamètre).
@export var rayon_soin: float = 1.5
## PV rendus chaque seconde à ceux qui sont dedans.
@export var soin_par_seconde: float = 30.0
## Durée (s) de la zone.
@export var duree_soin: float = 6.0


func vient_au_sort() -> bool:
	return false


func creer_compagnon() -> CompagnonAmour:
	return TheLoved.new()
