# main_geante.gd
# UNE DES DEUX MAINS (étape 526, boss de l'Échiquier) : la blanche (la droite) ou la noire (la
# gauche, le même modèle retourné). Elles n'ont pas de vie à elles : chaque coup qu'une main reçoit
# est retiré au boss, qui les commande (DeuxMains, « chef »).
# - Chacune joue à SON tour (Camp, TourDeJeu) : la main dont ce n'est pas le tour se repose de son
#   côté, les doigts qui pianotent, et prend +30 % de dégâts comme toute pièce qui attend.
# - Elle vole : « place_voulue » (au sol, juste dessous) et « hauteur_voulue » (la paume, en m).
# - Ses gestes : la PIÈCE ABATTUE (Tour en croix, Fou en diagonale, Dame et son onde, Pion géant qui
#   laisse un vrai pion), la PICHENETTE (un couloir, elle projette), le POUCE BAISSÉ (il suit le
#   héros, puis écrase), le POUCE LEVÉ (elle relève un pion, ou en appelle un).
# - PROTÉGÉE tant qu'elle tient une pièce : seul un gros coup la brise ; la main tombe alors sur
#   le dos, sonnée (dégâts × 1,5). Le même gros coup lui fait lâcher le plateau, ou rate son pouce
#   levé.
# Elle est sur sa propre couche de collision : ni le héros ni les pions ne butent contre elle, mais
# les tirs, les orbes et les zones la touchent (Projectile.COUCHE_DES_MAINS).
class_name MainGeante
extends Ennemi

## Ce qu'elle est en train de jouer.
enum Geste { AUCUN, PIECE, PICHENETTE, POUCE, APPEL, SOULEVE }
## Ce que le chef lui demande (le reste du temps, elle joue toute seule).
enum Ordre { AUCUN, ENTREE, RASSEMBLEMENT, PLATEAU }

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")
const COULEUR_BLOQUE := Color(1.0, 0.9, 0.55)
const INTERVALLE_BLOQUE: float = 0.4
const DUREE_SONNEE: float = 3.0
const FACTEUR_SONNEE: float = 1.5
const ACCELERATION_COLERE: float = 1.2
const PIONS_MAX: int = 2
const RECHARGE_APPEL: float = 16.0
## La hauteur (m) de la paume selon ce qu'elle fait.
const HAUTEUR_REPOS: float = 2.95
const HAUTEUR_SOL: float = 0.95
const HAUTEUR_MORT: float = 2.1
const HAUTEUR_PICHENETTE: float = 1.95
const HAUTEUR_POUCE: float = 5.2
const HAUTEUR_POUCE_BAS: float = 2.05
const HAUTEUR_PLATEAU: float = 0.6
## Où est la pièce sous la paume : à cette distance (m) quand elle la tient, et quand elle l'abat.
const PRISE_TIENT: float = 2.22
const PRISE_ABAT: float = 2.82
## La pièce attend à cette hauteur (m) au-dessus du héros.
const GARDE_PIECE: float = 1.9
## Les zones se figent ce temps-là (s) avant la frappe.
const VERROU_PIECE: float = 0.85
const VERROU_POUCE: float = 0.55
const VERROU_PICHENETTE: float = 0.62
## Le moment (s) où chaque animation porte (fiche de l'atelier).
const COUP_ABAT: float = 0.2
const COUP_PICHENETTE: float = 0.55
const COUP_POUCE: float = 0.86
const PRISE_FAITE: float = 0.46
## Le bout du pouce par rapport à la paume (m, de côté et vers l'avant).
const BOUT_DU_POUCE := Vector2(1.0, 1.0)
## Elle reste à cette distance (m) du héros entre deux coups, et pour une pichenette.
const DISTANCE_RODE: float = 5.6
const DISTANCE_PICHENETTE: float = 5.0
const RAYON_TOUCHABLE: float = 1.7
## Elle cache le héros s'il est à moins de tant de mètres (de côté ; derrière elle ; devant).
const CACHE_DE_COTE: float = 3.0
const CACHE_AU_NORD: float = 4.2
const CACHE_AU_SUD: float = 0.9
## Le voile d'alerte, léger : on doit toujours voir si c'est la blanche ou la noire.
const FORCE_ALERTE: float = 0.2

