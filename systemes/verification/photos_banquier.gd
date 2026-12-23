# photos_banquier.gd
# Le Banquier du temps, le boss de l'Horlogerie (étape 502), pour le photographe
# (« -- --photos --banquier ») : l'écran entier, dans sa vraie salle, pendant son entrée, chacune de
# ses attaques, son bouclier-banque (bloqué, brisé, contre parfait), sa colère et sa fin. Sert à
# vérifier que chaque danger se lit, téléphone debout puis couché.
class_name PhotosBanquier
extends RefCounted

const MONDE: String = "res://donnees/mondes/horlogerie.tres"
const DEBOUT := Vector2i(405, 720)
const COUCHE := Vector2i(960, 443)


static func tout(photographe: Node) -> void:
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	PhotosRessenti.photos.clear()
	photographe.get_window().size = DEBOUT
	var boss := await _entrer(photographe)
	if boss == null:
		print("PHOTOS : pas de Banquier")
		return
	await _la_banque(photographe, boss)
	await _les_attaques(photographe, boss)
	await _la_grande_aiguille(photographe, boss, "debout")
	photographe.get_window().size = COUCHE
	await photographe._images(20)
	await _photo(photographe, "banquier-repos-couche")
	await _la_grande_aiguille(photographe, boss, "couche")
	photographe.get_window().size = DEBOUT
	await _la_colere(photographe, boss)
	PhotosRessenti.ecrire_tout()


# La salle du boss, et son entrée en scène.
static func _entrer(photographe: Node) -> BanquierTemps:
	var partie: Node = photographe.partie
	partie.mondes.append(load(MONDE) as Monde)
	partie._entrer_dans_monde(partie.mondes.size() - 1)
	await photographe._attendre_la_salle()
	partie._changer_de_salle(partie.monde.type_boss)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 5000.0
	joueur.points_de_vie.actuels = 5000.0
	partie.salle_actuelle.en_attente = false
	var boss: BanquierTemps = null
	for tour in 240:
		await photographe._images(1)
		boss = photographe.get_tree().get_first_node_in_group(&"ennemis") as BanquierTemps
		if boss != null:
			break
	if boss == null:
		return null
	await _suivre(photographe, "banquier-entree", [60, 105, 150])
	while boss.temps_apparition > 0.0:
		await photographe._images(1)
	return boss


# Bloqué, dans le rouge, jackpot, à terre, puis il reprend sa porte : le contre parfait.
static func _la_banque(photographe: Node, boss: BanquierTemps) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	_devant(joueur, boss, 3.2)
	boss.heures = 4.0
	await photographe._images(40)
	await _photo(photographe, "banquier-repos")
	boss.heures = 8.4
	_coup(boss, joueur, 90.0, Arme.Partie.COMBO)
	await _suivre(photographe, "banquier-bloque", [3, 14])
	_coup(boss, joueur, 100.0, Arme.Partie.SPECIALE)
	await _suivre(photographe, "banquier-jackpot", [2, 10, 24, 50, 130])
	boss.temps_sans_porte = 0.0
	boss.temps_a_terre = 0.0
	boss.statuts.retirer(&"groggy")
	while boss.porte != BanquierTemps.Porte.REPRISE:
		await photographe._images(1)
	await _suivre(photographe, "banquier-reprise", [12, 26])
	_coup(boss, joueur, 40.0, Arme.Partie.CHARGEE)
	await _suivre(photographe, "banquier-contre", [3, 16])
	boss.temps_sans_porte = 0.0
	boss.statuts.retirer(&"groggy")
	await _porte_en_main(photographe, boss)


static func _les_attaques(photographe: Node, boss: BanquierTemps) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.invulnerable = true
	for essai: Array in [["porte", boss.attaque_porte, [30, 52, 58]],
			["canne", boss.attaque_canne, [40, 64, 70]],
			["pieces", boss.attaque_pieces, [30, 47, 62, 80]],
			["midi", boss.attaque_rend_tout, [30, 66, 80, 100]]]:
		_calmer(boss)
		_devant(joueur, boss, 3.4 if essai[0] != "pieces" else 7.0)
		boss.heures = 12.0 if essai[0] == "midi" else 6.0
		await photographe._images(20)
		boss._commencer(essai[1] as Attaque)
		var moments: Array[int] = []
		moments.assign(essai[2])
		await _suivre(photographe, "banquier-" + str(essai[0]), moments)
		await _au_repos(photographe, boss)


# L'abri se lit-il ? Le héros est dedans.
static func _la_grande_aiguille(photographe: Node, boss: BanquierTemps, sens: String) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	boss.heures = 3.0
	boss._commencer(boss.attaque_aiguille)
	await _suivre(photographe, "banquier-aiguille-%s" % sens, [40, 75])
	_devant(joueur, boss, 1.9)
	for i in 9:
		await photographe._images(26)
		await _photo(photographe, "banquier-aiguille-%s-%02d" % [sens, i])
	await _au_repos(photographe, boss)
	await _porte_en_main(photographe, boss)


static func _la_colere(photographe: Node, boss: BanquierTemps) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	_devant(joueur, boss, 4.0)
	await photographe._images(30)
	boss._s_enerver()
	for i in 6:
		await PhotosRessenti._attendre(photographe, 0.55)
		await _photo(photographe, "banquier-colere-%d" % i)
	while photographe.get_tree().paused:
		await photographe._images(1)
	_calmer(boss)
	boss.heures = 9.5
	boss._commencer(boss.attaque_pluie)
	await _suivre(photographe, "banquier-pluie", [50, 80, 104, 125])
	await _au_repos(photographe, boss)
	boss.points_de_vie.subir_degats(boss.points_de_vie.actuels - 1500.0)
	_calmer(boss)
	await photographe._images(70)
	await _photo(photographe, "banquier-fissures")
	# Le héros derrière lui : le boss devient transparent.
	await _au_repos(photographe, boss)
	_calmer(boss)
	boss.heures = 1.0
	joueur.global_position = boss.global_position + Vector3(0.0, 0.0, -2.4)
	joueur.reset_physics_interpolation()
	await photographe._images(12)
	await _photo(photographe, "banquier-transparent")


# --- Les outils -------------------------------------------------------------------------

static func _calmer(boss: BanquierTemps) -> void:
	boss.temps_avant_action = 90.0


static func _devant(joueur: Joueur, boss: BanquierTemps, distance: float) -> void:
	joueur.global_position = boss.global_position + boss.direction_regard() * distance
	joueur.rotation.y = boss.rotation.y + PI
	joueur.reset_physics_interpolation()


static func _au_repos(photographe: Node, boss: BanquierTemps) -> void:
	for tour in 400:
		if boss.etat == Ennemi.Etat.POURSUITE:
			return
		await photographe._images(1)


static func _porte_en_main(photographe: Node, boss: BanquierTemps) -> void:
	for tour in 400:
		if boss.porte == BanquierTemps.Porte.EN_MAIN and boss.etat == Ennemi.Etat.POURSUITE:
			return
		await photographe._images(1)


static func _coup(
	boss: BanquierTemps, joueur: Joueur, degats: float, partie: Arme.Partie
) -> void:
	var coup := Coup.new()
	coup.degats = degats
	coup.source = joueur
	coup.partie = partie
	coup.direction = joueur.global_position.direction_to(boss.global_position)
	boss.recevoir_coup(coup)


static func _suivre(photographe: Node, nom: String, moments: Array[int]) -> void:
	await PhotosRessenti._suivre(photographe, nom, moments)


static func _photo(photographe: Node, nom: String) -> void:
	await PhotosRessenti._photo(photographe, nom)
