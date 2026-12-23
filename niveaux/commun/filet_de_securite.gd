# filet_de_securite.gd
# Le FILET sous la salle (étape 476) : un ennemi qui passe à travers le sol y est ramené. Sans lui,
# il tomberait sans fin et la salle ne se terminerait jamais (elle attend que tous soient vaincus).
# - Il retient, pour chaque ennemi, le dernier endroit où il tenait debout, et l'y remet.
# - Chaque sauvetage est écrit dans le journal, avec cet endroit : on peut chercher la cause.
# Posé par Salle dans son _ready(). En coop, c'est le serveur qui surveille (ReseauEnnemis).
class_name FiletDeSecurite
extends Node

## On regarde tant de fois par seconde (en s entre deux fois).
const INTERVALLE: float = 0.25
## Il est tombé s'il est plus bas que ça (m) et descend au moins à cette vitesse (m/s) : un ennemi
## qui se cache exprès sous le sol, lui, ne tombe pas.
const PROFONDEUR: float = -2.0
const VITESSE_CHUTE: float = 3.0
## Ils reviennent en cercle à cette distance (m), tournés de cet angle (en radians) à chaque fois.
const ECART: float = 1.2
const ANGLE_ECART: float = 2.4

# Ennemi -> le dernier endroit où il était sur le sol.
var derniers_lieux: Dictionary = {}
var avant_controle: float = 0.0
# Combien ont été ramenés : chacun revient un peu à côté du précédent, jamais l'un dans l'autre.
var ramenes: int = 0


func _physics_process(delta: float) -> void:
	avant_controle -= delta
	if avant_controle > 0.0:
		return
	avant_controle = INTERVALLE
	if Reseau.en_coop():
		return
	var encore_la: Dictionary = {}
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null:
			continue
		var ici := ennemi.global_position
		if ici.y < PROFONDEUR and ennemi.velocity.y < -VITESSE_CHUTE:
			_ramener(ennemi)
		elif ennemi.is_on_floor():
			encore_la[ennemi] = ici
			continue
		if derniers_lieux.has(ennemi):
			encore_la[ennemi] = derniers_lieux[ennemi]
	derniers_lieux = encore_la


# Là où il était debout (sinon, juste au-dessus d'où il est tombé), au plus près du sol où l'on
# peut marcher.
func _ramener(ennemi: Ennemi) -> void:
	var ici := ennemi.global_position
	var lieu: Vector3 = derniers_lieux.get(ennemi, Vector3(ici.x, 0.0, ici.z))
	ramenes += 1
	lieu += Vector3.FORWARD.rotated(Vector3.UP, ANGLE_ECART * ramenes) * ECART
	var carte := ennemi.get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		var libre := NavigationServer3D.map_get_closest_point(carte, lieu)
		lieu = Vector3(libre.x, 0.0, libre.z)
	printerr("HORS DU SOL : ", ennemi.nom_bestiaire, " (", ennemi.name, ") en ",
		ici.snapped(Vector3.ONE * 0.1), ", debout pour la dernière fois en ",
		derniers_lieux.get(ennemi, "nulle part"), ", état ", ennemi.etat, ", recul ",
		ennemi.recul.snapped(Vector3.ONE * 0.1), " -> ramené en ", lieu.snapped(Vector3.ONE * 0.1))
	ennemi.velocity = Vector3.ZERO
	ennemi.recul = Vector3.ZERO
	ennemi.global_position = lieu
	ennemi.reset_physics_interpolation()
