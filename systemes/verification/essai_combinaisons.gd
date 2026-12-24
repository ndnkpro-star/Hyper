# essai_combinaisons.gd
# La livraison de l'atelier du 24/12/2026 (étapes 537 à 541), jouée pour de vrai pendant la séance
# « -- --photos --reglages --combinaisons » : les scènes des combinaisons élémentaires (et tout ce
# qu'elles doivent rendre), le geste seul, les coups d'épée animés, la bourrasque de l'Onde
# tranchante par élément, la course et le saut du Loup-garou. Photos et lignes « ESSAI ».
class_name EssaiCombinaisons
extends RefCounted

const FICHES: String = "res://donnees/combinaisons/"
const ORBE: PackedScene = preload("res://acteurs/effets/orbe_eau.tscn")
const SORT: Sort = preload("res://donnees/sorts/fouet_de_l_osa.tres")
const REACTION: ReactionElementaire = preload("res://donnees/reactions/tempete_de_fuego.tres")
const LARGE := Vector2i(840, 480)
## Les images (à 60 par seconde) photographiées pendant une scène : le coup tombe à la 77e.
const MOMENTS: Array[int] = [20, 40, 62, 75, 80, 90, 108]
const COUPS: Dictionary = {
	"demi_lune": [4, 10, 16, 24],
	"croix": [6, 12, 18, 26],
	"fend_terre": [10, 20, 27, 40],
	"assaut_aerien": [8, 18, 28, 42],
	"coup_bondissant": [8, 16, 24, 34],
	"harpon_de_lame": [8, 14, 22, 32],
}


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	for nom: String in ["kirin", "plasma", "supersub", "typhon", "tempete_de_fuego", "the_lover",
			"the_loved"]:
		await _une_scene(photographe, nom, MOMENTS)
	await _le_geste_seul(photographe)
	await _pres_du_bord(photographe)
	# (The Loved est resté à côté du héros : la scène doit le cacher.)
	photographe.get_window().size = LARGE
	await photographe._images(20)
	await _une_scene(photographe, "kirin", [62, 78, 90])
	await _une_scene(photographe, "supersub", [62, 78, 90])
	photographe.get_window().size = EssaiReglages.LARGE
	_renvoyer_le_compagnon(photographe)
	await photographe._images(20)
	for coup: String in COUPS:
		await _un_coup(photographe, coup)
	for element: String in ["", "feu", "foudre", "vent", "eau"]:
		await _l_onde(photographe, element)
	await _le_loup(photographe)


# Déclenche la combinaison comme dans une vraie partie.
static func _declencher(photographe: Node, nom: String) -> void:
	var joueur: Joueur = photographe.joueur
	match nom:
		"kirin":
			photographe._donner("kirin")
			var nuage := NuageKirin.de(joueur)
			nuage._commencer_formation()
			nuage.orbes = nuage.reglages.orbes_max
			await photographe._images(50)
			nuage._commencer_la_pluie()
		"plasma":
			photographe._donner("blaster")
			var plasma := EtatPlasma.de(joueur)
			plasma.actif = false
			plasma.temps_avant_reactivation = 0.0
			plasma.gagner_charge(5)
		"supersub":
			photographe._donner("supersub")
			EtatSupersub.de(joueur).actif = false
			for i in 10:
				EtatSupersub.de(joueur).gagner_cumul()
		"typhon":
			photographe._donner("typhon_mystique")
			_lancer_le_typhon(photographe)
		"tempete_de_fuego":
			_lancer_la_tempete(photographe)
		"the_lover":
			photographe._donner("the_lover")
			joueur.lanceur_sort.sort_lance.emit(SORT)
		"the_loved":
			photographe._donner("the_loved")


