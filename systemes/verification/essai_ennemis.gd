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
const PHOTOS: Array[float] = [1.8, 4.4, 8.0, 11.0]
## On frappe moins souvent ceux qu'un coup interrompt (sinon on ne verrait jamais leur numéro).
const INTERVALLE_PATIENT: float = 6.5
## Un coup chargé, à la fin (il sépare les Acrobates).
const MOMENT_COUP_CHARGE: float = 11.4
## Ceux qui se protègent : un coup chargé brise leur protection, juste avant la 3e photo.
const MOMENT_COUP_BRISE: float = 6.8
## Les sorts montrés à l'Imitateur, un toutes les 2,6 s.
const SORTS: Array[String] = ["boule_de_feu", "torrent", "bourrasque", "paratonnerre"]
const INTERVALLE_SORTS: float = 2.6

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
	if monde.mini_boss != null and not monde.mini_boss in liste:
		liste.append(monde.mini_boss)
	return liste


func _essayer_l_ennemi(scene: PackedScene, prefixe: String, camera: Camera3D) -> void:
	var ennemi := _poser(scene, joueur.global_position + Vector3(0.0, 0.0, -4.5))
	var nom := scene.resource_path.get_file().get_basename()
	var temps := 0.0
	var patient := ennemi is Imitateur or ennemi is LanceurCouteaux
	var intervalle := INTERVALLE_PATIENT if patient else INTERVALLE_COUPS
	var avant_coup := intervalle
	var sorts_montres := 0
	var photos := 0
	var dernier := ""
	var protection_brisee := false
	while temps < DUREE and is_instance_valid(ennemi) and ennemi.etat != Ennemi.Etat.MORT:
		await get_tree().process_frame
		var delta := get_process_delta_time()
		temps += delta
		avant_coup -= delta
		if not is_instance_valid(ennemi):
			break
		if avant_coup <= 0.0:
			avant_coup = intervalle
			_frapper(ennemi, nom, temps)
		# Diable fermé, Planétaire sous son bouclier : un coup chargé, à partir de ce moment.
		if temps > MOMENT_COUP_BRISE and not protection_brisee and _est_protege(ennemi):
			protection_brisee = true
			_frapper(ennemi, nom, temps, true)
		if ennemi is Imitateur and temps > 1.0 + INTERVALLE_SORTS * sorts_montres:
			_montrer_un_sort(SORTS[sorts_montres % SORTS.size()], temps)
			sorts_montres += 1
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


func _est_protege(ennemi: Ennemi) -> bool:
	if ennemi is DiableEnBoite:
		return (ennemi as DiableEnBoite).est_protege()
	if ennemi is PionGladiateur:
		return (ennemi as PionGladiateur).est_protege()
	return BouclierMagique.protege(ennemi)


# Un petit coup du héros (le 1er de son combo, à un quart de ses dégâts pour qu'il dure).
func _frapper(ennemi: Ennemi, nom: String, temps: float, charge: bool = false) -> void:
	var avant := ennemi.points_de_vie.actuels
	var attaque := joueur.combat.arme.combo[0]
	var coup := attaque.creer_coup(joueur, ennemi.global_position - joueur.global_position)
	coup.degats *= 0.25
	var fort := charge or temps > MOMENT_COUP_CHARGE
	coup.partie = Arme.Partie.CHARGEE if fort else Arme.Partie.COMBO
	ennemi.recevoir_coup(coup)
	if is_instance_valid(ennemi):
		print("ENNEMI %s %.1f s : coup, %.0f PV puis %.0f" % [
			nom, temps, avant, ennemi.points_de_vie.actuels])


# Le héros « lance » ce sort (sans effet) : l'Imitateur le regarde et le recopie.
func _montrer_un_sort(nom: String, temps: float) -> void:
	var sort := load("res://donnees/sorts/%s.tres" % nom) as Sort
	print("ENNEMI imitateur %.1f s : voit %s" % [temps, nom])
	if sort != null:
		joueur.lanceur_sort.sort_lance.emit(sort)


# De près, du côté où il regarde (de plus loin s'il est grand).
func _photographier(ennemi: Ennemi, camera: Camera3D, nom: String) -> void:
	var devant := ennemi.direction_regard()
	var cote := devant.cross(Vector3.UP).normalized()
	var taille := clampf(ennemi.statuts.hauteur_textes / 2.4, 1.0, 1.8)
	camera.global_position = (ennemi.global_position + devant * 3.6 * taille
		+ cote * 1.6 * taille + Vector3.UP * 2.2 * taille)
	camera.look_at(ennemi.global_position + Vector3.UP * 0.95 * taille)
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
