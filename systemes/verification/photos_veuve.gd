# photos_veuve.gd
# La Veuve de minuit, le boss de l'Horlogerie (étape 508), pour le photographe
# (« -- --photos --veuve ») : l'écran entier, dans sa vraie salle, pendant son entrée, chacune de
# ses attaques, son cadran (bloqué, sauté, contre parfait), sa colère, le plafond et sa fin. Sert à
# vérifier que chaque danger se lit, téléphone debout puis couché.
class_name PhotosVeuve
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
		print("PHOTOS : pas de Veuve")
		return
	await _marcher(photographe, boss)
	await _le_cadran(photographe, boss)
	await _les_attaques(photographe, boss)
	await _la_grande_aiguille(photographe, boss, "debout")
	photographe.get_window().size = COUCHE
	await photographe._images(20)
	await _photo(photographe, "veuve-repos-couche")
	await _la_grande_aiguille(photographe, boss, "couche")
	photographe.get_window().size = DEBOUT
	await _la_colere(photographe, boss)
	await _la_fin(photographe, boss)
	PhotosRessenti.ecrire_tout()


# La salle du boss, et son entrée en scène : l'horloge du mur, minuit, le bond.
static func _entrer(photographe: Node) -> VeuveMinuit:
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
	var boss: VeuveMinuit = null
	for tour in 240:
		await photographe._images(1)
		boss = photographe.get_tree().get_first_node_in_group(&"ennemis") as VeuveMinuit
		if boss != null:
			break
	if boss == null:
		return null
	await _suivre(photographe, "veuve-entree", [55, 84, 94, 112, 135, 148, 162, 176, 205])
	while boss.temps_apparition > 0.0:
		await photographe._images(1)
	return boss


# Elle marche vers le héros, puis autour : les pattes suivent-elles ? L'aiguille le vise-t-elle ?
static func _marcher(photographe: Node, boss: VeuveMinuit) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	joueur.global_position = boss.global_position + Vector3(7.0, 0.0, 5.0)
	joueur.reset_physics_interpolation()
	await _suivre(photographe, "veuve-marche", [30, 45, 60, 75])


# Bloqué, dans le rouge, jackpot, à terre, puis le cadran se referme : le contre parfait.
static func _le_cadran(photographe: Node, boss: VeuveMinuit) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	_devant(joueur, boss, 4.4)
	boss.heures = 4.0
	await photographe._images(60)
	await _photo(photographe, "veuve-repos")
	boss.heures = 8.4
	_coup(boss, joueur, 90.0, Arme.Partie.COMBO)
	await _suivre(photographe, "veuve-bloque", [3, 14])
	_coup(boss, joueur, 100.0, Arme.Partie.SPECIALE)
	await _suivre(photographe, "veuve-jackpot", [2, 10, 24, 50, 130])
	boss.temps_ouvert = 0.0
	boss.temps_a_terre = 0.0
	boss.statuts.retirer(&"groggy")
	while boss.couvercle != VeuveMinuit.Couvercle.REFERME:
		await photographe._images(1)
	await _suivre(photographe, "veuve-fermeture", [12, 26])
	_coup(boss, joueur, 40.0, Arme.Partie.CHARGEE)
	await _suivre(photographe, "veuve-contre", [3, 16])
	boss.temps_ouvert = 0.0
	boss.statuts.retirer(&"groggy")
	await _cadran_ferme(photographe, boss)


static func _les_attaques(photographe: Node, boss: VeuveMinuit) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.invulnerable = true
	for essai: Array in [["patte", boss.attaque_patte, [20, 46, 53, 57, 70]],
			["ronde", boss.attaque_ronde, [30, 58, 80, 110, 150]],
			["rouages", boss.attaque_rouages, [30, 47, 62, 80]],
			["minuit", boss.attaque_minuit, [30, 66, 74, 84, 100]]]:
		_calmer(boss)
		_devant(joueur, boss, 4.6 if essai[0] != "rouages" else 7.0)
		boss.heures = 12.0 if essai[0] == "minuit" else 5.0
		await photographe._images(30)
		boss._commencer(essai[1] as Attaque)
		var moments: Array[int] = []
		moments.assign(essai[2])
		await _suivre(photographe, "veuve-" + str(essai[0]), moments)
		await _au_repos(photographe, boss)


