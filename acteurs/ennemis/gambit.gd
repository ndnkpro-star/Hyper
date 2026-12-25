# gambit.gd
# GAMBIT, LA BOÎTE AFFAMÉE (étape 527), 2e boss de l'Échiquier : une boîte d'échecs vivante, qui a
# avalé le Roi blanc. Ce fichier contient ses RÈGLES ; ce qu'on voit d'elle est dans CorpsGambit.
# - FERMÉE, elle est protégée (« Bloqué ») et elle BONDIT sur le héros (un cercle rouge montre où
#   elle retombe ; les pions qui sont dessous sont écrasés). Seul un gros coup (chargée, spéciale)
#   la FORCE : elle s'ouvre d'un coup, Groggy, à la merci du héros.
# - OUVERTE, on peut la frapper ; et de FACE, on touche le Roi qu'elle a avalé : dégâts × 2. Mais
#   c'est de face que sa LANGUE part : elle attrape le héros, le tire à elle, et elle MORD. Un pion
#   sur le chemin l'arrête : elle l'avale... et le recrache.
# - Elle CRACHE des pions géants : un vrai pion, noir puis blanc, sort de chacun.
# - Chacun son tour (TourDeJeu) : elle joue avec les noirs. Au tour des blancs, elle attend la
#   gueule ouverte : 2,5 s s'il n'y a pas de pion blanc debout, tout un tour s'il y en a un !
# - En COLÈRE : LE LIVRE. Au centre de la salle, elle s'ouvre tout à plat, et une page géante
#   s'abat sur une moitié du sol, puis sur l'autre (PageEchiquier) : il faut changer de côté.
class_name Gambit
extends Boss

enum Geste { AUCUN, BOND, LANGUE, MORSURE, CRACHAT, LIVRE }

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const COULEUR_BLOQUE := Color(1.0, 0.9, 0.55)
const COULEUR_ROI := Color(1.0, 0.85, 0.3)
const COULEUR_ZONE := Color(1.0, 0.27, 0.16)
const INTERVALLE_BLOQUE: float = 0.4
const INTERVALLE_ROI: float = 1.4
const DUREE_FORCEE: float = 3.0
const FACTEUR_ROI: float = 2.0
const RYTHME_COLERE: float = 1.15
## La moitié de sa largeur et de sa profondeur (m) ; ouverte à plat, elle est deux fois plus longue.
const DEMI := Vector2(3.8, 2.05)
const HAUTEUR_BOITE: float = 2.6
## Elle garde cette distance (m) avec les murs et avec le milieu des obstacles.
const MARGE_MUR: float = 3.1
const ECART_OBSTACLE: float = 3.9
const RAYON_TOUCHABLE: float = 2.7
const RAYON_TOUCHABLE_A_PLAT: float = 3.8
## Le temps (s) pour ouvrir ou fermer la gueule.
const DUREE_BOUCHE: float = 0.4
const HAUTEUR_BOND: float = 4.2
## La zone du bond et la direction de la langue se figent ce temps-là (s) avant de partir.
const VERROU_BOND: float = 0.6
const VERROU_LANGUE: float = 0.38
## La langue ramène le héros à cette distance (m) de son milieu.
const DISTANCE_BOUCHE: float = 3.3
## Le pion craché vole pendant ce temps (s) ; en colère, elle en crache trois.
const VOL_DU_PION: float = 1.05
const ECART_DES_CRACHATS: float = 0.24
const RECHARGE_LIVRE: float = 24.0
const AVANT_PREMIER_LIVRE: float = 2.0
## La 2e page tombe ce temps (s) après le début du livre ; l'annonce de chacune (s).
const DEUXIEME_PAGE: float = 3.4
const ANNONCES_PAGES: Array[float] = [3.0, 2.3]
# Elle « chauffe » un peu quand elle prépare un coup : pas trop, on doit voir ses cases.
const FORCE_ALERTE: float = 0.3

