# ressort.gd
# Le RESSORT d'un automate de l'Horlogerie (étape 462, idée gardée par la personne : « être
# remonté »). C'est la clé plantée dans son dos : un nœud à poser dans la scène de l'ennemi, sous
# « Corps ». La clé elle-même est l'objet « cle » de son modèle 3D (étape 480) : c'est ici qu'on la
# fait tourner. Les animations « Vide », « Marche_vide », « Remonte » et « Bloque » du modèle, s'il
# les a, sont jouées aussi d'ici.
# - Remonté : la clé tourne (de moins en moins vite), et l'automate agit. Son ressort se vide avec
#   le temps, et un peu plus à chaque attaque.
# - Vide : la clé s'arrête, de la vapeur s'échappe, l'automate s'affaisse. C'est le
#   moment de le frapper. Il se remonte tout seul au bout de « duree_vide » secondes, ou d'un
#   coup si un Remonteur l'atteint.
# Chaque automate réagit à sa façon au ressort vide, avec les réglages ci-dessous :
# - Soldat à clé : très rapide, puis il s'arrête net et reçoit le double de dégâts ;
# - Garde de cuivre : intouchable tant qu'il est remonté (« bloque_les_coups ») ;
# - Planétaire : seulement affaibli (il se traîne, ne tire plus, et n'a plus de bouclier).
class_name Ressort
extends Node3D

## Tous les ressorts : le Remonteur y cherche qui remonter.
const GROUPE: StringName = &"ressorts"
const COULEUR_VIDE := Color(0.55, 0.56, 0.66)
const COULEUR_TEXTE := Color(1.0, 0.86, 0.45)
const COULEUR_ACIER := Color(0.85, 0.88, 0.95)
const SCENE_VAPEUR := preload("res://acteurs/effets/sorts/fumee_substitution.tscn")
# Tours de clé par seconde quand le ressort est plein.
const TOURS_PAR_SECONDE: float = 1.6
const INTERVALLE_VAPEUR: float = 1.1
const INTERVALLE_BLOQUE: float = 0.35
const PART_RECUL_BLOQUE: float = 0.2

## Temps (s) avant que le ressort ne soit vide.
@export var duree: float = 6.0
## Temps (s) qu'il reste vide avant de se remonter tout seul.
@export var duree_vide: float = 4.0
## Chaque attaque use le ressort de ce temps (s).
@export var usure_attaque: float = 0.5
## Remonté, il va de moins en moins vite : sa vitesse quand le ressort est presque vide (× ...).
@export var allure_en_fin_de_ressort: float = 0.6
## Ressort vide : sa vitesse (0 = il s'arrête) et les dégâts qu'il reçoit (× ce nombre).
@export var allure_vide: float = 0.0
@export var degats_recus_vide: float = 2.0
## Le mot écrit au-dessus de lui quand son ressort est vide.
@export var texte_vide: String = "À l'arrêt !"
@export_group("Protégé tant qu'il est remonté")
## Vrai : les coups ne lui font rien tant que son ressort n'est pas vide (« Bloqué »)...
@export var bloque_les_coups: bool = false
## ... mais chaque coup bloqué use son ressort de ce temps (s) ; une attaque chargée ou spéciale,
## de « usure_gros_coup ».
@export var usure_coup_bloque: float = 0.35
@export var usure_gros_coup: float = 2.0
@export_group("")

var ennemi: Ennemi = null
## Ce qu'il reste dans le ressort (s) ; 0 = vide.
var reste: float = 0.0
var temps_vide: float = 0.0
var temps_avant_vapeur: float = 0.0
var temps_avant_bloque: float = 0.0
var couleur_normale: Color = Color.WHITE
var cle: Node3D = null


func _ready() -> void:
	ennemi = get_parent().get_parent() as Ennemi
	reste = duree
	add_to_group(GROUPE)
	if ennemi == null:
		return
	couleur_normale = ennemi.couleur


# La clé de son modèle, cherchée la première fois qu'il faut la faire tourner (le modèle est créé
# après ce nœud). Sans modèle, ce nœud lui-même marque sa place, pour la vapeur.
func _trouver_la_cle() -> void:
	if ennemi.modele_anime != null:
		cle = ennemi.modele_anime.find_child("cle", true, false) as Node3D
	if cle == null:
		cle = self


func est_vide() -> bool:
	return reste <= 0.0


## La part du ressort encore remontée (0 à 1).
func part() -> float:
	return clampf(reste / maxf(duree, 0.01), 0.0, 1.0)


