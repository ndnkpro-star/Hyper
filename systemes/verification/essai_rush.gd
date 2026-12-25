# essai_rush.gd
# Les deux coups des étapes 563 et 565 (demande du 25/12/2026), joués pour de vrai pendant la séance
# « -- --photos --reglages --rush » :
# - le Shuriken explosif : l'écart entre les deux explosions (0,3 s), et la distance de l'ennemi au
#   héros au départ, au plus loin, puis une fois ramené ; contre un mur, un gros ennemi, un boss,
#   un groupe, personne ;
# - Rush : la priorité à l'ennemi qui vient d'être projeté, les 40 dégâts, la chute à terre ;
# - les animations de l'atelier 3D (étape 567) : où sont ses mains quand chaque projectile part.
class_name EssaiRush
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const COTE := EssaiLotus.COTE
## Le héros est au bout de la salle : il faut de la place pour projeter.
const DEPART := Vector3(-5.4, 0.0, 1.7)
const SHURIKEN: String = "jet/shuriken_explosif"
const RUSH: String = "taijutsu/rush"
const CANON: String = "taijutsu/poing_canon"


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _le_geste(photographe, "jet", SHURIKEN)
	await _le_geste(photographe, "taijutsu", CANON)
	await _le_poing_final(photographe)
	for distance: float in [1.4, 3.0, 5.0, 8.0]:
		await _les_deux_explosions(photographe, "squelette", distance, distance == 5.0)
	await _les_deux_explosions(photographe, "golem_glace", 4.0, false)
	await _les_deux_explosions(photographe, "boss_ruines", 4.5, false)
	await _contre_un_mur(photographe)
	await _un_groupe(photographe)
	await _un_ennemi_qui_marche(photographe)
	await _les_shurikens_dans_le_vide(photographe)
	await _le_rush(photographe, "devant", 5.0)
	await _le_rush(photographe, "colle", 1.2)
	await _la_priorite(photographe)
	await _au_vol(photographe)
	await _en_l_air(photographe)
	await _le_rush_et_le_boss(photographe)
	await _le_rush_dans_le_vide(photographe)
	for rang in range(EssaiCombos.COMBOS.size() - 3, EssaiCombos.COMBOS.size()):
		await EssaiCombos._un_combo(photographe, rang)


static func _en_place(
		photographe: Node, arme: String, ennemi: String, distance: float) -> Ennemi:
	await EssaiNouveautes._place(photographe, arme)
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	if ennemi.is_empty():
		await photographe._images(40)
		return null
	var cible: Ennemi = photographe._poser(ennemi, DEPART + PROFIL * distance, 60.0)
	await photographe._images(40)
	return cible


static func _a(nombre: float) -> float:
	return snappedf(nombre, 0.01)


static func _distance(photographe: Node, ennemi: Ennemi) -> float:
	var ecart: Vector3 = ennemi.global_position - photographe.joueur.global_position
	return Vector2(ecart.x, ecart.z).length()


# --- Les gestes (étape 567) -----------------------------------------------------------------------

# Joue ce coup sans ennemi : à chaque projectile qui part, l'animation jouée, où elle en est, et la
# place de ses deux mains (devant lui, sur sa gauche, en hauteur) à côté de celle du projectile.
static func _le_geste(photographe: Node, arme: String, coup: String) -> void:
	await _en_place(photographe, arme, "", 0.0)
	var joueur: Joueur = photographe.joueur
	var nom := coup.get_file()
	var connus: Array[Node] = []
	var horloge := Horloge.new()
	photographe.add_child(horloge)
	photographe._frapper(coup)
	for i in 56:
		await photographe._images(1)
		for noeud in photographe.get_tree().get_nodes_in_group(Projectile.GROUPE):
			if noeud in connus:
				continue
			connus.append(noeud)
			print("ESSAI geste ", nom, " : un projectile part à ", _a(horloge.temps), " s, ",
				_l_animation(joueur), " ; lui ", _vu_du_heros(joueur, noeud.global_position),
				", main droite ", _la_main(joueur, joueur.modele.os_main_droite),
				", main gauche ", _la_main(joueur, joueur.modele.os_main_gauche),
				", arme en main ", _tient_son_arme(joueur))
		if i % 3 == 0:
			await PhotosRessenti._photo(photographe, "geste-%s-%03d" % [nom, i])
	horloge.queue_free()
	await photographe._images(20)
	print("ESSAI geste ", nom, " fini : arme en main ", _tient_son_arme(joueur), ", ",
		EssaiNouveautes._heros(joueur))


