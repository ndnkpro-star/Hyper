# photos_gambit.gd
# Gambit, la boîte affamée (étape 527) pour le photographe (« -- --photos --gambit ») : dans sa
# vraie salle, son entrée, chaque coup, sa colère, le livre et sa fin. Chaque règle est aussi
# mesurée (lignes « ESSAI ») : ce que perd le héros, ce qu'elle perd, ses pions.
class_name PhotosGambit
extends RefCounted

const SCENE: String = "res://acteurs/ennemis/gambit.tscn"


static func tout(photographe: Node) -> void:
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	PhotosRessenti.photos.clear()
	photographe.get_window().size = PhotosEchecs.DEBOUT
	var partie: Node = photographe.partie
	partie.mondes.append(load(PhotosEchecs.MONDE) as Monde)
	partie._entrer_dans_monde(partie.mondes.size() - 1)
	await photographe._attendre_la_salle()
	var boss := await PhotosEchecs._entrer(photographe, SCENE) as Gambit
	if boss != null:
		await _le_combat(photographe, boss)
	PhotosRessenti.ecrire_tout()


static func _le_combat(photographe: Node, boss: Gambit) -> void:
	await _suivre(photographe, "entree", [15, 45, 68, 76, 110, 150, 190, 230])
	while boss.temps_apparition > 0.0:
		await photographe._images(1)
	await _un_moment_de_jeu(photographe, boss)
	await _la_coquille(photographe, boss)
	await _un_geste(photographe, boss, Gambit.Geste.BOND, "bond",
		[15, 35, 54, 62, 70, 78, 86, 95], Vector3(1.0, 0.0, 6.0))
	await _un_geste(photographe, boss, Gambit.Geste.LANGUE, "langue",
		[20, 45, 53, 58, 66, 76, 90, 102, 112], Vector3(0.5, 0.0, 6.5))
	await _le_pion_mange(photographe, boss)
	await _un_geste(photographe, boss, Gambit.Geste.CRACHAT, "crachat",
		[20, 40, 48, 60, 80, 100, 112, 120, 150], Vector3(-3.0, 0.0, 6.0))
	await photographe._images(120)
	print("ESSAI gambit, après le crachat : pions = ", _pions(boss))
	photographe.get_window().size = PhotosEchecs.COUCHE
	await photographe._images(20)
	await _un_geste(photographe, boss, Gambit.Geste.LANGUE, "langue-couche",
		[45, 58, 100], Vector3(-5.5, 0.0, 3.0))
	await _un_geste(photographe, boss, Gambit.Geste.BOND, "bond-couche", [66, 80],
		Vector3(5.0, 0.0, 3.0))
	photographe.get_window().size = PhotosEchecs.DEBOUT
	await _la_colere(photographe, boss)
	await _la_fin(photographe, boss)


# 25 secondes à regarder : ce qu'elle joue, quand elle attend, et ses pions.
static func _un_moment_de_jeu(photographe: Node, boss: Gambit) -> void:
	photographe.joueur.invulnerable = true
	var gestes := {}
	var attente := 0
	var ouverte := 0
	for image in 1500:
		await photographe._images(1)
		if boss.etat == Ennemi.Etat.PREPARATION and boss.temps_dans_etat < 0.02:
			var cle: String = Gambit.Geste.keys()[boss.geste]
			gestes[cle] = int(gestes.get(cle, 0)) + 1
		attente += int(Camp.attend(boss) and boss.etat == Ennemi.Etat.POURSUITE)
		ouverte += int(boss.ouverte)
		if image % 150 == 60:
			await _photo(photographe, "tours-%04d" % image)
	print("ESSAI gambit, 25 s de combat : ", gestes, ", elle attend ", attente / 60, " s, ouverte ",
		ouverte / 60, " s, pions = ", _pions(boss))


