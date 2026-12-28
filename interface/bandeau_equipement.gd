# bandeau_equipement.gd
# Le haut du menu du maître d'armes (étape 586, idée 1 du 28/12/2026) : TOUT l'équipement du joueur,
# toujours visible. Une rangée avec les armes, puis six cases : les 3 coups du combo, l'attaque
# chargée, la spéciale et le sort de départ. La case choisie est en or ; la liste, à côté ou
# dessous, montre ce qu'on peut y mettre.
# Étape 589 : un cadre d'or, avec le mot « Combo » dans son trait, réunit les 3 coups, et une petite
# flèche mène de l'un au suivant (en or si le suivant a un coup, éteinte s'il est vide).
# Il montre et prévient, sans rien décider : arme_touchee, case_touchee (voir MenuArmes).
class_name BandeauEquipement
extends VBoxContainer

signal arme_touchee(arme: Arme)
signal case_touchee(index: int)

const TITRES: Array[String] = ["Coup 1", "Coup 2", "Coup 3", "Chargée", "Spéciale", "Sort"]
const COLONNES: int = 3
const ECART: int = 12
## Entre deux rangées, il faut la place du cadre du combo et de son titre.
const ECART_RANGEES: int = 18
const ECART_CASES: int = 16
const NOMBRE_DE_COUPS: int = 3
const TITRE_COMBO: String = "Combo"
## Ce qui est écrit dans une case sans rien.
const CASE_VIDE: String = "Vide"
## Le cadre du combo : sa distance aux cases, l'arrondi de ses coins, l'épaisseur de son trait.
const MARGE_CADRE: float = 6.0
const ARRONDI_CADRE: float = 20.0
const TRAIT_CADRE: float = 2.0
## La petite flèche entre deux coups : sa largeur et sa demi-hauteur.
const TAILLE_FLECHE := Vector2(4.5, 5.0)
const HAUTEUR_ARME: float = 44.0
const HAUTEUR_CASE: float = 66.0
## Une arme verrouillée reste lisible, mais éteinte.
const TEINTE_VERROUILLEE := Color(1.0, 1.0, 1.0, 0.5)

var armes := HBoxContainer.new()
var grille := GridContainer.new()
var cases: Array[Button] = []
var titres: Array[Label] = []
var noms: Array[Label] = []
# Une arme -> son bouton.
var boutons_armes: Dictionary = {}
# Les coups du combo qui ont vraiment un coup (faux = case vide), et l'éclat du cadre.
var remplies: Array[bool] = [false, false, false]
var eclat: float = 1.0


func _init() -> void:
	add_theme_constant_override("separation", ECART_RANGEES)
	armes.add_theme_constant_override("separation", ECART)
	add_child(armes)
	grille.columns = COLONNES
	grille.add_theme_constant_override("h_separation", ECART)
	grille.add_theme_constant_override("v_separation", ECART_CASES)
	add_child(grille)
	# (Le cadre suit les cases : il est redessiné dès qu'elles changent de place.)
	sort_children.connect(queue_redraw)
	grille.sort_children.connect(queue_redraw)
	for index in TITRES.size():
		_ajouter_une_case(index)


## Crée un bouton par arme (une seule fois : ensuite, montrer() les met à jour).
func preparer(liste: Array[Arme]) -> void:
	if not boutons_armes.is_empty():
		return
	for arme in liste:
		var bouton := _creer_bouton(HAUTEUR_ARME)
		bouton.text = arme.nom
		bouton.pressed.connect(func() -> void: arme_touchee.emit(arme))
		armes.add_child(bouton)
		boutons_armes[arme] = bouton


## Écrit l'équipement : l'arme regardée, le contenu des six cases (dans l'ordre de TITRES) et la
## case choisie (-1 = aucune).
func montrer(arme_regardee: Arme, contenus: Array[String], choisie: int) -> void:
	for arme: Arme in boutons_armes:
		var bouton := boutons_armes[arme] as Button
		bouton.set_pressed_no_signal(arme == arme_regardee)
		var debloquee := Progression.est_debloque_contenu(arme)
		bouton.self_modulate = Color.WHITE if debloquee else TEINTE_VERROUILLEE
		if arme == arme_regardee:
			eclat = 1.0 if debloquee else TEINTE_VERROUILLEE.a
	for index in NOMBRE_DE_COUPS:
		remplies[index] = contenus[index] != CASE_VIDE
	queue_redraw()
	for index in cases.size():
		noms[index].text = contenus[index]
		var en_or := index == choisie
		cases[index].set_pressed_no_signal(en_or)
		# (Du noir sur l'or, du clair sur le verre.)
		titres[index].add_theme_color_override(
			"font_color", StyleVerre.SOMBRE if en_or else StyleVerre.TEXTE_DOUX)
		noms[index].add_theme_color_override(
			"font_color", StyleVerre.SOMBRE if en_or else StyleVerre.TEXTE)


