# technique_corbeaux.gd
# MEURTRE DE CORBEAUX (étape 582, coup de l'arme de jet, demande du 28/12/2026) : le héros ouvre les
# bras, et six corbeaux tranchants apparaissent, trois à sa droite et trois à sa gauche. Un
# demi-souffle plus tard ils partent en ligne droite et se CROISENT sur l'ennemi : 6 × 12 dégâts, il
# tombe à terre, et le sol est coupé en dés de pierre. (Ce que fait un corbeau : CorbeauTranchant.)
# C'est un coup LENT, comme le Fend-terre : toute la préparation sert à les faire venir.
# Coupé avant qu'ils partent (roulade, coup reçu...) : ils se défont en plumes.
class_name TechniqueCorbeaux
extends TechniqueCoup

## La place des corbeaux de droite, par rapport au héros : (vers la droite, vers le haut, vers
## l'arrière), en mètres. Ceux de gauche sont en miroir.
@export var places: PackedVector3Array = PackedVector3Array([
	Vector3(1.15, 1.35, -0.35), Vector3(1.85, 1.9, 0.15), Vector3(2.4, 1.2, 0.75),
])
## Part de la préparation où sortent le premier et le dernier.
@export var premier_a: float = 0.08
@export var dernier_a: float = 0.7
## Temps (s) entre deux départs.
@export var intervalle: float = 0.045
## Il vise dans ce cône devant le héros (degrés) ; sans ennemi, à cette distance (m).
@export var angle_visee: float = 80.0
@export var distance_sans_cible: float = 6.0

var corbeaux: Array[CorbeauTranchant] = []
var cible: Ennemi = null
var partis: int = -1
var temps: float = 0.0
var le_lancer := {"compte": false}
var le_vol := {}


func lance_les_tirs() -> bool:
	return true


func commencer() -> void:
	cible = ennemi_devant(attaque.portee_projectile, angle_visee)
	if cible != null:
		tourner_vers(cible.global_position)
	var modele := joueur.modele_anime
	if modele != null and not modele.a_l_animation(attaque.animation):
		# Sans l'animation de l'atelier 3D : les bras levés, puis son geste de lancer.
		modele.lever_les_bras(attaque.duree_preparation / combat.vitesse_du_coup())


func frapper() -> void:
	partis = 0
	temps = intervalle
	var modele := joueur.modele_anime
	if modele != null and not modele.a_l_animation(attaque.animation):
		jouer_animation("", Attaque.Geste.LANCER, 0.36 / combat.vitesse_du_coup())
	joueur.elastique.rebondir(0.8)


func _physics_process(delta: float) -> void:
	if combat == null or combat.technique != self:
		return
	if cible != null and (not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT):
		cible = null
	if partis < 0:
		_faire_venir()
	else:
		_faire_partir(delta)
	_tenir_les_autres()


# Un à droite, un à gauche, un à droite... du plus proche au plus loin.
func _faire_venir() -> void:
	var total := places.size() * 2
	var part := combat._progression(attaque.duree_preparation)
	while corbeaux.size() < total:
		var rang := corbeaux.size()
		if part < lerpf(premier_a, dernier_a, rang / float(total - 1)):
			return
		_creer_un_corbeau(rang)


func _creer_un_corbeau(rang: int) -> void:
	var corbeau := attaque.scene_projectile.instantiate() as CorbeauTranchant
	combat._preparer_projectile(corbeau, attaque, le_lancer)
	corbeau.direction = joueur.direction_regard()
	corbeau.le_vol = le_vol
	joueur.get_parent().add_child(corbeau)
	corbeaux.append(corbeau)
	corbeau.tenir(_place_du(rang), _croisement())
	corbeau.reset_physics_interpolation()


# (Toute la préparation doit y passer : s'il en manque au moment de partir, ils sortent.)
func _faire_partir(delta: float) -> void:
	while corbeaux.size() < places.size() * 2:
		_creer_un_corbeau(corbeaux.size())
	temps += delta * combat.vitesse_du_coup()
	while partis < corbeaux.size() and temps >= intervalle:
		temps -= intervalle
		var corbeau := corbeaux[partis]
		partis += 1
		if is_instance_valid(corbeau):
			corbeau.cible = cible
			corbeau.filer(_croisement())


func _tenir_les_autres() -> void:
	for rang in range(maxi(partis, 0), corbeaux.size()):
		if is_instance_valid(corbeaux[rang]):
			corbeaux[rang].tenir(_place_du(rang), _croisement())


# À côté du héros (jamais de l'autre côté d'un mur : il s'approche de lui s'il le faut).
func _place_du(rang: int) -> Vector3:
	var place := places[floori(rang / 2.0)]
	var cote := 1.0 if rang % 2 == 0 else -1.0
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var droite := devant.cross(Vector3.UP)
	var pied := joueur.global_position
	var depuis := pied + Vector3.UP * place.y
	var ecart := droite * cote * place.x - devant * place.z
	var requete := PhysicsRayQueryParameters3D.create(depuis, depuis + ecart * 1.15)
	requete.exclude = [joueur.get_rid()]
	var choc := get_world_3d().direct_space_state.intersect_ray(requete)
	if not choc.is_empty() and Projectile.est_un_obstacle(choc["collider"] as Node3D):
		ecart *= clampf(depuis.distance_to(choc["position"]) / ecart.length() - 0.2, 0.15, 1.0)
	return depuis + ecart


# Là où ils se croisent : le corps de l'ennemi, même en l'air.
func _croisement() -> Vector3:
	if cible != null:
		return cible.global_position \
			+ Vector3.UP * (0.85 + ProjectionEnnemi.hauteur_de(cible))
	var devant := _au_sol(joueur.direction_regard()).normalized()
	return joueur.global_position + devant * distance_sans_cible + Vector3.UP * 0.85


# Ceux qui ne sont pas partis se défont. (Le coup allait à son terme : ils sont tous partis.)
func terminer() -> void:
	for rang in range(maxi(partis, 0), corbeaux.size()):
		if is_instance_valid(corbeaux[rang]):
			corbeaux[rang].se_defaire()
	corbeaux.clear()
