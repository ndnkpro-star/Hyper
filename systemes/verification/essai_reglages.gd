# essai_reglages.gd
# Le 2e lot du 24/12/2026 (étapes 529 à 534), joué pour de vrai pendant la séance de photos
# (« -- --photos --reglages ») : le Saut en vrille, le bond, le harpon qui vise l'ennemi projeté, le
# Coup de grâce, la Résurgence, le Fouet de l'Osa 3, plusieurs niveaux d'un coup, l'appui long chez
# le maître d'armes et la Toupie céleste. Résultats dans le journal (lignes « ESSAI ») et photos.
class_name EssaiReglages
extends RefCounted

const LARGE := Vector2i(720, 480)
const DEBOUT := Vector2i(405, 720)
const PROFIL := Vector3(0.94, 0.0, -0.34)
const BOULE: Sort = preload("res://donnees/sorts/boule_de_feu.tres")


static func tout(photographe: Node) -> void:
	Options.definir_qualite(Options.Qualite.ECONOME)
	Ecran.tactile = true
	PhotosRessenti.photos.clear()
	# « --reglages --typhon » : seulement le ruban et le dragon d'eau (étapes 535 et 536).
	if OS.get_cmdline_user_args().has("--typhon"):
		await EssaiTyphon.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --combinaisons » : la livraison de l'atelier du 24/12/2026 (étapes 537 à 541).
	if OS.get_cmdline_user_args().has("--combinaisons"):
		await EssaiCombinaisons.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --danaides » : le 3e lot du 24/12/2026 (étapes 546 à 549).
	if OS.get_cmdline_user_args().has("--danaides"):
		await EssaiDanaides.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --en-l-air » : la 2e partie de ce lot (étapes 557 à 561).
	if OS.get_cmdline_user_args().has("--en-l-air"):
		await EssaiEnLAir.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --combos » : les enchaînements, et les corrections de l'étape 562.
	if OS.get_cmdline_user_args().has("--combos"):
		await EssaiCombos.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --rush » : le Shuriken explosif refait et le coup Rush (étapes 563 à 565).
	if OS.get_cmdline_user_args().has("--rush"):
		await EssaiRush.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --tigre » et « --reglages --break » : la 4e partie de ce lot (étapes 569 à 573).
	for option: String in ["--tigre", "--break"]:
		if OS.get_cmdline_user_args().has(option):
			if option == "--tigre":
				await EssaiTigre.tout(photographe)
			else:
				await EssaiBreak.tout(photographe)
			PhotosRessenti.ecrire_tout()
			return
	# « --reglages --rugit » : le geste et le tigre bleu de la Charge du tigre (étape 574).
	if OS.get_cmdline_user_args().has("--rugit"):
		await EssaiRugit.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --maudit », « --jet », « --sorts » : le lot du 28/12/2026 (étapes 577 à 583).
	for option: String in ["--maudit", "--jet", "--sorts"]:
		if OS.get_cmdline_user_args().has(option):
			if option == "--maudit":
				await EssaiMaudit.tout(photographe)
			elif option == "--jet":
				await EssaiTenChiJin.tout(photographe)
			else:
				await EssaiSorts28.tout(photographe)
			PhotosRessenti.ecrire_tout()
			return
	# « --reglages --scenes » : les scènes des combinaisons en plein combat (étape 575).
	if OS.get_cmdline_user_args().has("--scenes"):
		await EssaiScenes.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --deux-combinaisons » et « --cout-des-coups » : étapes 604 à 607.
	if OS.get_cmdline_user_args().has("--deux-combinaisons"):
		await EssaiScenes.deux_combinaisons(photographe)
		PhotosRessenti.ecrire_tout()
		return
	if OS.get_cmdline_user_args().has("--cout-des-coups"):
		await EssaiCoutDesCoups.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --menu-armes » : le nouveau menu du maître d'armes (étapes 585 à 588).
	if OS.get_cmdline_user_args().has("--menu-armes"):
		await EssaiMenuArmes.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --energie » : le 2e lot du 28/12/2026 (étapes 591 à 594).
	if OS.get_cmdline_user_args().has("--energie"):
		await EssaiEnergie.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --livraison » et « --portes a / b » : les huit livraisons du 28/12/2026 (étapes 595 à 600).
	var mots := OS.get_cmdline_user_args()
	if mots.has("--livraison"):
		if mots.has("coups"):
			await EssaiLivraison.seulement_les_coups(photographe)
		else:
			await EssaiLivraison.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	if mots.has("--portes"):
		await EssaiLivraison.les_portes(photographe, mots[mots.find("--portes") + 1])
		PhotosRessenti.ecrire_tout()
		return
	# « --pylones » et « --taniere » : les deux livraisons suivantes (étapes 601 et 602).
	for option: String in ["--pylones", "--taniere"]:
		if mots.has(option):
			if option == "--pylones":
				await EssaiTaniere.les_pylones(photographe)
			else:
				await EssaiTaniere.la_taniere(photographe)
			PhotosRessenti.ecrire_tout()
			return
	# « --reglages --lot-30 combat » ou « feux » : le lot du 30/12/2026 (étapes 612 à 619).
	if mots.has("--lot-30"):
		await EssaiLot30.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --lot-30b regles », « cartes » ou « scenes » : étapes 620 à 630.
	if mots.has("--lot-30b"):
		await EssaiLot30b.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --projete » : le héros poussé et la flaque qui mord (étapes 632 et 633).
	if mots.has("--projete"):
		await EssaiProjete.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --miroirs » : la Galerie des glaces de la Valseuse de givre (étape 644).
	if mots.has("--miroirs"):
		await EssaiMiroirs.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --valseuse » : la ronde de glace de la Valseuse de givre (étape 636).
	if mots.has("--valseuse"):
		await EssaiValseuse.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --personnages soin », « vampire », « parieur » ou « shopper » : étapes 637 à 640.
	if mots.has("--personnages"):
		await EssaiPersonnages.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	# « --reglages --lotus » : le lot du 25/12/2026 (étapes 551 à 555).
	if OS.get_cmdline_user_args().has("--lotus"):
		await EssaiLotus.tout(photographe)
		PhotosRessenti.ecrire_tout()
		return
	photographe.get_window().size = LARGE
	await photographe._images(20)
	await _les_bonds(photographe)
	await _le_harpon(photographe)
	await _la_grace(photographe)
	await _la_toupie(photographe)
	await _la_resurgence(photographe)
	await _resurgence_en_plein_coup(photographe)
	await _le_fouet(photographe)
	photographe.get_window().size = DEBOUT
	await photographe._images(20)
	await _les_niveaux(photographe)
	await _le_maitre_d_armes(photographe)
	PhotosRessenti.ecrire_tout()


