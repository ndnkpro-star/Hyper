# fiche_lexique.gd
# UNE FICHE du Lexique (étape 634) : sa place dans la liste est toujours là, mais son texte n'est
# écrit que quand elle est à l'écran. Avant, les 200 fiches étaient écrites d'un coup : 48 Mo de
# mémoire, alors qu'on n'en voit que 5 ou 6 à la fois.
# Sa hauteur est mesurée une fois pour toutes (Inventaire._mesurer), avec les mêmes textes : on ne
# voit aucune différence en faisant défiler la liste.
class_name FicheLexique
extends Control

const TAILLE_TITRE: int = 18
const TAILLE_TEXTE: int = 15

var titre: String = ""
var texte: String = ""
var couleur: Color = Color.WHITE

# Ses deux textes, tant qu'elle est à l'écran (null sinon).
var lignes: VBoxContainer = null


func _init() -> void:
	# Le doigt passe au travers : c'est la liste qui défile.
	mouse_filter = Control.MOUSE_FILTER_PASS


# Un texte de fiche. La largeur d'abord, le texte ensuite : sinon il serait coupé lettre par lettre.
static func ligne(contenu: String, taille: int, teinte: Color, largeur: float) -> Label:
	var texte_de_la_ligne := Label.new()
	texte_de_la_ligne.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte_de_la_ligne.add_theme_font_size_override("font_size", taille)
	texte_de_la_ligne.add_theme_color_override("font_color", teinte)
	texte_de_la_ligne.size.x = largeur
	texte_de_la_ligne.text = contenu
	return texte_de_la_ligne


# Elle entre à l'écran (ou en sort) : on écrit ses textes, ou on les rend.
func montrer(oui: bool, largeur: float, ecart: int) -> void:
	if oui == (lignes != null):
		return
	if not oui:
		lignes.queue_free()
		lignes = null
		return
	lignes = VBoxContainer.new()
	lignes.add_theme_constant_override("separation", ecart)
	lignes.size.x = largeur
	lignes.add_child(ligne(titre, TAILLE_TITRE, couleur, largeur))
	lignes.add_child(ligne(texte, TAILLE_TEXTE, StyleVerre.TEXTE, largeur))
	add_child(lignes)
	lignes.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
