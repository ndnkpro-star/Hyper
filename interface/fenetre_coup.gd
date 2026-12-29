# fenetre_coup.gd
# La fenêtre qui s'ouvre chez le maître d'armes quand on reste appuyé sur un coup (étape 588, idée
# 11 du 28/12/2026) : le héros, dans sa tenue du moment, le joue en 3D sur un ennemi (TheatreCoup),
# encore et encore. Dessous, sa description, ses chiffres et ses étiquettes.
# Même fenêtre que FicheSort (les niveaux d'un sort) : on la ferme avec le bouton, en touchant à
# côté, ou avec Échap (B à la manette).
#   FenetreCoup.jouer(menu, attaque, arme)          (avec « true » en plus pour une spéciale)
class_name FenetreCoup
extends FicheSort

const HAUTEUR_DEBOUT: float = 290.0
const HAUTEUR_COUCHE: float = 215.0

var attaque: Attaque = null
var arme: Arme = null
var speciale: bool = false
var theatre: TheatreCoup = null


static func jouer(
		menu: Node, coup: Attaque, l_arme: Arme, une_speciale: bool = false) -> FenetreCoup:
	var fenetre := FenetreCoup.new()
	fenetre.attaque = coup
	fenetre.arme = l_arme
	fenetre.speciale = une_speciale
	fenetre.avant = menu.get_viewport().gui_get_focus_owner()
	menu.add_child(fenetre)
	return fenetre


func _remplir() -> void:
	theatre = TheatreCoup.new()
	theatre.custom_minimum_size = Vector2(
		_boite.custom_minimum_size.x, HAUTEUR_DEBOUT if Ecran.portrait else HAUTEUR_COUCHE)
	_boite.add_child(theatre)
	var carte := CarteChoix.new()
	carte.custom_minimum_size.x = _boite.custom_minimum_size.x
	carte.choisissable = false
	carte.rendre_compacte()
	carte.remplir("", "", attaque.nom, TextesArmes.decrire(attaque, speciale),
		attaque.couleur_affichee())
	if attaque.description != "":
		carte.ajouter_ligne(attaque.description)
	var demande := TextesArmes.demande(attaque)
	if not demande.is_empty():
		carte.ajouter_ligne(demande)
	carte.ajouter_etiquettes(attaque.noms_des_effets())
	_boite.add_child(carte)
	theatre.montrer(attaque, arme)
