# marche_noir_boss.gd
# LE MARCHÉ NOIR (étape 407), le boss du CIRQUE DES CAUCHEMARS (étape 475, fiche
# donnees/salles/cirque/boss.tres), le dernier combat de la partie. On ne le combat que là : le duel
# d'avant (une salle proposée après 15 salles parfaites) a été retiré à l'étape 477.
# 15 600 PV tout rond (12 000, + 30 % à l'étape 577) : ils ne suivent pas la difficulté de la
# partie ; ses dégâts, si.
# Il fait des ACTIONS, l'une après l'autre (jamais deux fois la même d'affilée) :
# - le COMBO : 3 coups de dague, de près ;
# - la PIERRE TRAQUEUSE (PierreTraqueuse) : il la guide, immobile, et elle poursuit sa cible à
#   80 % de la vitesse maximale du héros. Touchée, la cible est PÉTRIFIÉE (ni la Substitution ni
#   le Bouclier d'Âme sœur ne l'évitent) : il lance aussitôt la RUÉE D'ORAGE sur elle, qui la
#   PROJETTE 12 m (poussée). Étape 414 : la ruée va TOUJOURS jusqu'à sa cible (plus de longueur
#   maximale ; il traverse les obstacles en éclair). Personne de touché après 2 s : des rochers
#   sortent devant le héros 3 s ;
# - la BOULE DE FEU niv. 3 : il s'envole (3,2 m) et LANCE 8 boules de feu depuis le ciel sur sa
#   cible, une toutes les 0,5 s (étape 414 : elles partent de lui, 30 % plus vite que celles du
#   héros) ; en l'air il est HORS D'ATTEINTE (étape 408). C'est aussi ce qu'il fait en premier ;
# - frapper un de ses MURS DE PIERRE (s'il y en a un) : le mur éclate en pierres vers le héros.
#   Mais une attaque CHARGÉE ou la SPÉCIALE du héros sur un de ses murs le RETOURNE contre lui :
#   les pierres partent vers lui (étape 412, MurPierre.retourner).
# Les sorts et le combo complet comptent chacun pour UNE action. Après 7 actions, il canalise
# KIRIN 2 pendant 10 s (KirinMarcheNoir) : des orbes d'eau rouges le rejoignent ; à 100, le héros
# est foudroyé (300 dégâts)... sauf s'il remplit la BARRE DE BREAK (3000 dégâts pendant la
# canalisation) : elle est brisée et il est étourdi 3 s tout rond. Pendant la canalisation, rien
# d'autre ne peut l'étourdir.
# À TOUT MOMENT : quand le héros lance un sort qui part en projectile, il fait sortir un MUR DE
# PIERRE de 3 m entre eux (MurPierre), qui arrête le projectile.
# LES PROJECTEURS du Cirque (étape 476) éclairent toujours le héros ; à la moitié de ses PV, il
# s'énerve (la cinématique de colère) et les garde pour lui jusqu'à la fin : + 30 % de dégâts pour
# celui qui a la lumière.
# MISE EN SCÈNE (étapes 409 et suivantes) : MiseEnSceneMarcheNoir, son nœud enfant (entrée en
# scène où tout se fige, yeux violets...).
# Jamais en coop (le Cirque n'y est pas proposé) ; un miroir ne pense pas, comme tout boss.
class_name MarcheNoirBoss
extends Boss

enum Action { COMBO, PIERRE, BOULE_DE_FEU, MUR }