# Le Saut en vrille (2 × 24, la 2e frappe projette) et le Coup bondissant : longueur du bond.
static func _les_bonds(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for coup: String in ["saut_en_vrille", "coup_bondissant", "assaut_aerien"]:
		await EssaiNouveautes._place(photographe, "epee")
		var depart := Vector3(-3.4, 0.0, 1.2)
		photographe._placer_le_heros(depart, depart + PROFIL)
		await photographe._images(5)
		var avant := joueur.global_position
		photographe._frapper("epee/" + coup)
		await photographe._images(70)
		print("ESSAI ", coup, " : dans le vide, avance de ",
			snappedf(avant.distance_to(joueur.global_position), 0.01), " m")
	await EssaiNouveautes._place(photographe, "epee")
	var lieu := Vector3(-2.6, 0.0, 1.0)
	photographe._placer_le_heros(lieu, lieu + PROFIL)
	var cible: Ennemi = photographe._poser("squelette", lieu + PROFIL * 3.4, 20.0)
	await photographe._images(40)
	var vie := cible.points_de_vie.actuels
	var place := cible.global_position
	photographe._frapper("epee/saut_en_vrille")
	await PhotosRessenti._suivre(photographe, "vrille", [6, 12, 17, 22, 27, 32, 38, 46, 60])
	await photographe._images(30)
	print("ESSAI vrille : dégâts ", snappedf(vie - cible.points_de_vie.actuels, 0.1),
		" (attendu 48 + chute), projeté de ", snappedf(place.distance_to(cible.global_position), 0.1),
		" m, ", EssaiNouveautes._heros(joueur))


# Un ennemi juste devant, un autre plus loin sur le côté, qui vient d'être projeté : le harpon va
# chercher celui-là. Puis sans projection : celui de devant.
static func _le_harpon(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for projete: bool in [true, false]:
		await EssaiNouveautes._place(photographe, "epee")
		var devant: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, -0.8), 20.0)
		var cote: Ennemi = photographe._poser("squelette", Vector3(3.6, 0.0, -1.2), 20.0)
		await photographe._images(40)
		if projete:
			ProjectionEnnemi.projeter(cote, Vector3.RIGHT, 1.0, joueur, true)
			await photographe._images(12)
		var vies: Array[float] = [devant.points_de_vie.actuels, cote.points_de_vie.actuels]
		var loin := cote.global_position.distance_to(joueur.global_position)
		photographe._frapper("epee/harpon_de_lame")
		await PhotosRessenti._suivre(photographe, "harpon-%s" % projete, [6, 11, 16, 21, 27, 34, 44])
		await photographe._images(20)
		print("ESSAI harpon, ennemi projeté ", projete, " (à ", snappedf(loin, 0.1), " m) : devant ",
			snappedf(vies[0] - devant.points_de_vie.actuels, 0.1), " dégâts, sur le côté ",
			snappedf(vies[1] - cote.points_de_vie.actuels, 0.1), " dégâts, à ",
			snappedf(cote.global_position.distance_to(joueur.global_position), 0.1), " m maintenant")


