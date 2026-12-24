# essai_nouveautes.gd
# Les règles du lot du 24/12/2026, jouées pour de vrai pendant la séance de photos
# (« -- --photos --nouveautes ») : chaque coup de l'épée, le Coup de grâce, le Foo fighter, la
# flaque de la Résurgence et les nouveaux objets. Les résultats vont dans le journal (lignes
# « ESSAI »), avec des photos de l'écran.
class_name EssaiNouveautes
extends RefCounted

const ETOURDI: Statut = preload("res://donnees/statuts/etourdi.tres")
## Le héros frappe vers la droite de l'écran : vu de profil, on juge mieux ses gestes.
const DE_PROFIL := Vector3(0.94, 0.0, -0.34)
## Chaque coup : la distance (m) de l'ennemi, et les moments des photos (en images du jeu).
const COUPS := {
	"coup_bondissant": [2.2, [4, 9, 13, 17, 21, 27, 36, 50]],
	"croix": [1.7, [4, 8, 11, 14, 18, 22, 28, 36]],
	"demi_lune": [1.7, [4, 9, 13, 17, 21, 27, 36, 50]],
	"harpon_de_lame": [3.6, [5, 10, 14, 18, 23, 29, 36, 46]],
	"fend_terre": [3.0, [6, 12, 18, 24, 29, 34, 42, 56]],
	"assaut_aerien": [3.2, [5, 10, 16, 22, 28, 34, 42, 56]],
}


static func tout(photographe: Node) -> void:
	for coup: String in COUPS:
		await _un_coup(photographe, coup)
	await _le_bouclier(photographe)
	await _le_coup_de_grace(photographe)
	await _le_foo_fighter(photographe)
	await _le_foo_fighter_et_le_boss(photographe)
	await _la_flaque(photographe)
	await _les_objets(photographe)


# Un coup de l'épée sur un squelette, avec un autre à côté.
static func _un_coup(photographe: Node, coup: String) -> void:
	var reglages: Array = COUPS[coup]
	await _place(photographe, "epee")
	var distance: float = reglages[0]
	var depart := Vector3(-0.8, 0.0, 0.6)
	photographe._placer_le_heros(depart, depart + DE_PROFIL)
	var devant: Ennemi = photographe._poser("squelette", depart + DE_PROFIL * distance, 20.0)
	await photographe._images(40)
	var vie := devant.points_de_vie.actuels
	photographe._frapper("epee/" + coup)
	var moments: Array[int] = []
	moments.assign(reglages[1])
	await PhotosRessenti._suivre(photographe, coup, moments)
	print("ESSAI ", coup, " : dégâts ", snappedf(vie - devant.points_de_vie.actuels, 0.1),
		", à terre ", ProjectionEnnemi.est_a_terre(devant), ", distance ",
		snappedf(devant.global_position.distance_to(photographe.joueur.global_position), 0.1),
		", ", _heros(photographe.joueur))


# Le Fend-terre brise la dalle du Porte-dalle ; le X, non.
static func _le_bouclier(photographe: Node) -> void:
	for coup: String in ["croix", "fend_terre"]:
		await _place(photographe, "epee")
		var garde: Ennemi = photographe._poser("porte_dalle", Vector3(0.0, 0.0, -0.4), 20.0)
		await photographe._images(40)
		var avant := int(garde.get("dalle"))
		photographe._frapper("epee/" + coup)
		await photographe._images(50)
		print("ESSAI bouclier, ", coup, " : dalle ", avant, " → ", garde.get("dalle"))


static func _le_coup_de_grace(photographe: Node) -> void:
	await _place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var loin: Ennemi = photographe._poser("squelette", Vector3(-2.4, 0.0, -3.6), 20.0)
	await photographe._images(40)
	joueur.combat._lancer_speciale()
	await photographe._images(20)
	print("ESSAI grâce, personne à terre : recharge ", snappedf(joueur.combat.recharge_speciale, 0.1))
	loin.statuts.appliquer(ETOURDI, joueur, null, 1, 0.0)
	await photographe._images(25)
	await PhotosRessenti._photo(photographe, "etourdi-a-terre")
	var vie := loin.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "grace", [4, 10, 16, 22, 27, 32, 40, 55, 80])
	print("ESSAI grâce : dégâts ", snappedf(vie - loin.points_de_vie.actuels, 0.1), ", recharge ",
		snappedf(joueur.combat.recharge_speciale, 0.1), ", ", _heros(joueur))


