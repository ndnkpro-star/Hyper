# photographe.gd
# Le PHOTOGRAPHE (étape 459) : il met en scène de vrais moments du jeu (le Blaster, une Tempête de
# fuego, le Loup-garou qui souffle...), fige tout, et prend des photos avec une caméra à lui. Ce
# sont les images montrées pendant les chargements (interface/images_chargement.gd).
# Lancé seulement par GitHub (« -- --photos --monde 2 », .github/workflows/photos.yml), jamais
# pendant une vraie partie. Les photos sortent dans le journal, en texte, comme celles du banc
# d'essai : outils/essais/lire_captures.py les retrouve.
# Avec « --angles » : plusieurs petits essais par scène, pour choisir le meilleur angle (CADRES).
# Avec « --effets » (étape 468) : à la place des scènes, les effets de l'atelier 3D vus par la
# caméra DU JEU, en petites photos de leur début à leur fin (EFFETS), et le nombre de dessins.
# Avec « --tenues » (étape 479) : les tenues du héros et les personnages du hub (PhotosTenues).
# Avec « --ressenti » (étape 491) : l'écran entier pendant les effets « juteux » (PhotosRessenti).
# Avec « --menus » (étape 494) : tous les écrans de l'interface, debout et couché (PhotosMenus).
# Avec « --nouveautes » (étape 519) : la Loterie, les coups de l'épée... (PhotosNouveautes).
# Avec « --reglages » : le 2e lot du 24/12/2026, étapes 529 à 534 (EssaiReglages).
# Avec « --veuve » (étape 508) : le combat de la Veuve de minuit, le boss de l'Horlogerie.
# Avec « --echecs » (étape 526) : les Deux Mains ; « --gambit » (étape 527) : Gambit.
extends Node

const ScriptPartie := preload("res://niveaux/partie.gd")
const DUREE_MAX: float = 1300.0
const LIGNE_CAPTURE: int = 3000
const QUALITE_JPG: float = 0.93
## Taille des photos (l'écran debout ; couché, c'est l'inverse), et celle des petits essais.
const TAILLE := Vector2i(900, 1600)
const TAILLE_ESSAI := Vector2i(432, 768)
## On dessine deux fois plus grand, puis on réduit : les bords sont lisses.
const AGRANDI: int = 2
# La grande arène, sans rien au milieu.
const ARENE: String = "res://niveaux/salles/arene_boss.tscn"
## Le geste du héros sur plusieurs photos : un grand coup d'épée.
const POSE_EPEE: String = "1H_Melee_Attack_Slice_Diagonal"
const ENNEMIS: String = "res://acteurs/ennemis/"
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const TEMPETE: ReactionElementaire = preload("res://donnees/reactions/tempete_de_fuego.tres")
## Les scènes de chaque monde (0 = les Ruines).
const SCENES: Array[Array] = [
	["taijutsu", "boule_de_feu"], ["loup_garou", "tempete_de_fuego"],
	["soleil", "kirin", "blaster"], ["ruee_d_orage", "roi_des_cendres"],
]
## Les effets suivis par « --effets », et les images (60 par seconde) où l'on prend chaque photo.
const EFFETS: Dictionary = {
	"tempete_de_fuego": [6, 16, 28, 60, 110, 154, 164, 176, 186, 230],
	"blaster": [2, 5, 9, 14, 20, 30, 40],
	"kirin": [2, 5, 9, 14, 20, 30, 45, 70, 130],
}
## Le ciel de chaque monde, à l'horizon puis tout en haut. (Dans le jeu, il est de la couleur de la
## brume, d'un seul ton : la caméra ne le montre presque pas.)
const CIELS: Array[Array] = [
	[Color(0.86, 0.9, 0.84), Color(0.3, 0.58, 0.84)],
	[Color(0.55, 0.74, 0.92), Color(0.12, 0.22, 0.52)],
	[Color(0.34, 0.27, 0.52), Color(0.07, 0.06, 0.18)],
	[Color(0.72, 0.28, 0.12), Color(0.16, 0.04, 0.06)],
]
## Le grand repère derrière la salle (étape 458), choisi pour chaque scène.
const REPERES: Dictionary = {
	"boule_de_feu": "tour_guet", "taijutsu": "amphitheatre", "loup_garou": "palais_glace",
	"tempete_de_fuego": "phare_gele", "blaster": "cathedrale", "kirin": "clocher_brise",
	"soleil": "faucheuse", "roi_des_cendres": "citadelle_noire", "ruee_d_orage": "crane_dragon",
}
## L'angle choisi pour chaque scène : écran debout, écran couché, de combien de degrés la caméra se
## penche (une image un peu penchée a l'air de bouger), et sa distance debout, puis couché.
const CADRES: Dictionary = {
	"boule_de_feu": ["derriere", "derriere", 5.0, 1.0, 1.1],
	"taijutsu": ["cote", "cote", -6.0, 0.8, 0.95],
	"loup_garou": ["haut", "cote", -5.0, 0.85, 0.85],
	"tempete_de_fuego": ["haut", "derriere", 4.0, 1.0, 1.3],
	"blaster": ["haut", "haut", -6.0, 1.0, 0.9],
	"kirin": ["cote", "cote", 4.0, 1.0, 1.0],
	"soleil": ["derriere", "cote", 5.0, 1.0, 0.9],
	"roi_des_cendres": ["haut", "derriere", -4.0, 0.95, 1.1],
	"ruee_d_orage": ["haut", "cote", 5.0, 1.0, 1.2],
}
## Le ciel des photos : un dégradé selon la hauteur du regard.
const CODE_CIEL: String = """shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 horizon : source_color;
uniform vec3 haut : source_color;
varying float montee;
void vertex() { montee = normalize(VERTEX).y; }
void fragment() { ALBEDO = mix(horizon, haut, smoothstep(0.02, 0.75, montee)); }
"""
## Vu d'aussi près, le contour noir des personnages est trop épais : on l'affine.
const FINESSE_CONTOUR: float = 0.45

