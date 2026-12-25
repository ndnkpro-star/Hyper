# technique_pied_volant.gd
# Pied volant (étape 420, Taijutsu) : le héros BONDIT en avant (5,5 m au plus) vers l'ennemi devant
# lui. Le 1er ennemi atteint prend le coup de pied, et le héros rebondit en arrière. Personne sur
# le chemin : il atterrit au bout du bond.
# Étape 517 : 50 cm de portée en plus (5 m avant), à la même vitesse.
# Étape 439 (demande du 22/12/2026) : il ne PROJETTE plus l'ennemi.
# Étape 562 : il SUIT l'ennemi visé pendant le bond (un ennemi projeté vole encore : avant, le
# héros s'arrêtait là où l'ennemi se trouvait au départ, et le manquait).
class_name TechniquePiedVolant
extends TechniqueCoup

enum Phase { ATTENTE, BOND, REBOND, FINI }

## Le bond : longueur (m), durée (s) et hauteur (m) du saut.
@export var distance_bond: float = 5.5
@export var duree_bond: float = 0.33
@export var hauteur_bond: float = 0.7
## Le rebond en arrière après le coup.
@export var distance_rebond: float = 1.8
@export var duree_rebond: float = 0.25
@export var hauteur_rebond: float = 0.45
## Un ennemi à moins de cette distance (m, de centre à centre) devant le héros est touché.
@export var distance_frappe: float = 1.3

var phase: Phase = Phase.ATTENTE
var temps: float = 0.0
var duree: float = 0.3
var direction: Vector3 = Vector3.FORWARD
var distance: float = 0.0
var depart: Vector3 = Vector3.ZERO
var visee: Ennemi = null
var hauteur: float = 0.0


func frapper() -> void:
	direction = _au_sol(joueur.direction_regard()).normalized()
	distance = distance_bond
	# L'ennemi visé : le plus proche dans le cône de l'attaque (aide à la visée).
	visee = ennemi_devant(distance_bond + distance_frappe, attaque.angle)
	depart = joueur.global_position
	_suivre_la_cible(0.0)
	# (Plus le héros attaque vite, plus le bond est rapide : il tient dans la phase du coup.)
	duree = duree_bond / maxf(joueur.facteur_vitesse_attaque, 0.1)
	_changer_phase(Phase.BOND)


func _physics_process(delta: float) -> void:
	if phase == Phase.ATTENTE or phase == Phase.FINI or not is_instance_valid(joueur):
		return
	if joueur.projection != null or joueur.est_mort:
		_finir()
		return
	temps += delta
	if phase == Phase.BOND:
		var parcouru := _au_sol(joueur.global_position - depart).length()
		_suivre_la_cible(parcouru)
		hauteur = hauteur_bond * sin(PI * clampf(parcouru / maxf(distance, 0.5), 0.0, 1.0))
		var touche := ennemi_devant(distance_frappe, 120.0)
		if touche != null:
			_toucher(touche)
		elif parcouru >= distance or temps >= duree * 1.5:
			_finir()
			finir_la_frappe()
		else:
			joueur.elan = direction * (distance_bond / duree)
	elif phase == Phase.REBOND:
		var part := clampf(temps / duree, 0.0, 1.0)
		hauteur = hauteur_rebond * sin(PI * part)
		joueur.elan = -direction * (distance_rebond / duree)
		if part >= 1.0:
			_finir()


# Le bond se dirige vers l'ennemi visé, là où il est maintenant, et s'allonge s'il s'éloigne
# (jamais plus de « Distance Bond »).
func _suivre_la_cible(parcouru: float) -> void:
	if not is_instance_valid(visee) or not visee.peut_etre_touche():
		return
	var vers := _au_sol(visee.global_position - joueur.global_position)
	if vers.length() < 0.1:
		return
	tourner_vers(visee.global_position)
	direction = vers.normalized()
	distance = clampf(parcouru + vers.length() - distance_frappe * 0.6, 0.0, distance_bond)


func _toucher(ennemi: Ennemi) -> void:
	frapper_ennemi(ennemi, attaque, joueur.global_position)
	duree = duree_rebond / maxf(joueur.facteur_vitesse_attaque, 0.1)
	_changer_phase(Phase.REBOND)
	finir_la_frappe()


func _changer_phase(nouvelle: Phase) -> void:
	phase = nouvelle
	temps = 0.0


func _finir() -> void:
	phase = Phase.FINI
	hauteur = 0.0
	if is_instance_valid(joueur):
		joueur.elan = Vector3.ZERO


func terminer() -> void:
	if phase != Phase.ATTENTE and phase != Phase.FINI:
		_finir()


func hauteur_du_heros() -> float:
	return hauteur