@export var modele_noir: DescriptionModele
@export_group("Ses coups")
## La Tour et le Fou (en croix) ; le Pion et la Dame (en rond).
@export var attaque_ligne: Attaque
@export var attaque_masse: Attaque
@export var attaque_pichenette: Attaque
@export var attaque_pouce: Attaque
## Le 2e pouce baissé, enchaîné quand elles sont en colère.
@export var attaque_pouce_double: Attaque
@export var attaque_appel: Attaque
@export var attaque_souleve: Attaque
## L'onde de la Dame.
@export var attaque_onde: Attaque
@export var scene_onde: PackedScene
@export var scene_pion: PackedScene
## Le rayon (m) des ronds.
@export var rayon_masse: float = 2.9
@export var rayon_pouce: float = 2.5
## Le temps (s) entre deux coups, calme puis en colère.
@export var pause: float = 0.8
@export var pause_colere: float = 0.4

var camp: int = Camp.BLANC
var chef: DeuxMains = null
var ordre: Ordre = Ordre.AUCUN
var geste: Geste = Geste.AUCUN
## Où elle en est dans son geste (0 = il commence).
var moment: int = 0
# Le vol.
var place_voulue: Vector3 = Vector3.ZERO
var hauteur: float = HAUTEUR_REPOS
var hauteur_voulue: float = HAUTEUR_REPOS
var angle_voulu: float = 0.0
var vitesse_vol: float = 9.0
var vitesse_hauteur: float = 7.0
var temps_de_vol: float = 0.0
# Ses choix.
var jouait: bool = false
var temps_avant_coup: float = 0.6
var temps_avant_appel: float = 5.0
var temps_avant_bloque: float = 0.0
var derniers: Array[Geste] = []
var double_fait: bool = false
# La pièce, la zone annoncée, le point visé, le pion qu'elle relève.
var sorte: StringName = FormesEchecs.TOUR
var sorte_suivante: int = 0
var piece: MeshInstance3D = null
var prise: BoneAttachment3D = null
var zone: FrappePiece = null
var visee: Vector3 = Vector3.ZERO
var relevement: Relevement = null
var transparence: CorpsTransparent = null


func _ready() -> void:
	if camp == Camp.NOIR and modele_noir != null:
		modele = modele_noir
	super()
	collision_layer = Projectile.COUCHE_DES_MAINS
	set_meta(Attaque.META_RAYON, RAYON_TOUCHABLE)
	hauteur = 14.0
	angle_voulu = _angle_de_cote()
	rotation.y = angle_voulu
	_poser_l_ombre()
	if modele_anime == null:
		return
	# La gauche est la droite retournée, comme dans un miroir.
	if camp == Camp.NOIR:
		modele_anime.echelle_normale.x *= -1.0
		modele_anime.scale.x *= -1.0
	modele_anime.position.y = hauteur
	var squelettes := modele_anime.find_children("*", "Skeleton3D", true, false)
	if not squelettes.is_empty():
		prise = BoneAttachment3D.new()
		prise.bone_name = "prise"
		squelettes[0].add_child(prise)
	transparence = CorpsTransparent.new(modele_anime)


# --- Ce qu'elle encaisse ------------------------------------------------------------------

## Le côté de cette main : 1 = à droite de l'écran (la blanche), -1 = à gauche.
func cote() -> float:
	return 1.0 if camp == Camp.BLANC else -1.0


## Elle tient une pièce : seul un gros coup passe.
func est_protege() -> bool:
	return piece != null and etat == Etat.PREPARATION


## Tombée sur le dos, sonnée ou étourdie.
func est_tombee() -> bool:
	return etat == Etat.ETOURDI and statuts.est_immobilise()


func est_libre() -> bool:
	return etat == Etat.POURSUITE and not statuts.est_immobilise()


func recevoir_coup(coup: Coup) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	if est_protege() and not coup.est_fort():
		if temps_avant_bloque <= 0.0:
			temps_avant_bloque = INTERVALLE_BLOQUE
			ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_BLOQUE)
		return
	if coup.est_fort():
		_encaisser_un_gros_coup()
	super(coup)


func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not est_protege():
		super(element, source, nombre_cumuls)


