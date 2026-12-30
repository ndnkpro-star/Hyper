# essai_energie.gd
# Le 2e lot du 28/12/2026 (étapes 591 à 594), joué pour de vrai pendant la séance
# « -- --photos --reglages --energie » : l'énergie (roulades, sorts, léthargie, Plume du vent), le
# Coup de grâce refusé tant que l'ennemi vole, les ennemis protégés que rien ne fait tomber, le
# Talon d'Achille, et l'Écho des Ruines (pylônes écartés, traits de runes, court-circuit).
# Étapes 609 à 611 : la léthargie de 4 s, le Coup de grâce qui ne coûte rien s'il achève sa cible,
# et la Pile de Volta.
class_name EssaiEnergie
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const DEPART := Vector3(-2.6, 0.0, 1.0)
const PLUME: Bonus = preload("res://donnees/objets/plume_du_vent.tres")
const PILE: Bonus = preload("res://donnees/objets/pile_de_volta.tres")
const TALON: Bonus = preload("res://donnees/objets/talon_d_achille.tres")
const EN_L_AIR: Statut = preload("res://donnees/statuts/en_l_air.tres")
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const PROTEGES: Array[String] = ["porte_dalle", "pion_gladiateur", "roi_cendres", "squelette"]


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _la_grace_qui_acheve(photographe)
	await la_poursuite_qui_acheve(photographe)
	await _l_echo(photographe)
	await _la_grace(photographe)
	await _les_proteges(photographe)
	await _le_talon(photographe)
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await _l_echo_debout(photographe)
	await _les_roulades(photographe, "sans objet")
	await _un_sort_en_lethargie(photographe)
	photographe.joueur.appliquer_bonus(PLUME)
	await _les_roulades(photographe, "Plume du vent")
	var endurance: Endurance = photographe.joueur.endurance
	endurance.energie = 120.0
	photographe.joueur.appliquer_bonus(PILE)
	print("ESSAI pile : énergie 120 / 300 → ", endurance.energie, " / ", endurance.maximum,
		" (attendu 220 / 400)")
	await _les_roulades(photographe, "Plume du vent et Pile de Volta")


# --- L'énergie --------------------------------------------------------------------------------

static func _appuyer(photographe: Node, action: StringName) -> void:
	Input.action_press(action)
	await photographe._images(2)
	Input.action_release(action)
	await photographe._images(1)


# On roule sans s'arrêter jusqu'à la léthargie, on essaie encore, et on attend qu'elle finisse.
static func _les_roulades(photographe: Node, nom: String) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	joueur.endurance.remplir()
	var nombre := 0
	while not joueur.endurance.lethargie and nombre < 30:
		if joueur.roulade.en_cours:
			await photographe._images(1)
			continue
		await _appuyer(photographe, &"esquive")
		nombre += 1
		if nombre == 3:
			await PhotosRessenti._photo(photographe, "energie-3-roulades")
	await PhotosRessenti._photo(photographe, "energie-lethargie-debut")
	await photographe._images(40)
	var place := joueur.global_position
	var refus := joueur.endurance.refus
	await _appuyer(photographe, &"esquive")
	await photographe._images(6)
	await PhotosRessenti._photo(photographe, "energie-refus")
	var images := 49
	while joueur.endurance.lethargie and images < 1200:
		await photographe._images(1)
		images += 1
		if images == 140:
			await PhotosRessenti._photo(photographe, "energie-lethargie-milieu")
	print("ESSAI énergie, ", nom, " : ", nombre, " roulades (coût ", joueur.roulade.cout_reel(),
		") avant la léthargie ; roulade refusée ", joueur.endurance.refus > refus, ", bougé de ",
		snappedf(place.distance_to(joueur.global_position), 0.1), " m ; finie après ",
		snappedf(images / 60.0, 0.1), " s, énergie ", joueur.endurance.energie)
	await _appuyer(photographe, &"esquive")
	print("ESSAI énergie, après : roule de nouveau ", joueur.roulade.en_cours)
	await photographe._images(40)


