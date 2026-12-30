# cinematique_combinaison.gd
# LA SCÈNE D'UNE COMBINAISON ÉLÉMENTAIRE (étape 541, demande du 24/12/2026 : « que le jeu s'arrête
# le temps de l'animation »). Quand Kirin, le Plasma, le Supersub, le Typhon mystique, la Tempête
# de fuego ou un compagnon de l'Ébullition se déclenche, le héros fait un grand geste (animations
# de l'atelier 3D), réglé par une fiche SceneCombinaison (donnees/combinaisons/*.tres) :
# 1. L'APPROCHE (0,35 s) : TOUT LE JEU EST EN PAUSE ; la caméra s'approche et DESCEND (vu de dessus,
#    son casque cacherait le geste), la salle s'assombrit, il range ses armes et se tourne ;
# 2. LE GESTE (1,8 s) : il se charge, puis LE COUP (0,933 s) : un flash, deux ondes au sol, l'écran
#    tremble, et le nom de la combinaison traverse l'écran ;
# 3. LE RETOUR (0,35 s) : tout est rendu, et le héros ne peut pas être touché pendant 1 s.
# Même principe que ColereBoss (la colère des boss). Deux autres cas :
# - LE GESTE SEUL (fiche non cochée « à chaque fois », et déjà vue dans cette salle ; ou en coop, où
#   l'on ne peut pas figer les autres) : ni pause, ni caméra, ni titre ; il s'arrête dès que le
#   héros bouge ou attaque ;
# - rien du tout : le héros n'a pas été libre à temps.
# PLUSIEURS COMBINAISONS (étape 607, demande du 28/12/2026) : dès que le héros en a plus d'une,
# chacune ne joue sa scène qu'UNE FOIS PAR SALLE, et plus rien ensuite (pas même le geste seul).
# Étape 630 (demande du 30/12/2026 : « j'ai l'impression que c'est toujours la même animation ») :
# - chaque combinaison a sa caméra et son décor (la fiche, DecorCombinaison) en plus de son geste,
#   et la caméra vient plus près : ses auras et ses textes, qui le cachaient, sont cachés ;
# - LA FILE : une combinaison qui se déclenche pendant la scène d'une autre attend son tour. Avant,
#   sa scène était perdue : on voyait presque toujours celle de la combinaison la plus fréquente.
class_name CinematiqueCombinaison
extends Node3D

enum Etape { ATTENTE, APPROCHE, GESTE, RETOUR, FINIE, ATTENTE_GESTE_SEUL, GESTE_SEUL, FILE }

