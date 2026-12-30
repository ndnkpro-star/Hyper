# mesurer_memoire.gd
# QU'EST-CE QUI PREND DE LA PLACE ? (étape 625) Lancé par GitHub, sans écran
# (« godot --headless --script res://outils/essais/mesurer_memoire.gd ») : charge le jeu morceau
# par morceau et écrit ce que chacun ajoute à la mémoire (lignes « PLACE »). Ce sont les nombres
# d'un ordinateur (64 bits, version d'essai) : ils servent à COMPARER, pas à prédire un téléphone.
extends SceneTree

const LIEUX: Array[String] = [
	"res://donnees/sorts/catalogue.tres", "res://donnees/bonus/catalogue.tres",
	"res://donnees/armes/catalogue.tres", "res://donnees/collection/catalogue.tres",
	"res://donnees/lexique.tres", "res://donnees/mises_a_jour.tres",
	"res://donnees/mondes/ruines.tres", "res://donnees/mondes/glacier.tres",
	"res://donnees/mondes/crypte.tres", "res://donnees/mondes/volcan.tres",
	"res://donnees/mondes/horlogerie.tres", "res://donnees/mondes/cirque.tres",
	"res://donnees/mondes/echiquier.tres", "res://interface/hud.tscn",
	"res://acteurs/joueur/joueur.tscn", "res://niveaux/hub.tscn", "res://niveaux/partie.tscn",
]
const LOURDS_MONTRES: int = 45

var garde: Array[Resource] = []


func _initialize() -> void:
	_noter("au départ (le moteur et les autoloads)", 0)
	# (« PLACE_COURT=1 » : le départ seulement, pour comparer des réglages du projet.)
	if OS.has_environment("PLACE_COURT"):
		quit()
		return
	_deja_charges()
	for chemin in LIEUX:
		if ResourceLoader.exists(chemin):
			var avant := _octets()
			garde.append(load(chemin))
			_noter(chemin, avant)
	# Chaque modèle seul, puis rendu : ce qu'il coûte tant qu'on le garde.
	var modeles: Array[Array] = []
	for chemin in _fichiers("res://modeles") + _fichiers("res://acteurs"):
		var avant := _octets()
		var scene: Resource = load(chemin)
		var apres := _octets()
		var animations := _animations(scene)
		modeles.append([apres - avant, chemin, animations])
		scene = null
	modeles.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for i in mini(LOURDS_MONTRES, modeles.size()):
		print("PLACE modèle %.2f Mo (%s) %s" % [
			float(modeles[i][0]) / 1048576.0, modeles[i][2], modeles[i][1]])
	quit()


# Ce que le lancement a déjà chargé, avant tout lieu : par sorte de fichier, puis les images
# (sans écran elles comptent dans la mémoire du jeu ; au téléphone, dans celle de la puce).
func _deja_charges() -> void:
	var sortes := {}
	var images: Array[Array] = []
	for chemin in _tous("res://"):
		if not ResourceLoader.has_cached(chemin):
			continue
		var sorte := chemin.get_extension()
		sortes[sorte] = int(sortes.get(sorte, 0)) + 1
		var image := load(chemin) as Texture2D
		if image != null:
			images.append([image.get_width() * image.get_height() * 4, chemin])
	images.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var total := 0
	for trouvee in images:
		total += int(trouvee[0])
	print("PLACE déjà chargés au lancement : ", sortes)
	print("PLACE %d images déjà chargées, %.1f Mo" % [images.size(), total / 1048576.0])
	for i in mini(30, images.size()):
		print("PLACE image %.2f Mo %s" % [int(images[i][0]) / 1048576.0, images[i][1]])


func _tous(dossier: String) -> Array[String]:
	var liste: Array[String] = []
	for nom in DirAccess.get_files_at(dossier):
		liste.append(dossier.path_join(nom))
	for nom in DirAccess.get_directories_at(dossier):
		if not nom.begins_with("."):
			liste.append_array(_tous(dossier.path_join(nom)))
	return liste


func _octets() -> int:
	return int(Performance.get_monitor(Performance.MEMORY_STATIC))


func _noter(nom: String, avant: int) -> void:
	print("PLACE %.1f Mo (en tout %.1f ; %d objets, %d ressources) : %s" % [
		(_octets() - avant) / 1048576.0, _octets() / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), nom])


func _fichiers(dossier: String) -> Array[String]:
	var liste: Array[String] = []
	for nom in DirAccess.get_files_at(dossier):
		if nom.get_extension() == "glb":
			liste.append(dossier.path_join(nom))
	for nom in DirAccess.get_directories_at(dossier):
		liste.append_array(_fichiers(dossier.path_join(nom)))
	return liste


# « 76 animations, 12 000 clés » : les animations d'un personnage pèsent souvent plus que lui.
func _animations(scene: Resource) -> String:
	if not scene is PackedScene:
		return "?"
	var racine := (scene as PackedScene).instantiate()
	var nombre := 0
	var pistes := 0
	for noeud in racine.find_children("*", "AnimationPlayer", true, false):
		for nom in (noeud as AnimationPlayer).get_animation_list():
			var animation := (noeud as AnimationPlayer).get_animation(nom)
			nombre += 1
			pistes += animation.get_track_count()
	racine.free()
	return "%d animations, %d pistes" % [nombre, pistes]
