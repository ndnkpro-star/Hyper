# technique_croix.gd
# X (étape 520, épée) : deux coups croisés. Les dégâts viennent des réglages du coup (2 frappes,
# Attaque.nombre_frappes) ; ici, à chaque frappe, une branche du X se dessine devant le héros, face
# à l'écran : on lit toujours bien la croix, dans tous les sens.
class_name TechniqueCroix
extends TechniqueEpee

## L'angle (degrés) des deux branches avec la verticale.
@export var angle_branche: float = 45.0
## À quelle distance du centre de l'arc (pour une taille de 1) se croisent les deux branches.
@export var rayon_croisement: float = 0.9
## Les animations des deux coups, tant que l'atelier n'a pas livré la sienne.
@export var animations: PackedStringArray = [
	"1H_Melee_Attack_Slice_Diagonal", "1H_Melee_Attack_Slice_Horizontal"]

var branches: int = 0


func frapper() -> void:
	_tracer_une_branche()


func _physics_process(_delta: float) -> void:
	if branches == 1 and combat.technique == self and combat.frappe_en_cours >= 1:
		_tracer_une_branche()


func _tracer_une_branche() -> void:
	var premiere := branches == 0
	if branches < animations.size():
		animer_sans_l_atelier(animations[branches], Attaque.Geste.BALAYAGE, 0.32)
	branches += 1
	var camera := get_viewport().get_camera_3d()
	if scene_trace == null or camera == null:
		return
	# Le plan de l'écran, tourné pour que l'arc parte d'un coin et finisse dans l'autre.
	var base := camera.global_basis.orthonormalized()
	base = base.rotated(base.z, deg_to_rad(angle_branche if premiere else -angle_branche))
	if not premiere:
		base = Basis(-base.x, base.y, -base.z)
	var taille := taille_trace * combat._echelle_zone()
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var croisement := joueur.global_position + Vector3.UP * hauteur_trace + devant * avance_trace
	# (Le milieu de l'arc, en haut du cercle, est au croisement du X.)
	var centre := croisement - base.y * taille * rayon_croisement
	TraceLame.poser(scene_trace, lieu_des_effets(), centre, base, taille, couleur())
