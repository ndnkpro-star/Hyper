class_name CarteChoix
extends PanelContainer
## Une carte de l'écran de choix (montée de niveau, trésor, boutique) : la catégorie,
## un médaillon rond avec l'emoji, le nom, la description et des lignes en plus.
## Aussi utilisée en liste : Collectionneuse, maître d'armes (coups, sorts), menu Pause
## (« choisissable » faux : une fiche à lire ; « rendre_compacte() » : plus petite).
## Elle apparaît en fondu en grossissant, grossit un peu quand on la survole (ou
## qu'elle a le focus, au clavier ou à la manette), et un reflet de lumière la traverse.
## Elle envoie « pressed » quand on la choisit (clic, toucher, Espace ou A).
## Élastique (étape 489) : elle s'écrase sous le doigt et rebondit quand on la relâche ; une fois
## choisie à l'écran de choix, elle vole vers le héros (VolDeCarte).
## Étape 494 (style « Verre ») : une plaque de verre fumé (BoiteVerre), où la couleur de l'élément
## entre par la gauche ; un cercle fin de cette couleur autour de l'emoji ; un cadre et une lueur
## d'or quand elle est choisie. Assez large, tous ses textes sont à droite de l'emoji ; étroite
## (plusieurs cartes côte à côte), la description passe dessous (_ranger).
## Étape 620 : toutes les cartes ont une parure (ParureCarte : cadre fin aux coins creusés, petites
## pierres) ; « precieuse » (un objet rare) lui donne celle d'un orfèvre (ParurePrecieuse).
## « barree » (un objet retiré, chez le Voyageur D.D) : une grosse croix rouge en travers.
## Ses textes viennent du thème : CarteCategorie, CarteNom, CarteTexte et CartePrix.

## Envoyé quand on choisit la carte (jamais quand elle est éteinte).
signal pressed
## Étape 533, si « appui_long_actif » : on est resté appuyé dessus (ou clic droit, ou la touche du
## sort), même éteinte. L'appui ne la choisit alors pas.
signal appui_long

## Taille du médaillon rond de l'emoji (en pixels), et dans une carte compacte.
const TAILLE_MEDAILLON: float = 78.0
const TAILLE_MEDAILLON_ETROITE: float = 58.0
const TAILLE_MEDAILLON_COMPACTE: float = 46.0
## À partir de cette largeur (en pixels), les textes sont à droite de l'emoji.
const LARGEUR_EN_LIGNE: float = 340.0
## Arrondi des coins, et marges à l'intérieur (carte normale, carte compacte).
const ARRONDI: int = 16
const MARGES := Vector2(18.0, 16.0)
const MARGES_COMPACTES := Vector2(14.0, 11.0)
## La lueur d'or autour de la carte choisie.
const LUEUR := Color(StyleVerre.DORE, 0.4)
## Au-delà de ce déplacement (en pixels) entre l'appui et le relâchement,
## c'est un glissement (pour faire défiler la liste), pas un choix.
const DEPLACEMENT_MAX: float = 16.0
## Le temps (s) à rester appuyé pour un appui long.
const DUREE_APPUI_LONG: float = 0.42
## Grossissement de la carte survolée ou sélectionnée, et au plus fort d'une « fête ».
const ECHELLE_ACTIVE: float = 1.035
const ECHELLE_FETE: float = 1.08
## Écrasée sous le doigt (largeur, hauteur), et les durées de l'écrasement et du rebond.
const ECHELLE_APPUI: Vector2 = Vector2(0.965, 0.92)
const DUREE_APPUI: float = 0.07
const DUREE_REBOND: float = 0.45
## Taille de départ de la carte quand elle apparaît.
const ECHELLE_DEPART: float = 0.86
## Durées des animations (en secondes, en temps réel : voir set_ignore_time_scale).
const DUREE_APPARITION: float = 0.34
const ECART_APPARITION: float = 0.09
const DUREE_SURVOL: float = 0.12
const DUREE_REFLET: float = 0.6
## Le reflet de lumière : sa largeur (en pixels) et sa couleur (très transparente).
const LARGEUR_REFLET: float = 70.0
## Un bout du reflet plus petit que cela (pixels carrés) ne se voit pas : on ne le dessine pas.
const AIRE_MIN_REFLET: float = 4.0
const COULEUR_REFLET: Color = Color(1.0, 0.95, 0.8, 0.09)
## La croix rouge d'une carte barrée : sa couleur, l'épaisseur de ses traits, leur retrait (pixels).
const COULEUR_CROIX: Color = Color(0.93, 0.16, 0.16, 0.95)
const EPAISSEUR_CROIX: float = 11.0
const RETRAIT_CROIX: float = 18.0
## Le cerne noir des textes posés sur la croix.
const CONTOUR_BARRE: int = 7
const NOIR_BARRE: Color = Color(0.05, 0.02, 0.03, 0.95)
## La largeur d'un texte avant que la carte soit rangée à l'écran (pixels). Sans elle, il serait
## coupé lettre par lettre en attendant : beaucoup de mémoire pour rien (étape 634).
const LARGEUR_DE_DEPART: float = 300.0
## Teinte d'une carte éteinte (déjà achetée, pas assez d'or).
const TEINTE_ETEINTE: Color = Color(0.62, 0.6, 0.66)

