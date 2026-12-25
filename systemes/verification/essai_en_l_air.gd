# essai_en_l_air.gd
# Le lot du 25/12/2026, 2e partie (étapes 557 à 561), joué pour de vrai pendant la séance
# « -- --photos --reglages --en-l-air » : la hauteur des ennemis mis en l'air (1 m par coup) et leur
# chute à terre, le Fend-terre qui fait tomber, le Poing-canon qui explose, le nouveau combo du
# Taijutsu, les traces bleues de l'épée et les éclairs de l'état Plasma. Photos et lignes « ESSAI ».
class_name EssaiEnLAir
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const COTE := EssaiLotus.COTE
const DEPART := EssaiLotus.DEPART
const PLASMA: Statut = preload("res://donnees/statuts/plasma.tres")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	if OS.get_cmdline_user_args().has("--boss"):
		await _un_boss(photographe)
		return
	await _un_coup(photographe)
	await _trois_coups(photographe)
	await _les_series(photographe)
	await _la_toupie(photographe)
	await _un_boss(photographe)
	await _mort_en_l_air(photographe)
	await _projete_en_l_air(photographe)
	await _le_fend_terre(photographe)
	await _le_poing_canon(photographe)
	await _le_combo(photographe)
	await _les_traces_bleues(photographe)
	await _le_plasma(photographe)


static func _a(nombre: float) -> float:
	return snappedf(nombre, 0.01)


# Suit la hauteur de l'ennemi jusqu'à ce qu'il soit relevé : le plus haut, le temps en l'air, le
# temps à terre.
static func _suivre_la_chute(photographe: Node, cible: Ennemi, photo: String = "") -> String:
	var haut := 0.0
	var en_l_air := 0
	var a_terre := 0
	for i in 240:
		await photographe._images(1)
		if not is_instance_valid(cible):
			return "disparu"
		var hauteur := ProjectionEnnemi.hauteur_de(cible)
		haut = maxf(haut, hauteur)
		if ProjectionEnnemi.est_a_terre(cible):
			a_terre += 1
		elif hauteur > 0.02:
			en_l_air += 1
		elif a_terre > 0:
			break
		if not photo.is_empty() and i % 7 == 2 and i < 100:
			await PhotosRessenti._photo(photographe, "%s-%02d" % [photo, i])
	return "au plus haut %s m, %s s en l'air, %s s à terre, encore « En l'air » %s, sonné %s" % [
		_a(haut), _a(en_l_air / 60.0), _a(a_terre / 60.0), cible.statuts.a_le_statut(EnLAir.TAG),
		cible.statuts.a_le_statut(&"projete")]


static func _un_coup(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 1.5)
	photographe._frapper("taijutsu/uppercut_celeste")
	print("ESSAI en l'air, 1 coup : ", await _suivre_la_chute(photographe, cible, "un-coup"))


# Uppercut, Poing éclair, Dragon levant : il doit monter à 1, 2 puis 3 m.
static func _trois_coups(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 1.5)
	for coup: String in ["uppercut_celeste", "poing_eclair", "dragon_levant"]:
		photographe._frapper("taijutsu/" + coup)
		var haut := 0.0
		for i in 30:
			await photographe._images(1)
			haut = maxf(haut, ProjectionEnnemi.hauteur_de(cible))
			if i % 10 == 9:
				await PhotosRessenti._photo(photographe, "trois-coups-%s-%02d" % [coup, i])
		print("ESSAI en l'air, puis ", coup, " : ", _a(haut), " m")
		await EssaiLotus._finir(photographe)
	print("ESSAI en l'air, après 3 coups : ", await _suivre_la_chute(photographe, cible))


