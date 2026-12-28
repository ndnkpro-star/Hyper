# loterie.gd
# La salle de la Loterie (étape 200, demande du 05/12/2026) : un forain et sa grande roue.
# Elle apparaît une fois par monde (voir partie.gd, « type_loterie »). Le joueur a UN tirage
# gratuit : il parle au forain, la roue tourne, puis s'arrête sur un lot :
# - un bonus général (Vigueur, Puissance, Agilité ou Concentration), 1 à 3 fois ;
# - 2 niveaux (les montées de niveau habituelles, avec leurs choix) ;
# - 300 pièces d'or ;
# - un trésor de Midas (le coffre apparaît à la place de la roue) ;
# - le « Super bingo » : 5 améliorations générales à choisir, l'une après l'autre (étape 213) ;
# - « Choix supplémentaire » : 3 relances de la boutique du Shopper, pour cette partie ;
# - « Carte de fidélité » : les objets du Shopper coûtent 30 % moins cher, pour cette partie.
# Étape 519 (demande du 24/12/2026) : le tirage est un vrai numéro de théâtre. Les rideaux s'ouvrent
# quand le héros approche ; dès que la roue part, la salle s'éteint, la caméra s'avance, les
# projecteurs s'allument (SpectacleLoterie) ; puis le lot s'affiche en grand, sous une pluie d'or.
# Après le tirage, les rideaux se ferment et le théâtre descend sous la scène.
extends Node3D

# Les sortes de lots de la roue.
enum Lot { BONUS, NIVEAUX, OR, MIDAS, SUPER_BINGO, RELANCES, FIDELITE, ESSENCE }

const TITRE: String = "Le forain"
## Les couleurs des parts de la roue (une par lot, dans l'ordre) : des pierres précieuses.
const COULEURS: Array[Color] = [
	Color(0.74, 0.08, 0.14), Color(0.1, 0.36, 0.72), Color(0.06, 0.5, 0.34),
	Color(0.46, 0.16, 0.66), Color(0.82, 0.38, 0.06), Color(0.04, 0.46, 0.54),
	Color(0.68, 0.1, 0.42), Color(0.2, 0.22, 0.66), Color(0.72, 0.52, 0.08),
	Color(0.3, 0.46, 0.1), Color(0.5, 0.24, 0.12),
]
## Les rideaux s'ouvrent quand le héros est à moins de cette distance (en mètres).
const DISTANCE_RIDEAUX: float = 7.5
## Le temps de fêter le lot avant de le donner (en secondes).
const DUREE_FETE: float = 2.0

## Les bonus généraux de la roue (une part chacun) : Vigueur, Puissance, Agilité, Concentration.
@export var bonus_generaux: Array[Bonus] = []
## Un bonus général tombe de 1 à ce nombre de fois.
@export var prises_max_bonus: int = 3
## Niveaux gagnés avec la part « niveaux ».
@export var nombre_niveaux: int = 2
## Pièces d'or de la part « or ».
@export var or_gagne: int = 300
## Essence de la part « Essence » (étape 578).
@export var essence_gagnee: int = 300
## « Super bingo » : nombre d'améliorations générales à choisir.
@export var nombre_bingo: int = 5
## « Choix supplémentaire » : relances de la boutique du Shopper gagnées (pour la partie).
@export var relances_boutique: int = 3
## « Carte de fidélité » : part du prix en moins chez le Shopper (0,3 = -30 %), pour la partie.
## Une 2e carte réduit encore les prix (-30 % du nouveau prix).
@export_range(0.0, 0.9) var reduction_fidelite: float = 0.3
## Le trésor de Midas (niveaux/commun/coffre_midas.tscn).
@export var scene_coffre_midas: PackedScene
## La boîte de dialogue (interface/boite_dialogue.tscn).
@export var scene_dialogue: PackedScene
## Le modèle 3D du forain : le mage, en costume rouge et or (donnees/modeles/forain.tres).
@export var modele: DescriptionModele