## Le nombre d'actions entre deux Kirin (7 depuis l'étape 478, 4 avant).
const ACTIONS_AVANT_KIRIN: int = 7
const DUREE_ETOURDI_BREAK: float = 3.0
const COULEUR_TEXTE := Color(0.75, 0.45, 1.0)
const COULEUR_ORAGE := Color(0.45, 0.75, 1.0)
## Il marche ce temps (s) entre deux actions.
const PAUSE_MIN: float = 0.5
const PAUSE_MAX: float = 1.1
## Trop longtemps sans pouvoir donner son combo (le héros fuit) : il change d'action.
const APPROCHE_MAX: float = 3.5
## Son arène est grande (étape 475). Plus loin que cette distance (m) du héros, il s'approche avant
## d'agir (APPROCHE_MAX secondes au plus) : il reste ainsi à l'écran, même sur un téléphone tenu
## debout.
const DISTANCE_POUR_AGIR: float = 7.0
## Il se place à cette distance (m) derrière son mur avant de le frapper.
const RECUL_DEVANT_MUR: float = 1.3
## Le héros doit être au moins à cette distance (m) de plus que le mur pour qu'il le fasse sortir.
const MARGE_MUR_HEROS: float = 1.2
const MURS_MAX: int = 2
## Au-dessus de cette hauteur (m), il est hors d'atteinte (envol de la Boule de feu niv. 3).
const HAUTEUR_HORS_D_ATTEINTE: float = 1.0
## « Hors d'atteinte » s'écrit au plus une fois par tant de secondes.
const PAUSE_MESSAGE_AIR: float = 0.7
## Vitesse (m/s) à laquelle il s'élève et se pose.
const VITESSE_VOL: float = 4.0
## Bras levés pendant l'envol (redemandés à chaque image) : il les baisse ce temps (s) après.
const DUREE_BRAS_LEVES: float = 0.25
## Le nom de son combo, écrit en grand au-dessus de lui (étape 410).
const NOM_COMBO: String = "Coupe-bourse"
## La ruée garde au moins ce temps (s) de phase active, et ne va pas plus vite que VITESSE_RUEE_MAX
## (m/s) : sur une longue ruée, il ne « saute » pas par-dessus sa cible entre deux images.
const DUREE_RUEE_MIN: float = 0.3
const VITESSE_RUEE_MAX: float = 50.0
## Il s'arrête à cette distance (m) après sa cible, ou juste sur elle si ce point est hors du sol.
const DEPASSEMENT_RUEE: float = 1.5
## Après sa dernière boule de feu, il attend ce temps (s) en l'air avant de se poser.
const ATTENTE_APRES_DERNIER_TIR: float = 0.6
## Ses boules de feu partent à cette hauteur (m) au-dessus de ses pieds (de ses mains levées).
const HAUTEUR_TIR: float = 1.3

@export_group("Mise en scène")
## Son entrée en scène au début du combat (tout se fige 2,6 s : zoom, titre...).
@export var presentation: bool = true
@export_group("Combo")
## Les 3 coups de son combo, enchaînés.
@export var attaques_combo: Array[Attaque] = []
@export var distance_combo: float = 2.4
@export_group("Pierre traqueuse et Ruée d'orage")
## Il guide la pierre (sa phase active est coupée par la pierre : touchée ou disparue).
@export var attaque_pierre: Attaque
## La ruée sur la cible pétrifiée (une attaque de poussée, imparable ; sa « distance de poussée »
## règle la projection : 12 m).
@export var attaque_ruee_orage: Attaque
@export_group("Boule de feu niv. 3")
## L'envol (préparation) et les tirs (phase active) ; la récupération = il se pose.
@export var attaque_boule_de_feu: Attaque
## Chaque boule de feu qu'il lance de là-haut (sa scène de projectile, sa vitesse, son explosion,
## ses dégâts, son élément).
@export var attaque_tir: Attaque
@export var nombre_tirs: int = 8
@export var intervalle_tirs: float = 0.7
@export var hauteur_vol: float = 3.2
@export_group("Murs de pierre")
## Le coup sur son mur ; et chaque pierre qui en jaillit.
@export var attaque_frappe_mur: Attaque
@export var attaque_eclats_mur: Attaque
## Les pierres d'un de ses murs RETOURNÉ contre lui (attaque chargée ou spéciale du héros sur le
## mur, étape 412) : chacune, vers lui (ce sont les pierres du héros).
@export var attaque_eclats_retournes: Attaque
@export var scene_eclat_pierre: PackedScene
@export var nombre_eclats: int = 5
@export var distance_mur: float = 2.2
@export var recharge_mur: float = 2.5
@export var duree_mur: float = 8.0
@export_group("Kirin 2")
## La canalisation (sa phase active est coupée par le Kirin : foudroiement ou break).
@export var attaque_kirin: Attaque

