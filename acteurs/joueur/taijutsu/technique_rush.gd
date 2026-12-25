# technique_rush.gd
# RUSH (étape 565, demande du 25/12/2026, Taijutsu) : le héros COURT à toute vitesse sur un ennemi,
# puis enchaîne un grand coup de pied circulaire retourné (« spinning hook kick ») qui le fait
# TOMBER À TERRE (40 dégâts ; 70 avant l'étape 569). Tout ce qui est devant lui, à portée de
# jambe, est touché aussi.
# - Sa cible : d'abord un ennemi qu'il vient de PROJETER (« Memoire » s), même s'il vole encore ou
#   s'il est passé derrière lui ; sinon le plus proche devant lui ; sinon le plus proche.
# - Il le suit pendant la course, contourne les piliers et passe à travers les autres ennemis.
# - Un ennemi rattrapé en plein vol est rabattu au sol. Un boss debout prend seulement les dégâts.
# - Personne : une courte course, et le coup de pied part dans le vide.
# Il n'est pas invulnérable. Animations de l'atelier 3D (étape 567) : « Taijutsu_Rush_Course » (la
# flèche) et « Taijutsu_Rush_Coup » (la faux, qui fait elle-même le tour) ; un modèle qui ne les a
# pas court normalement, puis donne un coup de pied en tournant sur lui-même.
# La Charge du tigre (TechniqueTigre, étape 572) court pareil, mais finit en glissant.
class_name TechniqueRush
extends TechniqueEpee

enum Phase { ATTENTE, COURSE, ELAN, FINI }

const ANIMATION_COURSE: String = "Taijutsu_Rush_Course"
# Le chemin vers la cible est recalculé tous les tant de secondes.
const PAS_DU_CHEMIN: float = 0.1

@export_group("Course")
## Vitesse (m/s) et longueur (m, au plus) de la course.
@export var vitesse_course: float = 17.0
@export var distance_max: float = 13.0
## Il cherche d'abord un ennemi projeté depuis moins de ce temps (s).
@export var memoire: float = 2.5
## Sinon, le plus proche à moins de tant de m, dans ce cône devant lui (degrés).
@export var portee_visee: float = 10.0
@export var angle_visee: float = 120.0
## Sans personne à frapper, il court sur cette distance (m).
@export var course_sans_cible: float = 3.5
## Un pas de course dure ce temps (s) ; une silhouette derrière lui tous les tant de secondes.
@export var duree_du_pas: float = 0.34
@export var intervalle_silhouettes: float = 0.05
@export var couleur_silhouettes: Color = Color(1.0, 0.72, 0.35, 0.42)

@export_group("Coup de pied")
## Il lance sa jambe ce temps (s) avant de toucher, encore sur sa lancée.
@export var duree_elan: float = 0.16
## Il commence à cette distance (m) de sa cible (0 : la distance qu'il court pendant ce temps).
@export var longueur_elan: float = 0.0
## 1 = il garde la même vitesse jusqu'au coup ; 2 = il arrive vite et freine.
@export var freinage: float = 1.0
## L'animation du coup pour un modèle qui n'a pas celle de l'atelier 3D.
@export var coup_de_secours: String = "Taijutsu_Pied"
## Il s'arrête à cette distance (m) du bord de sa cible.
@export var distance_devant: float = 0.75
## Ce que sa jambe balaie devant lui : rayon (m) et ouverture (degrés).
@export var rayon_coup: float = 2.0
@export var angle_coup: float = 200.0
## Les ennemis touchés restent à terre tant de secondes.
@export var duree_a_terre: float = 1.2
## Il saute un peu en donnant le coup (m), plus haut si sa cible est en l'air.
@export var hauteur_saut: float = 0.35
@export var hauteur_max: float = 1.6
## L'effet sur chaque ennemi touché (une scène EffetPonctuel), sa taille (m) et la secousse.
@export var scene_impact: PackedScene
@export var taille_impact: float = 1.5
@export var secousse: float = 0.24

var phase: Phase = Phase.ATTENTE
var cible: Ennemi = null
var direction: Vector3 = Vector3.FORWARD
# Le temps (s) passé dans la phase en cours, et les mètres déjà courus.
var temps: float = 0.0
var parcouru: float = 0.0
var hauteur: float = 0.0
var hauteur_visee: float = 0.0
var vrille: float = 0.0
var chemin := PackedVector3Array()
var avant_chemin: float = 0.0
var avant_silhouette: float = 0.0
# Ce que la technique change, à rendre à la fin.
var traverses: Array[PhysicsBody3D] = []


func commencer() -> void:
	tour_en_boule = false
	cible = _choisir_la_cible()
	if cible != null:
		tourner_vers(cible.global_position)
	direction = _au_sol(joueur.direction_regard()).normalized()
	joueur.peut_tourner = false
	joueur.facteur_vitesse = 0.0
	_animer_la_course()


