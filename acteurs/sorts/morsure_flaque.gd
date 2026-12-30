# morsure_flaque.gd
# LA MORSURE de la flaque (étape 623, demande du 30/12/2026) : dès le niveau 2 de la Résurgence,
# quand le héros changé en flaque passe SOUS un ennemi, il bondit hors de l'eau (un héros d'eau,
# bleu et brillant), une gueule d'eau claque sur l'ennemi, et il replonge.
# - Une morsure au plus toutes les « Resurgence.intervalle_morsure » secondes ; elle prend tous les
#   ennemis qui sont au-dessus de la flaque.
# - Elle fait « Resurgence.degats_morsure » dégâts et pose 1 Mouillé.
# - La flaque continue de glisser pendant ce temps : le héros d'eau, lui, reste avec sa proie.
# Avancée par FlaqueHeros (son parent). Le geste est l'animation « Flaque_Morsure » de l'atelier
# 3D ; tant qu'elle n'est pas livrée, un geste du Taijutsu la remplace.
class_name MorsureFlaque
extends Node3D

## La couleur de l'eau posée sur le héros.
const VOILE := Color(0.22, 0.58, 1.0, 0.86)
const ANIMATION: String = "Flaque_Morsure"
const ANIMATION_DE_SECOURS: String = "Taijutsu_Charge_Tigre"
## Les temps (s) : il a fini de sortir, la gueule claque, il commence à replonger, c'est fini.
const FIN_SORTIE: float = 0.12
const MOMENT: float = 0.18
const DEBUT_PLONGEON: float = 0.29
const DUREE: float = 0.46
## Il part de sous le sol (m), et monte jusque-là.
const PROFONDEUR: float = -1.5
const HAUTEUR: float = 0.25
## Il sort derrière sa proie (vue de la caméra), à cette distance (m) de son bord : on les voit
## tous les deux.
const RECUL: float = 0.55
## La gueule d'eau est plus vive que celle de M le Maudit.
const RYTHME_GUEULE: float = 1.5

var flaque: FlaqueHeros = null
var source: Resurgence = null
var joueur: Joueur = null
# L'attaque du sort (son élément pose 1 Mouillé), sans recul.
var attaque: Attaque = null
# Le temps passé depuis le début de la morsure (-1 : il ne mord pas), et depuis la dernière.
var temps: float = -1.0
var repos: float = 0.0
var a_mordu: bool = false
var proies: Array[Ennemi] = []
# La place (au sol) où le héros d'eau est sorti.
var place: Vector3 = Vector3.ZERO
# L'orientation normale de son modèle, à lui rendre.
var angle_avant: float = 0.0


func preparer(la_flaque: FlaqueHeros) -> void:
	flaque = la_flaque
	source = flaque.source
	joueur = flaque.joueur
	attaque = source.sort.attaque.copier()
	attaque.recul = 0.0
	attaque.cumuls_en_plus = 0
	attaque.facteur_ressenti = 0.5
	if joueur.modele_anime != null:
		angle_avant = joueur.modele_anime.rotation.y


# À chaque pas de la flaque.
func avancer(delta: float) -> void:
	repos -= delta
	if temps < 0.0:
		if repos <= 0.0:
			var au_dessus := source.ennemis_autour(flaque.global_position, FlaqueHeros.RAYON)
			if not au_dessus.is_empty():
				_commencer(au_dessus)
		return
	temps += delta
	if not a_mordu and temps >= MOMENT:
		_mordre()
	if temps >= DUREE:
		_replonger()
	else:
		_placer_le_heros()


# De combien (m) le héros d'eau est sorti : négatif, il est encore sous le sol.
func hauteur() -> float:
	if temps < 0.0:
		return 0.0
	if temps < FIN_SORTIE:
		return lerpf(PROFONDEUR, HAUTEUR, ease(temps / FIN_SORTIE, 0.4))
	if temps < DEBUT_PLONGEON:
		return HAUTEUR
	var plongeon := clampf((temps - DEBUT_PLONGEON) / (DUREE - DEBUT_PLONGEON), 0.0, 1.0)
	return lerpf(HAUTEUR, PROFONDEUR, plongeon * plongeon)


func _commencer(au_dessus: Array[Ennemi]) -> void:
	temps = 0.0
	repos = source.intervalle_morsure
	a_mordu = false
	proies = au_dessus
	var proie := _la_plus_proche()
	_viser(proie)
	var gueule := Machoires.new()
	gueule.taille = clampf(0.75 + 0.55 * Attaque.rayon_de(proie), 0.9, 2.2)
	gueule.rythme = RYTHME_GUEULE
	gueule.proie = proie
	gueule.top_level = true
	gueule.position = Vector3(proie.global_position.x, flaque.global_position.y,
		proie.global_position.z)
	source.add_child(gueule)
	EffetPonctuel.creer(Resurgence.SCENE_ECLABOUSSURE, source.lieu_des_effets(), place, 1.5,
		Resurgence.COULEUR)
	var modele := joueur.modele_anime
	if modele == null:
		return
	modele.montrer_objets(CinematiqueCombinaison.SANS_ARME)
	modele.jouer_action(ANIMATION if modele.a_l_animation(ANIMATION) else ANIMATION_DE_SECOURS,
		DUREE)
	_placer_le_heros()
	modele.visible = true


func _la_plus_proche() -> Ennemi:
	var meilleure := proies[0]
	for proie in proies:
		if proie.global_position.distance_squared_to(flaque.global_position) \
				< meilleure.global_position.distance_squared_to(flaque.global_position):
			meilleure = proie
	return meilleure


func _viser(proie: Ennemi) -> void:
	var derriere := maxf(Attaque.rayon_de(proie), 0.3) + RECUL
	place = Vector3(proie.global_position.x, flaque.global_position.y,
		proie.global_position.z - derriere)


# Son dessin seulement : là où il est sorti, face à sa proie (donc à la caméra). Lui, il reste au
# milieu de la flaque.
func _placer_le_heros() -> void:
	var modele := joueur.modele_anime
	if modele == null:
		return
	modele.position = joueur.to_local(place)
	modele.rotation.y = angle_avant + PI - joueur.global_rotation.y


# La gueule claque : les dégâts et le Mouillé, sur tous ceux qui étaient au-dessus.
func _mordre() -> void:
	a_mordu = true
	for proie: Variant in proies:
		if is_instance_valid(proie) and (proie as Ennemi).peut_etre_touche():
			source.frapper_ennemi(proie as Ennemi, attaque, flaque.global_position,
				source.degats_morsure)
	Ressenti.secouer(0.16)


func _replonger() -> void:
	temps = -1.0
	proies = []
	if joueur.modele_anime != null:
		joueur.modele_anime.visible = false
		joueur.modele_anime.arreter_action()


# La flaque finit : la morsure commencée porte quand même, et le héros retrouve sa place et ses
# armes. (« en_jeu » faux : la salle change, plus personne à mordre.)
func finir(en_jeu: bool) -> void:
	if temps >= 0.0:
		if en_jeu and not a_mordu:
			_mordre()
		_replonger()
	var modele := joueur.modele_anime
	if modele != null:
		modele.position = Vector3.ZERO
		modele.rotation.y = angle_avant
		var arme := joueur.combat.arme
		modele.montrer_objets(arme.identifiant if arme != null else "")
