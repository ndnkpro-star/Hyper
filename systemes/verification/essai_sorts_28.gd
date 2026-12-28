# essai_sorts_28.gd
# Les sorts et les invocations du lot du 28/12/2026 (étapes 579 à 581), joués pour de vrai pendant
# la séance « -- --photos --reglages --sorts » : Envol, Embrasement 3, Surcharge 3, Tempête de
# fuego, la flaque de la Résurgence (sous un mur, la morsure), Âme sœur, The Lover et The Loved.
class_name EssaiSorts28
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const LOIN := Vector3(-5.0, 0.0, 2.0)


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	for cas: Array in [["envol", false], ["envol", true], ["envol_3", false]]:
		await _l_envol(photographe, cas[0], cas[1])
	await _l_embrasement(photographe)
	await _la_surcharge(photographe)
	await _la_tempete(photographe)
	await _la_flaque(photographe)
	await _l_ame_soeur(photographe)
	await _the_lover(photographe)
	await _the_loved(photographe)
	for nom: String in ["resurgence", "rouquine", "ame_soeur"]:
		await _avec_un_sort_relancable(photographe, nom)


static func _pertes(cible: Ennemi) -> PackedStringArray:
	var pertes := PackedStringArray()
	cible.points_de_vie.degats_subis.connect(
		func(montant: float, force: float) -> void: pertes.append("%.0f(×%.1f)" % [montant, force]))
	return pertes


# Trois ennemis sur le chemin, un mur au milieu ; « couches » : ils sont à terre.
static func _l_envol(photographe: Node, sort: String, couches: bool) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(LOIN, LOIN + PROFIL)
	var joueur: Joueur = photographe.joueur
	var cibles: Array[Ennemi] = []
	for loin: float in [1.8, 5.0, 8.4]:
		cibles.append(photographe._poser("squelette", LOIN + PROFIL * loin
			+ Vector3(0.3, 0.0, 0.9), 60.0) as Ennemi)
	var mur := _un_mur(photographe, LOIN + PROFIL * 3.4)
	await photographe._images(40)
	if couches:
		for cible in cibles:
			ProjectionEnnemi.faire_tomber(cible, PROFIL)
			ProjectionEnnemi.tenir_a_terre(cible, 1.6)
		await photographe._images(24)
	var depart := joueur.global_position
	photographe._lancer_le_sort(sort)
	var nom := "%s%s" % [sort, "-a-terre" if couches else ""]
	var vies: Array[float] = []
	for cible in cibles:
		vies.append(cible.points_de_vie.actuels)
	for i in 60:
		await photographe._images(1)
		if i % 6 == 0 and not couches:
			await PhotosRessenti._photo(photographe, "%s-%02d" % [nom, i])
	await photographe._images(60)
	var texte := PackedStringArray()
	for i in cibles.size():
		texte.append("%.0f" % (vies[i] - cibles[i].points_de_vie.actuels))
	print("ESSAI ", nom, " : avance de %.1f m, dégâts " % joueur.global_position.distance_to(depart),
		" / ".join(texte), " ; ", EssaiNouveautes._heros(joueur))
	mur.queue_free()


static func _un_mur(photographe: Node, lieu: Vector3) -> StaticBody3D:
	var mur := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var boite := BoxShape3D.new()
	boite.size = Vector3(0.5, 2.0, 3.0)
	collision.shape = boite
	mur.add_child(collision)
	var forme := BoxMesh.new()
	forme.size = boite.size
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	mur.add_child(dessin)
	photographe.partie.salle_actuelle.add_child(mur)
	mur.global_position = photographe.centre + lieu + Vector3.UP
	return mur