## La dernière carte choisie, n'importe où dans le jeu (lue par VolDeCarte ; peut être supprimée).
static var derniere_choisie: Control = null
static var _etiquette: StyleBoxFlat = null

## Vrai : la carte ne peut pas être choisie (elle est grisée).
var disabled: bool = false:
	set(valeur):
		disabled = valeur
		_mettre_a_jour_apparence()
## Faux : la carte n'est qu'une fiche à lire (pas grisée, mais ni survol, ni focus, ni choix).
var choisissable: bool = true:
	set(valeur):
		choisissable = valeur
		focus_mode = Control.FOCUS_ALL if valeur else Control.FOCUS_NONE
		_mettre_a_jour_apparence()
## Vrai : la carte est « la choisie » (arme équipée, sort de départ...) : cadre lumineux.
var choisie: bool = false:
	set(valeur):
		choisie = valeur
		_mettre_a_jour_apparence()
## Vrai : une carte précieuse (un objet rare), avec sa parure d'or animée.
var precieuse: bool = false:
	set(valeur):
		precieuse = valeur
		_verre.haut = ParurePrecieuse.VERRE_HAUT if valeur else StyleVerre.VERRE_HAUT
		_verre.bas = ParurePrecieuse.VERRE_BAS if valeur else StyleVerre.VERRE_BAS
		if valeur:
			_nom.add_theme_color_override("font_color", ParurePrecieuse.OR_CLAIR)
		else:
			_nom.remove_theme_color_override("font_color")
		set_process(valeur)
		_mettre_a_jour_apparence()
## Vrai : la carte est barrée d'une grosse croix rouge (étape 628), juste derrière ses textes,
## cernés de noir : on lit toujours le nom de l'objet, pour savoir lequel remettre.
var barree: bool = false:
	set(valeur):
		barree = valeur
		if valeur and _croix == null:
			_croix = Control.new()
			_croix.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_croix.draw.connect(_dessiner_la_croix)
			add_child(_croix)
			move_child(_croix, _boite.get_index())
		if _croix != null:
			_croix.visible = valeur
		for etiquette: Control in [_categorie, _nom, _texte]:
			if valeur:
				etiquette.add_theme_constant_override("outline_size", CONTOUR_BARRE)
				etiquette.add_theme_color_override("font_outline_color", NOIR_BARRE)
			else:
				etiquette.remove_theme_constant_override("outline_size")
				etiquette.remove_theme_color_override("font_outline_color")
		_mettre_a_jour_apparence()
var appui_long_actif: bool = false
## Couleur principale de la carte (élément, sort...) et 2e couleur (élément combiné).
var couleur: Color = Color.WHITE
var couleur_bis: Color = Color(0, 0, 0, 0)

