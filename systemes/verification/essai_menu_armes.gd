# essai_menu_armes.gd
# Le nouveau menu du maître d'armes (étapes 585 à 588), essayé pour de vrai pendant la séance
# « -- --photos --reglages --menu-armes » : de vrais touchers (événements), téléphone debout puis
# couché. Lignes « ESSAI » du journal et photos.
# « --theatre » en plus : chaque coup de chaque arme, joué dans le petit théâtre 3D (4 images par
# coup).
class_name EssaiMenuArmes
extends RefCounted

const DEBOUT := Vector2i(540, 1100)
const COUCHE := Vector2i(1100, 520)
const TAILLE_THEATRE := Vector2i(420, 220)


static func tout(photographe: Node) -> void:
	if OS.get_cmdline_user_args().has("--theatre"):
		await _le_theatre(photographe)
		return
	photographe.get_window().size = DEBOUT
	await PhotosRessenti._attendre(photographe, 0.5)
	var menu := await _ouvrir(photographe)
	await _photo(photographe, menu, "debout-verrouille")
	await _toucher(photographe, menu.bandeau.boutons_armes[menu.catalogue.armes[2]] as Control)
	await _photo(photographe, menu, "debout-arme-verrouillee")
	_dire(menu, "arme verrouillée, équipée : %s"
		% Progression.arme_choisie(menu.catalogue).nom)
	_tout_debloquer(menu.catalogue)
	menu.queue_free()
	menu = await _ouvrir(photographe)
	await _essayer_le_combo(photographe, menu)
	await _essayer_les_autres_cases(photographe, menu)
	await _essayer_les_sets(photographe, menu)
	await _essayer_l_appui_long(photographe, menu)
	photographe.get_window().size = COUCHE
	await PhotosRessenti._attendre(photographe, 0.5)
	menu.montrer_la_case(MenuArmes.Case.COUP_1)
	await _photo(photographe, menu, "couche-coups")
	menu.montrer_la_case(MenuArmes.Case.SPECIALE)
	await _photo(photographe, menu, "couche-speciales")
	menu.montrer_la_case(MenuArmes.Case.SORT)
	await _photo(photographe, menu, "couche-sorts")
	await _toucher(photographe, menu.bouton_sets)
	await _photo(photographe, menu, "couche-sets")
	menu.fermer()
	menu.queue_free()
	photographe.get_tree().paused = false


static func _ouvrir(photographe: Node) -> MenuArmes:
	var menu := (load("res://interface/menu_armes.tscn") as PackedScene).instantiate() as MenuArmes
	(photographe.joueur as Node).get_parent().add_child(menu)
	menu.ouvrir()
	await PhotosRessenti._attendre(photographe, 0.5)
	return menu


static func _tout_debloquer(catalogue: CatalogueArmes) -> void:
	for arme in catalogue.armes:
		Progression.donnees.set_value("collection", arme.resource_path, true)
		Progression.donnees.set_value(arme.identifiant, "utilisations", 5000)
	for sort in (load("res://donnees/sorts/catalogue.tres") as CatalogueSorts).sorts:
		Progression.donnees.set_value("collection", sort.resource_path, true)


# Une case, un coup : il se place, et la case suivante est choisie. Une case en or se vide.
static func _essayer_le_combo(photographe: Node, menu: MenuArmes) -> void:
	await _toucher(photographe, menu.bandeau.boutons_armes[menu.catalogue.armes[0]] as Control)
	_dire(menu, "départ")
	for i: int in [4, 5, 6]:
		await _toucher(photographe, menu.cartes[menu.arme.coups[i].attaque] as Control)
		_dire(menu, "touché le coup %d (%s)" % [i, menu.arme.coups[i].attaque.nom])
	await _photo(photographe, menu, "debout-coups")
	await _toucher(photographe, menu.bandeau.cases[0])
	_dire(menu, "touché la case 1 en or")
	await _toucher(photographe, menu.bandeau.cases[1])
	await _toucher(photographe, menu.bandeau.cases[1])
	_dire(menu, "touché deux fois la case 2")
	await _toucher(photographe, menu.bandeau.cases[2])
	await _toucher(photographe, menu.bandeau.cases[2])
	_dire(menu, "touché deux fois la case 3 (un seul coup : elle ne se vide pas)")
	await _toucher(photographe, menu.bouton_origine)
	_dire(menu, "combo d'origine, 1er toucher")
	await _toucher(photographe, menu.bouton_origine)
	_dire(menu, "combo d'origine, 2e toucher")
	print("ESSAI menu : le héros joue ", _noms(menu.arme, (photographe.joueur as Joueur)
		.combat.arme.combo))


