# regle_projecteurs.gd
# La règle du Cirque des cauchemars (étape 465) : des projecteurs se promènent dans chaque salle ;
# celui qui est dans la lumière, héros ou ennemi, fait 30 % de dégâts en plus (voir Projecteur).
class_name RegleProjecteurs
extends RegleMonde

## Combien de projecteurs par salle, leur rayon (m) et leur vitesse (m/s).
@export var nombre: int = 3
@export var rayon: float = 2.5
@export var vitesse: float = 1.5


func installer(salle: Node3D, graine: int) -> void:
	var sols := sols_de(salle)
	if sols.is_empty():
		return
	for i in nombre:
		var projecteur := Projecteur.creer(rayon, vitesse, sols, graine + i * 7919)
		projecteur.name = "Projecteur"
		salle.add_child(projecteur, true)
