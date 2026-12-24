# regle_tours.gd
# La règle de l'Échiquier (étape 510) : chacun son tour. Dans chaque salle, elle pose le TourDeJeu
# (qui joue, qui attend) avec son sablier. Voir tour_de_jeu.gd.
class_name RegleTours
extends RegleMonde

## Le temps (s) d'un tour, et celui du tour d'un camp qui n'a plus personne.
@export var duree_tour: float = 8.0
@export var duree_camp_vide: float = 2.5


func installer(salle: Node3D, graine: int) -> void:
	var tour := TourDeJeu.new()
	tour.name = "TourDeJeu"
	tour.duree = duree_tour
	tour.duree_camp_vide = duree_camp_vide
	tour.hasard.seed = graine
	salle.add_child(tour)