# L'abri, sous le cadran levé, se lit-il ? Le héros est dedans.
static func _la_grande_aiguille(photographe: Node, boss: VeuveMinuit, sens: String) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	boss.heures = 3.0
	boss._commencer(boss.attaque_aiguille)
	await _suivre(photographe, "veuve-aiguille-%s" % sens, [40, 75])
	if is_instance_valid(boss.aiguille):
		var dos := -boss.aiguille.global_basis.z.normalized()
		joueur.global_position = boss.global_position + dos * 3.7
		joueur.reset_physics_interpolation()
	for i in 9:
		await photographe._images(26)
		await _photo(photographe, "veuve-aiguille-%s-%02d" % [sens, i])
	await _au_repos(photographe, boss)
	await _cadran_ferme(photographe, boss)


static func _la_colere(photographe: Node, boss: VeuveMinuit) -> void:
	var joueur: Joueur = photographe.joueur
	_calmer(boss)
	_devant(joueur, boss, 5.0)
	await photographe._images(30)
	boss._s_enerver()
	for i in 6:
		await PhotosRessenti._attendre(photographe, 0.55)
		await _photo(photographe, "veuve-colere-%d" % i)
	while photographe.get_tree().paused:
		await photographe._images(1)
	_calmer(boss)
	boss.heures = 0.0
	boss._commencer(boss.attaque_plafond)
	await _suivre(photographe, "veuve-plafond", [36, 48, 100, 190, 225, 262, 268, 276, 300])
	await _au_repos(photographe, boss)
	# Le héros derrière elle, puis dessous : elle devient transparente.
	_calmer(boss)
	boss.heures = 1.0
	joueur.global_position = boss.global_position + Vector3(0.0, 0.0, -3.4)
	joueur.reset_physics_interpolation()
	await photographe._images(14)
	await _photo(photographe, "veuve-transparente")


static func _la_fin(photographe: Node, boss: VeuveMinuit) -> void:
	_calmer(boss)
	_devant(photographe.joueur as Joueur, boss, 5.0)
	boss.points_de_vie.subir_degats(boss.points_de_vie.actuels - 1500.0)
	await photographe._images(50)
	await _photo(photographe, "veuve-vapeur")
	boss.dernier_attaquant = photographe.joueur
	boss.points_de_vie.subir_degats(2000.0)
	await _suivre(photographe, "veuve-vaincue", [6, 20, 40, 80])


# --- Les outils -------------------------------------------------------------------------

static func _calmer(boss: VeuveMinuit) -> void:
	boss.temps_avant_action = 90.0


# Du côté de l'écran où l'on voit le mieux les deux : le héros au sud-est d'elle.
static func _devant(joueur: Joueur, boss: VeuveMinuit, distance: float) -> void:
	var sens := Vector3(0.5, 0.0, 0.87)
	joueur.global_position = boss.global_position + sens * distance
	joueur.look_at(boss.global_position * Vector3(1.0, 0.0, 1.0)
		+ Vector3.UP * joueur.global_position.y, Vector3.UP)
	joueur.reset_physics_interpolation()


static func _au_repos(photographe: Node, boss: VeuveMinuit) -> void:
	for tour in 400:
		if boss.etat == Ennemi.Etat.POURSUITE:
			return
		await photographe._images(1)


static func _cadran_ferme(photographe: Node, boss: VeuveMinuit) -> void:
	for tour in 400:
		if boss.couvercle == VeuveMinuit.Couvercle.FERME and boss.etat == Ennemi.Etat.POURSUITE:
			return
		await photographe._images(1)


static func _coup(
	boss: VeuveMinuit, joueur: Joueur, degats: float, partie: Arme.Partie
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
