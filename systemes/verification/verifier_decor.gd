# verifier_decor.gd
# Une vérification lancée par GitHub à chaque construction de la version web (jamais
# pendant une vraie partie). Le jeu, lancé sans écran avec « -- --verifier-decor » à la fin
# de la commande, ajoute ce nœud (voir jeu.gd), qui :
# 1. regarde le hub (le décor de sa clairière) ;
# 2. commence une vraie partie et regarde la première salle du monde 1 ;
# 3. construit le décor de chaque plan de salle aux couleurs de chaque monde ;
# 4. traverse les 4 mondes salle après salle en notant la mémoire (lignes « VERIF mémoire ») ;
# et écrit tout dans le journal (lignes « VERIF »). Lancée deux fois : avec l'éditeur
# (les scripts tels quels), puis avec la version « publiée » de Godot sur le jeu exporté
# (comme le navigateur). Sert à trouver une erreur qu'on ne verrait sinon qu'en jouant.
# Coupée en deux moitiés qui tournent en même temps sur deux machines (étape 635) : « --moitie 1 »
# (les boss, les colères, les compagnons, le décor, puis les 3 premiers mondes) et « --moitie 2 »
# (les autres mondes et la fin de la partie). Sans ce mot, tout est fait à la suite.
# Ce script ne nomme aucune classe du jeu (seulement des chemins, avec load()).
extends Node

const MONDES: Array[String] = [
	"res://donnees/mondes/ruines.tres",
	"res://donnees/mondes/crypte.tres",
	"res://donnees/mondes/glacier.tres",
	"res://donnees/mondes/volcan.tres",
]
const DOSSIER_PLANS: String = "res://niveaux/salles/"
## Au bout de tant de secondes, on quitte quoi qu'il arrive (même après une erreur).
const DUREE_MAX: float = 310.0
## Chaque boss essayé dans la salle (étape 251) : temps (s) de chaque moment (calme, attaques
## prêtes, énervé).
const DUREE_MOMENT_BOSS: float = 1.6
# La cinématique de colère (étape 442) dure 3,6 s ; on regarde 1,6 s après son début, puis à 4,3 s.
const DUREE_COLERE: float = 2.7
const BOSS_EN_COLERE: Array[String] = [
	"res://acteurs/ennemis/boss_ruines.tscn",
	"res://acteurs/ennemis/vampire.tscn",
]
## La traversée (étape 257) : salles visitées dans chaque monde (la dernière = celle du boss),
## temps passé dans chacune (s), groupes dont on compte les nœuds, nombre de classes écrites.
const SALLES_PAR_MONDE: int = 4
## La 1re moitié de la vérification traverse les mondes jusqu'à celui-ci, la 2e les autres.
const MONDES_PREMIERE_MOITIE: int = 3
const DUREE_PAR_SALLE: float = 3.0
## La fin de la partie (étape 475) : le temps (s) de l'entrée en scène du dernier boss, puis le
## temps laissé à l'écran de fin pour s'afficher.
const DUREE_ENTREE_BOSS: float = 5.0
const DUREE_FIN: float = 3.0
## Les projecteurs du Cirque (étape 476) : nombre de tirages au sort essayés d'un coup (chacun doit
## sortir aussi souvent), et le temps (s) laissé au Marché noir pour finir son action et s'énerver.
const TIRAGES: int = 1200
const ATTENTE_COLERE: float = 25.0
const BUDDY: String = "res://donnees/bonus/buddy.tres"
## La foule : nombre de paires d'Acrobates en plus, et la durée (s) de l'essai.
const ACROBATE: String = "res://acteurs/ennemis/acrobate.tscn"
const FOULE: int = 8
const DUREE_FOULE: float = 5.0
## Des ennemis posés exactement au même point : leur nombre, et la durée (en pas de physique).
const SUPERPOSES: int = 4
const PAS_SUPERPOSES: int = 180
const GROUPES_SUIVIS: Array[StringName] = [
	&"ennemis", &"effets_ennemis", &"projectiles", &"pieges", &"orbes", &"invocations",
]
const CLASSES_ECRITES: int = 10
## Les compagnons de l'élément Ébullition (étapes 424-425) : script, carte, et temps (s) de chaque
## moment de leur essai (posé, touché, tombé).
const COMPAGNONS: Array[Array] = [
	["res://acteurs/allies/the_lover.gd", "res://donnees/bonus/the_lover.tres"],
	["res://acteurs/allies/the_loved.gd", "res://donnees/bonus/the_loved.tres"],
]
const DUREE_MOMENT_COMPAGNON: float = 1.2
## Les constructeurs de décor, et les étapes de leur construire(), essayées une à une :
## la version publiée de Godot n'écrit pas les erreurs de script (la fonction s'arrête
## sans rien dire), alors on écrit le résultat de chaque étape.
const PROPRIETES: Array[String] = [
	"plein_air", "kit", "kit_en_plus", "palette", "mur_devant", "objets_par_10_m",
	"lumieres_max", "couleur_lumieres", "dalles", "murs", "objets_au_sol", "hauteur_murs",
]
## Les tenues du héros (étape 235) : leur texture et leur ornement doivent se charger.
const TENUES: String = "res://donnees/tenues/catalogue.tres"
## Les armes (étape 243) : les scènes de leurs coups (projectiles, pièges...) doivent se charger.
const ARMES: String = "res://donnees/armes/catalogue.tres"
## Les sorts (étape 282) : la scène de chaque sort à effet, à chaque niveau, doit se charger.
const SORTS: String = "res://donnees/sorts/catalogue.tres"
const SCENES_DES_COUPS: Array[String] = [
	"scene_projectile", "scene_posee", "scene_marque", "scene_trainee", "scene_zone_impact",
	"scene_technique",
]
## Le combat de la Veuve de minuit, le boss de l'Horlogerie (étape 508), dans sa salle.
const ESSAI_VEUVE: GDScript = preload("res://systemes/verification/essai_veuve.gd")
const MONDE_DE_LA_VEUVE: String = "horlogerie.tres"
const FICHIER_PROJECTILES: String = "res://modeles/effets/projectiles_mondes.glb"
const CONSTRUCTEUR: String = "res://systemes/visuel/constructeur_decor.gd"
const PLEIN_AIR: String = "res://systemes/visuel/constructeur_plein_air.gd"
const ETAPES_DONJON: Array[String] = [
	"_habiller_sol", "_habiller_murs", "_habiller_obstacles", "_reserver_les_places",
	"_poser_les_accroches", "_poser_les_objets_au_sol", "_eparpiller", "_creer_les_formes",
]
const ETAPES_PLEIN_AIR: Array[String] = [
	"_hauteur_des_murs_du_kit", "_habiller_sol", "_habiller_murs", "_habiller_obstacles",
	"_reserver_les_places", "_tracer_les_chemins", "_poser_les_accroches",
	"_poser_les_objets_au_sol", "_eparpiller", "_semer_les_touffes", "_planter_le_dehors",
	"_creer_les_formes",
]


