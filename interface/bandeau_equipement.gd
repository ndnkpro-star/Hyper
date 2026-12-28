# bandeau_equipement.gd
# Le haut du menu du maître d'armes (étape 586, idée 1 du 28/12/2026) : TOUT l'équipement du joueur,
# toujours visible. Une rangée avec les armes, puis six cases : les 3 coups du combo, l'attaque
# chargée, la spéciale et le sort de départ. La case choisie est en or ; la liste, à côté ou
# dessous, montre ce qu'on peut y mettre.
# Il montre et prévient, sans rien décider : arme_touchee, case_touchee (voir MenuArmes).
class_name BandeauEquipement
extends VBoxContainer

signal arme_touchee(arme: Arme)
signal case_touchee(index: int)

const TITRES: Array[String] = ["Coup 1", "Coup 2", "Coup 3", "Chargée", "Spéciale", "Sort"]
const COLONNES: int = 3
const ECART: int = 8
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


func _init() -> void:
	add_theme_constant_override("separation", ECART)
	armes.add_theme_constant_override("separation", ECART)
	add_child(armes)
	grille.columns = COLONNES
	grille.add_theme_constant_override("h_separation", ECART)
	grille.add_theme_constant_override("v_separation", ECART)
	add_child(grille)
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
	for index in cases.size():
		noms[index].text = contenus[index]
		var en_or := index == choisie
		cases[index].set_pressed_no_signal(en_or)
		# (Du noir sur l'or, du clair sur le verre.)
		titres[index].add_theme_color_override(
			"font_color", StyleVerre.SOMBRE if en_or else StyleVerre.TEXTE_DOUX)
		noms[index].add_theme_color_override(
			"font_color", StyleVerre.SOMBRE if en_or else StyleVerre.TEXTE)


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