## Durées (s, temps réel). L'animation fait 1,8 s, son coup tombe à 0,933 s ; l'éclair de Kirin met
## 0,07 s à tomber : il part juste avant.
const DUREE_APPROCHE: float = 0.35
const DUREE_ANIMATION: float = 1.8
const MOMENT_DU_COUP: float = 0.933
const MOMENT_DE_LA_FOUDRE: float = 0.87
const DUREE_RETOUR: float = 0.35
## Le geste seul va plus vite, et n'attend pas longtemps que le héros soit libre.
const DUREE_GESTE_SEUL: float = 1.0
const ATTENTE_GESTE_SEUL: float = 1.2
## Salle finie : des cartes à choisir vont peut-être s'ouvrir ; on attend ce calme (s).
const CALME_SALLE_FINIE: float = 0.7
## Le ralenti du dernier coup, la fête du niveau, les cartes... ne comptent pas dans l'attente
## (étape 575 : la scène était perdue à chaque fin de salle) ; mais jamais plus que ça en tout (s).
const ATTENTE_TOTALE_MAX: float = 30.0
## Après cette attente (s), on n'attend plus le moment parfait : ni les petits ralentis des coups,
## ni les techniques intouchables, les pieds au sol (étape 584 : avec le Taijutsu, qui en enchaîne
## sans arrêt, la scène de The Lover était perdue une fois sur trois).
const PATIENCE: float = 1.2
## Le héros ne peut pas être touché pendant ce temps (s) quand le jeu repart.
const PROTECTION: float = 1.0
## Les scènes qui attendent leur tour (s de jeu, au plus), le calme (s) entre deux scènes, et le
## temps (s) pendant lequel une scène dans la file retient encore son effet (se_prepare).
const GROUPE_FILE: StringName = &"scenes_en_file"
const FILE_MAX: float = 12.0
const ECART_SCENES: float = 1.2
const FILE_RETIENT: float = 2.5
## La caméra (SceneCombinaison.zoom et descente) : sur un écran large, elle est déjà plus basse, et
## descend moins. Elle avance encore un peu pendant qu'il se charge, et recule au coup.
const PART_PAYSAGE: float = 0.6
const AVANCEE_CAMERA: float = 0.86
const RECUL_CAMERA: float = 1.08
## S'il y a un obstacle entre elle et lui : elle descend moins (parts essayées, dans l'ordre).
const PARTS_DESCENTE: Array[float] = [1.0, 0.65, 0.35]
const HAUTEUR_CAMERA: float = 0.9
const LUMIERE: float = 0.3
const TAILLE_ONDE: float = 8.0
const ECART_ONDES: float = 0.14
## La hauteur du titre sur l'écran (0 = en haut) : en bas, pour ne pas cacher le geste.
const HAUTEUR_TITRE: float = 0.74
## Au-dessus du HUD, sous le grand titre (TexteEcran : 5).
const COUCHE: int = 4
## « Mains nues » : cette arme cache l'épée ET le bouclier du modèle.
const SANS_ARME: String = "taijutsu"
# Un allié plus près que ça (m), à côté ou devant lui, est caché pendant la scène.
const DISTANCE_ALLIES: float = 2.6

# La scène du moment (une seule à la fois) : elle attend, ou se joue ; et la fin de la dernière.
static var active: CinematiqueCombinaison = null
static var fin_derniere: int = -100000

var fiche: SceneCombinaison = null
var joueur: Joueur = null
# Celui qui a un rôle dans la scène (le nuage de Kirin, un compagnon), ou null.
var acteur: Node3D = null
var etape: Etape = Etape.ATTENTE
# Le temps passé à attendre (s du jeu, sans les pauses), et depuis quand rien d'autre ne se passe.
var attente: float = 0.0
var attente_totale: float = 0.0
var calme: float = 0.0
# La salle où elle s'est déclenchée : ailleurs, la scène n'a plus de sens (sauf une arrivée).
var lieu_de_depart: int = 0
var reste_geste: float = DUREE_GESTE_SEUL
var modele: ModeleAnime = null
var angle_avant: float = 0.0
var point_camera := Node3D.new()
var ecran: CanvasLayer = null
var flash: ColorRect = null
var etincelles: CPUParticles3D = null
var decor: DecorCombinaison = null
var fichiers_du_decor: Array[Resource] = []
# Ce que la scène cache (les chiffres en vol, un allié devant lui), remontré à la fin.
var chiffres_caches: Array[Node3D] = []
# La caméra, et ses réglages d'avant (rendus à la fin).
var camera: CameraSuiveuse = null
var mode_camera: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var zoom_avant: float = 1.0
var penchant_avant: float = 0.0
var point_avant: Node3D = null
var assombrie: bool = false


