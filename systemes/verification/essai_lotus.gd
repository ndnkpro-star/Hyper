# essai_lotus.gd
# Le lot du 25/12/2026 (étapes 551 à 555), joué pour de vrai pendant la séance
# « -- --photos --reglages --lotus » : le Fend-terre tout autour du héros, la Toupie céleste à 9 m,
# la Cendre de grâce, les trois nouveaux coups du Taijutsu (Poing éclair, Dragon levant,
# Bicyclette) et la spéciale Lotus, dans tous les cas. Photos et lignes « ESSAI ».
class_name EssaiLotus
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const COTE := Vector3(0.34, 0.0, 0.94)
const LARGE := Vector2i(840, 480)
const DEPART := Vector3(-2.2, 0.0, 0.8)
const CENDRE: Bonus = preload("res://donnees/objets/cendre_de_grace.tres")
const EN_L_AIR: Statut = preload("res://donnees/statuts/en_l_air.tres")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = LARGE
	await photographe._images(20)
	await _le_fend_terre(photographe)
	await EssaiReglages._la_toupie(photographe)
	for coup: String in ["poing_eclair", "dragon_levant", "bicyclette"]:
		await _un_coup(photographe, coup)
	await _la_bicyclette_en_l_air(photographe)
	await _la_bicyclette_dans_le_vide(photographe)
	await _la_bicyclette_et_le_boss(photographe)
	await _le_lotus(photographe)
	await _le_lotus_sans_cible(photographe)
	await _le_lotus_dans_d_autres_cas(photographe)
	await _la_cendre(photographe)


static func _en_place(
		photographe: Node, ennemi: String, distance: float, vie: float = 40.0) -> Ennemi:
	await EssaiNouveautes._place(photographe, "taijutsu")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var joueur: Joueur = photographe.joueur
	joueur.combat.arme.equiper_speciale(
		load("res://donnees/armes/taijutsu/lotus.tres") as SpecialeArme)
	joueur.combat.recharge_speciale = 0.0
	var cible: Ennemi = photographe._poser(ennemi, DEPART + PROFIL * distance, vie)
	await photographe._images(40)
	return cible


# Joue jusqu'à la fin du coup ; renvoie sa durée (s).
static func _finir(photographe: Node) -> float:
	var joueur: Joueur = photographe.joueur
	var images := 0
	while joueur.combat.etat != CombatJoueur.Etat.LIBRE and images < 300:
		await photographe._images(1)
		images += 1
	return images / 60.0


# Il saute et retombe à 1,5 m de l'ennemi de devant : on mesure autour de cet endroit.
static func _le_fend_terre(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var lieu := Vector3(-1.0, 0.0, 0.4)
	photographe._placer_le_heros(lieu, lieu + PROFIL)
	var places: Array[Vector3] = [PROFIL * 3.6, PROFIL * 0.6 + COTE * 1.1,
		PROFIL * 2.1 + COTE * 1.9, COTE * -1.3, PROFIL * -1.4]
	var ennemis: Array[Ennemi] = []
	for place in places:
		ennemis.append(photographe._poser("squelette", lieu + place, 40.0))
	await photographe._images(40)
	var vies: Array[float] = []
	for ennemi in ennemis:
		vies.append(ennemi.points_de_vie.actuels)
	photographe._frapper("epee/fend_terre")
	await PhotosRessenti._suivre(photographe, "fend-terre", [26, 34, 40, 48])
	await photographe._images(50)
	for i in ennemis.size():
		var vers: Vector3 = lieu + places[i] - photographe.joueur.global_position
		print("ESSAI Fend-terre, à ", snappedf(vers.dot(PROFIL), 0.1), " m devant et ",
			snappedf(vers.dot(COTE), 0.1), " m de côté : ",
			snappedf(vies[i] - ennemis[i].points_de_vie.actuels, 0.1))


static func _un_coup(photographe: Node, coup: String) -> void:
	var joueur: Joueur = photographe.joueur
	var distance := 4.0 if coup == "bicyclette" else 1.6
	var cible := await _en_place(photographe, "squelette", distance)
	var vie := cible.points_de_vie.actuels
	var place := cible.global_position
	photographe._frapper("taijutsu/" + coup)
	var images: Array[int] = [4, 9, 13, 17, 22, 28, 36, 46]
	if coup == "bicyclette":
		images = [6, 14, 20, 26, 32, 38, 44, 52, 62, 74]
	await PhotosRessenti._suivre(photographe, coup, images)
	print("ESSAI ", coup, " : dégâts ", snappedf(vie - cible.points_de_vie.actuels, 0.1),
		", en l'air ", cible.statuts.a_le_statut(EnLAir.TAG), ", l'ennemi a bougé de ",
		snappedf(place.distance_to(cible.global_position), 0.1), " m, ",
		EssaiNouveautes._heros(joueur))
	cible = await _en_place(photographe, "squelette", distance)
	photographe._frapper("taijutsu/" + coup)
	var duree := await _finir(photographe)
	print("ESSAI ", coup, " : dure ", snappedf(duree, 0.01), " s, puis ",
		EssaiNouveautes._heros(joueur))


# Un ennemi au sol tout près, un autre en l'air plus loin : c'est lui qu'il choisit.
static func _la_bicyclette_en_l_air(photographe: Node) -> void:
	var pres := await _en_place(photographe, "squelette", 2.4)
	var haut: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 4.4 + COTE * -1.4, 40.0)
	await photographe._images(30)
	haut.statuts.appliquer(EN_L_AIR, photographe.joueur)
	await photographe._images(10)
	var vies: Array[float] = [pres.points_de_vie.actuels, haut.points_de_vie.actuels]
	photographe._frapper("taijutsu/bicyclette")
	await _finir(photographe)
	print("ESSAI bicyclette, près au sol / plus loin en l'air : ",
		snappedf(vies[0] - pres.points_de_vie.actuels, 0.1), " / ",
		snappedf(vies[1] - haut.points_de_vie.actuels, 0.1), ", toujours en l'air ",
		haut.statuts.a_le_statut(EnLAir.TAG))


