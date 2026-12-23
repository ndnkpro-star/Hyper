# essai_banquier.gd
# L'essai du Banquier du temps (étape 502), dans sa vraie salle, pendant la vérification lancée par
# GitHub (verifier_decor.gd). Chaque règle de son combat est jouée, et le résultat écrit dans le
# journal (lignes « VERIF Banquier ») : les coups bloqués qui avancent l'aiguille, la porte brisée
# trop tôt, le contre parfait, la porte brisée dans le rouge, midi, la Grande aiguille (dans l'abri,
# puis dehors), la pluie de pièces, la colère, et sa fin.
# Comme verifier_decor.gd, ce script ne nomme aucune classe du jeu (seulement des chemins).
extends RefCounted

const ATTAQUE: String = "res://systemes/combat/attaque.gd"
const FOUDRE: String = "res://donnees/elements/foudre.tres"
const NOMS_PORTE: Array[String] = ["en main", "plantée", "au sol", "reprise"]
## Arme.Partie : le combo, la chargée, la spéciale (-1 : ni l'un ni l'autre, un sort ou un éclair).
const COMBO: int = 0
const CHARGEE: int = 1
const SPECIALE: int = 2
const ATTENTE_MAX: float = 9.0


static func essayer(arbre: SceneTree, heros: Node3D) -> void:
	var boss := _le_banquier(arbre)
	if boss == null or heros == null:
		printerr("VERIF Banquier : pas de boss ou pas de héros")
		return
	await _attendre(arbre, func() -> bool: return float(boss.get("temps_apparition")) <= 0.0)
	heros.set("invulnerable", true)
	_se_placer(heros, boss, 3.0)
	_calmer(boss)
	await _essayer_la_banque(arbre, boss, heros)
	await _essayer_la_grande_aiguille(arbre, boss, heros)
	await _essayer_la_fin(arbre, boss, heros)


static func _le_banquier(arbre: SceneTree) -> Node3D:
	for ennemi in arbre.get_nodes_in_group(&"ennemis"):
		if ennemi.has_method("est_protege") and ennemi.get("attaque_aiguille") != null:
			return ennemi as Node3D
	return null


# --- Le bouclier-banque -------------------------------------------------------------------

