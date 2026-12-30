# destrier.gd
# Le DESTRIER, le Cavalier noir de l'Échiquier (étape 513) : un cheval de guerre sans cavalier, avec
# un étendard.
# - L'ÉTENDARD : les pièces noires autour de lui (anneau doré) attaquent plus vite. Une attaque
#   CHARGÉE ou SPÉCIALE le fait tomber : le Destrier est sonné, et l'étendard est perdu un moment.
# - Il galope autour du héros ; de trop près, il lui tourne le dos et RUE (attaque de poussée).
# - Il se cabre et SAUTE EN L, par-dessus tout, comme aux échecs : le L et l'endroit où il retombe
#   sont dessinés au sol.
class_name Destrier
extends PieceEchecs

const ETENDARD: String = "etendard"
const STATUT_CADENCE: Statut = preload("res://donnees/statuts/cadence_etendard.tres")
const INTERVALLE_AURA: float = 0.4
const COULEUR_ETENDARD := Color(1.0, 0.8, 0.35)
# Les tailles (m) de la petite branche du L ; la grande est deux fois plus longue.
const TAILLES_DU_L: Array[float] = [1.8, 2.4, 3.0, 3.6]
const HAUTEUR_DU_SAUT: float = 1.5

@export_group("Étendard")
@export var rayon_etendard: float = 7.0
## Temps (s) avant de relever son étendard.
@export var delai_etendard: float = 14.0
@export_group("Galop")
@export var rayon_du_galop: float = 5.5
@export_group("Ruade (l'« attaque » de l'ennemi)")
@export var distance_ruade: float = 2.7
@export var recharge_ruade: float = 3.0
@export_group("Saut en L")
## Une Attaque : ses dégâts sont ceux de l'atterrissage ; sa phase active est le vol.
@export var attaque_saut: Attaque
@export var recharge_saut: float = 6.0
@export var rayon_atterrissage: float = 1.9
@export_group("")

var a_son_etendard: bool = true
## Arraché, il reste planté à côté de lui tant qu'il est sonné (son animation l'y plante).
var etendard_a_terre: bool = false
var temps_sans_etendard: float = 0.0
var temps_avant_aura: float = 0.0
var anneau: AnneauEtendard = null
var temps_avant_ruade: float = 0.5
var temps_avant_saut: float = 3.0
var sens_du_galop: float = 1.0
var temps_avant_demi_tour: float = 3.0
## Le saut en cours : départ, coin du L, arrivée, et ce qui est dessiné au sol.
var depart: Vector3 = Vector3.ZERO
var coin: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.ZERO
var atterrissage: FrappeAuSol = null
var trace_du_l: TraceEnL = null
var en_vol: bool = false
var couches: Vector2i = Vector2i.ZERO


func _avant_le_modele() -> void:
	sonne = AnimationSonne.new("Tombe", 0.6, "Tombe_boucle", 1.6)


func _ready() -> void:
	super()
	sens_du_galop = 1.0 if randf() < 0.5 else -1.0
	anneau = AnneauEtendard.new()
	anneau.rayon = rayon_etendard
	add_child(anneau)
	anneau.visible = false


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_ruade = maxf(temps_avant_ruade - delta, 0.0)
	temps_avant_saut = maxf(temps_avant_saut - delta, 0.0)
	super(delta)
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	_porter_l_etendard(delta)
	if en_vol and etat == Etat.ACTIVE:
		_voler()


# --- L'étendard --------------------------------------------------------------------------------

func _porter_l_etendard(delta: float) -> void:
	if etendard_a_terre and not statuts.est_immobilise():
		etendard_a_terre = false
		_montrer_l_objet(ETENDARD, false)
		EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 0.6, 1.2,
			COULEUR_ETENDARD)
	if not a_son_etendard:
		temps_sans_etendard -= delta
		if temps_sans_etendard <= 0.0 and etat == Etat.POURSUITE:
			a_son_etendard = true
			etendard_a_terre = false
			_montrer_l_objet(ETENDARD, true)
			ChiffreDegats.afficher_texte(self, "Étendard relevé !", COULEUR_ETENDARD)
	anneau.visible = a_son_etendard
	temps_avant_aura -= delta
	if not a_son_etendard or temps_avant_aura > 0.0:
		return
	temps_avant_aura = INTERVALLE_AURA
	for piece in Camp.pieces(self, camp):
		if piece.global_position.distance_to(global_position) <= rayon_etendard:
			piece.statuts.appliquer(STATUT_CADENCE, self)


