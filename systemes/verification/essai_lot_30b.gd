# essai_lot_30b.gd
# Le 2e lot du 30/12/2026 (étapes 620 à 630), joué pour de vrai pendant la séance
# « -- --photos --reglages --lot-30b regles » (les pylônes de l'Écho, le bouclier du Coucou, la
# Rafale tenue, l'Onde tranchante, la morsure de la flaque, l'énergie), « ... --lot-30b cartes »
# (toutes les cartes, la croix du Voyageur, les effets d'élément sur les tirs) ou « ... --lot-30b
# scenes » (la scène de chaque combinaison, debout et couché, et la file quand deux se déclenchent
# ensemble).
class_name EssaiLot30b
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const FICHES_COMBI: Array[String] = ["kirin", "plasma", "supersub", "typhon", "tempete_de_fuego",
	"the_lover", "the_loved"]
const VOYAGEUR: PackedScene = preload("res://acteurs/pnj/voyageur.tscn")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	var mots := OS.get_cmdline_user_args()
	if mots.has("scenes"):
		await _les_scenes(photographe)
	elif mots.has("cartes"):
		await _les_cartes(photographe)
		await _le_voyageur(photographe)
		await _les_tirs(photographe)
	else:
		_la_vigueur(photographe)
		await _l_onde(photographe)
		await _la_rafale(photographe)
		await _le_coucou(photographe)
		await _les_pylones(photographe)
		for niveau: int in [2, 3]:
			await _la_morsure(photographe, niveau)


# --- Les règles -----------------------------------------------------------------------------

