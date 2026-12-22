# technique_prise.gd
# Prise de lutte (étape 421, 2e spéciale du Taijutsu) : le héros ATTRAPE l'ennemi le plus proche
# devant lui (il est tiré contre lui et ne peut plus agir), puis le LANCE sur un autre ennemi
# (le plus proche, de préférence devant ; sinon droit devant). À l'arrivée, le lancé et tous les
# ennemis autour prennent le coup de la spéciale et sont sonnés (ChuteLutte).
# Sur un boss (ou mini-boss) : pas de prise, mais un coup très fort (× « facteur_boss »). S'il est
# ÉTOURDI (étape 440) : ce coup très fort, ET la prise : il est lancé comme un autre.
# Personne à attraper : la spéciale est rendue tout de suite.
# Étape 431 : le lancer est un IPPON (animation de l'atelier 3D, si le modèle l'a) : pendant la
# saisie, l'ennemi est amené DERRIÈRE le héros (du côté opposé à l'arrivée), puis il le charge sur
# son dos, le fait passer par-dessus son épaule et le lâche devant lui ; il s'envole de là.
class_name TechniquePrise
extends TechniqueCoup

## Distance (m) entre le héros et l'ennemi chargé sur son dos (ippon).
const DISTANCE_DOS: float = 0.9
## Écart (m) vers la droite quand l'ennemi passe par-dessus l'épaule droite.
const ECART_EPAULE: float = 0.3
## Hauteur (m) de l'ennemi posé sur le dos, avant de passer par-dessus.
const HAUTEUR_DOS: float = 0.35
## Vitesse (m/s) au plus de l'ennemi déplacé pendant la prise et l'ippon.
const VITESSE_MAX: float = 20.0

## Où chercher l'ennemi à attraper : devant (m, cône en degrés), sinon tout autour (m).
@export var portee_prise: float = 2.6
@export var angle_prise: float = 120.0
@export var portee_autour: float = 2.0
## Le temps (s) où l'ennemi est tiré contre le héros avant d'être lancé.
@export var duree_prise: float = 0.25
## Où chercher l'ennemi sur qui le lancer (m) ; personne : lancé droit devant, à cette distance.
@export var portee_lancer: float = 8.0
@export var distance_sans_cible: float = 5.0
## Le choc à l'arrivée : rayon (m) et statut (Sonné).
@export var rayon_chute: float = 2.2
@export var statut_chute: Statut
## L'effet à l'arrivée (une scène EffetPonctuel), sa taille et sa couleur.
@export var scene_chute: PackedScene
@export var couleur: Color = Color(1.0, 0.75, 0.4)
## Contre un boss : dégâts de la spéciale × ce nombre.
@export var facteur_boss: float = 3.0
## Le statut qui retient l'ennemi attrapé (Projeté : il ne bouge plus).
@export var statut_prise: Statut
## Les animations (faites par l'atelier 3D) de la prise et du lancer (sans ippon).
@export var animation_lancer: String = "Taijutsu_Prise_Lancer"
## L'ippon (étape 431) : son animation, sa durée (s, ÷ la vitesse d'attaque), le moment où
## l'ennemi quitte le dos du héros et celui où il est lâché (parts de l'animation), et la
## hauteur (m) où il passe au-dessus du héros.
@export var animation_ippon: String = "Taijutsu_Ippon"
@export var duree_ippon: float = 0.75
@export var debut_portee: float = 0.17
@export var moment_lacher: float = 0.44
@export var hauteur_ippon: float = 1.7

var prise: Ennemi = null
var temps: float = 0.0
var duree: float = 0.25
# L'ippon : vrai si le modèle du héros a son animation.
var ippon: bool = false
# Sur qui lancer (choisi dès la saisie), et le sens du lancer s'il n'y a personne.
var cible_lancer: Ennemi = null
var sens_lancer: Vector3 = Vector3.FORWARD
# L'ennemi porté sur le dos pendant l'ippon, le temps passé et la durée de l'ippon.
var porte: Ennemi = null
var temps_ippon: float = 0.0
var duree_ippon_reelle: float = 0.75
# Le sens du lancer, fixé quand l'ippon commence.
var sens_ippon: Vector3 = Vector3.FORWARD
# La hauteur posée sur le dessin de l'ennemi porté (retirée ensuite).
var hauteur_posee: float = 0.0
# L'ennemi qui traverse le héros sans se cogner (pendant l'ippon).
var sans_collision: Ennemi = null


