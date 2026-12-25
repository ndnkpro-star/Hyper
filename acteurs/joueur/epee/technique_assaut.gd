# technique_assaut.gd
# Assaut aérien (étape 520, épée) : le héros fonce de 2,5 m, donne deux coups de pied qui soulèvent
# les ennemis devant lui (statut « En l'air », 1 m pour les deux), puis un grand coup d'épée qui les
# PROJETTE.
# Tout se passe pendant la phase active du coup, d'après son temps (il suit donc la vitesse
# d'attaque) : les moments ci-dessous sont en secondes.
class_name TechniqueAssaut
extends TechniqueEpee

## La ruée : longueur (m), durée (s), et distance (m) où il s'arrête devant l'ennemi visé.
@export var distance_ruee: float = 2.5
@export var duree_ruee: float = 0.16
@export var distance_frappe: float = 1.0
@export var angle_visee: float = 120.0
## Les moments des deux coups de pied et du coup d'épée.
@export var moments: PackedFloat32Array = [0.17, 0.33, 0.56]
## Les coups touchent les ennemis à cette distance (m), dans ce cône (degrés).
@export var portee_coups: float = 1.9
@export var angle_coups: float = 140.0
## Le coup de pied (dégâts...), et le statut qui soulève l'ennemi.
@export var attaque_pied: Attaque
@export var statut_souleve: Statut
@export var hauteur_saut: float = 0.55
@export var scene_impact: PackedScene
## La trace bleue de chaque coup de pied (étape 560), sa taille (m), et la grosseur de son éclat.
@export var scene_trace_pied: PackedScene
@export var taille_trace_pied: float = 1.5
@export var taille_impact: float = 0.5

var direction: Vector3 = Vector3.FORWARD
var distance: float = 0.0
var coups_donnes: int = 0
var souleves: Array[Ennemi] = []
var hauteur: float = 0.0


func frapper() -> void:
	distance = distance_ruee
	var cible := ennemi_devant(distance_ruee + portee_coups, angle_visee)
	if cible != null:
		tourner_vers(cible.global_position)
		var vers := _au_sol(cible.global_position - joueur.global_position)
		distance = clampf(
			vers.length() - distance_frappe - Attaque.rayon_de(cible), 0.0, distance_ruee)
	direction = _au_sol(joueur.direction_regard()).normalized()


func _physics_process(_delta: float) -> void:
	if combat.technique != self or combat.etat != CombatJoueur.Etat.ACTIVE:
		return
	if joueur.projection != null or joueur.est_mort:
		return
	var temps := combat.temps_dans_etat
	if temps < duree_ruee:
		joueur.elan = direction * (distance / duree_ruee * combat.vitesse_du_coup())
	else:
		joueur.elan = Vector3.ZERO
	# Il saute pendant ses coups de pied, et retombe avec l'épée.
	var part := inverse_lerp(moments[0] - 0.08, moments[2], temps)
	hauteur = hauteur_saut * sin(PI * clampf(part, 0.0, 1.0))
	while coups_donnes < moments.size() and temps >= moments[coups_donnes]:
		_donner_un_coup(coups_donnes)
		coups_donnes += 1


func _donner_un_coup(rang: int) -> void:
	var epee := rang == moments.size() - 1
	if epee:
		animer_sans_l_atelier("1H_Melee_Attack_Slice_Horizontal", Attaque.Geste.BALAYAGE, 0.4)
		tracer_devant()
		Ressenti.secouer(0.12)
	else:
		var nom := "Taijutsu_Pied" if rang == 0 else "Taijutsu_Uppercut"
		animer_sans_l_atelier(nom, Attaque.Geste.COUP_DE_PIED, 0.22)
		_tracer_le_pied()
	var cosinus := cos(deg_to_rad(angle_coups / 2.0))
	for ennemi in ennemis_autour(joueur.global_position, portee_coups * combat._echelle_zone()):
		var vers := _au_sol(ennemi.global_position - joueur.global_position)
		if vers.length() > 0.5 and vers.normalized().dot(direction) < cosinus:
			continue
		_frapper(ennemi, epee)


# Un croissant de bas en haut, devant lui : le chemin du pied.
func _tracer_le_pied() -> void:
	var haut := _haut_de_la_trace(direction)
	var base := Basis(direction, haut, direction.cross(haut))
	var centre := joueur.global_position + Vector3.UP * (0.7 + hauteur)
	TraceLame.poser(scene_trace_pied, lieu_des_effets(), centre, base,
		taille_trace_pied * combat._echelle_zone(), couleur())


func _frapper(ennemi: Ennemi, epee: bool) -> void:
	var lieu := ennemi.global_position + Vector3.UP * (0.9 + ProjectionEnnemi.hauteur_de(ennemi))
	frapper_ennemi(ennemi, attaque if epee else attaque_pied, joueur.global_position)
	if scene_impact != null and not epee:
		EffetPonctuel.creer(scene_impact, lieu_des_effets(), lieu, taille_impact, couleur())
	if not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		return
	# (Le coup d'épée le projette : il s'envole de la hauteur où il est.)
	if not epee:
		var monte := 0.0 if ennemi in souleves else TechniqueEnLAir.HAUTEUR_PAR_COUP
		if TechniqueEnLAir.soulever(ennemi, statut_souleve, 0.0, monte) and monte > 0.0:
			souleves.append(ennemi)


func terminer() -> void:
	hauteur = 0.0
	if is_instance_valid(joueur):
		joueur.elan = Vector3.ZERO


func hauteur_du_heros() -> float:
	return hauteur