static func _le_foo_fighter(photographe: Node) -> void:
	await _place(photographe, "taijutsu")
	var joueur: Joueur = photographe.joueur
	var cible: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, -0.3), 20.0)
	var autres: Array[Ennemi] = []
	for place: Vector3 in [Vector3(-2.6, 0.0, -1.2), Vector3(2.4, 0.0, -1.6), Vector3(0.4, 0.0, -3.4)]:
		autres.append(photographe._poser("squelette", place, 20.0))
	await photographe._images(40)
	var vie := cible.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "foo",
		[8, 16, 24, 32, 44, 60, 80, 98, 114, 124, 136, 150, 160, 168, 174, 180, 186, 194, 206, 226])
	print("ESSAI foo fighter : dégâts ", snappedf(vie - cible.points_de_vie.actuels, 0.1),
		" (attendu ", snappedf(joueur.combat.arme.attaque_chargee.degats * 79.0, 0.1),
		"), cible à terre ", ProjectionEnnemi.est_a_terre(cible), ", recharge ",
		snappedf(joueur.combat.recharge_speciale, 0.1), ", ", _heros(joueur))
	for autre in autres:
		print("ESSAI foo fighter, voisin à ", snappedf(autre.global_position.distance_to(
			cible.global_position), 0.1), " m, à terre ", ProjectionEnnemi.est_a_terre(autre))


# Un boss debout ne se laisse pas prendre ; étourdi, si. Et une cible trop faible.
static func _le_foo_fighter_et_le_boss(photographe: Node) -> void:
	await _place(photographe, "taijutsu")
	var joueur: Joueur = photographe.joueur
	var boss: Ennemi = photographe._poser("boss_ruines", Vector3(0.0, 0.0, -0.6), 1.0)
	await photographe._images(40)
	joueur.combat._lancer_speciale()
	await photographe._images(30)
	print("ESSAI foo fighter, boss debout : recharge ", snappedf(joueur.combat.recharge_speciale, 0.1))
	photographe._placer_le_heros(Vector3(0.0, 0.0, 1.2), Vector3(0.0, 0.0, -0.6))
	boss.statuts.appliquer(ETOURDI, joueur, null, 1, 2.0)
	var vie := boss.points_de_vie.actuels
	joueur.combat._lancer_speciale()
	await PhotosRessenti._suivre(photographe, "foo-boss", [30, 90, 150, 176, 186])
	await photographe._images(30)
	print("ESSAI foo fighter, boss étourdi : dégâts ",
		snappedf(vie - boss.points_de_vie.actuels, 0.1), ", ", _heros(joueur))
	await _place(photographe, "taijutsu")
	photographe._poser("squelette", Vector3(0.0, 0.0, -0.3), 0.05)
	await photographe._images(40)
	joueur.combat._lancer_speciale()
	await photographe._images(110)
	print("ESSAI foo fighter, cible vaincue trop tôt : ", _heros(joueur), ", technique finie ",
		not is_instance_valid(joueur.combat.technique))