static func _lancer_le_typhon(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	for i in 5:
		var orbe := ORBE.instantiate() as OrbeEau
		orbe.lanceur = joueur
		photographe.partie.salle_actuelle.add_child(orbe)
		orbe.global_position = joueur.global_position + Vector3(2.0, 0.0, 0.0).rotated(
			Vector3.UP, TAU * i / 5.0)
	joueur.lanceur_sort.sort_lance.emit(SORT)


static func _lancer_la_tempete(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	var cible := photographe.get_tree().get_first_node_in_group(&"ennemis") as Ennemi
	cible.set_meta(REACTION._cle_du_delai(), 0)
	cible.statuts.appliquer(REACTION.statut_requis, joueur, null, 10, 0.0)
	var coup := Coup.new()
	coup.source = joueur
	REACTION.essayer(cible, coup)


static func _une_scene(photographe: Node, nom: String, moments: Array[int]) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._poser("squelette", Vector3(1.8, 0.0, -0.8), 60.0)
	await photographe._images(30)
	var avant := _etat(photographe)
	await _declencher(photographe, nom)
	var images := await _attendre(photographe, true, 420)
	if not photographe.get_tree().paused:
		print("ESSAI scène ", nom, " : PAS DE SCÈNE")
		return
	var debut := images
	await PhotosRessenti._suivre(photographe, "scene-" + nom, moments)
	var reste := await _attendre(photographe, false, 400)
	var protege := snappedf(joueur.protection_restante, 0.01)
	await photographe._images(30)
	print("ESSAI scène ", nom, " : commence ", debut, " images après, dure ",
		snappedf((moments.back() + reste) / 60.0, 0.01), " s, protégé ", protege,
		" s, tout rendu ", _etat(photographe) == avant, " ", _etat(photographe), ", scène finie ",
		not is_instance_valid(CinematiqueCombinaison.active))


# Attend que le jeu soit en pause (ou ne le soit plus) ; renvoie le nombre d'images attendues.
static func _attendre(photographe: Node, pause: bool, au_plus: int) -> int:
	var images := 0
	while photographe.get_tree().paused != pause and images < au_plus:
		await photographe._images(1)
		images += 1
	return images


# Tout ce que la scène doit rendre.
static func _etat(photographe: Node) -> Array:
	var joueur: Joueur = photographe.joueur
	var camera := photographe.get_window().get_camera_3d() as CameraSuiveuse
	var epee := joueur.modele_anime.find_child("1H_Sword", true, false) as Node3D
	return [snappedf(camera.zoom, 0.01), snappedf(camera.penchant, 0.1), camera.point_suivi,
		camera.process_mode, joueur.modele_anime.process_mode,
		snappedf(joueur.modele_anime.rotation.y, 0.01), epee != null and epee.visible,
		joueur.modele_anime.action.begins_with("Combo_"), ObscuriteSalle.est_assombrie(photographe)]


# La 2e tempête et le 2e typhon de la salle : le geste seul, sans pause ; il s'arrête s'il bouge.
static func _le_geste_seul(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._poser("squelette", Vector3(2.4, 0.0, -1.2), 60.0)
	await photographe._images(30)
	_lancer_la_tempete(photographe)
	await _attendre(photographe, true, 60)
	await _attendre(photographe, false, 400)
	await photographe._images(30)
	for bouge: bool in [false, true]:
		_lancer_la_tempete(photographe)
		await photographe._images(12)
		var geste := joueur.modele_anime.action
		var en_pause := photographe.get_tree().paused
		if bouge:
			Input.action_press("deplacement_gauche")
		await PhotosRessenti._suivre(photographe, "geste-seul-%s" % bouge, [6, 24, 40])
		print("ESSAI geste seul, il bouge ", bouge, " : geste « ", geste, " », pause ", en_pause,
			", après 40 images « ", joueur.modele_anime.action, " »")
		Input.action_release("deplacement_gauche")
		await photographe._images(70)


# Tout en bas de la salle (contre le muret), puis derrière un pilier : le voit-on encore ?
static func _pres_du_bord(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var sol := Salle.limites_du_sol(photographe.partie.salle_actuelle.point_depart, 0.0)
	var joueur: Joueur = photographe.joueur
	photographe._poser("squelette", Vector3(1.8, 0.0, -0.8), 60.0)
	joueur.global_position = Vector3(sol.get_center().x, 0.0, sol.end.y - 0.8)
	joueur.reset_physics_interpolation()
	await photographe._images(60)
	await _declencher(photographe, "plasma")
	await _attendre(photographe, true, 60)
	await PhotosRessenti._suivre(photographe, "bord", [70, 84])
	print("ESSAI bord : la caméra penche de ",
		snappedf((photographe.get_window().get_camera_3d() as CameraSuiveuse).penchant, 0.1), "°")
	await _attendre(photographe, false, 400)


# Le compagnon de l'essai s'en va : il cacherait les coups d'épée.
static func _renvoyer_le_compagnon(photographe: Node) -> void:
	var appel := AppelCompagnon.de(photographe.joueur)
	if appel == null:
		return
	if is_instance_valid(appel.compagnon):
		appel.compagnon.queue_free()
	appel.queue_free()


static func _un_coup(photographe: Node, coup: String) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var depart := Vector3(-1.2, 0.0, 0.8)
	photographe._placer_le_heros(depart, depart + EssaiReglages.PROFIL)
	photographe._poser("squelette", depart + EssaiReglages.PROFIL * 2.6, 60.0)
	await photographe._images(40)
	photographe._frapper("epee/" + coup)
	var modele: ModeleAnime = photographe.joueur.modele_anime
	print("ESSAI coup ", coup, " : animation « ", modele.action, " »")
	var moments: Array[int] = []
	moments.assign(COUPS[coup])
	await PhotosRessenti._suivre(photographe, "coup-" + coup, moments)


static func _l_onde(photographe: Node, element: String) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var depart := Vector3(-3.0, 0.0, 0.8)
	photographe._placer_le_heros(depart, depart + EssaiReglages.PROFIL)
	await photographe._images(30)
	# (Le Blaster, pris plus tôt dans l'essai, retire le feu de l'arme : on le lui rend.)
	photographe.joueur.elements_retires_de_l_arme.clear()
	var attaque := (load("res://donnees/armes/epee/onde_tranchante.tres") as Attaque).copier()
	if not element.is_empty():
		attaque.elements.append(load("res://donnees/elements/%s.tres" % element) as Element)
	photographe.joueur.combat._lancer(attaque, false, Arme.Partie.COMBO)
	var moments: Array[int] = [21, 28]
	if element.is_empty():
		moments = [8, 16, 21, 27, 33, 60]
	await PhotosRessenti._suivre(photographe, "onde-" + element, moments)
	await photographe._images(60)


static func _le_loup(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var loup := photographe._poser("loup_garou", Vector3(0.0, 0.0, -4.0), 60.0) as Boss
	await photographe._images(200)
	await _attendre(photographe, false, 400)
	loup.cible = photographe.joueur
	loup.courses_restantes = 0
	photographe._attaquer(loup, loup.attaque_course)
	var vus: Dictionary = {}
	for i in 420:
		await photographe._images(1)
		if not is_instance_valid(loup) or loup.modele_anime == null:
			break
		var nom := loup.modele_anime.lecteur.current_animation
		if not vus.has(nom):
			vus[nom] = i
		if i % 12 == 0 and i < 250:
			await PhotosRessenti._photo(photographe, "loup-%03d" % i)
	print("ESSAI loup : animations vues (nom : image) ", vus)
