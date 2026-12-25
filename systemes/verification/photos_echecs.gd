# photos_echecs.gd
# Les Deux Mains (étape 526), boss de l'Échiquier, pour le photographe (« --photos --echecs ») :
# dans leur vraie salle, l'entrée, chaque coup, la colère, le plateau et la fin. Chaque règle est
# aussi mesurée (lignes « ESSAI ») : ce que perd le héros, ce que perd le boss, qui joue.
class_name PhotosEchecs
extends RefCounted

const MONDE: String = "res://donnees/mondes/echiquier.tres"
const DEBOUT := Vector2i(405, 720)
const COUCHE := Vector2i(960, 443)
const NOMS: Array[String] = ["blanche", "noire"]


static func tout(photographe: Node) -> void:
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	PhotosRessenti.photos.clear()
	photographe.get_window().size = DEBOUT
	var partie: Node = photographe.partie
	partie.mondes.append(load(MONDE) as Monde)
	partie._entrer_dans_monde(partie.mondes.size() - 1)
	await photographe._attendre_la_salle()
	await _les_deux_mains(photographe)
	PhotosRessenti.ecrire_tout()


# La salle du boss, avec ce boss-là.
static func _entrer(photographe: Node, scene: String) -> Boss:
	var partie: Node = photographe.partie
	var seul: Array[PackedScene] = [load(scene) as PackedScene]
	var type: TypeSalle = partie.monde.type_boss
	type.ennemis = seul
	partie._changer_de_salle(type)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 5000.0
	joueur.points_de_vie.actuels = 5000.0
	partie.salle_actuelle.en_attente = false
	for tour in 240:
		await photographe._images(1)
		# (Le chef des Deux Mains quitte tout de suite le groupe des ennemis.)
		for groupe: StringName in [&"ennemis", BarreBoss.GROUPE]:
			for noeud in photographe.get_tree().get_nodes_in_group(groupe):
				if noeud is Boss:
					return noeud as Boss
	print("ESSAI : pas de boss ", scene)
	return null


# --- Les Deux Mains --------------------------------------------------------------------------

static func _les_deux_mains(photographe: Node) -> void:
	var boss := await _entrer(photographe, "res://acteurs/ennemis/deux_mains.tscn") as DeuxMains
	if boss == null:
		return
	await photographe._images(2)
	await _suivre(photographe, "mains-entree", [30, 70, 110, 150, 200])
	while boss.temps_apparition > 0.0:
		await photographe._images(1)
	await photographe._images(3)
	print("ESSAI mains, après l'entrée : mains = ", boss.mains.size(), ", chef dans les ennemis = ",
		boss.is_in_group(&"ennemis"), ", barre = ", BarreBoss.montre_le_boss(boss))
	await _les_tours(photographe, boss)
	for camp in 2:
		await _les_pieces(photographe, boss, boss.mains[camp])
	await _les_doigts(photographe, boss)
	await _les_ripostes(photographe, boss)
	photographe.get_window().size = COUCHE
	await photographe._images(20)
	await _un_geste(photographe, boss.mains[0], MainGeante.Geste.PIECE, "mains-tour-couche",
		[100, 135], Vector3(-1.0, 0.0, 3.0))
	photographe.get_window().size = DEBOUT
	await _la_colere(photographe, boss)
	await _la_fin(photographe, boss)


# Trois tours à regarder : qui joue, qui attend, et avec quels coups.
static func _les_tours(photographe: Node, boss: DeuxMains) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.invulnerable = true
	var gestes := {}
	var ensemble := 0
	for image in 1500:
		await photographe._images(1)
		var actives := 0
		for main in boss.mains:
			if main.etat == Ennemi.Etat.PREPARATION and main.temps_dans_etat < 0.03:
				var cle := "%s %s" % [NOMS[main.camp], MainGeante.Geste.keys()[main.geste]]
				gestes[cle] = int(gestes.get(cle, 0)) + 1
			actives += int(main.etat == Ennemi.Etat.PREPARATION)
		ensemble += int(actives > 1)
		if image % 150 == 60:
			await _photo(photographe, "mains-tours-%04d" % image)
	print("ESSAI mains, 25 s de combat : ", gestes, ", deux gestes à la fois pendant ", ensemble,
		" images, pions = ", Camp.pieces(boss, 0).size() + Camp.pieces(boss, 1).size() - 2)