static func _essayer_les_autres_cases(photographe: Node, menu: MenuArmes) -> void:
	await _toucher(photographe, menu.bandeau.cases[MenuArmes.Case.CHARGEE])
	await _photo(photographe, menu, "debout-chargee")
	await _toucher(photographe, menu.bandeau.cases[MenuArmes.Case.SPECIALE])
	var speciales := menu.cartes.values()
	await _toucher(photographe, speciales[speciales.size() - 1] as Control)
	_dire(menu, "touché la dernière spéciale")
	await _photo(photographe, menu, "debout-speciales")
	await _toucher(photographe, menu.bandeau.cases[MenuArmes.Case.SORT])
	var sorts := menu.cartes.values()
	await _toucher(photographe, sorts[sorts.size() - 1] as Control)
	_dire(menu, "touché le dernier sort de la liste")
	await _photo(photographe, menu, "debout-sorts")


# Enregistrer dans deux places, porter la première, remplacer, vider.
static func _essayer_les_sets(photographe: Node, menu: MenuArmes) -> void:
	await _toucher(photographe, menu.bouton_sets)
	await _photo(photographe, menu, "debout-sets-vides")
	await _toucher(photographe, _carte_du_set(menu, 1))
	_dire(menu, "set 1 enregistré")
	await _toucher(photographe, menu.bandeau.boutons_armes[menu.catalogue.armes[2]] as Control)
	await _toucher(photographe, menu.bouton_sets)
	await _toucher(photographe, _carte_du_set(menu, 2))
	_dire(menu, "set 2 enregistré avec une autre arme")
	await _photo(photographe, menu, "debout-sets")
	await _toucher(photographe, _carte_du_set(menu, 1))
	_dire(menu, "set 1 porté")
	print("ESSAI menu : le héros a en main ", (photographe.joueur as Joueur).combat.arme.nom,
		", son sort : ", (photographe.joueur as Joueur).lanceur_sort.sort.nom)
	var vider := _bouton_du_set(menu, 2, "Vider")
	await _toucher(photographe, vider)
	print("ESSAI menu : 1er toucher sur Vider, le set 2 est encore là : ",
		not SetsEnregistres.lire(2).is_empty(), ", le bouton dit ", vider.text)
	await _photo(photographe, menu, "debout-sets-sur")
	await _toucher(photographe, vider)
	print("ESSAI menu : 2e toucher, il est vidé : ", SetsEnregistres.lire(2).is_empty())


static func _essayer_l_appui_long(photographe: Node, menu: MenuArmes) -> void:
	await _toucher(photographe, menu.bandeau.cases[0])
	var avant := _noms(menu.arme, Progression.combo_choisi(menu.arme))
	var carte := menu.cartes[menu.arme.coups[3].attaque] as CarteChoix
	await _toucher(photographe, carte, 0.8)
	var fenetre := _fenetre(menu)
	print("ESSAI menu : appui long, fenêtre ouverte : ", fenetre != null, ", combo inchangé : ",
		avant == _noms(menu.arme, Progression.combo_choisi(menu.arme)))
	if fenetre == null:
		return
	await _photo(photographe, menu, "debout-appui-long")
	await _toucher(photographe, fenetre._bouton)
	print("ESSAI menu : fenêtre fermée : ", _fenetre(menu) == null)


# --- Le théâtre ----------------------------------------------------------------------------

# Chaque coup, chaque spéciale et chaque attaque chargée, à quatre instants.
static func _le_theatre(photographe: Node) -> void:
	photographe.get_window().size = COUCHE
	var menu := await _ouvrir(photographe)
	for arme in menu.catalogue.armes:
		var attaques: Array[Attaque] = []
		for coup in arme.coups:
			attaques.append(coup.attaque)
		attaques.append(arme.attaque_chargee)
		for speciale in arme.speciales_possibles():
			attaques.append(speciale.attaque)
		for attaque in attaques:
			await _un_coup(photographe, menu, arme, attaque)
	menu.fermer()
	menu.queue_free()


