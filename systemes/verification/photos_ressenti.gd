# photos_ressenti.gd
# Les effets « juteux » (étapes 485 à 491), pour le photographe (« -- --photos --ressenti ») :
# l'écran ENTIER, interface comprise, image après image, pendant les chiffres qui éclatent, les
# corps élastiques, le coup final, la montée de niveau (jusqu'à la carte qui vole) et la vie basse.
# Les photos sont gardées en mémoire et écrites à la fin : écrire dans le journal prend du temps, et
# plusieurs de ces effets avancent en temps réel.
class_name PhotosRessenti
extends RefCounted

const ECRAN := Vector2i(405, 720)
const QUALITE_JPG: float = 0.85

# [nom, image]
static var photos: Array[Array] = []


static func tout(photographe: Node) -> void:
	photographe.get_window().size = ECRAN
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	photos.clear()
	await _chiffres(photographe)
	await _corps(photographe)
	await _coup_final(photographe)
	await _niveau(photographe)
	await _vie_basse(photographe)
	await _dialogues(photographe)
	await _passage(photographe)
	for photo in photos:
		_ecrire(str(photo[0]), photo[1] as Image)
	photos.clear()


static func _preparer(photographe: Node, vie: float) -> void:
	await photographe._preparer_la_salle("tour_guet")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 1.2), Vector3(0.0, 0.0, -2.0))
	for place: Vector3 in [Vector3(0.0, 0.0, -0.6), Vector3(-1.7, 0.0, 0.2), Vector3(1.8, 0.0, 0.0)]:
		photographe._poser("squelette", place, vie)
	await photographe._images(50)


# Un coup de « degats » sur chaque ennemi, du plus petit au plus gros.
static func _chiffres(photographe: Node) -> void:
	await _preparer(photographe, 100.0)
	var degats: Array[float] = [12.0, 60.0, 180.0]
	var rang := 0
	for ennemi in _ennemis(photographe):
		_frapper(photographe.joueur, ennemi, degats[rang % degats.size()])
		rang += 1
	await _suivre(photographe, "chiffres", [1, 3, 6, 10, 16, 24, 32, 40])


# Un ennemi (modèle animé) et un autre (formes simples) sous un gros coup, puis la roulade.
static func _corps(photographe: Node) -> void:
	await _preparer(photographe, 100.0)
	var simple: Ennemi = photographe._poser("elementaire_feu", Vector3(0.0, 0.0, -1.9), 50.0)
	await photographe._images(30)
	for ennemi in _ennemis(photographe):
		if ennemi == simple or ennemi.global_position.x < photographe.centre.x + 0.5:
			_frapper(photographe.joueur, ennemi, 45.0)
	await _suivre(photographe, "ecrase", [1, 3, 5, 8, 12, 18])
	photographe._placer_le_heros(Vector3(-2.6, 0.0, 2.6), Vector3(3.0, 0.0, 2.6))
	await photographe._images(4)
	var joueur: Joueur = photographe.joueur
	joueur.roulade._commencer()
	await _suivre(photographe, "roulade", [2, 5, 8, 12, 16, 20, 24, 28, 34])


static func _coup_final(photographe: Node) -> void:
	await _preparer(photographe, 1.0)
	await _photo(photographe, "final-avant")
	Ressenti.ralenti_final()
	for i in 9:
		await photographe.get_tree().process_frame
		await _photo(photographe, "final-%d-%03dms" % [i, roundi(Ressenti.noir_et_blanc() * 100.0)])
		await _attendre(photographe, 0.06)


# La colonne et l'onde, puis l'élément, la carte, et son vol jusqu'au héros.
static func _niveau(photographe: Node) -> void:
	await _attendre(photographe, 1.2)
	await _preparer(photographe, 50.0)
	var joueur: Joueur = photographe.joueur
	var hud := photographe.get_tree().get_first_node_in_group(&"hud") as Hud
	joueur.experience.gagner(joueur.experience.necessaire())
	var numero := 0
	while not hud.choix_en_cours and numero < 14:
		await photographe.get_tree().process_frame
		await _photo(photographe, "niveau-%02d" % numero)
		numero += 1
		await _attendre(photographe, 0.03)
	for etape in 2:
		await _attendre(photographe, 1.6)
		var carte := hud.cartes.get_child(0) as CarteChoix
		if carte == null:
			break
		await _photo(photographe, "carte-%d" % etape)
		carte._ecraser()
		await _attendre(photographe, 0.1)
		await _photo(photographe, "carte-%d-ecrasee" % etape)
		carte._rebondir()
		carte._choisir()
	for i in 10:
		await photographe.get_tree().process_frame
		await _photo(photographe, "vol-%02d" % i)


