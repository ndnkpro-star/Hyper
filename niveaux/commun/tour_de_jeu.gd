# tour_de_jeu.gd
# La règle de l'Échiquier : CHACUN SON TOUR (étape 510). Toutes les 8 s, un camp joue ; l'autre
# attend sans bouger et reçoit 30 % de dégâts en plus (statut attend_son_tour.tres).
# - Le héros, lui, joue tout le temps : il esquive un camp en frappant l'autre.
# - Un camp qui n'a plus personne passe son tour plus vite.
# - Personne à combattre : le sablier attend.
# - César peut faire REJOUER les siens (rejouer()).
# Un seul nœud par salle, posé par RegleTours, avec le grand sablier en haut de l'écran
# (SablierTours).
class_name TourDeJeu
extends Node

signal tour_change(camp: int)

const GROUPE: StringName = &"tour_de_jeu"
## On vérifie qui joue et qui attend toutes les ... secondes.
const INTERVALLE: float = 0.15
## La vague arrive : le premier tour ne commence à s'écouler qu'après ce temps (s).
const ATTENTE_ENNEMIS: float = 1.0

## La durée (s) d'un tour, et celle du tour d'un camp qui n'a plus personne.
var duree: float = 8.0
var duree_camp_vide: float = 2.5
var hasard := RandomNumberGenerator.new()
## Le camp qui joue, et le temps (s) qu'il lui reste.
var camp: int = Camp.BLANC
var temps_restant: float = 8.0
## Vrai quand il y a des pièces à combattre (le sablier est alors montré).
var en_cours: bool = false
var avant_controle: float = 0.0
var avant_debut: float = ATTENTE_ENNEMIS


## Le tour de jeu de la salle en cours (null : pas dans ce monde).
static func de(noeud: Node) -> TourDeJeu:
	return noeud.get_tree().get_first_node_in_group(GROUPE) as TourDeJeu


func _ready() -> void:
	add_to_group(GROUPE)
	camp = hasard.randi_range(Camp.BLANC, Camp.NOIR)
	temps_restant = duree
	var sablier := SablierTours.new()
	sablier.tour = self
	add_child(sablier)


func _physics_process(delta: float) -> void:
	avant_controle -= delta
	if avant_controle <= 0.0:
		avant_controle = INTERVALLE
		_controler()
	if not en_cours:
		return
	if avant_debut > 0.0:
		avant_debut -= delta
		return
	temps_restant -= delta
	if temps_restant <= 0.0:
		_donner_le_tour(Camp.adverse(camp), duree)


## Ce camp joue (ou rejoue) tout de suite, pendant ce temps (s) : l'ordre de César.
func rejouer(voulu: int, temps: float) -> void:
	_donner_le_tour(voulu, temps)


## La part (1 → 0) du tour qu'il reste.
func part_restante() -> float:
	return clampf(temps_restant / maxf(duree, 0.01), 0.0, 1.0)


func _donner_le_tour(nouveau: int, temps: float) -> void:
	camp = nouveau
	temps_restant = temps
	_controler()
	tour_change.emit(camp)


# Qui est là, qui joue, qui attend. (Une pièce qui arrive en cours de tour prend le rythme.)
func _controler() -> void:
	var joueurs := Camp.pieces(self, camp)
	var autres := Camp.pieces(self, Camp.adverse(camp))
	var avant := en_cours
	en_cours = not (joueurs.is_empty() and autres.is_empty())
	if not en_cours:
		return
	if not avant:
		avant_debut = ATTENTE_ENNEMIS
		temps_restant = duree
	for piece in joueurs:
		if Camp.attend(piece):
			piece.statuts.retirer(Camp.ATTEND.tag)
	for piece in autres:
		if not Camp.attend(piece):
			piece.statuts.appliquer(Camp.ATTEND, null)
	if joueurs.is_empty():
		temps_restant = minf(temps_restant, duree_camp_vide)
