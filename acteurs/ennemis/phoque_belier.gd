# phoque_belier.gd
# Le PHOQUE-BÉLIER (Glacier, étape 298) : un gros phoque à cornes de bélier (modèle fait dans
# l'atelier 3D). Il avance lentement et donne des coups de cornes quand on est tout près, mais
# surtout il fait des GLISSADES :
# - il se prépare (le couloir est annoncé au sol), puis se jette sur le ventre et glisse tout
#   droit, très vite (10 m/s), pendant 3 s au plus ;
# - c'est une attaque de POUSSÉE (Attaque.poussee, étape 295) : le héros touché est projeté en
#   arrière, et tombe s'il heurte un mur ;
# - il REBONDIT sur les murs (2 fois) ; au 3e mur, il s'arrête ;
# - il laisse une TRAÎNÉE DE VERGLAS (TraineeVerglas, 4 s) sur laquelle le héros glisse ;
# - un coup de VENT le DÉVIE pendant qu'il glisse (il part dans le sens du coup) ; les autres
#   coups ne l'arrêtent pas (sauf un gros coup, Coup.interrompt).
# Coop : le serveur le fait glisser et rebondir ; la traînée est recopiée sur les téléphones (une
# FrappeAuSol) ; un coup de vent sur un miroir passe au serveur par le statut « Dévié ».
class_name PhoqueBelier
extends Ennemi

const STATUT_DEVIE: Statut = preload("res://donnees/statuts/devie.tres")
const STATUT_VERGLAS: Statut = preload("res://donnees/statuts/verglas.tres")
const ELEMENT_VENT: Element = preload("res://donnees/elements/vent.tres")
const ANIM_CHARGE: String = "Charge"
const ANIM_GLISSADE: String = "Glissade"
const COULEUR_GLACE := Color(0.75, 0.92, 1.0)
# Dans l'animation « Charge », il se jette en avant entre 45 et 55 % : on la cale pour qu'il
# touche le sol à la fin de sa préparation.
const PART_ELAN_CHARGE: float = 0.55
# Le couloir annoncé au sol pendant qu'il se prépare (m) : la glissade va bien plus loin, mais
# un couloir de 30 m couvrirait toute la salle.
const LONGUEUR_ANNONCE: float = 8.0
# Un même mur ne compte qu'une fois : deux rebonds sont séparés d'au moins ce temps (s).
const ECART_REBONDS: float = 0.15
# Un mur : une surface presque verticale (le sol a une normale vers le haut).
const PENTE_MUR: float = 0.5

## La glissade (attaque de poussée ; « avancee » / « duree_active » = sa vitesse).
@export var attaque_glissade: Attaque
## Il glisse si le héros est entre ces deux distances (m), et qu'il le voit.
@export var distance_min_glissade: float = 4.0
@export var distance_max_glissade: float = 14.0
## Temps (s) entre deux glissades.
@export var recharge_glissade: float = 6.0
## Nombre de rebonds sur les murs ; au mur suivant, il s'arrête.
@export var rebonds_max: int = 2
## Une plaque de verglas tous les « ecart_trainee » m, de ce rayon, qui dure « duree_trainee » s.
@export var ecart_trainee: float = 2.8
@export var rayon_trainee: float = 1.3
@export var duree_trainee: float = 4.0

var temps_avant_glissade: float = 2.5
var rebonds: int = 0
var temps_depuis_rebond: float = 0.0
var distance_trainee: float = 0.0
var dernier_point: Vector3 = Vector3.ZERO
## Le sens du dernier coup de vent reçu en glissade (ZERO : inconnu, il s'éloigne du héros).
var sens_devie: Vector3 = Vector3.ZERO
# Une copie de la glissade, au couloir raccourci, pour l'annonce au sol.
var annonce_glissade: Attaque = null


func _ready() -> void:
	super()
	statuts.statut_applique.connect(_quand_statut_applique)
	if attaque_glissade != null:
		annonce_glissade = attaque_glissade.copier()
		annonce_glissade.avancee = LONGUEUR_ANNONCE


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_glissade = maxf(temps_avant_glissade - delta, 0.0)
	var glissait := en_glissade()
	super(delta)
	if en_glissade():
		if not glissait:
			_commencer_la_glissade()
		_apres_un_pas_de_glissade(delta)


## Vrai pendant qu'il glisse sur le ventre (la phase active de la glissade).
func en_glissade() -> bool:
	return etat == Etat.ACTIVE and attaque_en_cours != null \
		and attaque_en_cours == attaque_glissade


# Il glisse si le héros est à bonne distance (et qu'il le voit) ; sinon, coup de cornes de près.
func _choisir_attaque(distance: float) -> Attaque:
	var bonne_distance := distance >= distance_min_glissade and distance <= distance_max_glissade
	if attaque_glissade != null and temps_avant_glissade <= 0.0 and bonne_distance \
			and _voit_la_cible():
		return attaque_glissade
	return super(distance)


func _commencer_la_glissade() -> void:
	# La prochaine glissade : « recharge_glissade » s après la fin de celle-ci (au plus tard).
	temps_avant_glissade = recharge_glissade + attaque_glissade.duree_active
	rebonds = 0
	temps_depuis_rebond = ECART_REBONDS
	distance_trainee = ecart_trainee
	dernier_point = global_position


