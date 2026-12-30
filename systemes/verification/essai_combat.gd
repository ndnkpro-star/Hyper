# essai_combat.gd
# UN COMBAT SANS FIN (étape 550), pour l'enquête sur l'image coupée des iPhone : lancé par GitHub
# dans un vrai Safari (« -- --essai-combat », outils/essais/essai_safari.js). Le héros se bat
# tout seul, salle après salle : il fonce sur l'ennemi le plus proche, enchaîne des coups tirés
# au hasard, lance ses sorts, prend des cartes, et reçoit de vrais coups (sa vie est remontée).
# Chaque coup est écrit dans le journal (« COMBAT ... ») : si l'image se coupe, on sait ce qui se
# passait juste avant.
# Réglages : --monde N (seulement celui-là), --arme epee|jet|taijutsu, --coups harpon_de_lame,croix
# (seulement ceux-là), --sans sorts,cartes (pour écarter une piste), --graine N, --grace (un Coup
# de grâce toutes les 2 s : un ennemi tombe, le héros saute dessus), --rencontres (entre deux
# combats, la Loterie puis le Frère de sang : les coupures du 25/12/2026 sont arrivées là),
# --duree N (secondes par salle : 6 = on change de monde bien plus souvent).
extends Node

const ScriptPartie := preload("res://niveaux/partie.gd")
const BONUS: CatalogueBonus = preload("res://donnees/bonus/catalogue.tres")
const SORTS: CatalogueSorts = preload("res://donnees/sorts/catalogue.tres")
const ARMES: CatalogueArmes = preload("res://donnees/armes/catalogue.tres")
const ELEMENTS: Array[String] = ["eau", "feu", "foudre", "vent"]
const DEPLACEMENTS: Array[StringName] = [
	&"deplacement_droite", &"deplacement_gauche", &"deplacement_bas", &"deplacement_haut",
]
## Durée (s) d'une salle ; cartes prises au début, puis à chaque salle.
const DUREE_SALLE: float = 32.0
const CARTES_AU_DEBUT: int = 12
## Une rencontre : le temps de lire le dialogue, puis de voir la suite (la roue, les cartes).
const DUREE_DIALOGUE: float = 2.5
const DUREE_RENCONTRE: float = 14.0
## Une salle qui n'arrive pas au bout de ce temps (s, temps réel) : on écrit ce qui la retient.
const ATTENTE_MAX: float = 20.0

var partie: ScriptPartie = null
var hasard := RandomNumberGenerator.new()
var sans: PackedStringArray = PackedStringArray()
var coups_voulus: PackedStringArray = PackedStringArray()
var temps: float = 0.0
var temps_action: float = 0.0
var avant_grace: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hasard.seed = int(_lire("--graine", "7"))
	sans = _lire("--sans", "").split(",", false)
	coups_voulus = _lire("--coups", "").split(",", false)
	_jouer.call_deferred()


func _lire(nom: String, defaut: String) -> String:
	var mots := OS.get_cmdline_user_args()
	var place := mots.find(nom)
	return mots[place + 1] if place >= 0 and place + 1 < mots.size() else defaut


func _jouer() -> void:
	await get_tree().create_timer(1.0).timeout
	Jeu.commencer_partie()
	while partie == null or partie.joueur == null:
		await get_tree().process_frame
		partie = get_tree().get_first_node_in_group(&"partie") as ScriptPartie
	await _attendre_la_salle()
	_noter_les_sortes()
	_choisir_l_arme()
	if not "cartes" in sans:
		_prendre_des_cartes(CARTES_AU_DEBUT)
	var monde := int(_lire("--monde", "-1"))
	var numero := 0
	while true:
		var index := monde if monde >= 0 else (numero / 5) % partie.mondes.size()
		if index != partie.index_monde:
			partie._entrer_dans_monde(index)
			await _attendre_la_salle()
			_noter_les_sortes()
		var types := partie.mondes[index].types_au_choix
		var type: TypeSalle = types[hasard.randi() % types.size()]
		if numero % 5 == 4:
			type = partie.mondes[index].type_boss
		partie._changer_de_salle(type)
		await _attendre_la_salle()
		numero += 1
		await _combattre("monde %d, salle %d (%s)" % [index + 1, numero, type.nom])
		if OS.get_cmdline_user_args().has("--rencontres"):
			await _rencontrer(partie.type_loterie if numero % 2 == 1 else _frere_de_sang())


func _frere_de_sang() -> TypeSalle:
	for type in partie.types_speciaux:
		if type.resource_path.get_file() == "frere_de_sang.tres":
			return type
	return partie.type_loterie


