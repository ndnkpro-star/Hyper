# essai_ennemis.gd
# Les ennemis des mondes à part (étape 462), un par un, pour le banc d'essai de l'image
# (essai_images.gd) : chacun est posé devant le héros (invincible), photographié de près, frappé
# de temps en temps, et suivi pendant quelques secondes. Des lignes « ENNEMI » du journal disent
# ce qu'il fait : son état, ses points de vie, son état spécial (ressort vide, porte ouverte...).
class_name EssaiEnnemis
extends Node

## Temps (s) pendant lequel on suit chaque ennemi, et temps entre deux coups du héros.
const DUREE: float = 13.0
const INTERVALLE_COUPS: float = 1.5
## Les moments (s) où on le photographie.
const PHOTOS: Array[float] = [1.8, 4.4, 8.0]

var salle: Salle = null
var joueur: Joueur = null
var camera_du_jeu: Camera3D = null
## La fonction qui fait une capture (essai_images.gd).
var capturer: Callable


## Essaie tous les ennemis de ce monde, puis les pose tous ensemble pour une photo de groupe.
func essayer(monde: Monde, prefixe: String) -> void:
	var camera := Camera3D.new()
	camera.fov = 45.0
	salle.add_child(camera)
	var scenes := _scenes_du_monde(monde)
	for scene in scenes:
		await _essayer_l_ennemi(scene, prefixe, camera)
	camera.queue_free()
	await _photo_de_groupe(scenes, prefixe)


# Les scènes d'ennemis différentes de toutes les salles du monde.
func _scenes_du_monde(monde: Monde) -> Array[PackedScene]:
	var liste: Array[PackedScene] = []
	for type in monde.types_au_choix:
		for scene in type.ennemis:
			if not scene in liste:
				liste.append(scene)
	return liste


func _essayer_l_ennemi(scene: PackedScene, prefixe: String, camera: Camera3D) -> void:
	var ennemi := _poser(scene, joueur.global_position + Vector3(0.0, 0.0, -4.5))
	var nom := scene.resource_path.get_file().get_basename()
	var temps := 0.0
	var avant_coup := INTERVALLE_COUPS
	var photos := 0
	var dernier := ""
	while temps < DUREE and is_instance_valid(ennemi) and ennemi.etat != Ennemi.Etat.MORT:
		await get_tree().process_frame
		var delta := get_process_delta_time()
		temps += delta
		avant_coup -= delta
		if not is_instance_valid(ennemi):
			break
		if avant_coup <= 0.0:
			avant_coup = INTERVALLE_COUPS
			_frapper(ennemi, nom, temps)
		var etat := "%s/%d" % [Ennemi.Etat.keys()[ennemi.etat], _special(ennemi)]
		if etat != dernier:
			dernier = etat
			print("ENNEMI %s %.1f s : %s" % [nom, temps, etat])
		if photos < PHOTOS.size() and temps >= PHOTOS[photos]:
			photos += 1
			await _photographier(ennemi, camera, "%s-ennemi-%s-%d" % [prefixe, nom, photos])
	print("ENNEMI %s fin : encore là = %s, à %.1f m" % [nom, is_instance_valid(ennemi),
		ennemi.global_position.distance_to(joueur.global_position)
		if is_instance_valid(ennemi) else 0.0])
	_nettoyer()
	await get_tree().create_timer(0.3).timeout


func _special(ennemi: Ennemi) -> int:
	return int(ennemi.call(&"etat_special")) if ennemi.has_method(&"etat_special") else 0


# Un petit coup du héros (le 1er de son combo, à un quart de ses dégâts pour qu'il dure).
func _frapper(ennemi: Ennemi, nom: String, temps: float) -> void:
	var avant := ennemi.points_de_vie.actuels
	var attaque := joueur.combat.arme.combo[0]
	var coup := attaque.creer_coup(joueur, ennemi.global_position - joueur.global_position)
	coup.degats *= 0.25
	coup.partie = Arme.Partie.COMBO
	ennemi.recevoir_coup(coup)
	if is_instance_valid(ennemi):
		print("ENNEMI %s %.1f s : coup, %.0f PV puis %.0f" % [
			nom, temps, avant, ennemi.points_de_vie.actuels])


# De près, du côté où il regarde.
func _photographier(ennemi: Ennemi, camera: Camera3D, nom: String) -> void:
	var devant := ennemi.direction_regard()
	var cote := devant.cross(Vector3.UP).normalized()
	camera.global_position = (ennemi.global_position + devant * 3.6 + cote * 1.6
		+ Vector3.UP * 2.2)
	camera.look_at(ennemi.global_position + Vector3.UP * 0.95)
	camera.current = true
	await get_tree().process_frame
	await capturer.call(nom)
	camera_du_jeu.current = true


func _photo_de_groupe(scenes: Array[PackedScene], prefixe: String) -> void:
	for i in scenes.size():
		var angle := TAU * i / scenes.size()
		_poser(scenes[i], joueur.global_position + Vector3(cos(angle), 0.0, sin(angle)) * 4.0)
	for i in 3:
		await get_tree().create_timer(2.2).timeout
		await capturer.call("%s-ennemis-ensemble-%d" % [prefixe, i + 1])
	_nettoyer()


func _poser(scene: PackedScene, place: Vector3) -> Ennemi:
	var ennemi := scene.instantiate() as Ennemi
	salle.add_child(ennemi)
	ennemi.global_position = place
	return ennemi


func _nettoyer() -> void:
	for groupe: StringName in [&"ennemis", Projectile.GROUPE, Ennemi.GROUPE_EFFETS]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			noeud.queue_free()
