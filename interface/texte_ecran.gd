# texte_ecran.gd
# Un GRAND TEXTE posé sur l'écran, par-dessus le jeu (étape 409, la mise en scène du Marché noir).
# Quatre façons de s'en servir (fonctions « static », sur la classe) :
# - TexteEcran.titre(...) : un titre de cinéma qui TRAVERSE l'écran (il arrive de la droite,
#   s'arrête au milieu, repart à gauche), avec un sous-titre, une bande sombre derrière lui, et
#   deux bandes noires en haut et en bas de l'écran (comme au cinéma) ;
# - TexteEcran.choc(...) : un mot ÉNORME qui frappe l'écran (« BREAK ! ») puis s'efface ;
# - TexteEcran.eclat(...) : quelques mots dorés qui s'ouvrent au-dessus du héros sur un fin trait
#   d'or, et s'envolent aussitôt (« Esquive parfaite », étape 617) ;
# - TexteEcran.compteur(...) : un texte qui reste (« 23 / 50 ») : on le change avec changer(),
#   et on l'enlève avec fermer().
# Les tailles de police sont FIXES (deux tailles : écran étroit ou large) : une taille qui
# changerait sans cesse garderait ses lettres en mémoire (voir CLAUDE.md, étape 325). Pour
# agrandir un texte, on change son « scale ».
# Les animations suivent le temps RÉEL (set_ignore_time_scale) : le ralenti (Ressenti) ne les
# ralentit pas. Tout est construit en code.
# Étape 562 : quand un menu met le jeu en pause (pause, choix d'une carte), le texte se CACHE : il
# ne reste plus figé par-dessus. Il revient ensuite. (Une scène qui veut l'afficher pendant la
# pause, comme la colère d'un boss, lui donne le mode PROCESS_MODE_ALWAYS : il n'est pas concerné.)
class_name TexteEcran
extends CanvasLayer

## Au-dessus du HUD, sous les boîtes de dialogue (6) et le rideau (90).
const COUCHE: int = 5
const TAILLE_TITRE: int = 72
const TAILLE_TITRE_ETROIT: int = 46
const TAILLE_SOUS_TITRE: int = 30
const TAILLE_SOUS_TITRE_ETROIT: int = 22
const TAILLE_CHOC: int = 120
const TAILLE_CHOC_ETROIT: int = 84
const TAILLE_COMPTEUR: int = 76
const TAILLE_COMPTEUR_ETROIT: int = 58
## Les bandes noires « cinéma » : cette part de la hauteur de l'écran, en haut et en bas.
const PART_BANDES: float = 0.1
## La hauteur normale d'un titre sur l'écran (0 = en haut, 1 = en bas).
const HAUTEUR_TITRE: float = 0.42
## La hauteur d'un éclat (au-dessus du héros, qui est au milieu de l'écran).
const HAUTEUR_ECLAT: float = 0.27
## De combien la bande sombre dépasse du titre et de son sous-titre (pixels).
const MARGE_BANDE: float = 24.0

# Le dernier éclat : un nouveau prend sa place (jamais deux l'un sur l'autre).
static var _dernier_eclat: TexteEcran = null

var fond := Control.new()
var boite := VBoxContainer.new()
var texte := Label.new()
var sous_titre := Label.new()
# Un fin trait d'or entre le titre et son sous-titre, qui s'efface aux deux bouts.
var trait_dore := TextureRect.new()
var bande_milieu := ColorRect.new()
var bande_haut := ColorRect.new()
var bande_bas := ColorRect.new()


# Un titre qui traverse l'écran (« duree » : le temps où il reste immobile au milieu ; « hauteur » :
# sa place, 0 = en haut de l'écran, 1 = en bas).
static func titre(depuis: Node, principal: String, second: String, couleur: Color,
		duree: float, hauteur: float = HAUTEUR_TITRE) -> TexteEcran:
	var ecran := _creer(depuis, principal, couleur, _taille(TAILLE_TITRE, TAILLE_TITRE_ETROIT))
	if ecran == null:
		return null
	ecran.sous_titre.text = second
	ecran.sous_titre.visible = not second.is_empty()
	ecran.trait_dore.visible = ecran.sous_titre.visible
	ecran.boite.anchor_top = hauteur
	ecran.boite.anchor_bottom = hauteur
	ecran._traverser(duree)
	return ecran


# Un mot énorme qui frappe l'écran, tremble un peu, puis s'efface.
static func choc(depuis: Node, principal: String, couleur: Color) -> TexteEcran:
	var ecran := _creer(depuis, principal, couleur, _taille(TAILLE_CHOC, TAILLE_CHOC_ETROIT))
	if ecran == null:
		return null
	ecran._frapper()
	return ecran


