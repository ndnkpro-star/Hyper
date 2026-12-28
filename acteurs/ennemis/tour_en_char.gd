# tour_en_char.gd
# La TOUR EN CHAR (l'Échiquier, étape 512) : une tour d'échecs debout dans un char romain, tirée par
# deux cavaliers. Elle se déplace comme une tour : TOUT DROIT, jamais en diagonale.
# - Elle se place à la verticale ou à l'horizontale du héros, puis se prépare (1 s) : une bande
#   rouge montre tout le chemin de sa charge, jusqu'au mur.
# - Elle FONCE jusqu'au mur : le héros touché est projeté (attaque de poussée).
# - Elle s'écrase dans le mur : elle est SONNÉE 2 s. C'est le moment de la frapper.
class_name TourEnChar
extends PieceEchecs

const ANIM_VISE: String = "Vise"
const ANIM_CHARGE: String = "Charge"
# Alignée : le héros est à moins de ... m de sa ligne ou de sa colonne.
const MARGE_ALIGNEE: float = 0.55
# Les rayons qui cherchent le mur : à cette hauteur (m), un au milieu et un de chaque côté.
const HAUTEUR_RAYON: float = 0.8
const DEMI_LARGEUR: float = 0.85
# La longueur de la bande annoncée est arrondie (une forme par longueur est gardée en mémoire).
const PAS_ANNONCE: float = 0.5
const LONGUEUR_MAX: float = 34.0
const COULEUR_CHOC := Color(0.95, 0.85, 0.6)
## Son corps est large : les coups du héros comptent cette épaisseur (m).
const RAYON_CORPS: float = 1.35

@export_group("Charge")
@export var recharge_charge: float = 2.6
@export var distance_min_charge: float = 1.2
@export var distance_max_charge: float = 20.0
## Sonnée contre un mur (s).
@export var duree_choc: float = 2.0

var temps_avant_charge: float = 1.0
var sens_charge: Vector3 = Vector3.FORWARD
## La copie de son attaque montrée au sol, longue comme le chemin jusqu'au mur.
var annonce: Attaque = null


func _avant_le_modele() -> void:
	sonne = AnimationSonne.new("Choc", 0.5, "Choc_boucle", 1.6)
	set_meta(Attaque.META_RAYON, RAYON_CORPS)


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_charge = maxf(temps_avant_charge - delta, 0.0)
	var chargeait := _en_charge()
	super(delta)
	if chargeait and etat != Etat.MORT and _heurte_un_mur():
		_s_ecraser()


func _en_charge() -> bool:
	return etat == Etat.ACTIVE and attaque_en_cours == attaque


# Elle rejoint la ligne ou la colonne du héros (la plus proche), puis charge.
func _poursuivre(delta: float) -> Vector3:
	if cible == null or Camp.attend(self):
		return Vector3.ZERO
	var vers := cible.global_position - global_position
	vers.y = 0.0
	var sur_la_colonne := absf(vers.x) <= absf(vers.z)
	var ecart := absf(vers.x) if sur_la_colonne else absf(vers.z)
	var distance := absf(vers.z) if sur_la_colonne else absf(vers.x)
	var sens := Vector3(0.0, 0.0, signf(vers.z)) if sur_la_colonne \
		else Vector3(signf(vers.x), 0.0, 0.0)
	if ecart <= MARGE_ALIGNEE:
		_tourner_vers_le_sens(sens, delta)
		var bonne_distance := distance >= distance_min_charge and distance <= distance_max_charge
		if temps_avant_charge <= 0.0 and bonne_distance and _voit_la_cible():
			_preparer_la_charge(sens)
		return Vector3.ZERO
	# Le point de sa ligne (ou de sa colonne) d'où elle verra le héros tout droit.
	var but := Vector3(cible.global_position.x, global_position.y, global_position.z)
	if not sur_la_colonne:
		but = Vector3(global_position.x, global_position.y, cible.global_position.z)
	var direction := direction_vers(but, delta)
	_tourner_vers_le_sens(direction, delta)
	return direction * vitesse