# Fermée, un petit coup puis un gros ; forcée ; ouverte, de dos puis de face.
static func _la_coquille(photographe: Node, boss: Gambit) -> void:
	await _au_calme(photographe, boss)
	# (C'est aux Noirs de jouer : pendant qu'elle attend son tour, elle rouvrirait sa gueule.)
	TourDeJeu.de(boss).rejouer(Camp.NOIR, 8.0)
	await photographe._images(2)
	boss.fermer()
	await photographe._images(30)
	var bloque := _coup(photographe, boss, false, false)
	await _suivre(photographe, "bloque", [2])
	var forcee := _coup(photographe, boss, true, true)
	await _suivre(photographe, "forcee", [3, 14, 40, 90])
	print("ESSAI gambit, fermée : 100 -> ", bloque, ", chargée de 100 -> ", forcee,
		", forcée = ", boss.est_tombee(), ", puis de dos 100 -> ",
		_coup(photographe, boss, false, true), ", Coup de grâce possible = ",
		ProjectionEnnemi.est_a_terre(boss), ", projetable = ", ProjectionEnnemi.peut_projeter(boss))
	await _au_calme(photographe, boss)
	boss.ouvrir()
	print("ESSAI gambit, ouverte : de face 100 -> ", _coup(photographe, boss, false, false),
		", de dos 100 -> ", _coup(photographe, boss, false, true), ", attend son tour = ",
		Camp.attend(boss))
	await _suivre(photographe, "ouverte", [30])


# Elle joue ce geste ; le héros, à cet écart d'elle, ne bouge pas.
static func _un_geste(photographe: Node, boss: Gambit, geste: Gambit.Geste, nom: String,
		moments: Array[int], ecart: Vector3) -> void:
	var joueur: Joueur = photographe.joueur
	await _au_centre(photographe, boss, ecart)
	if geste == Gambit.Geste.BOND:
		boss.fermer()
	else:
		boss.ouvrir()
	await photographe._images(25)
	PhotosEchecs._poser(joueur, boss.global_position + ecart)
	joueur.points_de_vie.actuels = 5000.0
	joueur.invulnerable = false
	boss.programme.clear()
	boss._commencer(geste)
	await _suivre(photographe, nom, moments)
	while boss.geste != Gambit.Geste.AUCUN:
		await photographe._images(1)
	await photographe._images(40)
	joueur.invulnerable = true
	print("ESSAI gambit, ", nom, " : le héros immobile perd ",
		5000.0 - joueur.points_de_vie.actuels, " PV, il est à ",
		snappedf(joueur.global_position.distance_to(boss.global_position), 0.1), " m d'elle")


# Un pion entre elle et le héros : la langue l'avale, et elle le recrache.
static func _le_pion_mange(photographe: Node, boss: Gambit) -> void:
	var joueur: Joueur = photographe.joueur
	await _au_centre(photographe, boss, Vector3(0.0, 0.0, 7.2))
	boss.ouvrir()
	PieceEchecs.appeler_un_pion(boss, boss.scene_pion, Camp.BLANC,
		boss.global_position + Vector3(0.0, 0.0, 4.8))
	await photographe._images(75)
	joueur.points_de_vie.actuels = 5000.0
	joueur.invulnerable = false
	boss._commencer(Gambit.Geste.LANGUE)
	await photographe._images(56)
	var avale := boss.bouche_pleine
	await _suivre(photographe, "pion-mange", [1, 8, 16, 26, 60, 90, 130])
	print("ESSAI gambit, un pion entre les deux : avalé = ", avale, ", le héros perd ",
		5000.0 - joueur.points_de_vie.actuels, " PV, ensuite elle joue ",
		Gambit.Geste.keys()[boss.geste])
	joueur.invulnerable = true


