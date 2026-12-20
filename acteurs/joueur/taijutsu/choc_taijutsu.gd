# choc_taijutsu.gd
# Un ennemi projeté par le Taijutsu (étape 419) qui percute un AUTRE ennemi pendant son vol : cet
# autre ennemi prend lui aussi un coup et il est sonné. (Le projeté, lui, est géré par
# Ennemi.armer_collision.) Ce nœud est posé sur l'ennemi projeté et disparaît après le vol.
class_name ChocTaijutsu
extends Node

const NOM_NOEUD: String = "ChocTaijutsu"

var ennemi: Ennemi = null
var joueur: Joueur = null
var degats: float = 0.0
var statut: Statut = null
var temps_restant: float = 0.0


static func surveiller(
		projete: Ennemi, heros: Joueur, montant: float, duree: float, le_statut: Statut) -> void:
	var noeud := projete.get_node_or_null(NOM_NOEUD) as ChocTaijutsu
	if noeud == null:
		noeud = ChocTaijutsu.new()
		noeud.name = NOM_NOEUD
		noeud.ennemi = projete
		projete.add_child(noeud)
	noeud.joueur = heros
	noeud.degats = montant
	noeud.statut = le_statut
	noeud.temps_restant = duree
	noeud.set_physics_process(true)


# (Ce nœud est un enfant de l'ennemi : il passe juste après son move_and_slide.)
func _physics_process(delta: float) -> void:
	temps_restant -= delta
	if temps_restant <= 0.0 or not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		set_physics_process(false)
		return
	if ennemi.recul.length() < Ennemi.VITESSE_COLLISION:
		return
	for index in ennemi.get_slide_collision_count():
		var heurte := ennemi.get_slide_collision(index).get_collider() as Ennemi
		if heurte != null and heurte != ennemi and heurte.peut_etre_touche():
			_frapper(heurte)
			set_physics_process(false)
			return


func _frapper(heurte: Ennemi) -> void:
	var source: Joueur = joueur if is_instance_valid(joueur) else null
	if statut != null:
		heurte.statuts.appliquer(statut, source)
	# Un petit coup sans recul ni élément (comme celui d'Ennemi._subir_collision).
	var coup := Coup.new()
	coup.source = source
	coup.degats = degats
	coup.direction = ennemi.recul
	coup.interrompt = false
	heurte.recevoir_coup(coup)