static func _la_vigueur(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var avant := joueur.endurance.maximum
	photographe._donner("vigueur")
	print("ESSAI Vigueur : énergie maximum ", avant, " → ", joueur.endurance.maximum,
		" (attendu + 5)")


# Cinq squelettes en ligne en travers : ceux qu'elle touche disent sa largeur ; un autre, tout au
# bout, dit sa portée. Puis elle longe un mur : elle ne doit pas s'y arrêter.
static func _l_onde(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var depart := Vector3(-5.0, 0.0, 0.6)
	photographe._placer_le_heros(depart, depart + PROFIL)
	var travers := PROFIL.cross(Vector3.UP).normalized()
	var cibles: Array[Ennemi] = []
	for ecart: float in [-2.4, -1.5, 0.0, 1.5, 2.4]:
		cibles.append(photographe._poser("squelette",
			depart + PROFIL * 3.4 + travers * ecart, 60.0) as Ennemi)
	cibles.append(photographe._poser("squelette", depart + PROFIL * 8.6, 60.0) as Ennemi)
	await photographe._images(40)
	var pertes: Array[PackedStringArray] = []
	for cible in cibles:
		pertes.append(PackedStringArray())
		var liste := pertes.size() - 1
		cible.points_de_vie.degats_subis.connect(func(montant: float, _force: float) -> void:
			pertes[liste].append("%.0f" % montant))
	photographe._frapper("epee/onde_tranchante")
	await PhotosRessenti._suivre(photographe, "onde", [18, 26, 34, 44, 60])
	await photographe._images(30)
	print("ESSAI onde : dégâts à -2,4 / -1,5 / 0 / 1,5 / 2,4 m de côté, puis à 8,6 m : ", pertes,
		" (attendu : les trois du milieu et le dernier)")
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(depart, depart + PROFIL)
	var au_bout: Ennemi = photographe._poser("squelette", depart + PROFIL * 7.5, 60.0)
	var mur := EssaiSorts28._un_mur(photographe, depart + PROFIL * 3.5 + travers * 2.5)
	await photographe._images(40)
	var touche := EssaiSorts28._pertes(au_bout)
	photographe._frapper("epee/onde_tranchante")
	await PhotosRessenti._suivre(photographe, "onde-mur", [24, 32, 42])
	await photographe._images(40)
	print("ESSAI onde le long d'un mur (son bord y passe) : au bout, ", touche,
		" (attendu : un coup)")
	mur.queue_free()


# Le bouton d'attaque tenu cinq secondes devant un colosse, avec des coups reçus.
static func _la_rafale(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "taijutsu")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3(-1.2, 0.0, 0.8), Vector3(-1.2, 0.0, 0.8) + PROFIL)
	var cible: Ennemi = photographe._poser("colosse_os",
		Vector3(-1.2, 0.0, 0.8) + PROFIL * 1.9, 900.0)
	await photographe._images(40)
	var pertes := EssaiSorts28._pertes(cible)
	var ou := joueur.global_position
	var secondes := PackedStringArray()
	Input.action_press(&"attaque")
	for i in 330:
		joueur.endurance.remplir()
		await photographe._images(1)
		if i % 60 == 45 and joueur.rafale.est_plante():
			var coup := Coup.new()
			coup.degats = 5.0
			coup.recul = 9.0
			coup.direction = Vector3.RIGHT
			coup.source = cible
			joueur.recevoir_coup(coup)
		if i % 60 == 59:
			secondes.append("%.1f s : %s" % [joueur.rafale.tenue,
				pertes[-1] if not pertes.is_empty() else "rien"])
		if i in [130, 200, 300]:
			await PhotosRessenti._photo(photographe, "rafale-%d" % i)
	Input.action_release(&"attaque")
	await photographe._images(60)
	print("ESSAI Rafale : dégâts d'un poing selon le temps ", " | ".join(secondes),
		" ; Poing final ", pertes[-1] if not pertes.is_empty() else "rien", " ; déplacé de ",
		snappedf(joueur.global_position.distance_to(ou), 0.01), " m (attendu 0) ; planté à la fin ",
		joueur.rafale.est_plante())


# Caché : un coup de combo est bloqué, un coup fort brise le bouclier. Puis il rentre et se protège.
static func _le_coucou(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var coucou := photographe._poser("coucou", Vector3(0.0, 0.0, -3.0), 60.0) as Coucou
	await photographe._images(40)
	var pertes := EssaiSorts28._pertes(coucou)
	joueur.global_position = coucou.global_position + coucou.direction_regard() * 1.6
	await photographe._images(10)
	await PhotosRessenti._photo(photographe, "coucou-cache")
	var etats := PackedStringArray()
	for force: bool in [false, true]:
		while coucou.dehors or coucou.heure > coucou.periode - 1.0:
			await photographe._images(1)
		await photographe._images(5)
		var avant := BouclierMagique.protege(coucou)
		var coup := Coup.new()
		coup.source = joueur
		coup.degats = 30.0
		coup.partie = Arme.Partie.CHARGEE if force else Arme.Partie.COMBO
		coucou.recevoir_coup(coup)
		await photographe._images(6)
		await PhotosRessenti._photo(photographe, "coucou-coup-%s" % force)
		etats.append("coup fort %s : protégé %s → %s, dehors %s, groggy %s, pertes %s" % [force,
			avant, BouclierMagique.protege(coucou), coucou.dehors,
			coucou.statuts.est_immobilise(), " ".join(pertes)])
	await photographe._images(40)
	await PhotosRessenti._photo(photographe, "coucou-groggy")
	var images := 0
	while coucou.dehors and images < 900:
		await photographe._images(1)
		images += 1
	await photographe._images(10)
	etats.append("rentré après %.1f s, protégé %s" % [images / 60.0,
		BouclierMagique.protege(coucou)])
	while not coucou.dehors and images < 1800:
		await photographe._images(1)
		images += 1
	await photographe._images(30)
	await PhotosRessenti._photo(photographe, "coucou-dehors")
	etats.append("sorti tout seul : protégé %s" % BouclierMagique.protege(coucou))
	print("ESSAI Coucou : ", " | ".join(etats))


# Un pylône détruit à la foudre : les autres restent entiers, et la barre de break baisse de 3 %.
static func _les_pylones(photographe: Node) -> void:
	var boss := await EssaiEnergie._un_echo(photographe)
	boss.add_to_group(BarreBoss.GROUPE)
	await photographe._images(70)
	var barre := BarreBreak.de(boss)
	for numero in 3:
		var statues := boss._statues()
		if statues.is_empty():
			break
		var avant := barre.part
		var vie := boss.points_de_vie.actuels
		for i in 3:
			if not is_instance_valid(statues[0]):
				break
			var coup := Coup.new()
			coup.source = photographe.joueur
			coup.degats = 1.0
			coup.elements = [boss.element_foudre]
			statues[0].recevoir_coup(coup)
			await photographe._images(8)
		await photographe._images(50)
		var vies := PackedStringArray()
		for statue in boss._statues():
			vies.append("%d" % roundi(statue.points_de_vie.actuels))
		print("ESSAI Écho, pylône ", numero + 1, " détruit : il en reste ", vies.size(), " avec ",
			" / ".join(vies), " points (attendu 3 chacun) ; break ", snappedf(avant * 100.0, 0.1),
			" → ", snappedf(barre.part * 100.0, 0.1), " %, PV du boss perdus ",
			snappedf(vie - boss.points_de_vie.actuels, 0.1), " sur ", boss.points_de_vie.maximum)


# La flaque reste sous deux ennemis : elle mord toutes les 0,5 s, les deux à la fois.
static func _la_morsure(photographe: Node, niveau: int) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3(-1.6, 0.0, 0.6), Vector3(2.0, 0.0, 0.6))
	photographe._lancer_le_sort("resurgence_%d" % niveau)
	await photographe._images(30)
	var cible: Ennemi = photographe._poser("squelette", Vector3(0.4, 0.0, 0.6), 60.0)
	var voisin: Ennemi = photographe._poser("squelette", Vector3(3.4, 0.0, -2.6), 60.0)
	await photographe._images(20)
	var moments := PackedStringArray()
	var depart := Engine.get_physics_frames()
	cible.points_de_vie.degats_subis.connect(func(montant: float, _force: float) -> void:
		moments.append("%.2f s : %.0f" % [(Engine.get_physics_frames() - depart) / 60.0, montant]))
	var loin := EssaiSorts28._pertes(voisin)
	Input.action_press(&"sort")
	joueur.lanceur_sort.effet_en_cours.bouton_sort()
	Input.action_press(&"deplacement_droite")
	var plus_haut := -9.0
	for i in 190:
		await photographe._images(1)
		plus_haut = maxf(plus_haut, joueur.modele_anime.position.y)
		if joueur.global_position.x > cible.global_position.x - 0.15:
			Input.action_release(&"deplacement_droite")
		if i >= 24 and i < 100 and i % 4 == 0:
			await PhotosRessenti._photo(photographe, "morsure-%d-%03d" % [niveau, i])
	var mouille := 0
	for actif: Statuts.StatutActif in cible.statuts.actifs.values():
		if actif.statut.tag == &"mouille":
			mouille = actif.cumuls
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"sort")
	await photographe._images(40)
	print("ESSAI morsure niveau ", niveau, " : ", " | ".join(moments), " ; Mouillé ", mouille,
		" ; l'ennemi loin ", loin, " (attendu rien) ; le héros monte à ", snappedf(plus_haut, 0.01),
		" m ; ", EssaiNouveautes._heros(joueur), ", modèle à y = ",
		snappedf(joueur.modele_anime.position.y, 0.01))