# La Bicyclette (6 coups de pied) et l'Assaut aérien (2, puis l'épée) : 1 m pour toute la série.
static func _les_series(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 3.0)
	photographe._frapper("taijutsu/bicyclette")
	print("ESSAI bicyclette : ", await _suivre_la_chute(photographe, cible))
	cible = await EssaiLotus._en_place(photographe, "squelette", 1.5)
	photographe._frapper("taijutsu/uppercut_celeste")
	await EssaiLotus._finir(photographe)
	photographe._frapper("taijutsu/bicyclette")
	print("ESSAI uppercut puis bicyclette (attendu 2 m) : ",
		await _suivre_la_chute(photographe, cible, "bicyclette-haute"))
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	cible = photographe._poser("squelette", DEPART + PROFIL * 2.6, 40.0)
	await photographe._images(40)
	photographe._frapper("epee/assaut_aerien")
	print("ESSAI assaut aérien : ", await _suivre_la_chute(photographe, cible, "assaut"))


static func _la_toupie(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "jet")
	photographe._placer_le_heros(DEPART + PROFIL * -1.5, DEPART + PROFIL)
	var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 7.4, 40.0)
	await photographe._images(40)
	photographe._frapper("jet/toupie_celeste")
	print("ESSAI toupie : ", await _suivre_la_chute(photographe, cible))


# Debout, un boss ne décolle pas ; étourdi, si (et il finit à terre).
static func _un_boss(photographe: Node) -> void:
	var boss := await EssaiLotus._en_place(photographe, "boss_ruines", 1.2, 1.0)
	var vie := boss.points_de_vie.actuels
	photographe._frapper("taijutsu/uppercut_celeste")
	await photographe._images(25)
	print("ESSAI en l'air, boss debout : ", _a(ProjectionEnnemi.hauteur_de(boss)),
		" m (attendu 0), dégâts ", _a(vie - boss.points_de_vie.actuels))
	await EssaiLotus._finir(photographe)
	boss.statuts.appliquer(EssaiNouveautes.ETOURDI, photographe.joueur, null, 1, 0.5)
	vie = boss.points_de_vie.actuels
	await photographe._images(10)
	# (Le boss vient de frapper le héros, qui a reculé : on le remet tout contre lui.)
	var place: Vector3 = boss.global_position - photographe.centre
	photographe._placer_le_heros(place - PROFIL * 1.2, place)
	await photographe._images(3)
	photographe._frapper("taijutsu/uppercut_celeste")
	print("ESSAI en l'air, boss étourdi : ", await _suivre_la_chute(photographe, boss, "boss"),
		", dégâts ", _a(vie - boss.points_de_vie.actuels))


static func _mort_en_l_air(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 1.5)
	photographe._frapper("taijutsu/uppercut_celeste")
	await photographe._images(26)
	var haut := ProjectionEnnemi.hauteur_de(cible)
	cible.points_de_vie.subir_degats(99999.0)
	await photographe._images(40)
	print("ESSAI mort en l'air (à ", _a(haut), " m) : ", not is_instance_valid(cible)
		or ProjectionEnnemi.hauteur_de(cible) < 0.05, " (attendu oui)")


# En l'air, puis projeté : il part de là où il est, et n'est plus « En l'air ».
static func _projete_en_l_air(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 1.5)
	photographe._frapper("taijutsu/uppercut_celeste")
	await photographe._images(26)
	var place := cible.global_position
	var avant := ProjectionEnnemi.hauteur_de(cible)
	ProjectionEnnemi.projeter(cible, PROFIL, 5.0, photographe.joueur)
	await photographe._images(1)
	var apres := ProjectionEnnemi.hauteur_de(cible)
	print("ESSAI projeté en l'air : hauteur ", _a(avant), " puis ", _a(apres), " m, ",
		await _suivre_la_chute(photographe, cible), ", parti à ",
		_a(place.distance_to(cible.global_position)), " m")


static func _le_fend_terre(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 3.2, 40.0)
	var boss: Ennemi = photographe._poser("boss_ruines", DEPART + PROFIL * 3.8 + COTE * -1.0, 1.0)
	await photographe._images(40)
	photographe._frapper("epee/fend_terre")
	for i in 12:
		await photographe._images(6)
		await PhotosRessenti._photo(photographe, "fend-terre-%02d" % (i * 6 + 6))
	print("ESSAI fend-terre : à terre ", ProjectionEnnemi.est_a_terre(cible), ", boss à terre ",
		ProjectionEnnemi.est_a_terre(boss), " (attendu oui, non)")
	print("ESSAI fend-terre, ensuite : ", await _suivre_la_chute(photographe, cible))