# Le Poing final de la Rafale garde l'ancien geste du Poing-canon.
static func _le_poing_final(photographe: Node) -> void:
	await _en_place(photographe, "taijutsu", "squelette", 1.6)
	var joueur: Joueur = photographe.joueur
	joueur.combat._lancer(
		joueur.combat.arme.attaque_chargee.attaque_finale, false, Arme.Partie.CHARGEE)
	for i in 30:
		await photographe._images(1)
		if i == 10:
			print("ESSAI geste poing final : ", _l_animation(joueur))
		if i % 5 == 0:
			await PhotosRessenti._photo(photographe, "geste-final-%03d" % i)


static func _l_animation(joueur: Joueur) -> String:
	var lecteur := joueur.modele_anime.lecteur
	var longueur := maxf(lecteur.current_animation_length, 0.01)
	return "%s à %.0f %%" % [
		lecteur.current_animation, 100.0 * lecteur.current_animation_position / longueur]


static func _vu_du_heros(joueur: Joueur, point: Vector3) -> String:
	var ecart := point - joueur.global_position
	var devant := joueur.direction_regard()
	return "(devant %.2f, à gauche %.2f, haut %.2f)" % [
		ecart.dot(devant), ecart.dot(Vector3.UP.cross(devant)), ecart.y]


static func _la_main(joueur: Joueur, nom_os: String) -> String:
	for trouve in joueur.modele_anime.find_children("*", "Skeleton3D", true, false):
		var squelette := trouve as Skeleton3D
		var os := squelette.find_bone(nom_os)
		if os >= 0:
			return _vu_du_heros(joueur,
				squelette.global_transform * squelette.get_bone_global_pose(os).origin)
	return "?"


static func _tient_son_arme(joueur: Joueur) -> bool:
	for objet: Node3D in joueur.modele_anime.objets_en_main.values():
		if objet.visible:
			return true
	return false


# Suit un lancer image par image, et écrit ce qui s'est passé.
static func _suivre_le_lancer(photographe: Node, nom: String, cible: Ennemi, photos: bool) -> void:
	var depart := _distance(photographe, cible)
	var vie := cible.points_de_vie.actuels
	var au_plus_loin := depart
	var explosions: Array[String] = []
	var temps: Array[float] = []
	var horloge := Horloge.new()
	photographe.add_child(horloge)
	photographe._frapper(SHURIKEN)
	for i in 150:
		await photographe._images(1)
		if not is_instance_valid(cible):
			break
		var distance := _distance(photographe, cible)
		au_plus_loin = maxf(au_plus_loin, distance)
		if cible.points_de_vie.actuels < vie - 0.01:
			temps.append(horloge.temps)
			explosions.append("à %.2f s (%.1f dégâts, ennemi à %.1f m)" % [
				horloge.temps, vie - cible.points_de_vie.actuels, distance])
			vie = cible.points_de_vie.actuels
		if photos and i % 5 == 0 and i <= 95:
			await PhotosRessenti._photo(photographe, "%s-%03d" % [nom, i])
	horloge.queue_free()
	var ecart := temps[1] - temps[0] if temps.size() >= 2 else -1.0
	print("ESSAI shurikens ", nom, " : ennemi à ", _a(depart), " m ; explosions ", explosions,
		" ; ÉCART ", _a(ecart), " s (attendu 0,3) ; au plus loin ", _a(au_plus_loin),
		" m ; à la fin ", _a(_distance(photographe, cible)) if is_instance_valid(cible) else -1.0,
		" m ; restes ", _restes(photographe))


static func _restes(photographe: Node) -> int:
	return photographe.get_tree().get_nodes_in_group(&"pieges").size()


static func _les_deux_explosions(
		photographe: Node, ennemi: String, distance: float, photos: bool) -> void:
	var cible := await _en_place(photographe, "jet", ennemi, distance)
	await _suivre_le_lancer(photographe, "%s-%.0f" % [ennemi, distance * 10.0], cible, photos)


# Un mur juste derrière l'ennemi : il s'y écrase, et revient quand même.
static func _contre_un_mur(photographe: Node) -> void:
	var cible := await _en_place(photographe, "jet", "squelette", 4.0)
	var mur := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var boite := BoxShape3D.new()
	boite.size = Vector3(0.6, 3.0, 5.0)
	collision.shape = boite
	mur.add_child(collision)
	photographe.joueur.get_parent().add_child(mur)
	mur.global_position = photographe.centre + DEPART + PROFIL * 5.6 + Vector3.UP * 1.5
	mur.rotation.y = atan2(-PROFIL.z, PROFIL.x)
	await photographe._images(4)
	await _suivre_le_lancer(photographe, "mur", cible, true)
	mur.queue_free()


static func _un_groupe(photographe: Node) -> void:
	var cible := await _en_place(photographe, "jet", "squelette", 4.0)
	var autres: Array[Ennemi] = []
	for cote: float in [-1.3, 1.3]:
		autres.append(photographe._poser(
			"squelette", DEPART + PROFIL * 4.6 + COTE * cote, 60.0) as Ennemi)
	await photographe._images(40)
	await _suivre_le_lancer(photographe, "groupe", cible, false)
	for autre in autres:
		print("ESSAI shurikens groupe, un voisin finit à ", _a(_distance(photographe, autre)), " m")