var actions_faites: int = 0
var derniere_action: int = -1
var prochaine_action: int = Action.BOULE_DE_FEU
var temps_avant_action: float = 0.0
var temps_approche: float = 0.0
var temps_avant_mur: float = 0.0
var mur_vise: MurPierre = null
var pierre: PierreTraqueuse = null
var kirin: KirinMarcheNoir = null
var etourdi_force: float = 0.0
var vie_avant: float = 0.0
var tirs_restants: int = 0
var temps_avant_tir: float = 0.0
var hauteur_actuelle: float = 0.0
var temps_avant_message_air: float = 0.0
var direction_ruee_orage: Vector3 = Vector3.FORWARD
var cible_ruee: Node3D = null
# Pendant la ruée, il traverse les obstacles sur son chemin (exceptions de collision : le sol, lui,
# le porte toujours).
var obstacles_traverses: Array[PhysicsBody3D] = []
var lanceur_ecoute: LanceurSort = null
## Vrai pendant son entrée en scène : il attend (MiseEnSceneMarcheNoir).
var en_presentation: bool = false
# Sa colère attend qu'il ait fini son action ; et, une fois qu'il a rugi, la lumière est à lui.
var colere_en_attente: bool = false
var a_la_lumiere: bool = false
# Fabriquée dans _ready, pas ici : la partie crée parfois ce boss juste pour lire ses réglages, sans
# le poser dans le jeu. Sa mise en scène restait alors perdue en mémoire (étape 475).
var mise_en_scene: MiseEnSceneMarcheNoir = null


func _ready() -> void:
	super()
	add_to_group(BarreBoss.GROUPE)
	# Sa ruée change de longueur à chaque fois : il a sa propre copie de l'attaque.
	if attaque_ruee_orage != null:
		attaque_ruee_orage = attaque_ruee_orage.duplicate() as Attaque
	vie_avant = points_de_vie.actuels
	_ecouter_les_sorts.call_deferred()
	mise_en_scene = MiseEnSceneMarcheNoir.new()
	add_child(mise_en_scene)
	# call_deferred : une fois posé à sa place (la salle le fait juste après add_child).
	if presentation and not miroir:
		mise_en_scene.presenter.call_deferred()
	else:
		mise_en_scene.allumer_les_yeux.call_deferred()