# Une main joue ce geste, l'autre ne fait rien ; le héros est au centre (+ écart), immobile.
static func _un_geste(photographe: Node, main: MainGeante, geste: MainGeante.Geste, nom: String,
		moments: Array[int], ecart: Vector3 = Vector3(0.0, 0.0, 2.0)) -> void:
	var joueur: Joueur = photographe.joueur
	await _au_calme(photographe, main.chef)
	_poser(joueur, main.chef.global_position + ecart)
	joueur.points_de_vie.actuels = 5000.0
	joueur.invulnerable = false
	main._commencer(geste)
	await _suivre(photographe, nom, moments)
	while main.geste == geste and main.etat != Ennemi.Etat.POURSUITE:
		await photographe._images(1)
	joueur.invulnerable = true
	print("ESSAI ", nom, " : le héros immobile perd ", 5000.0 - joueur.points_de_vie.actuels,
		" PV, il est à ", snappedf(joueur.global_position.distance_to(
		main.chef.global_position + ecart), 0.1), " m de sa place")


# La Tour puis le Pion (blanche), le Fou puis la Dame (noire).
static func _les_pieces(photographe: Node, boss: DeuxMains, main: MainGeante) -> void:
	for numero in 2:
		main.sorte_suivante = numero
		var noms: Array[String] = ["tour", "pion"]
		if main.camp == Camp.NOIR:
			noms = ["fou", "dame"]
		await _un_geste(photographe, main, MainGeante.Geste.PIECE, "mains-" + noms[numero],
			[20, 45, 80, 110, 136, 143, 160, 200])
	await photographe._images(120)
	print("ESSAI mains, pions de la ", NOMS[main.camp], " : ", main._nombre_de_pions())
	for noeud in boss.get_tree().get_nodes_in_group(&"ennemis"):
		if noeud is PionGladiateur:
			noeud.queue_free()


static func _les_doigts(photographe: Node, boss: DeuxMains) -> void:
	await _un_geste(photographe, boss.mains[0], MainGeante.Geste.PICHENETTE, "mains-pichenette",
		[40, 70, 86, 93, 110])
	await _un_geste(photographe, boss.mains[1], MainGeante.Geste.POUCE, "mains-pouce",
		[40, 75, 92, 98, 120])
	await _un_geste(photographe, boss.mains[0], MainGeante.Geste.APPEL, "mains-appel",
		[60, 110, 150])
	print("ESSAI mains, après le pouce levé : pions = ", boss.mains[0]._nombre_de_pions())


# Un petit coup sur une main qui tient une pièce, puis un gros ; et les +30 % de celle qui attend.
static func _les_ripostes(photographe: Node, boss: DeuxMains) -> void:
	var joueur: Joueur = photographe.joueur
	var main := boss.mains[0]
	await _au_calme(photographe, boss)
	print("ESSAI mains, 100 dégâts : celle qui joue perd ", _coup(boss, main, joueur, false))
	main.statuts.appliquer(Camp.ATTEND, null)
	print("ESSAI mains, 100 dégâts : celle qui attend perd ", _coup(boss, main, joueur, false))
	main.statuts.retirer(Camp.ATTEND.tag)
	main._commencer(MainGeante.Geste.PIECE)
	await photographe._images(70)
	var bloque := _coup(boss, main, joueur, false)
	await _suivre(photographe, "mains-bloque", [2])
	var brise := _coup(boss, main, joueur, true)
	await _suivre(photographe, "mains-brisee", [3, 20, 60, 120])
	print("ESSAI mains, elle tient une pièce : 100 dégâts -> ", bloque, ", chargée de 100 -> ",
		brise, ", sonnée = ", main.est_tombee(), ", puis 100 -> ", _coup(boss, main, joueur, false),
		", à terre pour le Coup de grâce = ", ProjectionEnnemi.est_a_terre(main))
	await photographe._images(120)