# Après chaque pas de la glissade : les murs (rebond ou arrêt) et la traînée de verglas.
func _apres_un_pas_de_glissade(delta: float) -> void:
	temps_depuis_rebond += delta
	for index in get_slide_collision_count():
		var contact := get_slide_collision(index)
		var normale := contact.get_normal()
		if absf(normale.y) >= PENTE_MUR:
			continue
		if not Projectile.est_un_obstacle(contact.get_collider() as Node3D):
			continue
		_heurter_un_mur(normale, contact.get_position())
		break
	if not en_glissade():
		return
	var pas := global_position - dernier_point
	pas.y = 0.0
	distance_trainee += pas.length()
	dernier_point = global_position
	if distance_trainee >= ecart_trainee:
		distance_trainee = 0.0
		_poser_du_verglas()


# Un mur : il rebondit (comme une bille), ou s'arrête au mur de trop.
func _heurter_un_mur(normale: Vector3, point: Vector3) -> void:
	if temps_depuis_rebond < ECART_REBONDS:
		return
	temps_depuis_rebond = 0.0
	rebonds += 1
	EffetPonctuel.creer(PlaqueVerglas.SCENE_GIVRE, get_parent(), point, 1.0, COULEUR_GLACE)
	if rebonds > rebonds_max:
		Ressenti.quand_explosion()
		_changer_etat(Etat.RECUPERATION)
		return
	var sens := direction_regard()
	sens.y = 0.0
	var mur := Vector3(normale.x, 0.0, normale.z).normalized()
	_tourner_vers_le_sens(sens.bounce(mur))
	# Il peut toucher de nouveau le héros après un rebond.
	cibles_touchees.clear()


func _tourner_vers_le_sens(sens: Vector3) -> void:
	var a_plat := Vector3(sens.x, 0.0, sens.z)
	if a_plat.length() < 0.01:
		return
	a_plat = a_plat.normalized()
	rotation.y = atan2(-a_plat.x, -a_plat.z)


func _poser_du_verglas() -> void:
	var plaque := TraineeVerglas.new()
	plaque.source = self
	plaque.rayon = rayon_trainee
	plaque.delai = 0.05
	plaque.couleur = PlaqueVerglas.COULEUR
	plaque.duree_plaque = duree_trainee
	plaque.statut_glissade = STATUT_VERGLAS
	plaque.top_level = true
	plaque.position = global_position
	get_parent().add_child(plaque)


# En glissade, un coup de vent le dévie. Les autres coups ne l'arrêtent pas.
func recevoir_coup(coup: Coup) -> void:
	if en_glissade() and coup.elements.has(ELEMENT_VENT):
		var sens := Vector3(coup.direction.x, 0.0, coup.direction.z)
		if sens.length() > 0.01:
			sens_devie = sens.normalized()
		statuts.appliquer(STATUT_DEVIE, null)
	super(coup)


func _est_interrompu_par(coup: Coup) -> bool:
	if en_glissade():
		return interrompu_par_les_coups and coup.interrompt
	return super(coup)


# « Dévié » (posé ici, ou sur son miroir d'un téléphone puis envoyé au serveur) : il part dans
# le sens du coup de vent, ou à l'opposé du héros le plus proche si ce sens n'est pas connu.
func _quand_statut_applique(statut: Statut) -> void:
	if statut.tag != STATUT_DEVIE.tag or miroir or not en_glissade():
		return
	var sens := sens_devie
	sens_devie = Vector3.ZERO
	if sens == Vector3.ZERO:
		var heros := _heros_le_plus_proche()
		if heros != null:
			sens = global_position - heros.global_position
	_tourner_vers_le_sens(sens)
	ChiffreDegats.afficher_texte(self, "Dévié !", STATUT_DEVIE.couleur)


func _heros_le_plus_proche() -> Node3D:
	var meilleur: Node3D = null
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var heros := noeud as Node3D
		if heros == null:
			continue
		if meilleur == null or global_position.distance_to(heros.global_position) \
				< global_position.distance_to(meilleur.global_position):
			meilleur = heros
	return meilleur


# Pendant qu'il se prépare : un couloir raccourci au sol (la glissade, elle, va bien plus loin).
func _mettre_a_jour_visuel() -> void:
	super()
	if etat == Etat.PREPARATION and attaque_en_cours == attaque_glissade \
			and annonce_glissade != null:
		var duree := maxf(attaque_glissade.duree_preparation, 0.01)
		var avancement := clampf(temps_dans_etat / duree, 0.0, 1.0)
		visuel_arc.montrer(annonce_glissade, 0.2 + 0.25 * avancement, true, 1.0, avancement)


# La glissade : il se jette sur le ventre à la fin de sa préparation (« Charge »), puis glisse
# (« Glissade », qui tourne ensuite en boucle comme une course).
func _animer_modele(teinte: Color) -> void:
	if attaque_en_cours == attaque_glissade and attaque_glissade != null:
		var nouvelle := etat_anime != Etat.PREPARATION or attaque_animee != attaque_glissade
		if etat == Etat.PREPARATION and nouvelle:
			var preparation := attaque_glissade.duree_preparation / maxf(_rythme_attaque(), 0.01)
			modele_anime.jouer_action(ANIM_CHARGE, preparation / PART_ELAN_CHARGE)
			attaque_animee = attaque_glissade
			etat_anime = Etat.PREPARATION
		elif etat == Etat.ACTIVE and etat_anime == Etat.PREPARATION:
			modele_anime.jouer_action(ANIM_GLISSADE, 0.6)
	super(teinte)