# Quelques mots qui s'ouvrent au-dessus du héros, et s'envolent en moins d'une seconde.
static func eclat(depuis: Node, principal: String, couleur: Color) -> TexteEcran:
	if is_instance_valid(_dernier_eclat):
		_dernier_eclat.queue_free()
	_dernier_eclat = _creer(depuis, principal, couleur, _taille(TAILLE_TITRE, TAILLE_TITRE_ETROIT))
	if _dernier_eclat != null:
		_dernier_eclat._s_ouvrir()
	return _dernier_eclat


# Un texte qui reste, à « hauteur » (0 = en haut de l'écran, 0,5 = au milieu).
static func compteur(depuis: Node, principal: String, couleur: Color, hauteur: float) -> TexteEcran:
	var ecran := _creer(depuis, principal, couleur, _taille(TAILLE_COMPTEUR, TAILLE_COMPTEUR_ETROIT))
	if ecran == null:
		return null
	ecran.boite.anchor_top = hauteur
	ecran.boite.anchor_bottom = hauteur
	ecran.boite.modulate.a = 0.0
	ecran._animation().tween_property(ecran.boite, "modulate:a", 1.0, 0.3)
	return ecran


# Change le texte du compteur, avec un petit battement (et sa couleur, si elle est donnée).
func changer(nouveau: String, couleur: Color = Color.TRANSPARENT) -> void:
	if nouveau == texte.text:
		return
	texte.text = nouveau
	if couleur.a > 0.0:
		texte.add_theme_color_override("font_color", couleur)
	texte.scale = Vector2.ONE * 1.18
	_animation().tween_property(texte, "scale", Vector2.ONE, 0.18)


# Le jeu se met en pause, ou reprend (Godot prévient chaque nœud qui s'arrête avec lui).
func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_PAUSED:
		visible = false
	elif quoi == NOTIFICATION_UNPAUSED:
		visible = true


# Le compteur s'efface, puis disparaît.
func fermer() -> void:
	var animation := _animation()
	animation.tween_property(boite, "modulate:a", 0.0, 0.35)
	animation.tween_callback(queue_free)


static func _taille(large: int, etroit: int) -> int:
	return etroit if Ecran.est_etroit() else large


static func _creer(depuis: Node, principal: String, couleur: Color, taille: int) -> TexteEcran:
	if depuis == null or not depuis.is_inside_tree():
		return null
	var ecran := TexteEcran.new()
	ecran._construire(principal, couleur, taille)
	depuis.get_tree().root.add_child(ecran)
	return ecran


func _construire(principal: String, couleur: Color, taille: int) -> void:
	layer = COUCHE
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	for bande in [bande_haut, bande_bas, bande_milieu]:
		(bande as ColorRect).color = Color(0.0, 0.0, 0.0, 0.0)
		(bande as ColorRect).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(bande as ColorRect).visible = false
		fond.add_child(bande)
	# La boîte des textes : toute la largeur, centrée sur sa ligne (au milieu de l'écran).
	boite.anchor_left = 0.0
	boite.anchor_right = 1.0
	boite.anchor_top = HAUTEUR_TITRE
	boite.anchor_bottom = HAUTEUR_TITRE
	boite.grow_vertical = Control.GROW_DIRECTION_BOTH
	boite.alignment = BoxContainer.ALIGNMENT_CENTER
	boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fond.add_child(boite)
	_regler_label(texte, principal, couleur, taille, 14)
	boite.add_child(texte)
	_preparer_le_trait()
	_regler_label(sous_titre, "", StyleVerre.SOUS_TITRE,
		_taille(TAILLE_SOUS_TITRE, TAILLE_SOUS_TITRE_ETROIT), 8)
	sous_titre.visible = false
	boite.add_child(sous_titre)
	# Le texte grandit et rétrécit autour de son centre.
	texte.resized.connect(func() -> void: texte.pivot_offset = texte.size / 2.0)


func _preparer_le_trait() -> void:
	var degrade := Gradient.new()
	degrade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	degrade.colors = PackedColorArray(
		[Color(StyleVerre.DORE, 0.0), StyleVerre.DORE, Color(StyleVerre.DORE, 0.0)])
	var image := GradientTexture1D.new()
	image.gradient = degrade
	trait_dore.texture = image
	trait_dore.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trait_dore.custom_minimum_size = Vector2(_taille(520, 340), 2.0)
	trait_dore.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	trait_dore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trait_dore.visible = false
	boite.add_child(trait_dore)


func _regler_label(label: Label, contenu: String, couleur: Color, taille: int,
		contour: int) -> void:
	label.text = contenu
	label.theme_type_variation = &"Titre"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	label.add_theme_color_override("font_outline_color", StyleVerre.HALO)
	label.add_theme_constant_override("outline_size", contour)


func _animation() -> Tween:
	return create_tween().set_ignore_time_scale(true)