static func _la_bicyclette_dans_le_vide(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "taijutsu")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	await photographe._images(5)
	var avant := joueur.global_position
	photographe._frapper("taijutsu/bicyclette")
	var duree := await _finir(photographe)
	print("ESSAI bicyclette dans le vide : ",
		snappedf(avant.distance_to(joueur.global_position), 0.1), " m en ",
		snappedf(duree, 0.01), " s, ", EssaiNouveautes._heros(joueur))


static func _la_bicyclette_et_le_boss(photographe: Node) -> void:
	var boss := await _en_place(photographe, "boss_ruines", 4.0, 1.0)
	var place := boss.global_position
	var vie := boss.points_de_vie.actuels
	photographe._frapper("taijutsu/bicyclette")
	await _finir(photographe)
	print("ESSAI bicyclette, boss debout : dégâts ",
		snappedf(vie - boss.points_de_vie.actuels, 0.1), ", en l'air ",
		boss.statuts.a_le_statut(EnLAir.TAG), ", il a bougé de ",
		snappedf(place.distance_to(boss.global_position), 0.1), " m")


# L'enchaînement : Poing éclair, puis Lotus. Deux voisins dans l'onde, un trop loin.
static func _le_lotus(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var cible := await _en_place(photographe, "squelette", 1.6)
	var autres: Array[Ennemi] = []
	for place: Vector3 in [PROFIL * 4.2, PROFIL * 2.0 + COTE * -2.4, PROFIL * 8.5]:
		autres.append(photographe._poser("squelette", DEPART + place, 40.0))
	await photographe._images(30)
	photographe._frapper("taijutsu/poing_eclair")
	await _finir(photographe)
	var vies: Array[float] = [cible.points_de_vie.actuels]
	var places: Array[Vector3] = [cible.global_position]
	for autre in autres:
		vies.append(autre.points_de_vie.actuels)
		places.append(autre.global_position)
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "lotus",
		[3, 9, 15, 21, 27, 32, 36, 40, 44, 48, 52, 56, 60, 64, 70, 80, 95])
	print("ESSAI Lotus : dégâts ", snappedf(vies[0] - cible.points_de_vie.actuels, 0.1),
		" (attendu 115), à terre ", ProjectionEnnemi.est_a_terre(cible), ", recharge ",
		snappedf(joueur.combat.recharge_speciale, 0.1), ", ", EssaiNouveautes._heros(joueur))
	for i in autres.size():
		print("ESSAI Lotus, voisin ", i + 1, " : dégâts ",
			snappedf(vies[i + 1] - autres[i].points_de_vie.actuels, 0.1), ", projeté de ",
			snappedf(places[i + 1].distance_to(autres[i].global_position), 0.1), " m")
	await _finir(photographe)
	print("ESSAI Lotus, héros à ", snappedf(joueur.global_position.distance_to(places[0]), 0.1),
		" m de l'impact, hauteur ", snappedf(joueur.global_position.y, 0.01), ", ",
		EssaiNouveautes._heros(joueur))


