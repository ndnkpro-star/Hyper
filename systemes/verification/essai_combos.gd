# essai_combos.gd
# Le lot du 25/12/2026, 3e partie (étape 562), joué pour de vrai pendant la séance
# « -- --photos --reglages --combos » :
# - des ENCHAÎNEMENTS de trois coups, avec la spéciale (ou l'attaque chargée) au bout, sur un
#   ennemi seul. Pour chacun : ce que fait chaque coup (dégâts, distance, hauteur), et la part du
#   temps où l'ennemi est « malmené » (en l'air, projeté ou à terre : il ne peut rien faire).
#   Le combo préféré de la personne (Assaut aérien, Harpon de lame, Saut en vrille) sert de repère ;
# - les corrections du lot : le Super bingo, le Blaster, le Retourné et le Poing-canon.
# Avec « --combos --seulement-combos » : les enchaînements seuls.
# Avec « --combos --recettes » : des enchaînements où la spéciale vient AU MILIEU (« S »), idée de
# la personne (25/12/2026). Deux règles sont simulées ICI SEULEMENT, pas dans le jeu : le combo
# reprend où il en était après une spéciale, et la spéciale est toujours prête.
class_name EssaiCombos
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const DEPART := EssaiLotus.DEPART
const LOTERIE: String = "res://donnees/salles/loterie.tres"
## Le joueur appuie sur la spéciale ce nombre d'images après le dernier coup (0,1 s).
const REACTION: int = 6
const IMAGES_MAX: int = 720
## Une photo toutes les tant d'images (avec « --en-photos »), pendant les 3 premières secondes.
const PAS_PHOTOS: int = 7

## [arme, distance de l'ennemi au départ, les trois coups, ce qui prolonge]
const COMBOS: Array = [
	["epee", 3.0, ["assaut_aerien", "harpon_de_lame", "saut_en_vrille"], ""],
	["taijutsu", 1.8, ["retourne_acrobatique", "bicyclette", "dragon_levant"], "lotus"],
	["taijutsu", 1.8, ["retourne_acrobatique", "pied_volant", "poing_canon"], "poursuite_lunaire"],
	["taijutsu", 1.8, ["uppercut_celeste", "retourne_acrobatique", "poing_canon"],
		"poursuite_lunaire"],
	["taijutsu", 4.0, ["poing_canon", "bicyclette", "retourne_acrobatique"], "poursuite_lunaire"],
	["taijutsu", 4.0, ["bicyclette", "poing_eclair", "retourne_acrobatique"], "poursuite_lunaire"],
	["jet", 5.0, ["deux_shurikens", "trois_kunai", "shuriken_geant"], "chargee"],
	["jet", 5.0, ["danse_des_ombres", "parchemin_explosif", "shuriken_explosif"], "chargee"],
	["jet", 5.0, ["danse_des_ombres", "parchemin_explosif", "toupie_celeste"], "chargee"],
	["jet", 5.0, ["shuriken_explosif", "danse_des_ombres", "parchemin_explosif"], "chargee"],
	["jet", 3.0, ["parchemin_explosif", "toupie_celeste", "danse_des_ombres"], "chargee"],
	["taijutsu", 1.8, ["retourne_acrobatique", "rush", "uppercut_celeste"], "lotus"],
	["taijutsu", 4.0, ["poing_canon", "rush", "dragon_levant"], "lotus"],
	["jet", 5.0, ["shuriken_explosif", "toupie_celeste", "danse_des_ombres"], "chargee"],
]

## [arme, distance au départ, la spéciale (vide : celle de base), l'enchaînement (« S » = elle)]
const RECETTES: Array = [
	["taijutsu", 1.8, "poursuite_lunaire",
		["retourne_acrobatique", "S", "dragon_levant", "poing_canon", "S"]],
	["taijutsu", 1.8, "poursuite_lunaire",
		["retourne_acrobatique", "S", "uppercut_celeste", "poing_canon", "S"]],
	["taijutsu", 1.8, "lotus",
		["uppercut_celeste", "S", "retourne_acrobatique", "bicyclette", "S"]],
	["taijutsu", 1.8, "lotus",
		["poing_eclair", "S", "balayage_lunaire", "dragon_levant", "S"]],
	["epee", 2.0, "", ["fend_terre", "S", "assaut_aerien", "harpon_de_lame", "S"]],
	["epee", 2.0, "", ["fend_terre", "S", "assaut_aerien", "saut_en_vrille", "S"]],
	["epee", 2.0, "", ["assaut_aerien", "S", "harpon_de_lame", "saut_en_vrille", "S"]],
]