static func _la_flaque(photographe: Node) -> void:
	await _place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.actuels = 1000.0
	photographe._lancer_le_sort("resurgence_3")
	var ennemi: Ennemi = photographe._poser("squelette", Vector3(2.4, 0.0, 1.4), 20.0)
	await photographe._images(50)
	joueur.lanceur_sort.charges = 0
	Input.action_press(&"sort")
	await PhotosRessenti._suivre(photographe, "flaque-naissance", [2, 8, 20])
	Input.action_press(&"deplacement_droite")
	await PhotosRessenti._suivre(photographe, "flaque-glisse", [6, 12, 20])
	Input.action_release(&"deplacement_droite")
	var vie := ennemi.points_de_vie.actuels
	joueur.global_position = ennemi.global_position
	await photographe._images(60)
	await PhotosRessenti._photo(photographe, "flaque-dessous")
	await photographe._images(60)
	print("ESSAI flaque : ", snappedf(vie - ennemi.points_de_vie.actuels, 0.1),
		" dégâts en 2 s (attendu 80), PV du héros ", joueur.points_de_vie.actuels, ", orbes ",
		photographe.get_tree().get_node_count_in_group(&"orbes"))
	Input.action_press(&"deplacement_haut")
	await photographe._images(90)
	Input.action_release(&"deplacement_haut")
	var source := photographe.get_tree().get_first_node_in_group(Resurgence.GROUPE) as Node3D
	if source != null:
		print("ESSAI flaque : à ", snappedf(joueur.global_position.distance_to(source.global_position),
			0.1), " m du centre de la source (5 m au plus)")
	joueur.global_position = ennemi.global_position
	Input.action_release(&"sort")
	await PhotosRessenti._suivre(photographe, "flaque-sortie", [3, 10, 25])
	print("ESSAI flaque finie : ", _heros(joueur), ", à ", snappedf(
		joueur.global_position.distance_to(ennemi.global_position), 0.1), " m de l'ennemi")


# --- Les objets -------------------------------------------------------------------------------

static func _les_objets(photographe: Node) -> void:
	await _place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	for nom: String in ["derniere_etincelle", "la_buveuse", "sillage_d_ecume", "essence_de_poursuite"]:
		joueur.appliquer_bonus(load("res://donnees/objets/%s.tres" % nom) as Bonus)
	var victime: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, -1.5), 1.0)
	var voisin: Ennemi = photographe._poser("squelette", Vector3(2.0, 0.0, -1.5), 20.0)
	await photographe._images(40)
	var vie := voisin.points_de_vie.actuels
	var xp := joueur.experience.reserve
	var coup := Coup.new()
	coup.source = joueur
	coup.degats = 9999.0
	coup.par_sort = true
	coup.direction = Vector3.FORWARD
	victime.recevoir_coup(coup)
	await PhotosRessenti._suivre(photographe, "etincelle", [4, 10, 18, 30])
	print("ESSAI Dernière étincelle : ", snappedf(vie - voisin.points_de_vie.actuels, 0.1),
		" dégâts (30 % de ", victime.points_de_vie.maximum if is_instance_valid(victime) else -1.0,
		"), La buveuse + ", roundi(ObjetBuveuse.part_gagnee(joueur) * 100.0), " %, XP en réserve + ",
		snappedf(joueur.experience.reserve - xp, 0.1))
	var orbes := photographe.get_tree().get_node_count_in_group(&"orbes")
	voisin.statuts.appliquer(ETOURDI, joueur, null)
	await photographe._images(5)
	ProjectionEnnemi.projeter(voisin, Vector3.RIGHT, 4.0, joueur)
	await photographe._images(40)
	print("ESSAI Sillage d'écume : + ",
		photographe.get_tree().get_node_count_in_group(&"orbes") - orbes,
		" orbe, Essence de poursuite : ", SpecialeOfferte.nombre(joueur), " spéciale offerte")
	await PhotosRessenti._photo(photographe, "speciale-offerte")
	joueur.objets.clear()


# --- Les outils -------------------------------------------------------------------------------

# Une salle vide, le héros au sud du centre, cette arme en main (spéciales de l'étape 520 et 521).
static func _place(photographe: Node, arme: String) -> void:
	await photographe._preparer_la_salle("tour_guet")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 1.4), Vector3(0.0, 0.0, -2.0))
	var joueur: Joueur = photographe.joueur
	joueur.combat.equiper_arme(load("res://donnees/armes/%s.tres" % arme) as Arme)
	if arme == "taijutsu":
		joueur.combat.arme.equiper_speciale(
			load("res://donnees/armes/taijutsu/prise_de_lutte.tres") as SpecialeArme)


# Tout ce qu'un coup doit rendre au héros en finissant.
static func _heros(joueur: Joueur) -> String:
	return "héros : invulnérable %s, peut tourner %s, collisions %d/%d, piloté %s, visible %s" % [
		joueur.invulnerable, joueur.peut_tourner, joueur.collision_layer, joueur.collision_mask,
		is_instance_valid(joueur.pilote), joueur.modele_anime.is_visible_in_tree()]