static func _la_grace(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var cible: Ennemi = photographe._poser("squelette", Vector3(-2.6, 0.0, -2.2), 20.0)
	await photographe._images(40)
	cible.statuts.appliquer(EssaiNouveautes.ETOURDI, joueur, null)
	await photographe._images(20)
	var vie := cible.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "grace", [3, 7, 11, 15, 19, 23, 27, 31, 36, 44, 60])
	print("ESSAI grâce : dégâts ", snappedf(vie - cible.points_de_vie.actuels, 0.1), ", recharge ",
		snappedf(joueur.combat.recharge_speciale, 0.1), " s, ", EssaiNouveautes._heros(joueur))


# La Toupie céleste : 9 m, 1 s sur place (ennemis en l'air), puis le retour ; et contre un boss.
static func _la_toupie(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "jet")
	var joueur: Joueur = photographe.joueur
	var depart := Vector3(-5.6, 0.0, 1.8)
	photographe._placer_le_heros(depart, depart + PROFIL)
	var dedans: Ennemi = photographe._poser("squelette", depart + PROFIL * 9.2, 20.0)
	var bord: Ennemi = photographe._poser("squelette", depart + PROFIL * 8.9 + Vector3(0.4, 0.0, 1.3),
		20.0)
	var loin: Ennemi = photographe._poser("squelette", depart + PROFIL * 11.5, 20.0)
	await photographe._images(40)
	var vies: Array[float] = []
	for ennemi: Ennemi in [dedans, bord, loin]:
		vies.append(ennemi.points_de_vie.actuels)
	photographe._frapper("jet/toupie_celeste")
	await photographe._images(12)
	var toupie: ShurikenToupie = null
	for noeud in photographe.get_tree().get_nodes_in_group(Projectile.GROUPE):
		toupie = noeud as ShurikenToupie if noeud is ShurikenToupie else toupie
	var images := 0
	while is_instance_valid(toupie) and not toupie.tourne and images < 60:
		await photographe._images(1)
		images += 1
	if not is_instance_valid(toupie):
		print("ESSAI toupie : introuvable")
		return
	print("ESSAI toupie : s'arrête à ", snappedf(
		toupie.global_position.distance_to(joueur.global_position), 0.1), " m du héros")
	await PhotosRessenti._suivre(photographe, "toupie", [4, 14, 26, 38, 50])
	var en_l_air: Array[bool] = []
	for ennemi: Ennemi in [dedans, bord, loin]:
		en_l_air.append(ennemi.statuts.actifs.has(EnLAir.TAG))
	images = 50
	while is_instance_valid(toupie) and toupie.tourne:
		await photographe._images(1)
		images += 1
	print("ESSAI toupie : en l'air ", en_l_air, " (attendu oui, oui, non), sur place ",
		snappedf(images / 60.0, 0.01), " s")
	await PhotosRessenti._suivre(photographe, "toupie-retour", [4, 10, 18])
	while is_instance_valid(toupie):
		await photographe._images(1)
		images += 1
	print("ESSAI toupie finie : dégâts ", snappedf(vies[0] - dedans.points_de_vie.actuels, 0.1),
		" / ", snappedf(vies[1] - bord.points_de_vie.actuels, 0.1), " / ",
		snappedf(vies[2] - loin.points_de_vie.actuels, 0.1))


