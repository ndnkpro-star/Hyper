# technique_double_shuriken.gd
# Shuriken explosif (arme de jet, refait à l'étape 563) : le héros lance DEUX shurikens, le second
# 0,3 s après le premier (« Intervalle »). Ce qu'ils font (repousser, puis ramener) est dans
# ShurikenExplosif ; ici, on les lance.
# Son geste (atelier 3D, étape 567) : la main DROITE lance le premier à plat, l'élan l'emporte
# dans un tour complet, et la main GAUCHE lance le second vers le ciel.
# Le premier vise l'ennemi le plus proche devant le héros. Coupé entre les deux (roulade, coup
# reçu qui projette...), il ne lance pas le second.
class_name TechniqueDoubleShuriken
extends TechniqueCoup

## Temps (s) entre les deux lancers.
@export var intervalle: float = 0.3
## Le second part de sa main gauche : à tant de mètres devant lui, sur sa gauche, et de haut.
@export var main_gauche: Vector3 = Vector3(0.5, 0.2, 1.3)
## Le premier vise un ennemi dans ce cône devant le héros (degrés).
@export var angle_visee: float = 50.0

var premier: ShurikenExplosif = null
var temps: float = -1.0
var second_geste: bool = false
var second_lance: bool = false
# Les deux font partie du même lancer : une seule utilisation de l'arme, et un ennemi touché par les
# deux ne reçoit qu'une fois les effets (statuts, objets).
var le_lancer := {"compte": false}


func lance_les_tirs() -> bool:
	return true


func commencer() -> void:
	_geste_de_lancer(attaque.duree_preparation)


func frapper() -> void:
	temps = 0.0
	var devant := joueur.direction_regard()
	premier = _creer_le_shuriken(
		devant, Vector3.UP * CombatJoueur.HAUTEUR_TIR + devant * CombatJoueur.DISTANCE_TIR)
	_montrer_le_kunai(false)
	premier.cible = ennemi_devant(attaque.portee_projectile, angle_visee)


func _physics_process(delta: float) -> void:
	if temps < 0.0 or second_lance or combat == null or combat.technique != self:
		return
	if joueur.projection != null or joueur.est_mort:
		second_lance = true
		return
	temps += delta * combat.vitesse_du_coup()
	if not second_geste and temps >= intervalle - attaque.duree_preparation:
		second_geste = true
		_geste_de_lancer(intervalle - temps)
	if temps >= intervalle:
		second_lance = true
		if is_instance_valid(premier):
			var devant := joueur.direction_regard()
			var second := _creer_le_shuriken(devant, devant * main_gauche.x
				+ Vector3.UP.cross(devant) * main_gauche.y + Vector3.UP * main_gauche.z)
			second.premier = premier


func terminer() -> void:
	_montrer_le_kunai(true)


# L'arme qu'il tient dans la main droite disparaît quand il lance, jusqu'à la fin du coup.
func _montrer_le_kunai(oui: bool) -> void:
	var modele := joueur.modele_anime if is_instance_valid(joueur) else null
	if modele != null and combat.arme != null:
		modele.montrer_objets(combat.arme.identifiant if oui else "")


# « place » : d'où il part, par rapport au héros.
func _creer_le_shuriken(direction: Vector3, place: Vector3) -> ShurikenExplosif:
	var shuriken := attaque.scene_projectile.instantiate() as ShurikenExplosif
	combat._preparer_projectile(shuriken, attaque, le_lancer)
	shuriken.direction = direction
	joueur.get_parent().add_child(shuriken)
	shuriken.global_position = joueur.global_position + place
	shuriken.depart = shuriken.global_position
	shuriken.reset_physics_interpolation()
	return shuriken


# Sans l'animation de l'atelier 3D (qui montre les deux lancers) : son geste de lancer, deux fois,
# calé pour lâcher le shuriken dans « avant » secondes.
func _geste_de_lancer(avant: float) -> void:
	var modele := joueur.modele_anime
	if modele == null or modele.a_l_animation(attaque.animation):
		return
	var duree := avant / modele.description.moment_du_coup / combat.vitesse_du_coup()
	jouer_animation("", Attaque.Geste.LANCER, duree)