func _ready() -> void:
	# create_timer(durée, même en pause, en physique, en temps réel)
	get_tree().create_timer(DUREE_MAX, true, false, true).timeout.connect(_quitter)
	_verifier.call_deferred()


func _verifier() -> void:
	var moitie := _moitie()
	printerr("VERIF début", " (moitié %d)" % moitie if moitie > 0 else "")
	await get_tree().create_timer(3.0, true, false, true).timeout
	printerr("VERIF hub : ", _decrire(get_tree().current_scene))
	if moitie != 2:
		_verifier_tenues()
		_verifier_armes()
		VerifierCoups.tout()
		VerifierEnnemis.tout(MONDES + _mondes_a_part())
		_verifier_sorts()
	# Une vraie partie, comme en jouant : le jeu construit la première salle du monde 1.
	get_node(^"/root/Jeu").call("commencer_partie")
	await get_tree().create_timer(8.0, true, false, true).timeout
	for salle in get_tree().get_nodes_in_group(&"salle"):
		printerr("VERIF partie, ", salle.name, " : ", _decrire(salle))
	if moitie != 2:
		await _essayer_les_boss()
		await _essayer_la_colere()
		await _essayer_les_compagnons()
		_verifier_le_souffle_du_loup()
		_pas_a_pas(MONDES[0], PLEIN_AIR, ETAPES_PLEIN_AIR)
		_pas_a_pas(MONDES[1], CONSTRUCTEUR, ETAPES_DONJON)
		for chemin_monde: String in MONDES + _mondes_a_part():
			_essayer_le_monde(chemin_monde)
	await _traverser_les_mondes(moitie)
	if moitie != 1:
		_verifier_les_kits_de_l_atelier()
		await _essayer_la_fin_de_la_partie()
	printerr("VERIF fin")
	_quitter()


# 0 : tout ; 1 ou 2 : une des deux moitiés (« --moitie 1 » à la fin de la commande).
func _moitie() -> int:
	var mots := OS.get_cmdline_user_args()
	var place := mots.find("--moitie")
	return int(mots[place + 1]) if place >= 0 and place + 1 < mots.size() else 0


# Les mondes à part (l'Horlogerie, le Cirque) et les jumeaux (l'Échiquier) : listes dans jeu.gd.
func _mondes_a_part() -> Array[String]:
	var liste: Array[String] = []
	liste.assign(get_node(^"/root/Jeu").get("MONDES_A_PART"))
	liste.append_array(get_node(^"/root/Jeu").get("MONDES_JUMEAUX") as Array)
	return liste


func _quitter() -> void:
	get_tree().quit()


# Dit si ce mot est écrit dans le fichier de cette ressource (dans le jeu exporté, une
# fiche .tres est remplacée par un fichier .res, indiqué dans un petit fichier « .remap »).
func _chercher_dans_le_fichier(chemin: String, mot: String) -> void:
	var fichier := chemin
	if FileAccess.file_exists(chemin + ".remap"):
		var remap := ConfigFile.new()
		remap.load(chemin + ".remap")
		fichier = str(remap.get_value("remap", "path", chemin))
	var octets := FileAccess.get_file_as_bytes(fichier)
	var trouve := octets.hex_encode().find(mot.to_utf8_buffer().hex_encode()) >= 0
	printerr("VERIF     fichier ", fichier, " (", octets.size(), " octets) contient « ", mot,
		" » : ", trouve)
	# La même fiche, relue sans le cache (comme neuve).
	var neuve := ResourceLoader.load(chemin, "", ResourceLoader.CACHE_MODE_IGNORE)
	if neuve != null:
		printerr("VERIF     relue : dalles = ", neuve.get("dalles"))


# Construit le décor d'un plan étape par étape, en écrivant ce que chaque étape renvoie
# (« <null> » pour une étape sans résultat... ou arrêtée par une erreur).
func _pas_a_pas(chemin_monde: String, chemin_constructeur: String, etapes: Array[String]) -> void:
	var decor: Resource = load(chemin_monde).get("decor")
	var script_decor := decor.get_script() as Script
	printerr("VERIF pas à pas ", chemin_monde, " : script ", script_decor.resource_path)
	for propriete in PROPRIETES:
		var valeur: Variant = decor.get(propriete)
		printerr("VERIF     ", propriete, " = ", valeur, " (", type_string(typeof(valeur)), ")")
	_chercher_dans_le_fichier(decor.resource_path, str(decor.get("dalles")[0]))
	var salle := (load(DOSSIER_PLANS + "salle_cour.tscn") as PackedScene).instantiate()
	var forme := salle.get_node_or_null(^"Sol/Forme")
	var maillage: Variant = forme.get("mesh") if forme != null else null
	printerr("VERIF     Sol/Forme = ", forme, ", mesh = ", maillage, ", boîte = ", maillage is BoxMesh)
	var script_constructeur := load(chemin_constructeur) as GDScript
	printerr("VERIF     constructeur valide = ", script_constructeur.can_instantiate())
	var constructeur: Object = script_constructeur.new(decor, salle)
	printerr("VERIF     constructeur = ", constructeur)
	constructeur.call("_lire_kit", decor.get("kit"))
	constructeur.call("_lire_kit", decor.get("kit_en_plus"))
	constructeur.call("_lire_kit", decor.get("kit_atelier"))
	var dalle: Variant = constructeur.call("_piece_au_hasard", decor.get("dalles"))
	printerr("VERIF     une dalle = ", dalle)
	for etape in etapes:
		printerr("VERIF     ", etape, " -> ", constructeur.call(etape))
	printerr("VERIF     sols = ", constructeur.get("sols"), ", ", _decrire(salle))
	salle.free()