# --- Les cartes et les tirs -----------------------------------------------------------------

static func _les_cartes(photographe: Node) -> void:
	var hud := photographe.get_tree().get_first_node_in_group(&"hud") as Node
	await EssaiNouveautes._place(photographe, "epee")
	var melange: Array[Bonus] = [EssaiLot30.NORMAUX[0], EssaiLot30.RARES[0], EssaiLot30.NORMAUX[1]]
	var niveau: Array[Bonus] = []
	for nom: String in ["puissance", "kirin", "combustion"]:
		var chemin := "res://donnees/bonus/%s.tres" % nom
		if ResourceLoader.exists(chemin):
			niveau.append(load(chemin) as Bonus)
	for debout: bool in [false, true]:
		photographe.get_window().size = EssaiReglages.DEBOUT if debout else EssaiLotus.LARGE
		await photographe._images(20)
		var nom := "debout" if debout else "large"
		hud.call(&"_afficher_choix", 1, "Trésor !", "Choisis un trésor", melange)
		for i in 3:
			await PhotosRessenti._attendre(photographe, 0.9 if i == 0 else 0.7)
			await PhotosRessenti._photo(photographe, "cartes-%s-%d" % [nom, i])
		hud.call(&"_fermer_choix")
		photographe.get_tree().paused = false
		await photographe._images(20)
		hud.call(&"_afficher_choix", 0, "Niveau 9 !", "Choisis une amélioration", niveau)
		await PhotosRessenti._attendre(photographe, 1.0)
		await PhotosRessenti._photo(photographe, "cartes-niveau-%s" % nom)
		hud.call(&"_fermer_choix")
		photographe.get_tree().paused = false
		await photographe._images(20)