static func _coup(boss: DeuxMains, main: MainGeante, joueur: Joueur, fort: bool) -> float:
	var avant := boss.points_de_vie.actuels
	var coup := Coup.new()
	coup.degats = 100.0
	coup.source = joueur
	coup.partie = Arme.Partie.CHARGEE if fort else Arme.Partie.COMBO
	coup.direction = joueur.global_position.direction_to(main.global_position)
	main.recevoir_coup(coup)
	return snappedf(avant - boss.points_de_vie.actuels, 0.1)


# La moitié de la vie : le rassemblement, la cinématique, puis le plateau.
static func _la_colere(photographe: Node, boss: DeuxMains) -> void:
	var joueur: Joueur = photographe.joueur
	await _au_calme(photographe, boss)
	_poser(joueur, boss.global_position + Vector3(0.0, 0.0, 4.0))
	boss.points_de_vie.subir_degats(boss.points_de_vie.actuels - boss.points_de_vie.maximum * 0.49)
	await _suivre(photographe, "mains-rassemblees", [30, 60])
	for i in 6:
		await PhotosRessenti._attendre(photographe, 0.6)
		await _photo(photographe, "mains-colere-%d" % i)
	while photographe.get_tree().paused:
		await photographe._images(1)
	for tour in 900:
		if boss.plateau_etat == DeuxMains.Plateau.PENCHE:
			break
		await photographe._images(1)
	print("ESSAI mains, plateau : état = ", DeuxMains.Plateau.keys()[boss.plateau_etat])
	_poser(joueur, boss.global_position + Vector3(2.0, 0.0, -2.0))
	joueur.points_de_vie.actuels = 5000.0
	joueur.invulnerable = false
	var depart := joueur.global_position
	await _suivre(photographe, "mains-plateau", [20, 60, 90, 120, 160, 200])
	print("ESSAI mains, plateau : en 3,3 s le héros immobile glisse de ",
		(joueur.global_position - depart).snapped(Vector3.ONE * 0.1), ", il perd ",
		5000.0 - joueur.points_de_vie.actuels, " PV")
	joueur.invulnerable = true
	print("ESSAI mains, une chargée sur une main qui soulève : -",
		_coup(boss, boss.mains[1], joueur, true), " PV")
	await _suivre(photographe, "mains-lache", [4, 40])
	print("ESSAI mains, plateau : état = ", DeuxMains.Plateau.keys()[boss.plateau_etat],
		", penché = ", is_instance_valid(boss.plateau))


static func _la_fin(photographe: Node, boss: DeuxMains) -> void:
	var joueur: Joueur = photographe.joueur
	await photographe._images(200)
	_poser(joueur, boss.global_position + Vector3(0.0, 0.0, 4.5))
	await photographe._images(40)
	boss.mains[0].dernier_attaquant = joueur
	boss.encaisser(20000.0, 1.0, boss.mains[0])
	await _suivre(photographe, "mains-vaincues", [6, 30, 70, 120])
	await photographe._images(120)
	print("ESSAI mains, vaincues : ennemis restants = ",
		photographe.get_tree().get_nodes_in_group(&"ennemis").size(), ", effets = ",
		photographe.get_tree().get_nodes_in_group(Ennemi.GROUPE_EFFETS).size(), ", chef = ",
		is_instance_valid(boss), ", salle finie = ", photographe.partie.salle_actuelle.est_terminee)


# --- Les outils ------------------------------------------------------------------------------

# Personne ne joue : les deux mains attendent, libres.
static func _au_calme(photographe: Node, boss: DeuxMains) -> void:
	for tour in 500:
		var libres := true
		for main in boss.mains:
			main.temps_avant_coup = 90.0
			main.jouait = true
			libres = libres and main.est_libre()
		if libres and tour > 20:
			return
		await photographe._images(1)


static func _poser(joueur: Joueur, point: Vector3) -> void:
	joueur.global_position = Vector3(point.x, joueur.global_position.y, point.z)
	joueur.velocity = Vector3.ZERO
	joueur.reset_physics_interpolation()


static func _suivre(photographe: Node, nom: String, moments: Array[int]) -> void:
	await PhotosRessenti._suivre(photographe, nom, moments)


static func _photo(photographe: Node, nom: String) -> void:
	await PhotosRessenti._photo(photographe, nom)
