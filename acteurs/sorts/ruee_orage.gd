# ruee_orage.gd
# Le sort RUÉE D'ORAGE (foudre, étape 286) : le héros fonce tout droit sur « distance » m (il
# s'arrête avant un mur). Pendant la ruée, rien ne le touche (il est « piloté » : Joueur.pilote)
# et il traverse les ennemis : chacun reçoit l'attaque du sort (une fois). Là où il s'arrête, une
# explosion de foudre de « rayon_explosion » m frappe encore avec l'attaque du sort : un ennemi
# traversé puis pris dans l'explosion est donc touché deux fois.
# Niveaux 2 et 3 (étape 300) : pendant la ruée, chaque ennemi à moins de « rayon_eclairs » m
# du héros reçoit aussi UN éclair (« attaque_eclairs » : 60 dégâts, 1 charge de foudre).
# Niveau 3 : « statut_traversee » (Étourdi) est posé sur les ennemis traversés.
# Étape 406 (demande du 19/12/2026) : le PREMIER ennemi touché est ATTRAPÉ : il est traîné devant
# le héros jusqu'au bout de la ruée, puis PROJETÉ (« projection_fin » m, ProjectionEnnemi). Pas
# un boss (ni mini-boss)... sauf si le coup l'a achevé : son corps est alors traîné et lancé.
# Étape 435 (effets de l'atelier 3D, idées 10a et 10b) : le héros laisse des silhouettes violettes
# sur son chemin (SilhouetteRemanente) et, à l'arrivée, un SILLON de terre brûlée qui grésille
# (sillon_orage.glb, étiré du départ à l'arrivée ; sans le fichier, l'ancien trait de foudre).
# Étape 517 (demande du 24/12/2026) : 1 m de plus, 20 % plus vite, et l'ennemi attrapé est projeté
# 50 % plus loin (7,5 m).
class_name RueeOrage
extends EffetSort

const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const SCENE_SILLON: PackedScene = preload("res://acteurs/effets/sorts/sillon_orage.tscn")
## Couleur des silhouettes laissées pendant la ruée (« a » = opacité au départ).
const COULEUR_SILHOUETTES: Color = Color(0.7, 0.6, 1.0, 0.55)
## Temps (s) entre deux silhouettes, et le temps qu'elles mettent à s'effacer.
const INTERVALLE_SILHOUETTES: float = 0.04
const DUREE_SILHOUETTES: float = 0.4
const COULEUR: Color = Color(0.7, 0.6, 1.0)
## Le héros s'arrête à cette distance (m) avant un mur.
const MARGE_MUR: float = 0.6
## Hauteur (m) des rayons qui cherchent les murs, et du trait de foudre laissé derrière.
const HAUTEUR_TRAIT: float = 0.9
## Ennemis touchés en chemin : ceux à moins de cette distance (m) du héros.
const RAYON_TRAVERSEE: float = 1.2
## Taille (m) de la boule de foudre autour du héros pendant la ruée.
const TAILLE_BOULE: float = 1.4
## L'ennemi attrapé est traîné à cette distance (m) devant le héros.
const DISTANCE_PRISE: float = 0.9
## ... et jamais à moins de tant (m) d'un mur.
const MARGE_PRISE: float = 0.5

## Distance (m) de la ruée.
@export var distance: float = 8.0
## Durée (s) de la ruée.
@export var duree_ruee: float = 0.238
## Taille (m) de l'explosion de foudre à l'arrivée.
@export var rayon_explosion: float = 3.0
## Statut posé sur chaque ennemi traversé (vide = rien). Les ennemis qui ne sont pas étourdis
## par les coups (golem de glace...) n'en reçoivent pas.
@export var statut_traversee: Statut = null
## L'éclair reçu par les ennemis tout près du héros pendant la ruée (vide = aucun ; niveaux 2 et 3).
@export var attaque_eclairs: Attaque = null
## Distance (m) au héros sous laquelle un ennemi reçoit l'éclair (une fois par ruée).
@export var rayon_eclairs: float = 1.0
## Distance (m) dont l'ennemi attrapé est projeté à la fin de la ruée (0 = personne n'est attrapé).
@export var projection_fin: float = 7.5

