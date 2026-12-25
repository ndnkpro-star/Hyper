# essai_break.gd
# La barre de break des boss (étape 573), jouée pour de vrai pendant la séance
# « -- --photos --reglages --break ». Pour chaque boss du jeu : ce que retirent un coup normal, une
# attaque chargée et une Brûlure ; puis la barre vidée : tombe-t-il, reste-t-il à terre, se
# relève-t-il, et ne s'énerve-t-il qu'après. Enfin les cas où il ne peut pas tomber tout de suite.
class_name EssaiBreak
extends RefCounted

const BOSS: Array[String] = [
	"boss_ruines", "echo_ruines", "vampire", "dame_cierges", "loup_garou", "valseuse_givre",
	"roi_cendres", "serpent_braises", "maudit", "marche_noir_boss", "veuve_minuit", "gambit",
	"deux_mains",
]
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const PLACE_BOSS := Vector3(0.0, 0.0, -1.6)


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	# Avec « --break --court » : trois boss seulement.
	if OS.get_cmdline_user_args().has("--court"):
		for nom: String in ["boss_ruines", "vampire", "deux_mains"]:
			await _un_break(photographe, nom)
		photographe.joueur.invulnerable = false
		return
	await _les_forces(photographe)
	for nom in BOSS:
		await _un_break(photographe, nom)
	await _au_plafond(photographe)
	await _sans_grande_barre(photographe)
	photographe.joueur.invulnerable = false


static func _un_boss(photographe: Node, nom: String, grande_barre: bool = true) -> Boss:
	await EssaiNouveautes._place(photographe, "epee")
	photographe.joueur.invulnerable = true
	var boss: Boss = photographe._poser(nom, PLACE_BOSS, 1.0) as Boss
	if grande_barre:
		boss.add_to_group(BarreBoss.GROUPE)
	await photographe._images(90)
	return boss


# Ce que la barre perd, comparé à ce que la vie perd (1 = pareil, 2 = deux fois plus).
static func _force(boss: Boss, vie_avant: float, part_avant: float) -> String:
	var perdu := vie_avant - boss.points_de_vie.actuels
	var barre := (part_avant - BarreBreak.de(boss).part) * boss.points_de_vie.maximum \
		* BarreBreak.PART_DE_LA_VIE
	return "%.1f PV, barre × %.2f" % [perdu, barre / maxf(perdu, 0.001)]


static func _les_forces(photographe: Node) -> void:
	var boss := await _un_boss(photographe, "boss_ruines")
	var joueur: Joueur = photographe.joueur
	var combat: CombatJoueur = joueur.combat
	await PhotosRessenti._photo(photographe, "barre-pleine")
	for sorte: String in ["normal", "chargée", "brûlure"]:
		joueur.global_position = boss.global_position + Vector3(0.0, 0.0, 1.9)
		joueur.rotation.y = 0.0
		var vie := boss.points_de_vie.actuels
		var part := BarreBreak.de(boss).part
		match sorte:
			"normal":
				combat._lancer(combat.arme.combo[0], false, Arme.Partie.COMBO)
			"chargée":
				combat._lancer(combat.arme.attaque_chargee, false, Arme.Partie.CHARGEE)
			_:
				boss.statuts.appliquer(BRULURE, joueur, null, 5)
		await photographe._images(70)
		print("ESSAI break, ", sorte, " : ", _force(boss, vie, part))
	await PhotosRessenti._photo(photographe, "barre-entamee")


# La barre vidée d'un coup : 7 % de la vie du boss, qui comptent 10 fois.
static func _vider(boss: Boss) -> void:
	boss.points_de_vie.subir_degats(boss.points_de_vie.maximum * 0.07, 10.0)


static func _a_terre(boss: Boss) -> bool:
	if boss is DeuxMains:
		return (boss as DeuxMains).mains.all(func(main: MainGeante) -> bool: return main.est_tombee())
	return ProjectionEnnemi.est_a_terre(boss)