# D'abord celui qu'il vient de projeter, où qu'il soit autour de lui.
func _choisir_la_cible() -> Ennemi:
	var projete := ProjectionEnnemi.dernier_projete(joueur, memoire)
	if projete != null and _distance_de(projete) <= distance_max:
		return projete
	var devant := ennemi_devant(portee_visee, angle_visee)
	if devant != null:
		return devant
	return ennemi_le_plus_proche(joueur.global_position, portee_visee * 0.6)


# Il démarre d'un coup, dans la poussière.
func frapper() -> void:
	_traverser_les_ennemis()
	_changer_phase(Phase.COURSE)
	EffetPonctuel.creer(ChuteProjetee.SCENE_IMPACT, lieu_des_effets(),
		_au_ras_du_sol(joueur.global_position), 0.5, ImpactChute.couleur_du_sol(joueur))


func _physics_process(delta: float) -> void:
	if phase == Phase.ATTENTE or combat == null or combat.technique != self:
		return
	if phase == Phase.FINI:
		# Il retombe sur ses pieds.
		hauteur = move_toward(hauteur, 0.0, delta * 7.0)
		return
	if joueur.projection != null or joueur.est_mort or combat.etat != CombatJoueur.Etat.ACTIVE:
		_arreter()
		return
	temps += delta
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		cible = ennemi_devant(portee_visee, angle_visee)
	if phase == Phase.COURSE:
		_courir(delta)
	else:
		_lancer_la_jambe(delta)


func _courir(delta: float) -> void:
	# (Plus le héros attaque vite, plus il court vite : la course tient dans la durée du coup.)
	var vitesse := vitesse_course * combat.vitesse_du_coup()
	var reste := course_sans_cible - parcouru
	if cible != null:
		direction = _direction_de_la_course(delta)
		reste = _reste_a_courir()
	tourner_vers(joueur.global_position + direction)
	joueur.elan = direction * vitesse
	parcouru += vitesse * delta
	_laisser_une_silhouette(delta)
	var elan := longueur_elan if longueur_elan > 0.0 else vitesse_course * duree_elan
	if reste <= elan or parcouru >= distance_max:
		_changer_phase(Phase.ELAN)
		_animer_le_coup()


# Encore sur sa lancée, il pivote et sa jambe part : il arrive devant sa cible quand elle touche.
func _lancer_la_jambe(delta: float) -> void:
	var duree := duree_elan / combat.vitesse_du_coup()
	var part := clampf(temps / duree, 0.0, 1.0)
	# (Dans le sens des aiguilles d'une montre, vu de dessus : c'est sa jambe droite qui frappe.)
	vrille = -TAU * smoothstep(0.0, 1.0, part)
	var reste := maxf(course_sans_cible - parcouru, 0.0)
	if cible != null:
		reste = _reste_a_courir()
		direction = _direction_de_la_course(delta)
		tourner_vers(cible.global_position)
		hauteur_visee = maxf(ProjectionEnnemi.hauteur_de(cible) * 0.75, hauteur_saut)
	else:
		hauteur_visee = hauteur_saut
	hauteur = minf(hauteur_visee, hauteur_max) * sin(PI / 2.0 * part)
	var vitesse := minf(reste * freinage / maxf(duree - temps, delta), reste / delta)
	vitesse = minf(vitesse, vitesse_course * combat.vitesse_du_coup() * 1.3)
	joueur.elan = direction * vitesse
	parcouru += vitesse * delta
	if part >= 1.0:
		_donner_le_coup()


func _donner_le_coup() -> void:
	_changer_phase(Phase.FINI)
	joueur.elan = Vector3.ZERO
	joueur.facteur_vitesse = CombatJoueur.DEPLACEMENT_EN_ATTAQUE
	vrille = 0.0
	hauteur_trace = 1.0 + hauteur
	tracer_devant()
	var touches := _ennemis_balayes()
	for ennemi in touches:
		var sens := _au_sol(ennemi.global_position - joueur.global_position)
		var lieu := ennemi.global_position \
			+ Vector3.UP * (0.9 + ProjectionEnnemi.hauteur_de(ennemi))
		frapper_ennemi(ennemi, attaque, joueur.global_position)
		EffetPonctuel.creer(scene_impact, lieu_des_effets(), lieu, taille_impact, couleur())
		_mettre_a_terre(ennemi, sens)
	if not touches.is_empty():
		Ressenti.secouer(secousse)
	finir_la_frappe()


# Tous ceux qui sont devant lui à portée de jambe, et sa cible (même si elle déborde un peu).
func _ennemis_balayes() -> Array[Ennemi]:
	var liste: Array[Ennemi] = []
	var rayon := rayon_coup * combat._echelle_zone()
	var cosinus := cos(deg_to_rad(angle_coup / 2.0))
	for ennemi in ennemis_autour(joueur.global_position, rayon + 0.8):
		var vers := _au_sol(ennemi.global_position - joueur.global_position)
		var proche := vers.length() <= rayon + Attaque.rayon_de(ennemi)
		if ennemi == cible or (proche and (vers.length() < 0.6
				or vers.normalized().dot(direction) >= cosinus)):
			liste.append(ennemi)
	return liste


