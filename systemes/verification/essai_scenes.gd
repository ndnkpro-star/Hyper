# essai_scenes.gd
# Pourquoi la scène d'une combinaison ne se voit-elle pas en partie ? (demande du 26/12/2026)
# Ici, le héros se bat POUR DE VRAI pendant que la combinaison se déclenche : il marche, frappe
# sans arrêt, roule, lance sa spéciale (« -- --photos --reglages --scenes »). Pour chaque
# combinaison et chaque arme, une ligne « ESSAI » dit au bout de combien d'images la scène a
# commencé, ou, si elle est abandonnée, ce qui l'a retenue. Puis la même chose quand le dernier
# ennemi vient de mourir.
class_name EssaiScenes
extends RefCounted

const COMBINAISONS: Array[String] = ["kirin", "plasma", "supersub", "typhon", "tempete_de_fuego",
	"the_lover", "the_loved"]
const TOUCHES: Array[StringName] = [
	&"deplacement_droite", &"deplacement_gauche", &"deplacement_bas", &"deplacement_haut",
	&"attaque", &"attaque_speciale", &"esquive",
]
const ESSAIS_PAR_CAS: int = 3


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	# (Aucune photo ici : on ne dessine rien, l'essai va beaucoup plus vite.)
	RenderingServer.render_loop_enabled = false
	for arme: String in ["epee", "taijutsu", "jet"]:
		for nom in COMBINAISONS:
			await _un_cas(photographe, arme, nom, false)
	for nom in COMBINAISONS:
		await _un_cas(photographe, "epee", nom, true)
	RenderingServer.render_loop_enabled = true