## La combinaison de cette fiche vient de se déclencher. Appelée par son effet (NuageKirin...).
static func declencher(le_joueur: Joueur, la_fiche: SceneCombinaison,
		son_acteur: Node3D = null) -> void:
	if la_fiche == null or not is_instance_valid(le_joueur) or le_joueur.est_mort:
		return
	var son_modele := le_joueur.modele_anime
	if son_modele == null or not son_modele.a_l_animation(la_fiche.animation):
		return
	# Étape 607 : le héros a plusieurs combinaisons, et celle-ci a déjà eu sa scène dans cette salle.
	if _deja_vue(le_joueur, _cle_combinaison(la_fiche)) and _combinaisons_du_heros(le_joueur) > 1:
		return
	var geste_seul := Reseau.en_coop() \
		or (not la_fiche.a_chaque_fois and _deja_vue(le_joueur, _cle(la_fiche)))
	var occupe := is_instance_valid(active)
	if occupe and (geste_seul or _attend_deja(le_joueur, _cle_combinaison(la_fiche))):
		return
	var scene := CinematiqueCombinaison.new()
	scene.fiche = la_fiche
	scene.joueur = le_joueur
	scene.acteur = son_acteur
	if geste_seul:
		scene.etape = Etape.ATTENTE_GESTE_SEUL
	elif occupe:
		scene.etape = Etape.FILE
		scene.add_to_group(GROUPE_FILE)
	else:
		active = scene
	le_joueur.add_child(scene)


# Cette combinaison a-t-elle déjà une scène en cours, ou dans la file ?
static func _attend_deja(le_joueur: Joueur, cle: StringName) -> bool:
	if _cle_combinaison(active.fiche) == cle:
		return true
	for noeud in le_joueur.get_tree().get_nodes_in_group(GROUPE_FILE):
		if _cle_combinaison((noeud as CinematiqueCombinaison).fiche) == cle:
			return true
	return false


## Vrai si la scène de cette fiche va commencer d'un instant à l'autre (l'ange retient sa flèche).
static func se_prepare(la_fiche: SceneCombinaison) -> bool:
	if not is_instance_valid(active):
		return false
	if active.fiche == la_fiche and active.etape == Etape.ATTENTE:
		return true
	for noeud in active.get_tree().get_nodes_in_group(GROUPE_FILE):
		var scene := noeud as CinematiqueCombinaison
		if scene.fiche == la_fiche and scene.attente < FILE_RETIENT:
			return true
	return false


# Combien de combinaisons élémentaires le héros a-t-il ? (Celles dont il a pris au moins une carte.)
static func _combinaisons_du_heros(le_joueur: Joueur) -> int:
	var combinaisons: Array[Element] = []
	for pris in le_joueur.bonus_obtenus:
		var element := pris.element_du_bonus()
		if element != null and not element.composants.is_empty() and not element in combinaisons:
			combinaisons.append(element)
	return combinaisons.size()


func _ready() -> void:
	point_camera.position = Vector3.UP * HAUTEUR_CAMERA
	add_child(point_camera)
	lieu_de_depart = _lieu(joueur)
	if etape == Etape.ATTENTE:
		process_mode = Node.PROCESS_MODE_ALWAYS
		if fiche.role == SceneCombinaison.Role.ARRIVEE and is_instance_valid(acteur):
			acteur.visible = false


func _exit_tree() -> void:
	# Le héros disparaît en pleine scène (on quitte la partie...) : tout est rendu.
	_liberer()
	_montrer_l_acteur()
	if active == self:
		active = null
		fin_derniere = Time.get_ticks_msec()


func _process(delta: float) -> void:
	var reel := delta / maxf(Engine.time_scale, 0.01)
	match etape:
		Etape.FILE:
			_attendre_son_tour(delta)
		Etape.ATTENTE:
			_attendre(delta, reel)
		Etape.ATTENTE_GESTE_SEUL:
			_attendre_pour_le_geste(reel)
		Etape.GESTE_SEUL:
			_suivre_le_geste(delta)


# --- Avant la scène ------------------------------------------------------------------------

# Dans la file : la scène d'une autre combinaison se joue ; la sienne vient après un petit calme.
func _attendre_son_tour(delta: float) -> void:
	attente += delta
	if joueur.est_mort or attente > FILE_MAX or _lieu(joueur) != lieu_de_depart:
		queue_free()
		return
	if is_instance_valid(active) or Time.get_ticks_msec() - fin_derniere < ECART_SCENES * 1000.0:
		return
	active = self
	etape = Etape.ATTENTE
	attente = 0.0
	process_mode = Node.PROCESS_MODE_ALWAYS
	remove_from_group(GROUPE_FILE)