# Habille chaque plan aux couleurs de ce monde, puis dit ce qui a été posé.
func _essayer_le_monde(chemin_monde: String) -> void:
	var monde := load(chemin_monde)
	if monde == null:
		printerr("VERIF ", chemin_monde, " : monde illisible")
		return
	printerr("VERIF ", chemin_monde, " : decor = ", monde.get("decor"))
	for nom in DirAccess.get_files_at(DOSSIER_PLANS):
		var chemin_plan := DOSSIER_PLANS + nom.trim_suffix(".remap")
		if not chemin_plan.ends_with(".tscn"):
			continue
		var scene := load(chemin_plan) as PackedScene
		if scene == null:
			printerr("VERIF   ", chemin_plan, " : plan illisible")
			continue
		var salle := scene.instantiate()
		monde.call("habiller", salle)
		printerr("VERIF   ", nom.get_basename(), " : ", _decrire(salle))
		salle.free()


# Le nombre de formes de décor posées (et de copies), le sol caché ou non, l'herbe.
func _decrire(lieu: Node) -> String:
	if lieu == null:
		return "rien"
	var formes := 0
	var copies := 0
	for enfant in lieu.find_children("*", "MultiMeshInstance3D", true, false):
		formes += 1
		var dessin := enfant as MultiMeshInstance3D
		if dessin.multimesh != null:
			copies += dessin.multimesh.instance_count
	var sol := lieu.get_node_or_null(^"Sol/Forme") as Node3D
	var sol_cache := sol != null and not sol.visible
	var herbe := lieu.get_node_or_null(^"Herbe") != null
	return "%d formes, %d copies, sol caché = %s, herbe = %s" % [formes, copies, sol_cache, herbe]


# Chaque coup de chaque arme (combo, coups à débloquer, spéciales, étape 243) : ses scènes
# se créent-elles, avec leur script ? (Une erreur de script ne se verrait qu'en jouant.)
func _verifier_armes() -> void:
	var catalogue: Resource = load(ARMES)
	if catalogue == null:
		printerr("VERIF armes : catalogue introuvable")
		return
	for arme: Resource in catalogue.get("armes"):
		var attaques: Array[Resource] = []
		for attaque: Resource in arme.get("combo"):
			attaques.append(attaque)
		for coup: Resource in arme.get("coups"):
			attaques.append(coup.get("attaque"))
		for speciale: Resource in arme.get("speciales"):
			attaques.append(speciale.get("attaque"))
		attaques.append(arme.get("attaque_chargee"))
		attaques.append(arme.get("attaque_speciale"))
		var scenes := 0
		var problemes: Array[String] = []
		for attaque: Resource in attaques:
			if attaque == null:
				continue
			for propriete in SCENES_DES_COUPS:
				var scene := attaque.get(propriete) as PackedScene
				if scene == null:
					continue
				scenes += 1
				var noeud := scene.instantiate()
				if noeud == null:
					problemes.append("%s (%s)" % [attaque.get("nom"), propriete])
					continue
				var script := noeud.get_script() as Script
				if _a_un_script(scene) and (script == null or not script.can_instantiate()):
					problemes.append("%s (%s)" % [attaque.get("nom"), propriete])
				noeud.free()
		printerr(
			"VERIF arme ", arme.get("nom"), " : ", attaques.size(), " coups, ", scenes,
			" scènes, en erreur : ", problemes
		)


# Chaque sort, à chaque niveau : sa scène d'effet (sorts à effet, étape 282) se crée-t-elle ?
func _verifier_sorts() -> void:
	var catalogue: Resource = load(SORTS)
	if catalogue == null:
		printerr("VERIF sorts : catalogue introuvable")
		return
	var versions := 0
	var effets := 0
	var problemes: Array[String] = []
	for sort: Resource in catalogue.get("sorts"):
		var version := sort
		while version != null:
			versions += 1
			var scene := version.get("scene_effet") as PackedScene
			if scene != null:
				effets += 1
				var noeud := scene.instantiate()
				var script: Script = noeud.get_script() as Script if noeud != null else null
				if script == null or not script.can_instantiate() or not noeud.has_method("commencer"):
					problemes.append("%s niv. %d" % [version.get("nom"), version.get("niveau")])
				if noeud != null:
					noeud.free()
			version = version.get("niveau_suivant")
	printerr(
		"VERIF sorts : ", versions, " niveaux de sort, ", effets, " scènes d'effet, en erreur : ",
		problemes
	)


# La scène dit-elle que son nœud principal a un script ? (Une traînée de particules n'en a pas.)
func _a_un_script(scene: PackedScene) -> bool:
	var etat := scene.get_state()
	for i in etat.get_node_property_count(0):
		if etat.get_node_property_name(0, i) == &"script":
			return true
	return false


# Chaque tenue du héros (étape 235) : sa texture repeinte et son ornement se chargent-ils ?
# (Ils sont chargés par leur chemin écrit en texte : un oubli ne se verrait qu'en jouant.)
func _verifier_tenues() -> void:
	var catalogue: Resource = load(TENUES)
	if catalogue == null:
		printerr("VERIF tenues : catalogue introuvable")
		return
	for tenue: Resource in catalogue.get("tenues"):
		var fiche: Resource = tenue.get("modele")
		var texture := str(fiche.get("texture"))
		var ornement := str(fiche.get("objet_tete"))
		# Les objets d'arme faits d'une scène (le kunai de l'arme de jet, étape 242).
		var objets_ok := true
		var objets: Dictionary = fiche.get("objets_des_armes")
		for objet: Variant in objets.values():
			if str(objet).begins_with("res://") and load(str(objet)) == null:
				objets_ok = false
		printerr(
			"VERIF tenue ", tenue.get("nom"), " : texture ",
			texture.is_empty() or load(texture) != null, ", ornement ",
			ornement.is_empty() or load(ornement) != null, ", objets d'arme ", objets_ok,
			", animations en plus ", _animations_en_plus(fiche)
		)
		# Les modèles de Buddy avec cette tenue (étape 265 : les grenouilles de la tenue Ninja).
		var modeles_buddy: Array = tenue.get("modeles_buddy")
		if not modeles_buddy.is_empty():
			var charges := 0
			for modele_buddy: Resource in modeles_buddy:
				if modele_buddy != null and load(str(modele_buddy.get("fichier"))) != null:
					charges += 1
			printerr(
				"VERIF tenue ", tenue.get("nom"), " : modèles de Buddy chargés ", charges,
				" sur ", modeles_buddy.size()
			)


