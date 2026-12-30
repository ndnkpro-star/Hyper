# essai_danaides.gd
# Le 3e lot du 24/12/2026 (étapes 546 à 549), joué pour de vrai pendant la séance
# « -- --photos --reglages --danaides [--salle] » : la Traversée, le Saut en vrille, le Harpon,
# le Coup de grâce lancé à tous les moments d'un relèvement, le Foo fighter, la Jarre des
# Danaïdes et la salle « Repos des Danaïdes ». Photos et lignes « ESSAI ».
class_name EssaiDanaides
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const LARGE := Vector2i(840, 480)
const JARRE: Bonus = preload("res://donnees/objets/jarre_des_danaides.tres")
const MOUILLE: Statut = preload("res://donnees/statuts/mouille.tres")
const KIRIN_2: Bonus = preload("res://donnees/bonus/kirin_2.tres")
const BOUTIQUE: CatalogueBonus = preload("res://donnees/bonus/catalogue_boutique.tres")
const REPOS: TypeSalle = preload("res://donnees/salles/repos_danaides.tres")
const DEPART := Vector3(-2.6, 0.0, 1.0)


static func tout(photographe: Node) -> void:
	photographe.get_window().size = LARGE
	await photographe._images(20)
	# « --salle » : seulement le Repos des Danaïdes (bien plus court).
	if "--salle" in OS.get_cmdline_user_args():
		await _la_salle(photographe)
		return
	await _la_traversee(photographe)
	await _la_vrille(photographe)
	await _le_harpon(photographe)
	await _la_grace(photographe)
	await _le_foo_fighter(photographe)
	await _la_jarre(photographe)
	_kirin_2(photographe)
	await _la_salle(photographe)


static func _en_place(photographe: Node, arme: String, ennemi: String, distance: float) -> Ennemi:
	await EssaiNouveautes._place(photographe, arme)
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var cible: Ennemi = photographe._poser(ennemi, DEPART + PROFIL * distance, 60.0)
	await photographe._images(40)
	return cible


