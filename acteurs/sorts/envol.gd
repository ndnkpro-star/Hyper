# envol.gd
# Le sort ENVOL (vent, étape 285) : le héros bondit jusqu'à « distance » m devant lui, par-dessus
# les ennemis et les obstacles (il retombe sur le sol où l'on peut marcher le plus proche du
# point visé). Pendant le saut, rien ne le touche (il est « piloté » : Joueur.pilote).
# À l'atterrissage, une onde de vent frappe et repousse tous les ennemis à moins de
# « rayon_onde » m (l'attaque du sort : chaque ennemi repoussé compte pour Vent arrière...).
class_name Envol
extends EffetSort

const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const COULEUR: Color = Color(0.7, 1.0, 0.85)
## Sans carte de navigation (hub) : on retombe à cette distance (m) avant le premier mur.
const MARGE_MUR: float = 0.6

## Distance (m) du saut.
@export var distance: float = 8.0
## Durée (s) du saut.
@export var duree_saut: float = 0.55
## Hauteur (m) du saut, au milieu.
@export var hauteur_saut: float = 2.5
## Taille (m) de l'onde de vent à l'atterrissage.
@export var rayon_onde: float = 4.0

var depart: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.ZERO
var temps: float = 0.0


func commencer() -> void:
	depart = joueur.global_position
	arrivee = _point_d_arrivee()
	var vers := arrivee - depart
	vers.y = 0.0
	if vers.length() > 0.1:
		joueur.rotation.y = atan2(-vers.x, -vers.z)
	piloter_le_heros()
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), depart, 1.5, COULEUR)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(joueur) or joueur.pilote != self:
		queue_free()
		return
	temps += delta
	var avancee := clampf(temps / duree_saut, 0.0, 1.0)
	joueur.global_position = depart.lerp(arrivee, avancee)
	if avancee >= 1.0:
		_atterrir()


# Le modèle du héros monte puis redescend (une demi-vague : sin de 0 à PI).
func hauteur_du_heros() -> float:
	return sin(PI * clampf(temps / duree_saut, 0.0, 1.0)) * hauteur_saut


# Là où il retombe : sur le sol où l'on peut marcher le plus proche du point visé.
func _point_d_arrivee() -> Vector3:
	var voulu := depart + direction * distance
	var carte := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		var sol := NavigationServer3D.map_get_closest_point(carte, voulu)
		return Vector3(sol.x, depart.y, sol.z)
	# Pas de carte (le hub) : on s'arrête un peu avant le premier mur sur le chemin.
	var requete := PhysicsRayQueryParameters3D.create(depart + Vector3.UP, voulu + Vector3.UP)
	requete.exclude = [joueur.get_rid()]
	var choc := get_world_3d().direct_space_state.intersect_ray(requete)
	if choc.is_empty():
		return voulu
	var point: Vector3 = choc["position"]
	var jusqu_au_mur := Vector2(point.x - depart.x, point.z - depart.z).length()
	return depart + direction * maxf(jusqu_au_mur - MARGE_MUR, 0.0)


# Il retombe : l'onde de vent frappe et repousse les ennemis autour.
func _atterrir() -> void:
	joueur.global_position = arrivee
	lacher_le_heros()
	for ennemi in ennemis_autour(arrivee, rayon_onde):
		frapper_ennemi(ennemi, sort.attaque, arrivee)
	DisqueExplosion.afficher(lieu_des_effets(), arrivee, rayon_onde, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), arrivee, rayon_onde, COULEUR)
	Ressenti.quand_explosion()
	queue_free()
