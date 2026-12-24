# cesar.gd
# CÉSAR, le Roi de l'Échiquier (étape 514) : assis sur une litière portée par deux pions, il a
# peur du héros et s'enfuit. Il existe dans les deux couleurs.
# - Sur sa litière, il ne reçoit que la moitié des dégâts. Un porteur tombe (vaincu, ou un gros
#   coup) : la litière ralentit. Les deux : elle s'écrase, et César s'enfuit À PIED, sans
#   protection.
# - Il ORDONNE (1 s, un coup l'interrompt) : son camp rejoue tout de suite. À pied, on ne
#   l'écoute plus.
# - ÉCHEC ET MAT : César vaincu, toutes les pièces de sa couleur sont sonnées 4 s.
class_name Cesar
extends PieceEchecs

const LITIERE: String = "litiere"
const ANIM_CHUTE: String = "Chute"
# Les porteurs : à cette distance (m) devant et derrière lui.
const ECART_PORTEURS: float = 1.45
const DUREE_CHUTE: float = 0.8
# Il ne s'enfuit que si le héros est à moins de ... m.
const DISTANCE_DE_FUITE: float = 9.0
# La litière penche (degrés) du côté du porteur qui manque.
const PENTE_LITIERE: float = 7.0
# La litière cassée reste à terre ce temps (s), puis s'enfonce dans le sol.
const DUREE_LITIERE_CASSEE: float = 6.0
const COULEUR_MAT := Color(1.0, 0.82, 0.35)

@export_group("Litière")
## Le pion qui la porte (deux fois).
@export var scene_porteur: PackedScene
@export var part_des_degats_litiere: float = 0.5
## Sa vitesse avec un seul porteur (part de la vitesse normale), et à pied (m/s).
@export var allure_un_porteur: float = 0.45
@export var vitesse_a_pied: float = 4.0
@export_group("Ordre")
## L'ordre (une Attaque sans dégâts) ; il attend la fin du tour de son camp : moins de ... s.
@export var attaque_ordre: Attaque
@export var recharge_ordre: float = 22.0
@export var fin_du_tour: float = 2.4
@export_group("Échec et mat")
@export var duree_du_mat: float = 4.0
@export_group("")

## Ses porteurs : devant, derrière (null : il est tombé).
var porteurs: Array[Ennemi] = [null, null]
var a_pied: bool = false
var porteurs_appeles: bool = false
var temps_de_chute: float = 0.0
var temps_avant_ordre: float = 5.0


func _avant_le_modele() -> void:
	if modele != null:
		# Une copie de sa fiche : sa réaction aux coups change quand il est à pied.
		modele = modele.duplicate() as DescriptionModele


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	if not porteurs_appeles:
		porteurs_appeles = true
		_appeler_les_porteurs()
	temps_avant_ordre = maxf(temps_avant_ordre - delta, 0.0)
	temps_de_chute = maxf(temps_de_chute - delta, 0.0)
	super(delta)


# --- La litière --------------------------------------------------------------------------------

func _appeler_les_porteurs() -> void:
	if scene_porteur == null:
		a_pied = true
		return
	for i in 2:
		var pion := scene_porteur.instantiate() as PionGladiateur
		pion.camp = camp
		_preparer_le_porteur(pion)
		get_parent().add_child(pion)
		porteurs[i] = pion
		pion.global_position = place_du_porteur(pion)
		pion.prendre_la_litiere(self)
		add_collision_exception_with(pion)
		pion.reset_physics_interpolation()


# Il a la difficulté de la salle, comme César ; il rapporte moins qu'un pion venu seul.
func _preparer_le_porteur(pion: Ennemi) -> void:
	pion.renforcer_vie(multiplicateur_vie_invocations)
	pion.multiplicateur_vie_invocations = multiplicateur_vie_invocations
	pion.multiplicateur_degats = multiplicateur_degats
	pion.experience_donnee *= 0.5
	pion.or_donne = roundi(pion.or_donne * 0.5)
	pion.essence_donnee = 0


## La place de ce porteur, sous son brancard.
func place_du_porteur(porteur: Ennemi) -> Vector3:
	var cote := 1.0 if porteurs[0] == porteur else -1.0
	return global_position + direction_regard() * ECART_PORTEURS * cote


func perdre_un_porteur(porteur: Ennemi) -> void:
	for i in 2:
		if porteurs[i] == porteur:
			porteurs[i] = null
	if a_pied or etat == Etat.MORT:
		return
	if nombre_de_porteurs() == 0:
		_tomber_de_la_litiere()
	else:
		ChiffreDegats.afficher_texte(self, "Doucement !", couleur_du_camp())


func nombre_de_porteurs() -> int:
	var nombre := 0
	for porteur in porteurs:
		if is_instance_valid(porteur):
			nombre += 1
	return nombre