var partie: ScriptPartie = null
var joueur: Joueur = null
var vue := SubViewport.new()
var ciel: MeshInstance3D = null
var camera := Camera3D.new()
var centre := Vector3.ZERO
# Le personnage principal de la photo, à part le héros (un boss, un ennemi, un point).
var sujet := Vector3.ZERO
var hauteur_sujet: float = 1.2
# Un dernier réglage de pose, fait juste avant la photo (vide = aucun).
var pose_finale := Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().create_timer(DUREE_MAX, true, false, true).timeout.connect(get_tree().quit)
	vue.msaa_3d = Viewport.MSAA_4X
	vue.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vue)
	vue.add_child(camera)
	_travailler.call_deferred()


func _travailler() -> void:
	print("PHOTOS début")
	await _images(30)
	Options.definir_qualite(Options.Qualite.BELLE)
	_affiner_les_contours()
	var mots := OS.get_cmdline_user_args()
	var tenues := mots.has("--tenues")
	if tenues:
		await PhotosTenues.du_hub(self)
	Jeu.commencer_partie()
	while partie == null:
		await get_tree().process_frame
		partie = get_tree().get_first_node_in_group(&"partie") as ScriptPartie
	await _attendre_la_salle()
	joueur = partie.joueur
	var numero := int(mots[mots.find("--monde") + 1]) if mots.has("--monde") else 0
	if numero > 0:
		partie._entrer_dans_monde(numero)
		await _attendre_la_salle()
	if mots.has("--effets"):
		for nom: String in EFFETS:
			await _suivre_un_effet(nom)
	if tenues:
		await PhotosTenues.de_la_partie(self)
	if mots.has("--ressenti"):
		await PhotosRessenti.tout(self)
	if mots.has("--menus"):
		await PhotosMenus.tout(self)
	if mots.has("--veuve"):
		await PhotosVeuve.tout(self)
	if mots.has("--echecs"):
		await PhotosEchecs.tout(self)
	if mots.has("--gambit"):
		await PhotosGambit.tout(self)
	if mots.has("--nouveautes"):
		await PhotosNouveautes.tout(self)
	if mots.has("--reglages"):
		await EssaiReglages.tout(self)
	var a_part := mots.has("--effets") or tenues or mots.has("--ressenti") \
		or mots.has("--menus") or mots.has("--veuve") or mots.has("--nouveautes") \
		or mots.has("--echecs") or mots.has("--gambit") or mots.has("--reglages")
	for nom: String in [] if a_part else SCENES[numero]:
		await _preparer_la_salle(REPERES[nom])
		await call("_scene_" + nom)
		await _photographier(numero, nom)
	print("PHOTOS fin")
	get_tree().quit()