func frapper() -> void:
	var cible := ennemi_devant(portee_prise, angle_prise)
	if cible == null:
		cible = ennemi_le_plus_proche(joueur.global_position, portee_autour)
	if cible == null:
		# Rien à attraper : la spéciale n'est pas perdue.
		combat.recharge_speciale = 0.0
		ChiffreDegats.afficher_texte(joueur, "Personne à saisir", couleur)
		finir_la_frappe()
		return
	tourner_vers(cible.global_position)
	if not ProjectionEnnemi.peut_projeter(cible):
		# Un boss ne se soulève pas : un coup très fort à la place.
		frapper_ennemi(cible, attaque, joueur.global_position, attaque.degats * facteur_boss)
		_poser_effet(cible.global_position)
		finir_la_frappe()
		return
	if cible is Boss:
		# Un boss étourdi : le coup très fort d'abord, puis il est soulevé et lancé.
		frapper_ennemi(cible, attaque, joueur.global_position, attaque.degats * facteur_boss)
		if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
			finir_la_frappe()
			return
	prise = cible
	if statut_prise != null:
		prise.statuts.appliquer(statut_prise, null)
	temps = 0.0
	duree = duree_prise / maxf(joueur.facteur_vitesse_attaque, 0.1)
	var modele := joueur.modele_anime
	ippon = modele != null and modele.a_l_animation(animation_ippon)
	if ippon:
		# On choisit tout de suite sur qui lancer : l'ennemi est amené de l'autre côté du héros.
		cible_lancer = _ennemi_ou_lancer(prise)
		sens_lancer = _au_sol(joueur.global_position - prise.global_position)
		_traverser(prise, true)


func _physics_process(delta: float) -> void:
	if porte != null:
		_porter(delta)
		return
	if prise == null:
		return
	if not is_instance_valid(prise) or prise.etat == Ennemi.Etat.MORT:
		_traverser(null, false)
		prise = null
		finir_la_frappe()
		return
	temps += delta
	if ippon:
		# L'ennemi tourne autour du héros jusque DERRIÈRE lui (le héros le suit des yeux).
		var place := _vers_le_dos(delta)
		prise.recul = ((place - prise.global_position) / maxf(delta, 0.001)).limit_length(VITESSE_MAX)
		tourner_vers(prise.global_position)
	else:
		# L'ennemi est tiré contre le héros (juste devant lui).
		var devant := _au_sol(joueur.direction_regard()).normalized()
		var place := joueur.global_position + devant * 0.9
		var vers := _au_sol(place - prise.global_position)
		prise.recul = (vers / maxf(duree - temps, 0.05)).limit_length(14.0)
	if temps >= duree:
		_lancer()


# Pendant la saisie d'un ippon : le point où amener l'ennemi à cette image (il tourne autour du
# héros, pour arriver derrière lui, à DISTANCE_DOS m, à la fin de la saisie).
func _vers_le_dos(delta: float) -> Vector3:
	var ecart := _au_sol(prise.global_position - joueur.global_position)
	if ecart.length() < 0.05:
		ecart = -_sens_vers_l_arrivee() * 0.1
	var but := -_sens_vers_l_arrivee() * DISTANCE_DOS
	var part := clampf(delta / maxf(duree - temps, delta), 0.0, 1.0)
	var angle := ecart.signed_angle_to(but, Vector3.UP) * part
	var longueur := lerpf(ecart.length(), DISTANCE_DOS, part)
	return joueur.global_position + ecart.normalized().rotated(Vector3.UP, angle) * longueur


# Le sens (au sol) du héros vers l'endroit où l'ennemi va tomber.
func _sens_vers_l_arrivee() -> Vector3:
	if is_instance_valid(cible_lancer) and cible_lancer.etat != Ennemi.Etat.MORT:
		var vers := _au_sol(cible_lancer.global_position - joueur.global_position)
		if vers.length() > 0.3:
			return vers.normalized()
	if sens_lancer.length() < 0.01:
		return -_au_sol(joueur.direction_regard()).normalized()
	return sens_lancer.normalized()


func _lancer() -> void:
	var lance := prise
	prise = null
	lance.recul = Vector3.ZERO
	if ippon:
		_commencer_l_ippon(lance)
		return
	var depart := lance.global_position
	var arrivee := depart + _au_sol(joueur.direction_regard()).normalized() * distance_sans_cible
	var cible := _ennemi_ou_lancer(lance)
	if cible != null:
		arrivee = cible.global_position
	tourner_vers(arrivee)
	jouer_animation(animation_lancer, Attaque.Geste.LANCER, 0.35)
	var sens := _au_sol(arrivee - depart)
	var distance := maxf(sens.length(), 1.5)
	ProjectionEnnemi.projeter(lance, sens, distance, joueur, false, true)
	ChuteLutte.suivre(lance, self, distance)
	finir_la_frappe()