# Il brise la pièce qu'elle tient, lui fait lâcher le plateau, ou rate son pouce levé.
func _encaisser_un_gros_coup() -> void:
	var texte := ""
	if est_protege():
		texte = "Pièce brisée !"
		EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 2.0, 2.2,
			(FormesEchecs.TEINTES[camp] as Array)[0] as Color)
	elif geste == Geste.SOULEVE and etat != Etat.RECUPERATION:
		texte = "Elle lâche le plateau !"
	elif geste == Geste.APPEL and etat == Etat.PREPARATION:
		texte = "Interrompue !"
	else:
		return
	ChiffreDegats.afficher_texte(self, texte, COULEUR_BLOQUE)
	Ressenti.quand_explosion()
	statuts.appliquer(STATUT_GROGGY, null, null, 1, DUREE_SONNEE - STATUT_GROGGY.duree)
	_changer_etat(Etat.ETOURDI)


## Le BREAK des Deux Mains (étape 573) : elle tombe sur le dos.
func tomber_brisee(duree: float) -> void:
	statuts.appliquer(STATUT_GROGGY, null, null, 1, duree - STATUT_GROGGY.duree)
	_changer_etat(Etat.ETOURDI)


func _multiplicateur_degats_recus(coup: Coup) -> float:
	return super(coup) * (FACTEUR_SONNEE if statuts.a_le_statut(STATUT_GROGGY.tag) else 1.0)


# En colère, elles jouent plus vite.
func _rythme_attaque() -> float:
	return super() * (ACCELERATION_COLERE if chef != null and chef.en_colere else 1.0)


# Étourdie ou sonnée : ce qu'elle faisait s'arrête net.
func _changer_etat(nouvel_etat: Etat) -> void:
	if nouvel_etat == Etat.ETOURDI and etat != Etat.ETOURDI:
		_abandonner()
	super(nouvel_etat)


func _abandonner() -> void:
	geste = Geste.AUCUN
	moment = 0
	double_fait = false
	temps_avant_coup = 0.5
	if is_instance_valid(zone):
		zone.annuler()
	zone = null
	if is_instance_valid(piece):
		piece.queue_free()
	piece = null
	if relevement != null:
		relevement.arreter()
		relevement = null


# --- Le vol -------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	if etat == Etat.MORT:
		_voler(delta)
		return
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	temps_avant_appel = maxf(temps_avant_appel - delta, 0.0)
	super(delta)
	if etat == Etat.ETOURDI:
		hauteur_voulue = HAUTEUR_SOL
		vitesse_hauteur = 9.0
	elif temps_apparition <= 0.0 and geste != Geste.AUCUN:
		_derouler(delta)
	_voler(delta)


# Vers sa place, vite puis en douceur ; la paume monte ou descend ; elle ondule un peu.
func _voler(delta: float) -> void:
	temps_de_vol += delta
	var allure := vitesse_vol * maxf(statuts.produit(&"facteur_vitesse"), 0.4)
	var ecart := place_voulue - global_position
	ecart.y = 0.0
	if etat != Etat.ETOURDI and etat != Etat.MORT:
		global_position += (ecart * (1.0 - exp(-7.0 * delta))).limit_length(allure * delta)
		rotation.y = lerp_angle(rotation.y, angle_voulu, 1.0 - exp(-8.0 * delta))
	if temps_apparition <= 0.0:
		_rester_dans_la_salle()
	hauteur = move_toward(hauteur, hauteur_voulue, vitesse_hauteur * delta)
	if modele_anime != null:
		var onde := 0.0 if etat == Etat.ETOURDI else sin(temps_de_vol * 1.7 + cote()) * 0.12
		modele_anime.position.y = hauteur + onde


# La blanche tend les doigts vers la gauche de l'écran, la noire vers la droite.
func _angle_de_cote() -> float:
	return cote() * PI / 2.0


func _angle_vers(point: Vector3) -> float:
	var vers := point - global_position
	if Vector2(vers.x, vers.z).length() < 0.1:
		return rotation.y
	return atan2(-vers.x, -vers.z)


# (Elle se tourne toute seule, voir _voler.)
func _tourner_vers_cible(_delta: float) -> void:
	pass


# Un rond sombre sous elle : on voit où elle est, même tout en haut.
func _poser_l_ombre() -> void:
	var forme := PlaneMesh.new()
	forme.size = Vector2(3.6, 4.6)
	var matiere := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(),
		Color(0.02, 0.02, 0.05, 0.5), false, false)
	matiere.render_priority = -13
	var ombre := MeshInstance3D.new()
	ombre.mesh = forme
	ombre.material_override = matiere
	ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ombre.position.y = 0.06
	add_child(ombre)


