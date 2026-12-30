# essai_valseuse.gd
# La ronde de glace de la Valseuse de givre (étape 636), jouée pour de vrai pendant la séance
# « -- --monde 2 --photos --reglages --valseuse » : la ronde entière (elle patine, elle s'enferme,
# rien ne la touche, les danseuses attaquent, le cercle se fissure puis se brise), le héros pris
# dedans, deux tranches de vie d'un coup, la ronde qui attend la fin d'un break, la place choisie
# dans les trois arènes, puis un vrai combat jusqu'au bout.
class_name EssaiValseuse
extends RefCounted

const PLACE := Vector3(0.0, 0.0, -4.5)
const JAMAIS: float = 9999.0
const ARENES: Array[String] = ["arene_boss", "arene_boss_cour", "arene_boss_croix"]


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _la_ronde(photographe)
	await _pris_dedans(photographe)
	await _pendant_un_break(photographe)
	await _les_places(photographe)
	await _un_vrai_combat(photographe)


# La Valseuse seule avec le héros ; elle ne fait que ce qu'on lui demande.
static func _en_place(photographe: Node, calme: bool = true) -> ValseuseGivre:
	await EssaiNouveautes._place(photographe, "epee")
	var elle := photographe._poser("valseuse_givre", PLACE, 1.0) as ValseuseGivre
	elle.add_to_group(BarreBoss.GROUPE)
	if calme:
		elle.seuil_colere = 0.0
		elle.temps_avant_arabesque = JAMAIS
		elle.temps_avant_verglas = JAMAIS
		elle.temps_avant_stalactites = JAMAIS
		elle.temps_avant_miroirs = JAMAIS
		elle.distance_balayage = 0.0
	while elle.temps_apparition > 0.0:
		await photographe._images(1)
	await photographe._images(30)
	return elle


static func _blesser(elle: ValseuseGivre, part: float) -> void:
	elle.points_de_vie.subir_degats(elle.points_de_vie.maximum * part, 0.0)


# Attend cette phase de la ronde ; renvoie le nombre d'images passées (-1 : jamais venue).
static func _attendre(photographe: Node, elle: ValseuseGivre, phase: RondeDeGlace.Phase,
		au_plus: int = 600) -> int:
	for i in au_plus:
		if elle.ronde.phase == phase:
			return i
		await photographe._images(1)
	return -1


# (Une danseuse vaincue depuis un moment n'existe plus : on ne garde que les autres.)
static func _vivantes(elle: ValseuseGivre) -> Array[DanseuseGivre]:
	var resultat: Array[DanseuseGivre] = []
	for noeud: Variant in elle.ronde.danseuses:
		if is_instance_valid(noeud) and (noeud as Ennemi).etat != Ennemi.Etat.MORT:
			resultat.append(noeud as DanseuseGivre)
	return resultat


static func _a_plat(de: Vector3, vers: Vector3) -> float:
	return Vector2(de.x - vers.x, de.z - vers.z).length()


static func _la_ronde(photographe: Node) -> void:
	var elle := await _en_place(photographe)
	var joueur: Joueur = photographe.joueur
	_blesser(elle, 0.29)
	await photographe._images(20)
	print("ESSAI Valseuse, 29 % perdus : phase ", elle.ronde.phase, " (0 attendu)")
	_blesser(elle, 0.02)
	var attente := await _attendre(photographe, elle, RondeDeGlace.Phase.PATINE)
	var images := 0
	while elle.ronde.phase == RondeDeGlace.Phase.PATINE and images < 600:
		await photographe._images(1)
		images += 1
		if images % 20 == 0:
			await PhotosRessenti._photo(photographe, "patine-%03d" % images)
	var cercle := elle.ronde.cercle
	print("ESSAI Valseuse, 31 % perdus : ronde après ", attente, " images, patine ",
		"%.1f s" % (images / 60.0), ", cercle à %.1f m du héros" % _a_plat(
		cercle.global_position, joueur.global_position), ", danseuses ", elle.ronde.danseuses.size())
	for i in 4:
		await photographe._images(18)
		await PhotosRessenti._photo(photographe, "enfermee-%d" % i)
	await _rien_ne_la_touche(photographe, elle, cercle)
	await _les_danseuses_attaquent(photographe, elle, cercle)
	await _les_vaincre(photographe, elle, cercle)
	# La 2e ronde, à 60 % perdus ; puis la 3e, à 90 %.
	for part: float in [0.29, 0.3]:
		_blesser(elle, part)
		var venue := await _attendre(photographe, elle, RondeDeGlace.Phase.ENFERMEE)
		print("ESSAI Valseuse, il lui reste ", roundi(100.0 * elle.points_de_vie.actuels
			/ elle.points_de_vie.maximum), " % : enfermée après ", venue, " images")
		for danseuse in _vivantes(elle):
			danseuse.points_de_vie.subir_degats(99999.0)
		await _attendre(photographe, elle, RondeDeGlace.Phase.AUCUNE)
		await photographe._images(40)
	elle.queue_free()