# --- Les outils -------------------------------------------------------------------------

func _images(nombre: int) -> void:
	for _i in nombre:
		await get_tree().physics_frame


func _attendre_la_salle() -> void:
	while partie.changement_en_cours or partie.salle_actuelle == null or CartePostale.en_cours:
		await get_tree().process_frame
	partie.salle_actuelle.en_attente = true
	await _images(10)


# Une salle neuve et vide, le héros en pleine forme au milieu, son sac vidé de ses effets.
func _preparer_la_salle(repere: String) -> void:
	GrandDecor.repere_d_essai = repere
	var type := partie.monde.type_boss.duplicate() as TypeSalle
	type.plans = [load(ARENE) as PackedScene]
	ConstructeurDecor.graine_d_essai = 77
	partie._changer_de_salle(type)
	await _images(2)
	await _attendre_la_salle()
	ConstructeurDecor.graine_d_essai = 0
	seed(7)
	get_tree().call_group(&"ennemis", "queue_free")
	centre = Salle.limites_du_sol(partie.salle_actuelle.point_depart, 0.0).get_center().x \
		* Vector3.RIGHT + Salle.limites_du_sol(partie.salle_actuelle.point_depart, 0.0) \
		.get_center().y * Vector3.BACK
	pose_finale = Callable()
	hauteur_sujet = 1.2
	var nuage := NuageKirin.de(joueur)
	if nuage != null:
		nuage.queue_free()
	joueur.points_de_vie.maximum = 5000.0
	joueur.points_de_vie.actuels = 5000.0
	joueur.endurance.energie = joueur.endurance.maximum
	joueur.endurance.lethargie = false
	await _images(3)


func _placer_le_heros(lieu: Vector3, vers: Vector3) -> void:
	joueur.global_position = centre + lieu
	var sens := vers - lieu
	joueur.rotation.y = atan2(-sens.x, -sens.z)
	joueur.velocity = Vector3.ZERO
	joueur.reset_physics_interpolation()


# Un ennemi planté là, tourné vers le héros, qui ne marche pas.
func _poser(nom: String, lieu: Vector3, vie: float = 1.0) -> Ennemi:
	var ennemi := (load(ENNEMIS + nom + ".tscn") as PackedScene).instantiate() as Ennemi
	ennemi.duree_apparition = 0.05
	ennemi.vitesse = 0.0
	ennemi.distance_attaque = 0.0
	ennemi.renforcer_vie(vie)
	joueur.get_parent().add_child(ennemi)
	ennemi.global_position = centre + lieu
	ennemi.rotation.y = atan2(joueur.global_position.x - centre.x - lieu.x,
		joueur.global_position.z - centre.z - lieu.z) + PI
	ennemi.reset_physics_interpolation()
	return ennemi


func _attaquer(ennemi: Ennemi, attaque: Attaque) -> void:
	ennemi.cible = joueur
	ennemi.attaque_en_cours = attaque
	ennemi._changer_etat(Ennemi.Etat.PREPARATION)


# Attend que le coup de cet ennemi parte, puis encore « images » images.
func _attendre_le_coup(ennemi: Ennemi, images: int) -> void:
	var tours := 0
	while is_instance_valid(ennemi) and ennemi.etat != Ennemi.Etat.ACTIVE and tours < 240:
		await _images(1)
		tours += 1
	await _images(images)


func _frapper(coup: String, partie_du_set: Arme.Partie = Arme.Partie.COMBO) -> void:
	joueur.combat._lancer(load("res://donnees/armes/" + coup + ".tres") as Attaque, false,
		partie_du_set)


func _lancer_le_sort(nom: String) -> void:
	joueur.lanceur_sort.equiper(load("res://donnees/sorts/" + nom + ".tres") as Sort)
	joueur.lanceur_sort.lancer()


func _donner(nom: String) -> void:
	joueur.appliquer_bonus(load("res://donnees/bonus/" + nom + ".tres") as Bonus)


# --- Les scènes : le héros au sud, ce qu'il affronte au nord (la caméra regarde le décor) --------

