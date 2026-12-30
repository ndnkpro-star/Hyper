# essai_memoire.gd
# LA MÉMOIRE GRAPHIQUE (étape 542), mesurée par GitHub dans un vrai navigateur, sur la version web
# du jeu (« -- --essai-memoire », lancé par .github/workflows/essai_web.yml).
# Sur un iPhone, quand le jeu prend trop de mémoire, Safari coupe son image (« WebGL context
# lost »). Ce script traverse le hub, tous les mondes (une salle, puis le boss), lance chaque sort,
# ouvre le menu Pause, revient au hub... et recommence : la page note, à chaque ligne « MEMOIRE »,
# ce que la carte graphique garde. Un nombre qui monte à chaque tour = une fuite.
# « --hub » : le hub seulement ; « --monde N » : seulement ce monde ; « --tours N » : le nombre de
# tours (2 sinon) ; « --detail » : les grands menus du hub, ouverts puis fermés (étape 631).
extends Node

const ScriptPartie := preload("res://niveaux/partie.gd")
const SORTS: CatalogueSorts = preload("res://donnees/sorts/catalogue.tres")
const BUDDY: Bonus = preload("res://donnees/bonus/buddy.tres")
const TRESORS: CatalogueBonus = preload("res://donnees/bonus/catalogue_tresor.tres")
## Au bout de tant de secondes, on s'arrête quoi qu'il arrive.
const DUREE_MAX: float = 1500.0
## Images laissées à chaque lieu avant de le mesurer (le dessin est lent sans carte graphique).
const IMAGES: int = 12

var partie: ScriptPartie = null
var tours_voulus: int = 2
var monde_voulu: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var mots := OS.get_cmdline_user_args()
	if mots.has("--tours"):
		tours_voulus = int(mots[mots.find("--tours") + 1])
	if mots.has("--monde"):
		monde_voulu = int(mots[mots.find("--monde") + 1])
	get_tree().create_timer(DUREE_MAX, true, false, true).timeout.connect(_finir)
	_essayer.call_deferred()


func _finir() -> void:
	print("MEMOIRE fin")
	# (Sans écran, sur l'ordinateur de GitHub : personne ne ferme le jeu à notre place.)
	if not OS.has_feature("web"):
		get_tree().quit()


func _essayer() -> void:
	await _images(IMAGES)
	_noter("hub")
	if OS.get_cmdline_user_args().has("--detail"):
		await _detailler_le_hub()
		_finir()
		return
	if OS.get_cmdline_user_args().has("--hub"):
		_finir()
		return
	for tour in tours_voulus:
		await _une_partie(tour + 1)
		Jeu.aller_au_hub()
		await _images(IMAGES * 2)
		while Jeu.changement_en_cours:
			await _images(1)
		await _images(IMAGES)
		_noter("tour %d, retour au hub" % (tour + 1))
		print("LETTRES ", Lettres.decrire())
	_finir()


# Ce que coûtent les grands menus, ouverts puis fermés, et le hub refait (étape 631).
func _detailler_le_hub() -> void:
	var hub := get_tree().current_scene
	_place("le hub")
	await _ouvrir_la_pause(0)
	_place("menu Pause fermé")
	for menu: Node in hub.find_children("*", "", true, false):
		if menu.has_method(&"est_ouvert") and menu.has_method(&"ouvrir"):
			menu.call(&"ouvrir")
			await _images(IMAGES)
			_place("%s ouvert" % menu.name)
			await _images(IMAGES)
			if menu is MenuArmes:
				for case in (menu as MenuArmes).Case.size():
					(menu as MenuArmes).montrer_la_case(case)
					await _images(IMAGES)
				_place("toutes ses cases vues")
				await _images(IMAGES)
			menu.call(&"fermer")
			await _images(IMAGES)
			_place("fermé")
	var liste := ListeVoyageur.new()
	hub.add_child(liste)
	var objets: Array[Bonus] = []
	for bonus in TRESORS.bonus:
		objets.append(bonus)
	liste.montrer_les_objets(objets)
	await _images(IMAGES)
	_place("la liste du Voyageur (%d objets)" % objets.size())
	await _images(IMAGES)
	liste._fermer(null)
	await _images(IMAGES)
	_place("fermée")
	liste.queue_free()
	get_tree().paused = false
	await _images(IMAGES)
	print("LETTRES ", Lettres.decrire())
	Jeu.aller_au_hub()
	await _images(IMAGES * 4)
	_place("le hub refait")
	print("LETTRES ", Lettres.decrire())


func _place(quoi: String) -> void:
	print("DETAIL %.1f Mo (au plus %.1f) : %s" % [
		OS.get_static_memory_usage() / 1048576.0,
		OS.get_static_memory_peak_usage() / 1048576.0, quoi
	])


