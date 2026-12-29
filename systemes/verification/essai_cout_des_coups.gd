# essai_cout_des_coups.gd
# L'énergie des coups d'arme et la trace jaune (étapes 604 et 605), jouées pour de vrai pendant la
# séance « -- --photos --reglages --cout-des-coups » :
# - chaque coup de chaque arme : l'énergie qu'il prend et les dégâts qu'il fait vraiment (une
#   spéciale : la moitié de ses dégâts, étape 608) ;
# - pour chaque arme, on frappe SANS S'ARRÊTER jusqu'à la léthargie : en combien de temps, combien
#   de coups, et ce qui reste possible pendant ;
# - des photos de la trace jaune et des boutons du tactile en léthargie.
class_name EssaiCoutDesCoups
extends RefCounted

const ARMES: CatalogueArmes = preload("res://donnees/armes/catalogue.tres")
const EN_L_AIR: Statut = preload("res://donnees/statuts/en_l_air.tres")
const PROFIL := EssaiReglages.PROFIL
const DEPART := EssaiLotus.DEPART
const DIRECTIONS: Array[StringName] = [
	&"deplacement_droite", &"deplacement_gauche", &"deplacement_bas", &"deplacement_haut"]


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await _la_trace(photographe)
	await _les_boutons(photographe)
	# (Aucune photo ensuite : on ne dessine rien, l'essai va beaucoup plus vite.)
	RenderingServer.render_loop_enabled = false
	for arme in ARMES.armes:
		await _sans_s_arreter(photographe, arme, false)
	await _sans_s_arreter(photographe, ARMES.armes[-1], true)
	for arme in ARMES.armes:
		await _chaque_coup(photographe, arme)
	RenderingServer.render_loop_enabled = true


static func _a(nombre: float) -> float:
	return snappedf(nombre, 0.1)


# --- Les photos -------------------------------------------------------------------------------