# Les trois niveaux de la source ; dans l'eau, le bouton change en flaque avec des utilisations en
# réserve ; dehors, il pose une autre source.
static func _la_resurgence(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for niveau: String in ["resurgence", "resurgence_2", "resurgence_3"]:
		await EssaiNouveautes._place(photographe, "epee")
		photographe._lancer_le_sort(niveau)
		await PhotosRessenti._suivre(photographe, niveau, [6, 40, 75])
	joueur.lanceur_sort.charges = 2
	joueur.lanceur_sort.recharge_restante = 0.0
	var sources := photographe.get_tree().get_node_count_in_group(Resurgence.GROUPE)
	await _appuyer_sur_le_sort(photographe, 20)
	print("ESSAI Résurgence, bouton dans l'eau avec 2 utilisations : piloté ",
		is_instance_valid(joueur.pilote), ", sources ", sources, " → ",
		photographe.get_tree().get_node_count_in_group(Resurgence.GROUPE), ", utilisations ",
		joueur.lanceur_sort.charges)
	Input.action_release(&"sort")
	await photographe._images(20)
	photographe._placer_le_heros(Vector3(8.4, 0.0, 1.4), Vector3(8.4, 0.0, -2.0))
	await photographe._images(5)
	await _appuyer_sur_le_sort(photographe, 12)
	Input.action_release(&"sort")
	await photographe._images(20)
	print("ESSAI Résurgence, bouton hors de l'eau : piloté ", is_instance_valid(joueur.pilote),
		", sources ", photographe.get_tree().get_node_count_in_group(Resurgence.GROUPE),
		", utilisations ", joueur.lanceur_sort.charges)
	await PhotosRessenti._photo(photographe, "resurgence-deux-sources")


# Le sort au milieu d'un coup : le coup continue.
static func _resurgence_en_plein_coup(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var cible: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, -0.2), 20.0)
	await photographe._images(40)
	joueur.lanceur_sort.equiper(load("res://donnees/sorts/resurgence.tres") as Sort)
	var vie := cible.points_de_vie.actuels
	photographe._frapper("epee/croix")
	await photographe._images(4)
	# (Godot ne voit un appui fait par le code qu'au pas suivant.)
	await _appuyer_sur_le_sort(photographe, 3)
	Input.action_release(&"sort")
	var en_cours := joueur.combat.attaque_en_cours != null
	var sources := photographe.get_tree().get_node_count_in_group(Resurgence.GROUPE)
	await PhotosRessenti._suivre(photographe, "resurgence-plein-coup", [3, 10, 40])
	print("ESSAI Résurgence en plein coup : coup toujours en cours ", en_cours, ", sources ", sources,
		", dégâts du coup ", snappedf(vie - cible.points_de_vie.actuels, 0.1))