func _scene_boule_de_feu() -> void:
	_placer_le_heros(Vector3(-1.0, 0.0, 3.5), Vector3(0.6, 0.0, -2.0))
	var troupe: Array[Vector3] = [Vector3(0.6, 0.0, -2.0), Vector3(-0.9, 0.0, -2.9),
		Vector3(2.0, 0.0, -3.0), Vector3(0.4, 0.0, -4.0), Vector3(2.5, 0.0, -1.2)]
	for place in troupe:
		_poser("squelette", place, 30.0)
	await _images(50)
	sujet = centre + Vector3(0.6, 0.0, -2.0)
	_lancer_le_sort("boule_de_feu_2")
	# On attend que la boule parte, puis qu'elle éclate (les éclats qui en sortent ne comptent pas).
	var boule: Node = null
	var tours := 0
	while boule == null and tours < 120:
		await _images(1)
		tours += 1
		boule = get_tree().get_first_node_in_group(Projectile.GROUPE)
	while is_instance_valid(boule) and not boule.is_queued_for_deletion() and tours < 300:
		await _images(1)
		tours += 1
	await _images(8)
	pose_finale = func() -> void: joueur.modele_anime.figer("Spellcast_Shoot", 0.45, 30.0)


func _scene_taijutsu() -> void:
	Options.definir_tenue("res://donnees/tenues/boxeur.tres")
	joueur.combat.equiper_arme(load("res://donnees/armes/taijutsu.tres") as Arme)
	_placer_le_heros(Vector3(-0.6, 0.0, 1.0), Vector3(0.6, 0.0, -0.6))
	_poser("squelette", Vector3(0.6, 0.0, -0.6), 30.0)
	for place: Vector3 in [Vector3(-3.0, 0.0, -2.5), Vector3(3.6, 0.0, -2.0), Vector3(0.6, 0.0, -4.0)]:
		_poser("squelette", place)
	await _images(50)
	sujet = centre + Vector3(0.6, 0.0, -0.6)
	hauteur_sujet = 1.7
	_frapper("taijutsu/uppercut_celeste")
	var tours := 0
	while joueur.combat.etat != CombatJoueur.Etat.ACTIVE and tours < 120:
		await _images(1)
		tours += 1
	await _images(15)


func _scene_loup_garou() -> void:
	_placer_le_heros(Vector3(-1.6, 0.0, 3.2), Vector3(0.0, 0.0, -2.0))
	var loup := _poser("loup_garou", Vector3(0.4, 0.0, -1.8), 5.0) as Boss
	_poser("loup_glaces", Vector3(-4.2, 0.0, -2.8))
	_poser("loup_glaces", Vector3(4.6, 0.0, -3.0))
	await _images(60)
	sujet = loup.global_position
	hauteur_sujet = 1.9
	_attaquer(loup, loup.attaque_charge)
	await _attendre_le_coup(loup, 13)
	pose_finale = func() -> void: joueur.modele_anime.figer(POSE_EPEE, 0.3, 30.0)


func _scene_tempete_de_fuego() -> void:
	_placer_le_heros(Vector3(-1.8, 0.0, 4.2), Vector3(0.4, 0.0, -1.6))
	var troupe: Array[Vector3] = [Vector3(-2.0, 0.0, -1.0), Vector3(2.8, 0.0, -0.8),
		Vector3(-0.8, 0.0, -4.0), Vector3(2.4, 0.0, -3.8)]
	for place in troupe:
		_poser("loup_glaces", place, 20.0)
	await _images(40)
	sujet = centre + Vector3(0.4, 0.0, -1.6)
	hauteur_sujet = 2.0
	_donner("tempete_de_fuego")
	_donner("tempete_de_fuego_2")
	var reaction := TEMPETE
	var tornade := reaction.scene_effet.instantiate() as TornadeFeu
	tornade.preparer(joueur, 7.0, 20.0, BRULURE, 1.6)
	joueur.get_parent().add_child(tornade)
	tornade.global_position = sujet
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		(noeud as Ennemi).statuts.appliquer(BRULURE, joueur, null, 6)
	await _images(45)
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var loup := noeud as Ennemi
		var sens := loup.global_position - sujet
		ProjectionEnnemi.projeter(loup, Vector3(sens.x, 0.0, sens.z).normalized(), 4.0, joueur)
	await _images(9)
	pose_finale = func() -> void: joueur.modele_anime.figer(POSE_EPEE, 0.5, 30.0)


