# poursuite_imposee.gd
# La Poursuite lunaire déclenchée par l'objet Essence de poursuite (étape 441) : ce petit nœud, posé
# sur le héros, attend le bon moment, puis lance le coup :
# - le héros doit pouvoir agir (pas de roulade, pas de Ruée d'orage en cours...) ;
# - il finit d'abord de frapper avec le coup qui vient de projeter l'ennemi (ATTENTE_FRAPPE s au
#   plus), pour toucher aussi les autres.
# Au bout d'ATTENTE_MAX secondes, il abandonne (l'ennemi est retombé depuis longtemps).
class_name PoursuiteImposee
extends Node

const NOM_NOEUD: String = "PoursuiteImposee"
const ATTENTE_FRAPPE: float = 0.3
const ATTENTE_MAX: float = 1.6

var joueur: Joueur = null
var cible: Ennemi = null
var attaque: Attaque = null
var temps: float = 0.0


static func lancer(heros: Joueur, ennemi: Ennemi, l_attaque: Attaque) -> void:
	var noeud := heros.get_node_or_null(NOM_NOEUD) as PoursuiteImposee
	if noeud == null:
		noeud = PoursuiteImposee.new()
		noeud.name = NOM_NOEUD
		noeud.joueur = heros
		heros.add_child(noeud)
	noeud.cible = ennemi
	noeud.attaque = l_attaque
	noeud.temps = 0.0
	noeud.set_physics_process(true)


func _physics_process(delta: float) -> void:
	temps += delta
	if temps > ATTENTE_MAX or not is_instance_valid(cible) or not cible.peut_etre_touche():
		_finir()
		return
	var combat := joueur.combat
	if not joueur.peut_agir() or combat == null or combat.arme == null:
		return
	if combat.etat == CombatJoueur.Etat.ACTIVE and temps < ATTENTE_FRAPPE:
		return
	_partir(combat)
	_finir()


func _partir(combat: CombatJoueur) -> void:
	# Si la spéciale de son arme est justement la Poursuite lunaire : la sienne (avec ses éléments),
	# mais une copie : la vraie n'est pas dépensée (voir CombatJoueur.interrompre).
	var modele := attaque
	var speciale := combat.arme.attaque_speciale
	if speciale != null and speciale.scene_technique == attaque.scene_technique:
		modele = speciale
	combat.interrompre()
	combat.index_combo = 0
	TechniquePoursuite.cible_imposee = cible
	combat._lancer(modele.copier(), false, Arme.Partie.SPECIALE)
	TechniquePoursuite.cible_imposee = null


func _finir() -> void:
	cible = null
	set_physics_process(false)