@export_group("Ses coups")
@export var attaque_bond: Attaque
@export var attaque_langue: Attaque
@export var attaque_morsure: Attaque
@export var attaque_crachat: Attaque
@export var attaque_livre: Attaque
## La page du livre (ses dégâts), et l'onde de son dernier bond en colère.
@export var attaque_page: Attaque
@export var attaque_onde_bond: Attaque
@export var scene_onde: PackedScene
@export var scene_pion: PackedScene
## Le rayon (m) du cercle de son bond.
@export var rayon_bond: float = 3.9
## Ses pions debout, au plus, dans chaque couleur : calme, puis en colère.
@export var pions_max: int = 1
@export var pions_max_colere: int = 2

## Elle a mangé le Roi blanc : elle joue avec les noirs.
var camp: int = Camp.NOIR
var geste: Geste = Geste.AUCUN
## La gueule ouverte : on peut la blesser.
var ouverte: bool = false
## Ce qu'elle va faire dans ce tour, dans l'ordre.
var programme: Array[Geste] = []
var temps_avant_coup: float = 0.5
var temps_avant_bloque: float = 0.0
var temps_avant_roi: float = 0.0
var temps_avant_livre: float = 0.0
var colere_en_attente: bool = false
# Le bond : d'où elle part, où elle retombe, sa hauteur (m) en ce moment.
var depart: Vector3 = Vector3.ZERO
var visee: Vector3 = Vector3.ZERO
var hauteur: float = 0.0
var zone: FrappePiece = null
# La langue : sa longueur atteinte (m, depuis le milieu de la boîte), qui elle a attrapé.
var longueur_langue: float = 0.0
var heros_attrape: bool = false
var pion_attrape: PionGladiateur = null
var bouche_pleine: bool = false
var camp_a_cracher: int = Camp.NOIR
# Le livre : le côté de la 1re page (1 = à droite), les pages déjà tournées.
var cote_du_livre: float = 1.0
var pages_tournees: int = 0
var centre_salle: Vector3 = Vector3.ZERO
var sol: Rect2 = Rect2()
var obstacles: Array[Vector3] = []
# Ceux qui sont dedans ou dessous : ils peuvent toujours sortir.
var dessous: Array[PhysicsBody3D] = []
var habit: CorpsGambit = null


func _ready() -> void:
	set_meta(Attaque.META_RAYON, RAYON_TOUCHABLE)
	super()
	# (Sa boîte de collision grandit quand elle s'ouvre à plat : sa forme est à elle.)
	collision.shape = collision.shape.duplicate() as Shape3D
	limites_salle = Salle.limites_du_sol(self, MARGE_MUR)
	limites_cherchees = true
	sol = Salle.limites_du_sol(self, 0.0)
	habit = CorpsGambit.new()
	habit.gambit = self
	add_child(habit)
	# (La salle la pose à sa place juste après son arrivée : on attend ce moment.)
	_reconnaitre_les_lieux.call_deferred()


func _reconnaitre_les_lieux() -> void:
	if not is_inside_tree():
		return
	centre_salle = global_position
	if sol.has_area():
		centre_salle = Vector3(sol.get_center().x, 0.0, sol.get_center().y)
	else:
		sol = Rect2(centre_salle.x - 13.0, centre_salle.z - 13.0, 26.0, 26.0)
	var groupe := get_parent().get_node_or_null(^"Obstacles")
	if groupe != null:
		for noeud in groupe.get_children():
			if noeud is StaticBody3D:
				obstacles.append((noeud as Node3D).global_position)
	# (Dans la salle d'essai, personne ne tient le sablier : elle apporte le sien.)
	if TourDeJeu.de(self) == null:
		add_child(TourDeJeu.new())


func _exit_tree() -> void:
	if is_instance_valid(pion_attrape):
		pion_attrape.queue_free()


