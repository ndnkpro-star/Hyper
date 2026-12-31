# essai_personnages.gd
# Les livraisons du 31/12/2026 (étapes 637 à 640), jouées pour de vrai pendant la séance
# « -- --photos --reglages --personnages soin », « vampire », « parieur » ou « shopper »
# (le Vampire : avec --monde 2, la Crypte) : le soin du héros et sa barre de vie, les six attaques
# du Vampire et son ombre, une partie contre le Parieur, un achat et un refus chez le Shopper.
class_name EssaiPersonnages
extends RefCounted

const JAMAIS: float = 9999.0
const PLACE := Vector3(0.0, 0.0, -2.6)


static func tout(photographe: Node) -> void:
	photographe.get_window().size = PhotosRessenti.ECRAN
	await photographe._images(20)
	var mots := OS.get_cmdline_user_args()
	if mots.has("soin"):
		await _le_soin(photographe)
	if mots.has("vampire"):
		await _le_vampire(photographe)
	if mots.has("parieur"):
		await _le_parieur(photographe)
	if mots.has("shopper"):
		await _le_shopper(photographe)


# Un gros soin, un petit, puis dix petits d'affilée : combien de points, combien d'effets.
static func _le_soin(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var vie := joueur.points_de_vie
	for soin: Array in [["gros", 0.4], ["petit", 0.04]]:
		vie.subir_degats(vie.actuels - vie.maximum * 0.3)
		await photographe._images(90)
		var avant := vie.actuels
		joueur.soigner(vie.maximum * float(soin[1]))
		await PhotosRessenti._suivre(photographe, "soin-" + str(soin[0]), [2, 8, 16, 26, 40, 60])
		print("ESSAI soin ", soin[0], " : +", snappedf(vie.actuels - avant, 0.1), " sur ",
			vie.maximum, " ; effets en cours ", _effets(joueur))
		await photographe._images(60)
	print("ESSAI soin fini : effets restants ", _effets(joueur), " (0 attendu)")
	for i in 10:
		joueur.soigner(1.0)
		await photographe._images(6)
	print("ESSAI soins à la suite : effets en cours ", _effets(joueur), " (1 attendu)")
	vie.subir_degats(vie.actuels - vie.maximum)
	joueur.soigner(50.0)
	await photographe._images(90)
	print("ESSAI soin à pleine vie : effets ", _effets(joueur), " (0 attendu)")


static func _effets(joueur: Joueur) -> int:
	return joueur.find_children("EffetSoin*", "", false, false).size()


# Le Vampire seul avec le héros ; il ne fait que ce qu'on lui demande.
static func _le_vampire(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var lui := photographe._poser("vampire", PLACE + Vector3.FORWARD * 2.0, 1.0) as Vampire
	lui.seuil_colere = 0.0
	for i in 60:
		_calmer(lui)
		await photographe._images(1)
	print("ESSAI Vampire : modèle ", lui.modele_anime != null, ", ombre prête ", lui.brume != null)
	await PhotosRessenti._photo(photographe, "vampire-repos")
	for nom: String in ["attaque_balayage", "attaque_charge", "attaque_nuee", "attaque_vagues",
			"attaque_invocation", "attaque_festin"]:
		await _une_attaque(photographe, lui, nom)
	lui.points_de_vie.subir_degats(9999999.0)
	await PhotosRessenti._suivre(photographe, "vampire-mort", [6, 16, 28, 40])
	await photographe._images(60)
	print("ESSAI Vampire vaincu : encore là ", is_instance_valid(lui), " (false attendu)")


static func _calmer(lui: Vampire) -> void:
	for reglage: String in ["temps_avant_nuee", "temps_avant_vagues", "temps_avant_festin",
			"temps_avant_invocation"]:
		lui.set(reglage, JAMAIS)
	lui.distance_balayage = 0.0
	lui.distance_charge_min = JAMAIS


static func _une_attaque(photographe: Node, lui: Vampire, nom: String) -> void:
	photographe.joueur.protection_restante = 60.0
	lui.nuees_restantes = 1
	lui.cible = photographe.joueur
	lui.points_de_vie.subir_degats(lui.points_de_vie.maximum * 0.02, 0.0)
	lui.attaque_en_cours = lui.get(nom) as Attaque
	lui._changer_etat(Ennemi.Etat.PREPARATION)
	var gestes := PackedStringArray()
	var ombre := 0
	var cache := 0
	for image in 330:
		_calmer(lui)
		var geste := String(lui.modele_anime.lecteur.current_animation)
		if not geste in gestes:
			gestes.append(geste)
		ombre += int(lui.temps_intangible > 0.0)
		cache += int(not lui.modele_anime.visible)
		if image % 18 == 9 and image < 170:
			await PhotosRessenti._photo(photographe, "vampire-%s-%03d" % [nom.substr(8), image])
		await photographe._images(1)
		# (Le festin dure tant que sa vie n'est pas pleine : on l'arrête.)
		if nom == "attaque_festin" and image == 200:
			lui.points_de_vie.subir_degats(1.0)
	print("ESSAI Vampire ", nom, " : gestes ", gestes, ", ombre ", snappedf(ombre / 60.0, 0.1),
		" s, corps caché ", snappedf(cache / 60.0, 0.1), " s, à la fin visible ",
		lui.modele_anime.visible, ", état ", lui.etat)


static func _un_personnage(photographe: Node, scene: String) -> Node3D:
	await EssaiNouveautes._place(photographe, "epee")
	var lui := (load("res://acteurs/pnj/%s.tscn" % scene) as PackedScene).instantiate() as Node3D
	photographe.joueur.get_parent().add_child(lui)
	lui.global_position = photographe.centre + PLACE
	await PhotosRessenti._suivre(photographe, scene, [6, 20, 40, 70])
	return lui


# Une partie gagnée puis encaissée : le salut, le jeu, la carte qu'il sort.
static func _le_parieur(photographe: Node) -> void:
	var lui := await _un_personnage(photographe, "parieur") as Parieur
	lui._parler()
	await _pendant(photographe, "parieur-accueil", 3)
	lui.dialogue._choisir(0)
	await _pendant(photographe, "parieur-jeu", 2)
	# La graine qui lui fait jouer Ciseaux : notre Pierre gagne.
	for graine in 200:
		seed(graine)
		if randi_range(0, 2) == 2:
			seed(graine)
			break
	lui.dialogue._choisir(0)
	await _pendant(photographe, "parieur-gagne", 4)
	print("ESSAI Parieur : étape ", lui.etape, ", portrait ", lui.dialogue.portrait.anime != null,
		", dialogue ouvert ", lui.dialogue.visible)
	lui.dialogue._choisir(0)
	await _pendant(photographe, "parieur-fin", 3)


# Un achat (il remercie), puis une visite sans rien prendre (tant pis).
static func _le_shopper(photographe: Node) -> void:
	var lui := await _un_personnage(photographe, "shopper")
	var joueur: Joueur = photographe.joueur
	var hud := photographe.get_tree().get_first_node_in_group(&"hud") as Hud
	joueur.or_possede = 9999
	for bonus: Bonus in (lui.get("catalogue") as CatalogueBonus).bonus:
		if lui.get("offres").size() < 3 and bonus is Objet and bonus.est_disponible(joueur) \
				and (bonus as Objet).prix > 0:
			lui.get("offres").append(bonus)
	for achat: bool in [true, false]:
		lui.call("_ouvrir_boutique")
		var nom := "shopper-achat" if achat else "shopper-refus"
		await _pendant(photographe, nom + "-boutique", 2)
		if achat:
			hud.temps_avant_choix = 0.0
			hud._choisir_bonus(hud.offres_affichees[0])
			await _pendant(photographe, nom + "-pris", 1)
		hud.temps_avant_choix = 0.0
		hud._partir_boutique()
		await photographe._images(4)
		var modele := lui.get("modele") as ModeleShopper
		print("ESSAI ", nom, " : geste ", modele.anime.lecteur.current_animation, ", or ",
			joueur.or_possede)
		await PhotosRessenti._suivre(photographe, nom, [10, 25, 45, 80])


# Des photos toutes les 0,4 s, en temps réel : le jeu est en pause derrière un dialogue.
static func _pendant(photographe: Node, nom: String, combien: int) -> void:
	for i in combien:
		await PhotosRessenti._attendre(photographe, 0.4)
		await PhotosRessenti._photo(photographe, "%s-%d" % [nom, i])
