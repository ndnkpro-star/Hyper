# technique_traversee.gd
# TRAVERSÉE (épée ; refaite à l'étape 547, demande du 24/12/2026) : le héros ROULE jusqu'à l'ennemi
# le plus proche devant lui et se relève JUSTE DEVANT LUI, à portée de lame, pour le frapper. Avant,
# il roulait à travers l'ennemi et le frappait dans le dos.
# - Pendant toute la roulade et le coup, rien ne peut le toucher, et il passe à travers les ennemis
#   qui sont sur son chemin (pas à travers les murs).
# - L'ennemi bouge pendant la roulade ? Le héros suit : il arrive toujours devant lui.
# - Personne devant : une roulade tout droit (« Roulade Sans Cible » m), et le coup part devant.
# La durée de la roulade est celle de la préparation du coup.
class_name TechniqueTraversee
extends TechniqueEpee

const VITESSE_MAX: float = 40.0

## Il cherche un ennemi dans ce cône devant lui (degrés).
@export var angle_visee: float = 140.0
## Il s'arrête à cette distance (m) du bord de l'ennemi.
@export var distance_devant: float = 1.0

var cible: Ennemi = null
var direction: Vector3 = Vector3.FORWARD
var tour: float = 0.0
# Ce que la technique change, à rendre à la fin.
var protege: bool = false
var traverses: Array[PhysicsBody3D] = []


func commencer() -> void:
	cible = ennemi_devant(attaque.portee_traversee, angle_visee)
	if cible != null:
		tourner_vers(cible.global_position)
	direction = _au_sol(joueur.direction_regard()).normalized()
	joueur.peut_tourner = false
	joueur.facteur_vitesse = 0.0
	joueur.invulnerable = true
	protege = true
	# Le héros et les ennemis se traversent, dans les deux sens. Les murs l'arrêtent toujours.
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var corps := noeud as PhysicsBody3D
		if corps != null:
			joueur.add_collision_exception_with(corps)
			corps.add_collision_exception_with(joueur)
			traverses.append(corps)


func _physics_process(delta: float) -> void:
	if not protege or combat.technique != self:
		return
	if combat.etat == CombatJoueur.Etat.RECUPERATION:
		_rendre()
		return
	joueur.invulnerable = true
	if combat.etat != CombatJoueur.Etat.PREPARATION:
		return
	if joueur.projection != null or joueur.est_mort:
		return
	var part := combat._progression(attaque.duree_preparation)
	tour = TAU * smoothstep(0.0, 0.92, part)
	var reste := attaque.roulade_sans_cible * (1.0 - part)
	if is_instance_valid(cible) and cible.etat != Ennemi.Etat.MORT:
		var vers := _au_sol(cible.global_position - joueur.global_position)
		if vers.length() > 0.1:
			direction = vers.normalized()
			tourner_vers(cible.global_position)
		reste = maxf(vers.length() - ChocsPhysiques.rayon(cible) - distance_devant, 0.0)
	# Vitesse = ce qui reste à parcourir / le temps qui reste.
	var temps := attaque.duree_preparation * (1.0 - part) / combat.vitesse_du_coup()
	joueur.elan = (direction * (reste / maxf(temps, delta))).limit_length(VITESSE_MAX)


# Debout devant sa cible : la lame passe d'un côté à l'autre.
func frapper() -> void:
	tour = 0.0
	joueur.elan = Vector3.ZERO
	joueur.facteur_vitesse = CombatJoueur.DEPLACEMENT_EN_ATTAQUE
	if is_instance_valid(cible):
		tourner_vers(cible.global_position)
	tracer_devant()


func terminer() -> void:
	tour = 0.0
	_rendre()


# Il redevient vulnérable et solide.
func _rendre() -> void:
	if not protege or not is_instance_valid(joueur):
		return
	protege = false
	joueur.elan = Vector3.ZERO
	rendre_vulnerable()
	for corps in traverses:
		# (Un ennemi vaincu a peut-être déjà disparu.)
		if is_instance_valid(corps):
			joueur.remove_collision_exception_with(corps)
			corps.remove_collision_exception_with(joueur)
	traverses.clear()


func tour_du_heros() -> float:
	return tour