# Une salle où quelqu'un parle : on l'écoute, on dit oui, et on attend la suite.
func _rencontrer(type: TypeSalle) -> void:
	partie._changer_de_salle(type)
	await _attendre_la_salle()
	print("COMBAT rencontre : ", type.nom)
	partie.joueur.points_de_vie.actuels = partie.joueur.points_de_vie.maximum
	for noeud: Node in partie.salle_actuelle.find_children("*", "Node3D", true, false):
		if noeud.has_method(&"_quand_choisi") and noeud.has_method(&"_parler"):
			noeud.call(&"_parler")
			await get_tree().create_timer(DUREE_DIALOGUE).timeout
			var boite := noeud.get(&"dialogue") as BoiteDialogue
			if boite != null:
				boite._choisir(0)
			break
	var reste := DUREE_RENCONTRE
	while reste > 0.0:
		await get_tree().process_frame
		reste -= get_process_delta_time()
		_fermer_les_menus()


# Les sortes de matériaux gardées (étape 556) : chacune coûte environ 8 programmes à la puce.
func _noter_les_sortes() -> void:
	print("SORTES %d" % GardeMateriaux.gardes.size())
	for materiau: Material in GardeMateriaux.gardes.values():
		if materiau is ShaderMaterial:
			print("SORTE ", (materiau as ShaderMaterial).shader.resource_path)
		elif materiau is BaseMaterial3D:
			print("SORTE ", _decrire(materiau as BaseMaterial3D))


# Ce qui change par rapport à un matériau tout neuf.
func _decrire(materiau: BaseMaterial3D) -> String:
	var neuf := StandardMaterial3D.new()
	var mots := PackedStringArray()
	for reglage: String in GardeMateriaux.REGLAGES_DU_SHADER:
		if materiau.get(reglage) != neuf.get(reglage):
			mots.append("%s=%s" % [reglage, materiau.get(reglage)])
	for index in BaseMaterial3D.FEATURE_MAX:
		if materiau.get_feature(index as BaseMaterial3D.Feature):
			mots.append("feature%d" % index)
	for index in BaseMaterial3D.FLAG_MAX:
		var drapeau := index as BaseMaterial3D.Flags
		if materiau.get_flag(drapeau) != neuf.get_flag(drapeau):
			mots.append("flag%d=%s" % [index, materiau.get_flag(drapeau)])
	return " ".join(mots)


func _choisir_l_arme() -> void:
	for arme: Arme in ARMES.armes:
		if arme.identifiant == _lire("--arme", "epee"):
			partie.joueur.combat.equiper_arme(arme)


# Trois coups au hasard (ou ceux demandés), avec un ou deux éléments.
func _changer_de_combo() -> void:
	var combat := partie.joueur.combat
	var choix: Array[Attaque] = []
	for coup in combat.arme_originale.coups:
		var nom := coup.attaque.resource_path.get_file().get_basename()
		if coups_voulus.is_empty() or nom in coups_voulus:
			choix.append(coup.attaque)
	var combo: Array[Attaque] = []
	for _i in 3:
		var attaque := choix[hasard.randi() % choix.size()].copier()
		for _j in hasard.randi_range(0, 2):
			var nom := ELEMENTS[hasard.randi() % ELEMENTS.size()]
			attaque.elements.append(load("res://donnees/elements/%s.tres" % nom) as Element)
		combo.append(attaque)
	combat.arme.combo = combo
	combat.index_combo = 0


func _prendre_des_cartes(nombre: int) -> void:
	var exclus: Array[Bonus] = []
	for _i in nombre:
		var possibles := BONUS.disponibles_pour(exclus, partie.joueur)
		if not possibles.is_empty():
			partie.joueur.appliquer_bonus(possibles[hasard.randi() % possibles.size()])


func _combattre(lieu: String) -> void:
	print("COMBAT ", lieu)
	var joueur := partie.joueur
	if not joueur.combat.attaque_lancee.is_connected(_quand_attaque):
		joueur.combat.attaque_lancee.connect(_quand_attaque)
	var salle := partie.salle_actuelle
	var debut := temps
	var duree := float(_lire("--duree", str(DUREE_SALLE)))
	var avant_combo := 0.0
	var avant_sort := 3.0
	while is_instance_valid(salle) and temps - debut < duree:
		await get_tree().process_frame
		var delta := get_process_delta_time()
		temps += delta
		_fermer_les_menus()
		# (Un peu blessé, pour que les soins servent ; pas trop : une partie perdue arrêterait l'essai.)
		joueur.points_de_vie.actuels = joueur.points_de_vie.maximum * 0.9
		joueur.combat.recharge_speciale = minf(joueur.combat.recharge_speciale, 3.0)
		avant_combo -= delta
		avant_sort -= delta
		if avant_combo <= 0.0:
			avant_combo = 6.0
			_changer_de_combo()
		if avant_sort <= 0.0 and not "sorts" in sans:
			avant_sort = 8.0
			_changer_de_sort()
		_piloter(delta)
		if salle.est_terminee and temps - debut > 4.0:
			break
	_relacher()
	# (Il est peut-être passé par une porte : on attend la salle suivante.)
	await _attendre_la_salle()
	if not "cartes" in sans:
		_prendre_des_cartes(1)