# --- Ce qu'elle joue ----------------------------------------------------------------------

func _poursuivre(_delta: float) -> Vector3:
	geste = Geste.AUCUN
	if ordre != Ordre.AUCUN or chef == null:
		return Vector3.ZERO
	vitesse_vol = 9.0
	vitesse_hauteur = 7.0
	hauteur_voulue = HAUTEUR_REPOS
	angle_voulu = _angle_de_cote()
	if cible == null or not chef.peut_jouer(self):
		jouait = false
		place_voulue = chef.place_de_repos(self)
		return Vector3.ZERO
	# Son tour commence : elle montre le héros du doigt.
	if not jouait:
		jouait = true
		temps_avant_coup = maxf(temps_avant_coup, 0.75)
		if modele_anime != null:
			modele_anime.jouer_en_boucle("Pointe", 1.6, temps_avant_coup + 0.1)
	place_voulue = cible.global_position + Vector3(cote() * DISTANCE_RODE, 0.0, -1.5)
	if modele_anime != null and modele_anime.action == "Pointe":
		angle_voulu = _angle_vers(cible.global_position)
	temps_avant_coup -= get_physics_process_delta_time()
	if temps_avant_coup <= 0.0:
		_commencer(_choisir_un_geste())
	return Vector3.ZERO


# Jamais deux fois de suite le même geste ; le pouce levé, dès qu'il lui manque un pion.
func _choisir_un_geste() -> Geste:
	if temps_avant_appel <= 0.0 and _nombre_de_pions() < PIONS_MAX and not Geste.APPEL in derniers:
		return Geste.APPEL
	var choix: Array[Geste] = [Geste.PIECE, Geste.PIECE, Geste.PICHENETTE, Geste.POUCE]
	while not derniers.is_empty() and derniers.back() in choix:
		choix.erase(derniers.back())
	return choix.pick_random()


func _commencer(nouveau: Geste) -> void:
	geste = nouveau
	moment = 0
	double_fait = false
	derniers.append(nouveau)
	if derniers.size() > 2:
		derniers.pop_front()
	match nouveau:
		Geste.PIECE:
			var siennes: Array[StringName] = [FormesEchecs.TOUR, FormesEchecs.PION]
			if camp == Camp.NOIR:
				siennes = [FormesEchecs.FOU, FormesEchecs.DAME]
			sorte = siennes[sorte_suivante % 2]
			sorte_suivante += 1
			attaque_en_cours = attaque_ligne if _en_croix() else attaque_masse
		Geste.PICHENETTE:
			attaque_en_cours = attaque_pichenette
		Geste.POUCE:
			attaque_en_cours = attaque_pouce
		Geste.APPEL:
			attaque_en_cours = attaque_appel
		Geste.SOULEVE:
			attaque_en_cours = attaque_souleve
	_changer_etat(Etat.PREPARATION)


# La Tour et le Fou frappent en croix ; le Pion et la Dame, en rond.
func _en_croix() -> bool:
	return sorte == FormesEchecs.TOUR or sorte == FormesEchecs.FOU


# (Pas _toucher_les_cibles() : ce sont les zones au sol qui frappent.)
func _toucher_les_cibles() -> void:
	pass


# Le temps (s) qu'il reste avant que le coup parte.
func _reste() -> float:
	return attaque_en_cours.duree_preparation - temps_dans_etat


func _derouler(delta: float) -> void:
	if etat == Etat.PREPARATION:
		match geste:
			Geste.PIECE:
				_preparer_la_piece(delta)
			Geste.PICHENETTE:
				_preparer_la_pichenette()
			Geste.POUCE:
				_preparer_le_pouce(delta)
			Geste.APPEL:
				_preparer_l_appel()
	elif etat == Etat.RECUPERATION:
		_finir_le_geste()


# Le coup part (fin de la préparation).
func _debut_attaque_active() -> void:
	match geste:
		Geste.PIECE:
			_abattre_la_piece()
		Geste.PICHENETTE, Geste.POUCE:
			_frapper_la_zone()
			if geste == Geste.POUCE and modele_anime != null:
				modele_anime.jouer_en_boucle("Pouce_bas_boucle", 1.6, attaque_en_cours.duree_active)
		Geste.APPEL:
			_faire_venir_un_pion()


func _frapper_la_zone() -> void:
	if is_instance_valid(zone):
		zone.frapper()
	zone = null


