# essai_rugit.gd
# La Charge du tigre avec la livraison de l'atelier 3D (étape 574), jouée pour de vrai pendant la
# séance « -- --photos --reglages --rugit » :
# - le geste « Taijutsu_Charge_Tigre » : où il en est quand les poings touchent (45 % attendus) ;
# - le tigre bleu qui rugit : il naît à cet instant, au bon endroit, tourné vers le coup, ne suit
#   pas le héros et disparaît tout seul ; vers les quatre côtés de l'écran du téléphone, contre un
#   boss, dans le vide, et deux fois plus grand pendant la Surcharge ;
# - quatre autres tenues du héros.
class_name EssaiRugit
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const TIGRE: String = "taijutsu/charge_tigre"
const EFFET: String = "TigreRugit*"
const COTES := {
	"haut": Vector3(0.0, 0.0, -1.0), "bas": Vector3(0.0, 0.0, 1.0),
	"gauche": Vector3(-1.0, 0.0, 0.0), "droite": Vector3(1.0, 0.0, 0.0),
}
const TENUES: Array[String] = ["boxeur", "zango", "heros_illusionniste", "ninja"]
const SURCHARGE: Statut = preload("res://donnees/statuts/surcharge.tres")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _de_pres(photographe)
	await _un_cas(photographe, "boss", "boss_ruines", PROFIL, 4.0, false)
	await _un_cas(photographe, "vide", "", PROFIL, 0.0, false)
	await _un_cas(photographe, "surcharge", "squelette", PROFIL, 4.5, true)
	for tenue in TENUES:
		Options.definir_tenue("res://donnees/tenues/%s.tres" % tenue)
		await photographe._images(10)
		await _un_cas(photographe, tenue, "squelette", PROFIL, 4.5, false)
	Options.definir_tenue("")
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	for cote: String in COTES:
		await _un_cas(photographe, cote, "squelette", COTES[cote], 4.0, false)


# Le héros au centre, moins la moitié du chemin ; l'ennemi à « distance » dans cette direction.
static func _en_place(
		photographe: Node, ennemi: String, sens: Vector3, distance: float) -> Ennemi:
	await EssaiNouveautes._place(photographe, "taijutsu")
	var depart := -sens * 2.2
	photographe._placer_le_heros(depart, depart + sens)
	if ennemi.is_empty():
		await photographe._images(40)
		return null
	var cible: Ennemi = photographe._poser(ennemi, depart + sens * distance, 60.0)
	await photographe._images(40)
	return cible


static func _le_tigre(photographe: Node) -> EffetAtelier:
	return photographe.get_tree().root.find_child(EFFET, true, false) as EffetAtelier


# De profil, image par image : la glissade, les deux poings, le tigre.
static func _de_pres(photographe: Node) -> void:
	await _en_place(photographe, "squelette", PROFIL, 5.0)
	photographe._frapper(TIGRE)
	for i in 84:
		await photographe._images(1)
		if i % 3 == 0 and i >= 12:
			await PhotosRessenti._photo(photographe, "pres-%03d" % i)


static func _un_cas(
		photographe: Node, nom: String, ennemi: String, sens: Vector3, distance: float,
		surcharge: bool) -> void:
	var cible := await _en_place(photographe, ennemi, sens, distance)
	var joueur: Joueur = photographe.joueur
	if surcharge:
		joueur.statuts.appliquer(SURCHARGE, joueur, null)
	var vie := cible.points_de_vie.actuels if cible != null else 0.0
	photographe._frapper(TIGRE)
	var tigre: EffetAtelier = null
	for i in 160:
		await photographe._images(1)
		tigre = _le_tigre(photographe)
		if tigre != null:
			break
	if tigre == null:
		print("ESSAI rugit ", nom, " : PAS DE TIGRE")
		return
	var lieu := tigre.global_position
	print("ESSAI rugit ", nom, " : ", EssaiRush._l_animation(joueur), " (attendu 45), ",
		"tigre à ", EssaiRush._a(lieu.distance_to(joueur.global_position)), " m du héros, tourné à ",
		EssaiRush._a(rad_to_deg(tigre.global_basis.z.angle_to(sens))), "° du coup, échelle ",
		EssaiRush._a(tigre.modele.scale.x), ", joue ", tigre.modele.lecteur.current_animation,
		", ennemi touché ", cible != null and cible.points_de_vie.actuels < vie - 0.01,
		", main droite ", EssaiRush._la_main(joueur, joueur.modele.os_main_droite),
		", main gauche ", EssaiRush._la_main(joueur, joueur.modele.os_main_gauche))
	await PhotosRessenti._photo(photographe, "rugit-%s-00" % nom)
	var images := 0
	var ecart := 0.0
	var au_plus := 1
	while is_instance_valid(tigre) and images < 120:
		await photographe._images(1)
		images += 1
		if is_instance_valid(tigre):
			ecart = maxf(ecart, tigre.global_position.distance_to(lieu))
		au_plus = maxi(au_plus, photographe.get_tree().root.find_children(EFFET, "", true, false)
			.size())
		if images in [5, 12, 24, 34]:
			await PhotosRessenti._photo(photographe, "rugit-%s-%02d" % [nom, images])
	await photographe._images(40)
	print("ESSAI rugit ", nom, " fini : le tigre a duré ", EssaiRush._a(images / 60.0),
		" s, bougé de ", EssaiRush._a(ecart), " m, au plus ", au_plus, " à la fois ; ",
		EssaiNouveautes._heros(joueur))
	joueur.statuts.vider()