# --- Fermée, ouverte ----------------------------------------------------------------------

## Fermée : rien ne passe, sauf un gros coup.
func est_protege() -> bool:
	return not ouverte and etat != Etat.MORT


## Forcée ou étourdie : à la merci du héros.
func est_tombee() -> bool:
	return etat == Etat.ETOURDI and statuts.est_immobilise()


func ouvrir() -> void:
	if ouverte:
		return
	ouverte = true
	habit.quand_elle_s_ouvre()


func fermer() -> void:
	if not ouverte:
		return
	ouverte = false
	habit.quand_elle_se_ferme()


func recevoir_coup(coup: Coup) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	if est_protege():
		if not coup.est_fort():
			_bloquer(coup)
			return
		_se_faire_forcer()
	super(coup)


func _bloquer(coup: Coup) -> void:
	SolMouvant.quand_coup_recu(global_position, coup)
	habit.sonner(0.35)
	if temps_avant_bloque > 0.0:
		return
	temps_avant_bloque = INTERVALLE_BLOQUE
	ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_BLOQUE)
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	ReactionCoup.etinceler(get_parent(), habit.milieu() - sens * DEMI.y, sens, coup.elements,
		COULEUR_BLOQUE)


# BREAK (étape 573) : elle retombe grande ouverte. (En plein bond, elle atterrit d'abord.)
func peut_etre_brise() -> bool:
	return super() and hauteur < 0.2


func tomber_brise(duree: float) -> void:
	ouvrir()
	statuts.appliquer(STATUT_GROGGY, null, null, 1, duree - STATUT_GROGGY.duree)
	_changer_etat(Etat.ETOURDI)


# Le fermoir saute : elle s'ouvre en grand, sonnée.
func _se_faire_forcer() -> void:
	ChiffreDegats.afficher_texte(self, "Forcée !", COULEUR_BLOQUE, 72)
	Ressenti.quand_explosion()
	ouvrir()
	statuts.appliquer(STATUT_GROGGY, null, null, 1, DUREE_FORCEE - STATUT_GROGGY.duree)
	_changer_etat(Etat.ETOURDI)


# Ni brûlure, ni givre... à travers le bois.
func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not est_protege():
		super(element, source, nombre_cumuls)


# De face, on frappe le Roi avalé ; forcée ou ouverte à plat, on l'atteint de partout.
func _multiplicateur_degats_recus(coup: Coup) -> float:
	var facteur := super(coup)
	if not ouverte or not (est_tombee() or geste == Geste.LIVRE or _vient_de_face(coup)):
		return facteur
	habit.secouer_le_roi()
	if temps_avant_roi <= 0.0:
		temps_avant_roi = INTERVALLE_ROI
		ChiffreDegats.afficher_texte(self, "Le Roi !", COULEUR_ROI)
	return facteur * FACTEUR_ROI


func _vient_de_face(coup: Coup) -> bool:
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z)
	return sens.length() > 0.01 and sens.normalized().dot(direction_regard()) < -0.4


# --- Elle joue ----------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	temps_avant_roi = maxf(temps_avant_roi - delta, 0.0)
	temps_avant_livre = maxf(temps_avant_livre - delta, 0.0)
	if colere_en_attente and etat == Etat.POURSUITE:
		_s_enerver()
	super(delta)
	if etat == Etat.MORT:
		hauteur = move_toward(hauteur, 0.0, 22.0 * delta)
		return
	_derouler(delta)
	_laisser_passer_ceux_du_dessous()


func _rythme_attaque() -> float:
	return super() * (RYTHME_COLERE if en_colere else 1.0)


