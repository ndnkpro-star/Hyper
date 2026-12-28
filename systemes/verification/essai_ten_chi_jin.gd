# essai_ten_chi_jin.gd
# Les nouveaux coups de l'étape 582, joués pour de vrai pendant la séance
# « -- --photos --reglages --jet » : Meurtre de corbeaux, les trois formes du Ten-Chi-Jin (en l'air,
# à terre, debout, sans ennemi, contre un boss), et le Poing-canon qui se charge.
class_name EssaiTenChiJin
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const DEPART := Vector3(-2.6, 0.0, 1.0)
const CORBEAUX: String = "jet/meurtre_de_corbeaux"
const TEN_CHI_JIN: String = "jet/ten_chi_jin"
const EN_L_AIR: Statut = preload("res://donnees/statuts/en_l_air.tres")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await _un_cas(photographe, "corbeaux", CORBEAUX, "squelette", 5.0, "debout", 5)
	await _un_cas(photographe, "corbeaux-boss", CORBEAUX, "boss_ruines", 5.0, "debout", 0)
	await _un_cas(photographe, "corbeaux-vide", CORBEAUX, "", 0.0, "debout", 0)
	await _un_cas(photographe, "homme", TEN_CHI_JIN, "squelette", 5.0, "debout", 7)
	await _un_cas(photographe, "homme-boss", TEN_CHI_JIN, "boss_ruines", 5.0, "debout", 0)
	await _un_cas(photographe, "homme-vide", TEN_CHI_JIN, "", 0.0, "debout", 0)
	await _un_cas(photographe, "ciel", TEN_CHI_JIN, "squelette", 4.0, "en l'air", 4)
	await _un_cas(photographe, "terre", TEN_CHI_JIN, "squelette", 5.5, "à terre", 2)
	await _un_cas(photographe, "canon", "taijutsu/poing_canon", "squelette", 4.0, "debout", 5)
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await _un_cas(photographe, "debout-corbeaux", CORBEAUX, "squelette", 4.0, "debout", 7)
	await _un_cas(photographe, "debout-terre", TEN_CHI_JIN, "squelette", 4.0, "à terre", 3)
	await _un_cas(photographe, "debout-homme", TEN_CHI_JIN, "squelette", 4.0, "debout", 9)
	await _un_groupe_a_terre(photographe)
	await _un_combo(photographe)


static func _preparer(photographe: Node, coup: String, ennemi: String, distance: float,
		posture: String) -> Ennemi:
	await EssaiNouveautes._place(photographe, "taijutsu" if coup.begins_with("taijutsu") else "jet")
	photographe._placer_le_heros(DEPART, DEPART + PROFIL)
	if ennemi.is_empty():
		await photographe._images(40)
		return null
	var cible: Ennemi = photographe._poser(ennemi, DEPART + PROFIL * distance, 60.0)
	await photographe._images(40)
	if posture == "à terre":
		ProjectionEnnemi.faire_tomber(cible, PROFIL)
		ProjectionEnnemi.tenir_a_terre(cible, 1.0)
		await photographe._images(24)
	elif posture == "en l'air":
		TechniqueEnLAir.soulever(cible, EN_L_AIR, 0.0, 2.0)
		await photographe._images(12)
	return cible


# « pas » : une photo toutes les « pas » images (0 = aucune).
static func _un_cas(photographe: Node, nom: String, coup: String, ennemi: String, distance: float,
		posture: String, pas: int) -> void:
	var cible := await _preparer(photographe, coup, ennemi, distance, posture)
	var joueur: Joueur = photographe.joueur
	var depart := joueur.global_position
	var lieu := cible.global_position if cible != null else Vector3.ZERO
	var pertes := PackedStringArray()
	var noter := func(montant: float, _force: float) -> void: pertes.append("%.0f" % montant)
	if cible != null:
		cible.points_de_vie.degats_subis.connect(noter)
	photographe._frapper(coup)
	var libre := -1
	var haut := 0.0
	var a_terre := 0
	for i in 260:
		await photographe._images(1)
		if libre < 0 and joueur.combat.etat == CombatJoueur.Etat.LIBRE:
			libre = i
		if is_instance_valid(cible):
			haut = maxf(haut, ProjectionEnnemi.hauteur_de(cible))
			a_terre += 1 if ProjectionEnnemi.est_a_terre(cible) else 0
		if pas > 0 and i % pas == 0 and i >= 10 and i < 10 + pas * 24:
			await PhotosRessenti._photo(photographe, "%s-%03d" % [nom, i])
	var bouge := cible.global_position.distance_to(lieu) if is_instance_valid(cible) else 0.0
	print("ESSAI ", nom, " (", posture, ") : dégâts ", " ".join(pertes), " ; durée du coup ",
		"%.2f s" % (libre / 60.0), ", l'ennemi bouge de %.1f m, monte à %.1f m, à terre %.1f s" % [
		bouge, haut, a_terre / 60.0], ", le héros avance de %.1f m ; " % \
		joueur.global_position.distance_to(depart), EssaiNouveautes._heros(joueur), ", tirs restants ",
		photographe.get_tree().get_nodes_in_group(&"pieges").size())


# Le sabre tranche tous ceux qui sont devant lui, jusqu'à 5 m.
static func _un_groupe_a_terre(photographe: Node) -> void:
	var cible := await _preparer(photographe, TEN_CHI_JIN, "squelette", 3.0, "à terre")
	var autres: Array[Ennemi] = [cible]
	for place: Vector3 in [Vector3(1.8, 0.0, 1.0), Vector3(0.0, 0.0, -3.6), Vector3(-3.6, 0.0, 2.0)]:
		autres.append(photographe._poser("squelette", DEPART + place, 60.0) as Ennemi)
	await photographe._images(20)
	ProjectionEnnemi.tenir_a_terre(cible, 1.0)
	var vies: Array[float] = []
	for autre in autres:
		vies.append(autre.points_de_vie.actuels)
	photographe._frapper(TEN_CHI_JIN)
	await photographe._images(90)
	var texte := PackedStringArray()
	for i in autres.size():
		texte.append("%.0f" % (vies[i] - autres[i].points_de_vie.actuels))
	print("ESSAI terre, groupe (devant, à droite, derrière, à gauche) : ", " / ".join(texte))


# Les corbeaux le mettent à terre, puis Ten-Chi-Jin enchaîne : le sabre, le kunai...
static func _un_combo(photographe: Node) -> void:
	var cible := await _preparer(photographe, TEN_CHI_JIN, "squelette", 4.0, "debout")
	var joueur: Joueur = photographe.joueur
	var formes := PackedStringArray()
	var vie := cible.points_de_vie.actuels
	for coup: String in [CORBEAUX, TEN_CHI_JIN, TEN_CHI_JIN, TEN_CHI_JIN]:
		photographe._frapper(coup)
		if joueur.combat.technique is TechniqueTenChiJin:
			formes.append(str(TechniqueTenChiJin.Forme.keys()[
				(joueur.combat.technique as TechniqueTenChiJin).forme]))
		await EssaiLotus._finir(photographe)
		await photographe._images(6)
	await photographe._images(150)
	print("ESSAI corbeaux puis trois Ten-Chi-Jin : formes ", ", ".join(formes), ", ",
		"%.0f dégâts" % (vie - cible.points_de_vie.actuels))
