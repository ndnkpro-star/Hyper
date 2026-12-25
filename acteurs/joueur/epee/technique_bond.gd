# technique_bond.gd
# Un BOND pendant la préparation du coup, et l'épée s'abat à l'atterrissage (étape 520) :
# - Coup bondissant : le héros saute en avant, l'épée levée, et frappe de haut en bas ;
# - Fend-terre : le même bond en SALTO AVANT (« tour_avant »), et le sol s'ouvre (« scene_sol ») ;
#   les ennemis touchés TOMBENT À TERRE (« duree_a_terre », étape 559, pour le Coup de grâce).
# Il vise l'ennemi devant lui et retombe à portée de lame (sinon, il saute de toute sa
# longueur). Les murs et les ennemis l'arrêtent (c'est son élan qui le déplace).
class_name TechniqueBond
extends TechniqueEpee

## Longueur (m) et hauteur (m) du bond.
@export var distance_bond: float = 2.6
@export var hauteur_bond: float = 1.1
## Il cherche un ennemi dans ce cône (degrés), et retombe à cette distance (m) de lui.
@export var angle_visee: float = 110.0
@export var distance_frappe: float = 1.3
## Vrai : il fait un salto avant pendant le bond.
@export var tour_avant: bool = false
## La part du bond où il s'accroupit avant de décoller (0,15 = 15 %).
@export var part_elan: float = 0.14

@export_group("À l'atterrissage")
## L'effet au sol (une scène EntailleSol ou EffetPonctuel), et sa taille (m).
@export var scene_sol: PackedScene
@export var taille_sol: float = 1.4
@export var secousse: float = 0.12
## Les ennemis touchés tombent et restent à terre tant de secondes (0 = ils restent debout).
@export var duree_a_terre: float = 0.0

var direction: Vector3 = Vector3.FORWARD
var distance: float = 0.0
var hauteur: float = 0.0
var tour: float = 0.0


func commencer() -> void:
	distance = distance_bond
	var cible := ennemi_devant(distance_bond + distance_frappe + 0.6, angle_visee)
	if cible != null:
		tourner_vers(cible.global_position)
		var vers := _au_sol(cible.global_position - joueur.global_position)
		var arret := distance_frappe + Attaque.rayon_de(cible) - Attaque.RAYON_CIBLE
		distance = clampf(vers.length() - arret, 0.0, distance_bond)
	direction = _au_sol(joueur.direction_regard()).normalized()
	joueur.peut_tourner = false


func _physics_process(_delta: float) -> void:
	if combat == null or combat.technique != self or combat.etat != CombatJoueur.Etat.PREPARATION:
		return
	if joueur.projection != null or joueur.est_mort:
		return
	var part := combat._progression(attaque.duree_preparation)
	if part < part_elan:
		return
	var vol := (part - part_elan) / (1.0 - part_elan)
	hauteur = hauteur_bond * 4.0 * vol * (1.0 - vol)
	if tour_avant:
		tour = TAU * smoothstep(0.0, 0.95, vol)
	var duree := attaque.duree_preparation * (1.0 - part_elan) / combat.vitesse_du_coup()
	joueur.elan = direction * (distance / maxf(duree, 0.05))


# Il retombe : l'épée s'abat.
func frapper() -> void:
	_atterrir()
	tracer_devant()
	var devant := joueur.global_position + direction * 0.7
	if scene_sol != null:
		var effet := EffetPonctuel.creer(scene_sol, lieu_des_effets(), devant, taille_sol,
			couleur_au_sol())
		if effet is EntailleSol:
			effet.global_basis = Basis.looking_at(direction, Vector3.UP)
	Ressenti.secouer(secousse)


# Ils basculent loin du coup. (Un boss, seulement s'il est étourdi : voir peut_tomber.)
func quand_coup_porte(ennemi: Ennemi, coup: Coup) -> void:
	if duree_a_terre <= 0.0 or coup.partie != partie or not ProjectionEnnemi.peut_tomber(ennemi):
		return
	ProjectionEnnemi.faire_tomber(ennemi, _au_sol(ennemi.global_position - joueur.global_position))
	ProjectionEnnemi.tenir_a_terre(ennemi, duree_a_terre)


# (La poussière a la couleur du monde ; l'entaille, celle du coup.)
func couleur_au_sol() -> Color:
	return ImpactChute.couleur_du_sol(joueur)


func terminer() -> void:
	_atterrir()


func _atterrir() -> void:
	hauteur = 0.0
	tour = 0.0
	if is_instance_valid(joueur):
		joueur.elan = Vector3.ZERO


func hauteur_du_heros() -> float:
	return hauteur


func tour_du_heros() -> float:
	return tour
