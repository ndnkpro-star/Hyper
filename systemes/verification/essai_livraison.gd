# essai_livraison.gd
# Les huit livraisons de l'atelier 3D du 28/12/2026 (étapes 595 à 600), jouées pour de vrai pendant
# la séance de photos :
# - « -- --photos --reglages --livraison » : les zones au sol, les feux, l'Aspiration, la
#   Surcharge, le Balayage et la Poursuite lunaires, le cœur de The Loved, les coups imprégnés d'un
#   élément, les malus sur les ennemis, les loups, et les deux objets doublés ;
# - « -- --photos --reglages --portes a » (ou « b ») : la porte de chaque boss, et le boss derrière.
class_name EssaiLivraison
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const DEPART := Vector3(-2.6, 0.0, 1.0)
const PORTES_A: Array[String] = ["ruines", "glacier", "crypte"]
const PORTES_B: Array[String] = ["volcan", "horlogerie", "cirque", "echiquier"]
const ELEMENTS: Array[String] = ["feu", "foudre", "eau", "vent"]
const MALUS: Dictionary = {
	"feu": "brulure", "foudre": "charge_foudre", "eau": "mouille", "vent": "en_l_air"
}
const MAITRISE: Bonus = preload("res://donnees/bonus/maitrise_elementaire.tres")
const FEU_CHARGE: Bonus = preload("res://donnees/bonus/feu_chargee.tres")
const FEU_COMBO: Bonus = preload("res://donnees/bonus/feu_combo.tres")
const CENDRE: Bonus = preload("res://donnees/objets/cendre_de_grace.tres")
const BUVEUSE: Bonus = preload("res://donnees/objets/la_buveuse.tres")
const SURCHARGE: Statut = preload("res://donnees/statuts/surcharge_3.tres")
## Chaque sorte de zone au sol : un ennemi et son attaque.
const ZONES: Array[Array] = [
	["squelette", "attaque"], ["boss_ruines", "attaque_charge"], ["boss_ruines", "attaque_balayage"],
	["phoque_belier", "attaque_glissade"], ["loup_glaces", "attaque"], ["golem_glace", "attaque"],
	["roi_cendres", "attaque_souffle"], ["colosse_os", "attaque"]
]


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _les_objets(photographe)
	await _les_zones(photographe)
	await _les_feux(photographe)
	await _les_statuts_du_heros(photographe)
	await _le_taijutsu(photographe)
	await _le_coeur(photographe)
	await _les_coups(photographe)
	await _les_malus(photographe)
	await _les_loups(photographe)
	await _debout(photographe)