# Le nombre d'animations lues dans les fichiers d'animations en plus d'une fiche (celles de
# l'atelier 3D : Taijutsu, bras levés, étape 422). 0 si un fichier manque ou ne se lit pas.
func _animations_en_plus(fiche: Resource) -> int:
	var nombre := 0
	for fichier: String in fiche.get("animations_en_plus"):
		# (Importés comme « Animation Library », étape 634 : ils ne contiennent que les gestes.)
		var bibliotheque := load(fichier) as AnimationLibrary
		if bibliotheque == null:
			return 0
		nombre += bibliotheque.get_animation_list().size()
	return nombre


# Les boss de chaque monde (étape 251 : deux par monde) : chacun est posé un instant dans la
# première salle de la partie, puis ses attaques sont rendues prêtes, puis il s'énerve. Une erreur
# dans son script s'écrit alors dans le journal (avec l'éditeur).
func _essayer_les_boss() -> void:
	var salle := get_tree().get_first_node_in_group(&"salle") as Node3D
	var joueur := get_tree().get_first_node_in_group(&"joueur") as Node3D
	if salle == null or joueur == null:
		printerr("VERIF boss : pas de salle ou pas de héros")
		return
	joueur.set("invulnerable", true)
	for chemin_monde: String in MONDES + _mondes_a_part():
		var monde: Resource = load(chemin_monde)
		var type_boss: Resource = monde.get("type_boss")
		# (Un monde à part peut ne pas encore avoir de boss.)
		if type_boss == null:
			continue
		for scene: PackedScene in type_boss.get("ennemis"):
			await _essayer_le_boss(scene, salle, joueur)
	if is_instance_valid(joueur):
		joueur.set("invulnerable", false)


func _essayer_le_boss(scene: PackedScene, salle: Node3D, joueur: Node3D) -> void:
	var boss := scene.instantiate() as Node3D
	var script := boss.get_script() as Script
	var nom := str(boss.get("nom_bestiaire"))
	if script == null or not script.can_instantiate():
		printerr("VERIF boss ", nom, " : script en erreur")
		boss.free()
		return
	salle.add_child(boss)
	boss.global_position = joueur.global_position + Vector3(0.0, 0.0, -4.0)
	await get_tree().create_timer(DUREE_MOMENT_BOSS, true, false, true).timeout
	_rendre_les_attaques_pretes(boss)
	await get_tree().create_timer(DUREE_MOMENT_BOSS, true, false, true).timeout
	# (Le Marché noir ne s'énerve jamais : son seuil de colère est à 0.)
	if is_instance_valid(boss) and float(boss.get("seuil_colere")) > 0.0:
		boss.call("_s_enerver")
		_rendre_les_attaques_pretes(boss)
	await get_tree().create_timer(DUREE_MOMENT_BOSS, true, false, true).timeout
	printerr(
		"VERIF boss ", nom, " : essayé (jeu en pause = ", get_tree().paused,
		"), encore là = ", is_instance_valid(boss)
	)
	if is_instance_valid(boss):
		boss.queue_free()
	for groupe: StringName in [&"ennemis", &"effets_ennemis", &"projectiles"]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			noeud.queue_free()
	await get_tree().process_frame


# La cinématique de colère (étape 442) : un boss avec un modèle 3D, puis un boss en formes simples,
# s'énervent comme dans une vraie salle de boss. Le jeu doit se figer, puis repartir, et la caméra
# revenir sur le héros.
func _essayer_la_colere() -> void:
	var salle := get_tree().get_first_node_in_group(&"salle") as Node3D
	var joueur := get_tree().get_first_node_in_group(&"joueur") as Node3D
	if salle == null or joueur == null:
		return
	joueur.set("invulnerable", true)
	for chemin: String in BOSS_EN_COLERE:
		var boss := (load(chemin) as PackedScene).instantiate() as Node3D
		salle.add_child(boss)
		boss.global_position = joueur.global_position + Vector3(0.0, 0.0, -4.0)
		await get_tree().create_timer(DUREE_MOMENT_BOSS, true, false, true).timeout
		boss.add_to_group(&"barre_boss")
		boss.call("_s_enerver")
		await get_tree().create_timer(DUREE_MOMENT_BOSS, true, false, true).timeout
		var fige := get_tree().paused
		await get_tree().create_timer(DUREE_COLERE, true, false, true).timeout
		var camera := get_viewport().get_camera_3d()
		printerr(
			"VERIF colère ", boss.get("nom_annonce"), " : jeu figé = ", fige,
			", puis reparti = ", not get_tree().paused,
			", caméra rendue = ", camera != null and camera.get("point_suivi") == null,
			", protection du héros = ", float(joueur.get("protection_restante")) > 0.0
		)
		for groupe: StringName in [&"ennemis", &"effets_ennemis", &"projectiles"]:
			for noeud in get_tree().get_nodes_in_group(groupe):
				noeud.queue_free()
		await get_tree().process_frame
	joueur.set("invulnerable", false)


