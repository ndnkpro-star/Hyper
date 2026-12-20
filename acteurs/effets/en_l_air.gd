# en_l_air.gd
# L'effet du statut « En l'air » (étape 419, Taijutsu : Uppercut céleste, Salto fouetté) : posé sur
# l'ennemi tant que le statut dure (Statut.scene_pendant). Son dessin (modèle 3D, sinon son corps)
# monte vite, flotte un peu, puis retombe juste avant la fin du statut. Le statut, lui, l'empêche
# d'agir et lui fait prendre plus de dégâts : ce nœud ne fait que le dessin.
class_name EnLAir
extends Node

const TAG: StringName = &"en_l_air"
## Hauteur (m) où monte l'ennemi, et en combien de secondes il monte / retombe.
const HAUTEUR: float = 1.4
const MONTEE: float = 0.15
const DESCENTE: float = 0.2
## Petit flottement une fois en haut (m, et battements par seconde).
const FLOTTEMENT: float = 0.08
const BATTEMENT: float = 3.0

var porteur: Ennemi = null
var temps: float = 0.0
# La hauteur posée à l'image d'avant (retirée ensuite : d'autres effets bougent aussi le dessin).
var hauteur_posee: float = 0.0


func _ready() -> void:
	porteur = get_parent() as Ennemi


func _process(delta: float) -> void:
	if not is_instance_valid(porteur):
		return
	temps += delta
	var montee := clampf(temps / MONTEE, 0.0, 1.0)
	# La fin du statut (il peut être relancé par un 2e coup : on suit le temps qui lui reste).
	var reste := DESCENTE
	var actif := porteur.statuts.actifs.get(TAG) as Statuts.StatutActif
	if actif != null:
		reste = actif.temps_restant
	var descente := clampf(reste / DESCENTE, 0.0, 1.0)
	var flotte := sin(temps * TAU * BATTEMENT) * FLOTTEMENT
	# (1 - (1 - x)²) : il part vite et ralentit en haut.
	var haut := 1.0 - (1.0 - montee) * (1.0 - montee)
	_poser_hauteur((HAUTEUR + flotte) * haut * descente)


func _poser_hauteur(valeur: float) -> void:
	var dessin: Node3D = porteur.modele_anime
	if dessin == null:
		dessin = porteur.corps
	if dessin == null:
		return
	dessin.position.y += valeur - hauteur_posee
	hauteur_posee = valeur


func _exit_tree() -> void:
	if is_instance_valid(porteur):
		_poser_hauteur(0.0)
