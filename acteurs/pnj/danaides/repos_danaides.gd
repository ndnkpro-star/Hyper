# repos_danaides.gd
# Le REPOS DES DANAÏDES (étape 549, demande du 24/12/2026) : une salle sans ennemis. The Lover y
# veille sur le bassin des Danaïdes, et propose au héros de boire : 15 % de ses PV max contre de
# l'or. Le premier prix dépend du monde (20, 30, 40, puis 50 pièces) et il est multiplié par 2,7 à
# chaque achat : 20, 54, 146, 394... Le Shopper est toujours là aussi (TypeSalle.avec_shopper).
# Le décor (jarre percée, filets d'eau) est dessiné par BassinDanaides.
extends StaticBody3D

const TITRE: String = "The Lover"
const COULEUR_SOIN: Color = Color(0.35, 1.0, 0.55)
const COULEUR_ECLAT: Color = Color(1.0, 0.62, 0.78)
const SCENE_ECLABOUSSURE: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
## Son geste quand il donne à boire (celui du lien d'amour).
const ANIMATION_DON: String = "Lien"
const DUREE_DON: float = 1.6
## Il flotte au-dessus de l'eau : hauteur (m), et ampleur de son balancement.
const HAUTEUR_VOL: float = 0.62
const BALANCEMENT: float = 0.07

## La part des PV max rendue à chaque achat.
@export_range(0.0, 1.0) var part_soignee: float = 0.15
## Le premier prix, monde par monde (les mondes suivants gardent le dernier).
@export var prix_par_monde: Array[int] = [20, 30, 40, 50]
## Le prix est multiplié par ce nombre à chaque achat.
@export var hausse_par_achat: float = 2.7
## La boîte de dialogue (interface/boite_dialogue.tscn).
@export var scene_dialogue: PackedScene
## Son modèle 3D : celui du compagnon The Lover (donnees/modeles/the_lover.tres).
@export var modele: DescriptionModele

var dialogue: BoiteDialogue = null
var anime: ModeleAnime = null
var achats: int = 0
# Vrai si la boîte de dialogue ouverte propose de boire (son 1er choix).
var achat_propose: bool = false
var temps: float = 0.0

@onready var interaction: Interactif = $Interaction
@onready var support: Node3D = $Modele


func _ready() -> void:
	# Un lieu de repos : M le Maudit ne surgit pas ici (comme dans une salle à fontaine).
	add_to_group(&"fontaines")
	interaction.interagi.connect(_parler)
	anime = PersonnageAntichambre.habiller(support, modele)


func _process(delta: float) -> void:
	temps += delta
	support.position.y = HAUTEUR_VOL + BALANCEMENT * sin(temps * 1.9)
	if anime != null:
		anime.mettre_a_jour(delta, 0.0)


# Le prix de la prochaine gorgée.
func prix() -> int:
	if prix_par_monde.is_empty():
		return 0
	var partie := get_tree().get_first_node_in_group(&"partie")
	var monde := int(partie.get(&"index_monde")) if partie != null else 0
	var premier := prix_par_monde[clampi(monde, 0, prix_par_monde.size() - 1)]
	return roundi(premier * pow(hausse_par_achat, achats))


# Les PV rendus par une gorgée (arrondis : c'est ce qui est écrit).
func soin(joueur: Joueur) -> int:
	return roundi(joueur.points_de_vie.maximum * part_soignee)


func _parler() -> void:
	var joueur := _joueur()
	if joueur == null or scene_dialogue == null:
		return
	if dialogue == null:
		dialogue = scene_dialogue.instantiate() as BoiteDialogue
		dialogue.personnage = modele
		add_child(dialogue)
	var message := "Les Danaïdes versent l'eau sans fin. Bois, et repose-toi.\n"
	if achats > 0:
		message = "Encore une gorgée ? Son prix monte à chaque fois.\n"
	var choix := PackedStringArray(["Boire (%d 🪙)" % prix(), "Plus tard"])
	achat_propose = true
	if joueur.points_de_vie.actuels >= joueur.points_de_vie.maximum:
		message = "Tu n'as aucune blessure. Garde ton or, et reviens si tu as mal."
		achat_propose = false
	elif joueur.statuts.bloque_les_soins():
		message = "Un mal t'empêche de guérir. Attends qu'il passe."
		achat_propose = false
	else:
		message += "+%d PV contre %d 🪙 (tu en as %d)." % [soin(joueur), prix(), joueur.or_possede]
		if joueur.or_possede < prix():
			message += "\nReviens quand tu auras assez d'or."
			achat_propose = false
	if not achat_propose:
		choix = PackedStringArray(["Plus tard"])
	dialogue.montrer(TITRE, message, choix, _quand_choisi)


func _quand_choisi(choix: int) -> void:
	if not achat_propose or choix != 0:
		return
	var joueur := _joueur()
	if joueur == null or joueur.est_mort or not joueur.depenser_or(prix()):
		return
	achats += 1
	var rendu := joueur.soigner(soin(joueur), true)
	if rendu > 0.0:
		ChiffreDegats.afficher(joueur, rendu, COULEUR_SOIN)
	if anime != null:
		anime.jouer_action(ANIMATION_DON, DUREE_DON)
	# L'eau saute du bassin jusqu'au héros.
	EffetPonctuel.creer(SCENE_ECLABOUSSURE, get_parent(),
		support.global_position + Vector3.UP * 0.3, 1.5)
	EffetPonctuel.creer(SCENE_ECLABOUSSURE, joueur.get_parent(),
		joueur.global_position + Vector3.UP * 0.9, 1.7)
	EffetPonctuel.creer(SCENE_ECLAT, joueur.get_parent(),
		joueur.global_position + Vector3.UP * 0.9, 1.8, COULEUR_ECLAT)


func _joueur() -> Joueur:
	for noeud in get_tree().get_nodes_in_group(&"joueur"):
		if noeud is Joueur:
			return noeud as Joueur
	return null
