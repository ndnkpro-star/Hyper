# images_chargement.gd
# L'image montrée pendant les chargements (étape 459, demande du 22/12/2026) : un vrai moment du
# jeu, photographié en pleine action (systemes/verification/photographe.gd), avec son nom et une
# phrase utile. Elle est posée dans le Rideau, sous le texte « Chargement… ».
# - Chaque scène a deux photos : pour l'écran debout et pour l'écran couché (IMAGES).
# - On les voit dans le désordre, sans revoir la même tant qu'elles ne sont pas toutes passées.
# - Seule la photo montrée est en mémoire : elle est lue quand le rideau se ferme, oubliée quand il
#   s'ouvre.
class_name ImagesChargement
extends Control

const DOSSIER: String = "res://interface/chargement/"
## Chaque scène : le nom de ses fichiers, son titre, et une phrase courte.
## Jamais de scène de l'Horlogerie ni du Cirque ici (demande du 23/12/2026).
const SCENES: Array[Array] = [
	["blaster", "Blaster", "5 charges de Plasma : ton 3e coup tire un rayon de feu."],
	["tempete_de_fuego", "Tempête de fuego", "Un coup de vent sur un ennemi qui a 10 Brûlures."],
	["loup_garou", "Le loup-garou", "Quand il inspire, sors vite de son souffle de givre."],
	["boule_de_feu", "Boule de feu", "Elle explose et projette tous ceux qu'elle touche."],
	["kirin", "Kirin", "Le nuage avale tes orbes d'eau, puis foudroie la salle."],
	["soleil", "Embrasement", "Au niveau 3, le soleil avale les Brûlures de la salle."],
	["roi_des_cendres", "Le Roi des cendres", "Attire sa charge contre un mur : il s'assomme."],
	["ruee_d_orage", "Ruée d'orage", "Fonce, et emporte le premier ennemi avec toi."],
	["taijutsu", "Taijutsu", "L'Uppercut céleste envoie l'ennemi dans les airs."],
]
## Deux rideaux qui se suivent d'aussi près (s) montrent la même image (du hub à la 1re salle :
## celui du jeu, puis celui de la partie).
const MEME_IMAGE: float = 3.0
## À l'entrée d'un monde, on la voit au moins ce temps (s), même si tout est déjà prêt.
const DUREE_MINIMUM: float = 1.8

# Les scènes pas encore vues (leurs numéros), celle qu'on montre, quand elle est apparue, et quand
# on l'a vue pour la dernière fois (en millisecondes depuis le début du jeu).
static var _a_voir: Array[int] = []
static var _numero: int = -1
static var _apparue: int = 0
static var _vue: int = -1000000

var photo := TextureRect.new()
var titre := Label.new()
var phrase := Label.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	photo.set_anchors_preset(Control.PRESET_FULL_RECT)
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Elle remplit tout l'écran, sans se déformer : ce qui dépasse est coupé.
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(photo)
	add_child(_creer_l_ombre())
	add_child(_creer_les_textes())


# Le bas de l'image est assombri, pour lire les textes.
func _creer_l_ombre() -> TextureRect:
	var degrade := Gradient.new()
	degrade.set_color(0, Color(0.0, 0.0, 0.0, 0.0))
	degrade.set_color(1, Color(0.0, 0.0, 0.0, 0.88))
	var texture := GradientTexture2D.new()
	texture.gradient = degrade
	texture.fill_to = Vector2(0.0, 1.0)
	texture.width = 8
	texture.height = 128
	var ombre := TextureRect.new()
	ombre.texture = texture
	ombre.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ombre.stretch_mode = TextureRect.STRETCH_SCALE
	ombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ombre.set_anchors_preset(Control.PRESET_FULL_RECT)
	ombre.anchor_top = 0.58
	return ombre


func _creer_les_textes() -> VBoxContainer:
	var pile := VBoxContainer.new()
	pile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pile.offset_left = 24.0
	pile.offset_right = -24.0
	# Au-dessus du mot « Chargement… ».
	pile.offset_bottom = -92.0
	pile.alignment = BoxContainer.ALIGNMENT_END
	pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titre.theme_type_variation = &"Titre"
	phrase.theme_type_variation = &"SousTitre"
	for texte: Label in [titre, phrase]:
		texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pile.add_child(texte)
	return pile


## Montre une image (la même que tout à l'heure si on l'a vue il y a un instant). Faux : il n'y en a
## pas (le serveur de la coop, sans écran) ; le rideau reste noir.
func montrer() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var maintenant := Time.get_ticks_msec()
	if _numero < 0 or maintenant - _vue > MEME_IMAGE * 1000.0:
		_choisir()
		_apparue = maintenant
	_vue = maintenant
	var scene := SCENES[_numero]
	var sorte := "_debout" if size.y > size.x else "_couche"
	var chemin := DOSSIER + str(scene[0]) + sorte + ".jpg"
	if not ResourceLoader.exists(chemin):
		return false
	photo.texture = load(chemin) as Texture2D
	titre.text = str(scene[1])
	phrase.text = str(scene[2])
	visible = true
	return true


## Oublie l'image (elle ne prend plus de mémoire).
func oublier() -> void:
	if visible:
		_vue = Time.get_ticks_msec()
	visible = false
	photo.texture = null


## Le temps (s) qu'il faut encore attendre pour qu'on ait bien vu l'image (0 : pas d'image).
func reste_a_voir() -> float:
	if not visible:
		return 0.0
	return maxf(DUREE_MINIMUM - (Time.get_ticks_msec() - _apparue) / 1000.0, 0.0)


# Tire la scène suivante, comme une bille dans un sac : on le remplit quand il est vide.
static func _choisir() -> void:
	if _a_voir.is_empty():
		for i in SCENES.size():
			_a_voir.append(i)
		_a_voir.shuffle()
		# Pas deux fois de suite la même, au moment où l'on remplit le sac.
		if _a_voir.back() == _numero:
			_a_voir.reverse()
	_numero = _a_voir.pop_back()