var _boite: VBoxContainer = VBoxContainer.new()
## L'emoji et les textes à sa droite.
var _ligne: HBoxContainer = HBoxContainer.new()
var _cote: VBoxContainer = VBoxContainer.new()
var _categorie: Label = Label.new()
var _medaillon: Control = Control.new()
var _icone: Label = Label.new()
var _nom: Label = Label.new()
var _texte: RichTextLabel = RichTextLabel.new()
var _lignes: VBoxContainer = VBoxContainer.new()
## Un appui (clic ou toucher) a commencé sur la carte, et où.
var _appui: bool = false
var _numero_appui: int = 0
var _position_doigt := Vector2.ZERO
var _position_appui: Vector2 = Vector2.ZERO
var _survolee: bool = false
var _active: bool = false
var _anim_echelle: Tween
var _anim_reflet: Tween
## Avancement du reflet qui traverse la carte (0 → 1) ; -1 = pas de reflet.
var _reflet: float = -1.0
var _compacte: bool = false
## La croix rouge (créée la première fois qu'on barre la carte).
var _croix: Control = null
## Le verre de la carte.
var _verre := BoiteVerre.new(ARRONDI, MARGES)


func _init() -> void:
	add_theme_stylebox_override("panel", _verre)
	focus_mode = Control.FOCUS_ALL
	# « Pass » : la carte reçoit la souris, puis la laisse au ScrollContainer parent
	# (on peut faire défiler la liste en glissant le doigt sur une carte).
	mouse_filter = Control.MOUSE_FILTER_PASS
	_boite.add_theme_constant_override("separation", 8)
	_boite.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_boite)
	_ligne.add_theme_constant_override("separation", 16)
	_boite.add_child(_ligne)
	_medaillon.custom_minimum_size = Vector2.ONE * TAILLE_MEDAILLON
	_medaillon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_medaillon.draw.connect(_dessiner_medaillon)
	_ligne.add_child(_medaillon)
	_icone.set_anchors_preset(Control.PRESET_FULL_RECT)
	_icone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_medaillon.add_child(_icone)
	_cote.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cote.alignment = BoxContainer.ALIGNMENT_CENTER
	_cote.add_theme_constant_override("separation", 3)
	_ligne.add_child(_cote)
	_categorie.theme_type_variation = &"CarteCategorie"
	_categorie.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cote.add_child(_categorie)
	_nom.theme_type_variation = &"CarteNom"
	_nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cote.add_child(_nom)
	_texte.theme_type_variation = &"CarteTexte"
	_texte.bbcode_enabled = true
	_texte.fit_content = true
	_texte.scroll_active = false
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cote.add_child(_texte)
	_lignes.add_theme_constant_override("separation", 2)
	_cote.add_child(_lignes)
	for texte: Control in [_categorie, _nom, _texte]:
		texte.size.x = LARGEUR_DE_DEPART
	# Seule la carte reçoit la souris : ce qu'elle contient la laisse passer.
	for controle: Control in [_boite, _ligne, _cote, _medaillon, _texte, _lignes]:
		controle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# (Seule une carte précieuse s'anime sans arrêt.)
	set_process(false)


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()
		_medaillon.queue_redraw()


## Écrit le contenu de la carte. « icone » : un emoji (vide = pas de médaillon).
## « couleur_bis » (facultative) : la 2e couleur d'un élément combiné.
func remplir(
	categorie: String, icone: String, nom: String, texte: String,
	couleur_carte: Color, couleur_carte_bis: Color = Color(0, 0, 0, 0)
) -> void:
	couleur = couleur_carte
	couleur_bis = couleur_carte_bis
	_categorie.text = categorie
	# La catégorie prend la couleur de la carte, éclaircie pour bien se lire sur le fond sombre.
	_categorie.add_theme_color_override("font_color", couleur.lerp(Color.WHITE, 0.2))
	_nom.text = nom
	_texte.text = StyleVerre.nombres_en_or(texte)
	_texte.visible = not texte.is_empty()
	_icone.text = icone
	_medaillon.visible = not icone.is_empty()
	_categorie.visible = not categorie.is_empty()
	_medaillon.queue_redraw()
	_verre.teinte = Color(couleur, 1.0)
	_verre.teinte_bis = couleur_bis
	_ranger()
	_mettre_a_jour_apparence()