static func _le_voyageur(photographe: Node) -> void:
	var voyageur := VOYAGEUR.instantiate()
	photographe.partie.salle_actuelle.add_child(voyageur)
	var objets: Array[Bonus] = []
	var catalogue := voyageur.get(&"catalogue") as CatalogueBonus
	# (Une machine de GitHub n'a encore rien débloqué : on le fait à sa place.)
	for bonus in catalogue.bonus:
		if bonus == null:
			continue
		var contenu := bonus.contenu_a_debloquer()
		if contenu != null:
			Progression.donnees.set_value("collection", contenu.resource_path, true)
		objets.append(bonus)
	# (Dans l'ordre de la liste, pour que les cartes barrées soient en haut.)
	objets.sort_custom(Objet.avant)
	ObjetsRetires.tout_remettre()
	ObjetsRetires.basculer(objets[0])
	ObjetsRetires.basculer(objets[2])
	for debout: bool in [false, true]:
		photographe.get_window().size = EssaiReglages.DEBOUT if debout else EssaiLotus.LARGE
		await photographe._images(20)
		voyageur.call(&"_montrer")
		await PhotosRessenti._attendre(photographe, 0.9)
		await PhotosRessenti._photo(photographe, "voyageur-%s" % ("debout" if debout else "large"))
	(voyageur.get(&"liste") as Node).queue_free()
	voyageur.queue_free()
	ObjetsRetires.tout_remettre()
	photographe.get_tree().paused = false
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)


static func _les_tirs(photographe: Node) -> void:
	for element: String in ["feu", "foudre", "vent", "eau"]:
		await EssaiNouveautes._place(photographe, "jet")
		var depart := Vector3(-4.0, 0.0, 0.8)
		photographe._placer_le_heros(depart, depart + PROFIL)
		await photographe._images(30)
		var attaque: Attaque = photographe.joueur.combat.arme.combo[0].copier()
		attaque.elements.append(load("res://donnees/elements/%s.tres" % element) as Element)
		photographe.joueur.combat._lancer(attaque, false, Arme.Partie.COMBO)
		await PhotosRessenti._suivre(photographe, "tir-" + element, [14, 20, 28])
		await photographe._images(40)


# --- Les scènes des combinaisons ------------------------------------------------------------

static func _les_scenes(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	for nom in FICHES_COMBI:
		await EssaiCombinaisons._une_scene(photographe, nom, [30, 48, 66, 77, 82, 94, 110])
	EssaiCombinaisons._renvoyer_le_compagnon(photographe)
	await _la_file(photographe)
	photographe.get_window().size = EssaiCombinaisons.LARGE
	await photographe._images(20)
	for nom: String in ["kirin", "plasma", "tempete_de_fuego", "typhon"]:
		await EssaiCombinaisons._une_scene(photographe, nom, [60, 80, 96])


# Trois combinaisons déclenchées presque ensemble : chacune joue sa scène, l'une après l'autre.
static func _la_file(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	joueur.bonus_obtenus.clear()
	for carte: String in ["blaster", "tempete_de_fuego", "typhon_mystique"]:
		joueur.bonus_obtenus.append(load("res://donnees/bonus/%s.tres" % carte) as Bonus)
	photographe._poser("squelette", Vector3(1.8, 0.0, -0.8), 400.0)
	await photographe._images(30)
	for nom: String in ["plasma", "tempete_de_fuego", "typhon"]:
		EssaiCombinaisons._declencher(photographe, nom)
	var vues := PackedStringArray()
	var derniere: CinematiqueCombinaison = null
	for i in 1500:
		await photographe._images(1)
		var scene := CinematiqueCombinaison.active
		if is_instance_valid(scene) and scene != derniere and photographe.get_tree().paused:
			derniere = scene
			vues.append("%s à %.1f s" % [scene.fiche.titre, i / 60.0])
			await PhotosRessenti._suivre(photographe, "file-%d" % vues.size(), [66, 80])
	print("ESSAI file : ", " | ".join(vues), " (attendu trois scènes) ; en pause à la fin ",
		photographe.get_tree().paused, ", file vide ", photographe.get_tree().get_nodes_in_group(
		CinematiqueCombinaison.GROUPE_FILE).is_empty())
