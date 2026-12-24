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

## Le banc d'essai demande ce repère-là, dans toutes les salles (vide = au hasard).
static var repere_d_essai: String = ""
# Les repères qui n'ont pas encore été montrés, par monde (le chemin de sa fiche).
static var _sacs: Dictionary = {}

@export_group("Grands repères (étape 458)")
## Ce qu'on voit derrière le mur du fond : chaque salle en tire « reperes_par_salle » au hasard,
## sans remettre le même tant que tous n'ont pas été vus. Des noms de pièces.
@export var reperes: PackedStringArray = []
@export_range(0, 2) var reperes_par_salle: int = 1
## Celui de la première salle du monde (vide = au hasard), qu'on voit sur la carte postale.
@export var repere_d_arrivee: String = ""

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


## On entre dans ce monde : son repère d'arrivée ressort (les autres restent dans leur sac).
func recommencer() -> void:
	if not repere_d_arrivee.is_empty():
		_sacs.erase(resource_path)


# Tire les repères de cette salle : comme dans un sac de billes, on ne remet les billes que quand
# il est vide. Ainsi deux salles de suite n'ont pas le même arrière-plan.
func _tirer_les_reperes(hasard: RandomNumberGenerator) -> PackedStringArray:
	var tires := PackedStringArray()
	if not repere_d_essai.is_empty() and reperes.has(repere_d_essai):
		tires.append(repere_d_essai)
	elif not _sacs.has(resource_path) and reperes.has(repere_d_arrivee):
		tires.append(repere_d_arrivee)
		var reste := reperes.duplicate()
		reste.remove_at(reste.find(repere_d_arrivee))
		_sacs[resource_path] = reste
	while tires.size() < mini(reperes_par_salle, reperes.size()):
		var sac: PackedStringArray = _sacs.get(resource_path, PackedStringArray())
		if sac.is_empty():
			sac = reperes.duplicate()
		var rang := hasard.randi_range(0, sac.size() - 1)
		if not tires.has(sac[rang]):
			tires.append(sac[rang])
		sac.remove_at(rang)
		_sacs[resource_path] = sac
	return tires


# Pose les repères tirés derrière le mur du fond, d'un côté (-1 : à gauche, 1 : à droite, 0 : au
# hasard), et réserve leur place : aucune silhouette ne se dresse là.
func _poser_les_reperes(chantier: ConstructeurDecor, recul: float, rayon: float,
		cote: float = 0.0) -> void:
	var boite := chantier._boite_des_sols()
	if cote == 0.0:
		cote = -1.0 if chantier.hasard.randf() < 0.5 else 1.0
	for repere in _tirer_les_reperes(chantier.hasard):
		var x := boite.get_center().x + cote * clampf(boite.size.x * 0.2, 2.5, 6.5)
		var lieu := Vector3(x, chantier.centre.y - 0.2, boite.position.y - recul)
		var tour := Basis(Vector3.UP, -cote * chantier.hasard.randf_range(0.05, 0.25))
		chantier.poser(repere, Transform3D(tour, lieu), true, false)
		chantier.dehors_pris.append(Rect2(x - rayon, lieu.z - rayon, rayon * 2.0, rayon * 2.0))
		cote = -cote


# Des rochers qui montent de la mer pour porter les repères (à appeler dans _completer_l_horizon).
func _porter_les_reperes(horizon: HorizonDecor, rayon: float, dessus: Color) -> void:
	for pris in horizon.chantier.dehors_pris:
		var milieu := pris.get_center()
		horizon.piton(Vector3(milieu.x, horizon.chantier.centre.y - 0.25, milieu.y), rayon, dessus)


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


# Une pièce accrochée au mur est faite pour les murs de 4 m des kits. Dans une salle aux murs plus
# bas, on la rapetisse (vers le pied du mur) pour que son haut ne dépasse pas.
func _a_la_hauteur_du_mur(chantier: ConstructeurDecor, nom: String,
		place: Transform3D) -> Transform3D:
	var haut := chantier.boite_de(nom).end.y
	if haut <= chantier.decor.hauteur_murs:
		return place
	var echelle := Vector3.ONE * chantier.decor.hauteur_murs / haut
	return Transform3D(place.basis * Basis.from_scale(echelle), place.origin)


# Un matériau fait d'un de nos shaders, avec ses réglages.
static func matiere(shader: Shader, reglages: Dictionary) -> ShaderMaterial:
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	materiau.set_shader_parameter("bruit", IMAGE_BRUIT)
	for nom: String in reglages:
		materiau.set_shader_parameter(nom, reglages[nom])
	return materiau