# Elle ne marche pas : entre deux coups, elle se tourne. (Voir « Chacun son tour » plus haut.)
func _poursuivre(delta: float) -> Vector3:
	geste = Geste.AUCUN
	temps_avant_coup -= delta
	_tourner_vers_cible(delta)
	if Camp.attend(self):
		programme.clear()
		ouvrir()
		temps_avant_coup = 0.1
		return Vector3.ZERO
	if cible == null or temps_avant_coup > 0.0:
		return Vector3.ZERO
	if programme.is_empty():
		_ecrire_le_programme()
	var suivant := programme[0]
	if (suivant == Geste.BOND) == ouverte:
		temps_avant_coup = DUREE_BOUCHE
		if ouverte:
			fermer()
		else:
			ouvrir()
		return Vector3.ZERO
	programme.pop_front()
	_commencer(suivant)
	return Vector3.ZERO


# Des bonds, puis la gueule s'ouvre : la langue, et un pion s'il en manque un (sinon la langue).
func _ecrire_le_programme() -> void:
	programme = [Geste.BOND]
	if en_colere and temps_avant_livre <= 0.0:
		temps_avant_livre = RECHARGE_LIVRE
		programme.append(Geste.LIVRE)
		return
	programme.append(Geste.BOND)
	if en_colere:
		programme.append(Geste.BOND)
	programme.append(Geste.LANGUE)
	programme.append(Geste.CRACHAT if _il_manque_un_pion() else Geste.LANGUE)


func _commencer(nouveau: Geste) -> void:
	geste = nouveau
	match nouveau:
		Geste.BOND:
			attaque_en_cours = attaque_bond
			visee = _place_du_bond(cible.global_position if cible != null else global_position)
			if not programme.is_empty() and programme[0] == Geste.LIVRE:
				visee = centre_salle
			zone = FrappePiece.poser(get_parent(), self, attaque_bond, FrappePiece.Zone.CERCLE,
				visee, 0.0, rayon_bond,
				(attaque_bond.duree_preparation + attaque_bond.duree_active) / _rythme_attaque())
			zone.taille_impact = 3.6
		Geste.LANGUE:
			attaque_en_cours = attaque_langue
		Geste.MORSURE:
			attaque_en_cours = attaque_morsure
			_avaler_le_pion()
		Geste.CRACHAT:
			attaque_en_cours = attaque_crachat
		Geste.LIVRE:
			attaque_en_cours = attaque_livre
			pages_tournees = 0
			var heros := get_tree().get_first_node_in_group(GROUPE_CIBLES) as Node3D
			cote_du_livre = 1.0
			if heros != null and heros.global_position.x < centre_salle.x:
				cote_du_livre = -1.0
	_changer_etat(Etat.PREPARATION)


# Le temps (s) qu'il reste avant que son coup parte.
func _reste() -> float:
	return attaque_en_cours.duree_preparation - temps_dans_etat


func _derouler(delta: float) -> void:
	var en_l_air := geste == Geste.BOND and etat == Etat.ACTIVE
	if not en_l_air:
		hauteur = move_toward(hauteur, 0.0, 22.0 * delta)
	if geste == Geste.BOND:
		if en_l_air:
			var part := clampf(temps_dans_etat / maxf(attaque_bond.duree_active, 0.01), 0.0, 1.0)
			hauteur = 4.0 * HAUTEUR_BOND * part * (1.0 - part)
			var ici := depart.lerp(visee, part)
			global_position = Vector3(ici.x, depart.y, ici.z)
			velocity.y = 0.0
		elif etat == Etat.PREPARATION and _reste() > VERROU_BOND and cible != null \
				and (programme.is_empty() or programme[0] != Geste.LIVRE):
			visee = _place_du_bond(cible.global_position)
			if is_instance_valid(zone):
				zone.position = Vector3(visee.x, 0.0, visee.z)
	elif geste == Geste.LANGUE and is_instance_valid(pion_attrape) \
			and etat == Etat.RECUPERATION and temps_dans_etat > 0.12:
		_ramener_le_pion()
	elif geste == Geste.LIVRE:
		_tenir_le_livre(delta)