# (« attente » compte le temps du JEU : pendant la petite pause d'un coup, la technique du héros est
# presque arrêtée elle aussi, il ne faut pas que l'attente s'épuise pendant ce temps.)
func _attendre(delta: float, reel: float) -> void:
	if not is_instance_valid(joueur) or joueur.est_mort or attente > fiche.attente_max:
		queue_free()
		return
	if get_tree().paused:
		calme = 0.0
		return
	attente_totale += reel
	if fiche.role != SceneCombinaison.Role.ARRIVEE \
			and (attente_totale > ATTENTE_TOTALE_MAX or _lieu(joueur) != lieu_de_depart):
		queue_free()
		return
	if _autre_chose_se_passe():
		calme = 0.0
	else:
		calme += reel
		attente += delta
	if calme <= 0.0 or (_salle_finie() and calme < CALME_SALLE_FINIE):
		return
	if _heros_pret():
		_commencer()


# Un ralenti, des cartes qui vont s'ouvrir, l'entrée d'un boss, un changement de salle...
func _autre_chose_se_passe() -> bool:
	var ralenti := Engine.time_scale < 0.95 and (attente_totale < PATIENCE
		or Time.get_ticks_msec() < Ressenti.fin_ralenti_final)
	if ralenti or ColereBoss.en_cours or CartePostale.en_cours \
			or joueur.process_mode == Node.PROCESS_MODE_DISABLED:
		return true
	if joueur.experience.reserve > 0.0 and _salle_finie():
		return true
	var partie := get_tree().get_first_node_in_group(&"partie")
	if partie != null and partie.get("changement_en_cours") == true:
		return true
	var hud := get_tree().get_first_node_in_group(&"hud") as Hud
	return hud != null and (hud.choix_en_cours or hud.fete_en_cours or hud.niveaux_en_attente > 0
		or hud.generaux_en_attente > 0 or hud.cadeaux_en_attente > 0)


# Le combat est-il fini pour de bon ? (Entre deux vagues, non : la scène se joue tout de suite.
# Avant l'étape 575, elle attendait la vague suivante, et elle était perdue.)
func _salle_finie() -> bool:
	if get_tree().get_first_node_in_group(CombatJoueur.GROUPE_CIBLES) != null:
		return false
	var salle := get_tree().get_first_node_in_group(Salle.GROUPE) as Salle
	return salle == null or salle.type == null or salle.est_terminee


# Il a les pieds sur terre, et rien ne le tient (roulade, chute, sort qui le pilote, bond...).
func _heros_pret() -> bool:
	if not joueur.peut_agir() or joueur.combat.en_ombre \
			or joueur.combat.avancee_saut_perilleux() >= 0.0:
		return false
	if joueur.invulnerable and (attente_totale < PATIENCE or joueur.roulade.en_cours):
		return false
	var technique := joueur.combat.technique
	return not is_instance_valid(technique) or (technique.hauteur_du_heros() < 0.05
		and is_zero_approx(technique.tour_du_heros()))


# La salle (ou le lieu, dans la salle d'essai) de la dernière scène est notée sur le héros : une
# fois pour cette fiche, une fois pour sa combinaison (toutes ses fiches ensemble).
static func _cle(une_fiche: SceneCombinaison) -> StringName:
	return StringName("scene_" + une_fiche.resource_path.get_file().get_basename())


static func _cle_combinaison(une_fiche: SceneCombinaison) -> StringName:
	if une_fiche.combinaison.is_empty():
		return StringName("scene_de_" + une_fiche.resource_path.get_file().get_basename())
	return StringName("scene_de_" + une_fiche.combinaison)