# Un gros coup (Fend-terre), puis un combo : la part jaune derrière la barre.
static func _la_trace(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._poser("squelette", Vector3(0.0, 0.0, -0.6), 60.0)
	await photographe._images(40)
	joueur.endurance.remplir()
	photographe._frapper("epee/fend_terre")
	var images := 0
	while joueur.endurance.energie >= joueur.endurance.maximum and images < 120:
		await photographe._images(1)
		images += 1
	for i: int in [2, 12, 12, 12, 24]:
		await photographe._images(i)
		images += i
		await PhotosRessenti._photo(photographe, "trace-fend-terre-%03d" % images)
	joueur.endurance.remplir()
	await photographe._images(60)
	for i in 150:
		_frapper_sans_arret(joueur, i, false)
		await photographe._images(1)
		if i % 25 == 24:
			await PhotosRessenti._photo(photographe, "trace-combo-%03d" % i)
	_relacher()
	print("ESSAI trace : après 2,5 s de combo, énergie ", _a(joueur.endurance.energie))
	await photographe._images(60)


# La léthargie provoquée par des coups : la plaque, et les boutons Attaque et Spéciale grisés.
static func _les_boutons(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._poser("squelette", Vector3(0.0, 0.0, -0.6), 60.0)
	Options.definir_option(&"controle_une_main", false)
	await photographe._images(40)
	joueur.endurance.energie = 20.0
	photographe._frapper("epee/fend_terre")
	await photographe._images(45)
	await PhotosRessenti._photo(photographe, "lethargie-boutons")
	Options.definir_option(&"controle_une_main", true)
	await photographe._images(100)
	await PhotosRessenti._photo(photographe, "lethargie-une-main")
	joueur.endurance.remplir()


# --- Frapper sans s'arrêter -------------------------------------------------------------------

static func _sans_s_arreter(photographe: Node, arme: Arme, tenir: bool) -> void:
	await EssaiNouveautes._place(photographe, arme.identifiant)
	var joueur: Joueur = photographe.joueur
	photographe._poser("squelette", Vector3(0.0, 0.0, -0.6), 400.0)
	await photographe._images(40)
	joueur.endurance.remplir()
	var coups: Array[String] = []
	var noter := func(attaque: Attaque) -> void: coups.append(attaque.nom)
	joueur.combat.attaque_lancee.connect(noter)
	var images := 0
	while not joueur.endurance.lethargie and images < 2400:
		_frapper_sans_arret(joueur, images, tenir)
		await photographe._images(1)
		images += 1
	var nombre := coups.size()
	print("ESSAI sans s'arrêter, ", arme.nom, (" (bouton tenu)" if tenir else ""),
		" : léthargie après ", _a(images / 60.0), " s et ", nombre, " coups (",
		", ".join(coups.slice(0, 4)), "...)")
	# En léthargie : ni combo, ni attaque chargée, ni spéciale.
	await photographe._images(40)
	coups.clear()
	joueur.combat.recharge_speciale = 0.0
	joueur.combat.coups_avant_speciale = 0
	var refus := joueur.endurance.refus
	var debut := 40
	for i in 90:
		_frapper_sans_arret(joueur, i, i > 45)
		if i == 20:
			Input.action_press(&"attaque_speciale")
		await photographe._images(1)
	_relacher()
	debut += 90
	while joueur.endurance.lethargie and debut < 1200:
		await photographe._images(1)
		debut += 1
	var pendant := coups.size()
	for i in 20:
		_frapper_sans_arret(joueur, i, false)
		await photographe._images(1)
	_relacher()
	print("ESSAI sans s'arrêter, ", arme.nom, " : en léthargie ", pendant,
		" coup parti (attendu 0), refus ", joueur.endurance.refus - refus, ", elle dure ",
		_a(debut / 60.0), " s, puis il frappe de nouveau ", coups.size() > pendant)
	joueur.combat.attaque_lancee.disconnect(noter)
	await photographe._images(90)


# Il suit l'ennemi et appuie à toute vitesse (« tenir » : le bouton reste appuyé, pour la Rafale).
static func _frapper_sans_arret(joueur: Joueur, image: int, tenir: bool) -> void:
	var cible := EssaiScenes._le_plus_proche(joueur)
	for direction in DIRECTIONS:
		Input.action_release(direction)
	if cible != null:
		var vers := cible.global_position - joueur.global_position
		if vers.length() > 1.5:
			Input.action_press(DIRECTIONS[0 if vers.x > 0.0 else 1], minf(absf(vers.x), 1.0))
			Input.action_press(DIRECTIONS[2 if vers.z > 0.0 else 3], minf(absf(vers.z), 1.0))
	if tenir or image % 6 == 0:
		Input.action_press(&"attaque")
	elif image % 6 == 3:
		Input.action_release(&"attaque")


static func _relacher() -> void:
	for direction in DIRECTIONS:
		Input.action_release(direction)
	Input.action_release(&"attaque")
	Input.action_release(&"attaque_speciale")


# --- Chaque coup ------------------------------------------------------------------------------

static func _chaque_coup(photographe: Node, arme: Arme) -> void:
	for coup in arme.coups:
		await _un_coup(photographe, arme, coup.attaque, null)
	await _un_coup(photographe, arme, arme.attaque_chargee, null)
	for speciale in arme.speciales_possibles():
		await _un_coup(photographe, arme, speciale.attaque, speciale)


# L'ennemi est placé comme ce coup le demande : à terre, en l'air ou projeté.
static func _un_coup(
		photographe: Node, arme: Arme, attaque: Attaque, speciale: SpecialeArme) -> void:
	await EssaiNouveautes._place(photographe, arme.identifiant)
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	var joueur: Joueur = photographe.joueur
	var combat := joueur.combat
	var loin := 4.0 if attaque.effets & Attaque.EFFET_DE_LOIN != 0 else 1.5
	var cible: Ennemi = photographe._poser("squelette", DEPART + PROFIL * loin, 400.0)
	await photographe._images(40)
	if speciale != null:
		combat.arme.equiper_speciale(speciale)
	combat.recharge_speciale = 0.0
	combat.coups_avant_speciale = 0
	if attaque.demande & 4 != 0:
		ProjectionEnnemi.projeter(cible, PROFIL, 3.0, joueur)
		await photographe._images(10)
	elif attaque.demande & 1 != 0:
		ProjectionEnnemi.faire_tomber(cible, PROFIL)
		ProjectionEnnemi.tenir_a_terre(cible, 3.0)
		await photographe._images(30)
	elif attaque.demande & 2 != 0:
		TechniqueEnLAir.soulever(cible, EN_L_AIR, 1.0)
		await photographe._images(8)
	# Une réserve immense, qui ne revient pas : la baisse est exactement le prix du coup.
	var endurance := joueur.endurance
	var retour := endurance.retour_par_seconde
	var plein := endurance.maximum
	endurance.retour_par_seconde = 0.0
	endurance.maximum = 5000.0
	endurance.remplir()
	var vie := cible.points_de_vie.actuels
	if speciale != null:
		combat._lancer_speciale()
	else:
		combat._lancer(attaque, false,
			Arme.Partie.CHARGEE if attaque == arme.attaque_chargee else Arme.Partie.COMBO)
	await photographe._images(6)
	var images := 6
	while combat.etat != CombatJoueur.Etat.LIBRE and images < 400:
		await photographe._images(1)
		images += 1
	await photographe._images(110)
	var sorte := " (SPÉCIALE, moitié prix)" if speciale != null else ""
	print("ESSAI coup, ", arme.nom, ", ", attaque.nom, sorte, " : ",
		_a(endurance.maximum - endurance.energie), " d'énergie, ",
		_a(vie - cible.points_de_vie.actuels) if is_instance_valid(cible) else -1.0,
		" dégâts | ", TextesArmes.decrire(attaque, speciale != null))
	endurance.retour_par_seconde = retour
	endurance.maximum = plein
	endurance.remplir()