var depart: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.ZERO
var temps: float = 0.0
# L'attaque donnée aux ennemis traversés (celle du sort, + le statut au niveau 3).
var attaque_traversee: Attaque = null
# Les ennemis déjà traversés (chacun n'est touché qu'une fois en chemin).
var deja_touches: Dictionary = {}
# Les ennemis qui ont déjà reçu leur éclair pendant cette ruée.
var deja_foudroyes: Dictionary = {}
# Les ennemis que le héros traverse (exceptions de collision, retirées à la fin).
var corps_traverses: Array[PhysicsBody3D] = []
var boule: MeshInstance3D = null
# L'ennemi attrapé (traîné, puis projeté), ou null.
var prise: Ennemi = null
# Jusqu'où (m depuis le départ) l'ennemi traîné peut aller avant le mur.
var place_libre: float = INF
var avant_silhouette: float = 0.0


func commencer() -> void:
	depart = joueur.global_position
	arrivee = _point_d_arrivee()
	var vers := arrivee - depart
	vers.y = 0.0
	if vers.length() > 0.1:
		joueur.rotation.y = atan2(-vers.x, -vers.z)
	attaque_traversee = sort.attaque
	if statut_traversee != null:
		attaque_traversee = sort.attaque.copier()
		attaque_traversee.statut_pose = statut_traversee
	piloter_le_heros()
	_traverser_les_ennemis()
	var forme := SphereMesh.new()
	forme.radius = TAILLE_BOULE * 0.5
	forme.height = TAILLE_BOULE
	boule = ajouter_forme(forme, Color(COULEUR, 0.45))
	boule.position = Vector3.UP * HAUTEUR_TRAIT
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), depart, 1.5, COULEUR)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(joueur) or joueur.pilote != self:
		queue_free()
		return
	temps += delta
	var avancee := clampf(temps / duree_ruee, 0.0, 1.0)
	joueur.global_position = depart.lerp(arrivee, avancee)
	global_position = joueur.global_position
	if is_instance_valid(boule):
		boule.scale = Vector3.ONE * (0.8 + 0.3 * sin(temps * 60.0))
	_toucher_en_chemin()
	_trainer_la_prise()
	_laisser_une_silhouette(delta)
	if avancee >= 1.0:
		_exploser()


# Une silhouette du héros toutes les « INTERVALLE_SILHOUETTES » s (pas recopiées en coop).
func _laisser_une_silhouette(delta: float) -> void:
	avant_silhouette -= delta
	if avant_silhouette <= 0.0:
		avant_silhouette = INTERVALLE_SILHOUETTES
		SilhouetteRemanente.laisser(joueur.modele_anime, lieu_des_effets(), COULEUR_SILHOUETTES,
			DUREE_SILHOUETTES)


# Là où il s'arrête : « distance » m devant lui, ou un peu avant le premier mur sur le chemin.
func _point_d_arrivee() -> Vector3:
	var jusqu_ou := distance
	var espace := get_world_3d().direct_space_state
	var haut := Vector3.UP * HAUTEUR_TRAIT
	var requete := PhysicsRayQueryParameters3D.create(
		depart + haut, depart + direction * distance + haut)
	var exclus: Array[RID] = [joueur.get_rid()]
	# Le rayon s'arrête sur tout ce qui est solide : on ne garde que les murs et obstacles
	# (pas les ennemis, ni le sol), en relançant le rayon sans ce qu'il vient de toucher.
	for i in 8:
		requete.exclude = exclus
		var choc := espace.intersect_ray(requete)
		if choc.is_empty():
			break
		var corps := choc["collider"] as Node3D
		if corps != null and Projectile.est_un_obstacle(corps):
			var point: Vector3 = choc["position"]
			var jusqu_au_mur := Vector2(point.x - depart.x, point.z - depart.z).length()
			jusqu_ou = maxf(jusqu_au_mur - MARGE_MUR, 0.0)
			place_libre = maxf(jusqu_au_mur - MARGE_PRISE, 0.0)
			break
		exclus.append(choc["rid"])
	var fin := depart + direction * jusqu_ou
	# Pas de trou : on s'arrête sur le sol où l'on peut marcher le plus proche.
	var sol := au_sol(fin)
	return Vector3(sol.x, depart.y, sol.z)


# Le héros et les ennemis se traversent pendant la ruée (dans les deux sens).
func _traverser_les_ennemis() -> void:
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var corps := noeud as PhysicsBody3D
		if corps != null:
			joueur.add_collision_exception_with(corps)
			corps.add_collision_exception_with(joueur)
			corps_traverses.append(corps)