static func _l_embrasement(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var cible: Ennemi = photographe._poser("boss_ruines", Vector3(0.6, 0.0, -2.4), 10.0)
	await photographe._images(40)
	cible.statuts.appliquer(BRULURE, joueur, null, 20)
	joueur.points_de_vie.actuels = 1000.0
	var pertes := _pertes(cible)
	photographe._lancer_le_sort("embrasement_3")
	for i in 330:
		await photographe._images(1)
		if i in [100, 170, 196, 204, 212, 230, 270]:
			await PhotosRessenti._photo(photographe, "embrasement-3-%03d" % i)
	var zones := photographe.get_tree().root.find_children("*", "ZoneRonde", true, false)
	print("ESSAI embrasement 3 : dégâts ", " ".join(pertes), " ; soigné de ",
		roundi(joueur.points_de_vie.actuels - 1000.0), " PV, sol en feu ",
		"%.1f m" % (zones[0] as ZoneRonde).grandeur if not zones.is_empty() else "AUCUN")
	await photographe._images(200)


# Intangible pendant un combo, pas en dehors.
static func _la_surcharge(photographe: Node) -> void:
	for niveau: String in ["surcharge", "surcharge_2", "surcharge_3"]:
		await EssaiNouveautes._place(photographe, "epee")
		var joueur: Joueur = photographe.joueur
		var cible: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, -0.2), 60.0)
		await photographe._images(40)
		photographe._lancer_le_sort(niveau)
		await photographe._images(20)
		var coup := Coup.new()
		coup.source = cible
		coup.degats = 10.0
		var vie := joueur.points_de_vie.actuels
		joueur.recevoir_coup(coup)
		var debout := vie - joueur.points_de_vie.actuels
		await photographe._images(40)
		joueur.combat._lancer(joueur.combat.arme.combo[0], false, Arme.Partie.COMBO)
		await photographe._images(6)
		await PhotosRessenti._photo(photographe, "%s-combo" % niveau)
		var deuxieme := Coup.new()
		deuxieme.source = cible
		deuxieme.degats = 10.0
		vie = joueur.points_de_vie.actuels
		joueur.recevoir_coup(deuxieme)
		var duree := 0
		while joueur.statuts.produit(&"facteur_vitesse_attaque") > 1.01 and duree < 700:
			await photographe._images(1)
			duree += 1
		print("ESSAI ", niveau, " : coup reçu debout %.0f PV, pendant un combo %.0f PV, encore " \
			% [debout, vie - joueur.points_de_vie.actuels], "%.1f s de Surcharge, recharge %.0f s" \
			% [duree / 60.0 + 1.1, joueur.lanceur_sort.sort.recharge])