static func tout(photographe: Node) -> void:
	if OS.get_cmdline_user_args().has("--recettes"):
		photographe.get_window().size = EssaiLotus.LARGE
		await photographe._images(20)
		for rang in RECETTES.size():
			await _une_recette(photographe, rang)
		return
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	for rang in COMBOS.size():
		await _un_combo(photographe, rang)
	if OS.get_cmdline_user_args().has("--seulement-combos"):
		return
	await _les_portees(photographe)
	await _le_blaster(photographe)
	# (En dernier : il laisse la fenêtre de choix ouverte.)
	await _le_super_bingo(photographe)


static func _a(nombre: float) -> float:
	return snappedf(nombre, 0.1)


# --- Les enchaînements --------------------------------------------------------------------------

static func _un_combo(photographe: Node, rang: int) -> void:
	var reglages: Array = COMBOS[rang]
	var arme: String = reglages[0]
	var fin: String = reglages[3]
	await EssaiNouveautes._place(photographe, arme)
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var joueur: Joueur = photographe.joueur
	var combat := joueur.combat
	combat.arme.combo.clear()
	for coup: String in reglages[2]:
		combat.arme.combo.append(load("res://donnees/armes/%s/%s.tres" % [arme, coup]) as Attaque)
	if not fin.is_empty() and fin != "chargee":
		combat.arme.equiper_speciale(
			load("res://donnees/armes/%s/%s.tres" % [arme, fin]) as SpecialeArme)
	combat.recharge_speciale = 0.0
	combat.index_combo = 0
	var cible: Ennemi = photographe._poser(
		"squelette", DEPART + PROFIL * float(reglages[1]), 60.0)
	await photographe._images(40)
	var carnet := Carnet.new()
	carnet.commencer(joueur, cible)
	combat.attaque_lancee.connect(carnet.noter_un_coup)
	carnet.nom_photos = "combo-%02d" % rang if OS.get_cmdline_user_args().has("--en-photos") else ""
	await _jouer(photographe, carnet, fin)
	combat.attaque_lancee.disconnect(carnet.noter_un_coup)
	carnet.ecrire("%d %s" % [rang, arme])


# Le joueur appuie sans arrêt : trois coups, la spéciale, puis trois autres coups.
static func _jouer(photographe: Node, carnet: Carnet, fin: String) -> void:
	var joueur: Joueur = photographe.joueur
	var combat := joueur.combat
	var fini := false
	var attente := 0
	for i in IMAGES_MAX:
		await photographe._images(1)
		if not is_instance_valid(carnet.cible) or carnet.cible.etat == Ennemi.Etat.MORT:
			return
		carnet.suivre()
		if not carnet.nom_photos.is_empty() and i % PAS_PHOTOS == 0 and i <= 260:
			await PhotosRessenti._photo(photographe, "%s-%03d" % [carnet.nom_photos, i])
		var pret := combat.etat == CombatJoueur.Etat.LIBRE
		var au_bout := combat.etat == CombatJoueur.Etat.RECUPERATION
		if not pret and not au_bout:
			attente = 0
			continue
		if carnet.coups.size() == 3 and not fini:
			attente += 1
			if attente >= REACTION:
				fini = true
				joueur.viser_ennemi_proche(12.0)
				_prolonger(combat, fin)
		elif carnet.coups.size() >= 7:
			if pret:
				await photographe._images(50)
				return
		elif pret:
			joueur.viser_ennemi_proche(12.0)
			combat._lancer_coup_du_combo()
		else:
			joueur.viser_ennemi_proche(12.0)
			combat.demande_suivante = combat.peut_enchainer