# Le titre arrive de la droite (0,4 s), reste « duree » secondes, et repart à gauche (0,4 s).
# Derrière lui, une bande sombre ; en haut et en bas, les bandes noires du cinéma.
func _traverser(duree: float) -> void:
	var taille_ecran := fond.get_viewport_rect().size
	var hauteur_bandes := taille_ecran.y * PART_BANDES
	_poser_bande(bande_haut, 0.0, 0.0, -hauteur_bandes, 0.0)
	_poser_bande(bande_bas, 1.0, 1.0, 0.0, hauteur_bandes)
	_poser_bande(bande_milieu, boite.anchor_top, boite.anchor_top, 0.0, 0.0)
	boite.resized.connect(_etendre_la_bande)
	_etendre_la_bande()
	bande_haut.position.y = -hauteur_bandes
	bande_bas.position.y = taille_ecran.y
	var animation := _animation().set_parallel(true)
	animation.tween_property(bande_haut, "color:a", 1.0, 0.3)
	animation.tween_property(bande_haut, "position:y", 0.0, 0.3)
	animation.tween_property(bande_bas, "color:a", 1.0, 0.3)
	animation.tween_property(bande_bas, "position:y", taille_ecran.y - hauteur_bandes, 0.3)
	animation.tween_property(bande_milieu, "color:a", 0.55, 0.3)
	boite.position.x = taille_ecran.x
	animation.tween_property(boite, "position:x", 0.0, 0.4) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animation.chain().tween_interval(duree)
	animation.chain().tween_property(boite, "position:x", -taille_ecran.x, 0.4) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	animation.tween_property(bande_milieu, "color:a", 0.0, 0.4)
	animation.tween_property(bande_haut, "color:a", 0.0, 0.4)
	animation.tween_property(bande_bas, "color:a", 0.0, 0.4)
	animation.chain().tween_callback(queue_free)


# La bande sombre dépasse un peu des textes, en haut et en bas (sa hauteur n'est connue qu'une fois
# les textes rangés).
func _etendre_la_bande() -> void:
	var moitie := boite.size.y / 2.0 + MARGE_BANDE
	bande_milieu.offset_top = -moitie
	bande_milieu.offset_bottom = moitie


func _poser_bande(bande: ColorRect, haut: float, bas: float, decalage_haut: float,
		decalage_bas: float) -> void:
	bande.visible = true
	bande.anchor_left = 0.0
	bande.anchor_right = 1.0
	bande.anchor_top = haut
	bande.anchor_bottom = bas
	bande.offset_top = decalage_haut
	bande.offset_bottom = decalage_bas
	bande.color = Color(0.0, 0.0, 0.0, 0.0)


# Le trait d'or s'ouvre du milieu vers les bords, les mots se posent dessus ; puis tout s'envole.
func _s_ouvrir() -> void:
	boite.anchor_top = HAUTEUR_ECLAT
	boite.anchor_bottom = HAUTEUR_ECLAT
	trait_dore.visible = true
	trait_dore.pivot_offset = trait_dore.custom_minimum_size / 2.0
	trait_dore.scale = Vector2(0.0, 1.0)
	texte.scale = Vector2.ONE * 1.35
	texte.modulate.a = 0.0
	var animation := _animation().set_parallel(true)
	animation.tween_property(texte, "modulate:a", 1.0, 0.12)
	animation.tween_property(texte, "scale", Vector2.ONE, 0.28) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animation.tween_property(trait_dore, "scale:x", 1.0, 0.3) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	animation.chain().tween_interval(0.45)
	animation.chain().tween_property(boite, "modulate:a", 0.0, 0.3)
	animation.tween_property(boite, "position:y", -26.0, 0.3).as_relative()
	animation.tween_property(trait_dore, "scale:x", 1.4, 0.3)
	animation.chain().tween_callback(queue_free)


# Le mot arrive énorme, se pose d'un coup, tremble, reste un instant, puis grossit en s'effaçant.
func _frapper() -> void:
	boite.anchor_top = 0.38
	boite.anchor_bottom = 0.38
	texte.scale = Vector2.ONE * 2.6
	texte.modulate.a = 0.0
	var animation := _animation()
	animation.tween_property(texte, "scale", Vector2.ONE, 0.16) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	animation.parallel().tween_property(texte, "modulate:a", 1.0, 0.1)
	for i in 4:
		var ecart := 10.0 * (1.0 - i / 4.0)
		animation.tween_property(texte, "position:x", ecart if i % 2 == 0 else -ecart, 0.04)
	animation.tween_property(texte, "position:x", 0.0, 0.04)
	animation.tween_interval(0.55)
	animation.tween_property(texte, "scale", Vector2.ONE * 1.4, 0.35)
	animation.parallel().tween_property(texte, "modulate:a", 0.0, 0.35)
	animation.tween_callback(queue_free)