# The Lover et The Loved (étapes 424-425) : chacun vient à côté du héros avec son modèle de
# l'atelier 3D, est touché (animation du coup reçu), puis tombe (animation de mort).
func _essayer_les_compagnons() -> void:
	var joueur := get_tree().get_first_node_in_group(&"joueur") as Node3D
	if joueur == null:
		printerr("VERIF compagnons : pas de héros")
		return
	for compagnon_et_carte: Array in COMPAGNONS:
		var script := load(str(compagnon_et_carte[0])) as Script
		var carte: Resource = load(str(compagnon_et_carte[1]))
		if script == null or not script.can_instantiate() or carte == null:
			printerr("VERIF compagnon ", compagnon_et_carte[0], " : script ou carte en erreur")
			continue
		var compagnon := script.new() as Node3D
		compagnon.set("joueur", joueur)
		compagnon.set("reglages", carte)
		compagnon.top_level = true
		joueur.add_child(compagnon)
		await get_tree().create_timer(DUREE_MOMENT_COMPAGNON, true, false, true).timeout
		var modele: Node = compagnon.get("modele_anime") if is_instance_valid(compagnon) else null
		var lecteur: AnimationPlayer = modele.get("lecteur") if modele != null else null
		var animations := lecteur.get_animation_list().size() if lecteur != null else 0
		if is_instance_valid(compagnon):
			compagnon.call("_subir", 1.0)
		await get_tree().create_timer(DUREE_MOMENT_COMPAGNON, true, false, true).timeout
		if is_instance_valid(compagnon):
			compagnon.call("_mourir")
		await get_tree().create_timer(DUREE_MOMENT_COMPAGNON / 2.0, true, false, true).timeout
		var en_cours: String = str(lecteur.current_animation) if is_instance_valid(lecteur) else ""
		printerr(
			"VERIF compagnon ", carte.get("nom"), " : modèle ", modele != null, ", animations ",
			animations, ", animation de sa chute « ", en_cours, " »"
		)
		if is_instance_valid(compagnon):
			compagnon.queue_free()
	await get_tree().process_frame


# Le souffle de glace du Loup-garou (étape 426) : le fichier de l'atelier se charge-t-il, avec
# ses 2 animations ? (Le boss le joue lui-même pendant « VERIF boss ».)
func _verifier_le_souffle_du_loup() -> void:
	var scene := load("res://modeles/effets/souffle_glace.glb") as PackedScene
	if scene == null:
		printerr("VERIF souffle du loup-garou : fichier introuvable")
		return
	var effet := scene.instantiate()
	var animations: Array[String] = []
	for noeud in effet.find_children("*", "AnimationPlayer", true, false):
		for nom in (noeud as AnimationPlayer).get_animation_list():
			animations.append(str(nom))
	var formes := effet.find_children("*", "MeshInstance3D", true, false).size()
	printerr("VERIF souffle du loup-garou : ", formes, " formes, animations ", animations)
	effet.free()


# Toutes ses recharges (« temps_avant_... ») à 0 : il choisit tout de suite une autre attaque.
func _rendre_les_attaques_pretes(boss: Node) -> void:
	if not is_instance_valid(boss):
		return
	for propriete in boss.get_property_list():
		var nom := str(propriete["name"])
		if nom.begins_with("temps_avant_") and typeof(boss.get(nom)) == TYPE_FLOAT:
			boss.set(nom, 0.0)


# La traversée (étape 257 : le jeu semblait plus fragile à partir de la fin du monde 3) : chaque
# monde, salle après salle, comme en jouant (héros invincible), en notant la mémoire et le nombre
# d'objets. Une fuite se voit comme un nombre qui monte sans jamais redescendre.
func _traverser_les_mondes(moitie: int) -> void:
	var partie := get_tree().get_first_node_in_group(&"partie")
	var joueur := get_tree().get_first_node_in_group(&"joueur")
	if partie == null or joueur == null:
		printerr("VERIF traversée : pas de partie ou pas de héros")
		return
	joueur.set("invulnerable", true)
	_noter_la_memoire("avant la traversée")
	# Avec les mondes à part (étape 471), à la place qu'ils prennent dans une vraie partie.
	_ouvrir_les_mondes_a_part(partie)
	_ajouter_les_jumeaux(partie)
	var mondes: Array = partie.get("mondes")
	var salles_avant := 0
	for index in mondes.size():
		var monde: Resource = mondes[index]
		var premiere_moitie: bool = index < MONDES_PREMIERE_MOITIE
		if (moitie == 1 and not premiere_moitie) or (moitie == 2 and premiere_moitie):
			salles_avant += int(monde.get("nombre_salles"))
			continue
		# Comme en vraie partie : la difficulté (ennemis en plus, élites) suit les salles passées.
		partie.set("salles_traversees", salles_avant)
		partie.call("_entrer_dans_monde", index)
		await _attendre_le_changement(partie)
		await _attendre(DUREE_PAR_SALLE)
		_noter_la_memoire("monde %d, entrée" % (index + 1))
		var a_visiter: Array[Resource] = []
		for type: Resource in monde.get("types_au_choix"):
			if a_visiter.size() < SALLES_PAR_MONDE - 1:
				a_visiter.append(type)
		if monde.get("type_boss") != null:
			await _verifier_le_repos(partie, monde)
			a_visiter.append(monde.get("type_boss"))
		else:
			_verifier_la_fin_sans_boss(partie, monde)
		for type in a_visiter:
			partie.call("_changer_de_salle", type)
			await _attendre_le_changement(partie)
			await _attendre(DUREE_PAR_SALLE)
			_noter_la_memoire("monde %d, %s" % [index + 1, type.get("nom")])
			VerifierEnnemis.noter(partie)
			printerr("VERIF carte de navigation : ", (partie.get("salle_actuelle") as Node).get(
				"pas_attendus"), " pas attendus avant les ennemis")
			if type == a_visiter[0]:
				await _essayer_les_projecteurs(partie)
			if type == monde.get("type_boss") \
					and monde.resource_path.ends_with(MONDE_DE_LA_VEUVE):
				await ESSAI_VEUVE.essayer(get_tree(), joueur as Node3D)
		salles_avant += int(monde.get("nombre_salles"))
	if is_instance_valid(joueur):
		joueur.set("invulnerable", false)