# « --livraison coups » : seulement les coups imprégnés, le combat debout, puis le rayon du Blaster.
static func seulement_les_coups(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	if OS.get_cmdline_user_args().has("rayon"):
		await _le_blaster(photographe)
		return
	if OS.get_cmdline_user_args().has("sillage"):
		await le_sillage(photographe)
		return
	await _les_coups(photographe)
	await _debout(photographe)
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _le_blaster(photographe)


static func _debout(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await _un_combat_debout(photographe)


# --- Les portes des boss ----------------------------------------------------------------------

static func les_portes(photographe: Node, moitie: String) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	var partie: Node = photographe.partie
	for monde: String in PORTES_B if moitie == "b" else PORTES_A:
		partie.mondes.append(load("res://donnees/mondes/%s.tres" % monde) as Monde)
		partie._entrer_dans_monde(partie.mondes.size() - 1)
		await photographe._attendre_la_salle()
		for boss in partie.monde.type_boss.ennemis:
			await _une_porte(photographe, monde, boss)
		PhotosRessenti.ecrire_tout()


# Le Repos des Danaïdes, la porte de ce boss, puis la salle derrière : c'est bien lui.
static func _une_porte(photographe: Node, monde: String, boss: PackedScene) -> void:
	var partie: Node = photographe.partie
	var nom := boss.resource_path.get_file().get_basename()
	partie._changer_de_salle(partie.type_avant_boss)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	partie.boss_tire = boss
	var types: Array[TypeSalle] = [partie.monde.type_boss]
	partie.types_portes = types
	partie.ouvrir_portes()
	var porte: Portail = partie.portes[0]
	var joueur: Joueur = photographe.joueur
	joueur.global_position = Vector3(1.2, 0.0, porte.global_position.z + 4.5)
	joueur.reset_physics_interpolation()
	await photographe._images(25)
	await PhotosRessenti._photo(photographe, "porte-%s-fermee" % nom)
	await photographe._images(110)
	await PhotosRessenti._photo(photographe, "porte-%s" % nom)
	var haut: float = porte.porte_monde.hauteur_texte if porte.porte_monde != null else 0.0
	var lieu := porte.global_position
	partie._partir_par_la_porte(partie.monde.type_boss)
	await photographe._images(3)
	await photographe._attendre_la_salle()
	partie.salle_actuelle.en_attente = false
	var trouve := ""
	for tour in 300:
		await photographe._images(1)
		var ennemi := photographe.get_tree().get_first_node_in_group(&"ennemis") as Node
		if ennemi != null:
			trouve = ennemi.scene_file_path.get_file().get_basename()
			break
	print("ESSAI porte, ", monde, " : ", nom, ", porte en ", lieu.snappedf(0.1),
		", texte à %.1f m ; derrière : %s" % [haut, trouve])
	# (En attente : sans ennemi, la salle se croirait gagnée et le choix de cartes figerait l'essai.)
	partie.salle_actuelle.en_attente = true
	photographe.get_tree().call_group(&"ennemis", "queue_free")
	await photographe._images(3)


# --- Les deux objets doublés --------------------------------------------------------------------

static func _les_objets(photographe: Node) -> void:
	for objet: Bonus in [CENDRE, BUVEUSE]:
		var gains := PackedStringArray()
		for ennemi: String in ["squelette", "champion_ruines"]:
			await EssaiNouveautes._place(photographe, "epee")
			var joueur: Joueur = photographe.joueur
			if not objet in joueur.bonus_obtenus:
				joueur.appliquer_bonus(objet)
			var cible: Ennemi = photographe._poser(ennemi, DEPART + PROFIL * 3.0, 1.0)
			await photographe._images(40)
			var avant := _part(joueur, objet)
			var coup := Coup.new()
			coup.source = joueur
			coup.degats = 99999.0
			coup.direction = PROFIL
			coup.partie = Arme.Partie.SPECIALE if objet == CENDRE else -1
			coup.par_sort = objet == BUVEUSE
			cible.recevoir_coup(coup)
			await photographe._images(4)
			gains.append("%s +%.0f %%" % [ennemi, (_part(joueur, objet) - avant) * 100.0])
		print("ESSAI ", objet.nom, " : ", ", ".join(gains), " (attendu +2 et +10)")


static func _part(joueur: Joueur, objet: Bonus) -> float:
	return ObjetCendre.part_gagnee(joueur) if objet == CENDRE else ObjetBuveuse.part_gagnee(joueur)


# --- Les zones au sol et les feux ----------------------------------------------------------------

# Au début, au milieu et juste avant le coup.
static func _les_zones(photographe: Node) -> void:
	for cas in ZONES:
		await EssaiNouveautes._place(photographe, "epee")
		photographe._placer_le_heros(Vector3(1.6, 0.0, 1.4), Vector3(0.0, 0.0, -1.0))
		var ennemi: Ennemi = photographe._poser(cas[0], Vector3(0.0, 0.0, -1.0), 20.0)
		await photographe._images(40)
		var attaque := ennemi.get(cas[1]) as Attaque
		if attaque == null:
			print("ESSAI zone : pas d'attaque « ", cas[1], " » pour ", cas[0])
			continue
		photographe._attaquer(ennemi, attaque)
		var moment := 0
		for part: float in [0.3, 0.45, 0.2]:
			moment += 1
			await photographe._images(maxi(roundi(attaque.duree_preparation * part * 60.0), 1))
			await PhotosRessenti._photo(photographe, "zone-%s-%s-%d" % [cas[0], cas[1], moment])
		print("ESSAI zone, ", cas[0], " : ", attaque.nom, ", %.2f s" % attaque.duree_preparation)


static func _les_feux(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 3.6), Vector3(0.0, 0.0, 0.0))
	var lieu := photographe.joueur.get_parent() as Node
	var x := -5.0
	for nom: String in ["zone_element", "zone_feu_tornade", "zone_feu_large"]:
		var scene := load("res://acteurs/effets/%s.tscn" % nom) as PackedScene
		var zone := scene.instantiate() as ZoneElement
		zone.element = load("res://donnees/elements/feu.tres") as Element
		zone.source = photographe.joueur
		zone.duree = 2.5
		lieu.add_child(zone)
		zone.global_position = photographe.centre + Vector3(x, 0.0, 0.0)
		x += 4.4
	for i: int in [6, 30, 60, 45, 12, 12]:
		await photographe._images(i)
		await PhotosRessenti._photo(photographe, "feux-%d" % Engine.get_physics_frames())
	await photographe._images(60)
	print("ESSAI feux, après : zones ", photographe.get_tree().get_nodes_in_group(
		ZoneElement.GROUPE).size(), ", feux comptés ", ZoneElement._feux, " (attendu 0 et 0)")


# La traînée de feu du Blaster. (La scène du Plasma joue d'abord : on l'attend.)
static func _le_blaster(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._donner("blaster")
	var plasma := EtatPlasma.de(photographe.joueur)
	photographe._placer_le_heros(Vector3(-5.0, 0.0, 1.0), Vector3(5.0, 0.0, 0.4))
	if plasma != null:
		plasma.gagner_charge(99)
	await photographe._images(200)
	# (Le rayon part au 3e coup du combo.)
	photographe.joueur.combat._lancer(load("res://donnees/armes/epee/demi_lune.tres") as Attaque,
		false, Arme.Partie.COMBO)
	plasma._tirer_rayon()
	for i: int in [6, 14, 40, 60, 120]:
		await photographe._images(i)
		await PhotosRessenti._photo(photographe, "blaster-%d" % Engine.get_physics_frames())
	print("ESSAI rayon : zones ", photographe.get_tree().get_nodes_in_group(ZoneElement.GROUPE).size(),
		", feux ", ZoneElement._feux)
	await photographe._images(480)
	print("ESSAI rayon, 10 s après : feux ", ZoneElement._feux, " (attendu 0)")


# --- Le héros -----------------------------------------------------------------------------------

static func _les_statuts_du_heros(photographe: Node) -> void:
	for nom: String in ["aspiration", "surcharge_3"]:
		await EssaiNouveautes._place(photographe, "epee")
		photographe._placer_le_heros(Vector3(-3.0, 0.0, 1.0), Vector3(3.0, 0.0, 1.0))
		photographe._poser("squelette", Vector3(1.0, 0.0, -1.4), 60.0)
		await photographe._images(30)
		var joueur: Joueur = photographe.joueur
		joueur.statuts.appliquer(load("res://donnees/statuts/%s.tres" % nom) as Statut, joueur)
		for i in 8:
			if i == 3:
				Input.action_press(&"deplacement_droite")
			await photographe._images(9)
			await PhotosRessenti._photo(photographe, "%s-%d" % [nom, i])
		Input.action_release(&"deplacement_droite")
		await photographe._images(200 if nom == "aspiration" else 5)
		print("ESSAI ", nom, " : reste-t-il des tourbillons ? ", photographe.get_tree().root \
			.find_children("*", "Aspiration", true, false).size())
		joueur.statuts.vider()


static func _le_taijutsu(photographe: Node) -> void:
	for cas: Array in [["balayage_lunaire", 1.6, false], ["balayage_lunaire", 1.6, true]]:
		await EssaiNouveautes._place(photographe, "taijutsu")
		photographe._placer_le_heros(DEPART, DEPART + PROFIL)
		var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * float(cas[1]), 60.0)
		var joueur: Joueur = photographe.joueur
		await photographe._images(40)
		if cas[2]:
			joueur.statuts.appliquer(SURCHARGE, joueur)
		var vie := cible.points_de_vie.actuels
		photographe._frapper("taijutsu/" + String(cas[0]))
		var nom := "balayage%s" % ("-surcharge" if cas[2] else "")
		await PhotosRessenti._suivre(photographe, nom, [5, 9, 12, 15, 18, 22, 28])
		print("ESSAI ", nom, " : dégâts %.0f, " % (vie - cible.points_de_vie.actuels),
			EssaiNouveautes._heros(joueur))
		joueur.statuts.vider()
	# La Poursuite lunaire : l'ennemi vient d'être projeté, le héros réapparaît derrière lui.
	await EssaiNouveautes._place(photographe, "taijutsu")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var projete: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 1.6, 60.0)
	var heros: Joueur = photographe.joueur
	await photographe._images(40)
	heros.combat.arme.equiper_speciale(
		load("res://donnees/armes/taijutsu/poursuite_lunaire.tres") as SpecialeArme)
	heros.combat.recharge_speciale = 0.0
	ProjectionEnnemi.projeter(projete, PROFIL, 5.0, heros)
	await photographe._images(6)
	var avant := projete.points_de_vie.actuels
	heros.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "poursuite", [2, 5, 8, 11, 14, 17, 20, 24, 28, 34, 42])
	await photographe._images(40)
	print("ESSAI poursuite : dégâts %.0f, " % (avant - projete.points_de_vie.actuels),
		EssaiNouveautes._heros(heros))


