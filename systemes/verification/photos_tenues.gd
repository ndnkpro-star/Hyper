# photos_tenues.gd
# Les tenues du héros et les personnages du hub (étape 479), pour le photographe
# (photographe.gd, « -- --photos --monde 0 --tenues ») : chaque nouvelle tenue de l'atelier 3D est
# photographiée debout, de dos, en course, en roulade, avec chaque arme et à terre ; puis les
# quatre personnages du hub. On vérifie ainsi les tissus, les armes en main et les couleurs.
class_name PhotosTenues
extends RefCounted

const DOSSIER: String = "res://donnees/tenues/"
const TENUES: Array[String] = [
	"zango", "heros_illusionniste", "voyageur", "maitre_armes", "maitre_armes_ronin",
]
const TAILLE := Vector2i(384, 512)
## Chaque pose : son nom, l'arme, l'animation, l'instant (part de sa longueur), l'angle de la
## caméra autour du héros (degrés, 0 = de face).
const POSES: Array[Array] = [
	["debout", "taijutsu", "Idle", 0.2, 25.0],
	["dos", "taijutsu", "Idle", 0.2, 155.0],
	["epee", "epee", "1H_Melee_Attack_Slice_Diagonal", 0.4, 35.0],
	["epee_dos", "epee", "Idle", 0.2, 150.0],
	["jet", "jet", "Throw", 0.35, 35.0],
	["pied", "taijutsu", "Taijutsu_Pied", 0.4, 60.0],
	["shuriken", "jet", "Jet_Double_Shuriken", 0.59, 50.0],
	["rush", "taijutsu", "Taijutsu_Rush_Course", 0.1, 70.0],
	["faux", "taijutsu", "Taijutsu_Rush_Coup", 0.3, 70.0],
	["canon", "taijutsu", "Taijutsu_Poing_Canon", 0.3, 70.0],
	["a_terre", "taijutsu", "Death_A", 1.0, 50.0],
]
## Les personnages du hub, par le nom de leur nœud.
const PERSONNAGES: Array[String] = ["Zango", "Voyageur", "MaitreArmes", "Collectionneuse"]


## Le hub, avant de commencer la partie.
static func du_hub(photographe: Node) -> void:
	var camera: Camera3D = photographe.camera
	var hub := photographe.get_tree().current_scene
	camera.fov = 40.0
	for nom in PERSONNAGES:
		var pnj := hub.find_child(nom, true, false) as Node3D
		if pnj == null:
			print("PHOTOS personnage introuvable : ", nom)
			continue
		camera.global_position = pnj.global_position + Vector3(0.8, 2.6, 5.4)
		camera.look_at(pnj.global_position + Vector3.UP * 1.1)
		await photographe._prendre("hub-" + nom, TAILLE, "libre", [])


## Les tenues, dans une salle vide de la partie.
static func de_la_partie(photographe: Node) -> void:
	await photographe._preparer_la_salle("tour_guet")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3.ZERO, Vector3(0.0, 0.0, 4.0))
	for tenue in TENUES:
		Options.definir_tenue(DOSSIER + tenue + ".tres")
		await photographe._images(5)
		for pose in POSES:
			var arme := load("res://donnees/armes/%s.tres" % str(pose[1])) as Arme
			joueur.combat.equiper_arme(arme)
			await photographe._images(3)
			joueur.modele_anime.figer(str(pose[2]), float(pose[3]), 30.0)
			await _photo(photographe, "%s-%s" % [tenue, pose[0]], float(pose[4]))
			joueur.modele_anime.arreter_action()
		await _en_course(photographe, tenue)


# Il court vraiment pendant une demi-seconde (les tissus flottent derrière lui).
static func _en_course(photographe: Node, tenue: String) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 36:
		await photographe.get_tree().process_frame
		var angle := TAU * i / 72.0
		var avance := Vector3(sin(angle), 0.0, cos(angle))
		joueur.global_position += avance * 0.1
		joueur.rotation.y = atan2(-avance.x, -avance.z)
		joueur.modele_anime.mettre_a_jour(1.0 / 60.0, 6.0)
	joueur.reset_physics_interpolation()
	await _photo(photographe, tenue + "-course", 110.0)
	joueur.process_mode = Node.PROCESS_MODE_INHERIT
	photographe._placer_le_heros(Vector3.ZERO, Vector3(0.0, 0.0, 4.0))


static func _photo(photographe: Node, nom: String, degres: float) -> void:
	var joueur: Joueur = photographe.joueur
	var camera: Camera3D = photographe.camera
	var angle := joueur.rotation.y + PI + deg_to_rad(degres)
	photographe.get_tree().paused = true
	photographe._cacher_les_textes(photographe.get_tree().root)
	photographe._oter_les_eclats()
	camera.fov = 40.0
	camera.global_position = joueur.global_position \
		+ Vector3(sin(angle), 0.0, cos(angle)) * 4.2 + Vector3.UP * 2.2
	camera.look_at(joueur.global_position + Vector3.UP * 1.0)
	await photographe._prendre("tenue-" + nom, TAILLE, "libre", [])
	photographe.get_tree().paused = false
