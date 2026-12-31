# essai_miroirs.gd
# Les Miroirs de givre de la Valseuse (modèle de l'atelier 3D, étape 644), joués pour de vrai
# pendant la séance « -- --monde 1 --photos --reglages --miroirs » : le modèle est-il prêt AVANT
# le combat ? La Galerie des glaces, les éclats qui rebondissent, trois vrais coups, la copie d'un
# coéquipier, et les miroirs qui restent quand la Valseuse est vaincue.
class_name EssaiMiroirs
extends RefCounted

const JAMAIS: float = 9999.0
const FICHIER: String = "res://modeles/creatures/miroir_givre.glb"


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	print("ESSAI Miroirs : modèle prêt avant le combat ", ModeleAnime._scenes_chargees.has(FICHIER))
	var elle := await _la_galerie(photographe)
	await _les_renvois(photographe, elle)
	await _trois_coups(photographe, elle)
	await _valseuse_vaincue(photographe, elle)
	await _la_copie(photographe)


# Elle pose ses trois miroirs : combien, et ce que joue chacun en arrivant.
static func _la_galerie(photographe: Node) -> ValseuseGivre:
	var elle := await EssaiValseuse._en_place(photographe)
	elle.temps_avant_eclats = JAMAIS
	elle.temps_avant_miroirs = 0.0
	var images := 0
	while elle._miroirs().is_empty() and images < 300:
		await photographe._images(1)
		images += 1
	elle.temps_avant_miroirs = JAMAIS
	var gestes := PackedStringArray()
	for lui in elle._miroirs():
		gestes.append(String(lui.modele_anime.lecteur.current_animation)
			if lui.modele_anime != null else "formes simples")
	await PhotosRessenti._suivre(photographe, "galerie", [6, 14, 24, 40, 70])
	print("ESSAI Miroirs, Galerie des glaces : ", gestes, " ; ensuite ", _etats(elle))
	return elle


# Ce que joue chaque miroir, et les points de vie qui lui restent.
static func _etats(elle: ValseuseGivre) -> PackedStringArray:
	var resultat := PackedStringArray()
	for lui in elle._miroirs():
		resultat.append("%s (%d)" % [lui.modele_anime.lecteur.current_animation,
			roundi(lui.points_de_vie.actuels)])
	return resultat


# Une volée d'éclats : chaque miroir doit s'illuminer une fois. Le héros en reçoit.
static func _les_renvois(photographe: Node, elle: ValseuseGivre) -> void:
	var joueur: Joueur = photographe.joueur
	var coups: Array[int] = []
	var noter := func(coup: Coup) -> void: coups.append(roundi(coup.degats))
	joueur.coup_recu.connect(noter)
	elle.temps_avant_eclats = 0.0
	var illumines: Array[MiroirGivre] = []
	var photos := 0
	for image in 300:
		await photographe._images(1)
		if elle.temps_avant_eclats > 0.0:
			elle.temps_avant_eclats = JAMAIS
		for lui in elle._miroirs():
			if lui.modele_anime.action == "Renvoi" and not illumines.has(lui):
				illumines.append(lui)
				if photos < 3:
					await photographe._images(3)
					await PhotosRessenti._photo(photographe, "renvoi-%d" % photos)
					photos += 1
	joueur.coup_recu.disconnect(noter)
	print("ESSAI Miroirs, une volée d'éclats : miroirs illuminés ", illumines.size(),
		" (3 attendus), coups reçus par le héros ", coups, " ; ensuite ", _etats(elle))


# Trois vrais coups sur le même miroir, avec un renvoi entre les deux derniers.
static func _trois_coups(photographe: Node, elle: ValseuseGivre) -> void:
	var lui := elle._miroirs()[0]
	var joueur: Joueur = photographe.joueur
	var place := lui.global_position - (photographe.centre as Vector3)
	photographe._placer_le_heros(place * 0.6, place)
	await photographe._images(40)
	var suite := PackedStringArray()
	for numero in 3:
		var coup := Coup.new()
		coup.degats = 37.0
		coup.source = joueur
		lui.recevoir_coup(coup)
		await photographe._images(1)
		var geste := String(lui.modele_anime.lecteur.current_animation)
		await PhotosRessenti._suivre(photographe, "coup-%d" % (numero + 1), [4, 12, 22, 36])
		await photographe._images(20)
		if numero < 2:
			var repos := String(lui.modele_anime.lecteur.current_animation)
			lui.reflechir()
			suite.append("%s puis %s, renvoi %s" % [geste, repos, lui.modele_anime.action])
			await photographe._images(40)
		else:
			suite.append(geste)
	print("ESSAI Miroirs, trois coups : ", " ; ".join(suite), " ; Valseuse sonnée ",
		elle.statuts.est_immobilise(), ", miroirs debout ", elle._miroirs().size(), " (2 attendus)")
	await photographe._images(60)
	print("ESSAI Miroirs, le miroir brisé est encore là ", is_instance_valid(lui), " (false attendu)")


# Vaincue : les miroirs qui restent se brisent aussi, et rien ne reste.
static func _valseuse_vaincue(photographe: Node, elle: ValseuseGivre) -> void:
	elle.points_de_vie.subir_degats(9999999.0)
	await photographe._images(20)
	await PhotosRessenti._photo(photographe, "valseuse-vaincue")
	await photographe._images(100)
	print("ESSAI Miroirs, Valseuse vaincue : ennemis restants ",
		photographe.get_tree().get_nodes_in_group(&"ennemis").size(), " (0 attendu)")


# Chez un coéquipier : le miroir ne pense pas, sa vie est recopiée du serveur (ReseauEnnemis).
static func _la_copie(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var lui := photographe._poser("miroir_givre", Vector3(0.0, 0.0, -3.0), 1.0) as MiroirGivre
	lui.miroir = true
	lui.lieu_serveur = lui.global_position
	lui.angle_serveur = lui.rotation.y
	await photographe._images(70)
	var suite := PackedStringArray()
	for reste: float in [2.0, 1.0]:
		lui.points_de_vie.actuels = reste
		lui.points_de_vie.points_changes.emit(reste, lui.points_de_vie.maximum)
		await photographe._images(1)
		var geste := String(lui.modele_anime.lecteur.current_animation)
		await photographe._images(60)
		suite.append("%s puis %s" % [geste, lui.modele_anime.lecteur.current_animation])
	await PhotosRessenti._photo(photographe, "copie")
	print("ESSAI Miroirs, copie d'un coéquipier : ", " ; ".join(suite))
	lui.queue_free()