# Un coup reçu (la barre tremble), puis la vie sous 25 % (les bords battent), et de l'or ramassé.
static func _vie_basse(photographe: Node) -> void:
	await _attendre(photographe, 3.5)
	await _photo(photographe, "discret-sans-or")
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 100.0
	joueur.points_de_vie.actuels = 40.0
	joueur.invulnerable = false
	joueur.protection_restante = 0.0
	var coup := Coup.new()
	coup.degats = 20.0
	coup.direction = Vector3.RIGHT
	joueur.recevoir_coup(coup)
	for i in 5:
		await photographe.get_tree().process_frame
		await _photo(photographe, "touche-%d" % i)
	joueur.gagner_or(25)
	await _attendre(photographe, 0.8)
	for i in 12:
		await _attendre(photographe, 0.09)
		var force := roundi(EffetTouche.battement_du_coeur() * 100.0)
		await _photo(photographe, "coeur-%02d-%03d" % [i, force])


# Chaque personnage qui parle, à côté de son texte (étape 492).
static func _dialogues(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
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
		await _attendre(photographe, 0.1)
		if perso.has_method(str(scenes[nom])):
			perso.call(str(scenes[nom]))
		await _attendre(photographe, 0.5)
		await _photo(photographe, "dialogue-" + nom)
		if nom == "zango":
			for i in 3:
				await _attendre(photographe, 0.12)
				await _photo(photographe, "dialogue-%s-%d" % [nom, i])
		perso.queue_free()
		photographe.get_tree().paused = false
		await _attendre(photographe, 0.1)


# Le pan de verre entre deux salles (étape 493), à huit moments de son trajet.
static func _passage(photographe: Node) -> void:
	var rideau: Rideau = photographe.partie.rideau
	rideau.fermer(0.01)
	await _attendre(photographe, 0.1)
	for i in 9:
		rideau.verre.avancee = 0.35 + 0.18 * i
		await photographe.get_tree().process_frame
		await _photo(photographe, "passage-%d" % i)
	rideau.ouvrir(0.01)
	await _attendre(photographe, 0.1)


# --- Les outils -------------------------------------------------------------------------

static func _ennemis(photographe: Node) -> Array[Ennemi]:
	var liste: Array[Ennemi] = []
	for noeud in photographe.get_tree().get_nodes_in_group(&"ennemis"):
		if noeud is Ennemi:
			liste.append(noeud as Ennemi)
	return liste


static func _frapper(joueur: Joueur, ennemi: Ennemi, degats: float) -> void:
	var coup := Coup.new()
	coup.degats = degats
	coup.source = joueur
	coup.direction = joueur.global_position.direction_to(ennemi.global_position)
	coup.recul = 2.0
	ennemi.recevoir_coup(coup)


# Une photo à chacun de ces moments (en images du jeu depuis maintenant).
static func _suivre(photographe: Node, nom: String, moments: Array[int]) -> void:
	var avant := 0
	for moment in moments:
		await photographe._images(moment - avant)
		avant = moment
		await _photo(photographe, "%s-%02d" % [nom, moment])


static func _attendre(photographe: Node, duree: float) -> void:
	await photographe.get_tree().create_timer(duree, true, false, true).timeout


static func _photo(photographe: Node, nom: String) -> void:
	await RenderingServer.frame_post_draw
	photos.append([nom, photographe.get_viewport().get_texture().get_image()])


static func _ecrire(nom: String, image: Image) -> void:
	if image == null or image.is_empty():
		print("CAPTURE impossible : ", nom)
		return
	image.convert(Image.FORMAT_RGB8)
	var texte := Marshalls.raw_to_base64(image.save_jpg_to_buffer(QUALITE_JPG))
	print("CAPTURE_DEBUT ", nom)
	var place := 0
	while place < texte.length():
		print("CAPTURE_LIGNE ", texte.substr(place, 3000))
		place += 3000
	print("CAPTURE_FIN ", nom)