func _scene_blaster() -> void:
	_placer_le_heros(Vector3(-2.0, 0.0, 3.6), Vector3(0.8, 0.0, -3.2))
	for i in 5:
		var place := Vector3(-0.9, 0.0, 0.9).lerp(Vector3(1.4, 0.0, -4.6), i / 4.0)
		_poser("squelette", place + Vector3(0.35 * (-1.0 if i % 2 == 0 else 1.0), 0.0, 0.0), 30.0)
	_poser("necromancien", Vector3(-3.4, 0.0, -3.4), 5.0)
	_donner("blaster")
	await _images(50)
	sujet = centre + Vector3(0.6, 0.0, -2.6)
	var plasma := EtatPlasma.de(joueur)
	plasma.gagner_charge(5)
	await _images(25)
	_frapper("epee/coup_bondissant")
	var tours := 0
	while joueur.combat.etat != CombatJoueur.Etat.ACTIVE and tours < 120:
		await _images(1)
		tours += 1
	plasma._tirer_rayon()
	await _images(12)


func _scene_kirin() -> void:
	_placer_le_heros(Vector3(-1.4, 0.0, 3.0), Vector3(0.8, 0.0, -2.0))
	for place: Vector3 in [Vector3(0.8, 0.0, -2.0), Vector3(-0.6, 0.0, -3.2), Vector3(2.4, 0.0, -2.8),
		Vector3(1.4, 0.0, -0.4), Vector3(-2.6, 0.0, -1.6)]:
		_poser("squelette", place, 30.0)
	_donner("kirin")
	_donner("kirin_2")
	await _images(50)
	sujet = centre + Vector3(0.8, 0.0, -2.0)
	hauteur_sujet = 2.0
	var nuage := NuageKirin.de(joueur)
	nuage._commencer_formation()
	await _images(50)
	nuage.orbes = nuage.reglages.orbes_max
	nuage._commencer_la_pluie()
	await _images(40)
	_frapper("epee/demi_lune")
	await _images(4)
	nuage._foudroyer()
	await _images(6)


func _scene_soleil() -> void:
	_placer_le_heros(Vector3(-0.6, 0.0, 2.6), Vector3(0.6, 0.0, -3.0))
	for i in 7:
		var angle := PI + PI * i / 6.0
		_poser("squelette", Vector3(cos(angle) * 4.0, 0.0, -1.5 + sin(angle) * 2.6), 30.0)
	await _images(50)
	sujet = centre + Vector3(0.0, 0.0, -1.0)
	hauteur_sujet = 4.0
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		(noeud as Ennemi).statuts.appliquer(BRULURE, joueur, null, 7)
	_lancer_le_sort("embrasement_3")
	await _images(145)


func _scene_roi_des_cendres() -> void:
	_placer_le_heros(Vector3(-1.4, 0.0, 3.4), Vector3(0.4, 0.0, -1.6))
	var roi := _poser("roi_cendres", Vector3(0.4, 0.0, -1.4), 5.0) as RoiDesCendres
	await _images(60)
	sujet = roi.global_position
	hauteur_sujet = 2.0
	_attaquer(roi, roi.attaque_meteores)
	# On attend qu'un météore approche du sol ; le Roi brandit son marteau au ciel.
	var tours := 0
	while _meteores_en_l_air() < 1 and tours < 300:
		await _images(1)
		tours += 1
	pose_finale = func() -> void:
		roi.modele_anime.figer("Cheer", 0.2, 30.0)
		joueur.modele_anime.figer(POSE_EPEE, 0.3, 30.0)


func _meteores_en_l_air() -> int:
	var nombre := 0
	for noeud in joueur.get_parent().find_children("*", "Node3D", true, false):
		var meteore := noeud as MeteoreVolcan
		if meteore != null and meteore.boule.visible and meteore.boule.position.y < 5.5:
			nombre += 1
	return nombre