# Des coups d'épée et une boule de feu sur le cercle, un coup et une brûlure sur elle.
static func _rien_ne_la_touche(
		photographe: Node, elle: ValseuseGivre, cercle: CercleDeGlace) -> void:
	var joueur: Joueur = photographe.joueur
	var vie := elle.points_de_vie.actuels
	var centre: Vector3 = photographe.centre
	var milieu := cercle.global_position - centre
	var vers := (joueur.global_position - cercle.global_position).normalized()
	photographe._placer_le_heros(milieu + vers * (cercle.rayon + 1.0), milieu)
	for coup: String in ["epee/fend_terre", "epee/onde_tranchante"]:
		photographe._frapper(coup)
		await photographe._images(24)
		await PhotosRessenti._photo(photographe, "bloque-%s" % coup.get_file())
		await photographe._images(50)
	photographe._placer_le_heros(milieu + vers * (cercle.rayon + 3.0), milieu)
	photographe._lancer_le_sort("boule_de_feu")
	await photographe._images(80)
	var coup_direct := Coup.new()
	coup_direct.degats = 500.0
	coup_direct.source = joueur
	elle.recevoir_coup(coup_direct)
	elle.subir_degats_statut(500.0, load("res://donnees/statuts/brulure.tres") as Statut, joueur)
	print("ESSAI Valseuse, enfermée : elle perd ", roundi(vie - elle.points_de_vie.actuels),
		" PV (0 attendu), protégée ", ProtectionEnnemi.est_protege(elle), ", visable ",
		elle.peut_etre_touche(), ", quarts debout ", cercle.quarts_debout)


# 12 secondes sans bouger puis 8 en marchant : les coups reçus, et où sont les danseuses.
static func _les_danseuses_attaquent(
		photographe: Node, elle: ValseuseGivre, cercle: CercleDeGlace) -> void:
	var joueur: Joueur = photographe.joueur
	var degats: Array[int] = []
	var noter := func(coup: Coup) -> void: degats.append(roundi(coup.degats))
	joueur.coup_recu.connect(noter)
	var dedans := 0
	var serrees := JAMAIS
	var loin := 0.0
	for i in 60 * 20:
		joueur.points_de_vie.actuels = joueur.points_de_vie.maximum
		if i >= 60 * 12:
			Input.action_press(&"deplacement_droite" if i % 120 < 60 else &"deplacement_gauche")
			Input.action_release(&"deplacement_gauche" if i % 120 < 60 else &"deplacement_droite")
		await photographe._images(1)
		if i in [150, 180, 200, 400, 420]:
			await PhotosRessenti._photo(photographe, "ronde-%03d" % i)
		var places: Array[Vector3] = []
		for danseuse in _vivantes(elle):
			if _a_plat(danseuse.global_position, cercle.global_position) < cercle.rayon:
				dedans += 1
			loin = maxf(loin, _a_plat(danseuse.global_position, joueur.global_position))
			for autre in places:
				serrees = minf(serrees, _a_plat(autre, danseuse.global_position))
			places.append(danseuse.global_position)
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"deplacement_gauche")
	joueur.coup_recu.disconnect(noter)
	print("ESSAI Valseuse, 20 s avec les danseuses : coups reçus ", degats, ", dans le cercle ",
		dedans, " (0 attendu), au plus près l'une de l'autre %.1f m, la plus loin à %.1f m" % [
		serrees, loin])