## Ajoute une ligne sous la description (prérequis, prix...), avec une variation du thème.
func ajouter_ligne(texte: String, variation: StringName = &"Explication") -> void:
	var etiquette := Label.new()
	etiquette.theme_type_variation = variation
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.size.x = LARGEUR_DE_DEPART
	etiquette.text = texte
	_lignes.add_child(etiquette)


## Ajoute une barre d'avancement (ex. un exploit : 37 sur 100), avec son texte à droite.
func ajouter_barre(valeur: float, maximum: float, texte: String) -> void:
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 10)
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var barre := ProgressBar.new()
	barre.max_value = maximum
	barre.value = valeur
	barre.show_percentage = false
	barre.custom_minimum_size.y = 10
	barre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne.add_child(barre)
	var etiquette := Label.new()
	etiquette.theme_type_variation = &"Explication"
	etiquette.text = texte
	ligne.add_child(etiquette)
	_lignes.add_child(ligne)


## Ajoute une rangée d'étiquettes sous la description (étape 585 : ce qu'un coup fait à l'ennemi,
## « À terre », « Brise »...). Rien si la liste est vide.
func ajouter_etiquettes(noms: PackedStringArray) -> void:
	if noms.is_empty():
		return
	var rangee := HFlowContainer.new()
	rangee.add_theme_constant_override("h_separation", 6)
	rangee.add_theme_constant_override("v_separation", 4)
	rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for nom in noms:
		var cadre := PanelContainer.new()
		cadre.add_theme_stylebox_override("panel", _fond_des_etiquettes())
		cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var texte := Label.new()
		texte.theme_type_variation = &"CarteCategorie"
		texte.add_theme_color_override("font_color", StyleVerre.DORE)
		texte.text = nom
		cadre.add_child(texte)
		rangee.add_child(cadre)
	ajouter_noeud(rangee)


## Ajoute ce qu'on veut sous la description (ex. une rangée de boutons).
func ajouter_noeud(noeud: Control) -> void:
	_lignes.add_child(noeud)


# Le fond des étiquettes : un voile d'or aux bouts ronds (le même pour toutes).
static func _fond_des_etiquettes() -> StyleBoxFlat:
	if _etiquette == null:
		_etiquette = StyleBoxFlat.new()
		_etiquette.bg_color = Color(StyleVerre.DORE, 0.13)
		_etiquette.border_color = Color(StyleVerre.DORE, 0.34)
		_etiquette.set_border_width_all(1)
		_etiquette.set_corner_radius_all(11)
		_etiquette.content_margin_left = 9.0
		_etiquette.content_margin_right = 9.0
		_etiquette.content_margin_top = 1.0
		_etiquette.content_margin_bottom = 2.0
	return _etiquette


## Une carte plus petite, pour les longues listes (menu Pause, coups du maître d'armes).
func rendre_compacte() -> void:
	_compacte = true
	_nom.add_theme_font_size_override("font_size", 18)
	for sorte: String in ["normal_font_size", "bold_font_size"]:
		_texte.add_theme_font_size_override(sorte, 15)
	_ligne.add_theme_constant_override("separation", 12)
	_cote.add_theme_constant_override("separation", 1)
	_verre.content_margin_left = MARGES_COMPACTES.x
	_verre.content_margin_right = MARGES_COMPACTES.x
	_verre.content_margin_top = MARGES_COMPACTES.y
	_verre.content_margin_bottom = MARGES_COMPACTES.y
	_ranger()


## Fait apparaître la carte : fondu et léger grossissement, puis un reflet de lumière.
## « rang » : sa place dans la liste (0 = la première) ; chaque carte arrive « ecart »
## secondes après la précédente.
func animer_apparition(rang: int, ecart: float = ECART_APPARITION) -> void:
	var attente := ecart * rang
	modulate.a = 0.0
	var fondu := create_tween().set_ignore_time_scale(true)
	fondu.tween_property(self, "modulate:a", 1.0, DUREE_APPARITION * 0.6) \
		.from(0.0).set_delay(attente)
	_animer_echelle(_echelle_de_repos(), DUREE_APPARITION, attente, true)
	_lancer_reflet(attente + DUREE_APPARITION * 0.5)


