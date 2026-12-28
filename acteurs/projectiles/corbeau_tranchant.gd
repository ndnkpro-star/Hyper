# corbeau_tranchant.gd
# Un corbeau du « Meurtre de corbeaux » (étape 582, coup de l'arme de jet, demande du 28/12/2026).
# - Il apparaît à côté du héros, dans une bouffée de plumes, et attend en battant des ailes
#   (ATTENTE : c'est la technique qui le tient à sa place, voir TechniqueCorbeaux).
# - Puis il file EN LIGNE DROITE vers le point où les six se croisent (VOL), et continue un peu
#   au-delà : ce qu'il traverse est coupé (12 dégâts) et tombe à terre.
# - Le premier qui arrive au croisement coupe le sol en dés de pierre (SolTranche).
class_name CorbeauTranchant
extends Projectile

enum Etape { ATTENTE, VOL }

## Au-delà du croisement, il vole encore tant de mètres.
@export var au_dela: float = 2.6
## Il naît en tant de secondes.
@export var duree_naissance: float = 0.16
## Les plumes de son apparition et de son départ (une scène EffetPonctuel), et leur taille (m).
@export var scene_plumes: PackedScene
@export var taille_plumes: float = 0.7
## Le sol coupé (une scène SolTranche) et le rayon (m) des dés de pierre.
@export var scene_sol: PackedScene
@export var rayon_sol: float = 1.9
## Hauteur (m) où il coupe, au-dessus du sol (ou du corps, s'il est en l'air).
@export var hauteur_coupe: float = 0.85

var etape: Etape = Etape.ATTENTE
# Le point où ils se croisent, et l'ennemi visé.
var croisement: Vector3 = Vector3.ZERO
var cible: Ennemi = null
var depart: Vector3 = Vector3.ZERO
# Partagé par les six : le sol n'est coupé qu'une fois.
var le_vol: Dictionary = {}

var _croise: bool = false


func _ready() -> void:
	super()
	add_to_group(&"pieges")
	if forme != null:
		var taille := forme.scale
		forme.scale = taille * 0.05
		create_tween().tween_property(forme, "scale", taille, duree_naissance) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# (Un instant plus tard : la technique ne l'a pas encore mis à sa place.)
	_montrer_les_plumes.call_deferred()


## La technique le tient à sa place, tourné vers le croisement.
func tenir(place: Vector3, vers: Vector3) -> void:
	global_position = place
	if Vector2(vers.x - place.x, vers.z - place.z).length() > 0.1:
		look_at(vers, Vector3.UP)


## Il part.
func filer(vers: Vector3) -> void:
	croisement = vers
	depart = global_position
	direction = global_position.direction_to(vers)
	if direction.length() < 0.5:
		direction = -global_basis.z
	etape = Etape.VOL
	var dessin := forme as FormeCorbeau
	if dessin != null:
		dessin.file = true
	# Ceux qui sont déjà contre lui au départ.
	for corps in get_overlapping_bodies():
		_quand_un_corps_entre(corps)


## Il ne partira pas (le coup est coupé) : il se défait en plumes.
func se_defaire() -> void:
	a_touche = true
	_montrer_les_plumes()
	_disparaitre()


func _montrer_les_plumes() -> void:
	EffetPonctuel.creer(scene_plumes, get_parent(), global_position, taille_plumes)


# Remplace celle du Projectile.
func _physics_process(delta: float) -> void:
	if etape == Etape.ATTENTE or a_touche:
		return
	_allumer_la_trainee()
	var pas := attaque.vitesse_projectile * delta
	var jusqu_au_croisement := depart.distance_to(croisement)
	distance_parcourue += pas
	global_position += direction * pas
	if not _croise and distance_parcourue >= jusqu_au_croisement:
		_croise = true
		_croiser()
		# Il continue à plat : il ne s'enfonce pas dans le sol.
		direction = Vector3(direction.x, 0.0, direction.z).normalized()
	if distance_parcourue >= jusqu_au_croisement + au_dela:
		se_defaire()


# Il passe là où ils se croisent tous : l'ennemi visé est coupé, même s'il a bougé un peu.
func _croiser() -> void:
	if is_instance_valid(cible) and not cible in deja_touches and _est_une_cible(cible):
		var ecart := cible.global_position - global_position
		ecart.y = 0.0
		if ecart.length() <= 1.6 + Attaque.rayon_de(cible):
			deja_touches.append(cible)
			_toucher(cible, direction)
	if le_vol.get("sol", false):
		return
	le_vol["sol"] = true
	Ressenti.secouer(0.4)
	Ressenti.micro_pause(0.05)
	SolTranche.poser(scene_sol, get_parent(), Vector3(croisement.x, 0.0, croisement.z), direction,
		rayon_sol, attaque.couleur_affichee())


func _quand_un_corps_entre(corps: Node3D) -> void:
	if etape == Etape.VOL:
		super(corps)


# Coupé : il tombe à terre.
func _toucher(cible_touchee: Node3D, sens: Vector3) -> void:
	super(cible_touchee, sens)
	var ennemi := cible_touchee as Ennemi
	if ennemi != null and not ProjectionEnnemi.est_a_terre(ennemi):
		ProjectionEnnemi.faire_tomber(ennemi, sens)