static func _les_vaincre(photographe: Node, elle: ValseuseGivre, cercle: CercleDeGlace) -> void:
	var suite := PackedStringArray()
	for i in RondeDeGlace.NOMBRE:
		var restantes := _vivantes(elle)
		if restantes.is_empty():
			break
		restantes[0].points_de_vie.subir_degats(99999.0)
		await photographe._images(6)
		suite.append(str(cercle.quarts_debout if is_instance_valid(cercle) else -1))
		await photographe._images(14)
		await PhotosRessenti._photo(photographe, "fissure-%d" % i)
		await photographe._images(30)
	await photographe._images(60)
	print("ESSAI Valseuse, danseuses vaincues : quarts debout ", ", ".join(suite), " ; phase ",
		elle.ronde.phase, " (0 attendu), cercle encore là ", is_instance_valid(cercle),
		", visable ", elle.peut_etre_touche(), ", état ", elle.etat)


# Le héros au milieu du cercle qu'elle trace : il doit être dehors quand il se ferme. Et 65 % de
# vie perdus d'un seul coup : une seule ronde.
static func _pris_dedans(photographe: Node) -> void:
	var elle := await _en_place(photographe)
	var joueur: Joueur = photographe.joueur
	_blesser(elle, 0.65)
	await _attendre(photographe, elle, RondeDeGlace.Phase.PATINE)
	var cercle := elle.ronde.cercle
	joueur.global_position = cercle.global_position + Vector3(0.3, 0.0, 0.2)
	joueur.reset_physics_interpolation()
	var images := 0
	while elle.ronde.phase == RondeDeGlace.Phase.PATINE and images < 600:
		await photographe._images(1)
		images += 1
		if images in [10, 30, 60]:
			await PhotosRessenti._photo(photographe, "dedans-%02d" % images)
	await photographe._images(20)
	print("ESSAI Valseuse, le héros pris dedans : à %.1f m du milieu (rayon %.1f)" % [
		_a_plat(joueur.global_position, cercle.global_position), cercle.rayon])
	for danseuse in _vivantes(elle):
		danseuse.points_de_vie.subir_degats(99999.0)
	await _attendre(photographe, elle, RondeDeGlace.Phase.AUCUNE)
	await photographe._images(120)
	print("ESSAI Valseuse, 65 % perdus d'un coup : tranches payées ", elle.ronde.tranches,
		", phase ", elle.ronde.phase, " (2 et 0 attendus)")
	elle.queue_free()


# Brisée (à terre) quand elle passe les 30 % : la ronde attend qu'elle se relève.
static func _pendant_un_break(photographe: Node) -> void:
	var elle := await _en_place(photographe)
	elle.points_de_vie.subir_degats(elle.points_de_vie.maximum * 0.05, 40.0)
	await photographe._images(20)
	var brisee := BarreBreak.est_brise(elle)
	_blesser(elle, 0.3)
	await photographe._images(30)
	var pendant := elle.ronde.phase
	var images := await _attendre(photographe, elle, RondeDeGlace.Phase.PATINE, 900)
	print("ESSAI Valseuse, pendant un break (", brisee, ") : phase ", pendant,
		" (0 attendu), ronde %.1f s après" % (images / 60.0), ", brisée ", BarreBreak.est_brise(elle))
	# Vaincue pendant sa ronde : plus rien ne doit rester.
	await _attendre(photographe, elle, RondeDeGlace.Phase.ENFERMEE)
	await photographe._images(30)
	elle.points_de_vie.subir_degats(999999.0)
	await photographe._images(90)
	var arbre := photographe.get_tree()
	print("ESSAI Valseuse, vaincue enfermée : cercles ",
		arbre.get_nodes_in_group(CercleDeGlace.GROUPE).size(), ", danseuses ",
		arbre.get_nodes_in_group(&"ennemis").size(), " (0 et 0 attendus)")


