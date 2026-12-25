# barre_break.gd
# La BARRE DE BREAK d'un boss (étape 573, demande du 25/12/2026) : la fine barre violette sous sa
# barre de vie (dessinée par BarreBoss). Elle vaut PART_DE_LA_VIE (60 %) de ses points de vie, et se
# vide avec les dégâts qu'il reçoit. À zéro : BREAK ! Il tombe par terre pour DUREE secondes, à la
# merci du héros ; pendant ce temps-là la barre se remplit, et quand il se relève elle est pleine.
# - Les dégâts de Brûlure y comptent FORCE_BRULURE fois, les attaques chargées FORCE_CHARGEE fois
#   (sur cette barre seulement : ses points de vie, eux, perdent les dégâts normaux).
# - Pour qui : les boss qui ont la grande barre en haut de l'écran (boss de monde, M le Maudit,
#   salle d'essai). Les mini-boss n'en ont pas.
# - Comment il tombe : Boss.tomber_brise (chaque boss a sa façon). Quand il ne peut pas tomber (au
#   plafond, sous la lave, en l'air, en pleine cinématique...), la barre vide attend : il tombe
#   dès que c'est possible (Boss.peut_etre_brise).
# - La colère : s'il passe sous la moitié de sa vie pendant qu'il est à terre, il ne s'énerve qu'en
#   se relevant (voir Boss._quand_points_changent).
# Posée par Boss._ready(). Coop : c'est le serveur qui compte ; les téléphones reçoivent la barre
# avec l'état des ennemis (etat_a_envoyer / recevoir).
class_name BarreBreak
extends Node

const NOM_NOEUD: String = "BarreBreak"
const PART_DE_LA_VIE: float = 0.6
## Il reste à terre ce temps-là (s).
const DUREE: float = 5.0
## Combien de fois ces dégâts comptent pour la barre.
const FORCE_BRULURE: float = 2.0
const FORCE_CHARGEE: float = 2.0
const TAG_BRULURE: StringName = &"brulure"
const COULEUR := Color(0.7, 0.3, 1.0)
## Le moment du break : le ralenti (vitesse du jeu, durée en temps réel), puis la caméra, entre le
## héros et lui, un peu plus près, pendant ce temps (s).
const RALENTI: float = 0.25
const DUREE_RALENTI: float = 0.5
const ZOOM: float = 0.8
const DUREE_CAMERA: float = 1.0
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")

var boss: Boss = null
## Ce qu'il reste de la barre (1 = pleine, 0 = vide).
var part: float = 1.0
## Le temps (s) qu'il lui reste à terre (0 = debout).
var temps_a_terre: float = 0.0
# La caméra du break : le point qu'elle suit, et le zoom à lui rendre.
var point_camera: Node3D = null
var zoom_avant: float = 1.0


static func preparer(cible: Boss) -> void:
	var barre := BarreBreak.new()
	barre.name = NOM_NOEUD
	barre.boss = cible
	cible.add_child(barre)


static func de(ennemi: Ennemi) -> BarreBreak:
	return ennemi.get_node_or_null(NOM_NOEUD) as BarreBreak


## Est-il à terre à cause d'un BREAK en ce moment ?
static func est_brise(ennemi: Ennemi) -> bool:
	var barre := de(ennemi)
	return barre != null and barre.temps_a_terre > 0.0


## Combien de fois les dégâts de ce coup comptent pour la barre.
static func force_du_coup(coup: Coup) -> float:
	return FORCE_CHARGEE if coup.partie == Arme.Partie.CHARGEE else 1.0


## Pareil pour les dégâts d'un malus (la Brûlure).
static func force_du_statut(statut: Statut) -> float:
	return FORCE_BRULURE if statut != null and statut.tag == TAG_BRULURE else 1.0


func _ready() -> void:
	set_physics_process(false)
	boss.points_de_vie.degats_subis.connect(_quand_degats_subis)


func _quand_degats_subis(montant: float, force: float) -> void:
	if boss.miroir or temps_a_terre > 0.0 or part <= 0.0 or boss.etat == Ennemi.Etat.MORT:
		return
	if not BarreBoss.montre_le_boss(boss) or not boss.barre_de_break_active():
		return
	var pleine := maxf(boss.points_de_vie.maximum * PART_DE_LA_VIE, 1.0)
	part = maxf(part - montant * force / pleine, 0.0)
	# Vide : le break se fait au pas suivant (le coup en cours finit d'abord ce qu'il fait).
	if part <= 0.0:
		set_physics_process(true)


