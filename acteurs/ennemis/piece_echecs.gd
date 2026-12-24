# piece_echecs.gd
# Une PIÈCE de l'Échiquier (étape 511) : la base du Pion gladiateur, de la Tour en char, de
# l'Augure, du Destrier et de César. Elle ajoute à l'ennemi normal :
# - son CAMP (blanc ou noir), tiré à son arrivée pour équilibrer les deux armées si elle existe
#   dans les deux couleurs ;
# - l'attente : quand c'est au tour de l'autre camp, elle reste sur place, tournée vers le héros ;
# - l'animation « sonné » (AnimationSonne) ;
# - de quoi porter la litière de César (seul le Pion s'en sert).
class_name PieceEchecs
extends Ennemi

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

## Son camp : -1 = tiré à son arrivée (le moins nombreux), 0 = blanc, 1 = noir.
@export_range(-1, 1) var camp: int = Camp.SANS
## Son modèle quand elle est noire (vide : elle n'a qu'une couleur).
@export var modele_noir: DescriptionModele

## Vrai : un pion relevé par l'Augure ou l'Impératrice (il ne peut pas l'être une 2e fois).
var releve: bool = false
var sonne: AnimationSonne = null


## Un boss de l'Échiquier (les Deux Mains, Gambit) fait venir un vrai pion de ce camp près de ce
## point. Comme toute invocation : ni expérience, ni or, ni Essence.
static func appeler_un_pion(boss: Ennemi, scene: PackedScene, son_camp: int,
		point: Vector3) -> void:
	if scene == null or not boss.is_inside_tree():
		return
	var place := Camp.place_libre(boss, point)
	if place == Vector3.INF:
		return
	var pion := scene.instantiate() as PieceEchecs
	pion.camp = son_camp
	pion.renforcer_vie(boss.multiplicateur_vie_invocations * PionTombe.PART_DE_VIE)
	pion.multiplicateur_vie_invocations = boss.multiplicateur_vie_invocations
	pion.multiplicateur_degats = boss.multiplicateur_degats
	pion.experience_donnee = 0.0
	pion.or_donne = 0
	pion.essence_donnee = 0
	pion.add_to_group(&"invocations")
	boss.get_parent().add_child(pion)
	pion.global_position = place
	pion.reset_physics_interpolation()


func _ready() -> void:
	if camp == Camp.SANS:
		camp = Camp.le_moins_nombreux(self)
	if camp == Camp.NOIR and modele_noir != null:
		modele = modele_noir
	_avant_le_modele()
	super()


# À remplacer : les derniers réglages, juste avant que son modèle 3D soit créé.
func _avant_le_modele() -> void:
	pass


# Ce n'est pas son tour : elle attend, sans quitter le héros des yeux.
func _poursuivre(delta: float) -> Vector3:
	if Camp.attend(self):
		_tourner_vers_cible(delta)
		return Vector3.ZERO
	return super(delta)


## Porteur de la litière : la place où il doit se tenir (voir Cesar).
func place_du_porteur(_porteur: Ennemi) -> Vector3:
	return global_position


## Un porteur est tombé, ou il a lâché (voir Cesar).
func perdre_un_porteur(_porteur: Ennemi) -> void:
	pass


# Se tourne peu à peu vers ce sens (à plat).
func _tourner_vers_le_sens(sens: Vector3, delta: float) -> void:
	if Vector2(sens.x, sens.z).length() < 0.01:
		return
	rotation.y = lerp_angle(rotation.y, atan2(-sens.x, -sens.z),
		clampf(vitesse_rotation * delta, 0.0, 1.0))


# Un objet du modèle (le bouclier, le glaive, l'étendard, la litière) : le montrer ou le cacher.
func _montrer_l_objet(nom: String, visible_ou_non: bool) -> void:
	if modele_anime == null:
		return
	var objet := modele_anime.find_child(nom, true, false) as Node3D
	if objet != null:
		objet.visible = visible_ou_non


# Sonnée pendant ce temps (s) : ni mouvement, ni attaque (ce n'est pas l'Étourdi du héros).
func _sonner(duree: float) -> void:
	statuts.appliquer(STATUT_GROGGY, null, null, 1, duree - STATUT_GROGGY.duree)


func _animer_modele(teinte: Color) -> void:
	super(teinte)
	if sonne != null:
		sonne.suivre(statuts, modele_anime, get_physics_process_delta_time())