static func _le_fouet(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	for niveau: String in ["fouet_de_l_osa", "fouet_de_l_osa_2", "fouet_de_l_osa_3"]:
		joueur.points_de_vie.actuels = 1000.0
		joueur.statuts.actifs.clear()
		photographe._lancer_le_sort(niveau)
		await photographe._images(10)
		var restes: Array[float] = []
		for actif: Statuts.StatutActif in joueur.statuts.actifs.values():
			restes.append(snappedf(actif.temps_restant, 0.1))
		print("ESSAI ", niveau, " : soin ", roundi(joueur.points_de_vie.actuels - 1000.0),
			" PV sur 5000, statuts (secondes) ", restes, ", recharge ",
			snappedf(joueur.lanceur_sort.recharge_restante, 0.1), " s")
	joueur.statuts.actifs.clear()


# Du niveau 9 au niveau 11 d'un seul coup : l'amélioration du sort doit être proposée.
static func _les_niveaux(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var hud := photographe.get_tree().get_first_node_in_group(&"hud") as Hud
	joueur.lanceur_sort.niveau_sort = 1
	joueur.lanceur_sort.equiper(BOULE)
	joueur.experience.niveau = 9
	var experience := joueur.experience
	experience.gagner(experience.necessaire_au_niveau(9) + experience.necessaire_au_niveau(10) + 1.0)
	var tours := 0
	while (hud.choix_en_cours or hud.fete_en_cours or hud.niveaux_en_attente > 0) and tours < 40:
		if not hud.choix_en_cours or hud.temps_avant_choix > 0.0:
			await PhotosRessenti._attendre(photographe, 0.1)
			tours += 1
			continue
		print("ESSAI niveaux : ", hud.titre_niveau.text, " / ", Hud.ModeChoix.keys()[hud.mode_choix],
			", prêt en ", hud.attente_du_choix, " s")
		var carte := hud.cartes.get_child(0) as CarteChoix
		if hud.mode_choix == Hud.ModeChoix.SORT:
			await PhotosRessenti._photo(photographe, "niveau-du-sort")
		carte._choisir()
		await PhotosRessenti._attendre(photographe, 0.1)
	print("ESSAI niveaux : héros niveau ", joueur.experience.niveau, ", sort niveau ",
		joueur.lanceur_sort.niveau_sort, ", niveau 2 noté ",
		NiveauxDeSort.deja_eu(BOULE.niveau_suivant))
	photographe.get_tree().paused = false


# Un VRAI appui long (événements de souris) sur la 1re carte de sort, avant et après avoir eu ses
# niveaux 2 et 3 ; et un appui court, qui choisit le sort sans ouvrir la fenêtre.
static func _le_maitre_d_armes(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var menu := (load("res://interface/menu_armes.tscn") as PackedScene).instantiate()
	joueur.get_parent().add_child(menu)
	menu.call("ouvrir")
	menu.call("montrer_la_case", MenuArmes.Case.SORT)
	await PhotosRessenti._attendre(photographe, 0.6)
	await PhotosRessenti._photo(photographe, "sorts")
	var sort := (menu.get("catalogue_sorts") as CatalogueSorts).sorts[0]
	Progression.donnees.set_value(NiveauxDeSort.SECTION, NiveauxDeSort.CLE, PackedStringArray())
	await _appuyer_sur_une_carte(photographe, menu, 0.7)
	await PhotosRessenti._photo(photographe, "appui-long-inconnu")
	print("ESSAI appui long : fenêtre ", _fiche(menu) != null, ", niveau 2 connu ",
		NiveauxDeSort.deja_eu(sort.niveau_suivant))
	if _fiche(menu) != null:
		_fiche(menu).fermer()
	Progression.donnees.set_value(NiveauxDeSort.SECTION, NiveauxDeSort.CLE, PackedStringArray([
		BOULE.niveau_suivant.resource_path, BOULE.niveau_suivant.niveau_suivant.resource_path]))
	await PhotosRessenti._attendre(photographe, 0.2)
	FicheSort.ouvrir(menu, BOULE, TextesArmes.decrire_sort)
	await PhotosRessenti._attendre(photographe, 0.6)
	await PhotosRessenti._photo(photographe, "appui-long-connu")
	_fiche(menu).fermer()
	await PhotosRessenti._attendre(photographe, 0.2)
	await _appuyer_sur_une_carte(photographe, menu, 0.1)
	print("ESSAI appui court : fenêtre ", _fiche(menu) != null)
	menu.queue_free()
	photographe.get_tree().paused = false


static func _fiche(menu: Node) -> FicheSort:
	for enfant in menu.get_children():
		if enfant is FicheSort and not enfant.is_queued_for_deletion():
			return enfant as FicheSort
	return null


static func _appuyer_sur_une_carte(photographe: Node, menu: Node, duree: float) -> void:
	var carte: CarteChoix = null
	for enfant in (menu.get("liste") as Node).get_children():
		if enfant is CarteChoix and carte == null:
			carte = enfant as CarteChoix
	if carte == null:
		print("ESSAI appui : pas de carte")
		return
	var lieu := carte.get_global_rect().position + Vector2(60.0, 40.0)
	for appuye: bool in [true, false]:
		var clic := InputEventMouseButton.new()
		# (Comme un doigt : un vrai clic de souris ferait quitter le mode tactile.)
		clic.device = InputEvent.DEVICE_ID_EMULATION
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = appuye
		clic.position = lieu
		clic.global_position = lieu
		photographe.get_viewport().push_input(clic, true)
		await PhotosRessenti._attendre(photographe, duree if appuye else 0.3)


static func _appuyer_sur_le_sort(photographe: Node, images: int) -> void:
	Input.action_press(&"sort")
	await photographe._images(images)