# Étape 576 : quel monde après celui-ci ? Chaque essai : le boss vaincu (0 = 1er monde), le temps du
# combat (s), les salles parfaites. Puis, pour que la traversée passe par tous les mondes, les
# deux mondes à part viennent après le Volcan.
func _ouvrir_les_mondes_a_part(partie: Node) -> void:
	var parfaites: Object = partie.get("salles_parfaites")
	var enchainement: Object = partie.get("enchainement")
	var normaux: Array = partie.get("mondes")
	for essai: Array in [[1, 200.0, 9], [1, 60.0, 9], [1, 200.0, 10], [1, 60.0, 10], [0, 20.0, 10],
			[2, 20.0, 10], [3, 20.0, 12]]:
		partie.set("mondes", normaux)
		partie.set("index_monde", essai[0])
		partie.set("monde", normaux[essai[0]])
		parfaites.set("total", essai[2])
		enchainement.call("entrer_chez_le_boss")
		enchainement.set("chrono", essai[1])
		enchainement.call("choisir_la_suite", false)
		var noms: Array[String] = []
		for monde: Resource in partie.get("mondes"):
			noms.append(str(monde.get("nom")))
		printerr("VERIF mondes, boss du monde ", int(essai[0]) + 1, " en ", essai[1], " s, ",
			essai[2], " salles parfaites : ", " > ".join(noms))
	var liste := normaux.duplicate()
	for chemin: String in get_node(^"/root/Jeu").get("MONDES_A_PART"):
		liste.append(load(chemin))
	partie.set("mondes", liste)
	partie.set("index_monde", 0)
	partie.set("monde", normaux[0])
	parfaites.set("total", 0)


# Le jumeau d'un monde (étape 528 : l'Échiquier, celui de la Crypte), juste après lui : la traversée
# passe par les deux, alors qu'une vraie partie n'en garde qu'un. D'abord, 40 tirages comme au début
# d'une partie : à peu près la moitié avec l'Échiquier.
func _ajouter_les_jumeaux(partie: Node) -> void:
	var normaux: Array = partie.get("mondes")
	var echangees := 0
	for tirage in 40:
		(partie.get("enchainement") as Node).call("tirer_les_jumeaux")
		echangees += int(partie.get("mondes") != normaux)
		partie.set("mondes", normaux)
	printerr("VERIF jumeaux : ", echangees, " parties sur 40 avec l'Échiquier")
	var liste: Array = (partie.get("mondes") as Array).duplicate()
	for monde: Resource in partie.get("mondes"):
		var jumeau := str(monde.get("jumeau"))
		if not jumeau.is_empty():
			liste.insert(liste.find(monde) + 1, load(jumeau))
			printerr("VERIF jumeau de ", monde.get("nom"), " : ", jumeau)
	partie.set("mondes", liste)


# Le Repos des Danaïdes (étape 553), toujours juste avant le boss : la dernière salle d'un monde n'a
# qu'une porte, vers lui ; lui n'a qu'une porte, vers le boss ; et il ne compte pas dans les salles.
func _verifier_le_repos(partie: Node, monde: Resource) -> void:
	var numero: int = partie.get("numero_salle")
	var traversees: int = partie.get("salles_traversees")
	partie.set("numero_salle", monde.get("nombre_salles"))
	partie.call("retirer_portes")
	partie.call("_ouvrir_les_portes_suivantes")
	var fin := str(_textes_des_portes(partie))
	partie.call("_changer_de_salle", partie.get("type_avant_boss"))
	await _attendre_le_changement(partie)
	await _attendre(1.0)
	var salles_en_plus := int(partie.get("salles_traversees")) - traversees
	printerr("VERIF repos avant le boss de ", monde.get("nom"), " : porte ", fin, ", puis ",
		_textes_des_portes(partie), ", salles comptées en plus : ", salles_en_plus)
	partie.set("numero_salle", numero)


# La dernière salle d'un monde qui n'a pas encore de boss (aucun en ce moment) : le portail du monde
# suivant.
func _verifier_la_fin_sans_boss(partie: Node, monde: Resource) -> void:
	var numero: int = partie.get("numero_salle")
	partie.set("numero_salle", monde.get("nombre_salles"))
	(partie.get("types_portes") as Array).clear()
	partie.call("ouvrir_portes")
	printerr("VERIF fin de ", monde.get("nom"), " : porte ", _textes_des_portes(partie))
	partie.call("retirer_portes")
	partie.set("numero_salle", numero)


# La fin de la partie (étapes 473 et 475) : on entre pour de vrai chez le boss du Cirque, il joue
# son entrée, il est vaincu. D'abord comme pendant une visite (une porte vers le hub, pas d'écran de
# fin), puis pour de vrai : l'écran « Partie terminée ». En dernier, car cet écran arrête le jeu.
# Prime à 0 : cet essai ne donne pas d'Essence.
func _essayer_la_fin_de_la_partie() -> void:
	var partie := get_tree().get_first_node_in_group(&"partie")
	if partie == null:
		return
	var monde: Resource = partie.get("monde")
	partie.set("numero_salle", monde.get("nombre_salles"))
	partie.set("prime_victoire", 0)
	(partie.get("joueur") as Node).set("invulnerable", true)
	partie.call("_changer_de_salle", monde.get("type_boss"))
	await _attendre_le_changement(partie)
	await _attendre(DUREE_ENTREE_BOSS)
	await _essayer_la_colere_au_cirque()
	await _essayer_son_kirin(partie.get("joueur"))
	var hud: Object = partie.get("hud")
	partie.set("en_visite", true)
	partie.call("_quand_salle_terminee")
	printerr("VERIF fin d'une visite : porte ", _textes_des_portes(partie), ", écran de fin = ",
		(hud.get("ecran_fin") as Control).visible)
	partie.call("retirer_portes")
	partie.set("en_visite", false)
	for boss in get_tree().get_nodes_in_group(&"ennemis"):
		var vie: Object = boss.get("points_de_vie")
		printerr("VERIF boss de ", monde.get("nom"), " : ", boss.get("nom_bestiaire"), ", ",
			vie.get("maximum"), " PV, vaincu")
		vie.call("subir_degats", float(vie.get("actuels")) + 1.0)
	await _attendre(DUREE_FIN)
	printerr("VERIF fin de la partie, ", monde.get("nom"), " : écran affiché = ",
		(hud.get("ecran_fin") as Control).visible, ", titre « ", (hud.get("titre_fin") as Label).text,
		" », jeu arrêté = ", get_tree().paused, ", portes ", _textes_des_portes(partie))


