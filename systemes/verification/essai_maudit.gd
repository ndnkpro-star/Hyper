# essai_maudit.gd
# Les trois grandes attaques et les trois actes de M le Maudit (étape 583), joués pour de vrai
# pendant la séance « -- --photos --reglages --maudit » : le Festin (et la gueule géante qui le
# mord), le Bal des faux, l'Éclipse (dans la lumière, dehors, et arrêtée), puis un vrai combat.
class_name EssaiMaudit
extends RefCounted

const PLACE := Vector3(0.0, 0.0, -4.5)
const JAMAIS: float = 999.0


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await _le_festin(photographe)
	await _mordu_par_sa_gueule(photographe)
	for acte: int in [1, 3]:
		await _le_bal(photographe, acte)
	await _l_eclipse(photographe)
	await _l_eclipse_arretee(photographe)
	await _un_vrai_combat(photographe)


# M seul avec le héros ; il ne fait que ce qu'on lui demande.
static func _en_place(photographe: Node, acte: int = 1) -> Maudit:
	await EssaiNouveautes._place(photographe, "epee")
	var maudit := photographe._poser("maudit", PLACE, 1.0) as Maudit
	maudit.acte = acte
	maudit.add_to_group(BarreBoss.GROUPE)
	_calmer(maudit)
	# (Il fait d'abord son entrée : le héros est figé, et lui aussi.)
	while maudit.temps_apparition > 0.0:
		await photographe._images(1)
	await photographe._images(50)
	return maudit


static func _calmer(maudit: Maudit) -> void:
	maudit.temps_avant_zones = JAMAIS
	maudit.temps_avant_rayon = JAMAIS
	maudit.temps_avant_teleportations = JAMAIS
	maudit.temps_avant_grande = JAMAIS


static func _demander(maudit: Maudit, attaque: Attaque) -> void:
	maudit.cible = maudit.get_tree().get_first_node_in_group(&"joueur") as Node3D
	if attaque == maudit.attaque_eclipse:
		maudit._aller_au_centre()
	maudit.attaque_en_cours = attaque
	maudit._changer_etat(Ennemi.Etat.PREPARATION)


# Joue jusqu'au retour à la poursuite ; note les coups reçus et prend des photos.
static func _suivre(
		photographe: Node, maudit: Maudit, nom: String, pas: int, marche: bool) -> String:
	var joueur: Joueur = photographe.joueur
	var coups: Array[int] = []
	var noter := func(coup: Coup) -> void: coups.append(roundi(coup.degats))
	joueur.coup_recu.connect(noter)
	var images := 0
	var intouchable := 0
	while is_instance_valid(maudit) and images < 900:
		if marche:
			Input.action_press(&"deplacement_droite" if images % 120 < 60 else &"deplacement_gauche")
			Input.action_release(&"deplacement_gauche" if images % 120 < 60 else &"deplacement_droite")
		await photographe._images(1)
		images += 1
		if not maudit.peut_etre_touche():
			intouchable += 1
		if images % pas == 0 and images < pas * 16:
			await PhotosRessenti._photo(photographe, "%s-%03d" % [nom, images])
		if maudit.etat == Ennemi.Etat.POURSUITE and images > 30:
			break
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"deplacement_gauche")
	joueur.coup_recu.disconnect(noter)
	return "%.1f s, coups reçus %s, intouchable %.1f s, à %.1f m, couche %d, modèle à %.1f m" % [
		images / 60.0, coups, intouchable / 60.0,
		maudit.global_position.distance_to(joueur.global_position), maudit.collision_layer,
		maudit.modele_anime.position.y]


static func _le_festin(photographe: Node) -> void:
	for marche: bool in [false, true]:
		var maudit := await _en_place(photographe)
		_demander(maudit, maudit.attaque_festin)
		print("ESSAI Maudit, Festin, le héros ", "marche" if marche else "ne bouge pas", " : ",
			await _suivre(photographe, maudit, "festin-%s" % ("marche" if marche else "fixe"),
				16 if marche else 13, marche))


# Le héros reste collé à M : la géante doit le mordre.
static func _mordu_par_sa_gueule(photographe: Node) -> void:
	var maudit := await _en_place(photographe)
	photographe._placer_le_heros(PLACE + Vector3(0.0, 0.0, 1.6), PLACE)
	var vie := maudit.points_de_vie.actuels
	_demander(maudit, maudit.attaque_festin)
	var groggy := 0
	for i in 560:
		await photographe._images(1)
		if maudit.statuts.a_le_statut(&"groggy"):
			groggy += 1
			if groggy in [3, 40, 90]:
				await PhotosRessenti._photo(photographe, "mordu-%02d" % groggy)
	print("ESSAI Maudit, mordu par sa gueule : il perd ", roundi(vie - maudit.points_de_vie.actuels),
		" PV (sur ", roundi(maudit.points_de_vie.maximum), "), groggy %.1f s" % (groggy / 60.0))


