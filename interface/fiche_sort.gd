# fiche_sort.gd
# Les niveaux 2 et 3 d'un sort (étape 533, demande du 24/12/2026) : la fenêtre qui s'ouvre chez le
# maître d'armes quand on reste appuyé sur un sort. Un niveau que le joueur n'a jamais eu pendant
# une partie reste vide, avec « ??? » au milieu (voir NiveauxDeSort).
# FicheSort.ouvrir(menu, sort, decrire) : « decrire » écrit la ligne de chiffres d'un sort.
# On la ferme avec le bouton, en touchant à côté, ou avec Échap (B à la manette).
class_name FicheSort
extends CanvasLayer

const LARGEUR_MAX: float = 560.0
const MARGES: float = 88.0
const HAUTEUR_INCONNU: float = 116.0
const INCONNU: String = "???"

var sort: Sort = null
var decrire := Callable()
var avant: Control = null
var _panneau := PanelContainer.new()
var _boite := VBoxContainer.new()
var _bouton := Button.new()


static func ouvrir(menu: Node, le_sort: Sort, comment_decrire: Callable) -> FicheSort:
	var fiche := FicheSort.new()
	fiche.sort = le_sort
	fiche.decrire = comment_decrire
	# (Ce qui avait le focus, au clavier ou à la manette, le retrouve ensuite.)
	fiche.avant = menu.get_viewport().gui_get_focus_owner()
	menu.add_child(fiche)
	return fiche


func _init() -> void:
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fond := FondNuit.new()
	fond.gui_input.connect(_quand_touche_a_cote)
	add_child(fond)
	var defilement := ScrollContainer.new()
	defilement.set_anchors_preset(Control.PRESET_FULL_RECT)
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# (Un appui traverse jusqu'au fond : à côté du panneau, il ferme la fenêtre ; dessus, on peut
	# faire défiler la fenêtre du doigt.)
	defilement.mouse_filter = Control.MOUSE_FILTER_PASS
	fond.add_child(defilement)
	var centre := CenterContainer.new()
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.size_flags_vertical = Control.SIZE_EXPAND_FILL
	centre.mouse_filter = Control.MOUSE_FILTER_PASS
	defilement.add_child(centre)
	_panneau.mouse_filter = Control.MOUSE_FILTER_PASS
	centre.add_child(_panneau)
	_boite.add_theme_constant_override("separation", 10)
	_panneau.add_child(_boite)


func _ready() -> void:
	_boite.custom_minimum_size.x = minf(LARGEUR_MAX, Ecran.largeur() - MARGES)
	_remplir()
	_bouton.text = "Fermer"
	_bouton.theme_type_variation = &"BoutonPrincipal"
	_bouton.custom_minimum_size = Vector2(180, 46)
	_bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bouton.pressed.connect(fermer)
	_boite.add_child(_bouton)
	_bouton.grab_focus.call_deferred(Ecran.tactile)


# Ce que montre la fenêtre, au-dessus du bouton (FenetreCoup met autre chose à la place).
func _remplir() -> void:
	var titre := Label.new()
	titre.theme_type_variation = &"Titre"
	titre.add_theme_font_size_override("font_size", 30)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.text = sort.nom_avec_icone()
	_boite.add_child(titre)
	var version := sort.niveau_suivant
	var rang := 0
	while version != null:
		_ajouter_un_niveau(version, rang)
		version = version.niveau_suivant
		rang += 1


func fermer() -> void:
	if is_instance_valid(avant) and avant.is_inside_tree():
		avant.grab_focus.call_deferred(Ecran.tactile)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		fermer()


func _quand_touche_a_cote(event: InputEvent) -> void:
	var clic := event as InputEventMouseButton
	if clic == null or not clic.pressed or clic.button_index != MOUSE_BUTTON_LEFT:
		return
	if not _panneau.get_global_rect().has_point(clic.global_position):
		fermer()


# Le titre du niveau, puis ce qu'il apporte ; ou un espace vide, « ??? » au milieu.
func _ajouter_un_niveau(version: Sort, rang: int) -> void:
	var section := Label.new()
	section.theme_type_variation = &"Section"
	section.text = "Niveau %d" % version.niveau
	_boite.add_child(section)
	if not NiveauxDeSort.deja_eu(version):
		_boite.add_child(_espace_inconnu())
		return
	var carte := CarteChoix.new()
	carte.custom_minimum_size.x = _boite.custom_minimum_size.x
	carte.choisissable = false
	carte.remplir("", version.icone, version.nom, version.description_amelioration, version.couleur)
	carte.ajouter_ligne(str(decrire.call(version)))
	_boite.add_child(carte)
	carte.animer_apparition(rang)


func _espace_inconnu() -> PanelContainer:
	var espace := PanelContainer.new()
	espace.custom_minimum_size = Vector2(_boite.custom_minimum_size.x, HAUTEUR_INCONNU)
	espace.add_theme_stylebox_override(
		"panel", BoiteVerre.new(CarteChoix.ARRONDI, CarteChoix.MARGES))
	var texte := Label.new()
	texte.theme_type_variation = &"Titre"
	texte.add_theme_font_size_override("font_size", 34)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte.text = INCONNU
	texte.modulate.a = 0.6
	espace.add_child(texte)
	return espace