# Les projecteurs du Cirque (étape 476), dans une salle pleine, avec Buddy en plus : combien de fois
# chacun sort au tirage, qui a le bonus de dégâts, et si les projecteurs l'ont rejoint.
func _essayer_les_projecteurs(partie: Node) -> void:
	var tirage := get_tree().get_first_node_in_group(&"tirage_vedette")
	if tirage == null:
		return
	_dire_la_vedette("premier tirage")
	var joueur := partie.get("joueur") as Node
	(load(BUDDY) as Resource).call("appliquer", joueur)
	# Beaucoup de PV : les ennemis du 6e monde le mettaient K.O. avant le tirage (et un allié K.O.
	# n'est pas tiré au sort).
	var buddy := joueur.get_node_or_null(^"Buddy")
	if buddy != null:
		buddy.set("vie", 1000000.0)
	await _attendre(0.5)
	if buddy != null:
		printerr("VERIF projecteurs, Buddy : ", buddy.get("vie"), " PV, debout = ",
			buddy.is_in_group(&"allies"))
	var fois: Dictionary = {}
	for entite: Node in tirage.call("entites"):
		fois[entite] = 0
	for _i in TIRAGES:
		tirage.call("tirer")
		fois[tirage.get("vedette")] = int(fois.get(tirage.get("vedette"), 0)) + 1
	var parts := PackedStringArray()
	for entite: Node in fois:
		parts.append("%s %d" % [_nom_de(entite), fois[entite]])
	printerr("VERIF projecteurs, ", TIRAGES, " tirages : ", ", ".join(parts))
	await _attendre(1.5)
	_dire_la_vedette("après 1,5 s")
	await _essayer_la_foule(partie)
	await _essayer_les_superposes(partie)
	if is_instance_valid(buddy):
		buddy.queue_free()


# Des Acrobates posés EXACTEMENT au même point : sans le filet, ils étaient éjectés à travers les
# murs à plus de 60 m/s (mesuré le 23/12/2026). On mesure leur plus grande vitesse.
func _essayer_les_superposes(partie: Node) -> void:
	var salle := partie.get("salle_actuelle") as Node
	var points: Array = (salle.get("points_apparition") as Node).get_children()
	var place := (points[0] as Node3D).global_position
	var groupe: Array[Node] = []
	for _i in SUPERPOSES:
		var corps := salle.call("_faire_apparaitre", load(ACROBATE), place) as Node
		corps.set("avec_partenaire", false)
		groupe.append(corps)
	var plus_vite := 0.0
	for _pas in PAS_SUPERPOSES:
		await get_tree().physics_frame
		for corps: Variant in groupe:
			if is_instance_valid(corps):
				var reelle := (corps as CharacterBody3D).get_real_velocity()
				plus_vite = maxf(plus_vite, Vector2(reelle.x, reelle.z).length())
	printerr("VERIF superposés : ", SUPERPOSES, " ennemis au même point, ",
		"%.1f m/s au plus (plus de 60 sans le filet)" % plus_vite)


# Une foule d'Acrobates (ils arrivent par deux) aux points d'apparition, pendant que Buddy les
# frappe : l'un d'eux est déjà passé à travers le sol (lignes « HORS DU SOL » du filet).
func _essayer_la_foule(partie: Node) -> void:
	var salle := partie.get("salle_actuelle") as Node
	var points: Array = (salle.get("points_apparition") as Node).get_children()
	for i in FOULE:
		var place := (points[i % points.size()] as Node3D).global_position
		salle.call("_faire_apparaitre", load(ACROBATE), place + Vector3(0.3 * (i % 3), 0.0, 0.2))
	var plus_bas := 0.0
	for _i in roundi(DUREE_FOULE / 0.1):
		await _attendre(0.1)
		for ennemi: Node3D in get_tree().get_nodes_in_group(&"ennemis"):
			plus_bas = minf(plus_bas, ennemi.global_position.y)
	printerr("VERIF foule : ", get_tree().get_nodes_in_group(&"ennemis").size(),
		" ennemis, le plus bas est descendu à %.2f m" % plus_bas)


# Le Marché noir au Cirque : la lumière est au héros ; à moitié de ses PV, il s'énerve et la prend.
func _essayer_la_colere_au_cirque() -> void:
	var boss := get_tree().get_first_node_in_group(&"ennemis")
	if boss == null:
		return
	_dire_la_vedette("boss calme")
	var vie: Object = boss.get("points_de_vie")
	vie.call("subir_degats", float(vie.get("actuels")) * 0.55)
	var attente := 0.0
	while is_instance_valid(boss) and boss.get("a_la_lumiere") == false and attente < ATTENTE_COLERE:
		await _attendre(0.1)
		attente += 0.1
	_dire_la_vedette("boss énervé après %.1f s, jeu figé = %s" % [attente, get_tree().paused])
	await _attendre(DUREE_COLERE)
	_dire_la_vedette("combat repris, jeu figé = %s" % get_tree().paused)


# Le Kirin du Marché noir (étape 477) : ce que son foudroiement retire à un héros qui a 1000 PV,
# puis le nombre de dégâts (par paquets de 100) qu'il faut pour remplir sa barre de break.
func _essayer_son_kirin(heros: Node) -> void:
	var boss := get_tree().get_first_node_in_group(&"ennemis")
	if boss == null or heros == null:
		return
	var vie: Object = heros.get("points_de_vie")
	vie.set("maximum", 1000.0)
	vie.set("actuels", 1000.0)
	# Il lance Kirin après 7 actions, pas après 6 (étape 478).
	for actions: int in [6, 7]:
		boss.set("temps_avant_action", 0.0)
		boss.set("actions_faites", actions)
		var choix := boss.call("_choisir_attaque", 1.0) as Resource
		printerr("VERIF Kirin du Marché noir : après ", actions, " actions, il choisit « ",
			choix.get("nom") if choix != null else "rien", " »")
	boss.call("_canaliser_kirin")
	await _attendre(0.3)
	var avant: float = vie.get("actuels")
	(boss.get("kirin") as Object).call("_foudroyer")
	printerr("VERIF Kirin du Marché noir : le héros passe de ", avant, " à ", vie.get("actuels"),
		" PV, mort = ", heros.get("est_mort"))
	boss.call("_canaliser_kirin")
	var degats := 0.0
	while boss.get("kirin") != null and degats < 20000.0:
		(boss.get("kirin") as Object).call("ajouter_degats", 100.0)
		degats += 100.0
	printerr("VERIF Kirin du Marché noir : brisé après ", degats, " dégâts, étourdi encore ",
		boss.call("temps_etourdi"), " s")
	await _attendre(1.0)