# Il roule jusque DEVANT sa cible (du même côté qu'au départ), puis frappe.
static func _la_traversee(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for ennemi: String in ["squelette", "golem_glace"]:
		var cible := await _en_place(photographe, "epee", ennemi, 4.2)
		var vie := cible.points_de_vie.actuels
		var avant := joueur.global_position - cible.global_position
		photographe._frapper("epee/traversee")
		await photographe._images(8)
		var touchable := joueur.peut_etre_touche()
		await PhotosRessenti._suivre(photographe, "traversee-" + ennemi, [2, 6, 10, 14, 18, 24, 32])
		await photographe._images(40)
		var apres := joueur.global_position - cible.global_position
		print("ESSAI traversée, ", ennemi, " : dégâts ",
			snappedf(vie - cible.points_de_vie.actuels, 0.1), " (attendu 19,5), à ",
			snappedf(apres.length(), 0.01), " m, devant lui ", avant.dot(apres) > 0.0,
			", touchable pendant ", touchable, ", ", EssaiNouveautes._heros(joueur))
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	await photographe._images(5)
	var place := joueur.global_position
	photographe._frapper("epee/traversee")
	await photographe._images(60)
	print("ESSAI traversée dans le vide : ",
		snappedf(place.distance_to(joueur.global_position), 0.01), " m, ",
		EssaiNouveautes._heros(joueur))


static func _la_vrille(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var cible := await _en_place(photographe, "epee", "squelette", 3.0)
	var place := cible.global_position
	photographe._frapper("epee/saut_en_vrille")
	var images := 0
	while joueur.combat.etat != CombatJoueur.Etat.LIBRE and images < 200:
		await photographe._images(1)
		images += 1
	await photographe._images(100)
	print("ESSAI vrille : ", snappedf(images / 60.0, 0.01), " s, projeté de ",
		snappedf(place.distance_to(cible.global_position), 0.1), " m (attendu 6 et un peu plus)")
	cible = await _en_place(photographe, "epee", "squelette", 3.0)
	photographe._frapper("epee/saut_en_vrille")
	await PhotosRessenti._suivre(photographe, "vrille", [4, 9, 14, 19, 24, 32])


static func _le_harpon(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for distance: float in [6.6, 7.6]:
		var cible := await _en_place(photographe, "epee", "squelette", distance)
		var vie := cible.points_de_vie.actuels
		photographe._frapper("epee/harpon_de_lame")
		await photographe._images(70)
		print("ESSAI harpon à ", distance, " m : dégâts ",
			snappedf(vie - cible.points_de_vie.actuels, 0.1), ", ramené à ",
			snappedf(joueur.global_position.distance_to(cible.global_position), 0.1), " m")


# Le même coup, lancé à tous les moments : l'ennemi tombe, est à terre, se relève, est debout.
static func _la_grace(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for attente: int in [20, 75, 82, 85, 88, 92, 96, 100, 104, 108, 114, 160]:
		var cible := await _en_place(photographe, "epee", "squelette", 4.0)
		joueur.combat.recharge_speciale = 0.0
		var vie := cible.points_de_vie.actuels
		ProjectionEnnemi.faire_tomber(cible, PROFIL)
		await photographe._images(attente)
		var etat := "à terre %s, juste debout %s" % [
			ProjectionEnnemi.est_a_terre(cible), ProjectionEnnemi.juste_debout(cible)]
		joueur.combat._lancer_speciale()
		var images := 0
		while joueur.combat.etat != CombatJoueur.Etat.LIBRE and images < 240:
			await photographe._images(1)
			images += 1
		print("ESSAI grâce après ", attente, " images (", etat, ") : dégâts ",
			snappedf(vie - cible.points_de_vie.actuels, 0.1), " en ", snappedf(images / 60.0, 0.01),
			" s, recharge ", snappedf(joueur.combat.recharge_speciale, 0.1), " s, ",
			EssaiNouveautes._heros(joueur))
	# En photos : lancé pendant qu'il se relève.
	var debout := await _en_place(photographe, "epee", "squelette", 4.0)
	joueur.combat.recharge_speciale = 0.0
	ProjectionEnnemi.faire_tomber(debout, PROFIL)
	await photographe._images(75)
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "grace", [4, 10, 15, 19, 22, 25, 28, 32, 40])
	# Sa cible disparaît pendant le saut, et il n'y a personne d'autre : la spéciale est rendue.
	debout = await _en_place(photographe, "epee", "squelette", 4.0)
	joueur.combat.recharge_speciale = 0.0
	ProjectionEnnemi.faire_tomber(debout, PROFIL)
	await photographe._images(20)
	joueur.combat._lancer_speciale()
	await photographe._images(8)
	debout.queue_free()
	await photographe._images(80)
	print("ESSAI grâce, cible disparue : recharge ",
		snappedf(joueur.combat.recharge_speciale, 0.1), " (attendu 0), ",
		EssaiNouveautes._heros(joueur))


static func _le_foo_fighter(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var cible := await _en_place(photographe, "taijutsu", "squelette", 2.0)
	joueur.combat.recharge_speciale = 0.0
	var vie := cible.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "foo", [10, 25, 40, 60, 80, 100, 120, 140, 160, 175])
	await photographe._images(60)
	print("ESSAI foo fighter : dégâts ", snappedf(vie - cible.points_de_vie.actuels, 0.1),
		", animation ", joueur.modele_anime.a_l_animation("Taijutsu_Foo_Fighter"), ", ",
		EssaiNouveautes._heros(joueur))


# --- La Jarre des Danaïdes --------------------------------------------------------------------

static func _une_goutte(photographe: Node, cible: Ennemi, i: int) -> ProjectileChercheur:
	var joueur: Joueur = photographe.joueur
	var goutte := MOUILLE.scene_eclatement.instantiate() as ProjectileChercheur
	goutte.attaque = MOUILLE.attaque_eclatement
	goutte.source = joueur
	goutte.groupe_cibles = &"ennemis"
	goutte.delai = 0.05
	goutte.cible = cible
	joueur.get_parent().add_child(goutte)
	goutte.global_position = joueur.global_position \
		+ Vector3(sin(i * 1.3) * 0.7, 1.6, cos(i * 1.3) * 0.7)
	goutte.reset_physics_interpolation()
	return goutte


static func _la_jarre(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.appliquer_bonus(JARRE)
	var cible := await _en_place(photographe, "epee", "squelette", 4.0)
	var chute := 0
	for i in 24:
		_une_goutte(photographe, cible, i)
		await photographe._images(6)
		if i == 20:
			await PhotosRessenti._suivre(photographe, "jarre", [2, 6, 10, 14, 20, 30, 44])
		if chute == 0 and ProjectionEnnemi.est_a_terre(cible):
			chute = i + 1
	await photographe._images(30)
	print("ESSAI jarre : à terre à la goutte ", chute, " (attendu 21), jauge ",
		joueur.get_meta(ObjetChuteGoutte.META_LANCEES, -1), " (attendu 3)")
	# La recharge : 25 gouttes de plus ne font rien tomber ; 20 s plus tard, oui.
	cible = await _en_place(photographe, "epee", "squelette", 4.0)
	chute = 0
	for i in 25:
		_une_goutte(photographe, cible, i)
		await photographe._images(5)
		if chute == 0 and ProjectionEnnemi.est_a_terre(cible):
			chute = i + 1
	print("ESSAI jarre, pendant la recharge : chute à ", chute, " (attendu 0), jauge ",
		joueur.get_meta(ObjetChuteGoutte.META_LANCEES, -1), " (attendu 20)")
	joueur.set_meta(ObjetChuteGoutte.META_PRETE_A, 0)
	# Une grosse goutte dont la cible disparaît : la jarre reste pleine.
	var perdue := _une_goutte(photographe, cible, 0)
	await photographe._images(8)
	var grosse := is_instance_valid(perdue) and perdue.fait_tomber
	cible.queue_free()
	await photographe._images(20)
	print("ESSAI jarre, goutte perdue : grosse ", grosse, ", jauge ",
		joueur.get_meta(ObjetChuteGoutte.META_LANCEES, -1), " (attendu 20)")
	for nom: String in ["boss_ruines", "loup_garou", "veuve_minuit", "gambit"]:
		await _la_jarre_d_un_boss(photographe, nom)


static func _la_jarre_d_un_boss(photographe: Node, nom: String) -> void:
	var boss := await _en_place(photographe, "epee", nom, 5.0)
	await photographe._images(60)
	var chute := 0
	for i in 22:
		_une_goutte(photographe, boss, i)
		await photographe._images(12)
		if chute == 0 and ProjectionEnnemi.etourdi_restant(boss) > 0.0:
			chute = i + 1
			await PhotosRessenti._suivre(photographe, "jarre-" + nom, [4, 20, 50])
	print("ESSAI jarre, ", nom, " : tombe après ", chute, " gouttes lancées, reçues ",
		boss.get_meta(ObjetChuteGoutte.META_RECUES, -1), ", état ",
		Ennemi.Etat.keys()[boss.etat], ", protégé ", ProtectionEnnemi.est_protege(boss))
	boss.queue_free()


# Kirin 2 : Eau 9 ET Foudre 9.
static func _kirin_2(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	print("ESSAI Kirin 2 : « ", KIRIN_2.texte_prerequis(), " », eau ",
		Bonus.niveau_element(joueur, KIRIN_2.element_des_bonus_requis), ", foudre ",
		Bonus.niveau_element(joueur, KIRIN_2.element_aussi_requis), ", proposé ",
		KIRIN_2.prerequis_remplis(joueur))


# --- La salle ---------------------------------------------------------------------------------

# Comme dans une vraie partie : la porte du boss, seule au milieu du mur ; le Shopper est à sa
# gauche (étape 613).
static func _la_porte_du_boss(photographe: Node, joueur: Joueur) -> void:
	var partie: Node = photographe.partie
	partie.retirer_portes()
	partie.types_portes.assign([partie.monde.type_boss])
	partie.boss_tire = partie.monde.type_boss.ennemis[0]
	partie.ouvrir_portes()
	joueur.global_position = Vector3(2.4, 0.0, -2.6)
	joueur.reset_physics_interpolation()
	await photographe._images(50)
	for noeud: Node in partie.salle_actuelle.get_children():
		if noeud.name.begins_with("Shopper"):
			var ecart: Vector3 = (noeud as Node3D).global_position \
				- (partie.portes[0] as Node3D).global_position
			print("ESSAI salle : le Shopper est à ", ecart.snappedf(0.1), " m de la porte du boss")
	await PhotosRessenti._photo(photographe, "salle-porte-du-boss")


static func _la_salle(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 200.0
	joueur.points_de_vie.actuels = 60.0
	joueur.or_possede = 0
	joueur.gagner_or(130)
	photographe.partie.numero_salle = 4
	# (La sauvegarde de cette machine est neuve : sans objet débloqué, le Shopper ne vient pas.)
	for objet: Bonus in BOUTIQUE.bonus.slice(0, 6):
		Progression.donnees.set_value("collection", objet.resource_path, true)
	photographe.partie._changer_de_salle(REPOS)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	photographe.partie.salle_actuelle.en_attente = false
	await photographe._images(60)
	var repos: Node3D = null
	var marchand := false
	for noeud: Node in photographe.partie.salle_actuelle.get_children():
		if noeud.has_method(&"_quand_choisi") and noeud.has_method(&"soin"):
			repos = noeud as Node3D
		marchand = marchand or noeud.name.begins_with("Shopper")
	print("ESSAI salle : bassin ", repos != null, ", Shopper ", marchand, ", portes ",
		photographe.partie.portes.size())
	if repos == null:
		return
	await _la_porte_du_boss(photographe, joueur)
	joueur.global_position = repos.global_position + Vector3(0.9, 0.0, 4.0)
	joueur.rotation.y = 0.0
	joueur.reset_physics_interpolation()
	await photographe._images(50)
	await PhotosRessenti._photo(photographe, "salle-large")
	for achat in 3:
		var prix: int = repos.call(&"prix")
		var vie := joueur.points_de_vie.actuels
		var argent := joueur.or_possede
		repos.call(&"_parler")
		await PhotosRessenti._attendre(photographe, 0.8)
		await PhotosRessenti._photo(photographe, "salle-dialogue-%d" % achat)
		(repos.get(&"dialogue") as BoiteDialogue).call(&"_choisir", 0)
		if achat == 0:
			await PhotosRessenti._suivre(photographe, "salle-soin", [4, 12, 24, 40])
		print("ESSAI salle, achat ", achat + 1, " : prix ", prix, ", PV ", snappedf(vie, 0.1), " → ",
			snappedf(joueur.points_de_vie.actuels, 0.1), ", or ", argent, " → ", joueur.or_possede)
		photographe.get_tree().paused = false
		await photographe._images(10)
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(30)
	await PhotosRessenti._photo(photographe, "salle-debout")
	repos.call(&"_parler")
	await PhotosRessenti._attendre(photographe, 0.8)
	await PhotosRessenti._photo(photographe, "salle-debout-dialogue")
	photographe.get_tree().paused = false