func _scene_ruee_d_orage() -> void:
	_placer_le_heros(Vector3(-2.6, 0.0, 4.4), Vector3(0.8, 0.0, -2.6))
	for place: Vector3 in [Vector3(-0.6, 0.0, 0.7), Vector3(0.9, 0.0, -2.6), Vector3(2.6, 0.0, -1.4),
		Vector3(-1.6, 0.0, -2.2)]:
		_poser("squelette_calcine", place, 30.0)
	_poser("titan_magma", Vector3(3.4, 0.0, -4.2), 5.0)
	await _images(50)
	sujet = centre + Vector3(0.6, 0.0, -1.8)
	_lancer_le_sort("ruee_orage_3")
	await _images(13)


# --- Un effet, de son début à sa fin (--effets) -------------------------------------------

func _suivre_un_effet(nom: String) -> void:
	await _preparer_la_salle("clocher_brise")
	_placer_le_heros(Vector3(0.0, 0.0, 3.4), Vector3(0.0, 0.0, -2.0))
	for place: Vector3 in [Vector3(0.0, 0.0, -1.4), Vector3(-1.8, 0.0, -2.4), Vector3(1.9, 0.0, -2.2)]:
		_poser("squelette", place, 60.0)
	_donner("blaster")
	_donner("kirin")
	await _images(50)
	var tornade: TornadeFeu = null
	match nom:
		"tempete_de_fuego":
			var reaction := TEMPETE
			tornade = reaction.scene_effet.instantiate() as TornadeFeu
			tornade.preparer(joueur, 3.0, 1.0, BRULURE, 1.3)
			joueur.get_parent().add_child(tornade)
			tornade.global_position = centre + Vector3(0.0, 0.0, -1.4)
		"blaster":
			EtatPlasma.de(joueur)._tirer_rayon()
		"kirin":
			var nuage := NuageKirin.de(joueur)
			nuage._commencer_formation()
			nuage.orbes = nuage.reglages.orbes_max
			nuage._commencer_la_pluie()
			await _images(60)
			nuage._foudroyer()
	var avant := 0
	for moment: int in EFFETS[nom]:
		await _images(moment - avant)
		avant = moment
		# La tornade glisse : le sol fendu doit rester là où elle est née.
		if tornade != null and moment == 60:
			tornade.recul = Vector3(9.0, 0.0, 0.0)
		get_tree().paused = true
		_cacher_les_textes(get_tree().root)
		await _prendre("effet-%s-%03d" % [nom, moment], TAILLE_ESSAI, "jeu", [])
		var dessins := RenderingServer.viewport_get_render_info(vue.get_viewport_rid(),
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE,
			RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		print("MESURE effet %s image %d : %d dessins" % [nom, moment, dessins])
		get_tree().paused = false


# --- La photo ---------------------------------------------------------------------------

# Tout se fige (la pause du jeu), les textes et les barres disparaissent, puis les photos.
func _photographier(numero: int, nom: String) -> void:
	if pose_finale.is_valid():
		pose_finale.call()
	get_tree().paused = true
	Engine.time_scale = 1.0
	_cacher_les_textes(get_tree().root)
	_oter_les_eclats()
	# Les grosses feuilles des Ruines passent juste devant l'objectif.
	if numero == 0:
		for feuilles in partie.salle_actuelle.find_children("*", "CPUParticles3D", true, false):
			if feuilles is ParticulesAmbiance:
				(feuilles as Node3D).visible = false
	_peindre_le_ciel(CIELS[numero])
	var racine := "%d-%s" % [numero, nom]
	var cadre: Array = CADRES[nom]
	if OS.get_cmdline_user_args().has("--angles"):
		for angle in ["derriere", "contre_plongee", "cote", "haut"]:
			await _prendre(racine + "-" + angle, TAILLE_ESSAI, angle, cadre)
			await _prendre(racine + "-" + angle + "-l", Vector2i(TAILLE_ESSAI.y, TAILLE_ESSAI.x),
				angle, cadre)
	else:
		await _prendre(nom + "_debout", TAILLE, cadre[0], cadre)
		await _prendre(nom + "_couche", Vector2i(TAILLE.y, TAILLE.x), cadre[1], cadre)
	get_tree().paused = false
	await _images(2)


# Les personnages touchés à l'instant sont tout blancs (l'éclat du coup) : on rend leurs couleurs.
func _oter_les_eclats() -> void:
	if joueur.modele_anime != null:
		joueur.modele_anime.voiler(Color.TRANSPARENT)
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi != null and ennemi.modele_anime != null:
			ennemi.modele_anime.voiler(Color.TRANSPARENT)


func _affiner_les_contours() -> void:
	StyleToon.contour()
	StyleToon.contour_boite()
	for materiau: StandardMaterial3D in StyleToon._contours.values():
		materiau.grow_amount *= FINESSE_CONTOUR
	for epaisseur: float in StyleToon._contours_boite:
		(StyleToon._contours_boite[epaisseur] as ShaderMaterial).set_shader_parameter(
			"epaisseur", epaisseur * FINESSE_CONTOUR)


# Un dégradé (CIELS), peint à l'intérieur d'une très grande boule autour de la caméra.
func _peindre_le_ciel(couleurs: Array) -> void:
	if ciel == null:
		var forme := SphereMesh.new()
		forme.radius = 900.0
		forme.height = 1800.0
		var materiau := ShaderMaterial.new()
		materiau.shader = Shader.new()
		materiau.shader.code = CODE_CIEL
		ciel = MeshInstance3D.new()
		ciel.mesh = forme
		ciel.material_override = materiau
		ciel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ciel.top_level = true
		camera.add_child(ciel)
	var peinture := ciel.material_override as ShaderMaterial
	peinture.set_shader_parameter("horizon", couleurs[0])
	peinture.set_shader_parameter("haut", couleurs[1])


# Place la caméra : « derriere » l'épaule du héros, tout en bas (« contre_plongee »), de « cote »,
# ou de « haut ». Le héros est au premier plan, son sujet au milieu.
func _cadrer(angle: String, debout: bool, cadre: Array) -> void:
	var heros := joueur.global_position
	var vers := sujet - heros
	vers.y = 0.0
	var longueur := maxf(vers.length(), 2.5)
	vers = vers.normalized()
	var droite := vers.cross(Vector3.UP)
	var recul := (1.25 if debout else 1.0) * float(cadre[3] if debout else cadre[4])
	var milieu := heros.lerp(sujet, 0.55) + Vector3.UP * hauteur_sujet
	camera.fov = 58.0 if debout else 46.0
	match angle:
		"derriere":
			camera.position = heros - vers * 3.4 * recul + droite * 1.7 + Vector3.UP * 2.3
		"contre_plongee":
			camera.position = heros - vers * 2.2 * recul - droite * 1.5 + Vector3.UP * 0.45
			milieu += Vector3.UP * 0.5
		"cote":
			camera.position = heros.lerp(sujet, 0.5) + Vector3.UP * 1.8 \
				+ (droite - vers * 0.75).normalized() * (longueur * 0.9 + 3.6) \
				* recul * (1.08 if debout else 0.9)
		_:
			camera.position = heros - vers * 4.5 * recul + droite * 2.5 + Vector3.UP * 6.0
	camera.look_at(milieu, Vector3.UP)
	ciel.position = camera.position
	camera.rotate_object_local(Vector3.BACK, deg_to_rad(cadre[2]))


# (Angle « libre » : la caméra est déjà placée, voir PhotosTenues.)
func _prendre(nom: String, taille: Vector2i, angle: String, cadre: Array) -> void:
	if angle == "jeu":
		camera.global_transform = partie.camera.global_transform
		camera.fov = partie.camera.fov
	elif angle != "libre":
		_cadrer(angle, taille.y > taille.x, cadre)
	vue.size = taille * AGRANDI
	vue.world_3d = get_viewport().find_world_3d()
	camera.current = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for _i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := vue.get_texture().get_image()
	vue.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if image == null or image.is_empty():
		print("CAPTURE impossible : ", nom)
		return
	image.convert(Image.FORMAT_RGB8)
	image.resize(taille.x, taille.y, Image.INTERPOLATE_LANCZOS)
	var texte := Marshalls.raw_to_base64(image.save_jpg_to_buffer(QUALITE_JPG))
	print("CAPTURE_DEBUT ", nom)
	var place := 0
	while place < texte.length():
		print("CAPTURE_LIGNE ", texte.substr(place, LIGNE_CAPTURE))
		place += LIGNE_CAPTURE
	print("CAPTURE_FIN ", nom)


func _cacher_les_textes(noeud: Node) -> void:
	if noeud is Label3D or noeud is BarreVieEnnemi:
		(noeud as Node3D).visible = false
	for enfant in noeud.get_children():
		_cacher_les_textes(enfant)
