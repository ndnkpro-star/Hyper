# monde.gd
# Un monde de la partie (les Ruines, le Glacier...) : ses salles, son boss et son décor.
# Une partie enchaîne les mondes dans l'ordre : quand le boss d'un monde est vaincu,
# un portail mène au monde suivant ; le boss du dernier monde vaincu, c'est la victoire.
# Ajouter un monde = créer son fichier .tres (donnees/mondes/) et l'ajouter à la liste
# « Mondes » de la partie (niveaux/partie.tscn).
class_name Monde
extends Resource

@export var nom: String = "Monde"
## Nombre de salles avant le boss du monde.
@export var nombre_salles: int = 6
## Le type de la toute première salle du monde (pas de choix).
@export var type_premiere_salle: TypeSalle
## Les types de salle qui peuvent être proposés derrière les portes.
@export var types_au_choix: Array[TypeSalle] = []
## Le type de la salle du boss du monde.
@export var type_boss: TypeSalle
## Le mini-boss du monde, qui surgit à la fin d'une « maison de monstres » (événement de salle).
@export var mini_boss: PackedScene
## Étape 606 (demande du 28/12/2026) : les ennemis de ce monde qui n'arrivent qu'à partir de la
## salle « Salle De Tous Les Ennemis ». Avant, les salles tirent les leurs parmi les autres (environ
## 60 % des sortes d'ennemis du monde). Vide = tous, dès la 1re salle. (Ni boss ni invocations.)
@export var ennemis_tardifs: Array[PackedScene] = []
## La première salle où toutes les sortes d'ennemis peuvent venir.
@export var salle_de_tous_les_ennemis: int = 5
## Les points de vie des ennemis de ce monde sont multipliés par ce nombre (1,5 = + 50 %).
## Pas ceux du boss (réglés à la main), mais bien ceux des créatures qu'il invoque.
@export var multiplicateur_vie_ennemis: float = 1.0
## L'expérience donnée par les ennemis de ce monde (boss compris) est multipliée par ce
## nombre (1,5 = + 50 %). Étape 198 : Glacier 1,5, Crypte 2. Étape 237 : Volcan 2,5.
@export var multiplicateur_experience: float = 1.0
## Les dégâts des ennemis de ce monde (boss compris) sont multipliés par ce nombre, en plus de
## la difficulté qui monte à chaque salle (étape 299 : Volcan 1,2 = + 20 %).
@export var multiplicateur_degats_ennemis: float = 1.0

## La règle de ce monde (étape 461) : ce qu'elle pose dans chaque salle (tapis roulants...). Vide =
## pas de règle.
@export var regle: RegleMonde

## Un autre monde qui peut prendre sa place dans la partie (étape 528 : l'Échiquier pour la
## Crypte), une fois sur deux, au hasard. Vide = toujours lui. (Un chemin, pas une fiche : elle
## n'est chargée que si elle est tirée.)
@export_file("*.tres") var jumeau: String = ""

@export_group("Décor")
## Matériaux qui remplacent ceux des plans de salle (vide = garder ceux du plan).
@export var materiau_sol: Material
@export var materiau_murs: Material
@export var materiau_obstacles: Material
## Le ciel (vide = garder celui de la scène de la partie).
@export var environnement: Environment
## La couleur de la lumière du soleil (seulement si le monde n'a pas d'ambiance).
@export var couleur_lumiere: Color = Color(1, 1, 1)
## L'ambiance lumineuse : soleil, couleur des ombres, brume, halo, vignette, particules
## (vide = la lumière simple de la scène de la partie).
@export var ambiance: AmbianceMonde
## Le décor des salles : dalles, murs en pierre, objets... posés par-dessus le plan
## (vide = les boîtes simples du plan, peintes avec les matériaux ci-dessus).
@export var decor: DecorMonde


# Les ennemis qui ne viennent pas encore dans cette salle du monde (1 = la première).
func ennemis_absents(numero_salle: int) -> Array[PackedScene]:
	if numero_salle >= salle_de_tous_les_ennemis:
		return []
	return ennemis_tardifs


# Habille un plan de salle aux couleurs du monde : le sol, les murs, les obstacles.
func habiller(salle: Node) -> void:
	_peindre(salle.get_node_or_null("Sol"), materiau_sol)
	_peindre(salle.get_node_or_null("Murs"), materiau_murs)
	_peindre(salle.get_node_or_null("Obstacles"), materiau_obstacles)
	# Style toon : un contour sombre autour des murs et des obstacles (pas du sol).
	StyleToon.contourer(salle.get_node_or_null("Murs"))
	StyleToon.contourer(salle.get_node_or_null("Obstacles"))
	# La règle du monde d'abord : le décor se range autour de ce qu'elle pose.
	if regle != null and salle is Node3D:
		regle.installer(salle as Node3D, int(salle.get(&"graine_regle")))
	# Le décor en pièces 3D (il cache les boîtes qu'il remplace, mais garde leurs collisions).
	if decor != null:
		decor.construire(salle)
	# Ce qui flotte dans l'air (poussière, neige, feux follets...).
	if ambiance != null and salle is Node3D:
		ambiance.decorer(salle as Node3D)


# Donne ce matériau à toutes les formes (MeshInstance3D) sous ce nœud.
func _peindre(noeud: Node, materiau: Material) -> void:
	if noeud == null or materiau == null:
		return
	# Ombres en aplats (style toon). Le matériau est partagé : le faire une fois suffit,
	# mais le refaire ne change rien.
	StyleToon.rendre_toon(materiau)
	# find_children : tous les descendants de ce type (« * » = n'importe quel nom).
	for forme in noeud.find_children("*", "MeshInstance3D", true, false):
		(forme as MeshInstance3D).material_override = materiau