static func _la_colere(photographe: Node, boss: Gambit) -> void:
	var joueur: Joueur = photographe.joueur
	await _au_centre(photographe, boss, Vector3(4.0, 0.0, 6.0))
	boss.points_de_vie.subir_degats(boss.points_de_vie.actuels - boss.points_de_vie.maximum * 0.49)
	await photographe._images(5)
	for i in 6:
		await PhotosRessenti._attendre(photographe, 0.6)
		await _photo(photographe, "colere-%d" % i)
	while photographe.get_tree().paused:
		await photographe._images(1)
	for tour in 900:
		if boss.geste == Gambit.Geste.LIVRE:
			break
		await photographe._images(1)
	var sol := boss.sol
	print("ESSAI gambit, le livre : geste = ", Gambit.Geste.keys()[boss.geste], ", sol = ", sol)
	PhotosEchecs._poser(joueur, boss.centre_salle + Vector3(6.0 * boss.cote_du_livre, 0.0, 5.0))
	joueur.points_de_vie.actuels = 5000.0
	joueur.invulnerable = false
	await _suivre(photographe, "livre", [25, 55, 120, 190, 200, 208, 214, 222])
	print("ESSAI gambit, la 1re page : le héros immobile perd ",
		5000.0 - joueur.points_de_vie.actuels, " PV")
	joueur.points_de_vie.actuels = 5000.0
	await _suivre(photographe, "livre-2", [40, 118, 130, 160])
	print("ESSAI gambit, la 2e page : il était du bon côté, il perd ",
		5000.0 - joueur.points_de_vie.actuels, " PV")
	joueur.invulnerable = true
	await photographe._images(120)
	print("ESSAI gambit, après le livre : geste = ", Gambit.Geste.keys()[boss.geste], ", pions = ",
		_pions(boss))


static func _la_fin(photographe: Node, boss: Gambit) -> void:
	var joueur: Joueur = photographe.joueur
	await _au_centre(photographe, boss, Vector3(0.0, 0.0, 6.5))
	boss.ouvrir()
	boss.dernier_attaquant = joueur
	boss.points_de_vie.subir_degats(20000.0)
	await _suivre(photographe, "vaincue", [6, 40, 65, 85, 110, 140, 165])
	await photographe._images(120)
	print("ESSAI gambit, vaincue : ennemis restants = ",
		photographe.get_tree().get_nodes_in_group(&"ennemis").size(), ", effets = ",
		photographe.get_tree().get_nodes_in_group(Ennemi.GROUPE_EFFETS).size(), ", boss = ",
		is_instance_valid(boss), ", salle finie = ", photographe.partie.salle_actuelle.est_terminee)


# --- Les outils ------------------------------------------------------------------------------

static func _coup(photographe: Node, boss: Gambit, fort: bool, de_dos: bool) -> float:
	var avant := boss.points_de_vie.actuels
	var coup := Coup.new()
	coup.degats = 100.0
	coup.source = photographe.joueur
	coup.partie = Arme.Partie.CHARGEE if fort else Arme.Partie.COMBO
	coup.direction = boss.direction_regard() * (1.0 if de_dos else -1.0)
	boss.recevoir_coup(coup)
	return snappedf(avant - boss.points_de_vie.actuels, 0.1)


static func _pions(boss: Gambit) -> int:
	return Camp.pieces(boss, 0).size() + Camp.pieces(boss, 1).size() - 1


# Elle finit ce qu'elle fait, et ne commence rien d'autre.
static func _au_calme(photographe: Node, boss: Gambit) -> void:
	for tour in 600:
		boss.programme.clear()
		boss.temps_avant_coup = 90.0
		if tour > 20 and boss.etat == Ennemi.Etat.POURSUITE and boss.geste == Gambit.Geste.AUCUN:
			return
		await photographe._images(1)


# La même chose, au milieu de la salle, sans pion, tournée vers le héros.
static func _au_centre(photographe: Node, boss: Gambit, ecart: Vector3) -> void:
	await _au_calme(photographe, boss)
	for noeud in boss.get_tree().get_nodes_in_group(&"ennemis"):
		if noeud is PionGladiateur:
			noeud.queue_free()
	boss.global_position = Vector3(boss.centre_salle.x, boss.global_position.y, boss.centre_salle.z)
	boss.rotation.y = atan2(-ecart.x, -ecart.z)
	boss.reset_physics_interpolation()
	PhotosEchecs._poser(photographe.joueur, boss.global_position + ecart)
	await photographe._images(5)


static func _suivre(photographe: Node, nom: String, moments: Array[int]) -> void:
	await PhotosRessenti._suivre(photographe, "gambit-" + nom, moments)


static func _photo(photographe: Node, nom: String) -> void:
	await PhotosRessenti._photo(photographe, "gambit-" + nom)