static func _le_lotus_sans_cible(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	await _en_place(photographe, "squelette", 1.6)
	joueur.combat._lancer_speciale()
	await photographe._images(6)
	await PhotosRessenti._photo(photographe, "lotus-personne")
	print("ESSAI Lotus, personne en l'air : recharge ",
		snappedf(joueur.combat.recharge_speciale, 0.1), " (attendu 0), ",
		EssaiNouveautes._heros(joueur))


static func _le_lotus_dans_d_autres_cas(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	# Un ennemi projeté, encore en vol.
	var cible := await _en_place(photographe, "squelette", 2.0)
	ProjectionEnnemi.projeter(cible, PROFIL, 6.0, joueur)
	await photographe._images(12)
	var vie := cible.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await _finir(photographe)
	print("ESSAI Lotus sur un ennemi projeté : dégâts ",
		snappedf(vie - cible.points_de_vie.actuels, 0.1), ", ", EssaiNouveautes._heros(joueur))
	# Le même, vaincu par l'impact.
	cible = await _en_place(photographe, "squelette", 2.0, 1.0)
	cible.statuts.appliquer(EN_L_AIR, joueur)
	await photographe._images(6)
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "lotus-vaincu", [50, 58, 66, 80])
	await _finir(photographe)
	print("ESSAI Lotus, ennemi vaincu : ", not is_instance_valid(cible)
		or cible.etat == Ennemi.Etat.MORT, ", ", EssaiNouveautes._heros(joueur))
	# L'ennemi disparaît en plein vol.
	cible = await _en_place(photographe, "squelette", 2.0)
	cible.statuts.appliquer(EN_L_AIR, joueur)
	await photographe._images(6)
	joueur.combat._lancer_speciale()
	await photographe._images(25)
	cible.queue_free()
	await _finir(photographe)
	print("ESSAI Lotus, ennemi disparu en vol : ", EssaiNouveautes._heros(joueur))
	# Une roulade en plein vol.
	cible = await _en_place(photographe, "squelette", 2.0)
	cible.statuts.appliquer(EN_L_AIR, joueur)
	await photographe._images(6)
	joueur.combat._lancer_speciale()
	await photographe._images(30)
	joueur.combat.interrompre()
	await photographe._images(60)
	print("ESSAI Lotus interrompu : l'ennemi à ",
		snappedf(joueur.global_position.distance_to(cible.global_position), 0.1), " m, à terre ",
		ProjectionEnnemi.est_a_terre(cible), ", ", EssaiNouveautes._heros(joueur))
	# Un boss : debout (rien), puis étourdi et soulevé.
	var boss := await _en_place(photographe, "boss_ruines", 3.0, 1.0)
	boss.statuts.appliquer(EssaiNouveautes.ETOURDI, joueur, null, 1, 3.0)
	await photographe._images(4)
	boss.statuts.appliquer(EN_L_AIR, joueur)
	await photographe._images(6)
	vie = boss.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "lotus-boss", [20, 34, 46, 56, 70])
	await _finir(photographe)
	print("ESSAI Lotus, boss étourdi : dégâts ", snappedf(vie - boss.points_de_vie.actuels, 0.1),
		", ", EssaiNouveautes._heros(joueur))


# Deux squelettes puis un boss vaincus par la spéciale, et une créature invoquée.
static func _la_cendre(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.appliquer_bonus(CENDRE)
	for nom: String in ["squelette", "squelette", "invocation", "boss_ruines"]:
		var cible := await _en_place(
			photographe, "squelette" if nom == "invocation" else nom, 2.0, 0.01)
		if nom == "invocation":
			cible.add_to_group(&"invocations")
		var technique := EssaiNouveautes.ETOURDI if nom == "boss_ruines" else EN_L_AIR
		cible.statuts.appliquer(technique, joueur, null, 1, 3.0)
		cible.statuts.appliquer(EN_L_AIR, joueur)
		await photographe._images(4)
		joueur.combat._lancer_speciale()
		await _finir(photographe)
		await photographe._images(5)
		print("ESSAI Cendre de grâce après ", nom, " : + ",
			snappedf(ObjetCendre.part_gagnee(joueur) * 100.0, 0.1), " %")
	var solide := await _en_place(photographe, "squelette", 2.0)
	solide.statuts.appliquer(EN_L_AIR, joueur)
	await photographe._images(4)
	var vie := solide.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await _finir(photographe)
	print("ESSAI Cendre de grâce, Lotus suivant : dégâts ",
		snappedf(vie - solide.points_de_vie.actuels, 0.1), " (attendu 115 × 1,07 = 123)")
	joueur.objets.clear()
