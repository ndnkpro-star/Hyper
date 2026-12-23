# filet_de_securite.gd
# Le FILET de la salle (étape 476). Un ennemi éjecté de la salle tomberait sans fin, et la salle ne
# se terminerait jamais (elle attend que tous soient vaincus). Il fait deux choses :
# - ÉCARTER deux ennemis posés au même point. À chaque pas, Godot repousse deux corps qui se
#   chevauchent ; exactement au même point, il les pousse du MÊME côté : ils ne se séparent pas
#   et partent à plus de 60 m/s, à travers les murs (mesuré par la vérification automatique).
#   On les sépare pendant leur apparition, quand ils ne bougent pas encore.
# - RAMENER un ennemi passé sous le sol, là où il tenait debout pour la dernière fois. Chaque
#   sauvetage est écrit dans le journal : on peut chercher la cause.
# Posé par Salle dans son _ready(). En coop, c'est le serveur qui surveille (ReseauEnnemis).
class_name FiletDeSecurite
extends Node

## On regarde tant de fois par seconde (en s entre deux fois) : bien plus court qu'une apparition.
const INTERVALLE: float = 0.25
## Il est tombé s'il est plus bas que ça (m) et descend au moins à cette vitesse (m/s) : un ennemi
## qui se cache exprès sous le sol, lui, ne tombe pas.
const PROFONDEUR: float = -2.0
const VITESSE_CHUTE: float = 3.0
## Deux ennemis plus proches que ça (m) sont l'un dans l'autre : même les plus petits se touchent
## bien avant.
const DISTANCE_MEME_POINT: float = 0.15
## On les replace en cercle à cette distance (m), tournés de cet angle (en radians) à chaque fois.
const ECART: float = 1.2
const ANGLE_ECART: float = 2.4

# Ennemi -> le dernier endroit où il était sur le sol.
var derniers_lieux: Dictionary = {}
var avant_controle: float = 0.0
# Combien ont été replacés : chacun va un peu à côté du précédent.
var replaces: int = 0


func _physics_process(delta: float) -> void:
	avant_controle -= delta
	if avant_controle > 0.0:
		return
	avant_controle = INTERVALLE
	if Reseau.en_coop():
		return
	var ennemis: Array[Ennemi] = []
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		if noeud is Ennemi:
			ennemis.append(noeud as Ennemi)
	_ecarter_ceux_au_meme_point(ennemis)
	var encore_la: Dictionary = {}
	for ennemi in ennemis:
		var ici := ennemi.global_position
		if ici.y < PROFONDEUR and ennemi.velocity.y < -VITESSE_CHUTE:
			_ramener(ennemi)
		elif ennemi.is_on_floor():
			encore_la[ennemi] = ici
			continue
		if derniers_lieux.has(ennemi):
			encore_la[ennemi] = derniers_lieux[ennemi]
	derniers_lieux = encore_la


# (Un Acrobate sur les épaules de l'autre est bien plus haut que lui : il ne compte pas.)
func _ecarter_ceux_au_meme_point(ennemis: Array[Ennemi]) -> void:
	for i in ennemis.size():
		for j in range(i + 1, ennemis.size()):
			var ici := ennemis[j].global_position
			if ici.distance_to(ennemis[i].global_position) < DISTANCE_MEME_POINT:
				_replacer(ennemis[j], ici)
				break


# Là où il était debout (sinon, juste au-dessus d'où il est tombé).
func _ramener(ennemi: Ennemi) -> void:
	var ici := ennemi.global_position
	var lieu: Vector3 = derniers_lieux.get(ennemi, Vector3(ici.x, 0.0, ici.z))
	printerr("HORS DU SOL : ", ennemi.nom_bestiaire, " (", ennemi.name, ") en ",
		ici.snapped(Vector3.ONE * 0.1), ", debout pour la dernière fois en ",
		derniers_lieux.get(ennemi, "nulle part"), ", état ", ennemi.etat, ", recul ",
		ennemi.recul.snapped(Vector3.ONE * 0.1))
	ennemi.velocity = Vector3.ZERO
	ennemi.recul = Vector3.ZERO
	_replacer(ennemi, Vector3(lieu.x, 0.0, lieu.z))


# Un peu à côté de « lieu », au plus près du sol où l'on peut marcher.
func _replacer(ennemi: Ennemi, lieu: Vector3) -> void:
	replaces += 1
	var place := lieu + Vector3.FORWARD.rotated(Vector3.UP, ANGLE_ECART * replaces) * ECART
	var carte := ennemi.get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		place = NavigationServer3D.map_get_closest_point(carte, place)
	ennemi.global_position = Vector3(place.x, lieu.y, place.z)
	ennemi.reset_physics_interpolation()