static func _un_ennemi_qui_marche(photographe: Node) -> void:
	var cible := await _en_place(photographe, "jet", "squelette", 6.0)
	cible.vitesse = 3.0
	await photographe._images(10)
	await _suivre_le_lancer(photographe, "marche", cible, false)


static func _les_shurikens_dans_le_vide(photographe: Node) -> void:
	await _en_place(photographe, "jet", "", 0.0)
	photographe._frapper(SHURIKEN)
	await PhotosRessenti._suivre(photographe, "vide", [20, 40, 50, 60, 70])
	await photographe._images(120)
	print("ESSAI shurikens dans le vide : restes ", _restes(photographe), " (attendu 0)")


# --- Rush ---------------------------------------------------------------------------------------

# Joue le coup jusqu'au bout ; écrit quand il touche, et l'état de l'ennemi.
static func _courir(photographe: Node, nom: String, cible: Ennemi, photos: bool) -> void:
	var joueur: Joueur = photographe.joueur
	var vie := cible.points_de_vie.actuels
	var depart := _distance(photographe, cible)
	var touche := -1.0
	var a_terre := 0
	var horloge := Horloge.new()
	photographe.add_child(horloge)
	photographe._frapper(RUSH)
	for i in 130:
		await photographe._images(1)
		if touche < 0.0 and cible.points_de_vie.actuels < vie - 0.01:
			touche = horloge.temps
		if ProjectionEnnemi.est_a_terre(cible):
			a_terre += 1
		if photos and i % 4 == 0 and i <= 80:
			await PhotosRessenti._photo(photographe, "rush-%s-%03d" % [nom, i])
	horloge.queue_free()
	print("ESSAI rush ", nom, " : ennemi à ", _a(depart), " m, touché à ", _a(touche), " s, ",
		_a(vie - cible.points_de_vie.actuels), " dégâts, à terre ", _a(a_terre / 60.0),
		" s, héros à ", _a(_distance(photographe, cible)), " m, ", EssaiNouveautes._heros(joueur))


static func _le_rush(photographe: Node, nom: String, distance: float) -> void:
	var cible := await _en_place(photographe, "taijutsu", "squelette", distance)
	await _courir(photographe, nom, cible, nom == "devant")


# Un ennemi juste devant, un autre qui vient d'être projeté derrière le héros : c'est lui.
static func _la_priorite(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "taijutsu")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 0.6), Vector3(3.0, 0.0, 0.6))
	var devant: Ennemi = photographe._poser("squelette", Vector3(2.4, 0.0, 0.6), 60.0)
	var projete: Ennemi = photographe._poser("squelette", Vector3(-1.6, 0.0, 0.2), 60.0)
	await photographe._images(40)
	ProjectionEnnemi.projeter(projete, Vector3.LEFT, 3.0, photographe.joueur, true)
	await photographe._images(50)
	var vie := devant.points_de_vie.actuels
	await _courir(photographe, "priorite", projete, true)
	print("ESSAI rush priorité : celui de devant a perdu ", _a(vie - devant.points_de_vie.actuels),
		" (attendu 0)")


# L'ennemi vole encore quand le héros part.
static func _au_vol(photographe: Node) -> void:
	var cible := await _en_place(photographe, "taijutsu", "squelette", 1.8)
	ProjectionEnnemi.projeter(cible, PROFIL, 6.0, photographe.joueur, true)
	await photographe._images(5)
	await _courir(photographe, "vol", cible, true)


static func _en_l_air(photographe: Node) -> void:
	var cible := await _en_place(photographe, "taijutsu", "squelette", 4.0)
	TechniqueEnLAir.soulever(cible, EssaiLotus.EN_L_AIR, 0.6, 2.0)
	await photographe._images(8)
	await _courir(photographe, "en-l-air", cible, false)


static func _le_rush_et_le_boss(photographe: Node) -> void:
	var cible := await _en_place(photographe, "taijutsu", "boss_ruines", 5.0)
	await _courir(photographe, "boss", cible, false)


static func _le_rush_dans_le_vide(photographe: Node) -> void:
	await _en_place(photographe, "taijutsu", "", 0.0)
	var joueur: Joueur = photographe.joueur
	var avant := joueur.global_position
	photographe._frapper(RUSH)
	await photographe._images(110)
	print("ESSAI rush dans le vide : avance de ", _a(avant.distance_to(joueur.global_position)),
		" m, ", EssaiNouveautes._heros(joueur))


# Le temps du JEU (il ralentit pendant les micro-pauses, comme les coups).
class Horloge:
	extends Node
	var temps: float = 0.0

	func _physics_process(delta: float) -> void:
		temps += delta