func _debut_attaque_active() -> void:
	match geste:
		Geste.BOND:
			depart = global_position
			# (En l'air, on passe dessous.)
			collision.set_deferred("disabled", true)
		Geste.LANGUE:
			_tirer_la_langue()
		Geste.MORSURE:
			fermer()
			Ressenti.secouer(0.5)
		Geste.CRACHAT:
			_cracher()
		Geste.LIVRE:
			_tourner_une_page()


# La morsure touche devant elle ; la langue a ses propres règles ; le reste frappe par sa zone.
func _toucher_les_cibles() -> void:
	if geste == Geste.MORSURE:
		super()
	elif geste == Geste.LANGUE:
		_toucher_de_la_langue()


func _changer_etat(nouvel_etat: Etat) -> void:
	if nouvel_etat == Etat.ETOURDI:
		if etat != Etat.ETOURDI:
			_abandonner()
	elif etat == Etat.ACTIVE and nouvel_etat == Etat.RECUPERATION:
		if geste == Geste.BOND:
			_atterrir()
		elif geste == Geste.LANGUE and heros_attrape:
			# Elle l'a ramené devant sa gueule : elle mord !
			heros_attrape = false
			_commencer(Geste.MORSURE)
			return
	elif etat == Etat.RECUPERATION and nouvel_etat == Etat.POURSUITE:
		temps_avant_coup = 0.12
		if geste == Geste.LIVRE:
			_se_mettre_a_plat(false)
		if bouche_pleine and geste in [Geste.LANGUE, Geste.MORSURE]:
			_avaler_le_pion()
			programme.push_front(Geste.CRACHAT)
	super(nouvel_etat)


# Étourdie : ce qu'elle faisait s'arrête net (une page déjà annoncée ne tombera pas).
func _abandonner() -> void:
	if is_instance_valid(zone):
		zone.annuler()
	zone = null
	if collision.disabled:
		# Arrêtée en plein vol : elle retombe là, à côté des obstacles.
		var ici := _place_du_bond(global_position)
		global_position = Vector3(ici.x, depart.y, ici.z)
		collision.set_deferred("disabled", false)
	if geste == Geste.LIVRE:
		_se_mettre_a_plat(false)
		for noeud in get_tree().get_nodes_in_group(GROUPE_EFFETS):
			if noeud is PageEchiquier:
				(noeud as PageEchiquier).annuler()
	_avaler_le_pion()
	bouche_pleine = false
	heros_attrape = false
	geste = Geste.AUCUN
	programme.clear()
	temps_avant_coup = 0.4


# Elle fait face à ce qu'elle vise, puis ne bouge plus au dernier moment.
func _tourner_vers_cible(delta: float) -> void:
	var allure := 4.0
	var vers := Vector3.ZERO
	if cible != null:
		vers = cible.global_position - global_position
	match geste:
		Geste.BOND:
			allure = 7.0
			vers = visee - global_position
		Geste.LANGUE, Geste.CRACHAT:
			allure = 5.5 if _reste() > VERROU_LANGUE else 0.0
		Geste.MORSURE:
			allure = 0.0
		Geste.LIVRE:
			allure = 7.0
			vers = Vector3(cote_du_livre, 0.0, 0.0)
		_:
			if ouverte:
				allure = 2.2
	if allure <= 0.0 or Vector2(vers.x, vers.z).length() < 0.3:
		return
	rotation.y = lerp_angle(rotation.y, atan2(-vers.x, -vers.z), clampf(allure * delta, 0.0, 1.0))


# --- Le bond ------------------------------------------------------------------------------