static func _lieu(le_joueur: Joueur) -> int:
	var arbre := le_joueur.get_tree()
	var salle := arbre.get_first_node_in_group(Salle.GROUPE)
	if salle == null:
		salle = arbre.current_scene
	return salle.get_instance_id() if salle != null else 0


static func _deja_vue(le_joueur: Joueur, cle: StringName) -> bool:
	return int(le_joueur.get_meta(cle, -1)) == _lieu(le_joueur)


func _noter_la_scene() -> void:
	joueur.set_meta(_cle(fiche), _lieu(joueur))
	joueur.set_meta(_cle_combinaison(fiche), _lieu(joueur))


# --- 1. L'approche ---------------------------------------------------------------------------

func _commencer() -> void:
	etape = Etape.APPROCHE
	_noter_la_scene()
	get_tree().paused = true
	modele = joueur.modele_anime
	_preparer_le_heros()
	# (Les fichiers de son décor : maintenant, pendant que la caméra part, pas en plein geste.)
	for piece in fiche.pieces:
		if ResourceLoader.exists(piece.fichier):
			fichiers_du_decor.append(load(piece.fichier))
	_cacher_les_chiffres()
	_cacher_les_auras()
	_cacher_les_allies()
	_prendre_la_camera()
	if not ObscuriteSalle.est_assombrie(self):
		assombrie = true
		ObscuriteSalle.assombrir(self, LUMIERE, DUREE_APPROCHE)
	_creer_l_ecran()
	# La suite, au temps réel (un ralenti du jeu ne la ralentit pas).
	var suite := create_tween().set_ignore_time_scale(true)
	suite.tween_interval(DUREE_APPROCHE)
	suite.tween_callback(_faire_le_geste)
	if fiche.role == SceneCombinaison.Role.FOUDRE:
		suite.tween_interval(MOMENT_DE_LA_FOUDRE)
		suite.tween_callback(_faire_tomber_la_foudre)
		suite.tween_interval(MOMENT_DU_COUP - MOMENT_DE_LA_FOUDRE)
	else:
		suite.tween_interval(MOMENT_DU_COUP)
	suite.tween_callback(_frapper)
	suite.tween_interval(DUREE_ANIMATION - MOMENT_DU_COUP)
	suite.tween_callback(_revenir)
	suite.tween_interval(DUREE_RETOUR)
	suite.tween_callback(queue_free)


# Il range ses armes et se tourne vers la caméra (son dessin seulement : lui, il garde son
# orientation, et la retrouvera à la fin).
func _preparer_le_heros() -> void:
	modele.process_mode = Node.PROCESS_MODE_ALWAYS
	modele.montrer_objets(SANS_ARME)
	modele.voiler(Color.TRANSPARENT)
	modele.pivoter_en_avant(0.0, 0.0)
	modele.scale = modele.echelle_normale
	if modele.bras_en_arriere != null:
		modele.bras_en_arriere.suivre(1.0, false)
	angle_avant = modele.rotation.y
	# (La caméra est vers +Z : un demi-tour depuis « tout droit », et un peu de biais.)
	var voulu := PI + deg_to_rad(fiche.biais)
	var ecart := wrapf(voulu - joueur.global_rotation.y, -PI, PI)
	_tourner_le_modele(angle_avant + ecart, DUREE_APPROCHE)


func _tourner_le_modele(angle: float, duree: float) -> void:
	var animation := create_tween().set_ignore_time_scale(true)
	animation.tween_property(modele, "rotation:y", angle, duree) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# Les chiffres et les textes en vol resteraient figés devant lui : on les cache pendant la scène.
func _cacher_les_chiffres() -> void:
	for noeud in ChiffreDegats.en_vol:
		var chiffre := noeud as Node3D
		if is_instance_valid(chiffre) and chiffre.visible:
			chiffre.visible = false
			chiffres_caches.append(chiffre)


