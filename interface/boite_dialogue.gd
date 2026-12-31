# boite_dialogue.gd
# Une boîte de dialogue simple : un titre, un message, et des boutons de choix.
# Utilisée par le Parieur (pierre-feuille-ciseaux) et par le trésor de Midas.
# montrer(titre, message, choix, rappel) : le jeu se met en pause et la boîte s'affiche ;
# quand on appuie sur un bouton, elle se ferme et « rappel » est appelé avec le numéro du
# choix (0 pour le premier). Le rappel peut aussitôt remontrer la boîte (étape suivante).
# Sur un écran étroit, la boîte est moins large et on peut la faire défiler du doigt.
# montrer_un_moment(titre, message, duree, rappel) : sans bouton, elle se ferme toute seule après
# « duree » secondes (étape 642 : la carte gagnante du Parieur, avant le combat).
# Étape 492 : si un personnage parle (« personnage », ou « formes » s'il n'a pas de modèle 3D),
# il est montré en 3D et animé à gauche de son texte (PortraitDialogue).
# Étape 494 (style « Verre ») : la boîte de celui qui parle est alors en bas de l'écran, lui dépasse
# au-dessus d'elle, et on voit bien le jeu derrière ; deux ou trois réponses courtes sont côte à
# côte. Sans personnage, la boîte reste au milieu, sur un fond plus sombre.
class_name BoiteDialogue
extends CanvasLayer

# Largeur du contenu, au plus (seul, puis avec un personnage) ; et la place prise par les marges
# (panneau + écran).
const LARGEUR_MAX: float = 560.0
const LARGEUR_MAX_PERSONNAGE: float = 660.0
const MARGES: float = 80.0
## Au-delà de ce nombre de lettres, c'est une liste à lire (le bestiaire de Zango) : elle prend
## toute la largeur, sans portrait.
const TEXTE_LONG: int = 280

## Le fond sombre derrière la boîte : quand quelqu'un parle, sinon.
const FORCE_FOND_PERSONNAGE: float = 0.3
const FORCE_FOND: float = 0.8
## Des réponses côte à côte : au plus tant, et la place d'une lettre et des bords d'un bouton.
const REPONSES_COTE_A_COTE: int = 3
const LARGEUR_LETTRE: float = 10.5
const BORDS_BOUTON: float = 40.0

## Qui parle : la fiche de son modèle 3D (vide = personne, seulement du texte)...
var personnage: DescriptionModele = null
## ... ou ses formes simples, s'il n'a pas de modèle.
var formes: Array[Node3D] = []
var portrait := PortraitDialogue.new()
# La fonction à appeler quand un choix est fait.
var rappel: Callable = Callable()

@onready var boite: VBoxContainer = $Defilement/Marges/Centre/Panneau/Boite
@onready var titre: Label = $Defilement/Marges/Centre/Panneau/Boite/Haut/Paroles/Titre
@onready var message: Label = $Defilement/Marges/Centre/Panneau/Boite/Haut/Paroles/Message
@onready var fond: FondNuit = $Fond
@onready var marges: MarginContainer = $Defilement/Marges
@onready var liste_choix: BoxContainer = $Defilement/Marges/Centre/Panneau/Boite/Choix


func _ready() -> void:
	visible = false
	var haut := titre.get_parent().get_parent()
	haut.add_child(portrait)
	haut.move_child(portrait, 0)


func montrer(
	texte_titre: String, texte_message: String, choix: PackedStringArray, quand_choisi: Callable
) -> void:
	rappel = quand_choisi
	titre.text = texte_titre
	message.text = texte_message
	if texte_message.length() > TEXTE_LONG:
		portrait.arreter()
	else:
		portrait.montrer(personnage, formes, texte_message)
	_placer_la_boite(portrait.visible)
	var cote := HORIZONTAL_ALIGNMENT_LEFT if portrait.visible else HORIZONTAL_ALIGNMENT_CENTER
	titre.horizontal_alignment = cote
	message.horizontal_alignment = cote
	for ancien in liste_choix.get_children():
		liste_choix.remove_child(ancien)
		ancien.queue_free()
	for i in choix.size():
		var bouton := Button.new()
		bouton.text = choix[i]
		bouton.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bouton.custom_minimum_size = Vector2(0, 50)
		bouton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# De une à deux réponses : la première est la plus attendue, elle est en or.
		if i == 0 and choix.size() <= 2:
			bouton.theme_type_variation = &"BoutonPrincipal"
		bouton.add_theme_font_size_override("font_size", 19)
		# bind() : le bouton saura quel numéro de choix il est.
		bouton.pressed.connect(_choisir.bind(i))
		liste_choix.add_child(bouton)
	liste_choix.vertical = not _tiennent_cote_a_cote(choix)
	if not Reseau.choix_sans_pause():
		get_tree().paused = true
	visible = true
	if liste_choix.get_child_count() > 0:
		(liste_choix.get_child(0) as Button).grab_focus.call_deferred()


# Un message sans réponse : on le lit, puis la boîte se ferme et « quand_fini » est appelé. (Le jeu
# est en pause : ce minuteur-là, non.)
func montrer_un_moment(
	texte_titre: String, texte_message: String, duree: float, quand_fini: Callable
) -> void:
	# unbind(1) : quand_fini ne reçoit pas de numéro de choix, puisqu'il n'y en a pas.
	var a_la_fin := quand_fini.unbind(1)
	montrer(texte_titre, texte_message, PackedStringArray(), a_la_fin)
	await get_tree().create_timer(duree).timeout
	# (La boîte a peut-être servi à autre chose entre-temps.)
	if visible and rappel == a_la_fin:
		_choisir(0)


# Celui qui parle : la boîte en bas de l'écran, large. Personne : au milieu.
func _placer_la_boite(quelqu_un: bool) -> void:
	var maximum := LARGEUR_MAX_PERSONNAGE if quelqu_un else LARGEUR_MAX
	boite.custom_minimum_size.x = minf(maximum, Ecran.largeur() - MARGES)
	marges.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END if quelqu_un \
		else Control.SIZE_EXPAND_FILL
	fond.force = FORCE_FOND_PERSONNAGE if quelqu_un else FORCE_FOND


func _tiennent_cote_a_cote(choix: PackedStringArray) -> bool:
	if choix.size() < 2 or choix.size() > REPONSES_COTE_A_COTE:
		return false
	var place := boite.custom_minimum_size.x / choix.size() - 10.0
	for texte in choix:
		if texte.length() * LARGEUR_LETTRE + BORDS_BOUTON > place:
			return false
	return true


# Un choix est fait : la boîte se ferme, puis on prévient qui l'a ouverte. Si elle n'a pas
# été remontrée entre-temps, le jeu reprend (à la fin de l'image, pour que l'appui sur le
# bouton ne déclenche rien d'autre).
func _choisir(index: int) -> void:
	visible = false
	var a_appeler := rappel
	rappel = Callable()
	if a_appeler.is_valid():
		a_appeler.call(index)
	if not visible:
		portrait.arreter()
		get_tree().set_deferred("paused", false)