# Les lots de la roue : { "genre", "bonus", "icone", "nom", "detail", "couleur" }.
var lots: Array[Dictionary] = []
var dialogue: BoiteDialogue = null
var anime: ModeleAnime = null
var tirage_fait: bool = false
# La salle qui s'éteint, la caméra, le héros figé (seulement pendant un tirage).
var spectacle: SpectacleLoterie = null

@onready var roue: RoueLoterie = $Roue
@onready var interaction: Interactif = $Forain/Interaction


func _ready() -> void:
	_preparer_lots()
	roue.remplir(lots)
	interaction.interagi.connect(_parler)
	# Le modèle 3D se pose dans le nœud « Modele » ; la forme simple est alors cachée.
	var support := $Forain/Modele as Node3D
	anime = ModeleAnime.creer(support, modele)
	if anime != null:
		for enfant in support.get_children():
			if enfant != anime:
				(enfant as Node3D).visible = false


func _process(delta: float) -> void:
	if anime != null:
		anime.mettre_a_jour(delta, 0.0)
	# Trois coups, lever de rideau.
	if not tirage_fait and roue.theatre != null and not roue.theatre.ouvert:
		var joueur := get_tree().get_first_node_in_group(&"joueur") as Node3D
		if joueur != null and joueur.global_position.distance_to(global_position) < DISTANCE_RIDEAUX:
			roue.lever_les_rideaux()


# La liste des lots : un par bonus général, puis les niveaux, l'or, le trésor de Midas,
# le Super bingo, les relances de la boutique et la carte de fidélité.
func _preparer_lots() -> void:
	for bonus in bonus_generaux:
		if bonus != null:
			lots.append({
				"genre": Lot.BONUS, "bonus": bonus, "icone": bonus.icone,
				"nom": bonus.nom,
			})
	lots.append({
		"genre": Lot.NIVEAUX, "icone": "⭐",
		"nom": "%d niveaux" % nombre_niveaux,
	})
	lots.append({
		"genre": Lot.OR, "icone": "🪙", "nom": "%d pièces d'or" % or_gagne,
	})
	lots.append({
		"genre": Lot.ESSENCE, "icone": "💎", "nom": "%d Essence" % essence_gagnee,
	})
	if scene_coffre_midas != null:
		lots.append({
			"genre": Lot.MIDAS, "icone": "👑", "nom": "Un trésor de Midas",
		})
	lots.append({
		"genre": Lot.SUPER_BINGO, "icone": "🎰",
		"nom": "SUPER BINGO",
		"detail": "%d améliorations générales à choisir" % nombre_bingo,
	})
	lots.append({
		"genre": Lot.RELANCES, "icone": "🔄",
		"nom": "Choix supplémentaire",
		"detail": "%d relances chez le Shopper" % relances_boutique,
	})
	var pourcentage := roundi(reduction_fidelite * 100.0)
	lots.append({
		"genre": Lot.FIDELITE, "icone": "🎫",
		"nom": "Carte de fidélité",
		"detail": "-%d %% chez le Shopper" % pourcentage,
	})
	for i in lots.size():
		lots[i]["couleur"] = COULEURS[i % COULEURS.size()]


func _parler() -> void:
	if tirage_fait or scene_dialogue == null:
		return
	if dialogue == null:
		dialogue = scene_dialogue.instantiate() as BoiteDialogue
		dialogue.personnage = modele
		add_child(dialogue)
	# Étape 259 : un message court (le nom du lot s'affiche en grand quand il tombe).
	var message := "Approchez ! Un tirage GRATUIT de la grande roue !\n" \
		+ "Bonus, niveaux, 🪙, 💎, trésor de Midas, SUPER BINGO... Un seul tirage !"
	var choix := PackedStringArray(["Tourner la roue !", "Plus tard"])
	dialogue.montrer(TITRE, message, choix, _quand_choisi)


