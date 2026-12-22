# grand_decor.gd
# Ce qui rend un monde UNIQUE (étapes 447 à 451, idées 3, 13 à 15, 17, 19, 22, 24, 25, 28 du
# 22/12/2026) : l'horizon derrière les murs, et de grandes choses propres à chaque monde. Cette
# fiche de base fait l'horizon ; chaque monde a la sienne, qui ajoute le reste (GrandDecorRuines,
# GrandDecorGlacier...). Rangée dans DecorMonde.grand_decor.
# Rien de tout cela ne bloque le héros, et rien n'est dessiné en qualité Économe.
class_name GrandDecor
extends Resource

const IMAGE_BRUIT: Texture2D = preload("res://modeles/decors/images/bruit.png")
const SHADER_MER: Shader = preload("res://systemes/visuel/grand_decor/mer_decor.gdshader")

@export_group("Mer (l'étendue tout en bas)")
## Vrai = la salle est perchée au-dessus d'une étendue (banquise, brume, lave).
@export var avec_mer: bool = false
## À combien de mètres sous la salle.
@export var profondeur: float = 8.0
@export var mer_sombre: Color = Color(0.1, 0.2, 0.4)
@export var mer_claire: Color = Color(0.3, 0.5, 0.7)
@export var mer_fissures: Color = Color(0.05, 0.1, 0.25)
## La couleur tout au loin (celle de la brume du monde).
@export var mer_loin: Color = Color(0.45, 0.6, 0.8)
@export_range(0.0, 1.0, 0.05) var fissures: float = 1.0
@export var force_fissures: float = 1.0
## Plus il est grand, plus les fissures sont fines (0,86 : environ un sixième de la surface).
@export_range(0.0, 1.0, 0.01) var seuil_fissures: float = 0.86
@export var echelle_mer: float = 0.03
@export var vitesse_mer: float = 0.004

@export_group("Falaise (sous la salle)")
@export var falaise_haut: Color = Color(0.3, 0.4, 0.6)
@export var falaise_bas: Color = Color(0.2, 0.35, 0.6)

@export_group("Silhouettes de l'horizon")
## La forme des silhouettes : des montagnes, ou des tours (avec des fenêtres allumées).
@export_enum("Montagnes", "Tours") var silhouette: int = 0
@export var silhouette_claire: Color = Color(0.6, 0.75, 0.95)
@export var silhouette_ombre: Color = Color(0.35, 0.5, 0.78)
## La couleur du sommet (neige, braise...), et la part de la montagne qu'elle couvre.
@export var silhouette_sommet: Color = Color(0.95, 0.98, 1.0)
@export_range(0.0, 1.0, 0.05) var part_sommet: float = 0.45
## La hauteur (m, par rapport au sol de la salle) des sommets de chaque plan : le plus près,
## celui du milieu, le plus loin.
@export var sommets: Vector3 = Vector3(0.5, 2.0, 3.0)
## Une montagne est plus ou moins pointue : le rayon de son pied pour 1 m de haut.
@export var largeur_silhouettes: float = 0.42


## Avant les autres objets : pose les pièces (chantier.poser...) et réserve leurs places.
func preparer(_chantier: ConstructeurDecor) -> void:
	pass


## À la fin : l'horizon, puis ce qui n'est pas une pièce (eau, aurore, particules...).
func construire(chantier: ConstructeurDecor) -> void:
	var boite := SelonQualite.creer("GrandDecor", Options.Qualite.NORMALE)
	chantier.salle.add_child(boite)
	if avec_mer:
		var horizon := HorizonDecor.new(self, chantier)
		_completer_l_horizon(horizon)
		horizon.construire(boite)
	_ajouter_le_reste(chantier, boite)


# À remplacer : des formes en plus dans l'horizon (ex. les pitons de glace du Glacier).
func _completer_l_horizon(_horizon: HorizonDecor) -> void:
	pass


# À remplacer par chaque monde : ce qu'il ajoute dans cette boîte.
func _ajouter_le_reste(_chantier: ConstructeurDecor, _boite: Node3D) -> void:
	pass


# Pour des pièces accrochées ou posées à intervalles réguliers contre un mur : les places
# possibles (au pied de sa face, face à la salle), loin des portes, une tous les « ecart » m.
func _places_sur_le_mur(
	chantier: ConstructeurDecor, bande: ConstructeurDecor.BandeDecor, ecart: float, loin: float
) -> Array[Transform3D]:
	var places: Array[Transform3D] = []
	var axes := Basis(bande.le_long, Vector3.UP, bande.normale)
	var nombre := floori((bande.longueur - 2.0) / ecart)
	for i in nombre:
		var distance := (i - (nombre - 1) / 2.0) * ecart
		var point := bande.bas + bande.normale * bande.epaisseur / 2.0 + bande.le_long * distance
		point.y = chantier.centre.y
		# Devant ce morceau de mur, il faut du sol (dans une salle en croix, un mur peut dépasser).
		if not chantier._sur_le_sol(point + bande.normale * 0.6):
			continue
		if not chantier._pres_d_une_porte(point, loin):
			places.append(Transform3D(axes, point))
	return places


# Un matériau fait d'un de nos shaders, avec ses réglages.
static func matiere(shader: Shader, reglages: Dictionary) -> ShaderMaterial:
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	materiau.set_shader_parameter("bruit", IMAGE_BRUIT)
	for nom: String in reglages:
		materiau.set_shader_parameter(nom, reglages[nom])
	return materiau
