# esquive_parfaite.gd
# L'ESQUIVE PARFAITE (étape 617, demande du 30/12/2026) : le héros roule au tout dernier moment, et
# le coup qui allait le toucher le manque.
# - La règle : dans les FENETRE secondes (0,2) qui suivent le début de la roulade, un coup d'ennemi
#   frappe l'endroit que le héros vient de quitter, ou le traverse pendant qu'il roule.
# - Le résultat : le temps ralentit un instant, « Esquive parfaite » s'écrit à l'écran, une image
#   dorée du héros reste où il était, et l'énergie de la roulade est rendue.
# - Une seule par roulade.
# Comment ça marche : ce nœud est un LEURRE invisible, resté au point de départ. Le temps de la
# fenêtre, il est dans le groupe GROUPE, et les attaques des ennemis le « frappent » comme elles
# frappent le héros (elles appellent son recevoir_coup). Il ne perd rien : il annonce l'esquive.
# Toute NOUVELLE attaque d'ennemi passe donc par les groupes GROUPES pour trouver ses cibles.
# (Coop : les ennemis frappent sur le serveur, qui n'a pas de leurre. Pas d'esquive parfaite.)
class_name EsquiveParfaite
extends Node3D

## Le groupe du leurre, tant que la fenêtre est ouverte.
const GROUPE: StringName = &"depart_esquive"
## Tous ceux qu'une attaque d'ennemi peut frapper : le héros, ses alliés, et ce leurre.
const GROUPES: Array[StringName] = [&"joueur", &"allies", GROUPE]
## Le temps (s, du jeu) après le début de la roulade où un coup évité est « parfait ».
const FENETRE: float = 0.2
## Un tir passe « sur » le leurre à moins de cette distance (m), vue de dessus.
const RAYON: float = 0.75
const TEXTE: String = "Esquive parfaite"
const COULEUR: Color = Color(1.0, 0.86, 0.5)
## L'image dorée laissée au point de départ : opacité, et temps (s) pour s'effacer.
const OPACITE_IMAGE: float = 0.75
const DUREE_IMAGE: float = 0.55
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")

var joueur: Joueur = null
# Le temps (s) qu'il reste à la fenêtre (0 = fermée).
var reste: float = 0.0
# L'énergie que cette roulade a vraiment prise.
var prix: float = 0.0
# Combien d'esquives parfaites depuis le début (pour les essais).
var reussies: int = 0


func _ready() -> void:
	top_level = true


func _physics_process(delta: float) -> void:
	if reste <= 0.0:
		return
	reste -= delta
	if reste <= 0.0 or joueur.est_mort:
		_fermer()


## Une roulade commence : le leurre se pose ici. (« prix » : l'énergie qu'elle a prise.) Un héros
## déjà protégé, par un coup reçu à l'instant par exemple, ne risquait rien : pas de fenêtre.
func ouvrir(prix_de_la_roulade: float) -> void:
	_fermer()
	if joueur.protection_restante > 0.0 or joueur.invincible:
		return
	prix = prix_de_la_roulade
	reste = FENETRE
	global_position = joueur.global_position
	add_to_group(GROUPE)


func _fermer() -> void:
	reste = 0.0
	remove_from_group(GROUPE)


## Le leurre peut toujours être « touché » (il n'est dans son groupe que pendant la fenêtre).
func peut_etre_touche() -> bool:
	return true


## Un coup d'ennemi frappe l'endroit que le héros vient de quitter.
func recevoir_coup(coup: Coup) -> void:
	var menace := coup.degats > 0.0
	# (À 0 : celui qui frappe ne se soigne pas sur un leurre, voir le vol de vie des vampires.)
	coup.degats = 0.0
	# Ce coup avait déjà touché le héros avant sa roulade : il n'a rien évité.
	if is_instance_valid(coup.source) and coup.source is Ennemi \
			and joueur in (coup.source as Ennemi).cibles_touchees:
		return
	if menace:
		_reussir()


## Un coup ou un tir d'ennemi traverse ce corps qui roule (rien, si ce n'est pas un héros).
static func frole(corps: Node) -> void:
	var heros := corps as Joueur
	if heros != null and heros.roulade.esquive != null:
		heros.roulade.esquive._reussir()


## Un tir d'ennemi passe par ce point : a-t-il traversé l'endroit que le héros vient de quitter ?
static func quand_un_tir_passe(tir: Node3D) -> void:
	for noeud in tir.get_tree().get_nodes_in_group(GROUPE):
		var leurre := noeud as EsquiveParfaite
		var ecart := leurre.global_position - tir.global_position
		if Vector2(ecart.x, ecart.z).length() <= RAYON and absf(ecart.y) < 2.5:
			leurre._reussir()


func _reussir() -> void:
	if reste <= 0.0:
		return
	_fermer()
	reussies += 1
	joueur.endurance.rendre(prix)
	Ressenti.esquive_parfaite()
	TexteEcran.eclat(joueur, TEXTE, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, joueur.get_parent(), global_position, 1.6, COULEUR)
	if joueur.modele_anime != null:
		SilhouetteRemanente.laisser(joueur.modele_anime, Color(COULEUR, OPACITE_IMAGE), DUREE_IMAGE)