## Une petite fête (ex. on vient de débloquer cette chose) : la carte gonfle, puis un reflet.
func celebrer() -> void:
	if _anim_echelle != null:
		_anim_echelle.kill()
	_anim_echelle = create_tween().set_ignore_time_scale(true)
	_anim_echelle.tween_property(self, "scale", Vector2.ONE * ECHELLE_FETE, 0.14) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_anim_echelle.tween_property(self, "scale", Vector2.ONE * _echelle_de_repos(), 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_lancer_reflet(0.08)


## La carte quitte l'écran de choix (elle vole vers le héros) : plus rien ne l'anime ni ne la
## touche, et elle garde son cadre lumineux.
func figer() -> void:
	for animation: Tween in [_anim_echelle, _anim_reflet]:
		if animation != null:
			animation.kill()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	choisissable = false
	choisie = true
	modulate.a = 1.0
	_placer_reflet(-1.0)


func _gui_input(event: InputEvent) -> void:
	var clic := event as InputEventMouseButton
	if clic != null:
		if clic.button_index == MOUSE_BUTTON_RIGHT and clic.pressed and appui_long_actif:
			appui_long.emit()
		if clic.button_index != MOUSE_BUTTON_LEFT:
			return
		if clic.pressed:
			_appui = true
			_position_appui = clic.global_position
			_position_doigt = clic.global_position
			_ecraser()
			_attendre_un_appui_long()
		elif _appui:
			# Relâché sur la carte, sans avoir glissé : c'est un choix.
			_appui = false
			_rebondir()
			var glisse := clic.global_position.distance_to(_position_appui) > DEPLACEMENT_MAX
			if not glisse and Rect2(Vector2.ZERO, size).has_point(clic.position):
				_choisir()
		# Pas de accept_event() : le ScrollContainer parent doit aussi recevoir l'appui.
		return
	var mouvement := event as InputEventMouseMotion
	if mouvement != null:
		_position_doigt = mouvement.global_position
		return
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		accept_event()
		_choisir()
	elif appui_long_actif and event.is_action_pressed("sort"):
		accept_event()
		appui_long.emit()


# Toujours appuyé au même endroit après DUREE_APPUI_LONG : c'est un appui long, plus un choix.
func _attendre_un_appui_long() -> void:
	if not appui_long_actif:
		return
	_numero_appui += 1
	var numero := _numero_appui
	await get_tree().create_timer(DUREE_APPUI_LONG, true, false, true).timeout
	if not _appui or numero != _numero_appui or not is_visible_in_tree():
		return
	if _position_doigt.distance_to(_position_appui) > DEPLACEMENT_MAX:
		return
	_appui = false
	_rebondir()
	appui_long.emit()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_ENTER_TREE:
			_mettre_a_jour_apparence()
		NOTIFICATION_MOUSE_ENTER:
			_survolee = true
			_mettre_a_jour_apparence()
		NOTIFICATION_MOUSE_EXIT:
			_survolee = false
			_mettre_a_jour_apparence()
		NOTIFICATION_FOCUS_ENTER, NOTIFICATION_FOCUS_EXIT:
			_mettre_a_jour_apparence()
		NOTIFICATION_SCROLL_BEGIN:
			# La liste défile sous le doigt : ce n'était pas un choix.
			if _appui:
				_rebondir()
			_appui = false
		NOTIFICATION_RESIZED:
			# La carte grossit depuis son centre.
			pivot_offset = size / 2.0


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	if precieuse:
		ParurePrecieuse.dessiner(self, size, ARRONDI, couleur, _compacte,
			Time.get_ticks_msec() / 1000.0, _milieu_du_medaillon())
	else:
		ParureCarte.dessiner(self, size, couleur, _compacte)
	_dessiner_reflet()


# Le milieu de l'emoji, vu de la carte (les grands rayons d'une carte rare partent de là).
func _milieu_du_medaillon() -> Vector2:
	return _boite.position + _ligne.position + _medaillon.position + _medaillon.size / 2.0


# La croix va d'un coin à l'autre. (Elle est posée comme les textes, dans les marges : on repart du
# vrai coin de la carte.) Un bord sombre la détache de tout ce qu'il y a dessous.
func _dessiner_la_croix() -> void:
	var coin := -_croix.position + Vector2.ONE * RETRAIT_CROIX
	var fin := -_croix.position + size - Vector2.ONE * RETRAIT_CROIX
	var barres := [
		[coin, fin], [Vector2(fin.x, coin.y), Vector2(coin.x, fin.y)],
	]
	for passe: Array in [[5.0, Color(0.1, 0.01, 0.02, 0.75)], [0.0, COULEUR_CROIX]]:
		var epaisseur := EPAISSEUR_CROIX + float(passe[0])
		for bouts: Array in barres:
			_croix.draw_line(bouts[0], bouts[1], passe[1], epaisseur, true)
			for bout: Vector2 in bouts:
				_croix.draw_circle(bout, epaisseur / 2.0, passe[1], true, -1.0, true)


# Le reflet : une bande de lumière en biais, qui traverse la carte de gauche à droite.
func _dessiner_reflet() -> void:
	if _reflet <= 0.0 or _reflet >= 1.0:
		return
	var pente := size.y * 0.45
	var x := lerpf(-LARGEUR_REFLET - pente, size.x, _reflet)
	var bande := PackedVector2Array([
		Vector2(x, size.y), Vector2(x + LARGEUR_REFLET, size.y),
		Vector2(x + LARGEUR_REFLET + pente, 0.0), Vector2(x + pente, 0.0),
	])
	var cadre := PackedVector2Array([
		Vector2(2.0, 2.0), Vector2(size.x - 2.0, 2.0),
		Vector2(size.x - 2.0, size.y - 2.0), Vector2(2.0, size.y - 2.0),
	])
	# On ne garde que la partie de la bande qui est sur la carte. Quand elle ne touche que le coin,
	# ce morceau n'est qu'un trait : Godot ne sait pas le dessiner (étape 499).
	for morceau: PackedVector2Array in Geometry2D.intersect_polygons(bande, cadre):
		if _aire(morceau) >= AIRE_MIN_REFLET:
			draw_colored_polygon(morceau, COULEUR_REFLET)


# La surface d'une forme sans creux (en pixels carrés).
func _aire(forme: PackedVector2Array) -> float:
	var total := 0.0
	for i in forme.size():
		total += forme[i].cross(forme[(i + 1) % forme.size()])
	return absf(total) / 2.0


func _choisir() -> void:
	if choisissable and not disabled:
		derniere_choisie = self
		pressed.emit()


# Sous le doigt, elle s'écrase ; relâchée, elle rebondit comme un ressort.
func _ecraser() -> void:
	if not choisissable or disabled:
		return
	if _anim_echelle != null:
		_anim_echelle.kill()
	_anim_echelle = create_tween().set_ignore_time_scale(true)
	_anim_echelle.tween_property(self, "scale", ECHELLE_APPUI * _echelle_de_repos(), DUREE_APPUI) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _rebondir() -> void:
	if not choisissable or disabled:
		return
	if _anim_echelle != null:
		_anim_echelle.kill()
	_anim_echelle = create_tween().set_ignore_time_scale(true)
	_anim_echelle.tween_property(self, "scale", Vector2.ONE * _echelle_de_repos(), DUREE_REBOND) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# Le cadre et la taille suivent l'état : normale, active (survol ou focus), choisie ou éteinte.
func _mettre_a_jour_apparence() -> void:
	# Au tactile, pas d'effet de survol (le doigt « survole » ce qu'il vient de toucher).
	# has_focus(true) : le focus donné sans le montrer (grab_focus(true)) ne compte pas.
	var survol := _survolee and not Ecran.tactile
	var focus_visible := has_focus(true)
	var active := choisissable and not disabled and (focus_visible or survol)
	# (Éteinte mais sélectionnée à la manette : le cadre d'or montre où l'on est.)
	if active or (disabled and focus_visible) or (choisie and not disabled):
		_verre.liserer(StyleVerre.DORE, 3, LUEUR, 18)
	elif barree:
		_verre.liserer(Color(COULEUR_CROIX, 0.8), 2)
	elif precieuse:
		_verre.liserer(StyleVerre.DORE, 3, ParurePrecieuse.LUEUR, 22)
	else:
		_verre.liserer(StyleVerre.LISERE)
	var teinte := TEINTE_ETEINTE if disabled else Color.WHITE
	modulate = Color(teinte, modulate.a)
	var main := choisissable and not disabled
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if main else Control.CURSOR_ARROW
	if active != _active:
		_active = active
		# Devant ses voisines, pour que sa lueur ne passe pas dessous.
		z_index = 1 if active else 0
		_animer_echelle(_echelle_de_repos(), DUREE_SURVOL)
		if active:
			_lancer_reflet()


# La taille de la carte quand rien ne l'anime : un peu plus grande si elle est active.
func _echelle_de_repos() -> float:
	return ECHELLE_ACTIVE if _active else 1.0


# Range les textes : tous à droite de l'emoji si la carte est assez large (ou compacte), sinon la
# description passe sous l'emoji et le nom.
func _ranger() -> void:
	var largeur := custom_minimum_size.x
	var en_ligne := _compacte or largeur <= 0.0 or largeur >= LARGEUR_EN_LIGNE
	var boite: VBoxContainer = _cote if en_ligne else _boite
	for morceau: Control in [_texte, _lignes]:
		if morceau.get_parent() != boite:
			morceau.get_parent().remove_child(morceau)
			boite.add_child(morceau)
	var taille := TAILLE_MEDAILLON if en_ligne else TAILLE_MEDAILLON_ETROITE
	if _compacte:
		taille = TAILLE_MEDAILLON_COMPACTE
	_medaillon.custom_minimum_size = Vector2.ONE * taille
	# (Trois tailles d'emoji seulement : chaque taille de police reste en mémoire.)
	var emoji := 40 if en_ligne else 30
	_icone.add_theme_font_size_override("font_size", 23 if _compacte else emoji)


# Le médaillon : un disque sombre, cerclé de la couleur de la carte (éclaircie), ou de ses deux
# couleurs pour un élément combiné.
func _dessiner_medaillon() -> void:
	var centre := _medaillon.size / 2.0
	var rayon := minf(centre.x, centre.y)
	_medaillon.draw_circle(centre, rayon, Color(StyleVerre.HALO, 0.4), true, -1.0, true)
	if precieuse:
		ParurePrecieuse.dessiner_medaillon(_medaillon, centre, rayon, Time.get_ticks_msec() / 1000.0)
	else:
		ParureCarte.dessiner_medaillon(_medaillon, centre, rayon, couleur)
	var cercle := Color.WHITE.lerp(Color(couleur, 1.0), 0.72)
	_medaillon.draw_arc(centre, rayon - 1.0, 0.0, TAU, 48, cercle, 2.0, true)
	if couleur_bis.a > 0.0:
		var autre := Color.WHITE.lerp(Color(couleur_bis, 1.0), 0.72)
		_medaillon.draw_arc(centre, rayon - 1.0, -PI / 2.0, PI / 2.0, 24, autre, 2.0, true)


# Fait passer la carte à la taille « cible » (« depuis_petite » : en partant de petite).
func _animer_echelle(cible: float, duree: float, attente := 0.0, depuis_petite := false) -> void:
	if _anim_echelle != null:
		_anim_echelle.kill()
	_anim_echelle = create_tween().set_ignore_time_scale(true)
	var etape := _anim_echelle.tween_property(self, "scale", Vector2.ONE * cible, duree)
	etape.set_delay(attente).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if depuis_petite:
		etape.from(Vector2.ONE * ECHELLE_DEPART)


# Lance le reflet de lumière (après « attente » secondes).
func _lancer_reflet(attente := 0.0) -> void:
	if _anim_reflet != null:
		_anim_reflet.kill()
	_anim_reflet = create_tween().set_ignore_time_scale(true)
	_anim_reflet.tween_method(_placer_reflet, 0.0, 1.0, DUREE_REFLET) \
		.set_delay(attente).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_anim_reflet.tween_callback(_placer_reflet.bind(-1.0))


func _placer_reflet(avancement: float) -> void:
	_reflet = avancement
	queue_redraw()