# Ses auras (l'état Plasma, la Surcharge...) et les textes au-dessus de lui cacheraient son geste.
func _cacher_les_auras() -> void:
	for actif: Statuts.StatutActif in joueur.statuts.actifs.values():
		for dessin: Variant in [actif.effet, actif.etiquette]:
			if is_instance_valid(dessin) and dessin is Node3D and (dessin as Node3D).visible:
				(dessin as Node3D).visible = false
				chiffres_caches.append(dessin as Node3D)


# Un allié collé à lui (Buddy, The Loved...) le cacherait : la caméra descend tout près. (Celui qui
# a un rôle dans la scène reste.)
func _cacher_les_allies() -> void:
	for noeud in get_tree().get_nodes_in_group(Ennemi.GROUPE_ALLIES):
		var allie := noeud as Node3D
		if allie == null or allie == acteur or not allie.visible:
			continue
		var ecart := allie.global_position - joueur.global_position
		if ecart.z > -0.8 and Vector2(ecart.x, ecart.z).length() < DISTANCE_ALLIES:
			allie.visible = false
			chiffres_caches.append(allie)


func _prendre_la_camera() -> void:
	camera = get_viewport().get_camera_3d() as CameraSuiveuse
	if camera == null:
		return
	mode_camera = camera.process_mode
	# Le zoom et le penchant où elle allait, pas ceux de cet instant.
	zoom_avant = camera.zoom_voulu
	penchant_avant = camera.penchant_voulu
	point_avant = camera.point_suivi
	camera.process_mode = Node.PROCESS_MODE_ALWAYS
	camera.point_suivi = point_camera
	CameraSuiveuse.zoomer(self, fiche.zoom, DUREE_APPROCHE)
	CameraSuiveuse.pencher(self, _descente_libre(), DUREE_APPROCHE)


# De combien elle peut descendre sans qu'un pilier ou un mur ne le cache.
func _descente_libre() -> float:
	var voulue := fiche.descente * (1.0 if Ecran.portrait else PART_PAYSAGE)
	for part in PARTS_DESCENTE:
		if _vue_degagee(voulue * part):
			return voulue * part
	return 0.0


func _vue_degagee(degres: float) -> bool:
	var depart := joueur.global_position + Vector3.UP * HAUTEUR_CAMERA
	var place := camera.decalage_droit.rotated(Vector3.RIGHT, -deg_to_rad(degres)) * fiche.zoom
	var requete := PhysicsRayQueryParameters3D.create(depart, depart + place)
	var exclus: Array[RID] = [joueur.get_rid()]
	for i in 12:
		requete.exclude = exclus
		var choc := get_world_3d().direct_space_state.intersect_ray(requete)
		if choc.is_empty():
			return true
		# (Le mur du bas de l'écran n'est qu'un muret : sa collision est haute, pas son dessin.)
		var corps := choc["collider"] as Node3D
		var muret := corps != null and corps.get_parent().name == &"Murs"
		if not muret and Projectile.est_un_obstacle(corps):
			return false
		exclus.append(choc["rid"])
	return true


# --- 2. Le geste -----------------------------------------------------------------------------

func _faire_le_geste() -> void:
	etape = Etape.GESTE
	modele.jouer_action(fiche.animation, DUREE_ANIMATION)
	_allumer_les_etincelles()
	decor = DecorCombinaison.monter(self, fiche, joueur.global_position)
	if camera != null:
		CameraSuiveuse.zoomer(self, fiche.zoom * AVANCEE_CAMERA, MOMENT_DU_COUP)


# Kirin : l'éclair tombe du nuage dans sa main, tendue vers le sol (pour l'image : aucun dégât).
func _faire_tomber_la_foudre() -> void:
	if not is_instance_valid(acteur):
		return
	var main := modele.place_de_la_main(joueur.global_position)
	NuageKirin.montrer_le_pilier_en_scene(joueur.get_parent(), acteur.global_position, main)