func recevoir_coup(coup: Coup) -> void:
	var gros := coup.est_fort()
	if gros and a_son_etendard and temps_apparition <= 0.0 and etat != Etat.MORT and not en_vol:
		_perdre_l_etendard()
	super(coup)


func _perdre_l_etendard() -> void:
	a_son_etendard = false
	temps_sans_etendard = delai_etendard
	anneau.visible = false
	etendard_a_terre = true
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 1.4, 1.4,
		COULEUR_ETENDARD)
	ChiffreDegats.afficher_texte(self, "Étendard à terre !", COULEUR_ETENDARD)
	Ressenti.quand_explosion()
	if etat == Etat.PREPARATION or etat == Etat.ACTIVE:
		_changer_etat(Etat.ETOURDI)
	_sonner(STATUT_GROGGY.duree)


# --- Galoper autour du héros --------------------------------------------------------------------

func _poursuivre(delta: float) -> Vector3:
	if cible == null or Camp.attend(self):
		return super(delta)
	var depuis := global_position - cible.global_position
	depuis.y = 0.0
	var distance := depuis.length()
	if distance <= distance_ruade and temps_avant_ruade <= 0.0:
		attaque_en_cours = attaque
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	if attaque_saut != null and temps_avant_saut <= 0.0 and _preparer_un_saut():
		return Vector3.ZERO
	temps_avant_demi_tour -= delta
	if temps_avant_demi_tour <= 0.0:
		temps_avant_demi_tour = randf_range(3.0, 6.0)
		sens_du_galop = -sens_du_galop
	# Le prochain point de son cercle, un peu plus loin dans le sens du galop.
	var place := depuis.normalized().rotated(Vector3.UP, deg_to_rad(35.0) * sens_du_galop)
	var direction := direction_vers(
		_au_sol_le_plus_proche(cible.global_position + place * rayon_du_galop), delta)
	_tourner_vers_le_sens(direction, delta)
	return direction * vitesse


# --- La ruade ------------------------------------------------------------------------------------

# Pour ruer, il présente sa croupe ; pour sauter, il regarde où il va.
func _tourner_vers_cible(delta: float) -> void:
	if etat == Etat.PREPARATION and attaque_en_cours == attaque and cible != null:
		_tourner_vers_le_sens(global_position - cible.global_position, delta * 1.6)
		return
	if attaque_en_cours == attaque_saut and etat != Etat.POURSUITE:
		_tourner_vers_le_sens(coin - depart, delta)
		return
	super(delta)


func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_saut:
		_decoller()
	else:
		temps_avant_ruade = recharge_ruade


# Ses sabots frappent DERRIÈRE lui.
func _toucher_les_cibles() -> void:
	if attaque_en_cours == attaque_saut:
		return
	var derriere := -direction_regard()
	var touches := attaque.trouver_cibles(self, derriere, GROUPE_CIBLES)
	touches.append_array(attaque.trouver_cibles(self, derriere, GROUPE_ALLIES))
	touches.append_array(attaque.trouver_cibles(self, derriere, EsquiveParfaite.GROUPE))
	for touche in touches:
		if touche in cibles_touchees or not touche.has_method("recevoir_coup"):
			continue
		cibles_touchees.append(touche)
		touche.call("recevoir_coup",
			attaque.creer_coup(self, touche.global_position - global_position))


# --- Le saut en L --------------------------------------------------------------------------------

# Il cherche le L (huit sens, quatre tailles) qui retombe le plus près du héros.
func _preparer_un_saut() -> bool:
	var meilleure := rayon_atterrissage + 0.6
	var trouve := false
	for petit in TAILLES_DU_L:
		for i in 8:
			var grand_sens := Vector3.FORWARD.rotated(Vector3.UP, PI / 2.0 * floorf(i / 2.0))
			var cote := grand_sens.rotated(Vector3.UP, PI / 2.0 * (1.0 if i % 2 == 0 else -1.0))
			var tournant := global_position + grand_sens * petit * 2.0
			var fin := tournant + cote * petit
			var ecart := Vector2(fin.x - cible.global_position.x, fin.z - cible.global_position.z)
			if ecart.length() >= meilleure or not _peut_atterrir(fin):
				continue
			meilleure = ecart.length()
			trouve = true
			coin = tournant
			arrivee = fin
	if not trouve:
		temps_avant_saut = 0.6
		return false
	depart = global_position
	attaque_en_cours = attaque_saut
	_dessiner_le_saut()
	_changer_etat(Etat.PREPARATION)
	return true