# La spéciale au milieu du combo : l'enchaînement est joué deux fois de suite.
static func _une_recette(photographe: Node, rang: int) -> void:
	var reglages: Array = RECETTES[rang]
	var arme: String = reglages[0]
	var suite: Array = reglages[3]
	await EssaiNouveautes._place(photographe, arme)
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var joueur: Joueur = photographe.joueur
	var combat := joueur.combat
	combat.arme.combo.clear()
	for coup: String in suite:
		if coup != "S":
			combat.arme.combo.append(load("res://donnees/armes/%s/%s.tres" % [arme, coup]) as Attaque)
	if not String(reglages[2]).is_empty():
		combat.arme.equiper_speciale(
			load("res://donnees/armes/%s/%s.tres" % [arme, reglages[2]]) as SpecialeArme)
	var cible: Ennemi = photographe._poser(
		"squelette", DEPART + PROFIL * float(reglages[1]), 90.0)
	await photographe._images(40)
	var carnet := Carnet.new()
	carnet.commencer(joueur, cible)
	combat.attaque_lancee.connect(carnet.noter_un_coup)
	await _jouer_la_recette(photographe, carnet, suite)
	combat.attaque_lancee.disconnect(carnet.noter_un_coup)
	carnet.ecrire("R%d %s" % [rang, arme])


static func _jouer_la_recette(photographe: Node, carnet: Carnet, suite: Array) -> void:
	var combat: CombatJoueur = photographe.joueur.combat
	var place := 0
	var attente := 0
	for i in IMAGES_MAX:
		await photographe._images(1)
		if not is_instance_valid(carnet.cible) or carnet.cible.etat == Ennemi.Etat.MORT:
			return
		carnet.suivre()
		var pret := combat.etat == CombatJoueur.Etat.LIBRE
		var au_bout := combat.etat == CombatJoueur.Etat.RECUPERATION
		if not pret and not au_bout:
			attente = 0
			continue
		if place >= suite.size() * 2:
			if pret:
				await photographe._images(50)
				return
			continue
		attente += 1
		var coup: String = suite[place % suite.size()]
		if coup == "S":
			if attente < REACTION:
				continue
			combat.recharge_speciale = 0.0
			photographe.joueur.viser_ennemi_proche(12.0)
			combat._lancer_speciale()
		elif pret or combat.peut_enchainer:
			photographe.joueur.viser_ennemi_proche(12.0)
			combat.index_combo = suite.slice(0, place % suite.size()).filter(
				func(nom: String) -> bool: return nom != "S").size()
			combat._terminer_attaque()
			combat._lancer_coup_du_combo()
		else:
			continue
		place += 1
		attente = 0


static func _prolonger(combat: CombatJoueur, fin: String) -> void:
	combat.index_combo = 0
	if fin == "chargee":
		combat._lancer(combat.arme.attaque_chargee, false, Arme.Partie.CHARGEE)
	else:
		combat._lancer_speciale()


# Ce qui arrive à l'ennemi, image par image.
class Carnet:
	var joueur: Joueur = null
	var cible: Ennemi = null
	var coups: Array[Dictionary] = []
	var images: int = 0
	var malmene: int = 0
	var chemin: float = 0.0
	var avant: Vector3 = Vector3.ZERO
	var nom_photos: String = ""

	func commencer(heros: Joueur, ennemi: Ennemi) -> void:
		joueur = heros
		cible = ennemi
		avant = ennemi.global_position

	func noter_un_coup(attaque: Attaque) -> void:
		coups.append({
			"nom": attaque.nom, "a": images, "vie": cible.points_de_vie.actuels,
			"distance": joueur.global_position.distance_to(cible.global_position),
			"hauteur": ProjectionEnnemi.hauteur_de(cible), "haut": 0.0, "chemin": chemin,
			"a_terre": ProjectionEnnemi.est_a_terre(cible),
		})

	func suivre() -> void:
		images += 1
		chemin += avant.distance_to(cible.global_position)
		avant = cible.global_position
		if ProjectionEnnemi.est_a_terre(cible) or ProjectionEnnemi.dans_les_airs(cible) \
				or cible.statuts.est_immobilise():
			malmene += 1
		if not coups.is_empty():
			var dernier := coups[-1]
			dernier["haut"] = maxf(float(dernier["haut"]), ProjectionEnnemi.hauteur_de(cible))

	func ecrire(nom: String) -> void:
		if not is_instance_valid(cible):
			print("COMBO ", nom, " : l'ennemi a disparu")
			return
		var total := float(coups[0]["vie"]) - cible.points_de_vie.actuels
		print("COMBO ", nom, " : ", EssaiCombos._a(total), " dégâts en ",
			EssaiCombos._a(images / 60.0), " s, malmené ",
			roundi(100.0 * malmene / maxf(images, 1.0)), " %, l'ennemi a parcouru ",
			EssaiCombos._a(chemin), " m")
		for rang in coups.size():
			var coup := coups[rang]
			var suite := cible.points_de_vie.actuels
			var chemin_suite := chemin
			if rang + 1 < coups.size():
				suite = coups[rang + 1]["vie"]
				chemin_suite = coups[rang + 1]["chemin"]
			print("COMBO ", nom, "   ", EssaiCombos._a(int(coup["a"]) / 60.0), " s ", coup["nom"],
				" : ennemi à ", EssaiCombos._a(coup["distance"]), " m, haut de ",
				EssaiCombos._a(coup["hauteur"]), ", à terre ", coup["a_terre"], " → ",
				EssaiCombos._a(float(coup["vie"]) - suite), " dégâts, monte à ",
				EssaiCombos._a(coup["haut"]), ", déplacé de ",
				EssaiCombos._a(chemin_suite - float(coup["chemin"])), " m")