static func _le_coeur(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 200.0
	joueur.points_de_vie.actuels = 200.0
	var voisin: Ennemi = photographe._poser("squelette", Vector3(3.0, 0.0, -2.0), 60.0)
	var ange := await EssaiSorts28._invoquer(photographe, "the_loved") as TheLoved
	await photographe._images(40)
	if not is_instance_valid(ange):
		print("ESSAI cœur : The Loved n'est pas là")
		return
	var pertes := EssaiSorts28._pertes(voisin)
	ange._subir(99999.0)
	for i in 34:
		await photographe._images(6)
		if i > 8:
			await PhotosRessenti._photo(photographe, "coeur-%03d" % (i * 6))
	print("ESSAI cœur de The Loved : un voisin perd ", " ".join(pertes), " (attendu 600), cœurs ",
		photographe.get_tree().root.find_children("*", "DernierBattement", true, false).size())


# --- Les coups imprégnés et les malus -------------------------------------------------------------

static func _un_coup(photographe: Node, chemin: String, elements: Array) -> void:
	var attaque := (load("res://donnees/armes/%s.tres" % chemin) as Attaque).copier()
	for element: String in elements:
		attaque.elements.append(load("res://donnees/elements/%s.tres" % element) as Element)
	photographe.joueur.combat._lancer(attaque, false, Arme.Partie.COMBO)


# Étape 603 (« --livraison sillage ») : le sillage vient avec une carte de COMBO d'un élément, pas
# avec les autres cartes. Ensuite, les trois vrais coups du combo : le feu est sur le dernier.
static func le_sillage(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _place_avec_un_ennemi(photographe, "epee", 1.8)
	var joueur: Joueur = photographe.joueur
	joueur.set_meta(CoupsElementaires.NIVEAU, 1)
	for cas: Array in [[MAITRISE, 1], [FEU_CHARGE, 1], [FEU_COMBO, 2]]:
		joueur.appliquer_bonus(cas[0])
		print("ESSAI sillage, après ", cas[0].nom, " : niveau ",
			CoupsElementaires.niveau_de(joueur), " (attendu ", cas[1], ")")
	var coups := joueur.combat.arme.attaques_de_la_partie(Arme.Partie.COMBO)
	for k in coups.size():
		joueur.combat._lancer(coups[k], false, Arme.Partie.COMBO)
		for i in 6:
			await photographe._images(4)
			await PhotosRessenti._photo(photographe, "sillage-%d-%d" % [k + 1, i])
		print("ESSAI sillage, coup ", k + 1, " (", coups[k].nom, ") : éléments ",
			CoupsElementaires.noms_des_elements(coups[k], joueur))
		await photographe._images(40)


# Niveau 1 : l'enveloppe ; avec une carte de combo d'un élément : le sillage en plus.
static func _les_coups(photographe: Node) -> void:
	# Ce que l'essai a pris avant : le Blaster retire le feu de l'arme, The Loved cache le héros.
	photographe.joueur.elements_retires_de_l_arme.clear()
	var appel := AppelCompagnon.de(photographe.joueur)
	if appel != null:
		if is_instance_valid(appel.compagnon):
			appel.compagnon.queue_free()
		appel.queue_free()
	for niveau: int in [1, 2]:
		for cas: Array in [["epee", "epee/demi_lune", 5], ["taijutsu", "taijutsu/uppercut_celeste", 4],
				["jet", "jet/trois_kunai", 4]]:
			for element in ELEMENTS:
				await _place_avec_un_ennemi(photographe, cas[0], 1.8 if cas[0] != "jet" else 5.0)
				_un_coup(photographe, cas[1], [element])
				for i in 5:
					await photographe._images(cas[2])
					await PhotosRessenti._photo(photographe, "coup%d-%s-%s-%d" % [niveau, cas[0],
						element, i])
				await photographe._images(30)
		await _place_avec_un_ennemi(photographe, "epee", 1.8)
		_un_coup(photographe, "epee/demi_lune", ["feu", "eau"])
		for i in 5:
			await photographe._images(5)
			await PhotosRessenti._photo(photographe, "coup%d-epee-feu-eau-%d" % [niveau, i])
		if niveau == 1:
			photographe.joueur.appliquer_bonus(FEU_COMBO)
		print("ESSAI coups : niveau ", CoupsElementaires.niveau_de(photographe.joueur))


static func _place_avec_un_ennemi(photographe: Node, arme: String, distance: float) -> void:
	await EssaiNouveautes._place(photographe, arme)
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	photographe._poser("squelette", DEPART + PROFIL * distance, 60.0)
	await photographe._images(36)


# Trois ennemis de tailles différentes : 1 charge, la moitié, presque le maximum.
static func _les_malus(photographe: Node) -> void:
	for element in ELEMENTS:
		await EssaiNouveautes._place(photographe, "epee")
		photographe._placer_le_heros(Vector3(0.0, 0.0, 3.6), Vector3(0.0, 0.0, 0.0))
		var joueur: Joueur = photographe.joueur
		var statut := load("res://donnees/statuts/%s.tres" % MALUS[element]) as Statut
		var cibles: Array[Ennemi] = []
		var x := -4.6
		for nom: String in ["squelette", "loup_glaces", "squelette", "boss_ruines"]:
			var cible: Ennemi = photographe._poser(nom, Vector3(x, 0.0, 0.0), 200.0)
			cible.rotation.y = PI
			cibles.append(cible)
			x += 2.9
		await photographe._images(40)
		var maximum := cibles[0].statuts._cumuls_max_pour(statut, joueur)
		for cumuls: int in [1, maxi(maximum / 2, 1), maxi(maximum - 1, 1)]:
			for cible in cibles:
				if element == "vent":
					TechniqueEnLAir.soulever(cible, statut, 0.0)
				else:
					cible.statuts.appliquer(statut, joueur, null, cumuls)
			await photographe._images(24)
			await PhotosRessenti._photo(photographe, "malus-%s-%d" % [element, cumuls])
		await photographe._images(12)
		print("ESSAI malus ", element, " : maximum ", maximum, ", parts montrées ",
			(cibles[0].get_node("MalusElementaires") as MalusElementaires).parts)
		for cible in cibles:
			cible.statuts.vider()
		await photographe._images(40)
		print("ESSAI malus ", element, ", effacé : ",
			(cibles[0].get_node("MalusElementaires") as MalusElementaires).parts, " (attendu vide)")


static func _les_loups(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 3.0), Vector3(0.0, 0.0, 0.0))
	var x := -3.6
	for nom: String in ["loup_glaces", "loup_alpha", "molosse_lave"]:
		var loup: Ennemi = photographe._poser(nom, Vector3(x, 0.0, 0.0), 20.0)
		loup.rotation.y = PI * 0.75
		x += 3.6
	await photographe._images(50)
	await PhotosRessenti._photo(photographe, "loups")


# Un vrai petit combat, téléphone debout : tout ensemble, à la taille du jeu.
static func _un_combat_debout(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	for place: Vector3 in [Vector3(-1.4, 0.0, -1.2), Vector3(1.6, 0.0, -1.6), Vector3(0.2, 0.0, -3.4)]:
		var ennemi: Ennemi = photographe._poser("squelette", place, 60.0)
		ennemi.vitesse = 2.5
		ennemi.distance_attaque = 1.8
	joueur.statuts.appliquer(SURCHARGE, joueur)
	for i in 14:
		_un_coup(photographe, ["epee/demi_lune", "epee/croix"][i % 2], ["feu"] if i < 7 else ["eau"])
		await photographe._images(14)
		await PhotosRessenti._photo(photographe, "debout-%02d" % i)
		await photographe._images(12)