func _finir_le_geste() -> void:
	if moment < 90:
		moment = 90
		vitesse_hauteur = 6.0
		hauteur_voulue = HAUTEUR_REPOS
		temps_avant_coup = pause_colere if chef != null and chef.en_colere else pause
	# En colère, le pouce écrase une 2e fois.
	if geste == Geste.POUCE and chef != null and chef.en_colere and not double_fait:
		double_fait = true
		moment = 0
		attaque_en_cours = attaque_pouce_double
		_changer_etat(Etat.PREPARATION)


# Le point visé suit le héros (« allure » m/s), puis ne bouge plus.
func _viser(delta: float, allure: float) -> void:
	if cible != null:
		var but := Vector3(cible.global_position.x, 0.0, cible.global_position.z)
		visee = visee.move_toward(but, allure * delta)


# --- La pièce abattue ---------------------------------------------------------------------

func _preparer_la_piece(delta: float) -> void:
	var haut := float(FormesEchecs.HAUTEURS[sorte])
	if moment == 0:
		# Une pièce sort du damier sous sa main : elle se penche pour la saisir.
		moment = 1
		visee = Vector3(global_position.x, 0.0, global_position.z)
		place_voulue = global_position
		vitesse_hauteur = 14.0
		hauteur_voulue = haut + 2.45
		piece = PieceGeante.dessin(sorte, camp)
		add_child(piece)
		piece.position.y = -haut
		piece.create_tween().tween_property(piece, "position:y", 0.0, PRISE_FAITE * 0.8)
		_animer("Saisit", 0.8)
	elif moment == 1 and temps_dans_etat >= PRISE_FAITE:
		moment = 2
		if prise != null:
			piece.reparent(prise)
			piece.global_position = prise.global_position + Vector3.DOWN * haut
			piece.reset_physics_interpolation()
		hauteur_voulue = haut + PRISE_TIENT + GARDE_PIECE
		vitesse_vol = 15.0
	elif moment == 2:
		if temps_dans_etat >= 0.8 and modele_anime != null:
			modele_anime.jouer_en_boucle("Tient", 2.0, 0.4)
		_viser(delta, 14.0)
		place_voulue = visee
		if _reste() <= VERROU_PIECE:
			moment = 3
			_annoncer_la_piece()
	elif moment == 3 and _reste() <= COUP_ABAT:
		moment = 4
		vitesse_hauteur = 16.0
		hauteur_voulue = haut + PRISE_ABAT
		_animer("Abat", 0.4)
	elif moment == 3 and modele_anime != null:
		modele_anime.jouer_en_boucle("Tient", 1.2, 0.3)


func _annoncer_la_piece() -> void:
	var forme := FrappePiece.Zone.CROIX if _en_croix() else FrappePiece.Zone.CERCLE
	var angle := PI / 4.0 if sorte == FormesEchecs.FOU else 0.0
	var taille := 40.0 if _en_croix() else rayon_masse
	zone = FrappePiece.poser(get_parent(), self, attaque_en_cours, forme, visee, angle, taille,
		VERROU_PIECE / _rythme_attaque())


func _abattre_la_piece() -> void:
	if is_instance_valid(piece):
		piece.queue_free()
	piece = null
	var temps_debout := 1.6 if sorte == FormesEchecs.PION else 6.0
	var plantee := PieceGeante.planter(get_parent(), sorte, camp, visee, temps_debout, self)
	if sorte == FormesEchecs.PION:
		plantee.quand_finie = _laisser_un_vrai_pion.bind(plantee.global_position)
	_frapper_la_zone()
	if sorte != FormesEchecs.DAME or scene_onde == null:
		return
	var onde := scene_onde.instantiate() as OndeDeChoc
	onde.attaque = attaque_onde
	onde.source = self
	onde.rayon_depart = rayon_masse
	get_parent().add_child(onde)
	onde.global_position = visee


# --- La pichenette ------------------------------------------------------------------------

func _preparer_la_pichenette() -> void:
	if cible == null:
		return
	if moment <= 1 and _reste() > VERROU_PICHENETTE:
		moment = 1
		vitesse_vol = 17.0
		hauteur_voulue = HAUTEUR_PICHENETTE
		place_voulue = _place_pour_la_pichenette()
		angle_voulu = _angle_vers(cible.global_position)
	elif moment == 1:
		moment = 2
		place_voulue = global_position
		angle_voulu = rotation.y
		var doigt := global_position + global_basis * Vector3(-0.63 * cote(), 0.0, -1.0)
		zone = FrappePiece.poser(get_parent(), self, attaque_en_cours, FrappePiece.Zone.COULOIR,
			doigt, rotation.y, 9.0, VERROU_PICHENETTE / _rythme_attaque())
		zone.taille_impact = 1.6
	elif moment == 2 and _reste() <= COUP_PICHENETTE:
		moment = 3
		_animer("Pichenette", 0.9)


