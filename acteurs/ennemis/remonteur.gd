# remonteur.gd
# Le REMONTEUR de l'Horlogerie (étape 463) : un petit mécanicien qui ne se bat pas. Il court
# derrière les automates dont le ressort est vide et les remonte avec sa grande clé.
# - Remonter prend « duree_remontage » secondes : un cercle s'allume sous lui et sous l'automate.
#   Un coup l'interrompt, et il doit attendre un peu avant de recommencer.
# - Sinon, il fuit le héros.
# - Quand il n'y a plus un seul automate dans la salle, il se décourage : il se traîne.
# À vaincre en premier : tant qu'il est là, les automates ne s'arrêtent presque jamais.
class_name Remonteur
extends Ennemi

const COULEUR_CERCLE := Color(1.0, 0.78, 0.3)
const ALLURE_DECOURAGE: float = 0.5
# Les animations de son modèle (étape 480) : un tour de sa grande clé, et quand il se décourage.
const ANIM_REMONTAGE: String = "Tourne_la_cle"
const ANIM_DECOURAGE: String = "Decourage"

## Il remonte un automate à moins de cette distance (m).
@export var portee_remontage: float = 1.8
@export var duree_remontage: float = 1.3
## Temps (s) avant de recommencer, après un remontage ou s'il a été interrompu.
@export var recharge_remontage: float = 1.2
## Il fuit le héros en dessous de cette distance (m).
@export var distance_de_fuite: float = 6.0

var temps_avant_remontage: float = 0.0
var temps_de_remontage: float = 0.0
## Le ressort qu'il est en train de remonter (null = il ne remonte personne).
var en_cours: Ressort = null
var cercles: Array[CercleCanalisation] = []
var decourage: bool = false


func _physics_process(delta: float) -> void:
	super(delta)
	temps_avant_remontage = maxf(temps_avant_remontage - delta, 0.0)
	# Étourdi, vaincu, ou l'automate a disparu : il lâche sa clé.
	if en_cours != null and (etat != Etat.POURSUITE or not _toujours_la(en_cours)):
		_arreter()


func _poursuivre(delta: float) -> Vector3:
	if en_cours != null:
		return _tourner_la_cle(delta)
	var a_remonter := _qui_remonter()
	if a_remonter != null and temps_avant_remontage <= 0.0:
		var place := a_remonter.ennemi.global_position
		if _distance_a_plat(place) <= portee_remontage:
			_commencer(a_remonter)
			return Vector3.ZERO
		_regarder_vers(place, delta)
		return direction_vers(place, delta) * vitesse
	if cible == null:
		return Vector3.ZERO
	_se_decourager(not _reste_t_il_un_automate())
	var allure := vitesse * ALLURE_DECOURAGE if decourage else vitesse
	if _distance_a_plat(cible.global_position) > distance_de_fuite:
		_tourner_vers_cible(delta)
		return Vector3.ZERO
	var fuite := _direction_de_fuite(cible.global_position)
	_regarder_vers(global_position + fuite, delta)
	return fuite * allure


# Il ne frappe jamais.
func _choisir_attaque(_distance: float) -> Attaque:
	return null


# Tout coup reçu l'interrompt.
func recevoir_coup(coup: Coup) -> void:
	if en_cours != null and etat != Etat.MORT:
		ChiffreDegats.afficher_texte(self, "Interrompu !", COULEUR_CERCLE)
		_arreter()
	super(coup)


func _commencer(ressort: Ressort) -> void:
	en_cours = ressort
	temps_de_remontage = 0.0
	cercles = [
		CercleCanalisation.poser(self, COULEUR_CERCLE, CercleCanalisation.DIAMETRE_CIBLE),
		CercleCanalisation.poser(ressort.ennemi, COULEUR_CERCLE,
			CercleCanalisation.DIAMETRE_CIBLE, self),
	]
	if modele_anime != null:
		modele_anime.jouer_en_boucle(ANIM_REMONTAGE, duree_remontage, duree_remontage)


# Plus personne à remonter : il se traîne, tête basse.
func _se_decourager(voulu: bool) -> void:
	if voulu == decourage:
		return
	decourage = voulu
	if modele_anime != null:
		modele_anime.changer_de_posture("", ANIM_DECOURAGE if voulu else "")


func _tourner_la_cle(delta: float) -> Vector3:
	_regarder_vers(en_cours.ennemi.global_position, delta)
	temps_de_remontage += delta
	if temps_de_remontage >= duree_remontage:
		en_cours.remonter()
		_arreter()
	return Vector3.ZERO


func _arreter() -> void:
	en_cours = null
	temps_avant_remontage = recharge_remontage
	if modele_anime != null and modele_anime.action == ANIM_REMONTAGE:
		modele_anime.arreter_action()
	for cercle: Variant in cercles:
		CercleCanalisation.enlever(cercle)
	cercles.clear()


# (Variant : l'automate a pu être vaincu et retiré du jeu entre-temps.)
func _toujours_la(ressort: Variant) -> bool:
	return is_instance_valid(ressort) and (ressort as Ressort).a_besoin_d_etre_remonte(1.0)


# L'automate au ressort vide le plus proche (sinon null).
func _qui_remonter() -> Ressort:
	var choisi: Ressort = null
	for noeud in get_tree().get_nodes_in_group(Ressort.GROUPE):
		var ressort := noeud as Ressort
		if ressort == null or not ressort.a_besoin_d_etre_remonte():
			continue
		if choisi == null or _distance_a_plat(ressort.ennemi.global_position) \
				< _distance_a_plat(choisi.ennemi.global_position):
			choisi = ressort
	return choisi


func _reste_t_il_un_automate() -> bool:
	for noeud in get_tree().get_nodes_in_group(Ressort.GROUPE):
		var ressort := noeud as Ressort
		if ressort.ennemi != null and ressort.ennemi.etat != Etat.MORT:
			return true
	return false


func _distance_a_plat(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()


func _regarder_vers(point: Vector3, delta: float) -> void:
	var vers := point - global_position
	if Vector2(vers.x, vers.z).length() < 0.05:
		return
	var angle := atan2(-vers.x, -vers.z)
	rotation.y = lerp_angle(rotation.y, angle, clampf(vitesse_rotation * delta, 0.0, 1.0))
