# essai_veuve.gd
# L'essai de la Veuve de minuit (étape 508), dans sa vraie salle, pendant la vérification lancée par
# GitHub (verifier_decor.gd). Chaque règle de son combat est jouée, et le résultat écrit dans le
# journal (lignes « VERIF Veuve ») : l'aiguille de son dos vise le héros, les coups bloqués
# l'avancent (et changent la patte qui frappe), le cadran saute trop tôt, dans le rouge, en contre
# parfait, minuit, la ronde des heures, la Grande aiguille (à l'abri, puis dehors), la colère, le
# plafond, et sa fin.
# Comme verifier_decor.gd, ce script ne nomme aucune classe du jeu (seulement des chemins).
extends RefCounted

const ATTAQUE: String = "res://systemes/combat/attaque.gd"
const FOUDRE: String = "res://donnees/elements/foudre.tres"
const NOMS_CADRAN: Array[String] = ["fermé", "ouvert", "levé", "se referme"]
## Arme.Partie : le combo, la chargée, la spéciale (-1 : ni l'un ni l'autre, un sort ou un éclair).
const COMBO: int = 0
const CHARGEE: int = 1
const SPECIALE: int = 2
const ATTENTE_MAX: float = 9.0


static func essayer(arbre: SceneTree, heros: Node3D) -> void:
	var boss := _la_veuve(arbre)
	if boss == null or heros == null:
		printerr("VERIF Veuve : pas de boss ou pas de héros")
		return
	var habit: Object = boss.get("habit")
	printerr("VERIF Veuve, entrée : horloge au mur = ", habit.get("au_mur"))
	await _attendre(arbre, func() -> bool: return float(boss.get("temps_apparition")) <= 0.0)
	printerr("VERIF Veuve, entrée finie : horloge au mur = ", habit.get("au_mur"), ", pattes = ",
		_les_pattes(habit))
	heros.set("invulnerable", true)
	_se_placer(heros, boss, 4.0)
	_calmer(boss)
	await _essayer_l_aiguille(arbre, boss, heros)
	await _essayer_le_cadran(arbre, boss, heros)
	await _essayer_la_ronde(arbre, boss, heros)
	await _essayer_la_grande_aiguille(arbre, boss, heros)
	await _essayer_la_colere(arbre, boss, heros)
	await _essayer_la_fin(arbre, boss, heros)


static func _la_veuve(arbre: SceneTree) -> Node3D:
	for ennemi in arbre.get_nodes_in_group(&"ennemis"):
		if ennemi.has_method("patte_de_l_heure"):
			return ennemi as Node3D
	return null


# --- L'aiguille de son dos ----------------------------------------------------------------

# Elle marche vers le héros : l'aiguille doit pointer vers lui. Puis des coups bloqués, pendant
# qu'elle vise : l'heure avance, la patte change, et le coup part à côté.
static func _essayer_l_aiguille(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	for tour in 3:
		heros.global_position = boss.global_position + Vector3(5.0, 0.0, 0.0).rotated(
			Vector3.UP, tour * 2.1)
		await _pause(arbre, 1.3)
		printerr("VERIF Veuve, l'aiguille vise : écart = ", snappedf(rad_to_deg(
			_ecart_de_l_aiguille(boss, heros)), 0.1), " degrés, pieds loin de leur place = ",
			_pieds_loin(boss))
	var avant := _vie(boss)
	boss.call("_commencer", boss.get("attaque_patte"))
	await _pause(arbre, 0.62)
	var patte := int(boss.call("patte_de_l_heure"))
	_frapper(boss, heros, 100.0, COMBO)
	_frapper(boss, heros, 900.0, COMBO)
	_frapper(boss, heros, 30.0, -1, true)
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 2)
	printerr("VERIF Veuve, 3 coups bloqués (100, 900, un éclair) : ", boss.get("heures"),
		" h (4 attendues), PV perdus = ", avant - _vie(boss), ", patte ", patte, " -> ",
		boss.call("patte_de_l_heure"), ", le coup part à ", snappedf(rad_to_deg(
		_ecart_de_l_aiguille(boss, heros)), 1.0), " degrés du héros")
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)


static func _ecart_de_l_aiguille(boss: Node3D, heros: Node3D) -> float:
	var vers := heros.global_position - boss.global_position
	vers.y = 0.0
	return absf((-boss.global_basis.z).signed_angle_to(vers, Vector3.UP))


# Combien de pattes sont à plus de 3 m de leur place (0 attendu : elles suivent le corps).
static func _pieds_loin(boss: Node3D) -> int:
	var pattes: Object = (boss.get("habit") as Object).get("pattes")
	var pieds: PackedVector3Array = pattes.get("pieds")
	var nombre := 0
	for pied in pieds:
		var ecart := pied - boss.global_position
		nombre += int(Vector2(ecart.x, ecart.z).length() > 8.2)
	return nombre