# Seulement quand la barre est vide, puis pendant qu'il est à terre.
func _physics_process(delta: float) -> void:
	if boss.etat == Ennemi.Etat.MORT:
		temps_a_terre = 0.0
		set_physics_process(false)
		return
	if temps_a_terre <= 0.0:
		if boss.peut_etre_brise() and not _va_s_enerver():
			_briser()
		return
	temps_a_terre -= delta
	part = clampf(1.0 - temps_a_terre / DUREE, 0.0, 1.0)
	if temps_a_terre <= 0.0:
		temps_a_terre = 0.0
		part = 1.0
		set_physics_process(false)
		boss.quand_il_se_releve()


# Sa cinématique de colère va se jouer (ou se joue) : le break attend qu'elle soit finie.
func _va_s_enerver() -> bool:
	for enfant in boss.get_children():
		if enfant is ColereBoss:
			return true
	return false


func _briser() -> void:
	temps_a_terre = DUREE
	boss.tomber_brise(DUREE)
	if not Reseau.est_serveur():
		_montrer()


# --- Ce qu'on voit -------------------------------------------------------------------------

func _montrer() -> void:
	Ressenti.ralenti(RALENTI, DUREE_RALENTI)
	Ressenti.secouer(0.85)
	TexteEcran.choc(boss, "BREAK !", COULEUR.lightened(0.2))
	var lieu := boss.global_position
	DisqueExplosion.afficher(boss.get_parent(), lieu + Vector3.UP * 0.06, 3.5, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, boss.get_parent(), lieu + Vector3.UP * 1.2, 4.0, COULEUR)
	_prendre_la_camera()


# La caméra se place entre le héros et lui, un peu plus près, puis revient. (Pas si elle suit déjà
# autre chose : le curseur d'un sort...)
func _prendre_la_camera() -> void:
	var camera := boss.get_viewport().get_camera_3d() as CameraSuiveuse
	if camera == null or camera.cible == null or is_instance_valid(camera.point_suivi):
		return
	point_camera = Node3D.new()
	point_camera.top_level = true
	point_camera.position = camera.cible.global_position.lerp(boss.global_position, 0.5)
	boss.add_child(point_camera)
	zoom_avant = camera.zoom_voulu
	CameraSuiveuse.suivre_un_point(boss, point_camera)
	CameraSuiveuse.zoomer(boss, minf(ZOOM * boss.recul_camera, 1.0) * zoom_avant, 0.2)
	var suite := create_tween().set_ignore_time_scale(true)
	suite.tween_interval(DUREE_CAMERA)
	suite.tween_callback(_rendre_la_camera)


# (Le point libéré, la caméra revient d'elle-même sur le héros.)
func _rendre_la_camera() -> void:
	if is_instance_valid(point_camera):
		point_camera.queue_free()
		CameraSuiveuse.zoomer(boss, zoom_avant, 0.4)
	point_camera = null


# Le boss disparaît au milieu (vaincu, salle quittée) : la caméra est rendue.
func _exit_tree() -> void:
	_rendre_la_camera()


# --- Coop ----------------------------------------------------------------------------------

## Ce que le serveur envoie : la part de la barre, et 2 en plus s'il est à terre.
static func etat_a_envoyer(ennemi: Ennemi) -> float:
	var barre := de(ennemi)
	if barre == null:
		return 1.0
	return barre.part + (2.0 if barre.temps_a_terre > 0.0 else 0.0)


## Le téléphone la montre ; il tombe ici aussi quand le serveur dit qu'il est brisé.
static func recevoir(miroir: Ennemi, valeur: float) -> void:
	var barre := de(miroir)
	if barre == null:
		return
	var brise := valeur >= 2.0
	var avant := barre.temps_a_terre > 0.0
	barre.part = valeur - 2.0 if brise else valeur
	barre.temps_a_terre = 1.0 if brise else 0.0
	if brise and not avant:
		barre._montrer()
		ProjectionEnnemi.faire_tomber(miroir)
