# shuriken_roue.gd
# La ROUE du Ten-Chi-Jin (étape 582, arme de jet) : un shuriken de deux mètres qui roule debout sur
# le sol vers un ennemi DEBOUT.
# - ROULE : il file tout droit (30 dégâts au premier ennemi, qu'il agrippe). Un mur l'arrête.
# - MONTE : il continue 2 m de plus en montant, l'ennemi accroché à lui (statut « En l'air »).
# - TOURNE : il reste en l'air 2 s, et l'entaille toutes les 0,5 s (10 dégâts, à ceux qu'il touche).
# Un boss (ou un ennemi qu'on ne peut pas soulever) n'est pas emporté : la roue reste contre lui.
class_name ShurikenRoue
extends Projectile

enum Etape { ROULE, MONTE, TOURNE }

## Le statut des ennemis emportés (donnees/statuts/en_l_air.tres).
@export var statut_en_l_air: Statut
## Sa taille (m), pour rouler sans glisser.
@export var rayon: float = 1.0
## Il emporte l'ennemi à tant de mètres de plus, en montant de tant, en ce temps (s).
@export var distance_apres: float = 2.0
@export var hauteur_montee: float = 1.7
@export var duree_montee: float = 0.35
## Puis il tourne ce temps-là (s), et entaille à cet intervalle (s).
@export var duree_tour: float = 2.0
@export var intervalle_tour: float = 0.5
@export var degats_tour: float = 10.0
## Tours par seconde en l'air.
@export var tours_en_l_air: float = 3.2
## Autour de lui (m), ceux qu'il entaille.
@export var portee_tour: float = 1.3

var etape: Etape = Etape.ROULE
var temps: float = 0.0
var entailles: int = 0
# L'ennemi agrippé, et s'il est emporté (faux : trop lourd, la roue reste contre lui).
var prise: Ennemi = null
var emporte: bool = false
var attaque_tour: Attaque = null

@onready var eclats: CPUParticles3D = get_node_or_null(^"Eclats") as CPUParticles3D


func _ready() -> void:
	super()
	add_to_group(&"pieges")


# Remplace celle du Projectile.
func _physics_process(delta: float) -> void:
	if a_touche:
		return
	_allumer_la_trainee()
	temps += delta
	match etape:
		Etape.ROULE:
			_rouler(delta)
		Etape.MONTE:
			_monter(delta)
		Etape.TOURNE:
			_tourner(delta)


func _grandeur() -> float:
	return scale.y


func _rouler(delta: float) -> void:
	var pas := attaque.vitesse_projectile * delta
	global_position += direction * pas + SolMouvant.vitesse_sous(global_position) * delta
	global_position.y = rayon * _grandeur()
	distance_parcourue += pas
	_faire_tourner(pas / (rayon * _grandeur()))
	if distance_parcourue >= attaque.portee_projectile:
		_finir()


# Sur son axe : la forme est debout, face au côté.
func _faire_tourner(angle: float) -> void:
	if forme != null:
		forme.rotate_object_local(Vector3.UP, angle)


func _quand_un_corps_entre(corps: Node3D) -> void:
	if etape != Etape.ROULE or a_touche or corps == source:
		return
	if _est_une_cible(corps):
		_agripper(corps)
	elif Projectile.est_un_obstacle(corps):
		super(corps)


func _agripper(corps: Node3D) -> void:
	attaque_tour = attaque.copier()
	attaque_tour.degats = degats_tour * attaque.degats / 30.0
	attaque_tour.recul = 0.0
	attaque_tour.projection = 0.0
	_toucher(corps, direction)
	prise = corps as Ennemi
	Ressenti.secouer(0.35)
	if prise == null or prise.etat == Ennemi.Etat.MORT:
		_finir()
		return
	var en_plus := duree_montee + duree_tour + 0.25 - statut_en_l_air.duree
	emporte = TechniqueEnLAir.soulever(prise, statut_en_l_air, en_plus, hauteur_montee)
	_changer_etape(Etape.MONTE)
	if trainee != null:
		trainee.emitting = false
	if eclats != null:
		eclats.emitting = true


# L'ennemi est poussé devant (un mur l'arrête), et monte ; la roue est accrochée à lui.
func _monter(delta: float) -> void:
	if not _tient_encore():
		_finir()
		return
	if emporte:
		prise.move_and_collide(direction * distance_apres / duree_montee * delta)
	_suivre_la_prise(delta)
	_faire_tourner(TAU * tours_en_l_air * delta)
	if temps >= duree_montee:
		_changer_etape(Etape.TOURNE)


func _tourner(delta: float) -> void:
	if not _tient_encore():
		_finir()
		return
	_suivre_la_prise(delta)
	_faire_tourner(TAU * tours_en_l_air * delta)
	if temps >= intervalle_tour * (entailles + 1):
		entailles += 1
		_entailler()
	if temps >= duree_tour:
		_finir()


func _tient_encore() -> bool:
	return is_instance_valid(prise) and prise.etat != Ennemi.Etat.MORT


func _suivre_la_prise(delta: float) -> void:
	var haut := maxf(ProjectionEnnemi.hauteur_de(prise) + 0.9, rayon * _grandeur())
	# (Contre un gros boss, il reste à sa surface.)
	var ecart := 0.35 if emporte else ChocsPhysiques.rayon(prise) + rayon * 0.5
	var place := prise.global_position - direction * ecart
	var voulue := Vector3(place.x, haut, place.z)
	global_position = global_position.lerp(voulue, 1.0 - exp(-22.0 * delta))


# Les effets (statuts, objets) ont été posés au premier contact : ensuite, seulement des dégâts.
func _entailler() -> void:
	var la_roue := attaque
	attaque = attaque_tour
	for noeud in _cibles_possibles():
		var cible := noeud as Node3D
		if cible == null or not _est_une_cible(cible) or not cible.has_method("recevoir_coup"):
			continue
		var vers := cible.global_position - global_position
		vers.y = 0.0
		if vers.length() > portee_tour * _grandeur() + Attaque.rayon_de(cible):
			continue
		var coup := _creer_coup(direction)
		coup.effets_deja_poses = true
		cible.call("recevoir_coup", coup)
	attaque = la_roue
	Ressenti.secouer(0.12)


func _changer_etape(nouvelle: Etape) -> void:
	etape = nouvelle
	temps = 0.0


# Il se défait dans un éclat de lumière.
func _finir() -> void:
	a_touche = true
	if eclats != null:
		eclats.emitting = false
	EffetPonctuel.creer(scene_impact, get_parent(), global_position, 1.2 * _grandeur())
	_disparaitre()