# Une ligne : la vedette, ceux qui ont vraiment le bonus, et le projecteur le plus loin d'elle.
func _dire_la_vedette(moment: String) -> void:
	var tirage := get_tree().get_first_node_in_group(&"tirage_vedette")
	if tirage == null:
		printerr("VERIF projecteurs, ", moment, " : aucun tirage")
		return
	var vedette := tirage.get("vedette") as Node3D
	var bonus := PackedStringArray()
	for entite: Node in tirage.call("entites"):
		var statuts: Object = entite.get("statuts")
		if bool(statuts.call("a_le_statut", &"vedette")):
			bonus.append("%s × %.2f" % [_nom_de(entite),
				float(statuts.call("produit", &"facteur_degats_infliges"))])
	var loin := 0.0
	var ou := ""
	if vedette != null:
		ou = " en %s" % vedette.global_position.snapped(Vector3.ONE * 0.1)
		for projecteur: Node3D in tirage.get("projecteurs"):
			loin = maxf(loin, projecteur.global_position.distance_to(vedette.global_position))
	printerr("VERIF projecteurs, ", moment, " : vedette ", _nom_de(vedette), ou, ", bonus [",
		", ".join(bonus), "], le plus loin à %.1f m, encore %.0f s" % [loin,
		float(tirage.get("temps_restant"))])


func _nom_de(noeud: Node) -> String:
	if noeud == null:
		return "personne"
	var nom: Variant = noeud.get("nom_bestiaire")
	return str(nom) if nom != null and str(nom) != "" else str(noeud.name)


func _textes_des_portes(partie: Node) -> Array[String]:
	var textes: Array[String] = []
	for porte: Node in partie.get("portes"):
		textes.append(str(porte.get("texte")).replace("\n", " "))
	return textes


# Les décors livrés par l'atelier 3D (étape 453) : combien de pièces ont été lues dans chaque kit,
# et lesquelles sont encore des versions provisoires faites en code (aucune, si tout est livré).
func _verifier_les_kits_de_l_atelier() -> void:
	var par_kit: Dictionary = {}
	var pieces: Dictionary = (load(CONSTRUCTEUR) as Script).get("_pieces")
	for nom: String in pieces:
		var piece: Object = pieces[nom]
		if piece == null:
			continue
		var kit := str(piece.get("kit")).get_file()
		if kit.begins_with("decor_") or kit == "provisoire":
			par_kit[kit] = str(par_kit.get(kit, "")) + " " + nom
	for kit: String in par_kit:
		var noms: String = par_kit[kit]
		printerr("VERIF atelier, ", kit, " : ", noms.split(" ", false).size(), " pièces :", noms)
	# Les projectiles de l'Horlogerie et du Cirque (étape 497).
	for objet: String in ["rouage", "carte", "couteau", "balle_jongle"]:
		var forme := FormeAtelier.lire(FICHIER_PROJECTILES, objet)
		var taille := str(forme.get_aabb().size) if forme != null else "ABSENT"
		printerr("VERIF projectile ", objet, " : ", taille)


func _attendre(duree: float) -> void:
	await get_tree().create_timer(duree, true, false, true).timeout


# Attend la fin du changement de salle ou de monde (écran noir), 10 s au plus.
func _attendre_le_changement(partie: Node) -> void:
	await _attendre(0.1)
	var tours := 0
	while is_instance_valid(partie) and bool(partie.get("changement_en_cours")) and tours < 100:
		await _attendre(0.1)
		tours += 1


# Une ligne « VERIF mémoire » : objets, nœuds, ressources, mémoire, puis les groupes suivis et
# les classes de nœuds les plus nombreuses dans tout le jeu.
func _noter_la_memoire(moment: String) -> void:
	# (Mémoire vidéo : 0 sans carte graphique, comme sur GitHub ; mesurée avec un vrai affichage.)
	var modele := "objets %d, nœuds %d, orphelins %d, ressources %d, mémoire %.1f Mo, " \
		+ "vidéo %.1f Mo (textures %.1f)"
	var texte := modele % [
		Performance.get_monitor(Performance.OBJECT_COUNT),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
	]
	var groupes: Array[String] = []
	for groupe in GROUPES_SUIVIS:
		groupes.append("%s %d" % [groupe, get_tree().get_nodes_in_group(groupe).size()])
	printerr("VERIF mémoire ", moment, " : ", texte, " ; ", ", ".join(groupes))
	printerr("VERIF   classes : ", _classes_nombreuses())


# Les classes de nœuds les plus nombreuses (le nom du script s'il y en a un).
func _classes_nombreuses() -> String:
	var comptes: Dictionary = {}
	for noeud in get_tree().root.find_children("*", "", true, false):
		var nom := noeud.get_class()
		var script := noeud.get_script() as Script
		if script != null and not script.resource_path.is_empty():
			nom = script.resource_path.get_file().get_basename()
		comptes[nom] = int(comptes.get(nom, 0)) + 1
	var noms: Array = comptes.keys()
	noms.sort_custom(func(a: Variant, b: Variant) -> bool: return comptes[a] > comptes[b])
	var morceaux: Array[String] = []
	for nom: Variant in noms.slice(0, CLASSES_ECRITES):
		morceaux.append("%s %d" % [nom, comptes[nom]])
	return ", ".join(morceaux)