# Dans les trois arènes : la place du cercle est libre, d'où qu'elle parte.
static func _les_places(photographe: Node) -> void:
	for arene in ARENES:
		var partie: Partie = photographe.partie
		var type := partie.monde.type_boss.duplicate() as TypeSalle
		type.plans = [load("res://niveaux/salles/%s.tscn" % arene) as PackedScene]
		partie._changer_de_salle(type)
		await photographe._images(2)
		await photographe._attendre_la_salle()
		photographe.get_tree().call_group(&"ennemis", "queue_free")
		await photographe._images(3)
		var joueur: Joueur = photographe.joueur
		var sol := Salle.limites_du_sol(partie.salle_actuelle.point_depart, 1.0)
		photographe.centre = Vector3(sol.get_center().x, 0.0, sol.get_center().y)
		var elle := photographe._poser("valseuse_givre", Vector3.ZERO, 1.0) as ValseuseGivre
		await photographe._images(20)
		elle.process_mode = Node.PROCESS_MODE_DISABLED
		elle.cible = joueur
		var libres := 0
		var ecarts := Vector2(JAMAIS, 0.0)
		for i in 40:
			var place := Vector3(randf_range(sol.position.x, sol.end.x), 0.0,
				randf_range(sol.position.y, sol.end.y))
			joueur.global_position = elle._au_sol_le_plus_proche(place)
			await photographe._images(1)
			var centre := elle.ronde._choisir_le_centre()
			var ecart := _a_plat(centre, joueur.global_position)
			ecarts = Vector2(minf(ecarts.x, ecart), maxf(ecarts.y, ecart))
			if elle.ronde._place_libre(centre):
				libres += 1
		print("ESSAI Valseuse, places dans ", arene, " : ", libres, " libres sur 40, à %.1f m du " % [
			ecarts.x], "héros au moins, %.1f m au plus" % ecarts.y)
		elle.queue_free()
		await photographe._images(3)


# Un vrai combat : elle perd sa vie peu à peu, le héros marche et vient à bout des danseuses.
static func _un_vrai_combat(photographe: Node) -> void:
	var elle := await _en_place(photographe, false)
	elle.vitesse = 3.4
	elle.distance_attaque = 2.0
	var joueur: Joueur = photographe.joueur
	var suite := PackedStringArray()
	var derniere := ""
	var i := 0
	while is_instance_valid(elle) and elle.etat != Ennemi.Etat.MORT and i < 60 * 110:
		i += 1
		joueur.points_de_vie.actuels = joueur.points_de_vie.maximum
		Input.action_press(&"deplacement_droite" if i % 100 < 50 else &"deplacement_gauche")
		Input.action_release(&"deplacement_gauche" if i % 100 < 50 else &"deplacement_droite")
		await photographe._images(1)
		if not is_instance_valid(elle):
			break
		var nom := ["", "RONDE : patine", "RONDE : enfermée"][elle.ronde.phase] as String
		if nom.is_empty():
			if i % 60 == 0:
				_blesser(elle, 0.018)
			if elle.etat == Ennemi.Etat.PREPARATION or elle.etat == Ennemi.Etat.ACTIVE:
				nom = elle.attaque_en_cours.nom
		elif elle.ronde.phase == RondeDeGlace.Phase.ENFERMEE and i % 150 == 0:
			for danseuse in _vivantes(elle).slice(0, 1):
				danseuse.points_de_vie.subir_degats(99999.0)
		if nom != derniere and not nom.is_empty():
			suite.append("%d s %s" % [roundi(i / 60.0), nom])
		derniere = nom
		if i % (60 * 9) == 0:
			await PhotosRessenti._photo(photographe, "combat-%03d" % roundi(i / 60.0))
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"deplacement_gauche")
	print("ESSAI Valseuse, un vrai combat (", roundi(i / 60.0), " s) : ", ", ".join(suite))
