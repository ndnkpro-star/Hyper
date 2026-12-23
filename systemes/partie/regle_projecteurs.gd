# regle_projecteurs.gd
# La règle du Cirque des cauchemars (étape 465, refaite à l'étape 476) : dans chaque salle, des
# projecteurs suivent une VEDETTE tirée au sort toutes les 30 s parmi tous ceux qui sont là (héros,
# alliés, ennemis). Elle fait 30 % de dégâts en plus (voir TirageVedette et Projecteur).
class_name RegleProjecteurs
extends RegleMonde

## Combien de projecteurs par salle, leur rayon (m) et leur vitesse (m/s).
@export var nombre: int = 3
@export var rayon: float = 2.5
@export var vitesse: float = 1.5
## Le temps (s) entre deux tirages au sort : la vedette garde la lumière tout ce temps.
@export var duree_vedette: float = 30.0


func installer(salle: Node3D, graine: int) -> void:
	var sols := sols_de(salle)
	if sols.is_empty():
		return
	var tirage := TirageVedette.new()
	tirage.name = "TirageVedette"
	tirage.duree = duree_vedette
	tirage.hasard.seed = graine
	for i in nombre:
		var projecteur := Projecteur.creer(rayon, vitesse, sols, graine + i * 7919, i)
		projecteur.name = "Projecteur"
		salle.add_child(projecteur, true)
		tirage.projecteurs.append(projecteur)
	salle.add_child(tirage)