# Un sort ne coûte rien (étape 608) : la barre ne bouge pas, et il part même en léthargie. Son
# bouton ne montre alors aucune attente.
static func _un_sort_en_lethargie(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	for nom: String in ["ruee_orage_3", "boule_de_feu", "surcharge"]:
		joueur.endurance.remplir()
		joueur.lanceur_sort.equiper(load("res://donnees/sorts/%s.tres" % nom) as Sort)
		await photographe._images(5)
		await _appuyer(photographe, &"sort")
		var reste := joueur.endurance.energie
		await photographe._images(90)
		joueur.lanceur_sort.equiper(joueur.lanceur_sort.sort_de_base)
		joueur.endurance.depenser(1000.0)
		await photographe._images(5)
		if nom == "boule_de_feu":
			await PhotosRessenti._photo(photographe, "energie-sort-en-lethargie")
		var charges := joueur.lanceur_sort.charges
		var attente := joueur.lanceur_sort.attente_affichee()
		await _appuyer(photographe, &"sort")
		print("ESSAI énergie, ", nom, " : reste ", snappedf(reste, 0.1), " / 300 (attendu 300) ; ",
			"en léthargie ", joueur.endurance.lethargie, ", attente du bouton ", attente,
			", il part ", joueur.lanceur_sort.charges < charges, " (attendu true)")
		await photographe._images(120)


# --- Le Coup de grâce -------------------------------------------------------------------------

# L'énergie avant et après le coup (étape 610) : il achève sa cible (rien à payer), ou non (80) ;
# avec trop peu d'énergie (léthargie seulement s'il n'achève pas) ; et comme en coop, où la mort
# n'arrive qu'après le paiement.
static func _la_grace_qui_acheve(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for cas: Array in [[300.0, 50.0], [300.0, 9000.0], [30.0, 50.0], [30.0, 9000.0]]:
		var cible := await _en_place(photographe, "squelette", 4.0)
		var endurance := joueur.endurance
		cible.points_de_vie.maximum = 9000.0
		cible.points_de_vie.actuels = cas[1]
		ProjectionEnnemi.faire_tomber(cible, PROFIL)
		ProjectionEnnemi.tenir_a_terre(cible, 3.0)
		await photographe._images(30)
		joueur.combat.recharge_speciale = 0.0
		endurance.energie = cas[0]
		# (L'énergie ne revient pas pendant la mesure.)
		endurance.temps_avant_retour = 30.0
		joueur.combat._lancer_speciale()
		var images := 0
		while joueur.combat.etat != CombatJoueur.Etat.RECUPERATION and images < 120:
			await photographe._images(1)
			images += 1
		var vaincu := not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT
		print("ESSAI grâce qui achève, ", cas[1], " PV : vaincu ", vaincu, ", énergie ", cas[0],
			" → ", snappedf(endurance.energie, 0.1), " (coût ",
			TextesArmes.energie(joueur.combat.arme.attaque_speciale, true), "), léthargie ",
			endurance.lethargie)
		if cas[1] < 100.0:
			# (« Énergie rendue » s'écrit une demi-seconde après le coup.)
			await photographe._images(35)
			await PhotosRessenti._photo(photographe, "grace-energie-rendue-%d" % roundi(cas[0]))
		elif is_instance_valid(cible):
			# Comme en coop : l'annonce de sa mort arrive maintenant, après le paiement.
			cible.set_meta(ObjetSoinSpeciale.META_MOMENT, Engine.get_physics_frames())
			endurance.quand_ennemi_vaincu(cible)
			print("ESSAI grâce, mort annoncée après coup (coop) : énergie ",
				snappedf(endurance.energie, 0.1), " (attendu ", cas[0], "), léthargie ",
				endurance.lethargie, " (attendu false)")
		await photographe._images(60)


# La Poursuite lunaire (étape 612) : si elle achève, elle ne coûte rien et rend 80 d'énergie.
static func la_poursuite_qui_acheve(photographe: Node) -> void:
	for cas: Array in [[200.0, 30.0], [200.0, 9000.0], [280.0, 30.0], [10.0, 9000.0]]:
		await EssaiNouveautes._place(photographe, "taijutsu")
		photographe._placer_le_heros(DEPART, DEPART + PROFIL)
		var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * 1.6, 60.0)
		var joueur: Joueur = photographe.joueur
		await photographe._images(40)
		cible.points_de_vie.maximum = 9000.0
		cible.points_de_vie.actuels = cas[1]
		joueur.combat.arme.equiper_speciale(
			load("res://donnees/armes/taijutsu/poursuite_lunaire.tres") as SpecialeArme)
		joueur.combat.recharge_speciale = 0.0
		joueur.endurance.remplir()
		joueur.endurance.energie = cas[0]
		joueur.endurance.temps_avant_retour = 30.0
		ProjectionEnnemi.projeter(cible, PROFIL, 5.0, joueur)
		await photographe._images(6)
		joueur.combat._lancer_speciale()
		await photographe._images(50)
		await PhotosRessenti._photo(photographe, "poursuite-energie-%d-%d" % [cas[0], cas[1]])
		var vaincu := not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT
		print("ESSAI poursuite, ", cas[1], " PV : vaincu ", vaincu, ", énergie ", cas[0], " → ",
			snappedf(joueur.endurance.energie, 0.1), " (",
			TextesArmes.energie(joueur.combat.arme.attaque_speciale, true), "), léthargie ",
			joueur.endurance.lethargie)
		await photographe._images(40)


# Projeté : refusé tant qu'il vole ; dès qu'il a touché le sol, le même coup part.
static func _la_grace(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for attente: int in [3, 8, 14, 20, 30, 45, 60]:
		var cible := await _en_place(photographe, "squelette", 4.0)
		joueur.combat.recharge_speciale = 0.0
		var vie := cible.points_de_vie.actuels
		ProjectionEnnemi.projeter(cible, PROFIL, 5.0, joueur)
		await photographe._images(attente)
		var vole := ProjectionEnnemi.dans_les_airs(cible)
		var a_terre := ProjectionEnnemi.est_a_terre(cible)
		joueur.combat._lancer_speciale()
		await photographe._images(2)
		if attente == 8:
			await PhotosRessenti._photo(photographe, "grace-refusee")
		await photographe._images(100)
		print("ESSAI grâce, ", attente, " images après la projection : vole ", vole, ", à terre ",
			a_terre, " → dégâts ", snappedf(vie - cible.points_de_vie.actuels, 0.1), ", recharge ",
			snappedf(joueur.combat.recharge_speciale, 0.1), ", ", EssaiNouveautes._heros(joueur))


static func _en_place(photographe: Node, ennemi: String, distance: float) -> Ennemi:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var cible: Ennemi = photographe._poser(ennemi, DEPART + PROFIL * distance, 60.0)
	await photographe._images(40)
	return cible


# --- Les ennemis protégés ---------------------------------------------------------------------

# On essaie de les projeter, de les faire tomber et de les soulever : protégés, rien ne bouge.
static func _les_proteges(photographe: Node) -> void:
	for nom in PROTEGES:
		var cible := await _en_place(photographe, nom, 4.0)
		if nom == "squelette":
			BouclierMagique.donner(cible, 0.0)
		elif cible is RoiDesCendres:
			(cible as RoiDesCendres).bouclier_actif = true
		await photographe._images(3)
		var protege := ProtectionEnnemi.est_protege(cible)
		var resultat := await _malmener(photographe, cible)
		print("ESSAI protégé, ", nom, " : protégé ", protege, ", ", resultat, " (attendu : rien)")
		if nom == "squelette":
			BouclierMagique.enlever(cible)
			await photographe._images(3)
			print("ESSAI protégé, le même sans bouclier : ", await _malmener(photographe, cible))


static func _malmener(photographe: Node, cible: Ennemi) -> String:
	var place := cible.global_position
	var haut := 0.0
	var terre := false
	ProjectionEnnemi.projeter(cible, PROFIL, 3.0, photographe.joueur)
	for i in 40:
		await photographe._images(1)
		haut = maxf(haut, ProjectionEnnemi.hauteur_de(cible))
		terre = terre or ProjectionEnnemi.est_a_terre(cible)
	var loin := place.distance_to(cible.global_position)
	await photographe._images(70)
	ProjectionEnnemi.faire_tomber(cible, PROFIL)
	for i in 30:
		await photographe._images(1)
		terre = terre or ProjectionEnnemi.est_a_terre(cible)
	await photographe._images(70)
	TechniqueEnLAir.soulever(cible, EN_L_AIR, 0.0)
	for i in 30:
		await photographe._images(1)
		haut = maxf(haut, ProjectionEnnemi.hauteur_de(cible))
	await photographe._images(60)
	return "projeté de %.1f m, monté de %.1f m, tombé %s" % [loin, haut, terre]


# --- Le Talon d'Achille -----------------------------------------------------------------------

static func _le_talon(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var sans := await _un_coup_et_une_brulure(photographe)
	joueur.appliquer_bonus(TALON)
	var avec := await _un_coup_et_une_brulure(photographe)
	print("ESSAI talon : debout / en l'air / à terre / brûlure à terre : ", sans, " → avec ", avec)


static func _un_coup_et_une_brulure(photographe: Node) -> String:
	var resultats := PackedStringArray()
	for posture: String in ["debout", "en l'air", "à terre", "brûlure"]:
		var cible := await _en_place(photographe, "squelette", 4.0)
		if posture == "en l'air":
			TechniqueEnLAir.soulever(cible, EN_L_AIR, 0.0)
			await photographe._images(8)
		elif posture != "debout":
			ProjectionEnnemi.faire_tomber(cible, PROFIL)
			ProjectionEnnemi.tenir_a_terre(cible, 2.0)
			await photographe._images(30)
		var vie := cible.points_de_vie.actuels
		if posture == "brûlure":
			cible.statuts.appliquer(BRULURE, photographe.joueur, null, 5)
			await photographe._images(75)
		else:
			var coup := Coup.new()
			coup.source = photographe.joueur
			coup.degats = 100.0
			coup.direction = PROFIL
			cible.recevoir_coup(coup)
		resultats.append(str(snappedf(vie - cible.points_de_vie.actuels, 0.1)))
	return " / ".join(resultats)


# --- L'Écho des Ruines ------------------------------------------------------------------------

static func _un_echo(photographe: Node) -> EchoRuines:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 3.4), Vector3(0.0, 0.0, -2.0))
	var echo := photographe._poser("echo_ruines", Vector3(0.0, 0.0, -2.4), 5.0) as EchoRuines
	echo.temps_avant_statues = 1000.0
	await photographe._images(30)
	echo.cible = photographe.joueur
	echo._poser_statues()
	return echo


static func _l_echo(photographe: Node) -> void:
	for essai in 4:
		var echo := await _un_echo(photographe)
		await photographe._images(20)
		var textes := PackedStringArray()
		var statues := echo._statues()
		for i in statues.size():
			for j in i:
				textes.append("%.1f" % statues[i].global_position.distance_to(
					statues[j].global_position))
		var au_boss := PackedStringArray()
		for statue in statues:
			au_boss.append("%.1f" % statue.global_position.distance_to(echo.global_position))
		print("ESSAI écho : ", statues.size(), " pylônes, entre eux ", " / ".join(textes),
			" m, au boss ", " / ".join(au_boss), " m, salle ",
			Salle.limites_du_sol(echo, 0.0).size)
	var boss := await _un_echo(photographe)
	for i: int in [50, 12, 12, 40]:
		await photographe._images(i)
		await PhotosRessenti._photo(photographe, "echo-%d" % Engine.get_physics_frames())
	await _le_court_circuit(photographe, boss)


static func _le_court_circuit(photographe: Node, boss: EchoRuines) -> void:
	boss.attaque_en_cours = boss.attaque_dalles
	boss._changer_etat(Ennemi.Etat.PREPARATION)
	boss._montrer_les_visees(true)
	await photographe._images(12)
	var avant := boss.etat
	var statue := boss._statues()[0]
	for i in 3:
		var coup := Coup.new()
		coup.source = photographe.joueur
		coup.degats = 20.0
		statue.recevoir_coup(coup)
		await photographe._images(2)
	var apres := boss.etat
	for i in 6:
		await PhotosRessenti._photo(photographe, "court-circuit-%d" % i)
		await photographe._images(5)
	var traits := photographe.get_tree().root.find_children("*", "TraitDeRune", true, false).size()
	var images := 36
	while boss.etat == Ennemi.Etat.ETOURDI and images < 200:
		await photographe._images(1)
		images += 1
	print("ESSAI court-circuit : état ", Ennemi.Etat.keys()[avant], " → ", Ennemi.Etat.keys()[apres],
		" (attendu PREPARATION → ETOURDI), figé ", snappedf(images / 60.0, 0.1), " s, pylônes ",
		boss._statues().size(), ", traits restants ", traits, " (attendu 2 et 2)")
	# Il se cache dans un pylône : celui-ci se brise, mais sans court-circuit.
	boss._se_cacher_dans_une_statue()
	await photographe._images(3)
	print("ESSAI cachette : court-circuit ", boss.temps_court_circuit > 0.0, " (attendu false), ",
		"pylônes ", boss._statues().size())


static func _l_echo_debout(photographe: Node) -> void:
	await _un_echo(photographe)
	await photographe._images(70)
	await PhotosRessenti._photo(photographe, "echo-debout")