# De son côté du héros ; de l'autre si le mur est trop près.
func _place_pour_la_pichenette() -> Vector3:
	var heros := cible.global_position
	var place := heros + Vector3(cote() * DISTANCE_PICHENETTE, 0.0, -0.8)
	if limites_salle.has_area() and not limites_salle.has_point(Vector2(place.x, place.z)):
		place.x = heros.x - cote() * DISTANCE_PICHENETTE
	return place


# --- Le pouce baissé ----------------------------------------------------------------------

func _preparer_le_pouce(delta: float) -> void:
	if moment == 0:
		moment = 1
		if not double_fait:
			visee = Vector3(global_position.x, 0.0, global_position.z)
		vitesse_vol = 16.0
		vitesse_hauteur = 12.0
		hauteur_voulue = HAUTEUR_POUCE
		zone = FrappePiece.poser(get_parent(), self, attaque_en_cours, FrappePiece.Zone.CERCLE,
			visee, 0.0, rayon_pouce, attaque_en_cours.duree_preparation / _rythme_attaque())
	if _reste() > VERROU_POUCE:
		_viser(delta, 12.0)
		if is_instance_valid(zone):
			zone.global_position = Vector3(visee.x, 0.0, visee.z)
	# C'est le bout du pouce, pas la paume, qui doit tomber au milieu du rond.
	place_voulue = visee - Basis(Vector3.UP, angle_voulu) \
		* Vector3(-cote() * BOUT_DU_POUCE.x, 0.0, -BOUT_DU_POUCE.y)
	if moment == 1 and _reste() <= COUP_POUCE:
		moment = 2
		_animer("Pouce_bas", 1.2)
	elif moment == 2 and _reste() <= 0.16:
		moment = 3
		vitesse_hauteur = 24.0
		hauteur_voulue = HAUTEUR_POUCE_BAS


# --- Le pouce levé ------------------------------------------------------------------------

func _preparer_l_appel() -> void:
	if moment == 0:
		moment = 1
		temps_avant_appel = RECHARGE_APPEL
		hauteur_voulue = HAUTEUR_REPOS + 0.4
		var tombe := PionTombe.le_plus_proche(self, camp, 40.0)
		relevement = Relevement.new()
		if tombe != null:
			relevement.commencer(self, tombe, Camp.couleur(camp))
		else:
			visee = _place_d_un_nouveau_pion()
			relevement.lanceur = self
			relevement.cercles = [CercleCanalisation.poser(
				self, Camp.couleur(camp), CercleCanalisation.DIAMETRE_BOSS)]
		_animer("Pouce_haut", 1.0)
	elif moment == 1 and temps_dans_etat >= 0.95 and modele_anime != null:
		modele_anime.jouer_en_boucle("Pouce_haut_boucle", 1.6, 0.4)


func _faire_venir_un_pion() -> void:
	if relevement == null:
		return
	if relevement.tombe != null:
		relevement.finir()
	else:
		relevement.arreter()
		_appeler_un_pion(visee)
	relevement = null


func _nombre_de_pions() -> int:
	var nombre := 0
	for alliee in Camp.pieces(self, camp):
		if alliee is PionGladiateur:
			nombre += 1
	return nombre


func _place_d_un_nouveau_pion() -> Vector3:
	return global_position + Vector3(-cote() * 2.0, 0.0, 1.5)


# Le Pion géant s'enfonce : un vrai pion est dessous (sauf s'il y en a déjà assez).
func _laisser_un_vrai_pion(point: Vector3) -> void:
	if etat != Etat.MORT and _nombre_de_pions() < PIONS_MAX:
		_appeler_un_pion(point)


func _appeler_un_pion(point: Vector3) -> void:
	PieceEchecs.appeler_un_pion(self, scene_pion, camp, _au_sol_le_plus_proche(point))


# --- Les ordres du chef -------------------------------------------------------------------