func _peut_atterrir(point: Vector3) -> bool:
	var sol := _au_sol_le_plus_proche(point)
	if Vector2(sol.x - point.x, sol.z - point.z).length() > 0.25:
		return false
	return Camp.place_libre(self, point, 1.1).distance_to(sol) < 0.4


# Le L doré, et le disque où il retombe.
func _dessiner_le_saut() -> void:
	trace_du_l = TraceEnL.new()
	trace_du_l.points = [depart, coin, arrivee]
	trace_du_l.couleur = attaque_saut.couleur
	get_parent().add_child(trace_du_l)
	atterrissage = FrappeAuSol.new()
	atterrissage.attaque = attaque_saut
	atterrissage.source = self
	atterrissage.rayon = rayon_atterrissage
	atterrissage.couleur = attaque_saut.couleur
	atterrissage.scene_impact = SCENE_POUSSIERE
	atterrissage.delai = (attaque_saut.duree_preparation + attaque_saut.duree_active) \
		/ _rythme_attaque()
	atterrissage.position = (get_parent() as Node3D).to_local(arrivee)
	get_parent().add_child(atterrissage)


# En l'air, il passe par-dessus tout : plus de collisions jusqu'à l'atterrissage.
func _decoller() -> void:
	en_vol = true
	temps_avant_saut = recharge_saut
	couches = Vector2i(collision_layer, collision_mask)
	collision_layer = 0
	collision_mask = 0


# Il suit le L : la grande branche, puis la petite.
func _voler() -> void:
	var part := clampf(temps_dans_etat / maxf(attaque_saut.duree_active, 0.01), 0.0, 1.0)
	var place := depart.lerp(coin, part * 1.5) if part < 2.0 / 3.0 \
		else coin.lerp(arrivee, part * 3.0 - 2.0)
	velocity = Vector3.ZERO
	global_position = Vector3(place.x, depart.y, place.z)
	_soulever(sin(PI * part) * HAUTEUR_DU_SAUT)
	if part > 2.0 / 3.0:
		_tourner_vers_le_sens(arrivee - coin, get_physics_process_delta_time())


# (Son modèle, ou le corps simple s'il n'en a pas.)
func _soulever(hauteur: float) -> void:
	var image: Node3D = modele_anime if modele_anime != null else corps
	image.position.y = hauteur


func _atterrir() -> void:
	en_vol = false
	collision_layer = couches.x
	collision_mask = couches.y
	_soulever(0.0)
	# Le héros (ou une autre pièce) s'est mis juste là : il retombe à côté.
	var place := Camp.place_libre(self, arrivee, 0.8)
	if place == Vector3.INF:
		place = depart
	global_position = Vector3(place.x, depart.y, place.z)
	reset_physics_interpolation()


func _changer_etat(nouvel_etat: Etat) -> void:
	if en_vol and nouvel_etat != Etat.ACTIVE:
		_atterrir()
	elif etat == Etat.PREPARATION and attaque_en_cours == attaque_saut \
			and nouvel_etat != Etat.ACTIVE:
		# Interrompu avant de sauter.
		temps_avant_saut = recharge_saut * 0.5
		if is_instance_valid(atterrissage):
			atterrissage.queue_free()
	if nouvel_etat != Etat.PREPARATION and nouvel_etat != Etat.ACTIVE:
		if is_instance_valid(trace_du_l):
			trace_du_l.effacer()
		trace_du_l = null
	super(nouvel_etat)


# (En l'air, rien ne l'interrompt ni ne le touche.)
func peut_etre_touche() -> bool:
	return super() and not en_vol


func _mettre_a_jour_visuel() -> void:
	# La zone rouge de la ruade est derrière lui ; celle du saut est dessinée au sol à part.
	visuel_arc.rotation.y = PI if attaque_en_cours == attaque else 0.0
	super()
	if attaque_en_cours == attaque_saut:
		visuel_arc.cacher()


func _animer_modele(teinte: Color) -> void:
	if etat == Etat.PREPARATION and etat_anime != Etat.PREPARATION \
			and attaque_en_cours == attaque_saut:
		modele_anime.jouer_action("Cabre", attaque_saut.duree_preparation)
		etat_anime = Etat.PREPARATION
		attaque_animee = attaque_saut
	elif etat == Etat.ACTIVE and etat_anime != Etat.ACTIVE and attaque_en_cours == attaque_saut:
		modele_anime.jouer_action("Saut", attaque_saut.duree_active)
	super(teinte)