static func _le_bal(photographe: Node, acte: int) -> void:
	var maudit := await _en_place(photographe, acte)
	_demander(maudit, maudit.attaque_bal)
	print("ESSAI Maudit, Bal des faux, acte ", acte, " : ",
		await _suivre(photographe, maudit, "bal-%d" % acte, 18, false), ", fantômes restants ",
		photographe.get_tree().root.find_children("*", "FantomeMaudit", true, false).size())


static func _l_eclipse_en_cours(photographe: Node) -> EclipseMaudite:
	for effet: Node in photographe.get_tree().get_nodes_in_group(Ennemi.GROUPE_EFFETS):
		if effet is EclipseMaudite:
			return effet as EclipseMaudite
	return null


# D'abord dehors (il est frappé), puis dans la dernière lumière (il ne l'est pas).
static func _l_eclipse(photographe: Node) -> void:
	for abri: bool in [false, true]:
		var maudit := await _en_place(photographe)
		_demander(maudit, maudit.attaque_eclipse)
		var eclipse: EclipseMaudite = null
		for i in 90:
			await photographe._images(1)
			eclipse = _l_eclipse_en_cours(photographe)
			if eclipse != null:
				break
		if eclipse == null:
			print("ESSAI Maudit, Éclipse : JAMAIS LEVÉE")
			return
		var lieu: Vector3 = eclipse.lumieres[eclipse.lumieres.size() - 1]
		if abri:
			photographe.joueur.global_position = Vector3(lieu.x, 0.0, lieu.z)
		print("ESSAI Maudit, Éclipse, ", "dans la dernière lumière" if abri else "dehors", " : ",
			await _suivre(photographe, maudit, "eclipse-%s" % ("abri" if abri else "dehors"), 26, false),
			", ", eclipse.lumieres.size() if is_instance_valid(eclipse) else 0,
			" lumières, salle encore sombre ", ObscuriteSalle.est_assombrie(photographe.joueur))


static func _l_eclipse_arretee(photographe: Node) -> void:
	var maudit := await _en_place(photographe)
	_demander(maudit, maudit.attaque_eclipse)
	await photographe._images(150)
	EssaiBreak._vider(maudit)
	await photographe._images(20)
	await PhotosRessenti._photo(photographe, "eclipse-brisee")
	print("ESSAI Maudit, Éclipse brisée : lune encore là ",
		_l_eclipse_en_cours(photographe) != null, ", M à terre ",
		ProjectionEnnemi.est_a_terre(maudit), ", modèle à %.1f m" % maudit.modele_anime.position.y)
	await photographe._images(60)
	print("ESSAI Maudit, ensuite : salle encore sombre ",
		ObscuriteSalle.est_assombrie(photographe.joueur))


# Il se bat tout seul : ses actes s'ouvrent quand sa vie baisse. Le héros va de droite à gauche.
static func _un_vrai_combat(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var maudit := photographe._poser("maudit", PLACE, 1.0) as Maudit
	maudit.vitesse = 3.0
	maudit.add_to_group(BarreBoss.GROUPE)
	var suite := PackedStringArray()
	var derniere := ""
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.actuels = joueur.points_de_vie.maximum
	for i in 60 * 75:
		if i == 60 * 22:
			maudit.points_de_vie.subir_degats(maudit.points_de_vie.maximum * 0.36, 0.0)
		elif i == 60 * 48:
			maudit.points_de_vie.subir_degats(maudit.points_de_vie.maximum * 0.34, 0.0)
		if i % 100 == 0:
			Input.action_release(&"deplacement_gauche")
			Input.action_press(&"deplacement_droite")
		elif i % 100 == 50:
			Input.action_release(&"deplacement_droite")
			Input.action_press(&"deplacement_gauche")
		await photographe._images(1)
		if i in [60 * 22 + 30, 60 * 22 + 50, 60 * 48 + 40]:
			await PhotosRessenti._photo(photographe, "acte-%04d" % i)
		var nom := ""
		if maudit.etat == Ennemi.Etat.PREPARATION or maudit.etat == Ennemi.Etat.ACTIVE:
			nom = maudit.attaque_en_cours.nom
		if nom != derniere and not nom.is_empty():
			suite.append("%d s %s (acte %d)" % [roundi(i / 60.0), nom, maudit.acte])
		derniere = nom
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"deplacement_gauche")
	print("ESSAI Maudit, un vrai combat : ", ", ".join(suite), " ; le héros a perdu ",
		roundi(joueur.points_de_vie.maximum - joueur.points_de_vie.actuels), " PV")
	maudit.points_de_vie.subir_degats(99999.0)
	await photographe._images(90)
	print("ESSAI Maudit, vaincu : effets restants ",
		photographe.get_tree().get_nodes_in_group(Ennemi.GROUPE_EFFETS).size(), ", salle sombre ",
		ObscuriteSalle.est_assombrie(joueur))