# --- Les corrections du lot -----------------------------------------------------------------------

# Le vrai tirage, avec le Super bingo seul dans la roue : quand la fenêtre de choix s'ouvre, plus
# aucun grand titre ne doit être affiché. Puis une pause en plein titre : il se cache, et revient.
static func _le_super_bingo(photographe: Node) -> void:
	photographe.get_window().size = Vector2i(480, 1040)
	await photographe._images(20)
	var partie: Node = photographe.partie
	partie._changer_de_salle(load(LOTERIE) as TypeSalle)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	await photographe._images(30)
	var stand := partie.salle_actuelle.find_child("Loterie", true, false) as Node3D
	var joueur: Joueur = photographe.joueur
	joueur.global_position = stand.global_position + Vector3(0.0, 0.0, 4.2)
	joueur.reset_physics_interpolation()
	await photographe._images(60)
	var lots: Array = stand.get("lots")
	for lot: Dictionary in lots.duplicate():
		if lot["nom"] != "SUPER BINGO":
			lots.erase(lot)
	stand.call("_quand_choisi", 0)
	var hud := photographe.get_tree().get_first_node_in_group(&"hud") as Hud
	var attente := 0
	while not hud.choix_en_cours and attente < 2400:
		await photographe._images(1)
		attente += 1
	print("ESSAI super bingo : choix ouvert ", hud.choix_en_cours, " après ", attente,
		" images, titres encore à l'écran ", _titres(photographe).size(), " (attendu 0)")
	await photographe._images(40)
	await PhotosRessenti._photo(photographe, "bingo-choix")
	hud.choix_en_cours = false
	photographe.get_tree().paused = false
	var titre := TexteEcran.titre(joueur, "Essai", "Une pause en plein titre", Color.WHITE, 1.0)
	await photographe._images(20)
	photographe.get_tree().paused = true
	await photographe._images(2)
	var cache := not titre.visible
	photographe.get_tree().paused = false
	await photographe._images(2)
	print("ESSAI titre pendant une pause : caché ", cache, ", revenu ", titre.visible)


static func _titres(photographe: Node) -> Array:
	return photographe.get_tree().root.get_children().filter(
		func(noeud: Node) -> bool: return noeud is TexteEcran and (noeud as TexteEcran).visible)


static func _les_portees(photographe: Node) -> void:
	var cible := await EssaiLotus._en_place(photographe, "squelette", 1.6)
	var place := cible.global_position
	photographe._frapper("taijutsu/retourne_acrobatique")
	await photographe._images(110)
	print("ESSAI retourné : projeté de ", _a(place.distance_to(cible.global_position)),
		" m (attendu 6)")
	for distance: float in [7.2, 8.6]:
		cible = await EssaiLotus._en_place(photographe, "squelette", distance)
		var vie := cible.points_de_vie.actuels
		photographe._frapper("taijutsu/poing_canon")
		await photographe._images(70)
		print("ESSAI poing-canon, ennemi à ", distance, " m : ",
			_a(vie - cible.points_de_vie.actuels), " dégâts (attendu 70 à 7,2 m, 0 à 8,6 m)")


static func _le_blaster(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._donner("blaster")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 4.0, 60.0)
	await photographe._images(40)
	var vie := cible.points_de_vie.actuels
	EtatPlasma.de(joueur)._tirer_rayon()
	await photographe._images(3)
	print("ESSAI blaster : ", _a(vie - cible.points_de_vie.actuels), " dégâts (attendu 60)")
