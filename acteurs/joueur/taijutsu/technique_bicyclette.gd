# technique_bicyclette.gd
# Bicyclette (étape 554, Taijutsu, demande du 25/12/2026 : les coups de pied « en vélo » d'un jeu de
# combat célèbre) : le héros SAUTE sur l'ennemi visé (d'abord un ennemi déjà en l'air), couché dans
# le vide, et lui donne une série de coups de pied en pédalant. Il l'emporte avec lui, et le laisse
# EN L'AIR.
# 1. ELAN : il vole jusqu'à l'ennemi (5 m au plus). 2. PEDALE : les coups de pied, en avançant.
# 3. CHUTE : il retombe sur ses pieds. Personne devant : il pédale dans le vide, en avançant.
# Toute la série compte pour UN coup qui met en l'air : l'ennemi monte de 1 m (étape 559), et le
# héros pédale à sa hauteur (plus haut, si l'ennemi était déjà en l'air).
# Un boss debout prend les coups, mais il ne bouge pas.
# Les temps sont comptés à la vitesse d'attaque du héros.
class_name TechniqueBicyclette
extends TechniqueEpee

enum Phase { ATTENTE, ELAN, PEDALE, CHUTE, FINI }

const ANIMATION: String = "Taijutsu_Bicyclette"

## Où il cherche sa cible : jusqu'à tant (m), dans ce cône (degrés) devant lui.
@export var portee_elan: float = 5.0
@export var angle_visee: float = 140.0
@export var vitesse_elan: float = 17.0
## Un coup de pied touche jusqu'à cette distance (m, de centre à centre), dans ce cône.
@export var distance_frappe: float = 1.35
@export var angle_frappe: float = 150.0
@export var hauteur_vol: float = 0.95

@export_group("Les coups de pied")
@export var nombre_coups: int = 6
@export var intervalle: float = 0.09
## Il avance en pédalant (m/s) : avec sa cible, ou dans le vide.
@export var vitesse_pedale: float = 3.4
@export var vitesse_dans_le_vide: float = 6.0
@export var duree_chute: float = 0.18
## Penché en arrière (radians), les pieds en avant (sans l'animation de l'atelier 3D).
@export var penche_en_arriere: float = 1.2

@export_group("En l'air")
## Le statut posé (donnees/statuts/en_l_air.tres), et ses secondes en plus.
@export var statut: Statut
@export var duree_en_plus: float = 0.2
@export var scene_impact: PackedScene

var phase: Phase = Phase.ATTENTE
var temps: float = 0.0
var direction: Vector3 = Vector3.FORWARD
var cible: Ennemi = null
var emporte: bool = false
var coups_donnes: int = 0
# Ceux qu'il a déjà soulevés : les coups suivants les gardent à leur hauteur.
var souleves: Array[Ennemi] = []
var hauteur: float = 0.0
var hauteur_depart: float = 0.0
# Les coups du milieu : l'attaque sans ses éléments (seuls le 1er et le dernier les posent).
var attaque_legere: Attaque = null


func commencer() -> void:
	tour_en_boule = false
	jouer_animation("Taijutsu_Pied_Volant", Attaque.Geste.COUP_DE_PIED, 0.6)


func frapper() -> void:
	attaque_legere = attaque.copier()
	attaque_legere.elements = []
	attaque_legere.facteur_ressenti = 0.4
	cible = _ennemi_vise()
	if cible != null:
		tourner_vers(cible.global_position)
	direction = _au_sol(joueur.direction_regard()).normalized()
	joueur.peut_tourner = false
	_changer_phase(Phase.ELAN if cible != null else Phase.PEDALE)


# L'ennemi visé, devant lui : d'abord un ennemi déjà en l'air, sinon le plus proche.
func _ennemi_vise() -> Ennemi:
	var refuses: Array = []
	var proche: Ennemi = null
	for essai in 8:
		var trouve := ennemi_devant(portee_elan + distance_frappe, angle_visee, refuses)
		if trouve == null:
			break
		if trouve.statuts.a_le_statut(EnLAir.TAG) or ProjectionEnnemi.dans_les_airs(trouve):
			return trouve
		if proche == null:
			proche = trouve
		refuses.append(trouve)
	return proche


func _physics_process(delta: float) -> void:
	if phase == Phase.ATTENTE or phase == Phase.FINI or combat.technique != self:
		return
	if joueur.projection != null or joueur.est_mort or combat.etat != CombatJoueur.Etat.ACTIVE:
		_finir()
		return
	var rythme := combat.vitesse_du_coup()
	temps += delta * rythme
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		cible = null
	match phase:
		Phase.ELAN:
			_foncer(rythme)
		Phase.PEDALE:
			_pedaler(rythme)
		Phase.CHUTE:
			var part := clampf(temps / _duree_de_sa_chute(), 0.0, 1.0)
			hauteur = hauteur_depart * (1.0 - part * part)
			joueur.elan = Vector3.ZERO
			if part >= 1.0:
				_finir()
				finir_la_frappe()


