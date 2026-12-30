# essai_projete.gd
# Les deux livraisons du 30/12/2026 (étapes 632 et 633), jouées pour de vrai pendant la séance
# « -- --photos --reglages --projete » : le héros poussé (il encaisse debout, il roule sur 6 m puis
# sur 12 m, il heurte un mur en roulant), et la flaque qui mord, aux niveaux 2 et 3.
class_name EssaiProjete
extends RefCounted

const PROFIL := EssaiReglages.PROFIL


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _pousser(photographe, "debout", false, 6.0)
	await _pousser(photographe, "roule", true, 6.0)
	await _pousser(photographe, "loin", true, 12.0)
	await _pousser(photographe, "mur", true, 6.0, 3.0)
	_les_attaques()
	for niveau: int in [2, 3]:
		await EssaiLot30b._la_morsure(photographe, niveau)


# Un vrai coup de poussée : le chemin parcouru, le temps jusqu'à la main rendue, le geste joué.
# « mur » : la place (m) d'un mur sur le chemin (0 = aucun).
static func _pousser(photographe: Node, nom: String, au_sol: bool, distance: float,
		mur: float = 0.0) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var depart := Vector3(-5.0 if distance > 9.0 else -2.6, 0.0, 0.6)
	photographe._placer_le_heros(depart, depart - PROFIL)
	if mur > 0.0:
		EssaiSorts28._un_mur(photographe, depart + PROFIL * mur)
	await photographe._images(30)
	joueur.protection_restante = 0.0
	var coup := Coup.new()
	coup.degats = 1.0
	coup.poussee = true
	coup.poussee_au_sol = au_sol
	coup.distance_poussee = distance
	coup.direction = PROFIL
	var avant := joueur.global_position
	joueur.recevoir_coup(coup)
	var gestes := PackedStringArray()
	var images := 0
	while joueur.projection != null and images < 200:
		var lecteur := joueur.modele_anime.lecteur
		if lecteur != null and not String(lecteur.current_animation) in gestes:
			gestes.append(String(lecteur.current_animation))
		if images % 6 == 3:
			await PhotosRessenti._photo(photographe, "projete-%s-%03d" % [nom, images])
		await photographe._images(1)
		images += 1
	for i in 3:
		await photographe._images(12)
		await PhotosRessenti._photo(photographe, "projete-%s-fin-%d" % [nom, i])
	await photographe._images(60)
	print("ESSAI projeté ", nom, " : ", snappedf(joueur.global_position.distance_to(avant), 0.01),
		" m, main rendue après ", snappedf(images / 60.0, 0.01), " s, gestes ", gestes, " ; ",
		EssaiNouveautes._heros(joueur), ", modèle à y = ",
		snappedf(joueur.modele_anime.position.y, 0.01), ", poussières restantes ",
		photographe.get_tree().root.find_children("PoussiereProjection*", "", true, false).size())


# Qui fait rouler, qui fait encaisser debout : lu dans les scènes des ennemis.
static func _les_attaques() -> void:
	for scene: String in ["destrier", "main_geante", "tour_en_char", "marche_noir_boss",
			"phoque_belier", "veuve_minuit"]:
		var ennemi := (load("res://acteurs/ennemis/%s.tscn" % scene) as PackedScene).instantiate()
		var trouvees := PackedStringArray()
		for propriete in ennemi.get_property_list():
			var valeur: Variant = ennemi.get(propriete["name"])
			if valeur is Attaque and (valeur as Attaque).poussee:
				trouvees.append("%s = %s" % [(valeur as Attaque).nom,
					"roule" if (valeur as Attaque).poussee_au_sol else "debout"])
		print("ESSAI poussées de ", scene, " : ", " ; ".join(trouvees))
		ennemi.free()