static func _un_break(photographe: Node, nom: String) -> void:
	var boss := await _un_boss(photographe, nom)
	var barre := BarreBreak.de(boss)
	_vider(boss)
	var attente := 0
	while is_instance_valid(boss) and barre.temps_a_terre <= 0.0 and attente < 420:
		await photographe._images(1)
		attente += 1
	if not is_instance_valid(boss) or barre.temps_a_terre <= 0.0:
		print("ESSAI break, ", nom, " : PAS DE BREAK, état ",
			Ennemi.Etat.keys()[boss.etat] if is_instance_valid(boss) else "disparu")
		return
	await PhotosRessenti._suivre(photographe, "break-" + nom, [14, 70])
	var couche := _a_terre(boss)
	# Il passe sous la moitié de sa vie pendant qu'il est à terre : il ne s'énerve pas encore.
	boss.points_de_vie.subir_degats(boss.points_de_vie.maximum * 0.5)
	await photographe._images(10)
	var enerve_trop_tot := boss.en_colere
	var images := 80
	var debout_trop_tot := 0
	while barre.temps_a_terre > 0.0 and images < 500:
		await photographe._images(1)
		images += 1
		if barre.temps_a_terre > 0.6 and not _a_terre(boss):
			debout_trop_tot += 1
		if images == 200:
			await PhotosRessenti._photo(photographe, "break-%s-200" % nom)
	var relevee := 0
	while (not boss.en_colere or photographe.get_tree().paused or relevee < 60) and relevee < 700:
		await photographe._images(1)
		relevee += 1
	await PhotosRessenti._photo(photographe, "break-%s-apres" % nom)
	var camera := photographe.get_viewport().get_camera_3d() as CameraSuiveuse
	print("ESSAI break, ", nom, " : tombe après ", attente, " images, à terre ", couche,
		", debout trop tôt ", debout_trop_tot, " images, dure ", EssaiRush._a(images / 60.0),
		" s ; énervé à terre ", enerve_trop_tot, ", après ", boss.en_colere, " ; barre ",
		EssaiRush._a(barre.part), ", état ", Ennemi.Etat.keys()[boss.etat], ", jeu figé ",
		photographe.get_tree().paused, ", caméra rendue ",
		not is_instance_valid(camera.point_suivi), ", zoom ", EssaiRush._a(camera.zoom_voulu))
	var etats: Array[String] = []
	for i in 6:
		await photographe._images(30)
		if is_instance_valid(boss):
			etats.append(Ennemi.Etat.keys()[boss.etat])
	print("ESSAI break, ", nom, ", les 3 secondes d'après : ", etats)


# La Veuve au plafond : la barre vide attend qu'elle soit retombée.
static func _au_plafond(photographe: Node) -> void:
	var boss := await _un_boss(photographe, "veuve_minuit") as VeuveMinuit
	boss._commencer(boss.attaque_plafond)
	for i in 300:
		await photographe._images(1)
		if boss.est_au_plafond():
			break
	await photographe._images(20)
	var en_haut := boss.est_au_plafond()
	_vider(boss)
	var barre := BarreBreak.de(boss)
	var trop_tot := false
	for i in 600:
		await photographe._images(1)
		if barre.temps_a_terre > 0.0:
			trop_tot = boss.est_au_plafond()
			break
	print("ESSAI break au plafond : en haut ", en_haut, ", brisée en l'air ", trop_tot, ", brisée ",
		barre.temps_a_terre > 0.0)


# Un mini-boss n'a pas de barre de break.
static func _sans_grande_barre(photographe: Node) -> void:
	var boss := await _un_boss(photographe, "champion_ruines", false)
	photographe.partie.salle_actuelle.salle_du_boss = false
	_vider(boss)
	await photographe._images(30)
	var barre := BarreBreak.de(boss)
	print("ESSAI break, mini-boss : barre ", barre.part if barre != null else -1.0, " (attendu 1)")