# 1. Il vole vers sa cible (un ennemi projeté bouge encore : il le suit).
func _foncer(rythme: float) -> void:
	hauteur = hauteur_vol * smoothstep(0.0, 0.14, temps)
	var arrive := cible == null or temps > portee_elan / vitesse_elan + 0.1
	if cible != null:
		var vers := _au_sol(cible.global_position - joueur.global_position)
		if vers.length() > 0.1:
			direction = vers.normalized()
			tourner_vers(cible.global_position)
		arrive = arrive or vers.length() <= distance_frappe * 0.75 + Attaque.rayon_de(cible)
	joueur.elan = direction * vitesse_elan * rythme
	if arrive:
		_changer_phase(Phase.PEDALE)


# 2. Les coups de pied, l'un après l'autre.
func _pedaler(rythme: float) -> void:
	hauteur = move_toward(hauteur, maxf(hauteur_vol, ProjectionEnnemi.hauteur_de(cible)), 0.12)
	while coups_donnes < nombre_coups and temps >= coups_donnes * intervalle:
		_donner_un_coup(coups_donnes)
		coups_donnes += 1
	if emporte and is_instance_valid(cible):
		# Il l'emporte devant lui, à la même vitesse.
		cible.recul = direction * vitesse_pedale * rythme
	if cible == null:
		joueur.elan = direction * vitesse_dans_le_vide * rythme
	elif emporte:
		joueur.elan = direction * vitesse_pedale * rythme
	else:
		joueur.elan = Vector3.ZERO
	if temps >= nombre_coups * intervalle:
		_changer_phase(Phase.CHUTE)


func _donner_un_coup(rang: int) -> void:
	var dernier := rang == nombre_coups - 1
	var cosinus := cos(deg_to_rad(angle_frappe / 2.0))
	for ennemi in ennemis_autour(joueur.global_position, distance_frappe * combat._echelle_zone()):
		var vers := _au_sol(ennemi.global_position - joueur.global_position)
		if ennemi != cible and vers.length() > 0.5 and vers.normalized().dot(direction) < cosinus:
			continue
		if cible == null:
			cible = ennemi
		frapper_ennemi(ennemi, attaque if rang == 0 or dernier else attaque_legere,
			joueur.global_position)
		if not is_instance_valid(ennemi):
			continue
		var monte := 0.0 if ennemi in souleves else TechniqueEnLAir.HAUTEUR_PAR_COUP
		var en_l_air := TechniqueEnLAir.soulever(ennemi, statut, duree_en_plus, monte)
		if en_l_air and monte > 0.0:
			souleves.append(ennemi)
		if ennemi == cible:
			emporte = en_l_air
		if rang % 2 == 0 or dernier:
			var haut := 1.0 + ProjectionEnnemi.hauteur_de(ennemi)
			EffetPonctuel.creer(scene_impact, lieu_des_effets(),
				ennemi.global_position + Vector3.UP * haut, 1.3 if dernier else 0.7, couleur())
	tracer_devant()
	Ressenti.secouer(0.2 if dernier else 0.06)


# Plus il est haut, plus il met de temps à retomber (s).
func _duree_de_sa_chute() -> float:
	return clampf(duree_chute * sqrt(hauteur_depart / maxf(hauteur_vol, 0.1)), 0.05, 0.3)


func _changer_phase(nouvelle: Phase) -> void:
	phase = nouvelle
	temps = 0.0
	hauteur_depart = hauteur
	if nouvelle == Phase.PEDALE:
		_animer_les_jambes()


# Il pédale : l'animation de l'atelier 3D, sinon celle de sa course, couché en arrière.
func _animer_les_jambes() -> void:
	var modele := joueur.modele_anime
	if modele == null:
		return
	var nom := ANIMATION if modele.a_l_animation(ANIMATION) else modele.description.anim_course
	var rythme := combat.vitesse_du_coup()
	var un_tour := intervalle * 2.0 / rythme
	var duree := (nombre_coups * intervalle + duree_chute) / rythme
	modele.jouer_en_boucle(nom, un_tour, duree)
	if nom == ANIMATION:
		# Le pied droit est tendu au quart du tour : c'est là que tombe le 1er coup de pied.
		modele.lecteur.seek(modele.lecteur.current_animation_length * 0.25, true)
	Reseau.partager_geste(nom, un_tour, duree)


func _finir() -> void:
	phase = Phase.FINI
	hauteur = 0.0
	if not is_instance_valid(joueur):
		return
	joueur.elan = Vector3.ZERO
	joueur.peut_tourner = true
	if emporte and is_instance_valid(cible):
		cible.recul = Vector3.ZERO
	emporte = false
	if joueur.modele_anime != null:
		joueur.modele_anime.arreter_action()


func terminer() -> void:
	if phase != Phase.ATTENTE and phase != Phase.FINI:
		_finir()


func hauteur_du_heros() -> float:
	return hauteur


# Couché en arrière pendant qu'il pédale ; il se redresse en retombant.
func tour_du_heros() -> float:
	if joueur.modele_anime == null or joueur.modele_anime.a_l_animation(ANIMATION):
		return 0.0
	match phase:
		Phase.PEDALE:
			return -penche_en_arriere * smoothstep(0.0, 0.08, temps)
		Phase.CHUTE:
			return -penche_en_arriere * (1.0 - smoothstep(0.0, _duree_de_sa_chute(), temps))
	return 0.0