static func _la_tempete(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var cible: Ennemi = photographe._poser("squelette", Vector3(1.4, 0.0, -1.0), 60.0)
	await photographe._images(40)
	photographe._donner("tempete_de_fuego")
	photographe._donner("tempete_de_fuego_2")
	EssaiCombinaisons._lancer_la_tempete(photographe)
	var haut := 0.0
	var en_l_air := 0
	for i in 420:
		await photographe._images(1)
		if is_instance_valid(cible):
			haut = maxf(haut, ProjectionEnnemi.hauteur_de(cible))
			en_l_air += 1 if ProjectionEnnemi.hauteur_de(cible) > 0.2 else 0
		if i in [60, 90, 120, 160, 220, 300]:
			await PhotosRessenti._photo(photographe, "tempete-%03d" % i)
	print("ESSAI tempête de fuego : l'ennemi monte à %.1f m, en l'air %.1f s" \
		% [haut, en_l_air / 60.0])


static func _la_flaque(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3(-2.2, 0.0, 0.0), Vector3(2.0, 0.0, 0.0))
	photographe._lancer_le_sort("resurgence_2")
	await photographe._images(30)
	var mur := _un_mur(photographe, Vector3(-0.8, 0.0, 0.0))
	var cible: Ennemi = photographe._poser("squelette", Vector3(-3.6, 0.0, 0.0), 60.0)
	await photographe._images(20)
	var pertes := _pertes(cible)
	Input.action_press(&"sort")
	joueur.lanceur_sort.effet_en_cours.bouton_sort()
	Input.action_press(&"deplacement_droite")
	var plus_loin := -99.0
	for i in 60:
		await photographe._images(1)
		plus_loin = maxf(plus_loin, joueur.global_position.x - photographe.centre.x)
		if i in [16, 26, 36]:
			await PhotosRessenti._photo(photographe, "flaque-mur-%02d" % i)
	Input.action_release(&"deplacement_droite")
	Input.action_press(&"deplacement_gauche")
	for i in 130:
		await photographe._images(1)
		if i % 6 == 0 and i >= 24 and i < 90:
			await PhotosRessenti._photo(photographe, "flaque-morsure-%03d" % i)
		if joueur.global_position.x - photographe.centre.x < -4.0:
			Input.action_release(&"deplacement_gauche")
	Input.action_release(&"deplacement_gauche")
	Input.action_release(&"sort")
	await photographe._images(40)
	print("ESSAI flaque : passe de l'autre côté du mur (x = %.1f, mur à -0,8), morsures " % plus_loin,
		" ".join(pertes), " ; ", EssaiNouveautes._heros(joueur))
	mur.queue_free()
	await _la_flaque_au_bord(photographe)


# La source est contre le mur du bord : la flaque passe sous les murs, mais reste dans la salle.
static func _la_flaque_au_bord(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var sol := Salle.limites_du_sol(photographe.partie.salle_actuelle.point_depart, 0.0)
	var centre: Vector3 = photographe.centre
	var bord := Vector3(sol.end.x - 1.4, 0.0, sol.get_center().y) - centre
	photographe._placer_le_heros(bord, bord + Vector3.RIGHT)
	photographe._lancer_le_sort("resurgence_2")
	await photographe._images(30)
	Input.action_press(&"sort")
	joueur.lanceur_sort.effet_en_cours.bouton_sort()
	Input.action_press(&"deplacement_droite")
	await photographe._images(70)
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"sort")
	var dehors := joueur.global_position.x - sol.end.x
	await photographe._images(40)
	print("ESSAI flaque au bord : %d rectangle(s) de sol, dépasse le bord de %.2f m, puis debout "
		% [Salle.rectangles_du_sol(joueur).size(), dehors], "à %.2f m du bord ; "
		% (sol.end.x - joueur.global_position.x), EssaiNouveautes._heros(joueur))


# Un boss loin, un squelette tout près du héros : elle choisit le boss, et ne suit pas le héros.
static func _l_ame_soeur(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3(-5.0, 0.0, 3.0), Vector3(0.0, 0.0, 0.0))
	photographe._poser("squelette", Vector3(-3.4, 0.0, 2.4), 60.0)
	var boss: Ennemi = photographe._poser("boss_ruines", Vector3(5.0, 0.0, -3.0), 4.0)
	await photographe._images(30)
	photographe._lancer_le_sort("ame_soeur")
	var pertes := _pertes(boss)
	await photographe._images(360)
	var elles := photographe.get_tree().root.find_children("*", "AmeSoeur", true, false)
	if elles.is_empty():
		print("ESSAI âme sœur : PAS LÀ")
		return
	var ame := elles[0] as AmeSoeur
	print("ESSAI âme sœur : vise ", ame.cible.name if is_instance_valid(ame.cible) else "personne",
		", à %.1f m du héros, à %.1f m du boss, coups sur le boss " % [
		ame.global_position.distance_to(joueur.global_position),
		ame.global_position.distance_to(boss.global_position)], pertes.size())
	await PhotosRessenti._photo(photographe, "ame-soeur")
	ame.renvoyer()


static func _invoquer(photographe: Node, nom: String) -> CompagnonAmour:
	EssaiCombinaisons._renvoyer_le_compagnon(photographe)
	await photographe._images(3)
	photographe._donner(nom)
	photographe.joueur.lanceur_sort.sort_lance.emit(EssaiCombinaisons.SORT)
	await photographe._images(10)
	return AppelCompagnon.de(photographe.joueur).compagnon


static func _the_lover(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var boss: Ennemi = photographe._poser("boss_ruines", Vector3(1.0, 0.0, -4.0), 40.0)
	await photographe._images(30)
	var ange := await _invoquer(photographe, "the_lover")
	var vie := joueur.points_de_vie.actuels
	var pertes := _pertes(boss)
	var a_terre := 0
	for i in 1100:
		await photographe._images(1)
		if is_instance_valid(boss) and ProjectionEnnemi.est_a_terre(boss):
			a_terre += 1
			if a_terre in [4, 40]:
				await PhotosRessenti._photo(photographe, "lover-boss-a-terre-%02d" % a_terre)
	print("ESSAI The Lover : là ", is_instance_valid(ange), ", le héros passe de %.0f à %.0f PV, " \
		% [vie, joueur.points_de_vie.actuels], "coups sur le boss ", " ".join(pertes),
		", à terre %.1f s" % (a_terre / 60.0))


static func _the_loved(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 200.0
	joueur.points_de_vie.actuels = 200.0
	var ennemis: Array[Ennemi] = []
	for place: Vector3 in [Vector3(3.6, 0.0, -3.0), Vector3(4.6, 0.0, -2.0), Vector3(-6.0, 0.0, -3.0)]:
		var ennemi := photographe._poser("squelette", place, 60.0) as Ennemi
		ennemi.vitesse = 3.0
		ennemis.append(ennemi)
	var ange := await _invoquer(photographe, "the_loved") as TheLoved
	var charmes := 0
	var plus_pres := 99.0
	for i in 420:
		await photographe._images(1)
		if not is_instance_valid(ange):
			break
		var combien := 0
		for ennemi in ennemis:
			combien += 1 if ennemi.statuts.a_le_statut(&"charme") else 0
		charmes = maxi(charmes, combien)
		plus_pres = minf(plus_pres, ange.global_position.distance_to(ennemis[1].global_position))
		if i in [120, 240, 360]:
			await PhotosRessenti._photo(photographe, "loved-%03d" % i)
	print("ESSAI The Loved : ", charmes, " ennemis charmés, à %.1f m du groupe" % plus_pres)
	if not is_instance_valid(ange):
		print("ESSAI The Loved : PAS LÀ")
		return
	var pertes := _pertes(ennemis[1])
	ange._subir(99999.0)
	for i in 260:
		await photographe._images(1)
		if i % 14 == 0 and i < 200:
			await PhotosRessenti._photo(photographe, "loved-mort-%03d" % i)
	print("ESSAI The Loved, sa mort : un voisin perd ", " ".join(pertes), " (attendu 600)")


# Avec un sort qu'on relance : le compagnon doit venir quand même, et revenir.
static func _avec_un_sort_relancable(photographe: Node, sort: String) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	EssaiCombinaisons._renvoyer_le_compagnon(photographe)
	await photographe._images(3)
	photographe._poser("squelette", Vector3(3.0, 0.0, -3.0), 60.0)
	photographe._donner("the_lover")
	photographe._lancer_le_sort(sort)
	await photographe._images(60)
	var appel := AppelCompagnon.de(photographe.joueur)
	var premier := is_instance_valid(appel.compagnon)
	if premier:
		appel.compagnon.queue_free()
	await photographe._images(3)
	appel.avant_retour = 0.0
	photographe.joueur.lanceur_sort.charges = 1
	Input.action_press(&"sort")
	await photographe._images(4)
	Input.action_release(&"sort")
	await photographe._images(30)
	print("ESSAI The Lover avec ", sort, " : au lancer ", premier, ", à la relance ",
		is_instance_valid(appel.compagnon))
	EssaiCombinaisons._renvoyer_le_compagnon(photographe)