## Sa vitesse du moment (× sa vitesse normale).
func allure() -> float:
	if est_vide():
		return allure_vide
	return lerpf(allure_en_fin_de_ressort, 1.0, sqrt(part()))


func facteur_degats() -> float:
	return degats_recus_vide if est_vide() else 1.0


## Peut-on le remonter ? (Vivant, arrivé, et son ressort est vide ou presque.)
func a_besoin_d_etre_remonte(part_minimum: float = 0.0) -> bool:
	if ennemi == null or ennemi.etat == Ennemi.Etat.MORT or ennemi.temps_apparition > 0.0:
		return false
	return est_vide() or part() < part_minimum


## Le ressort s'use de ce temps (s), en plus du temps qui passe.
func user(secondes: float) -> void:
	if not est_vide():
		# (Jamais tout à fait vide ici : il ne se vide qu'entre deux attaques, dans _physics_process.)
		reste = maxf(reste - secondes, 0.001)


## Remonté à fond (par un Remonteur, ou tout seul).
func remonter() -> void:
	if ennemi == null or ennemi.etat == Ennemi.Etat.MORT:
		return
	var etait_vide := est_vide()
	reste = duree
	temps_vide = 0.0
	ennemi.couleur = couleur_normale
	if etait_vide:
		ChiffreDegats.afficher_texte(ennemi, "Remonté !", COULEUR_TEXTE)
		if ennemi.modele_anime != null:
			ennemi.modele_anime.changer_de_posture()
			ennemi.modele_anime.jouer_action("Remonte")


## Un coup sur un automate protégé. Vrai = il est bloqué (l'ennemi ne doit pas le recevoir).
func bloque(coup: Coup) -> bool:
	if not bloque_les_coups or est_vide() or ennemi.temps_apparition > 0.0:
		return false
	if coup.brise_tout:
		# La Flèche du cataclysme passe à travers, et son ressort lâche.
		user(duree)
		return false
	var gros := coup.est_fort()
	user(usure_gros_coup if gros else usure_coup_bloque)
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	ennemi.recul = sens * coup.recul * PART_RECUL_BLOQUE * (1.0 - ennemi.resistance_recul)
	if temps_avant_bloque <= 0.0:
		temps_avant_bloque = INTERVALLE_BLOQUE
		ChiffreDegats.afficher_bloque(ennemi, COULEUR_ACIER)
		if ennemi.modele_anime != null:
			# (Sans couper une attaque déjà partie.)
			ennemi.modele_anime.jouer_action("Bloque", -1.0, false)
	return true


func _physics_process(delta: float) -> void:
	if ennemi == null or ennemi.etat == Ennemi.Etat.MORT:
		return
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	_animer(delta)
	# (Coop : sur un téléphone, c'est le serveur qui dit si le ressort est vide, voir recevoir.)
	if ennemi.temps_apparition > 0.0 or ennemi.miroir:
		return
	if est_vide():
		temps_vide += delta
		if temps_vide >= duree_vide:
			remonter()
		return
	# Étourdi, il ne bouge pas : son ressort ne s'use pas.
	if ennemi.etat == Ennemi.Etat.ETOURDI:
		return
	reste = maxf(reste - delta, 0.001)
	var en_attaque := ennemi.etat == Ennemi.Etat.PREPARATION or ennemi.etat == Ennemi.Etat.ACTIVE
	if reste <= 0.001 and not en_attaque:
		_se_vider()


func _se_vider() -> void:
	reste = 0.0
	temps_vide = 0.0
	temps_avant_vapeur = 0.0
	ennemi.couleur = couleur_normale * COULEUR_VIDE
	ChiffreDegats.afficher_texte(ennemi, texte_vide, COULEUR_TEXTE)
	if ennemi.modele_anime != null:
		ennemi.modele_anime.changer_de_posture("Vide", "Marche_vide")


## Coop : l'état du ressort reçu du serveur (voir Ennemi.etat_special).
func recevoir(vide: bool) -> void:
	if vide and not est_vide():
		_se_vider()
	elif not vide and est_vide():
		remonter()


# La clé tourne, la vapeur s'échappe : on voit de loin où en est le ressort.
func _animer(delta: float) -> void:
	if cle == null:
		_trouver_la_cle()
	if not est_vide():
		cle.rotation.z -= TAU * TOURS_PAR_SECONDE * (0.25 + 0.75 * part()) * delta
		return
	temps_avant_vapeur -= delta
	if temps_avant_vapeur <= 0.0:
		temps_avant_vapeur = INTERVALLE_VAPEUR
		EffetPonctuel.creer(SCENE_VAPEUR, ennemi.get_parent(), cle.global_position, 0.7,
			COULEUR_ACIER)