static func _un_coup(photographe: Node, menu: MenuArmes, arme: Arme, attaque: Attaque) -> void:
	var fenetre := FenetreCoup.jouer(menu, attaque, arme)
	await photographe.get_tree().process_frame
	var theatre := fenetre.theatre
	var touches: Array[float] = []
	for moment: Array in theatre.moments:
		if (moment[1] as Callable).get_method() == &"_toucher":
			touches.append(float(moment[0]))
	var derniere := touches[-1] if not touches.is_empty() else 0.4
	var instants: Array[float] = [
		maxf(derniere * 0.5, 0.12), derniere - 0.05, derniere + 0.14, derniere + 0.6]
	var nom := attaque.nom.to_lower().replace(" ", "_").replace("'", "_")
	print("ESSAI théâtre ", attaque.nom, " : touches ", touches, ", fin ", theatre.fin)
	for i in instants.size():
		while theatre.temps < instants[i]:
			await photographe.get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := theatre.vue.get_texture().get_image()
		image.resize(TAILLE_THEATRE.x, TAILLE_THEATRE.y)
		PhotosRessenti.photos.append(["%s-%s-%d" % [arme.identifiant, nom, i], image])
	fenetre.fermer()
	await photographe.get_tree().process_frame


# --- Outils --------------------------------------------------------------------------------

# Un vrai toucher au milieu de ce bouton ou de cette carte (la liste défile jusqu'à lui).
static func _toucher(photographe: Node, bouton: Control, duree: float = 0.08) -> void:
	if bouton == null or not bouton.is_inside_tree():
		print("ESSAI menu : rien à toucher")
		return
	var parent := bouton.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			(parent as ScrollContainer).ensure_control_visible(bouton)
		parent = parent.get_parent()
	await PhotosRessenti._attendre(photographe, 0.1)
	var lieu := bouton.get_global_rect().get_center()
	if bouton is CarteChoix:
		# (En haut de la carte : le bas d'un set a ses propres boutons.)
		lieu = bouton.get_global_rect().position + Vector2(70.0, 24.0)
	for appuye: bool in [true, false]:
		var clic := InputEventMouseButton.new()
		clic.device = InputEvent.DEVICE_ID_EMULATION
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = appuye
		clic.position = lieu
		clic.global_position = lieu
		photographe.get_viewport().push_input(clic, true)
		await PhotosRessenti._attendre(photographe, duree if appuye else 0.25)


static func _photo(photographe: Node, _menu: MenuArmes, nom: String) -> void:
	await PhotosRessenti._attendre(photographe, 0.35)
	await PhotosRessenti._photo(photographe, nom)


static func _dire(menu: MenuArmes, quoi: String) -> void:
	var contenus: Array[String] = []
	for texte in menu.bandeau.noms:
		contenus.append(texte.text)
	print("ESSAI menu : ", quoi, " -> ", contenus, ", case ", menu.case_choisie + 1, ", message « ",
		menu.aide.text, " »")


static func _noms(arme: Arme, combo: Array[Attaque]) -> String:
	var noms := PackedStringArray()
	for attaque in combo:
		noms.append(attaque.nom)
	return "%s : %s" % [arme.nom, ", ".join(noms)]


static func _liste_des_sets(menu: MenuArmes) -> ListeSets:
	for enfant in menu.liste.get_children():
		if enfant is ListeSets:
			return enfant as ListeSets
	return null


static func _carte_du_set(menu: MenuArmes, numero: int) -> CarteChoix:
	var liste := _liste_des_sets(menu)
	return liste.cartes[numero - 1] if liste != null else null


static func _bouton_du_set(menu: MenuArmes, numero: int, texte: String) -> BoutonSur:
	for noeud in _carte_du_set(menu, numero).find_children("*", "Button", true, false):
		if noeud is BoutonSur and (noeud as BoutonSur).text == texte:
			return noeud as BoutonSur
	return null


static func _fenetre(menu: MenuArmes) -> FenetreCoup:
	for enfant in menu.get_children():
		if enfant is FenetreCoup and not enfant.is_queued_for_deletion():
			return enfant as FenetreCoup
	return null