# LE COUP : le flash, les deux ondes, le tremblement, le titre.
func _frapper() -> void:
	_montrer_l_acteur()
	if etincelles != null:
		etincelles.emitting = false
	Ressenti.secouer(0.85)
	# (Court et léger : un flash trop fort cachait le geste, juste au moment du coup.)
	flash.color = Color(fiche.couleur.lightened(0.4), 0.42)
	var animation := create_tween().set_ignore_time_scale(true)
	animation.tween_property(flash, "color:a", 0.0, 0.2).set_ease(Tween.EASE_OUT)
	animation.parallel().tween_method(_faire_briller_le_heros, 0.6, 0.12, 0.5)
	if camera != null:
		CameraSuiveuse.zoomer(self, fiche.zoom * RECUL_CAMERA, 0.16)
	ColereBoss.poser_une_onde(self, fiche.couleur, TAILLE_ONDE, 0.0)
	ColereBoss.poser_une_onde(self, fiche.couleur_bis, TAILLE_ONDE * 0.8, ECART_ONDES)
	var titre := TexteEcran.titre(self, fiche.titre.to_upper(), fiche.phrase,
		fiche.couleur.lightened(0.15), 0.55, HAUTEUR_TITRE)
	if titre != null:
		titre.process_mode = Node.PROCESS_MODE_ALWAYS


# Il brille de la couleur de la combinaison (il se détache de la salle assombrie).
func _faire_briller_le_heros(force: float) -> void:
	if is_instance_valid(modele):
		modele.voiler(Color(fiche.couleur.lightened(0.3), force))


# Un compagnon qui arrive apparaît au moment du coup, dans un éclat (ou dès que la scène s'arrête).
func _montrer_l_acteur() -> void:
	if fiche.role != SceneCombinaison.Role.ARRIVEE or not is_instance_valid(acteur) \
			or acteur.visible:
		return
	acteur.visible = true
	if etape != Etape.GESTE or not acteur.is_inside_tree():
		return
	var eclat := EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, joueur.get_parent(),
		acteur.global_position + Vector3.UP, 2.2, fiche.couleur)
	if eclat != null:
		eclat.process_mode = Node.PROCESS_MODE_ALWAYS


# --- 3. Le retour ------------------------------------------------------------------------------

func _revenir() -> void:
	etape = Etape.RETOUR
	_tourner_le_modele(angle_avant, DUREE_RETOUR)
	modele.arreter_action()
	modele.mettre_a_jour(0.0, 0.0)
	modele.voiler(Color.TRANSPARENT)
	if decor != null:
		decor.replier(DUREE_RETOUR)
	_rendre_ses_armes()
	_rendre_la_camera(DUREE_RETOUR)
	_rendre_la_lumiere(DUREE_RETOUR)


# Rend tout ce que la scène a pris, et remet le jeu en marche (ne fait rien si elle n'a pas
# commencé, ni la 2e fois).
func _liberer() -> void:
	if not etape in [Etape.APPROCHE, Etape.GESTE, Etape.RETOUR]:
		return
	etape = Etape.FINIE
	_rendre_la_camera(0.0)
	_rendre_la_lumiere(0.0)
	if is_instance_valid(camera):
		camera.process_mode = mode_camera
	if is_instance_valid(modele):
		modele.process_mode = Node.PROCESS_MODE_INHERIT
		modele.rotation.y = angle_avant
		modele.arreter_action()
		_rendre_ses_armes()
	for chiffre in chiffres_caches:
		if is_instance_valid(chiffre):
			chiffre.visible = true
	joueur.protection_restante = maxf(joueur.protection_restante, PROTECTION)
	# (Un écran de choix s'est ouvert entre-temps ? Le jeu reste arrêté derrière lui.)
	var hud := get_tree().get_first_node_in_group(&"hud") as Hud
	get_tree().paused = hud != null and (hud.ecran_niveau.visible or hud.ecran_fin.visible)


