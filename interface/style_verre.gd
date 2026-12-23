# style_verre.gd
# Les couleurs et les gestes communs de TOUTE l'interface (étape 494, demande du 23/12/2026) :
# le style « Verre », noir fumé au liseré d'or. Un seul endroit pour les changer.
# - Les menus prennent leurs couleurs dans le thème (interface/theme_verre.tres), qui dit la même
#   chose ; ce qui est dessiné en code (barre de vie, boutons ronds, cartes...) les prend ici.
# - Tout est « static » : StyleVerre.DORE, StyleVerre.ecrire(self, ...).
# Règles du style : sobre (rien d'enfantin), peu de traits ; l'or pour ce qui compte (titres, choix
# en cours, chiffres importants) ; la couleur d'un élément seulement sur sa carte ou son bouton.
class_name StyleVerre
extends RefCounted

## Le verre fumé (en haut, en bas), et la nuit derrière un écran de choix.
const VERRE_HAUT := Color(0.137, 0.141, 0.165, 0.85)
const VERRE_BAS := Color(0.063, 0.067, 0.082, 0.925)
const NUIT_HAUT := Color(0.106, 0.11, 0.129, 0.82)
const NUIT_BAS := Color(0.039, 0.043, 0.055, 0.94)
## Un creux dans le verre (le fond d'une barre), et le fond d'un bouton rond posé sur le jeu.
const CREUX := Color(0.024, 0.043, 0.071, 0.66)
const DISQUE := Color(0.039, 0.071, 0.11, 0.69)
const OMBRE := Color(0.0, 0.0, 0.0, 0.45)
## Le liseré d'or, le reflet sous le bord du haut, et l'or de ce qui compte.
const LISERE := Color(0.851, 0.71, 0.416, 0.5)
const REFLET := Color(0.953, 0.863, 0.627, 0.3)
const DORE := Color(0.941, 0.804, 0.518)
## Les textes : à lire, discret, sous un titre, et le noir posé sur l'or.
const TEXTE := Color(0.835, 0.863, 0.906)
const TEXTE_DOUX := Color(0.667, 0.702, 0.753)
const SOUS_TITRE := Color(0.875, 0.898, 0.933)
const SOMBRE := Color(0.078, 0.094, 0.122)
## Le halo sombre autour d'un texte posé sur le jeu.
const HALO := Color(0.024, 0.043, 0.071)
const VIE := Color(0.89, 0.3, 0.29)
const ESSENCE := Color(0.5, 0.86, 1.0)

## Les nombres d'une description, avec leur unité : « +20 % », « 3 s », « 6 coups », « 3e ».
const NOMBRES: String = "(?:[+×−-] ?)?\\d+(?:[ \\x{00A0}]\\d{3})*(?:[.,]\\d+)?" \
	+ "(?:[ \\x{00A0}]?%|(?:(?:er|re|e)" \
	+ "| (?:PV|or|s|m|min|coups?|dégâts|fois|cumuls?|charges?|secondes?))" \
	+ "(?![a-zA-Zéèêàâîôûùç]))?"

static var _nombres: RegEx = null
static var _police_titres: Font = null
static var _boite := StyleBoxFlat.new()


## L'écriture des titres, pour un texte posé dans le monde 3D (les chiffres de dégâts).
static func police_titres() -> Font:
	if _police_titres == null:
		_police_titres = ThemeDB.get_project_theme().get_font(&"font", &"Titre")
	return _police_titres


## Met en or les nombres d'une description (pour un RichTextLabel : du « BBCode »).
static func nombres_en_or(texte: String) -> String:
	if _nombres == null:
		_nombres = RegEx.create_from_string(NOMBRES)
	# Un crochet du texte ne doit pas être pris pour une balise. Une espace insécable avant « % » :
	# le nombre et son signe restent sur la même ligne.
	var propre := texte.replace("[", "[lb]").replace(" %", "\u00A0%")
	return _nombres.sub(propre, "[b][color=#%s]$0[/color][/b]" % DORE.to_html(false), true)


## Écrit un texte posé sur le jeu, entouré d'un halo sombre et doux (deux contours).
static func ecrire(toile: CanvasItem, police: Font, base: Vector2, texte: String, largeur: float,
		taille: int, couleur: Color, alignement := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var halo := clampi(roundi(taille / 7.0), 4, 8)
	toile.draw_string_outline(police, base, texte, alignement, largeur, taille, halo * 2 + 1,
		Color(HALO, 0.28 * couleur.a))
	toile.draw_string_outline(police, base, texte, alignement, largeur, taille, halo,
		Color(HALO, 0.85 * couleur.a))
	toile.draw_string(police, base, texte, alignement, largeur, taille, couleur)


## Le fond d'une barre fine : un creux aux bouts ronds, au liseré d'or (ou d'une autre couleur).
static func dessiner_creux(toile: CanvasItem, cadre: Rect2, bord: Color = LISERE) -> void:
	_boite.set_corner_radius_all(ceili(cadre.size.y / 2.0) + 1)
	_boite.set_border_width_all(1)
	_boite.border_color = bord
	_boite.bg_color = CREUX
	toile.draw_style_box(_boite, cadre.grow(1.0))


## Remplit une barre fine jusqu'à « part » (0 → 1), avec une lumière sur sa moitié du haut.
static func remplir_barre(toile: CanvasItem, cadre: Rect2, part: float, couleur: Color) -> void:
	var plein := Rect2(cadre.position, Vector2(cadre.size.x * clampf(part, 0.0, 1.0), cadre.size.y))
	if plein.size.x < 1.0:
		return
	var arrondi := ceili(cadre.size.y / 2.0)
	_boite.set_border_width_all(0)
	_boite.set_corner_radius_all(arrondi)
	_boite.bg_color = couleur
	toile.draw_style_box(_boite, plein)
	if plein.size.x > cadre.size.y:
		var clair := Rect2(plein.position + Vector2(arrondi * 0.5, 1.0),
			Vector2(plein.size.x - arrondi, plein.size.y * 0.38))
		_boite.set_corner_radius_all(ceili(clair.size.y / 2.0))
		_boite.bg_color = Color(1.0, 1.0, 1.0, 0.28 * couleur.a)
		toile.draw_style_box(_boite, clair)


## Un disque de verre sombre posé sur le jeu (bouton, sort, niveau), au bord fin.
static func dessiner_disque(toile: CanvasItem, centre: Vector2, rayon: float,
		bord: Color = LISERE, epaisseur: float = 2.5, fond: Color = DISQUE) -> void:
	toile.draw_circle(centre, rayon, fond, true, -1.0, true)
	toile.draw_arc(centre, rayon - epaisseur / 2.0, 0.0, TAU, 64, bord, epaisseur, true)