# (Un boss, seulement s'il est étourdi : voir ProjectionEnnemi.peut_tomber.)
func _mettre_a_terre(ennemi: Ennemi, sens: Vector3) -> void:
	if not ProjectionEnnemi.peut_tomber(ennemi):
		return
	if ProjectionEnnemi.dans_les_airs(ennemi):
		# Rattrapé en plein vol : rabattu au sol.
		ennemi.statuts.retirer(EnLAir.TAG)
		ProjectionEnnemi.plaquer(ennemi)
	else:
		ProjectionEnnemi.faire_tomber(ennemi, sens)
	ProjectionEnnemi.tenir_a_terre(ennemi, duree_a_terre)


# La trace de sa jambe : à plat, de sa gauche vers sa droite.
func _haut_de_la_trace(devant: Vector3) -> Vector3:
	return devant.cross(Vector3.UP)


# --- La course ----------------------------------------------------------------------------------

func _distance_de(ennemi: Ennemi) -> float:
	return _au_sol(ennemi.global_position - joueur.global_position).length()


func _reste_a_courir() -> float:
	return maxf(_distance_de(cible) - ChocsPhysiques.rayon(cible) - distance_devant, 0.0)


# Vers sa cible, en contournant les murs et les piliers (carte de navigation de la salle).
func _direction_de_la_course(delta: float) -> Vector3:
	avant_chemin -= delta
	if avant_chemin <= 0.0:
		avant_chemin = PAS_DU_CHEMIN
		var carte := get_world_3d().navigation_map
		chemin = NavigationServer3D.map_get_path(
			carte, joueur.global_position, cible.global_position, true)
	# Les coins déjà passés ne comptent plus ; au dernier, il va droit sur elle.
	while chemin.size() > 2 \
			and _au_sol(chemin[1] - joueur.global_position).length() < 0.4:
		chemin.remove_at(1)
	var but := chemin[1] if chemin.size() > 2 else cible.global_position
	var vers := _au_sol(but - joueur.global_position)
	return vers.normalized() if vers.length() > 0.05 else direction


# Le héros et les ennemis se traversent pendant la course (dans les deux sens).
func _traverser_les_ennemis() -> void:
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var corps := noeud as PhysicsBody3D
		if corps != null:
			joueur.add_collision_exception_with(corps)
			corps.add_collision_exception_with(joueur)
			traverses.append(corps)


func _laisser_une_silhouette(delta: float) -> void:
	avant_silhouette -= delta
	if avant_silhouette <= 0.0:
		avant_silhouette = intervalle_silhouettes
		SilhouetteRemanente.laisser(joueur.modele_anime, couleur_silhouettes, 0.28)


static func _au_ras_du_sol(point: Vector3) -> Vector3:
	return Vector3(point.x, 0.0, point.z)


# --- Les animations -----------------------------------------------------------------------------

func _animer_la_course() -> void:
	var modele := joueur.modele_anime
	if modele == null:
		return
	var nom := ANIMATION_COURSE
	if not modele.a_l_animation(nom):
		nom = modele.description.anim_course
	var tour := duree_du_pas / combat.vitesse_du_coup()
	var duree := attaque.duree_preparation + attaque.duree_active
	modele.jouer_en_boucle(nom, tour, duree)
	Reseau.partager_geste(nom, tour, duree)


# Sa jambe touche « Duree Elan » secondes après le début de l'animation.
func _animer_le_coup() -> void:
	var modele := joueur.modele_anime
	if modele == null:
		return
	var nom := attaque.animation
	if not modele.a_l_animation(nom):
		nom = coup_de_secours
	var fiche := modele.description
	var part := float(fiche.moments_du_coup.get(nom, fiche.moment_du_coup))
	var duree := duree_elan / combat.vitesse_du_coup() / part
	modele.jouer_action(nom, duree)
	Reseau.partager_geste(nom, 0.0, duree)


# (Sans l'animation de l'atelier : penché en avant en courant, puis un tour sur lui-même.)
func tour_du_heros() -> float:
	return 0.3 if phase == Phase.COURSE else 0.0


func vrille_du_heros() -> float:
	return vrille


func hauteur_du_heros() -> float:
	return hauteur


# --- La fin -------------------------------------------------------------------------------------

func _changer_phase(nouvelle: Phase) -> void:
	phase = nouvelle
	temps = 0.0


func _arreter() -> void:
	if phase == Phase.COURSE and joueur.modele_anime != null:
		joueur.modele_anime.arreter_action()
	_changer_phase(Phase.FINI)
	vrille = 0.0
	joueur.elan = Vector3.ZERO
	joueur.facteur_vitesse = CombatJoueur.DEPLACEMENT_EN_ATTAQUE


func terminer() -> void:
	if not is_instance_valid(joueur):
		return
	if phase != Phase.FINI:
		_arreter()
	hauteur = 0.0
	for corps in traverses:
		# (Un ennemi vaincu a peut-être déjà disparu.)
		if is_instance_valid(corps):
			joueur.remove_collision_exception_with(corps)
			corps.remove_collision_exception_with(joueur)
	traverses.clear()
