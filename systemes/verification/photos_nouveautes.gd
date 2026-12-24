# photos_nouveautes.gd
# Les nouveautés du lot du 24/12/2026 (étapes 519 et suivantes), pour le photographe
# (« -- --photos --nouveautes ») : l'écran entier, image après image. Sert à vérifier que tout se
# lit bien sur un téléphone.
class_name PhotosNouveautes
extends RefCounted

const LOTERIE: String = "res://donnees/salles/loterie.tres"
const DEBOUT := Vector2i(405, 720)
const COUCHE := Vector2i(960, 443)
const LARGE := Vector2i(720, 480)


static func tout(photographe: Node) -> void:
	photographe.get_window().size = DEBOUT
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	PhotosRessenti.photos.clear()
	photographe.get_window().size = LARGE
	await photographe._images(20)
	await EssaiNouveautes.tout(photographe)
	photographe.get_window().size = DEBOUT
	await photographe._images(20)
	await _la_loterie(photographe, "debout", 8)
	photographe.get_window().size = COUCHE
	await photographe._images(20)
	await _la_loterie(photographe, "couche", 3)
	photographe.get_window().size = DEBOUT
	await photographe._images(20)
	PhotosRessenti.ecrire_tout()


# La vraie salle de la Loterie : rideaux fermés, ouverts, le tirage du début à la fin.
static func _la_loterie(photographe: Node, sens: String, graine: int) -> void:
	var partie: Node = photographe.partie
	partie._changer_de_salle(load(LOTERIE) as TypeSalle)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	await photographe._images(30)
	await _photo(photographe, "loterie-%s-rideaux" % sens)
	var stand := partie.salle_actuelle.find_child("Loterie", true, false) as Node3D
	if stand == null:
		print("PHOTOS : pas de Loterie")
		return
	var joueur: Joueur = photographe.joueur
	joueur.global_position = stand.global_position + Vector3(0.0, 0.0, 4.2)
	joueur.reset_physics_interpolation()
	await _suivre(photographe, "loterie-%s-ouverture" % sens, [30, 100])
	seed(graine)
	stand.call("_quand_choisi", 0)
	await _suivre(photographe, "loterie-%s-tirage" % sens, [50, 80, 130, 220, 330, 370])
	while (stand.get("roue") as RoueLoterie).en_rotation:
		await photographe._images(1)
	await _suivre(photographe, "loterie-%s-lot" % sens, [8, 30, 60, 90, 130, 165, 200, 260])
	photographe.get_tree().paused = false


static func _suivre(photographe: Node, nom: String, moments: Array[int]) -> void:
	await PhotosRessenti._suivre(photographe, nom, moments)


static func _photo(photographe: Node, nom: String) -> void:
	await PhotosRessenti._photo(photographe, nom)