func couleur_du_camp() -> Color:
	return Camp.couleur(camp)


func _tomber_de_la_litiere() -> void:
	a_pied = true
	temps_de_chute = DUREE_CHUTE
	Ressenti.quand_explosion()
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 0.4, 1.8,
		COULEUR_MAT)
	ChiffreDegats.afficher_texte(self, "À moi, la garde !", couleur_du_camp())
	statuts.hauteur_textes = 2.4
	if modele_anime == null:
		return
	modele.anim_touche = "Touche_a_pied"
	modele_anime.changer_de_posture("Peur", "Course")
	modele_anime.jouer_action(ANIM_CHUTE, DUREE_CHUTE)
	# (Juste avant la fin de sa chute : ensuite, ses animations n'ont plus de litière.)
	get_tree().create_timer(DUREE_CHUTE * 0.93, false).timeout.connect(_laisser_la_litiere)


# La litière cassée reste là où elle est tombée : une copie figée, qui ne le suit plus.
func _laisser_la_litiere() -> void:
	if etat == Etat.MORT or modele_anime == null or get_parent() == null:
		return
	var litiere := modele_anime.find_child(LITIERE, true, false) as MeshInstance3D
	if litiere == null or litiere.mesh == null:
		return
	var copie := MeshInstance3D.new()
	copie.mesh = litiere.mesh
	if litiere.skin != null:
		copie.mesh = litiere.bake_mesh_from_current_skeleton_pose()
	for i in litiere.get_surface_override_material_count():
		copie.set_surface_override_material(i, litiere.get_active_material(i))
	get_parent().add_child(copie)
	copie.global_transform = litiere.global_transform
	litiere.visible = false
	var disparition := copie.create_tween()
	disparition.tween_interval(DUREE_LITIERE_CASSEE)
	disparition.tween_property(copie, "position:y", copie.position.y - 2.0, 1.2)
	disparition.tween_callback(copie.queue_free)


# --- Fuir et ordonner --------------------------------------------------------------------------

func _poursuivre(delta: float) -> Vector3:
	if cible == null or temps_de_chute > 0.0:
		return Vector3.ZERO
	# À pied, il oublie même les règles : il court, son tour ou pas.
	if Camp.attend(self) and not a_pied:
		return Vector3.ZERO
	if _peut_ordonner():
		attaque_en_cours = attaque_ordre
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	var vers := cible.global_position - global_position
	vers.y = 0.0
	if vers.length() > DISTANCE_DE_FUITE:
		_tourner_vers_cible(delta * 0.4)
		return Vector3.ZERO
	var direction := _direction_de_fuite(cible.global_position)
	_tourner_vers_le_sens(direction, delta)
	if a_pied:
		return direction * vitesse_a_pied
	# (Une litière ne tourne pas d'un coup : elle avance dans le sens où elle est tournée.)
	var allure := 1.0 if nombre_de_porteurs() == 2 else allure_un_porteur
	var alignee := maxf(direction_regard().dot(direction), 0.0)
	return direction * vitesse * allure * alignee


func _peut_ordonner() -> bool:
	if a_pied or attaque_ordre == null or temps_avant_ordre > 0.0:
		return false
	var tour := TourDeJeu.de(self)
	return tour != null and tour.camp == camp and tour.temps_restant <= fin_du_tour \
		and Camp.pieces(self, camp).size() > 1


func _debut_attaque_active() -> void:
	temps_avant_ordre = recharge_ordre
	var tour := TourDeJeu.de(self)
	if tour != null:
		tour.rejouer(camp, tour.duree)
	ChiffreDegats.afficher_texte(self, "Rejouez !", COULEUR_MAT)


func _toucher_les_cibles() -> void:
	pass


# --- Les coups reçus ----------------------------------------------------------------------------

func _multiplicateur_degats_recus(coup: Coup) -> float:
	return super(coup) * (1.0 if a_pied else part_des_degats_litiere)


# Échec et mat : toute sa couleur s'écroule un moment.
func _mourir() -> void:
	super()
	_montrer_l_objet(LITIERE, false)
	ChiffreDegats.afficher_texte(self, "Échec et mat !", COULEUR_MAT)
	Ressenti.quand_explosion()
	for piece in Camp.pieces(self, camp):
		if piece != self:
			piece.statuts.appliquer(STATUT_GROGGY, null, null, 1, duree_du_mat - STATUT_GROGGY.duree)


# La litière penche du côté où il manque un porteur.
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	var pente := 0.0
	if not a_pied and porteurs_appeles and nombre_de_porteurs() == 1:
		pente = PENTE_LITIERE if is_instance_valid(porteurs[1]) else -PENTE_LITIERE
	modele_anime.rotation.x = lerp_angle(modele_anime.rotation.x, deg_to_rad(pente), 0.15)
