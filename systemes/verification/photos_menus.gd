# photos_menus.gd
# Tous les écrans de l'interface (étape 494, style « Verre »), pour le photographe
# (« -- --photos --menus ») : le jeu et sa barre de boss, le menu Pause, les dialogues, les menus du
# hub, les cartes de choix, les listes et l'écran de fin ; téléphone debout, puis écran large.
class_name PhotosMenus
extends RefCounted

const DEBOUT := Vector2i(540, 960)
const COUCHE := Vector2i(1170, 540)
const OBJETS: Array[String] = ["talisman_etoile", "coupe_du_vainqueur", "larme_d_ondine", "mjolnir"]


static func tout(photographe: Node) -> void:
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	PhotosRessenti.photos.clear()
	photographe.get_window().size = DEBOUT
	await PhotosRessenti._preparer(photographe, 100.0)
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 180.0
	joueur.points_de_vie.actuels = 128.0
	joueur.gagner_or(240)
	Progression.ajouter_essence(1200)
	for nom in OBJETS:
		joueur.ajouter_objet(load("res://donnees/objets/%s.tres" % nom) as Objet)
	for sens: String in ["debout", "couche"]:
		photographe.get_window().size = DEBOUT if sens == "debout" else COUCHE
		await PhotosRessenti._attendre(photographe, 0.4)
		await _le_jeu(photographe, joueur, sens)
		await _la_pause(photographe, sens)
		await _dialogues(photographe, joueur, sens)
		await _les_menus_du_hub(photographe, joueur, sens)
		await _les_choix(photographe, sens)
		await _les_listes(photographe, joueur, sens)
	await _la_fin(photographe)
	PhotosRessenti.ecrire_tout()


static func _hud(photographe: Node) -> Hud:
	return photographe.get_tree().get_first_node_in_group(&"hud") as Hud


# Le jeu : plaque, statuts, boutons, combo, puis la barre d'un boss et une annonce.
static func _le_jeu(photographe: Node, joueur: Joueur, sens: String) -> void:
	var hud := _hud(photographe)
	joueur.statuts.appliquer(load("res://donnees/statuts/surcharge.tres") as Statut, joueur)
	for i in 9:
		var coup := Coup.new()
		coup.degats = 12.0
		coup.source = joueur
		Ressenti.quand_coup_porte(coup)
	var boss: Ennemi = photographe._poser("dame_cierges", Vector3(0.0, 0.0, -4.5), 900.0)
	boss.add_to_group(BarreBoss.GROUPE)
	boss.points_de_vie.actuels = boss.points_de_vie.maximum * 0.62
	hud.annoncer("Salle parfaite ! Série de 3")
	await PhotosRessenti._attendre(photographe, 1.2)
	await PhotosRessenti._photo(photographe, "jeu-" + sens)
	boss.queue_free()
	hud.annonce.visible = false
	TexteEcran.titre(joueur, "La Dame aux Cierges", "Elle éteint les lumières une à une",
		StyleVerre.DORE, 1.5)
	await PhotosRessenti._attendre(photographe, 0.9)
	await PhotosRessenti._photo(photographe, "titre-" + sens)
	await PhotosRessenti._attendre(photographe, 1.6)


static func _la_pause(photographe: Node, sens: String) -> void:
	var hud := _hud(photographe)
	hud.ouvrir_pause()
	var onglets := hud.inventaire as TabContainer
	for i in onglets.get_tab_count():
		onglets.current_tab = i
		await PhotosRessenti._attendre(photographe, 0.25)
		await PhotosRessenti._photo(photographe, "pause-%d-%s" % [i, sens])
		# Le Lexique plus bas : ses fiches s'écrivent au fil de la lecture (étape 634).
		if i == 2:
			hud.inventaire.defilement_lexique.scroll_vertical = 4000
			await PhotosRessenti._attendre(photographe, 0.25)
			await PhotosRessenti._photo(photographe, "pause-2-plus-bas-%s" % sens)
	onglets.current_tab = 0
	hud.fermer_pause()
	await PhotosRessenti._attendre(photographe, 0.1)