func _redevenir_solide() -> void:
	for corps in corps_traverses:
		if is_instance_valid(corps) and is_instance_valid(joueur):
			joueur.remove_collision_exception_with(corps)
			corps.remove_collision_exception_with(joueur)
	corps_traverses.clear()


# Chaque ennemi frôlé en chemin reçoit l'attaque du sort, une seule fois.
func _toucher_en_chemin() -> void:
	var ici := joueur.global_position
	for ennemi in ennemis_autour(ici, RAYON_TRAVERSEE):
		var cle := ennemi.get_instance_id()
		if deja_touches.has(cle):
			continue
		deja_touches[cle] = true
		frapper_ennemi(ennemi, attaque_traversee, ici - direction)
		# Le 1er ennemi qu'on peut projeter est attrapé (un boss : étourdi, ou achevé par ce coup).
		if prise == null and projection_fin > 0.0 and ProjectionEnnemi.peut_projeter(ennemi):
			_attraper(ennemi)
	_foudroyer_les_voisins(ici)


func _attraper(ennemi: Ennemi) -> void:
	prise = ennemi
	if ennemi.etat != Ennemi.Etat.MORT:
		# Il ne fait plus rien tant qu'il est traîné (statut Projeté jusqu'à la fin de la ruée).
		var statut := ProjectionEnnemi.STATUT_PROJETE
		ennemi.statuts.appliquer(statut, null, null, 1, duree_ruee + 0.2 - statut.duree)


# L'ennemi attrapé suit le héros, devant lui (pas dans le mur).
func _trainer_la_prise() -> void:
	if prise == null:
		return
	if not is_instance_valid(prise):
		prise = null
		return
	var parcouru := depart.distance_to(Vector3(joueur.global_position.x, depart.y,
		joueur.global_position.z))
	var place := depart + direction * minf(parcouru + DISTANCE_PRISE, place_libre)
	prise.global_position = Vector3(place.x, prise.global_position.y, place.z)
	prise.velocity = Vector3.ZERO
	prise.recul = Vector3.ZERO


# Niveaux 2 et 3 : un éclair tombe du ciel sur chaque ennemi tout près du héros (une fois).
func _foudroyer_les_voisins(ici: Vector3) -> void:
	if attaque_eclairs == null:
		return
	for ennemi in ennemis_autour(ici, rayon_eclairs):
		var cle := ennemi.get_instance_id()
		if deja_foudroyes.has(cle):
			continue
		deja_foudroyes[cle] = true
		Eclair.frapper(joueur, ennemi, attaque_eclairs, Eclair.depuis_le_ciel(ennemi))


# Arrivée : explosion de foudre (un éclair tombe du ciel) et trait de foudre sur le chemin.
func _exploser() -> void:
	joueur.global_position = arrivee
	lacher_le_heros()
	_redevenir_solide()
	for ennemi in ennemis_autour(arrivee, rayon_explosion):
		frapper_ennemi(ennemi, sort.attaque, arrivee)
	# L'ennemi traîné est lancé loin devant (vaincu par l'explosion : son corps vole aussi).
	if prise != null and is_instance_valid(prise):
		ProjectionEnnemi.projeter(prise, direction, projection_fin, joueur, false, true)
	prise = null
	var parent := lieu_des_effets()
	var haut := Vector3.UP * HAUTEUR_TRAIT
	# Le sillon de terre brûlée, du départ à l'arrivée (ou l'ancien trait de foudre).
	var sillon := EffetAtelier.poser(SCENE_SILLON, parent, depart)
	if sillon != null and sillon.modele != null:
		var au_ras := Vector3.UP * 0.02
		sillon.etirer(depart + au_ras, Vector3(arrivee.x, depart.y, arrivee.z) + au_ras)
	else:
		TraitLumineux.eclair(parent, depart + haut, arrivee + haut, COULEUR)
	TraitLumineux.eclair(parent, arrivee + Vector3.UP * Eclair.HAUTEUR_CIEL, arrivee, COULEUR)
	DisqueExplosion.afficher(parent, arrivee, rayon_explosion, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, parent, arrivee, rayon_explosion, COULEUR)
	Ressenti.quand_explosion()
	queue_free()


func _exit_tree() -> void:
	_redevenir_solide()
	super()