# L'ippon commence : le héros se tourne vers l'arrivée (l'ennemi est dans son dos ; au début de
# l'animation, son corps regarde encore l'ennemi), puis le charge et le fait passer par-dessus.
func _commencer_l_ippon(lance: Ennemi) -> void:
	porte = lance
	sens_ippon = _sens_vers_l_arrivee()
	tourner_vers(joueur.global_position + sens_ippon)
	temps_ippon = 0.0
	duree_ippon_reelle = duree_ippon / maxf(joueur.facteur_vitesse_attaque, 0.1)
	if statut_prise != null:
		porte.statuts.appliquer(statut_prise, null)
	jouer_animation(animation_ippon, Attaque.Geste.LANCER, duree_ippon_reelle)


# Pendant l'ippon : l'ennemi va du dos du héros (derrière) à devant lui, en passant au-dessus de
# son épaule droite ; il est lâché au « moment_lacher » de l'animation.
func _porter(delta: float) -> void:
	if not is_instance_valid(porte) or porte.etat == Ennemi.Etat.MORT:
		_poser_hauteur(0.0)
		_traverser(null, false)
		porte = null
		finir_la_frappe()
		return
	temps_ippon += delta
	var part := temps_ippon / maxf(duree_ippon_reelle, 0.01)
	var s := clampf((part - debut_portee) / maxf(moment_lacher - debut_portee, 0.01), 0.0, 1.0)
	var droite := sens_ippon.cross(Vector3.UP)
	var place := joueur.global_position - sens_ippon * DISTANCE_DOS * cos(PI * s) \
			+ droite * ECART_EPAULE * sin(PI * s)
	porte.recul = ((place - porte.global_position) / maxf(delta, 0.001)).limit_length(VITESSE_MAX)
	var sur_le_dos := HAUTEUR_DOS * minf(part / maxf(debut_portee, 0.01), 1.0) * (1.0 - s)
	_poser_hauteur(sur_le_dos + hauteur_ippon * sin(PI * s))
	if part >= moment_lacher:
		_lacher()


# L'ennemi quitte les mains du héros, devant lui : il s'envole vers l'arrivée.
func _lacher() -> void:
	var lance := porte
	porte = null
	_poser_hauteur(0.0)
	lance.recul = Vector3.ZERO
	_traverser(null, false)
	var depart := lance.global_position
	var arrivee := joueur.global_position + sens_ippon * distance_sans_cible
	if is_instance_valid(cible_lancer) and cible_lancer.etat != Ennemi.Etat.MORT:
		arrivee = cible_lancer.global_position
	var sens := _au_sol(arrivee - depart)
	if sens.length() < 0.1:
		sens = sens_ippon
	var distance := maxf(sens.length(), 1.5)
	ProjectionEnnemi.projeter(lance, sens, distance, joueur, false, true)
	ChuteLutte.suivre(lance, self, distance)
	finir_la_frappe()


# Le dessin de l'ennemi porté (son modèle 3D, sinon son corps) est levé de « valeur » m.
func _poser_hauteur(valeur: float) -> void:
	if not is_instance_valid(porte):
		hauteur_posee = 0.0
		return
	var dessin: Node3D = porte.modele_anime
	if dessin == null:
		dessin = porte.corps
	if dessin == null:
		return
	dessin.position.y += valeur - hauteur_posee
	hauteur_posee = valeur


# L'ennemi et le héros se traversent (oui) ou se cognent de nouveau (non) : pendant l'ippon,
# l'ennemi passe à travers le héros pour aller dans son dos, puis par-dessus.
func _traverser(ennemi: Ennemi, oui: bool) -> void:
	if is_instance_valid(sans_collision) and is_instance_valid(joueur):
		joueur.remove_collision_exception_with(sans_collision)
		sans_collision.remove_collision_exception_with(joueur)
	sans_collision = null
	if oui and is_instance_valid(ennemi) and is_instance_valid(joueur):
		joueur.add_collision_exception_with(ennemi)
		ennemi.add_collision_exception_with(joueur)
		sans_collision = ennemi


# Sur qui lancer l'ennemi attrapé : le plus proche devant le héros, sinon le plus proche autour.
func _ennemi_ou_lancer(lance: Ennemi) -> Ennemi:
	var cible := ennemi_devant(portee_lancer, 120.0, [lance])
	if cible == null:
		cible = ennemi_le_plus_proche(joueur.global_position, portee_lancer, [lance])
	return cible


func _poser_effet(lieu: Vector3) -> void:
	if scene_chute != null:
		EffetPonctuel.creer(scene_chute, lieu_des_effets(), lieu + Vector3.UP * 0.3, rayon_chute, couleur)


func terminer() -> void:
	# Coupé pendant la prise ou l'ippon (roulade...) : l'ennemi est relâché.
	if is_instance_valid(prise):
		prise.recul = Vector3.ZERO
	prise = null
	if is_instance_valid(porte):
		porte.recul = Vector3.ZERO
		_poser_hauteur(0.0)
	porte = null
	_traverser(null, false)