static func _les_pattes(habit: Object) -> String:
	var pattes: Object = habit.get("pattes")
	return "%d, visibles = %s" % [(pattes.get("pieds") as PackedVector3Array).size(),
		pattes.get("visible")]


# --- Le cadran qui la protège -------------------------------------------------------------

static func _essayer_le_cadran(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	_calmer(boss)
	var avant := _vie(boss)
	_frapper(boss, heros, 100.0, CHARGEE)
	await _pause(arbre, 0.1)
	printerr("VERIF Veuve, chargée à 4 h : cadran ", _cadran(boss), ", PV perdus = ",
		avant - _vie(boss), " (le coup × 1,5), étourdie ", boss.call("temps_etourdi"), " s")
	# Le contre parfait : une chargée pendant que le cadran se referme.
	await _attendre(arbre, func() -> bool: return float(boss.call("temps_etourdi")) <= 0.0)
	boss.set("temps_ouvert", 0.0)
	await _attendre(arbre, func() -> bool: return _cadran(boss) == "se referme")
	await _pause(arbre, 0.25)
	_frapper(boss, heros, 10.0, CHARGEE)
	await _pause(arbre, 0.1)
	printerr("VERIF Veuve, contre parfait : cadran ", _cadran(boss), ", étourdie ",
		boss.call("temps_etourdi"), " s")
	await _refermer(arbre, boss)
	# Dans le rouge.
	boss.set("heures", 10.0)
	avant = _vie(boss)
	_frapper(boss, heros, 100.0, SPECIALE)
	await _pause(arbre, 0.1)
	printerr("VERIF Veuve, spéciale à 10 h : cadran ", _cadran(boss), ", PV perdus = ",
		avant - _vie(boss), " (2000 + le coup × 1,5), étourdie ", boss.call("temps_etourdi"),
		" s")
	await _refermer(arbre, boss)
	# Minuit : l'onde part 1,2 s plus tard, l'aiguille repart de zéro.
	boss.set("heures", 11.5)
	_frapper(boss, heros, 100.0, COMBO)
	var attaque := boss.get("attaque_en_cours") as Resource
	await _pause(arbre, 1.5)
	var ondes := 0
	for effet in arbre.get_nodes_in_group(&"effets_ennemis"):
		ondes += int("rayon_final" in effet)
	printerr("VERIF Veuve, minuit : « ", attaque.get("nom") if attaque != null else "rien",
		" », ondes = ", ondes, ", aiguille à ", boss.get("heures"), " h")


# Elle se relève tout de suite, et son cadran se referme pour de bon.
static func _refermer(arbre: SceneTree, boss: Node3D) -> void:
	(boss.get("statuts") as Object).call("retirer", &"groggy")
	boss.set("temps_a_terre", 0.0)
	boss.set("temps_ouvert", 0.0)
	await _attendre(arbre, func() -> bool: return _cadran(boss) == "fermé")
	_calmer(boss)


# --- La ronde des heures, et la Grande aiguille -------------------------------------------

static func _essayer_la_ronde(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
	_calmer(boss)
	_se_placer(heros, boss, 4.7)
	boss.call("_commencer", boss.get("attaque_ronde"))
	await _pause(arbre, 0.2)
	var cercles: Array = boss.get("cercles")
	var nombre := cercles.size()
	var vie: Object = heros.get("points_de_vie")
	var maximum: float = vie.get("maximum")
	vie.set("maximum", 1000.0)
	vie.set("actuels", 1000.0)
	heros.set("invulnerable", false)
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
	heros.set("invulnerable", true)
	printerr("VERIF Veuve, ronde des heures : ", nombre, " cercles, le héros immobile perd ",
		1000.0 - float(vie.get("actuels")), " PV (un seul coup), aiguille vue à ",
		snappedf(float(boss.get("aiguille_vue")), 0.1), " h")
	vie.set("maximum", maximum)
	vie.set("actuels", maximum)


static func _essayer_la_grande_aiguille(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	var vie: Object = heros.get("points_de_vie")
	var maximum: float = vie.get("maximum")
	for a_l_abri: bool in [true, false]:
		await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
		_calmer(boss)
		vie.set("maximum", 1000.0)
		vie.set("actuels", 1000.0)
		boss.call("_commencer", boss.get("attaque_aiguille"))
		await _attendre(arbre, func() -> bool: return _cadran(boss) == "levé")
		await _pause(arbre, 0.2)
		var aiguille := boss.get("aiguille") as Node3D
		var dos := -aiguille.global_basis.z.normalized()
		heros.global_position = boss.global_position + dos * (3.6 if a_l_abri else -5.0)
		var protege := bool(aiguille.call("est_a_l_abri", heros.global_position))
		heros.set("invulnerable", false)
		heros.set("invincible", false)
		await _attendre(arbre, func() -> bool: return _aiguille_finie(boss))
		heros.set("invulnerable", true)
		printerr("VERIF Veuve, Grande aiguille, ", "sous le cadran" if a_l_abri else "dehors",
			" : à l'abri = ", protege, ", le héros perd ", 1000.0 - float(vie.get("actuels")),
			" PV")
		await _attendre(arbre, func() -> bool: return _cadran(boss) == "fermé")
	vie.set("maximum", maximum)
	vie.set("actuels", maximum)


# --- La colère, le plafond, la fin --------------------------------------------------------

static func _essayer_la_colere(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
	_calmer(boss)
	boss.call("_s_enerver")
	await _attendre(arbre, func() -> bool: return arbre.paused)
	var fige := arbre.paused
	await _attendre(arbre, func() -> bool: return not arbre.paused)
	var avant: float = boss.get("heures")
	_calmer(boss)
	await _pause(arbre, 1.0)
	printerr("VERIF Veuve, colère : jeu figé = ", fige, ", en 1 s l'aiguille avance de ",
		snappedf(float(boss.get("heures")) - avant, 0.01), " h")
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
	_calmer(boss)
	boss.set("heures", 0.0)
	heros.global_position = boss.global_position + Vector3(0.0, 0.0, 6.0)
	boss.call("_commencer", boss.get("attaque_plafond"))
	await _attendre(arbre, func() -> bool: return bool(boss.call("est_au_plafond")))
	await _pause(arbre, 1.2)
	var touchable := bool(boss.call("peut_etre_touche"))
	var hauteur: float = boss.get("hauteur")
	await _attendre(arbre, func() -> bool: return not bool(boss.call("est_au_plafond")))
	printerr("VERIF Veuve, plafond : hauteur ", snappedf(hauteur, 0.1), " m, touchable = ",
		touchable, ", retombée à ", snappedf(boss.global_position.distance_to(
		heros.global_position), 0.1), " m du héros, dessous = ",
		(boss.get("dessous") as Array).size())
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)


static func _essayer_la_fin(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	_calmer(boss)
	_se_placer(heros, boss, 5.0)
	# Vaincue : la salle est notée finie d'avance, pour que la visite continue sans récompense.
	var salle := arbre.get_first_node_in_group(&"salle")
	salle.set("est_terminee", true)
	for gain: String in ["or_donne", "essence_donnee"]:
		boss.set(gain, 0)
	boss.set("experience_donnee", 0.0)
	boss.set("dernier_attaquant", heros)
	var vie: Object = boss.get("points_de_vie")
	vie.call("subir_degats", float(vie.get("actuels")) - 900.0)
	await _pause(arbre, 0.3)
	printerr("VERIF Veuve : vapeur = ", boss.get("fume"), " à ", vie.get("actuels"), " PV")
	vie.call("subir_degats", 1000.0)
	await _pause(arbre, 2.4)
	printerr("VERIF Veuve, vaincue : disparue = ", not is_instance_valid(boss),
		", effets restants = ", arbre.get_nodes_in_group(&"effets_ennemis").size())


# --- Outils -------------------------------------------------------------------------------

static func _vie(boss: Node3D) -> float:
	return float((boss.get("points_de_vie") as Object).get("actuels"))


static func _aiguille_finie(boss: Node3D) -> bool:
	return _cadran(boss) != "levé" or int(boss.get("etat")) == 0


static func _cadran(boss: Node3D) -> String:
	return NOMS_CADRAN[int(boss.get("couvercle"))]


# Elle n'attaque pas d'elle-même pendant l'essai suivant.
static func _calmer(boss: Node3D) -> void:
	boss.set("temps_avant_action", 60.0)


# À « distance » m d'elle, sur la ligne de son aiguille.
static func _se_placer(heros: Node3D, boss: Node3D, distance: float) -> void:
	heros.global_position = boss.global_position - boss.global_basis.z.normalized() * distance


static func _frapper(
	boss: Node3D, heros: Node3D, degats: float, partie: int, eclair: bool = false
) -> void:
	var attaque := (load(ATTAQUE) as GDScript).new() as Resource
	attaque.set("degats", degats)
	attaque.set("recul", 0.0)
	var vers := boss.global_position - heros.global_position
	var coup := attaque.call("creer_coup", heros, vers.normalized()) as Object
	coup.set("partie", partie)
	if eclair:
		(coup.get("elements") as Array).append(load(FOUDRE))
	boss.call("recevoir_coup", coup)


static func _pause(arbre: SceneTree, duree: float) -> void:
	await arbre.create_timer(duree, true, false, true).timeout


# Attend que la condition soit vraie (ATTENTE_MAX secondes au plus).
static func _attendre(arbre: SceneTree, condition: Callable) -> void:
	var debut := Time.get_ticks_msec()
	while not bool(condition.call()) and Time.get_ticks_msec() - debut < ATTENTE_MAX * 1000.0:
		await arbre.physics_frame