func _une_partie(tour: int) -> void:
	Jeu.commencer_partie()
	partie = null
	while partie == null:
		await get_tree().process_frame
		partie = get_tree().get_first_node_in_group(&"partie") as ScriptPartie
	await _attendre_la_salle()
	partie.joueur.invulnerable = true
	partie.joueur.appliquer_bonus(BUDDY)
	var tous: Array[Monde] = partie.mondes.duplicate()
	for chemin: String in Jeu.MONDES_A_PART + Jeu.MONDES_JUMEAUX:
		tous.append(load(chemin) as Monde)
	partie.mondes = tous
	for index in partie.mondes.size():
		if monde_voulu >= 0 and index != monde_voulu:
			continue
		partie._entrer_dans_monde(index)
		await _attendre_la_salle()
		_noter("tour %d, monde %d, entrée" % [tour, index + 1])
		if index == maxi(monde_voulu, 0):
			await _lancer_les_sorts(tour)
			await _ouvrir_la_pause(tour)
		var boss := partie.mondes[index].type_boss
		if boss != null:
			partie._changer_de_salle(boss)
			await _attendre_la_salle()
			_noter("tour %d, monde %d, boss" % [tour, index + 1])


func _lancer_les_sorts(tour: int) -> void:
	for sort: Sort in SORTS.sorts:
		partie.joueur.lanceur_sort.equiper(sort)
		partie.joueur.lanceur_sort.lancer()
		await _images(IMAGES)
	_noter("tour %d, tous les sorts" % tour)


func _ouvrir_la_pause(tour: int) -> void:
	var touche := InputEventAction.new()
	touche.action = &"pause"
	for appuye: bool in [true, false]:
		touche.pressed = appuye
		Input.parse_input_event(touche)
		await _images(2)
	_place("menu Pause ouvert")
	for onglets: Node in get_tree().root.find_children("Onglets", "TabContainer", true, false):
		if (onglets as TabContainer).is_visible_in_tree():
			for numero in (onglets as TabContainer).get_tab_count():
				(onglets as TabContainer).current_tab = numero
				await _images(4)
				_place("onglet %d" % numero)
				if numero == 2 and onglets is Inventaire:
					await _faire_defiler_le_lexique(onglets as Inventaire)
	_noter("tour %d, menu Pause (en pause : %s)" % [tour, get_tree().paused])
	for appuye: bool in [true, false]:
		touche.pressed = appuye
		Input.parse_input_event(touche)
		await _images(2)
	_place("menu Pause refermé")
	print("LETTRES ", Lettres.decrire())


# Le Lexique du haut jusqu'en bas : combien de fiches sont écrites, et y en a-t-il une vide ?
func _faire_defiler_le_lexique(inventaire: Inventaire) -> void:
	var barre := inventaire.defilement_lexique.get_v_scroll_bar()
	for part: float in [0.0, 0.33, 0.66, 1.0]:
		inventaire.defilement_lexique.scroll_vertical = roundi(barre.max_value * part)
		await _images(4)
		var ecrites := 0
		var vides := 0
		for fiche in inventaire.fiches:
			ecrites += int(fiche.lignes != null)
			var cadre := inventaire.defilement_lexique.get_global_rect()
			vides += int(fiche.lignes == null and cadre.intersects(fiche.get_global_rect()))
			if fiche.lignes != null and fiche.lignes.size.y > fiche.size.y + 1.0:
				print("LEXIQUE fiche trop haute : ", fiche.titre, fiche.lignes.size, fiche.size)
		print("LEXIQUE à %d %% : %d fiches écrites sur %d, %d vides à l'écran" % [
			roundi(part * 100.0), ecrites, inventaire.fiches.size(), vides])
	_place("Lexique lu jusqu'en bas")


func _images(nombre: int) -> void:
	for _i in nombre:
		await get_tree().process_frame


func _attendre_la_salle() -> void:
	await _images(2)
	while partie.changement_en_cours or partie.salle_actuelle == null or CartePostale.en_cours:
		await get_tree().process_frame
	await _images(IMAGES)


func _noter(lieu: String) -> void:
	print("MEMOIRE %s | images du jeu %.1f Mo, formes %.1f Mo, en tout %.1f Mo" % [
		lieu,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
	])
	# (0 avec la version publiée de Godot : seule la version d'essai compte sa mémoire.)
	print("PLACE %s | %.1f Mo (au plus %.1f) ; %d objets, %d ressources, %d nœuds" % [
		lieu, OS.get_static_memory_usage() / 1048576.0,
		OS.get_static_memory_peak_usage() / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
