# Le souffle de glace du Loup-garou (étape 426) : l'effet visuel de son attaque
# « Souffle de givre », fait dans l'atelier 3D (modeles/effets/souffle_glace.glb : des
# bouffées de neige et des flocons animés un par un, sans squelette). Il ne change rien
# au jeu : la zone et les dégâts restent ceux de l'attaque. Posé comme enfant du boss
# (pas de son modèle, agrandi 1,57 fois), il tourne avec lui vers sa cible.
# « Preparation » se joue pendant la préparation (flocons aspirés, boule de givre à la
# gueule), « Souffle » pendant le coup et la récupération (le nuage jaillit puis fond).
# Il regarde seulement l'état du boss : il marche donc aussi sur les miroirs de la coop.
class_name SouffleGivreLoup
extends Node3D

# Le fichier de l'atelier (chemin TEXTE, chargé pendant le jeu : rien s'il manque).
const FICHIER := "res://modeles/effets/souffle_glace.glb"
const ANIM_PREPARATION := "Preparation"
const ANIM_SOUFFLE := "Souffle"
# Au début, l'effet reste affiché (tout est minuscule, donc invisible) un instant : le téléphone
# prépare ses matériaux pendant l'entrée du boss, pas au premier souffle (sinon un à-coup).
const DUREE_PRECHAUFFAGE := 1.0

# Les copies « toon » des matériaux du fichier, partagées par tous les souffles
# (clé = le matériau du fichier, valeur = sa copie).
static var _copies: Dictionary = {}

# Le nom de l'attaque qui joue l'effet (la copie plus rapide de la colère garde ce nom).
@export var nom_attaque: String = "Souffle de givre"

var ennemi: Ennemi = null
var lecteur: AnimationPlayer = null
var prechauffage: float = DUREE_PRECHAUFFAGE
# L'état du boss et son attaque à l'image d'avant (pour voir le début d'une préparation).
var etat_vu: int = -1
var attaque_vue: Attaque = null


func _ready() -> void:
	ennemi = get_parent() as Ennemi
	var scene := load(FICHIER) as PackedScene
	if ennemi == null or scene == null:
		set_process(false)
		return
	var effet := scene.instantiate()
	add_child(effet)
	_rendre_toon(effet)
	for noeud in effet.find_children("*", "AnimationPlayer", true, false):
		lecteur = noeud as AnimationPlayer
		break
	if lecteur == null:
		set_process(false)


func _process(delta: float) -> void:
	prechauffage = maxf(prechauffage - delta, 0.0)
	var attaque := ennemi.attaque_en_cours
	var etat := ennemi.etat
	var souffle := attaque != null and attaque.nom == nom_attaque
	# Coupé : étourdi, mort, une autre attaque, ou la préparation abandonnée.
	var coupe := etat == Ennemi.Etat.ETOURDI or etat == Ennemi.Etat.MORT
	if etat == Ennemi.Etat.PREPARATION and not souffle:
		coupe = true
	if etat == Ennemi.Etat.POURSUITE and lecteur.current_animation == ANIM_PREPARATION:
		coupe = true
	var actif := etat == Ennemi.Etat.ACTIVE or etat == Ennemi.Etat.RECUPERATION
	if coupe:
		_eteindre()
	elif souffle and etat == Ennemi.Etat.PREPARATION:
		if etat_vu != Ennemi.Etat.PREPARATION or attaque_vue != attaque:
			_jouer(ANIM_PREPARATION, attaque.duree_preparation)
	elif souffle and actif and etat_vu == Ennemi.Etat.PREPARATION:
		# Le coup part (ou il est déjà en récupération, si l'image du coup a été manquée).
		_jouer(ANIM_SOUFFLE, attaque.duree_active + attaque.duree_recuperation)
	etat_vu = etat
	attaque_vue = attaque
	# Visible tant qu'il joue, et pendant la fin de la préparation (la boule attend à la gueule).
	var attend := souffle and etat == Ennemi.Etat.PREPARATION and not coupe
	visible = lecteur.is_playing() or attend or prechauffage > 0.0


# Joue une animation pour qu'elle dure « duree » secondes de l'attaque (plus vite si
# ses attaques sont accélérées, comme dans Ennemi._rythme_attaque()).
func _jouer(nom: String, duree: float) -> void:
	if not lecteur.has_animation(nom):
		return
	var rythme := maxf(ennemi.statuts.facteur_vitesse_attaque(), 0.05)
	var duree_reelle := maxf(duree / rythme, 0.05)
	lecteur.speed_scale = lecteur.get_animation(nom).length / duree_reelle
	lecteur.stop()
	lecteur.play(nom)


# Arrête tout (sinon des bouffées resteraient figées en l'air) et cache l'effet.
func _eteindre() -> void:
	if lecteur.is_playing():
		lecteur.stop()
	visible = false


# Style toon sans contour (des bouffées qui fondent deviendraient des points noirs).
func _rendre_toon(effet: Node) -> void:
	for noeud in effet.find_children("*", "MeshInstance3D", true, false):
		var forme := noeud as MeshInstance3D
		if forme.mesh == null:
			continue
		for i in forme.mesh.get_surface_count():
			var materiau := forme.get_active_material(i) as BaseMaterial3D
			if materiau == null:
				continue
			if not _copies.has(materiau):
				var copie := materiau.duplicate() as BaseMaterial3D
				StyleToon.rendre_toon(copie)
				GardeMateriaux.garder(copie)
				_copies[materiau] = copie
			forme.set_surface_override_material(i, _copies[materiau] as Material)