# Le cadre du combo et ses flèches, derrière les cases (dans l'espace qui les entoure).
func _draw() -> void:
	var cadre := Rect2(grille.position + cases[0].position, cases[0].size)
	cadre = cadre.merge(Rect2(
		grille.position + cases[NOMBRE_DE_COUPS - 1].position, cases[NOMBRE_DE_COUPS - 1].size))
	if cadre.size.x < 1.0:
		return
	var dore := Color(StyleVerre.DORE, eclat)
	_dessiner_le_cadre(cadre.grow(MARGE_CADRE), dore)
	for index in NOMBRE_DE_COUPS - 1:
		var case_du_coup := cases[index]
		var milieu := grille.position + case_du_coup.position + Vector2(
			case_du_coup.size.x + ECART * 0.5, case_du_coup.size.y * 0.5)
		var pointe := milieu + Vector2(TAILLE_FLECHE.x * 0.5, 0.0)
		var fleche := PackedVector2Array([
			pointe - TAILLE_FLECHE, pointe, pointe + Vector2(-TAILLE_FLECHE.x, TAILLE_FLECHE.y),
		])
		var allumee := remplies[index] and remplies[index + 1]
		draw_polyline(fleche, dore if allumee else Color(dore, 0.3 * eclat), TRAIT_CADRE, true)


# Un trait d'or aux coins ronds, ouvert en haut, au milieu, pour laisser passer le mot « Combo ».
func _dessiner_le_cadre(cadre: Rect2, dore: Color) -> void:
	var police := get_theme_font(&"font", &"CarteCategorie")
	var taille := get_theme_font_size(&"font_size", &"CarteCategorie")
	var largeur := police.get_string_size(TITRE_COMBO, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
	var milieu := cadre.get_center().x
	var ouverture := largeur * 0.5 + 7.0
	var tour := PackedVector2Array([Vector2(milieu + ouverture, cadre.position.y)])
	var coins: Array[Vector2] = [
		Vector2(cadre.end.x, cadre.position.y), cadre.end,
		Vector2(cadre.position.x, cadre.end.y), cadre.position,
	]
	for i in coins.size():
		# (Le centre de l'arrondi est vers l'intérieur du cadre.)
		var vers_dedans := (cadre.get_center() - coins[i]).sign() * ARRONDI_CADRE
		for pas in 9:
			var angle := PI * 0.5 * (i - 1 + pas / 8.0)
			tour.append(coins[i] + vers_dedans + Vector2.from_angle(angle) * ARRONDI_CADRE)
	tour.append(Vector2(milieu - ouverture, cadre.position.y))
	draw_polyline(tour, dore, TRAIT_CADRE, true)
	# Le mot est posé au milieu du trait, à mi-hauteur de ses lettres.
	draw_string(police, Vector2(milieu - largeur * 0.5, cadre.position.y + taille * 0.33), TITRE_COMBO,
		HORIZONTAL_ALIGNMENT_LEFT, -1, taille, dore)


func _ajouter_une_case(index: int) -> void:
	var bouton := _creer_bouton(HAUTEUR_CASE)
	bouton.pressed.connect(func() -> void: case_touchee.emit(index))
	grille.add_child(bouton)
	cases.append(bouton)
	# Deux textes dans le bouton : ce qu'est la case, et ce qu'elle contient.
	var pile := VBoxContainer.new()
	pile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
	pile.alignment = BoxContainer.ALIGNMENT_CENTER
	pile.add_theme_constant_override("separation", -3)
	pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bouton.add_child(pile)
	var titre := Label.new()
	titre.theme_type_variation = &"CarteCategorie"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.text = TITRES[index]
	pile.add_child(titre)
	titres.append(titre)
	var nom := Label.new()
	nom.theme_type_variation = &"CarteNom"
	nom.add_theme_font_size_override("font_size", 16)
	nom.add_theme_constant_override("line_spacing", -4)
	nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# (Pas de « … » pour un nom trop long : Godot ne lui laisserait alors qu'une seule ligne.)
	nom.max_lines_visible = 2
	pile.add_child(nom)
	noms.append(nom)


# Les boutons d'une rangée se partagent toute la largeur, à parts égales.
func _creer_bouton(hauteur: float) -> Button:
	var bouton := Button.new()
	bouton.theme_type_variation = &"SousOnglet"
	bouton.toggle_mode = true
	bouton.custom_minimum_size.y = hauteur
	bouton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bouton.clip_text = true
	return bouton