func _rendre_ses_armes() -> void:
	var arme := joueur.combat.arme
	modele.montrer_objets(arme.identifiant if arme != null else "")


func _rendre_la_camera(duree: float) -> void:
	if not is_instance_valid(camera) or camera.point_suivi != point_camera:
		return
	camera.point_suivi = point_avant if is_instance_valid(point_avant) else null
	if camera.is_inside_tree():
		CameraSuiveuse.zoomer(camera, zoom_avant, duree)
		CameraSuiveuse.pencher(camera, penchant_avant, duree)


func _rendre_la_lumiere(duree: float) -> void:
	if not assombrie:
		return
	assombrie = false
	ObscuriteSalle.eclaircir(self, duree)


# --- Le geste seul ---------------------------------------------------------------------------

# Il finit d'abord son coup ou son sort ; s'il n'est jamais tranquille, tant pis pour le geste.
func _attendre_pour_le_geste(reel: float) -> void:
	attente += reel
	if attente > ATTENTE_GESTE_SEUL or joueur.est_mort:
		queue_free()
		return
	if not _heros_tranquille() or not joueur.modele_anime.action.is_empty():
		return
	etape = Etape.GESTE_SEUL
	_noter_la_scene()
	modele = joueur.modele_anime
	modele.jouer_action(fiche.animation, DUREE_GESTE_SEUL)
	Reseau.partager_geste(fiche.animation, 0.0, DUREE_GESTE_SEUL)


# Dès qu'il bouge ou qu'il attaque, le geste s'arrête (sinon il glisserait dans sa pose).
func _suivre_le_geste(delta: float) -> void:
	reste_geste -= delta
	if not is_instance_valid(modele) or modele.action != fiche.animation or reste_geste <= 0.0:
		queue_free()
	elif not _heros_tranquille():
		modele.arreter_action()
		queue_free()


func _heros_tranquille() -> bool:
	return joueur.peut_agir() and joueur.combat.etat == CombatJoueur.Etat.LIBRE \
		and Vector2(joueur.velocity.x, joueur.velocity.z).length() < 0.3


# --- Le décor de la scène ----------------------------------------------------------------------

func _creer_l_ecran() -> void:
	ecran = CanvasLayer.new()
	ecran.layer = COUCHE
	add_child(ecran)
	flash = ColorRect.new()
	flash.color = Color(fiche.couleur, 0.0)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ecran.add_child(flash)


# Des étincelles des deux couleurs, qui se ramassent sur lui pendant qu'il se charge.
func _allumer_les_etincelles() -> void:
	etincelles = CPUParticles3D.new()
	etincelles.amount = 40
	etincelles.lifetime = 0.55
	etincelles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	etincelles.emission_sphere_radius = 1.9
	etincelles.gravity = Vector3.ZERO
	etincelles.initial_velocity_min = 0.0
	etincelles.initial_velocity_max = 0.0
	etincelles.radial_accel_min = -13.0
	etincelles.radial_accel_max = -10.0
	etincelles.scale_amount_min = 0.5
	etincelles.scale_amount_max = 1.2
	etincelles.local_coords = true
	var couleurs := Gradient.new()
	couleurs.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	couleurs.offsets = PackedFloat32Array([0.0, 0.5])
	couleurs.colors = PackedColorArray(
		[fiche.couleur.lightened(0.25), fiche.couleur_bis.lightened(0.25)])
	etincelles.color_initial_ramp = couleurs
	var forme := QuadMesh.new()
	forme.size = Vector2.ONE * 0.15
	etincelles.mesh = forme
	var materiau := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(), Color.WHITE,
		true, true)
	materiau.vertex_color_use_as_albedo = true
	GardeMateriaux.garder(materiau)
	etincelles.material_override = materiau
	etincelles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	etincelles.position.y = 1.0
	add_child(etincelles)