## Va là et tiens cette pose (« » : comme d'habitude). Ce qu'elle faisait est abandonné.
func obeir(nouvel_ordre: Ordre, place: Vector3, haut: float, angle: float, pose: String) -> void:
	if geste != Geste.AUCUN:
		_abandonner()
	if etat != Etat.MORT and not statuts.est_immobilise():
		_changer_etat(Etat.POURSUITE)
	ordre = nouvel_ordre
	place_voulue = place
	hauteur_voulue = haut
	angle_voulu = angle
	vitesse_vol = 14.0
	vitesse_hauteur = 9.0
	if modele_anime != null:
		modele_anime.arreter_action()
		modele_anime.changer_de_posture(pose, pose)


## Elle reprend la partie.
func reprendre() -> void:
	ordre = Ordre.AUCUN
	jouait = false
	if modele_anime != null:
		modele_anime.changer_de_posture()
		modele_anime.process_mode = Node.PROCESS_MODE_INHERIT


## Les doigts sous le bord du plateau : elle force (voir DeuxMains).
func soulever(place: Vector3) -> void:
	obeir(Ordre.PLATEAU, place, HAUTEUR_PLATEAU, 0.0, "Souleve")
	_commencer(Geste.SOULEVE)


func souleve() -> bool:
	return geste == Geste.SOULEVE and etat == Etat.ACTIVE


func lacher_le_plateau() -> void:
	reprendre()
	if geste == Geste.SOULEVE and etat != Etat.ETOURDI:
		_changer_etat(Etat.RECUPERATION)


## La colère : elle brille.
func briller(couleur_lueur: Color) -> void:
	if modele_anime != null:
		modele_anime.faire_briller(couleur_lueur, 0.3)
		# (Le jeu est figé pendant la cinématique de colère : elle, non.)
		modele_anime.process_mode = Node.PROCESS_MODE_ALWAYS


# --- Son image, sa fin --------------------------------------------------------------------

func _animer(nom: String, duree: float) -> void:
	if modele_anime != null:
		modele_anime.jouer_action(nom, duree / _rythme_attaque())


func _mettre_a_jour_visuel() -> void:
	super()
	# Ses coups se voient au sol (FrappePiece), pas devant elle.
	visuel_arc.cacher()


func _animer_modele(teinte: Color) -> void:
	super(teinte)
	if est_tombee():
		modele_anime.jouer_en_boucle("Sonnee", 2.0, 0.2)
	if etat == Etat.PREPARATION and temps_flash <= 0.0:
		var part := temps_dans_etat / maxf(attaque_en_cours.duree_preparation, 0.01)
		modele_anime.voiler(Color(COULEUR_ALERTE, FORCE_ALERTE * clampf(part, 0.0, 1.0)))
	if transparence != null:
		transparence.cacher(etat != Etat.MORT and temps_apparition <= 0.0 and _cache_le_heros())


# La caméra regarde depuis le sud (les z positifs) et d'en haut : plus la main est haute, plus elle
# cache ce qui est au nord d'elle.
func _cache_le_heros() -> bool:
	var heros := get_tree().get_first_node_in_group(GROUPE_CIBLES) as Node3D
	if heros == null:
		return false
	var ecart := heros.global_position - global_position
	return ecart.z > -CACHE_AU_NORD * clampf(hauteur / HAUTEUR_REPOS, 0.6, 1.3) \
		and ecart.z < CACHE_AU_SUD and absf(ecart.x) < CACHE_DE_COTE


## Le boss est vaincu : les deux mains meurent ensemble. (Elles n'ont pas de vie à elles : rien
## n'est donné pour elles, c'est le boss qui rapporte.)
func s_effondrer() -> void:
	if etat == Etat.MORT:
		return
	_abandonner()
	_changer_etat(Etat.MORT)
	remove_from_group(&"ennemis")
	visuel_arc.cacher()
	_effacer_ses_effets()
	statuts.vider()
	collision.set_deferred("disabled", true)
	hauteur_voulue = HAUTEUR_MORT
	vitesse_hauteur = 3.2
	disparition = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	disparition.tween_interval(2.4)
	if transparence != null:
		transparence.cacher(false)
	if modele_anime != null:
		modele_anime.voiler(Color.TRANSPARENT)
		modele_anime.mourir()
		disparition.tween_property(modele_anime, "scale", modele_anime.echelle_normale * 0.01, 0.4)
	disparition.tween_callback(queue_free)