# Chaque personnage qui parle, à côté de son texte (étape 492).
static func _dialogues(photographe: Node, joueur: Joueur, sens: String) -> void:
	joueur.points_de_vie.actuels = joueur.points_de_vie.maximum
	var scenes: Dictionary = {
		"zango": "_montrer_accueil", "para": "_parler", "doxe": "_parler",
		"frere_de_sang": "_parler", "marche_noir": "_parler", "loterie": "_parler",
		"parieur": "_parler",
	}
	for nom: String in scenes:
		var scene := load("res://acteurs/pnj/%s.tscn" % nom) as PackedScene
		var perso := scene.instantiate() as Node3D
		perso.position = Vector3(0.0, 0.0, -30.0)
		joueur.get_parent().add_child(perso)
		await PhotosRessenti._attendre(photographe, 0.1)
		if perso.has_method(str(scenes[nom])):
			perso.call(str(scenes[nom]))
		await PhotosRessenti._attendre(photographe, 0.5)
		await PhotosRessenti._photo(photographe, "dialogue-%s-%s" % [nom, sens])
		perso.queue_free()
		photographe.get_tree().paused = false
		await PhotosRessenti._attendre(photographe, 0.1)


# Les menus de la Collectionneuse, du maître d'armes et du pupitre.
static func _les_menus_du_hub(photographe: Node, joueur: Joueur, sens: String) -> void:
	for nom: String in ["menu_collection", "menu_armes", "menu_outils"]:
		var menu := (load("res://interface/%s.tscn" % nom) as PackedScene).instantiate()
		joueur.get_parent().add_child(menu)
		menu.call("ouvrir")
		await PhotosRessenti._attendre(photographe, 0.8)
		await PhotosRessenti._photo(photographe, "%s-%s" % [nom, sens])
		if nom == "menu_armes":
			menu.call("montrer_la_case", MenuArmes.Case.SORT)
			await PhotosRessenti._attendre(photographe, 0.4)
			await PhotosRessenti._photo(photographe, "%s-sorts-%s" % [nom, sens])
		elif nom == "menu_collection":
			menu.call("_choisir_section", "Objets")
			await PhotosRessenti._attendre(photographe, 0.8)
			await PhotosRessenti._photo(photographe, "%s-objets-%s" % [nom, sens])
		menu.queue_free()
		photographe.get_tree().paused = false
		await PhotosRessenti._attendre(photographe, 0.1)


# Les cartes : un trésor, puis la boutique du Shopper.
static func _les_choix(photographe: Node, sens: String) -> void:
	var hud := _hud(photographe)
	hud.ouvrir_tresor(load("res://donnees/bonus/catalogue_statistique.tres") as CatalogueBonus)
	await PhotosRessenti._attendre(photographe, 1.6)
	await PhotosRessenti._photo(photographe, "tresor-" + sens)
	hud._fermer_choix()
	await PhotosRessenti._attendre(photographe, 0.3)
	hud.ouvrir_boutique(_des_objets(3))
	await PhotosRessenti._attendre(photographe, 1.6)
	await PhotosRessenti._photo(photographe, "boutique-" + sens)
	hud._fermer_choix()
	await PhotosRessenti._attendre(photographe, 0.3)


static func _des_objets(nombre: int) -> Array[Bonus]:
	var tous := load("res://donnees/bonus/catalogue_tresor.tres") as CatalogueBonus
	return tous.bonus.slice(0, nombre)


# Le coffre de Midas : tous les objets, rangés par élément.
static func _les_listes(photographe: Node, joueur: Joueur, sens: String) -> void:
	var liste := ListeMidas.new()
	joueur.get_parent().add_child(liste)
	liste.montrer("Coffre-fort de Midas", "Choisis un trésor", _des_objets(30),
		func(_bonus: Bonus) -> void: pass)
	await PhotosRessenti._attendre(photographe, 0.8)
	await PhotosRessenti._photo(photographe, "midas-" + sens)
	liste.queue_free()
	photographe.get_tree().paused = false
	await PhotosRessenti._attendre(photographe, 0.1)


# L'écran de fin de partie, couché puis debout.
static func _la_fin(photographe: Node) -> void:
	_hud(photographe)._afficher_fin("Tu es mort", Hud.COULEUR_MORT)
	await PhotosRessenti._attendre(photographe, 0.5)
	await PhotosRessenti._photo(photographe, "fin-couche")
	photographe.get_window().size = DEBOUT
	await PhotosRessenti._attendre(photographe, 0.5)
	await PhotosRessenti._photo(photographe, "fin-debout")