func _changer_de_sort() -> void:
	var sort: Sort = SORTS.sorts[hasard.randi() % SORTS.sorts.size()]
	for _i in hasard.randi_range(0, 2):
		sort = sort.niveau_suivant if sort.niveau_suivant != null else sort
	print("COMBAT %.1f sort %s" % [temps, sort.resource_path.get_file()])
	partie.joueur.lanceur_sort.equiper(sort)
	partie.joueur.lanceur_sort.lancer()


func _quand_attaque(attaque: Attaque) -> void:
	var fichier := attaque.resource_path if not attaque.resource_path.is_empty() \
		else attaque.chemin_original
	var elements := PackedStringArray()
	for element in attaque.elements:
		elements.append(element.resource_path.get_file().get_basename())
	print("COMBAT %.1f %s [%s], %d ennemis, %d nœuds, %d dessins" % [
		temps, fichier.get_file().get_basename(), " ".join(elements),
		get_tree().get_nodes_in_group(&"ennemis").size(),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])


# Un menu ouvert (carte, trésor, fin de partie) : on prend une carte, ou on relance le jeu.
func _fermer_les_menus() -> void:
	var hud := get_tree().get_first_node_in_group(&"hud")
	if hud == null or not (hud.get("ecran_niveau") as Control).visible:
		return
	for carte in (hud.get("cartes") as Node).get_children():
		var une := carte as CarteChoix
		if une != null and not une.disabled and une.choisissable:
			une.pressed.emit()
			return


# Vers l'ennemi le plus proche, en frappant sans arrêt ; parfois une roulade ou la spéciale.
func _piloter(delta: float) -> void:
	var joueur := partie.joueur
	var cible: Node3D = null
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Node3D
		if cible == null or joueur.global_position.distance_squared_to(ennemi.global_position) \
				< joueur.global_position.distance_squared_to(cible.global_position):
			cible = ennemi
	for action in DEPLACEMENTS:
		Input.action_release(action)
	if cible == null:
		return
	# (Un combat sans fin : l'énergie aussi. Sinon il passerait la moitié du temps en léthargie.)
	joueur.endurance.remplir()
	avant_grace -= delta
	if avant_grace <= 0.0 and "--grace" in OS.get_cmdline_user_args():
		avant_grace = 2.0
		joueur.combat.recharge_speciale = 0.0
		ProjectionEnnemi.faire_tomber(cible as Ennemi, Vector3.FORWARD)
		Input.action_press(&"attaque_speciale")
		return
	var vers := cible.global_position - joueur.global_position
	vers.y = 0.0
	if vers.length() > 1.6:
		var sens := vers.normalized()
		for reglage: Array in [[&"deplacement_droite", sens.x], [&"deplacement_gauche", -sens.x],
				[&"deplacement_bas", sens.z], [&"deplacement_haut", -sens.z]]:
			if float(reglage[1]) > 0.1:
				Input.action_press(reglage[0] as StringName, float(reglage[1]))
	temps_action -= delta
	if temps_action > 0.0:
		return
	temps_action = 0.12
	if Input.is_action_pressed(&"attaque"):
		if hasard.randf() < 0.9:
			Input.action_release(&"attaque")
	else:
		Input.action_press(&"attaque")
	for action: StringName in [&"attaque_speciale", &"esquive"]:
		Input.action_release(action)
		if hasard.randf() < 0.05:
			Input.action_press(action)


func _relacher() -> void:
	for action: StringName in DEPLACEMENTS + [&"attaque", &"attaque_speciale", &"esquive"]:
		Input.action_release(action)


func _attendre_la_salle() -> void:
	for _i in 3:
		await get_tree().process_frame
	var debut := Time.get_ticks_msec()
	while partie.changement_en_cours or partie.salle_actuelle == null or CartePostale.en_cours:
		await get_tree().process_frame
		if Time.get_ticks_msec() - debut > ATTENTE_MAX * 1000.0:
			debut = Time.get_ticks_msec()
			_dire_ce_qui_retient()
			_fermer_les_menus()
	for _i in 10:
		await get_tree().process_frame


# La salle n'arrive pas : est-ce le jeu, ou un menu ouvert que personne n'a fermé ?
func _dire_ce_qui_retient() -> void:
	var hud := get_tree().get_first_node_in_group(&"hud")
	var ouverts := PackedStringArray()
	for noeud: Node in hud.find_children("*", "Control", false, false) if hud != null else []:
		if (noeud as Control).visible:
			ouverts.append(noeud.name)
	if hud != null and (hud.get("ecran_fin") as Control).visible:
		# Pas un défaut du jeu : l'essai a gagné ou perdu, puis a voulu continuer quand même.
		print("COMBAT FINI : la partie est terminée (%s)" % (hud.get("titre_fin") as Label).text)
	print("COMBAT RETENU : en pause %s, changement %s, carte postale %s, ralenti %.2f, menus [%s]" % [
		get_tree().paused, partie.changement_en_cours, CartePostale.en_cours, Engine.time_scale,
		" ".join(ouverts)])