# Ni dans un mur, ni sur un obstacle.
func _place_du_bond(point: Vector3) -> Vector3:
	var place := Vector3(point.x, 0.0, point.z)
	for obstacle in obstacles:
		var ecart := Vector3(place.x - obstacle.x, 0.0, place.z - obstacle.z)
		if ecart.length() < ECART_OBSTACLE:
			if ecart.length() < 0.1:
				ecart = centre_salle - obstacle
				ecart.y = 0.0
			place = Vector3(obstacle.x, 0.0, obstacle.z) + ecart.normalized() * ECART_OBSTACLE
	if limites_salle.has_area():
		place.x = clampf(place.x, limites_salle.position.x, limites_salle.end.x)
		place.z = clampf(place.z, limites_salle.position.y, limites_salle.end.y)
	return place


func _atterrir() -> void:
	hauteur = 0.0
	global_position = Vector3(visee.x, depart.y, visee.z)
	collision.set_deferred("disabled", false)
	habit.sonner(1.0)
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var pion := noeud as PionGladiateur
		if pion != null and _dans_la_boite(pion.global_position, 0.4):
			pion.s_effondrer()
	if is_instance_valid(zone):
		zone.frapper()
	zone = null
	Ressenti.secouer(0.6)
	# En colère, le dernier bond de la série fait courir une onde.
	if en_colere and scene_onde != null and (programme.is_empty() or programme[0] != Geste.BOND):
		var onde := scene_onde.instantiate() as OndeDeChoc
		onde.attaque = attaque_onde_bond
		onde.source = self
		onde.rayon_depart = rayon_bond
		get_parent().add_child(onde)
		onde.global_position = Vector3(visee.x, 0.0, visee.z)


# --- La langue ----------------------------------------------------------------------------

# Elle part tout droit. Le premier pion sur son chemin l'arrête : elle le prend.
func _tirer_la_langue() -> void:
	longueur_langue = attaque_langue.portee
	heros_attrape = false
	var plus_pres := INF
	for candidat in attaque_langue.trouver_cibles(self, direction_regard(), &"ennemis"):
		var pion := candidat as PionGladiateur
		if pion == null or pion.porte_pour != null or pion.temps_apparition > 0.0:
			continue
		var distance := _distance_a_plat(pion)
		if distance < plus_pres and distance > DEMI.y:
			plus_pres = distance
			pion_attrape = pion
	if pion_attrape == null:
		return
	longueur_langue = plus_pres
	bouche_pleine = true
	camp_a_cracher = pion_attrape.camp
	pion_attrape.remove_from_group(&"ennemis")
	pion_attrape.remove_from_group(&"invocations")
	pion_attrape.collision.set_deferred("disabled", true)
	pion_attrape.process_mode = Node.PROCESS_MODE_DISABLED
	ChiffreDegats.afficher_texte(self, "Gloups !", COULEUR_BLOQUE)


func _ramener_le_pion() -> void:
	pion_attrape.global_position = habit.bout_de_la_langue() - Vector3.UP * 0.7
	if _distance_a_plat(pion_attrape) < DEMI.y + 0.4:
		_avaler_le_pion()


# Il disparaît dans la gueule (elle le recrachera, « bouche_pleine »).
func _avaler_le_pion() -> void:
	if is_instance_valid(pion_attrape):
		pion_attrape.queue_free()
	pion_attrape = null


# Le héros (ou son allié) touché est tiré jusque devant la gueule.
func _toucher_de_la_langue() -> void:
	for groupe: StringName in [GROUPE_CIBLES, GROUPE_ALLIES]:
		for touche in attaque_langue.trouver_cibles(self, direction_regard(), groupe):
			var distance := _distance_a_plat(touche)
			if touche in cibles_touchees or distance > longueur_langue + 0.4:
				continue
			cibles_touchees.append(touche)
			if not touche.has_method("recevoir_coup") or (touche.has_method("peut_etre_touche")
					and not touche.call("peut_etre_touche")):
				continue
			var coup := attaque_langue.creer_coup(self, touche.global_position - global_position)
			# Le recul « à l'envers » qui s'arrête juste où il faut (v² = 2 × freinage × distance).
			var chemin_a_faire := maxf(distance - DISTANCE_BOUCHE, 0.0)
			coup.recul = -sqrt(2.0 * Joueur.FREINAGE_RECUL * chemin_a_faire)
			touche.call("recevoir_coup", coup)
			if touche is Joueur:
				heros_attrape = true


