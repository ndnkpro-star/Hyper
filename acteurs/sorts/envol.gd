# envol.gd
# Le sort ENVOL (vent, étape 285 ; refait à l'étape 580, demande du 28/12/2026) : le héros saute,
# une jambe tendue, et TOURBILLONNE sur lui-même jusqu'à « distance » m devant lui, par-dessus les
# murs et les obstacles. En chemin, il donne trois coups de pied tournants (« moments ») : chacun
# frappe tous les ennemis à moins de « rayon_coup » m avec l'attaque du sort.
# - Un ennemi À TERRE ou EN L'AIR prend « facteur_malmene » fois plus de dégâts (3).
# - Niveau 3 : le dernier coup de pied met en l'air (« statut_dernier_coup ») : le bond suivant
#   (le sort a alors deux utilisations) frappe donc trois fois plus fort.
# Pendant le saut, rien ne le touche (il est « piloté » : Joueur.pilote). Il retombe sur le sol où
# l'on peut marcher le plus proche du point visé.
class_name Envol
extends EffetSort

const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const SCENE_TRACE: PackedScene = preload("res://acteurs/effets/sorts/trace_envol.tscn")
const COULEUR: Color = Color(0.7, 1.0, 0.85)
const COULEUR_FORT: Color = Color(1.0, 0.86, 0.4)
## L'animation de l'atelier 3D, si elle existe ; sinon, la pose du coup de pied, figée (la vrille
## est faite par le code).
const ANIMATION: String = "Envol_Tourbillon"
const POSE: String = "Taijutsu_Pied"
const PART_POSE: float = 0.45
## Sans carte de navigation (hub) : on retombe à cette distance (m) avant le premier mur.
const MARGE_MUR: float = 0.6
## Nombre de tours sur lui-même pendant le saut.
const TOURS: float = 3.0

## Distance (m) du saut.
@export var distance: float = 10.0
## Durée (s) du saut.
@export var duree_saut: float = 0.78
## Hauteur (m) du saut, au milieu.
@export var hauteur_saut: float = 2.3
## Quand partent les coups de pied (0 = le départ, 1 = l'arrivée).
@export var moments: PackedFloat32Array = [0.16, 0.5, 0.84]
## Chaque coup de pied frappe les ennemis à moins de cette distance (m).
@export var rayon_coup: float = 2.4
## Dégâts × tant sur un ennemi à terre ou en l'air.
@export var facteur_malmene: float = 3.0
## Posé par le dernier coup de pied (vide = rien) : « En l'air » au niveau 3.
@export var statut_dernier_coup: Statut = null

var depart: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.ZERO
var temps: float = 0.0
var coups_donnes: int = 0


func commencer() -> void:
	depart = joueur.global_position
	arrivee = _point_d_arrivee()
	var vers := arrivee - depart
	vers.y = 0.0
	if vers.length() > 0.1:
		joueur.rotation.y = atan2(-vers.x, -vers.z)
	piloter_le_heros()
	if joueur.modele_anime != null:
		if joueur.modele_anime.a_l_animation(ANIMATION):
			joueur.modele_anime.jouer_action(ANIMATION, duree_saut)
		else:
			joueur.modele_anime.figer(POSE, PART_POSE, duree_saut)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), depart, 1.5, COULEUR)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(joueur) or joueur.pilote != self:
		queue_free()
		return
	temps += delta
	var avancee := clampf(temps / duree_saut, 0.0, 1.0)
	joueur.global_position = depart.lerp(arrivee, avancee)
	global_position = joueur.global_position
	while coups_donnes < moments.size() and avancee >= moments[coups_donnes]:
		coups_donnes += 1
		_donner_un_coup_de_pied(coups_donnes == moments.size())
	if avancee >= 1.0:
		_atterrir()


# Le modèle du héros monte vite, plane, puis redescend.
func hauteur_du_heros() -> float:
	var avancee := clampf(temps / duree_saut, 0.0, 1.0)
	return pow(sin(PI * avancee), 0.7) * hauteur_saut


# Il tourne comme une toupie (sauf si l'animation de l'atelier 3D le fait déjà).
func vrille_du_heros() -> float:
	if joueur.modele_anime != null and joueur.modele_anime.a_l_animation(ANIMATION):
		return 0.0
	return TAU * TOURS * clampf(temps / duree_saut, 0.0, 1.0)


# Un coup de pied tournant : tout ce qui est autour de lui est frappé.
func _donner_un_coup_de_pied(dernier: bool) -> void:
	_tracer_le_coup()
	for ennemi in ennemis_autour(joueur.global_position, rayon_coup):
		var malmene := ProjectionEnnemi.est_a_terre(ennemi) \
			or ProjectionEnnemi.dans_les_airs(ennemi)
		var degats := sort.attaque.degats * (facteur_malmene if malmene else 1.0)
		var lieu := ennemi.global_position \
			+ Vector3.UP * (0.8 + ProjectionEnnemi.hauteur_de(ennemi))
		frapper_ennemi(ennemi, sort.attaque, joueur.global_position, degats)
		EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), lieu, 1.3 if malmene else 0.8,
			COULEUR_FORT if malmene else COULEUR)
		if malmene:
			Ressenti.secouer(0.18)
		if dernier and statut_dernier_coup != null and is_instance_valid(ennemi):
			TechniqueEnLAir.soulever(ennemi, statut_dernier_coup, 0.0)


# Un grand croissant de vent à plat, presque un tour complet : le chemin du pied.
func _tracer_le_coup() -> void:
	var avant := joueur.direction_regard()
	avant.y = 0.0
	avant = avant.normalized()
	var cote := avant.cross(Vector3.UP)
	# (Penché un peu vers la caméra : à plat, on le verrait mal de côté.)
	var base := Basis(avant, cote, avant.cross(cote)).rotated(avant, 0.16)
	var centre := joueur.global_position + avant * 0.5 \
		+ Vector3.UP * (0.55 + hauteur_du_heros() * 0.75)
	TraceLame.poser(SCENE_TRACE, lieu_des_effets(), centre, base, rayon_coup * 0.86, COULEUR)


# Là où il retombe : sur le sol où l'on peut marcher le plus proche du point visé.
func _point_d_arrivee() -> Vector3:
	var voulu := depart + direction * distance
	var carte := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		var sol := NavigationServer3D.map_get_closest_point(carte, voulu)
		return place_libre(Vector3(sol.x, depart.y, sol.z))
	# Pas de carte (le hub) : on s'arrête un peu avant le premier mur sur le chemin.
	var requete := PhysicsRayQueryParameters3D.create(depart + Vector3.UP, voulu + Vector3.UP)
	requete.exclude = [joueur.get_rid()]
	var choc := get_world_3d().direct_space_state.intersect_ray(requete)
	if choc.is_empty():
		return voulu
	var point: Vector3 = choc["position"]
	var jusqu_au_mur := Vector2(point.x - depart.x, point.z - depart.z).length()
	return depart + direction * maxf(jusqu_au_mur - MARGE_MUR, 0.0)


# Il retombe sur ses pieds, là où aucun ennemi ne le gêne.
func _atterrir() -> void:
	joueur.global_position = place_libre(arrivee)
	if joueur.modele_anime != null:
		joueur.modele_anime.arreter_action()
	lacher_le_heros()
	joueur.elastique.rebondir(0.8)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), joueur.global_position, 2.0, COULEUR)
	queue_free()
