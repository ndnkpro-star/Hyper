# essai_typhon.gd
# Le ruban et le dragon d'eau du Typhon mystique (étapes 535 et 536), joués pour de vrai pendant la
# séance « -- --photos --reglages --typhon » : photos de tout l'écran et lignes « ESSAI » (dégâts
# inchangés, orbes cachées par le dragon puis rendues à la fin, eau disparue).
class_name EssaiTyphon
extends RefCounted

const ORBE: PackedScene = preload("res://acteurs/effets/orbe_eau.tscn")
const SORT: Sort = preload("res://donnees/sorts/fouet_de_l_osa.tres")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = Vector2i(960, 640)
	await photographe._images(20)
	photographe._donner("typhon_mystique")
	await _un_typhon(photographe, "ruban", 1, [10, 30])
	await _un_typhon(photographe, "ruban", 3, [4, 9, 15, 30, 45])
	await _un_typhon(photographe, "ruban", 9, [6, 14, 28, 60])
	photographe._donner("typhon_mystique_2")
	await _un_typhon(photographe, "ruban", 18, [30])
	photographe._donner("typhon_mystique_3")
	await _un_typhon(photographe, "dragon", 1, [30, 60])
	await _un_typhon(photographe, "dragon", 4, [15, 40])
	await _un_typhon(photographe, "dragon", 12, [4, 8, 12, 16, 22, 30, 38, 46, 54, 62, 78, 92])
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await _un_typhon(photographe, "dragon-debout", 12, [40, 70])


static func _un_typhon(photographe: Node, nom: String, nombre: int, moments: Array[int]) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var typhon := TyphonMystique.de(joueur)
	for i in nombre:
		var orbe := ORBE.instantiate() as OrbeEau
		orbe.lanceur = joueur
		photographe.partie.salle_actuelle.add_child(orbe)
		var angle := TAU * i / float(nombre) + 0.4
		orbe.global_position = joueur.global_position + Vector3(cos(angle), 0.0, sin(angle)) \
			* (2.4 + 0.5 * (i % 3))
	await photographe._images(70)
	var cible: Ennemi = photographe._poser("squelette", Vector3(1.6, 0.0, 0.2), 60.0)
	await photographe._images(20)
	var orbes := typhon._orbes_libres()
	var vie := cible.points_de_vie.actuels
	joueur.lanceur_sort.sort_lance.emit(SORT)
	await PhotosRessenti._suivre(photographe, "%s-%02d" % [nom, nombre], moments)
	var prises := typhon.orbes.size()
	var cachees := 0
	for orbe in typhon.orbes:
		cachees += 0 if orbe.forme.visible else 1
	var mesure := [typhon.eau.longueur, typhon.eau.grosseur, typhon.eau.mesh != null]
	var images := 0
	while typhon.est_actif() and images < 400:
		await photographe._images(1)
		images += 1
	var perdu := vie - cible.points_de_vie.actuels
	await PhotosRessenti._suivre(photographe, "%s-%02d-fin" % [nom, nombre], [6, 14, 20, 26])
	await photographe._images(20)
	var rendues := 0
	for orbe: Variant in orbes:
		if is_instance_valid(orbe) and (orbe as OrbeEau).forme.visible:
			rendues += 1 if not (orbe as OrbeEau).capturee else 0
	print("ESSAI ", nom, " ", nombre, " orbes : prises ", prises, ", cachées ", cachees,
		", longueur ", snappedf(mesure[0], 0.1), " m, grosseur ", snappedf(mesure[1], 0.01),
		", forme lue ", mesure[2], ", dégâts ", snappedf(perdu, 0.1), " (",
		typhon.reglages.attaque.degats, " par orbe et par tour), rendues ", rendues,
		", eau encore là ", typhon.eau.visible)
	if is_instance_valid(cible):
		cible.queue_free()