# --- Les pions crachés --------------------------------------------------------------------

func _il_manque_un_pion() -> bool:
	for couleur_pion: int in [camp_a_cracher, Camp.adverse(camp_a_cracher)]:
		if _peut_laisser_un_pion(couleur_pion):
			camp_a_cracher = couleur_pion
			return true
	return false


func _peut_laisser_un_pion(couleur_pion: int) -> bool:
	var nombre := 0
	for piece in Camp.pieces(self, couleur_pion):
		nombre += int(piece is PionGladiateur)
	return nombre < (pions_max_colere if en_colere else pions_max)


func _cracher() -> void:
	bouche_pleine = false
	var vise := cible.global_position if cible != null \
		else global_position + direction_regard() * 6.0
	for i in (3 if en_colere else 1):
		var point := vise
		if i > 0:
			point += Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(2.6, 4.6)
		if sol.has_area():
			point.x = clampf(point.x, sol.position.x + 1.2, sol.end.x - 1.2)
			point.z = clampf(point.z, sol.position.y + 1.2, sol.end.y - 1.2)
		PionCrache.lancer(self, attaque_crachat, habit.place_de_la_bouche(),
			_au_sol_le_plus_proche(point), camp_a_cracher, VOL_DU_PION, i * ECART_DES_CRACHATS)
		camp_a_cracher = Camp.adverse(camp_a_cracher)


## Le pion géant est retombé là : un vrai pion en sort (sauf s'il y en a déjà assez).
func laisser_un_pion(couleur_pion: int, point: Vector3) -> void:
	if etat != Etat.MORT and _peut_laisser_un_pion(couleur_pion):
		PieceEchecs.appeler_un_pion(self, scene_pion, couleur_pion, _au_sol_le_plus_proche(point))


# --- Le livre -----------------------------------------------------------------------------

# Elle se cale au milieu, de profil, et s'ouvre tout à plat ; puis les pages tombent.
func _tenir_le_livre(delta: float) -> void:
	if etat == Etat.PREPARATION:
		var place := centre_salle + Vector3(cote_du_livre * DEMI.y, 0.0, 0.0)
		var poids := 1.0 - exp(-6.0 * delta)
		global_position.x = lerpf(global_position.x, place.x, poids)
		global_position.z = lerpf(global_position.z, place.z, poids)
	elif etat == Etat.ACTIVE and pages_tournees == 1 and temps_dans_etat >= DEUXIEME_PAGE:
		_tourner_une_page()


func _tourner_une_page() -> void:
	if pages_tournees == 0:
		_se_mettre_a_plat(true)
		var hud := get_tree().get_first_node_in_group(&"hud") as Hud
		if hud != null:
			hud.annoncer("Le livre se referme !")
	var cote := cote_du_livre if pages_tournees == 0 else -cote_du_livre
	PageEchiquier.poser(self, attaque_page, centre_salle, sol, cote,
		ANNONCES_PAGES[pages_tournees] / _rythme_attaque())
	pages_tournees += 1


# À plat, elle prend deux fois plus de place, et on la touche de plus loin.
func _se_mettre_a_plat(oui: bool) -> void:
	set_meta(Attaque.META_RAYON, RAYON_TOUCHABLE_A_PLAT if oui else RAYON_TOUCHABLE)
	var demi := _demi_boite(oui)
	(collision.shape as BoxShape3D).size = Vector3(demi.x * 2.0, HAUTEUR_BOITE, demi.y * 2.0)
	collision.position.z = DEMI.y if oui else 0.0
	_laisser_passer_ceux_du_dessous()


