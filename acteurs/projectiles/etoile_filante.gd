# etoile_filante.gd
# L'ÉTOILE FILANTE du Planétaire (étape 481, choix de la personne : « Elle te suit puis crée une
# explosion de 1,5 m »). Elle vole vers le héros en virant peu à peu vers lui, et EXPLOSE :
# - quand elle le touche (ou un de ses alliés), ou quand elle heurte un mur ou un pilier ;
# - toute seule au bout de « duree_max » s : elle grossit et palpite juste avant.
# Pour l'éviter : courir de côté (elle vire lentement), la faire s'écraser sur un obstacle, ou
# rouler au travers. La Bourrasque la dissipe, comme tous les tirs.
class_name EtoileFilante
extends Projectile

## Vitesse de virage (degrés par seconde).
@export var virage: float = 105.0
## Elle explose toute seule au bout de ce temps (s).
@export var duree_max: float = 3.2
## Elle palpite pendant ce temps (s) avant d'exploser.
@export var duree_annonce: float = 0.6
## Tours par seconde sur elle-même.
@export var tours: float = 1.4

var temps: float = 0.0
var cible: Node3D = null


func _ready() -> void:
	super()
	if source is Ennemi:
		cible = (source as Ennemi).cible


func _physics_process(delta: float) -> void:
	if a_touche:
		return
	temps += delta
	if temps >= duree_max:
		_exploser_au_bout()
		_disparaitre()
		return
	if _peut_suivre(cible):
		_virer(delta)
	if forme != null:
		forme.rotate_object_local(Vector3.BACK, TAU * tours * delta)
		var annonce := clampf((temps - duree_max + duree_annonce) / duree_annonce, 0.0, 1.0)
		forme.scale = Vector3.ONE * (1.0 + annonce * (0.5 + 0.25 * sin(temps * 40.0)))
	super(delta)


# (Variant : la cible a pu quitter le jeu.) Un héros caché n'est plus suivi.
func _peut_suivre(qui: Variant) -> bool:
	return is_instance_valid(qui) and (qui as Node3D).is_inside_tree() \
		and not Substitution.est_cache(qui as Node3D)


# Elle tourne vers sa cible, à plat, de « virage » degrés par seconde au plus.
func _virer(delta: float) -> void:
	var vers := cible.global_position - global_position
	vers.y = 0.0
	if vers.length() < 0.2:
		return
	var ecart := direction.signed_angle_to(vers.normalized(), Vector3.UP)
	var pas := deg_to_rad(virage) * delta
	direction = direction.rotated(Vector3.UP, clampf(ecart, -pas, pas)).normalized()
	look_at(global_position + direction, Vector3.UP)