# Ses PV sont exactement ceux de sa fiche (15 600) : pas les + 20 % des autres boss.
func renforcer_vie(_facteur: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if miroir or etat == Etat.MORT:
		super(delta)
		return
	temps_avant_action = maxf(temps_avant_action - delta, 0.0)
	temps_avant_mur = maxf(temps_avant_mur - delta, 0.0)
	temps_avant_message_air = maxf(temps_avant_message_air - delta, 0.0)
	if etat == Etat.POURSUITE and not en_presentation:
		temps_approche += delta
	_tenir_l_etourdissement(delta)
	super(delta)
	if colere_en_attente:
		_s_enerver()
	_tirer_du_ciel(delta)
	_animer_le_vol(delta)
	_eclairs_de_ruee()


# --- Le choix des actions ------------------------------------------------------------------

func _choisir_attaque(distance: float) -> Attaque:
	if temps_avant_action > 0.0 or en_presentation or _doit_s_approcher(distance):
		return null
	if actions_faites >= ACTIONS_AVANT_KIRIN and attaque_kirin != null:
		actions_faites = 0
		mise_en_scene.nommer(attaque_kirin.nom + " !", KirinMarcheNoir.COULEUR_ORBE)
		return attaque_kirin
	match prochaine_action:
		Action.COMBO:
			if distance <= distance_combo and not attaques_combo.is_empty():
				return _debuter(attaques_combo[0])
			if temps_approche > APPROCHE_MAX:
				prochaine_action = _tirer_action(true)
		Action.PIERRE:
			return _debuter(attaque_pierre)
		Action.BOULE_DE_FEU:
			return _debuter(attaque_boule_de_feu)
	return null


# Trop loin du héros, il marche d'abord vers lui (étape 475).
func _doit_s_approcher(distance: float) -> bool:
	return distance > DISTANCE_POUR_AGIR and temps_approche <= APPROCHE_MAX


# Une action commence : elle compte (le Kirin vient après 7).
func _debuter(attaque_choisie: Attaque) -> Attaque:
	if attaque_choisie == null:
		prochaine_action = _tirer_action(false)
		return null
	actions_faites += 1
	derniere_action = prochaine_action
	prochaine_action = -1
	# Son nom s'écrit en grand au-dessus de lui (le combo entier n'a qu'un nom).
	var titre := NOM_COMBO if attaque_choisie in attaques_combo else attaque_choisie.nom
	mise_en_scene.nommer(titre + " !", attaque_choisie.couleur)
	return attaque_choisie


# La prochaine action, au hasard, jamais la même que la dernière. Frapper un mur passe en
# priorité quand il y en a un. « de_loin » : seulement ce qui se fait à distance.
func _tirer_action(de_loin: bool) -> int:
	temps_approche = 0.0
	mur_vise = _mur_le_plus_proche()
	if mur_vise != null and derniere_action != Action.MUR and randf() < 0.6:
		return Action.MUR
	var possibles: Array[int] = [Action.PIERRE, Action.BOULE_DE_FEU]
	if not de_loin:
		possibles.append(Action.COMBO)
	if mur_vise != null:
		possibles.append(Action.MUR)
	possibles.erase(derniere_action)
	return possibles.pick_random()


# Vers son mur pour le frapper ; sinon il poursuit sa cible normalement (et le Kirin passe
# avant le mur quand ses 7 actions sont faites).
func _poursuivre(delta: float) -> Vector3:
	# Pendant son entrée en scène, il attend, tourné vers sa cible.
	if en_presentation:
		if cible != null:
			var vers_cible := cible.global_position - global_position
			vers_cible.y = 0.0
			if vers_cible.length() > 0.01:
				_regarder_vers(vers_cible.normalized())
		return Vector3.ZERO
	if prochaine_action != Action.MUR or actions_faites >= ACTIONS_AVANT_KIRIN:
		return super(delta)
	if not is_instance_valid(mur_vise) or mur_vise.tombe:
		mur_vise = null
		prochaine_action = _tirer_action(false)
		return Vector3.ZERO
	var point := mur_vise.global_position - mur_vise.global_transform.basis.z * RECUL_DEVANT_MUR
	var ecart := point - global_position
	ecart.y = 0.0
	if ecart.length() <= 0.6 or temps_approche > APPROCHE_MAX:
		if temps_avant_action > 0.0:
			return Vector3.ZERO
		var vers_mur := mur_vise.global_position - global_position
		vers_mur.y = 0.0
		if vers_mur.length() > 0.01:
			_regarder_vers(vers_mur.normalized())
		attaque_en_cours = _debuter(attaque_frappe_mur)
		if attaque_en_cours != null:
			_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	var direction := direction_vers(point, delta)
	if direction.length() > 0.01:
		_regarder_vers(direction)
	return direction * vitesse


func _mur_le_plus_proche() -> MurPierre:
	var meilleur: MurPierre = null
	var meilleure_distance := INF
	for noeud in get_tree().get_nodes_in_group(MurPierre.GROUPE):
		var mur := noeud as MurPierre
		if mur == null or mur.tombe or mur.source != self:
			continue
		var distance := mur.global_position.distance_to(global_position)
		if distance < meilleure_distance:
			meilleure_distance = distance
			meilleur = mur
	return meilleur


# --- Le déroulé des attaques ----------------------------------------------------------------

func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_pierre:
		_lancer_la_pierre()
	elif attaque_en_cours == attaque_boule_de_feu:
		tirs_restants = nombre_tirs
		temps_avant_tir = 0.0
	elif attaque_en_cours == attaque_frappe_mur:
		if is_instance_valid(mur_vise):
			mur_vise.eclater(attaque_eclats_mur, scene_eclat_pierre, nombre_eclats, cible)
		mur_vise = null
	elif attaque_en_cours == attaque_kirin:
		_canaliser_kirin()
	elif attaque_en_cours == attaque_ruee_orage:
		if is_instance_valid(cible_ruee):
			add_collision_exception_with(cible_ruee)
		# Un éclair : rien ne l'arrête jusqu'à sa cible (ni mur, ni pilier, ni rocher).
		_traverser_les_obstacles(attaque_ruee_orage.avancee)
	else:
		super()


# Seuls le combo et la ruée frappent autour de lui.
func _toucher_les_cibles() -> void:
	if not (attaque_en_cours in attaques_combo or attaque_en_cours == attaque_ruee_orage):
		return
	super()
	# La cible pétrifiée est libérée par la ruée : elle part, projetée.
	if attaque_en_cours == attaque_ruee_orage:
		for touche in cibles_touchees:
			var ses_statuts := touche.get("statuts") as Statuts
			if ses_statuts != null:
				ses_statuts.retirer(PierreTraqueuse.STATUT_PETRIFIE.tag)


func _changer_etat(nouvel_etat: Etat) -> void:
	# Pendant la canalisation de Kirin, rien ne l'étourdit (seule la barre de break l'arrête).
	if nouvel_etat == Etat.ETOURDI and _canalise():
		return
	# Le combo : un coup fini, le suivant se prépare aussitôt.
	var index := attaques_combo.find(attaque_en_cours)
	if etat == Etat.ACTIVE and nouvel_etat == Etat.RECUPERATION and index >= 0 \
		and index < attaques_combo.size() - 1:
		attaque_en_cours = attaques_combo[index + 1]
		super(Etat.PREPARATION)
		return
	_quitter_l_action(nouvel_etat)
	super(nouvel_etat)
	# De retour à la poursuite : il marche un instant avant sa prochaine action.
	if nouvel_etat == Etat.POURSUITE:
		if prochaine_action < 0:
			prochaine_action = _tirer_action(false)
		temps_avant_action = randf_range(PAUSE_MIN, PAUSE_MAX)


# Ce qui doit s'arrêter quand il quitte une attaque (vaincu, étourdi...). Rien quand une
# attaque commence (PREPARATION) ou passe à sa phase active.
func _quitter_l_action(nouvel_etat: Etat) -> void:
	if nouvel_etat == Etat.ACTIVE or nouvel_etat == Etat.PREPARATION:
		return
	for obstacle in obstacles_traverses:
		if is_instance_valid(obstacle):
			remove_collision_exception_with(obstacle)
	obstacles_traverses.clear()
	if attaque_en_cours == attaque_ruee_orage and is_instance_valid(cible_ruee):
		remove_collision_exception_with(cible_ruee)
		TraitLumineux.eclair(get_parent(), global_position + Vector3.UP,
			global_position - direction_ruee_orage * 3.0 + Vector3.UP, COULEUR_ORAGE)
		cible_ruee = null
	if attaque_en_cours == attaque_boule_de_feu:
		tirs_restants = 0
	if attaque_en_cours == attaque_kirin and is_instance_valid(kirin):
		kirin.queue_free()
		kirin = null


# Pendant la ruée, il garde sa ligne (il ne se tourne plus vers sa cible).
func _tourner_vers_cible(delta: float) -> void:
	if attaque_en_cours == attaque_ruee_orage and (etat == Etat.PREPARATION or etat == Etat.ACTIVE):
		_regarder_vers(direction_ruee_orage)
		return
	super(delta)


# Pas de zone au sol pour ce qui agit ailleurs (pierre, boules de feu, mur, Kirin).
func _mettre_a_jour_visuel() -> void:
	super()
	var ailleurs := attaque_en_cours != null and attaque_en_cours in [
		attaque_pierre, attaque_boule_de_feu, attaque_frappe_mur, attaque_kirin
	]
	if ailleurs and (etat == Etat.PREPARATION or etat == Etat.ACTIVE):
		visuel_arc.cacher()


# --- La pierre traqueuse et la Ruée d'orage -------------------------------------------------

func _lancer_la_pierre() -> void:
	if cible == null:
		_changer_etat(Etat.RECUPERATION)
		return
	pierre = PierreTraqueuse.new()
	pierre.cible = cible
	pierre.source = self
	pierre.quand_touche = _quand_pierre_touche
	pierre.quand_finie = _quand_pierre_finie
	pierre.position = global_position + Vector3.UP * 1.6 + direction_regard() * 0.8
	get_parent().add_child(pierre)


# La pierre a pétrifié sa cible : la Ruée d'orage part sur elle (sauf s'il est étourdi).
func _quand_pierre_touche(touchee: Node3D) -> void:
	pierre = null
	if etat == Etat.MORT or etat == Etat.ETOURDI or not is_instance_valid(touchee):
		return
	cible_ruee = touchee
	var vers := touchee.global_position - global_position
	vers.y = 0.0
	direction_ruee_orage = vers.normalized() if vers.length() > 0.01 else direction_regard()
	# Étape 414 : il fonce TOUJOURS jusqu'à sa cible, aussi loin soit-elle (il traverse les
	# obstacles), et un peu au-delà si ce point est sur le sol (sinon il s'arrête sur elle).
	var longueur := maxf(vers.length() + DEPASSEMENT_RUEE, 2.0)
	var arrivee := global_position + direction_ruee_orage * longueur
	var au_sol := _au_sol_le_plus_proche(arrivee)
	if Vector2(au_sol.x - arrivee.x, au_sol.z - arrivee.z).length() > 0.3:
		longueur = maxf(vers.length(), 2.0)
	attaque_ruee_orage.avancee = longueur
	attaque_ruee_orage.duree_active = maxf(DUREE_RUEE_MIN, longueur / VITESSE_RUEE_MAX)
	_regarder_vers(direction_ruee_orage)
	TraitLumineux.tracer(get_parent(), global_position + Vector3.UP * 0.2,
		global_position + direction_ruee_orage * longueur + Vector3.UP * 0.2, COULEUR_ORAGE)
	mise_en_scene.nommer(attaque_ruee_orage.nom + " !", COULEUR_ORAGE)
	attaque_en_cours = attaque_ruee_orage
	_changer_etat(Etat.PREPARATION)


# Personne de pétrifié : il arrête de guider la pierre.
func _quand_pierre_finie() -> void:
	pierre = null
	if attaque_en_cours == attaque_pierre and etat == Etat.ACTIVE:
		_changer_etat(Etat.RECUPERATION)


# Les obstacles (murs, piliers, rochers...) sur le chemin de la ruée : il passe à travers. Trois
# rayons (au milieu et de chaque côté de son corps), jusqu'au bout de la ruée.
func _traverser_les_obstacles(longueur: float) -> void:
	var cote := direction_ruee_orage.cross(Vector3.UP).normalized() * 0.45
	var etat_physique := get_world_3d().direct_space_state
	for decalage: Vector3 in [Vector3.ZERO, cote, -cote]:
		var depart := global_position + Vector3.UP * 1.0 + decalage
		var requete := PhysicsRayQueryParameters3D.create(depart,
			depart + direction_ruee_orage * (longueur + 0.6))
		requete.exclude = [get_rid()]
		for essai in 8:
			var resultat := etat_physique.intersect_ray(requete)
			if resultat.is_empty():
				break
			var corps := resultat["collider"] as PhysicsBody3D
			if corps != null and Projectile.est_un_obstacle(corps) \
					and not corps in obstacles_traverses:
				add_collision_exception_with(corps)
				obstacles_traverses.append(corps)
			var exclus := requete.exclude
			exclus.append(resultat["rid"])
			requete.exclude = exclus


# Des éclairs bleus le suivent pendant sa ruée.
func _eclairs_de_ruee() -> void:
	if attaque_en_cours != attaque_ruee_orage or etat != Etat.ACTIVE or randf() > 0.35:
		return
	var depart := global_position + Vector3(randf_range(-0.5, 0.5), 1.0, randf_range(-0.5, 0.5))
	TraitLumineux.petit_eclair(get_parent(), depart, depart - direction_ruee_orage * 1.2,
		COULEUR_ORAGE)


# --- La Boule de feu niv. 3 -----------------------------------------------------------------

# En vol : il lance une boule de feu sur sa cible toutes les « intervalle_tirs » secondes (étape
# 414 : elle part de lui, de là-haut, et explose là où était sa cible ; un pilier l'arrête). Après
# la dernière, il se pose (sa phase active n'a pas de durée fixe : étape 408).
func _tirer_du_ciel(delta: float) -> void:
	if attaque_en_cours != attaque_boule_de_feu or etat != Etat.ACTIVE:
		return
	temps_avant_tir -= delta
	if temps_avant_tir > 0.0:
		return
	if tirs_restants <= 0:
		_changer_etat(Etat.RECUPERATION)
		return
	if cible == null:
		return
	tirs_restants -= 1
	temps_avant_tir = intervalle_tirs if tirs_restants > 0 else ATTENTE_APRES_DERNIER_TIR
	_lancer_une_boule_de_feu()


# Une boule de feu part de lui (là-haut) vers sa cible, à hauteur de poitrine : elle explose en
# arrivant, ou sur le premier qu'elle touche en chemin.
func _lancer_une_boule_de_feu() -> void:
	if attaque_tir == null or attaque_tir.scene_projectile == null:
		return
	var arrivee := cible.global_position + Vector3.UP * 1.0
	var depart := global_position + Vector3.UP * (hauteur_actuelle + HAUTEUR_TIR)
	var vers := arrivee - depart
	if Vector2(vers.x, vers.z).length() < 0.3:
		depart -= direction_regard() * 0.6
		vers = arrivee - depart
	depart += vers.normalized() * 0.6
	vers = arrivee - depart
	var projectile := attaque_tir.scene_projectile.instantiate() as Projectile
	projectile.attaque = attaque_tir
	projectile.source = self
	projectile.direction = vers.normalized()
	projectile.groupe_cibles = GROUPE_CIBLES
	projectile.portee_imposee = vers.length()
	projectile.explose_en_fin_de_course = true
	get_parent().add_child(projectile)
	projectile.global_position = depart
	projectile.reset_physics_interpolation()
	_regarder_vers(Vector3(vers.x, 0.0, vers.z).normalized())


# Il s'élève pendant l'envol, reste en l'air pendant les tirs, et se pose ensuite.
func _animer_le_vol(delta: float) -> void:
	var voulue := 0.0
	if attaque_en_cours == attaque_boule_de_feu and attaque_boule_de_feu != null:
		if etat == Etat.PREPARATION or etat == Etat.ACTIVE:
			voulue = hauteur_vol
	# Comme le héros avec la Boule de feu niv. 3 : les bras levés tant qu'il vole (animation
	# « bras levés » de l'atelier 3D, étape 423).
	if voulue > 0.0 and modele_anime != null:
		modele_anime.lever_les_bras(DUREE_BRAS_LEVES)
	if is_equal_approx(voulue, hauteur_actuelle):
		return
	hauteur_actuelle = move_toward(hauteur_actuelle, voulue, VITESSE_VOL * delta)
	corps.position.y = hauteur_corps + hauteur_actuelle
	if modele_anime != null:
		modele_anime.position.y = hauteur_actuelle
	# Les noms de ses statuts montent avec lui.
	statuts.position.y = hauteur_actuelle


# En l'air, il est hors d'atteinte : ni les coups, ni les tirs, ni les sorts ne le touchent.
func en_l_air() -> bool:
	return hauteur_actuelle > HAUTEUR_HORS_D_ATTEINTE


# Les projectiles et les attaques du héros le demandent avant de le viser.
func peut_etre_touche() -> bool:
	return super() and not en_l_air()


# Un coup qui l'atteint quand même (une explosion, un éclair...) passe sous lui.
func recevoir_coup(coup: Coup) -> void:
	if en_l_air():
		if temps_avant_message_air <= 0.0:
			temps_avant_message_air = PAUSE_MESSAGE_AIR
			ChiffreDegats.afficher_texte(self, "Hors d'atteinte", COULEUR_TEXTE)
		return
	super(coup)


# --- Kirin 2 et la barre de break -----------------------------------------------------------

func _canaliser_kirin() -> void:
	kirin = KirinMarcheNoir.new()
	kirin.source = self
	kirin.quand_brise = _quand_kirin_brise
	kirin.quand_finie = _quand_kirin_fini
	kirin.position = global_position
	get_parent().add_child(kirin)


func _canalise() -> bool:
	return attaque_en_cours == attaque_kirin and etat == Etat.ACTIVE and is_instance_valid(kirin)


func _quand_kirin_fini() -> void:
	kirin = null
	if attaque_en_cours == attaque_kirin and etat == Etat.ACTIVE:
		_changer_etat(Etat.RECUPERATION)


# La barre de break est pleine : il est étourdi 3 s tout rond.
func _quand_kirin_brise() -> void:
	kirin = null
	etourdi_force = DUREE_ETOURDI_BREAK
	_changer_etat(Etat.ETOURDI)
	ChiffreDegats.afficher_texte(self, "Étourdi !", COULEUR_TEXTE, 36)
	mise_en_scene.montrer_le_break()
	ProjectionEnnemi.faire_tomber(self)


# Sa barre de break, comme les autres boss (étape 573) ; sauf pendant Kirin : là, les dégâts
# comptent pour l'arrêter (KirinMarcheNoir a la sienne).
func barre_de_break_active() -> bool:
	return not _canalise()


func peut_etre_brise() -> bool:
	return super() and not _canalise() and not en_presentation


func tomber_brise(duree: float) -> void:
	etourdi_force = duree
	_changer_etat(Etat.ETOURDI)
	ProjectionEnnemi.faire_tomber(self)


# Étourdi par le BREAK, il peut être projeté ; pendant qu'il canalise Kirin, jamais (rien ne
# l'arrête).
func temps_etourdi() -> float:
	if _canalise():
		return 0.0
	return maxf(super(), etourdi_force)


func prolonger_l_etourdissement(secondes: float) -> void:
	super(secondes)
	if etourdi_force > 0.0:
		etourdi_force += secondes


# L'étourdissement du break dure exactement le temps voulu : ni moins (son compte est tenu à 0), ni
# plus (à la fin, les statuts qui l'immobilisent encore sont retirés).
func _tenir_l_etourdissement(delta: float) -> void:
	if etourdi_force <= 0.0:
		return
	etourdi_force -= delta
	if etourdi_force > 0.0:
		if etat == Etat.ETOURDI:
			temps_dans_etat = 0.0
		return
	for tag: StringName in statuts.actifs.keys():
		var actif := statuts.actifs[tag] as Statuts.StatutActif
		if actif != null and actif.statut.immobilise:
			statuts.retirer(tag)
	if etat == Etat.ETOURDI:
		temps_dans_etat = duree_etourdissement


# Ses PV baissent : pendant la canalisation, ces dégâts remplissent la barre de break.
func _quand_points_changent(actuels: float, maximum: float) -> void:
	super(actuels, maximum)
	if actuels < vie_avant and is_instance_valid(kirin):
		kirin.ajouter_degats(vie_avant - actuels)
	vie_avant = actuels


# --- La colère et les projecteurs du Cirque (étape 476) --------------------------------------

# En plein envol, en plein Kirin, étourdi... : il finit d'abord, puis il s'énerve.
func _s_enerver() -> void:
	colere_en_attente = etat != Etat.POURSUITE
	if not colere_en_attente:
		super()


# Il rugit : les projecteurs quittent le héros et se tournent vers lui, le jeu encore figé.
func montrer_la_colere() -> void:
	super()
	a_la_lumiere = true
	get_tree().call_group(TirageVedette.GROUPE, &"braquer", self)


## Qui les projecteurs suivent pendant son combat (demandé par TirageVedette) : le héros, puis
## lui-même dès qu'il s'est énervé.
func vedette_des_projecteurs() -> Node3D:
	if a_la_lumiere:
		return self
	return get_tree().get_first_node_in_group(GROUPE_CIBLES) as Node3D


# --- Les murs de pierre ---------------------------------------------------------------------

# Il guette les sorts du héros (le signal du lanceur de sorts).
func _ecouter_les_sorts() -> void:
	var joueur := get_tree().get_first_node_in_group(GROUPE_CIBLES) as Joueur
	if joueur == null or joueur.lanceur_sort == null:
		return
	lanceur_ecoute = joueur.lanceur_sort
	lanceur_ecoute.sort_lance.connect(_quand_sort_lance)


func _exit_tree() -> void:
	if is_instance_valid(lanceur_ecoute) and lanceur_ecoute.sort_lance.is_connected(_quand_sort_lance):
		lanceur_ecoute.sort_lance.disconnect(_quand_sort_lance)


# Un sort qui part en projectile : un mur de pierre sort du sol entre le héros et lui.
func _quand_sort_lance(sort: Sort) -> void:
	if etat == Etat.MORT or etat == Etat.ETOURDI or temps_avant_mur > 0.0:
		return
	if sort == null or sort.attaque == null or sort.attaque.scene_projectile == null \
		or sort.scene_effet != null:
		return
	if get_tree().get_nodes_in_group(MurPierre.GROUPE).size() >= MURS_MAX:
		return
	var joueur := lanceur_ecoute.joueur if is_instance_valid(lanceur_ecoute) else null
	if joueur == null:
		return
	var vers := joueur.global_position - global_position
	vers.y = 0.0
	if vers.length() < distance_mur + MARGE_MUR_HEROS:
		return
	temps_avant_mur = recharge_mur
	var mur := MurPierre.creer(get_parent(), global_position + vers.normalized() * distance_mur,
		vers.normalized(), self)
	if mur != null:
		mur.duree = duree_mur
		mur.attaque_retour = attaque_eclats_retournes
		mur.scene_pierre_retour = scene_eclat_pierre
		mise_en_scene.nommer("Mur de pierre !", MurPierre.COULEUR.lightened(0.3))


func _mourir() -> void:
	_quitter_l_action(Etat.MORT)
	hauteur_actuelle = 0.0
	corps.position.y = hauteur_corps
	if modele_anime != null:
		modele_anime.position.y = 0.0
	super()
