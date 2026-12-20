# technique_ricochet.gd
# Ricochet (étape 420, Taijutsu) : un coup de pied sauté qui REBONDIT d'ennemi en ennemi (3 au
# plus) sans toucher le sol : le héros saute sur l'ennemi visé, le frappe, puis file vers le plus
# proche qu'il n'a pas encore frappé... Chaque rebond frappe un peu plus fort. Pendant ce temps,
# le héros ne peut pas être touché et traverse les ennemis (exceptions de collision, comme la
# Traversée). Personne autour : simple coup de pied dans le vide.
class_name TechniqueRicochet
extends TechniqueCoup

## Nombre d'ennemis frappés au plus, et où chercher le suivant (m autour du héros).
@export var nombre_rebonds: int = 3
@export var portee_recherche: float = 5.0
## Un saut d'un ennemi à l'autre : durée (s) et hauteur (m) du héros.
@export var duree_saut: float = 0.2
@export var hauteur: float = 1.0
## Dégâts en plus à chaque rebond (0,2 = +20 % au 2e, +40 % au 3e).
@export var bonus_par_rebond: float = 0.2
## Le héros s'arrête à cette distance (m) du centre de l'ennemi pour le frapper.
@export var distance_frappe: float = 0.7
## L'effet à chaque coup de pied (une scène EffetPonctuel), sa taille et sa couleur.
@export var scene_impact: PackedScene
@export var taille_impact: float = 1.2
@export var couleur: Color = Color(1.0, 0.85, 0.5)

var cibles: Array[Ennemi] = []
var cible: Ennemi = null
var temps: float = 0.0
var duree: float = 0.2
var en_vol: bool = false
var hauteur_actuelle: float = 0.0
var corps_traverses: Array[Node] = []
var invulnerable_avant: bool = false
# Vrai tant que le héros est rendu invulnérable par les rebonds (à lui rendre ensuite).
var protege: bool = false


func frapper() -> void:
	var premiere := ennemi_devant(portee_recherche, attaque.angle)
	if premiere == null:
		premiere = ennemi_le_plus_proche(joueur.global_position, 3.0)
	if premiere == null:
		finir_la_frappe()
		return
	invulnerable_avant = joueur.invulnerable
	joueur.invulnerable = true
	protege = true
	_traverser_les_ennemis()
	duree = duree_saut / maxf(joueur.facteur_vitesse_attaque, 0.1)
	_sauter_vers(premiere)


func _physics_process(delta: float) -> void:
	if not en_vol:
		# Après le dernier coup : le héros redescend.
		hauteur_actuelle = move_toward(hauteur_actuelle, 0.0, delta * hauteur / 0.15)
		return
	if not is_instance_valid(joueur) or joueur.projection != null or joueur.est_mort:
		_arreter()
		return
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		_suivante()
		return
	temps += delta
	var part := clampf(temps / duree, 0.0, 1.0)
	# 1er saut : il monte depuis le sol ; ensuite il rebondit en restant en l'air.
	if cibles.is_empty():
		hauteur_actuelle = hauteur * sin(PI / 2.0 * part)
	else:
		hauteur_actuelle = hauteur * (0.65 + 0.35 * sin(PI * part))
	var vers := _au_sol(cible.global_position - joueur.global_position)
	var arrivee := vers - vers.normalized() * distance_frappe if vers.length() > 0.01 else vers
	tourner_vers(cible.global_position)
	var reste := maxf(duree - temps, 0.03)
	joueur.elan = (arrivee / reste).limit_length(30.0)
	if part >= 1.0 or vers.length() <= distance_frappe + 0.15:
		_frapper_la_cible()


func _frapper_la_cible() -> void:
	var degats := attaque.degats * (1.0 + bonus_par_rebond * cibles.size())
	frapper_ennemi(cible, attaque, joueur.global_position, degats)
	if scene_impact != null:
		var lieu := cible.global_position + Vector3.UP * 0.9
		EffetPonctuel.creer(scene_impact, lieu_des_effets(), lieu, taille_impact, couleur)
	cibles.append(cible)
	_suivante()


# Le saut suivant (l'ennemi le plus proche pas encore frappé), sinon la fin.
func _suivante() -> void:
	if cibles.size() >= nombre_rebonds:
		_arreter()
		return
	var suivante := ennemi_le_plus_proche(joueur.global_position, portee_recherche, cibles)
	if suivante == null:
		_arreter()
		return
	_sauter_vers(suivante)


func _sauter_vers(ennemi: Ennemi) -> void:
	cible = ennemi
	temps = 0.0
	en_vol = true


func _arreter() -> void:
	en_vol = false
	_rendre_le_heros()
	finir_la_frappe()


# Le héros et les ennemis se traversent pendant les rebonds (dans les deux sens).
func _traverser_les_ennemis() -> void:
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var corps := noeud as PhysicsBody3D
		if corps == null or corps in corps_traverses:
			continue
		joueur.add_collision_exception_with(corps)
		corps.add_collision_exception_with(joueur)
		corps_traverses.append(corps)


func _rendre_le_heros() -> void:
	if not is_instance_valid(joueur):
		return
	joueur.elan = Vector3.ZERO
	if protege:
		joueur.invulnerable = invulnerable_avant
		protege = false
	for corps in corps_traverses:
		if is_instance_valid(corps):
			joueur.remove_collision_exception_with(corps)
			(corps as PhysicsBody3D).remove_collision_exception_with(joueur)
	corps_traverses.clear()


func terminer() -> void:
	en_vol = false
	_rendre_le_heros()


func hauteur_du_heros() -> float:
	return hauteur_actuelle