func _demi_boite(a_plat: bool) -> Vector2:
	return Vector2(DEMI.x, DEMI.y * 2.0) if a_plat else DEMI


# --- Ceux qui sont dessous ----------------------------------------------------------------

# Elle retombe parfois sur quelqu'un : il peut toujours sortir (sinon les deux corps, au même
# endroit, se repousseraient à travers les murs).
func _laisser_passer_ceux_du_dessous() -> void:
	for groupe: StringName in [GROUPE_CIBLES, GROUPE_ALLIES, &"ennemis"]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps_dessous := noeud as PhysicsBody3D
			if corps_dessous == null or corps_dessous == self or corps_dessous in dessous:
				continue
			if _dans_la_boite(corps_dessous.global_position, 0.1):
				corps_dessous.add_collision_exception_with(self)
				dessous.append(corps_dessous)
	for i in range(dessous.size() - 1, -1, -1):
		var qui: Variant = dessous[i]
		if not is_instance_valid(qui):
			dessous.remove_at(i)
		elif not _dans_la_boite((qui as Node3D).global_position, 0.6):
			(qui as PhysicsBody3D).remove_collision_exception_with(self)
			dessous.remove_at(i)


func _dans_la_boite(point: Vector3, marge: float) -> bool:
	var ici := global_transform.affine_inverse() * point
	var forme := (collision.shape as BoxShape3D).size
	return absf(ici.x) < forme.x / 2.0 + marge \
		and absf(ici.z - collision.position.z) < forme.z / 2.0 + marge


func _distance_a_plat(noeud: Node3D) -> float:
	var ecart := noeud.global_position - global_position
	return Vector2(ecart.x, ecart.z).length()


# --- Son entrée, sa colère, sa fin --------------------------------------------------------

func point_a_filmer() -> Vector3:
	return habit.point_a_filmer() if habit != null else super()


## Elle vient de tomber du ciel (appelée par CorpsGambit).
func se_poser_a_l_entree() -> void:
	Ressenti.quand_explosion()
	Ressenti.secouer(0.9)
	EffetPonctuel.creer(FrappePiece.SCENE_CHUTE, get_parent(), global_position, 4.4,
		ImpactChute.couleur_du_sol(self))


# Elle finit d'abord ce qu'elle fait (ou se relève), puis elle explose de rage.
func _s_enerver() -> void:
	if etat != Etat.POURSUITE:
		colere_en_attente = true
		return
	colere_en_attente = false
	programme.clear()
	super()
	temps_avant_livre = AVANT_PREMIER_LIVRE


func couleur_de_colere() -> Color:
	return COULEUR_ZONE


func montrer_la_colere() -> void:
	super()
	ouvrir()
	habit.se_mettre_en_colere()


# Vaincue : elle s'ouvre une dernière fois, et le Roi blanc en sort.
func _mourir() -> void:
	if geste != Geste.AUCUN:
		_abandonner()
	super()
	for qui: Variant in dessous:
		if is_instance_valid(qui):
			(qui as PhysicsBody3D).remove_collision_exception_with(self)
	dessous.clear()
	if disparition != null:
		disparition.kill()
	disparition = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	disparition.tween_interval(CorpsGambit.DUREE_MORT)
	disparition.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.35)
	disparition.tween_callback(queue_free)


# Au sol, on ne montre que la langue et la morsure (le bond et la page ont leur propre zone).
func _mettre_a_jour_visuel() -> void:
	super()
	if habit == null:
		return
	habit.voiler(corps.material_overlay)
	if etat == Etat.PREPARATION and temps_flash <= 0.0:
		var part := temps_dans_etat / maxf(attaque_en_cours.duree_preparation, 0.01)
		materiau.albedo_color = couleur.lerp(COULEUR_ALERTE, FORCE_ALERTE * clampf(part, 0.0, 1.0))
	if geste != Geste.LANGUE and geste != Geste.MORSURE:
		visuel_arc.cacher()