# Étape 607 : avec UNE combinaison, la scène à chaque fois ; avec PLUSIEURS, une scène par
# combinaison et par salle, puis plus rien (« -- --photos --reglages --deux-combinaisons »).
static func deux_combinaisons(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	RenderingServer.render_loop_enabled = false
	for suite: Array in [
			[["kirin"], ["kirin", "kirin"]],
			[["kirin", "blaster"], ["kirin", "plasma", "kirin", "plasma"]],
			[["typhon_mystique", "supersub", "tempete_de_fuego"],
				["typhon", "supersub", "tempete_de_fuego", "typhon", "tempete_de_fuego", "supersub"]],
			[["kirin", "the_loved"], ["the_loved", "the_loved", "kirin", "kirin"]]]:
		for salle in 2:
			await _une_suite(photographe, suite[0] as Array, suite[1] as Array)
	RenderingServer.render_loop_enabled = true


static func _une_suite(photographe: Node, cartes: Array, declenchements: Array) -> void:
	var joueur: Joueur = photographe.joueur
	EssaiCombinaisons._renvoyer_le_compagnon(photographe)
	await EssaiNouveautes._place(photographe, "epee")
	joueur.bonus_obtenus.clear()
	for carte: String in cartes:
		joueur.bonus_obtenus.append(load("res://donnees/bonus/%s.tres" % carte) as Bonus)
	photographe._poser("squelette", Vector3(1.8, 0.0, -0.8), 400.0)
	await photographe._images(40)
	var resultats := PackedStringArray()
	for nom: String in declenchements:
		if nom == "the_loved":
			EssaiCombinaisons._renvoyer_le_compagnon(photographe)
			await photographe._images(5)
		var ennemi := _le_plus_proche(joueur)
		if ennemi != null:
			ennemi.global_position = joueur.global_position + Vector3(1.8, 0.0, -2.2)
		await EssaiCombinaisons._declencher(photographe, nom)
		await EssaiCombinaisons._attendre(photographe, true, 240)
		var vue := photographe.get_tree().paused
		await EssaiCombinaisons._attendre(photographe, false, 500)
		await photographe._images(30)
		var texte := "%s %s" % [nom, "SCÈNE" if vue else "rien"]
		var appel := AppelCompagnon.de(joueur)
		if nom == "the_loved" and appel != null and is_instance_valid(appel.compagnon):
			texte += " (visible %s)" % appel.compagnon.is_visible_in_tree()
		if joueur.modele_anime.action.begins_with("Combo_"):
			texte += " (geste en cours)"
		resultats.append(texte)
	print("ESSAI ", CinematiqueCombinaison._combinaisons_du_heros(joueur), " combinaison(s) ",
		cartes, " : ", " | ".join(resultats))


# Trois fois la même combinaison en plein combat.
static func _un_cas(photographe: Node, arme: String, nom: String, dernier: bool) -> void:
	var resultats := PackedStringArray()
	for i in ESSAIS_PAR_CAS:
		await EssaiNouveautes._place(photographe, arme)
		EssaiCombinaisons._renvoyer_le_compagnon(photographe)
		var ennemis: Array[Ennemi] = []
		for place: Vector3 in [Vector3(1.8, 0.0, -0.8), Vector3(-1.6, 0.0, -1.4),
				Vector3(0.4, 0.0, -2.6)]:
			ennemis.append(photographe._poser("squelette", place, 60.0) as Ennemi)
		await _se_battre(photographe, 60 + i * 17)
		_oublier_la_salle(photographe.joueur)
		if not dernier:
			ennemis.clear()
		resultats.append(await _essayer(photographe, nom, ennemis))
		_relacher()
	print("ESSAI scène en combat, ", arme, ", ", nom, (" (dernier ennemi vaincu)" if dernier else ""),
		" : ", " | ".join(resultats))


# (Une fois par salle : chaque essai compte comme une nouvelle salle.)
static func _oublier_la_salle(joueur: Joueur) -> void:
	for meta in joueur.get_meta_list():
		if String(meta).begins_with("scene_"):
			joueur.remove_meta(meta)


static func _essayer(photographe: Node, nom: String, a_vaincre: Array[Ennemi]) -> String:
	var retenues: Dictionary = {}
	EssaiCombinaisons._declencher(photographe, nom)
	for ennemi in a_vaincre:
		if is_instance_valid(ennemi):
			ennemi.points_de_vie.subir_degats(99999.0)
	var vue := false
	for i in 480:
		if photographe.get_tree().paused and is_instance_valid(CinematiqueCombinaison.active):
			await EssaiCombinaisons._attendre(photographe, false, 400)
			return "commence après %d images %s" % [i, retenues]
		var scene := CinematiqueCombinaison.active
		if is_instance_valid(scene):
			vue = true
			var raison := _raison(photographe, scene)
			retenues[raison] = int(retenues.get(raison, 0)) + 1
		elif vue:
			return "ABANDONNÉE après %d images %s" % [i, retenues]
		_appuyer(photographe, i)
		await photographe._images(1)
	return "JAMAIS DEMANDÉE" if not vue else "TOUJOURS EN ATTENTE %s" % retenues


# Ce qui retient la scène en ce moment.
static func _raison(photographe: Node, scene: CinematiqueCombinaison) -> String:
	var joueur: Joueur = photographe.joueur
	if Engine.time_scale < 0.95:
		return "ralenti"
	if scene._autre_chose_se_passe():
		var hud: Hud = photographe.partie.hud
		return "autre chose (réserve %d, choix %s, fête %s, attente %d %d %d)" % [
			joueur.experience.reserve, hud.choix_en_cours, hud.fete_en_cours,
			hud.niveaux_en_attente, hud.generaux_en_attente, hud.cadeaux_en_attente]
	if scene._salle_finie():
		return "salle vide"
	if joueur.roulade.en_cours:
		return "roulade"
	if joueur.projection != null or joueur.statuts.est_immobilise():
		return "projeté"
	if joueur.invulnerable:
		return "intouchable"
	return "prêt" if scene._heros_pret() else "coup en cours"


static func _se_battre(photographe: Node, images: int) -> void:
	for i in images:
		_appuyer(photographe, i)
		await photographe._images(1)


# Un joueur qui n'arrête pas : il va vers l'ennemi, frappe à toute vitesse, roule de temps en temps.
static func _appuyer(photographe: Node, image: int) -> void:
	var joueur: Joueur = photographe.joueur
	var cible := _le_plus_proche(joueur)
	joueur.endurance.remplir()
	for i in 4:
		Input.action_release(TOUCHES[i])
	if cible != null:
		var vers: Vector3 = cible.global_position - joueur.global_position
		if vers.length() > 1.4:
			Input.action_press(TOUCHES[0] if vers.x > 0.0 else TOUCHES[1], minf(absf(vers.x), 1.0))
			Input.action_press(TOUCHES[2] if vers.z > 0.0 else TOUCHES[3], minf(absf(vers.z), 1.0))
	if image % 8 == 0:
		Input.action_press(&"attaque")
	elif image % 8 == 4:
		Input.action_release(&"attaque")
	if image % 90 == 70:
		Input.action_press(&"esquive")
	elif image % 90 == 74:
		Input.action_release(&"esquive")
	if image % 150 == 120:
		Input.action_press(&"attaque_speciale")
	elif image % 150 == 124:
		Input.action_release(&"attaque_speciale")


static func _le_plus_proche(joueur: Joueur) -> Node3D:
	var choisi: Node3D = null
	for noeud in joueur.get_tree().get_nodes_in_group(CombatJoueur.GROUPE_CIBLES):
		var ennemi := noeud as Node3D
		if choisi == null or joueur.global_position.distance_squared_to(ennemi.global_position) \
				< joueur.global_position.distance_squared_to(choisi.global_position):
			choisi = ennemi
	return choisi


static func _relacher() -> void:
	for touche in TOUCHES:
		Input.action_release(touche)