# Le premier touché, un voisin à 2,5 m, un autre à 3,8 m, un dernier trop loin.
static func _le_poing_canon(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 3.5)
	var ennemis: Array[Ennemi] = [cible]
	for place: Vector3 in [COTE * -2.5, PROFIL * 3.7, COTE * -5.6]:
		ennemis.append(photographe._poser("squelette", DEPART + PROFIL * 3.5 + place, 40.0))
	await photographe._images(40)
	var vies: Array[float] = []
	var places: Array[Vector3] = []
	for ennemi in ennemis:
		vies.append(ennemi.points_de_vie.actuels)
		places.append(ennemi.global_position)
	photographe._frapper("taijutsu/poing_canon")
	await PhotosRessenti._suivre(photographe, "poing-canon",
		[6, 10, 13, 16, 19, 22, 26, 31, 38, 48, 60])
	await photographe._images(30)
	for i in ennemis.size():
		print("ESSAI poing-canon, ennemi ", i, " à ", _a(places[i].distance_to(places[0])), " m : ",
			_a(vies[i] - ennemis[i].points_de_vie.actuels), " dégâts, projeté de ",
			_a(places[i].distance_to(ennemis[i].global_position)), " m")


static func _le_combo(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "taijutsu")
	var arme: Arme = photographe.joueur.combat.arme
	var noms: PackedStringArray = []
	for coup in arme.combo:
		noms.append(coup.nom)
	var tous: PackedStringArray = []
	for coup in arme.coups:
		tous.append("%s %d" % [coup.attaque.nom, coup.utilisations_requises])
	print("ESSAI taijutsu, combo : ", " / ".join(noms), " ; tous les coups : ", ", ".join(tous))


static func _les_traces_bleues(photographe: Node) -> void:
	for coup: String in ["demi_lune", "assaut_aerien"]:
		await EssaiNouveautes._place(photographe, "epee")
		photographe._placer_le_heros(DEPART, DEPART + PROFIL)
		photographe._poser("squelette", DEPART + PROFIL * 1.9, 40.0)
		await photographe._images(40)
		photographe._frapper("epee/" + coup)
		var moments: Array[int] = [8, 11, 14, 17, 20]
		if coup == "assaut_aerien":
			moments = [8, 12, 16, 20, 24, 27, 30, 33, 36, 39]
		await PhotosRessenti._suivre(photographe, "bleu-" + coup, moments)
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 3.0, 40.0)
	await photographe._images(40)
	cible.statuts.appliquer(EssaiNouveautes.ETOURDI, joueur, null, 1, 0.0)
	await photographe._images(25)
	var vie := cible.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "bleu-grace", [10, 13, 16, 19, 22, 25, 28])
	print("ESSAI coup de grâce : ", _a(vie - cible.points_de_vie.actuels), " dégâts (attendu 160)")


# L'état Plasma : les éclairs, à l'arrêt puis en courant, de loin et de près.
static func _le_plasma(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	joueur.statuts.appliquer(PLASMA, joueur)
	await photographe._images(20)
	for i in 6:
		await photographe._images(5)
		await PhotosRessenti._photo(photographe, "plasma-%d" % i)
	CameraSuiveuse.zoomer(joueur, 0.45, 0.1)
	await photographe._images(20)
	var montres := 0
	for i in 6:
		await photographe._images(5)
		await PhotosRessenti._photo(photographe, "plasma-pres-%d" % i)
	for arcs in joueur.find_children("Arcs", "ArcsPlasma", true, false):
		for i in 60:
			await photographe._images(1)
			for arc in (arcs as ArcsPlasma).arcs:
				montres += 1 if arc.visible else 0
	print("ESSAI plasma : ", _a(montres / 60.0), " éclairs montrés à la fois, en moyenne")
	CameraSuiveuse.zoomer(joueur, 1.0, 0.1)
	joueur.statuts.retirer(PLASMA.tag)