func _quand_choisi(choix: int) -> void:
	if choix != 0 or tirage_fait:
		return
	tirage_fait = true
	interaction.actif = false
	# La boîte de dialogue relance le jeu à la fin de cette image : on attend l'image suivante.
	await get_tree().process_frame
	spectacle = SpectacleLoterie.commencer(roue)
	await get_tree().create_timer(SpectacleLoterie.DUREE_ENTREE, false).timeout
	# Le forain lance la roue d'un grand geste.
	if anime != null:
		anime.jouer_action("Spellcast_Long")
	var index := randi_range(0, lots.size() - 1)
	var lot := lots[index]
	# Un bonus général tombe plusieurs fois d'un coup : on tire ce nombre tout de suite.
	lot["nombre"] = randi_range(1, prises_max_bonus)
	roue.tourner(index)
	await roue.arretee
	roue.celebrer(index)
	# (En coop, le lot est donné tout de suite : pas de grand titre par-dessus la fenêtre de choix.)
	if not (Reseau.en_coop() and _ouvre_un_choix(lot)):
		spectacle.annoncer(_annonce(lot), str(lot.get("detail", "La Loterie")))
	if anime != null:
		anime.jouer_action("Cheer")
	# En coop, personne n'est figé : on donne le lot tout de suite (la salle peut changer).
	if Reseau.en_coop():
		_donner_lot(lot)
	await get_tree().create_timer(DUREE_FETE, false).timeout
	await spectacle.attendre_la_fin_du_titre()
	spectacle.finir()
	if not Reseau.en_coop():
		_donner_lot(lot)
	var lieu := roue.global_position
	await roue.disparaitre()
	# Le trésor de Midas apparaît à la place de la roue.
	if lot["genre"] == Lot.MIDAS and scene_coffre_midas != null:
		EffetPonctuel.creer(
			LanceurSort.SCENE_ECLAT_LANCER, get_parent(), lieu + Vector3(0.0, 1.0, 0.4), 3.0,
			RoueLoterie.COULEUR_OR
		)
		var coffre := scene_coffre_midas.instantiate() as Node3D
		get_parent().add_child(coffre)
		coffre.global_position = lieu + Vector3(0.0, 0.0, 0.4)


# Le nom du lot, en grand sur l'écran.
func _annonce(lot: Dictionary) -> String:
	if lot["genre"] == Lot.BONUS:
		return "%s × %d" % [lot["nom"], lot["nombre"]]
	return str(lot["nom"])


# Ce lot ouvre-t-il une fenêtre où l'on choisit des cartes ?
func _ouvre_un_choix(lot: Dictionary) -> bool:
	return lot["genre"] == Lot.SUPER_BINGO or lot["genre"] == Lot.NIVEAUX


# Le lot tiré : on le donne au joueur.
func _donner_lot(lot: Dictionary) -> void:
	var joueur := get_tree().get_first_node_in_group(&"joueur") as Joueur
	var hud := get_tree().get_first_node_in_group(&"hud") as Hud
	if joueur == null:
		return
	match lot["genre"]:
		Lot.BONUS:
			var bonus := lot["bonus"] as Bonus
			for i in int(lot["nombre"]):
				joueur.appliquer_bonus(bonus)
		Lot.NIVEAUX:
			# L'expérience des prochains niveaux : la jauge garde ce qu'elle avait déjà.
			var experience := joueur.experience
			var montant := 0.0
			for i in nombre_niveaux:
				montant += experience.necessaire_au_niveau(experience.niveau + i)
			experience.gagner(montant)
			# Coop : l'expérience est commune, les autres joueurs la reçoivent aussi.
			Reseau.partager_experience(montant)
		Lot.OR:
			joueur.gagner_or(or_gagne)
		Lot.ESSENCE:
			joueur.gagner_essence(essence_gagnee)
			Progression.sauvegarder()
		Lot.SUPER_BINGO:
			if hud != null:
				hud.offrir_bonus_general(nombre_bingo, "🎰 Super bingo !")
		Lot.RELANCES:
			joueur.relances_boutique += relances_boutique
		Lot.FIDELITE:
			joueur.facteur_prix_boutique *= 1.0 - reduction_fidelite