func _preparer_la_charge(sens: Vector3) -> void:
	sens_charge = sens
	attaque_en_cours = attaque
	annonce = attaque.copier()
	annonce.portee = maxf(snappedf(_longueur_jusqu_au_mur(sens), PAS_ANNONCE), 2.0)
	annonce.avancee = 0.0
	_changer_etat(Etat.PREPARATION)


# Jusqu'où elle peut foncer : trois rayons, on garde le plus court.
func _longueur_jusqu_au_mur(sens: Vector3) -> float:
	var espace := get_world_3d().direct_space_state
	var cote := sens.cross(Vector3.UP)
	var longueur := LONGUEUR_MAX
	for ecart: float in [-DEMI_LARGEUR, 0.0, DEMI_LARGEUR]:
		var depart := global_position + Vector3.UP * HAUTEUR_RAYON + cote * ecart
		var ignores: Array[RID] = [get_rid()]
		for essai in 8:
			var requete := PhysicsRayQueryParameters3D.create(
				depart, depart + sens * LONGUEUR_MAX, 1, ignores)
			var touche := espace.intersect_ray(requete)
			if touche.is_empty():
				break
			if Projectile.est_un_obstacle(touche["collider"] as Node3D):
				longueur = minf(longueur, depart.distance_to(touche["position"] as Vector3))
				break
			ignores.append(touche["rid"])
	return longueur


# Pendant qu'elle vise, elle ne suit plus le héros : sa ligne est choisie.
func _tourner_vers_cible(delta: float) -> void:
	if etat == Etat.PREPARATION:
		_tourner_vers_le_sens(sens_charge, delta * 2.5)
		return
	super(delta)


func _debut_attaque_active() -> void:
	rotation.y = atan2(-sens_charge.x, -sens_charge.z)
	temps_avant_charge = recharge_charge


func _changer_etat(nouvel_etat: Etat) -> void:
	# Interrompue pendant qu'elle visait : elle recommencera un peu plus tard.
	if etat == Etat.PREPARATION and nouvel_etat == Etat.ETOURDI:
		temps_avant_charge = maxf(temps_avant_charge, 1.0)
	super(nouvel_etat)


func _heurte_un_mur() -> bool:
	for i in get_slide_collision_count():
		var choc := get_slide_collision(i)
		var normale := choc.get_normal()
		if Projectile.est_un_obstacle(choc.get_collider() as Node3D) \
				and absf(normale.y) < 0.5 and normale.dot(sens_charge) < -0.5:
			return true
	return false


func _s_ecraser() -> void:
	Ressenti.quand_explosion()
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(),
		global_position + sens_charge * 1.4 + Vector3.UP * 0.8, 2.0, COULEUR_CHOC)
	ChiffreDegats.afficher_texte(self, "Sonnée !", COULEUR_CHOC)
	_sonner(duree_choc)
	_changer_etat(Etat.ETOURDI)


# Lancée, un coup ordinaire ne l'arrête pas.
func _est_interrompu_par(coup: Coup) -> bool:
	if _en_charge():
		return false
	return interrompu_par_les_coups and coup.interrompt


# La bande rouge, du char jusqu'au mur.
func _mettre_a_jour_visuel() -> void:
	super()
	if etat == Etat.PREPARATION and annonce != null:
		var avancement := clampf(temps_dans_etat / attaque.duree_preparation, 0.0, 1.0)
		visuel_arc.montrer(annonce, 0.2 + 0.3 * avancement, false, 1.0, avancement)


# Les chevaux grattent le sol (« Vise »), puis galopent (« Charge »).
func _animer_modele(teinte: Color) -> void:
	if etat == Etat.PREPARATION and etat_anime != Etat.PREPARATION:
		modele_anime.jouer_action(ANIM_VISE, attaque.duree_preparation)
		etat_anime = Etat.PREPARATION
		attaque_animee = attaque
	elif etat == Etat.ACTIVE:
		modele_anime.jouer_en_boucle(ANIM_CHARGE, 0.26, 0.15)
	super(teinte)