static func _essayer_la_banque(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	var avant := _vie(boss)
	_frapper(boss, heros, 100.0, COMBO)
	_frapper(boss, heros, 900.0, COMBO)
	_frapper(boss, heros, 30.0, -1, true)
	printerr("VERIF Banquier, 3 coups bloqués (100, 900, un éclair) : ", boss.get("heures"),
		" h (4 attendues), PV perdus = ", avant - _vie(boss))
	_frapper(boss, heros, 100.0, CHARGEE)
	await _pause(arbre, 0.1)
	printerr("VERIF Banquier, chargée à 4 h : porte ", _porte(boss), ", PV perdus = ",
		avant - _vie(boss), ", étourdi ", boss.call("temps_etourdi"), " s")
	# Le contre parfait : une chargée pendant qu'il reprend sa porte.
	await _attendre(arbre, func() -> bool: return float(boss.call("temps_etourdi")) <= 0.0)
	boss.set("temps_sans_porte", 0.0)
	await _attendre(arbre, func() -> bool: return _porte(boss) == "reprise")
	await _pause(arbre, 0.25)
	_frapper(boss, heros, 10.0, CHARGEE)
	await _pause(arbre, 0.1)
	printerr("VERIF Banquier, contre parfait : porte ", _porte(boss), ", étourdi ",
		boss.call("temps_etourdi"), " s")
	# Il la reprend pour de bon, puis on la brise dans le rouge.
	(boss.get("statuts") as Object).call("retirer", &"groggy")
	boss.set("temps_sans_porte", 0.0)
	await _attendre(arbre, func() -> bool: return _porte(boss) == "en main")
	_calmer(boss)
	boss.set("heures", 10.0)
	avant = _vie(boss)
	_frapper(boss, heros, 100.0, SPECIALE)
	await _pause(arbre, 0.1)
	printerr("VERIF Banquier, spéciale à 10 h : porte ", _porte(boss), ", PV perdus = ",
		avant - _vie(boss), " (2000 + le coup), étourdi ", boss.call("temps_etourdi"), " s")
	(boss.get("statuts") as Object).call("retirer", &"groggy")
	boss.set("temps_a_terre", 0.0)
	boss.set("temps_sans_porte", 0.0)
	await _attendre(arbre, func() -> bool: return _porte(boss) == "en main")
	_calmer(boss)
	# Midi : l'onde part 1,2 s plus tard, l'aiguille repart de zéro.
	boss.set("heures", 11.5)
	_frapper(boss, heros, 100.0, COMBO)
	var attaque := boss.get("attaque_en_cours") as Resource
	await _pause(arbre, 1.5)
	var ondes := 0
	for effet in arbre.get_nodes_in_group(&"effets_ennemis"):
		ondes += int("rayon_final" in effet)
	printerr("VERIF Banquier, midi : « ", attaque.get("nom") if attaque != null else "rien",
		" », ondes = ", ondes, ", aiguille à ", boss.get("heures"), " h")


# --- La Grande aiguille -------------------------------------------------------------------

static func _essayer_la_grande_aiguille(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	var vie: Object = heros.get("points_de_vie")
	var maximum: float = vie.get("maximum")
	for dans_l_abri: bool in [true, false]:
		await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
		_calmer(boss)
		vie.set("maximum", 1000.0)
		vie.set("actuels", 1000.0)
		boss.call("_commencer", boss.get("attaque_aiguille"))
		await _attendre(arbre, func() -> bool: return _porte(boss) == "plantée")
		await _pause(arbre, 0.2)
		var solide := (boss.get("porte_posee") as Object).get("mur") != null
		_se_placer(heros, boss, 1.9 if dans_l_abri else -5.0)
		var a_l_abri := bool((boss.get("aiguille") as Object).call("est_a_l_abri",
			heros.global_position))
		heros.set("invulnerable", false)
		heros.set("invincible", false)
		await _attendre(arbre, func() -> bool: return _porte(boss) == "reprise")
		heros.set("invulnerable", true)
		printerr("VERIF Banquier, Grande aiguille, ", "dans l'abri" if dans_l_abri else "dehors",
			" : à l'abri = ", a_l_abri, ", porte solide = ", solide, ", le héros perd ",
			1000.0 - float(vie.get("actuels")), " PV")
		await _attendre(arbre, func() -> bool: return _porte(boss) == "en main")
	vie.set("maximum", maximum)
	vie.set("actuels", maximum)


# --- La colère, et la fin -----------------------------------------------------------------

static func _essayer_la_fin(arbre: SceneTree, boss: Node3D, heros: Node3D) -> void:
	await _attendre(arbre, func() -> bool: return int(boss.get("etat")) == 0)
	_calmer(boss)
	boss.call("_s_enerver")
	await _attendre(arbre, func() -> bool: return arbre.paused)
	var fige := arbre.paused
	await _attendre(arbre, func() -> bool: return not arbre.paused)
	var avant: float = boss.get("heures")
	_calmer(boss)
	await _pause(arbre, 1.0)
	printerr("VERIF Banquier, colère : jeu figé = ", fige, ", en 1 s l'aiguille avance de ",
		float(boss.get("heures")) - avant, " h")
	boss.call("_faire_pleuvoir")
	var pieces := 0
	for effet in arbre.get_nodes_in_group(&"effets_ennemis"):
		pieces += int("piece" in effet)
	await _pause(arbre, 0.3)
	# Vaincu : la salle est notée finie d'avance, pour que la visite continue sans récompense.
	var salle := arbre.get_first_node_in_group(&"salle")
	salle.set("est_terminee", true)
	for gain: String in ["or_donne", "essence_donnee"]:
		boss.set(gain, 0)
	boss.set("experience_donnee", 0.0)
	boss.set("dernier_attaquant", heros)
	var vie: Object = boss.get("points_de_vie")
	vie.call("subir_degats", float(vie.get("actuels")) - 900.0)
	await _pause(arbre, 0.3)
	var habit: Object = boss.get("habit")
	printerr("VERIF Banquier : ", pieces, " pièces géantes, fissures = ",
		(habit.get("fissures") as Node3D).visible, " à ", vie.get("actuels"), " PV")
	vie.call("subir_degats", 1000.0)
	await _pause(arbre, 0.2)
	printerr("VERIF Banquier, vaincu : effets restants = ",
		arbre.get_nodes_in_group(&"effets_ennemis").size())
	await _pause(arbre, 1.2)


# --- Outils -------------------------------------------------------------------------------

static func _vie(boss: Node3D) -> float:
	return float((boss.get("points_de_vie") as Object).get("actuels"))


static func _porte(boss: Node3D) -> String:
	return NOMS_PORTE[int(boss.get("porte"))]


# Il n'attaque pas de lui-même pendant l'essai suivant.
static func _calmer(boss: Node3D) -> void:
	boss.set("temps_avant_action", 60.0)


# À « distance » m devant lui (négative : derrière).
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
