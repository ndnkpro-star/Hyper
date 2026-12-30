# morsure_flaque.gd
# LA MORSURE de la flaque (étape 623, demande du 30/12/2026) : dès le niveau 2 de la Résurgence,
# quand le héros changé en flaque passe SOUS un ennemi, LA FLAQUE ELLE-MÊME saute hors de l'eau en
# une grosse goutte, ouvre une gueule énorme, avale la tête de l'ennemi, et retombe en flaque de
# l'autre côté (GueuleFlaque, l'idée « la goutte » de l'atelier 3D, choisie par la personne). On ne
# voit jamais le héros pendant ce temps.
# - Une morsure au plus toutes les « Resurgence.intervalle_morsure » secondes ; elle prend tous les
#   ennemis qui sont au-dessus de la flaque.
# - Elle fait « Resurgence.degats_morsure » dégâts et pose 1 Mouillé.
# - La flaque continue de glisser pendant ce temps : la goutte retombe là où elle est arrivée.
# Avancée par FlaqueHeros (son parent).
class_name MorsureFlaque
extends Node3D

## Les temps (s) : la gueule claque, c'est fini.
const MOMENT: float = GueuleFlaque.MORD
const DUREE: float = GueuleFlaque.DUREE

var flaque: FlaqueHeros = null
var source: Resurgence = null
# L'attaque du sort (son élément pose 1 Mouillé), sans recul.
var attaque: Attaque = null
# Le temps passé depuis le début de la morsure (-1 : elle ne mord pas), et depuis la dernière.
var temps: float = -1.0
var repos: float = 0.0
var a_mordu: bool = false
var proies: Array[Ennemi] = []
var gueule: GueuleFlaque = null


func preparer(la_flaque: FlaqueHeros) -> void:
	flaque = la_flaque
	source = flaque.source
	attaque = source.sort.attaque.copier()
	attaque.recul = 0.0
	attaque.cumuls_en_plus = 0
	attaque.facteur_ressenti = 0.5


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
		_retomber()


func _commencer(au_dessus: Array[Ennemi]) -> void:
	temps = 0.0
	repos = source.intervalle_morsure
	a_mordu = false
	proies = au_dessus
	var proie := _la_plus_proche()
	var sens := flaque.vitesse if flaque.vitesse.length() > 0.4 else Vector3.ZERO
	gueule = GueuleFlaque.creer(source.lieu_des_effets(), flaque, proie, sens,
		clampf(0.8 + 0.5 * Attaque.rayon_de(proie), 0.95, 2.2))
	if gueule != null:
		flaque.montrer(false)
	EffetPonctuel.creer(Resurgence.SCENE_ECLABOUSSURE, source.lieu_des_effets(),
		flaque.global_position, 1.5, Resurgence.COULEUR)


func _la_plus_proche() -> Ennemi:
	var meilleure := proies[0]
	for proie in proies:
		if proie.global_position.distance_squared_to(flaque.global_position) \
				< meilleure.global_position.distance_squared_to(flaque.global_position):
			meilleure = proie
	return meilleure


# La gueule claque : les dégâts et le Mouillé, sur tous ceux qui étaient au-dessus.
func _mordre() -> void:
	a_mordu = true
	for proie: Variant in proies:
		if is_instance_valid(proie) and (proie as Ennemi).peut_etre_touche():
			source.frapper_ennemi(proie as Ennemi, attaque, flaque.global_position,
				source.degats_morsure)
	Ressenti.secouer(0.16)


# Elle est de nouveau à plat : la vraie flaque reprend sa place.
func _retomber() -> void:
	temps = -1.0
	proies = []
	if is_instance_valid(gueule):
		gueule.posee = true
	gueule = null
	flaque.montrer(true)


# Le héros redevient lui-même : la morsure commencée porte quand même, et la goutte éclate.
# (« en_jeu » faux : la salle change, plus personne à mordre.)
func finir(en_jeu: bool) -> void:
	if temps < 0.0:
		return
	if en_jeu and not a_mordu:
		_mordre()
	if is_instance_valid(gueule):
		gueule.eclater()
	_retomber()
