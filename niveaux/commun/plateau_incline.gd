# plateau_incline.gd
# Le PLATEAU PENCHÉ (colère des Deux Mains, étape 526) : elles soulèvent le bord du fond, et tout
# GLISSE vers le bas de l'écran : le héros, ses alliés, les pions et les tirs. C'est un sol mouvant
# grand comme la salle (voir SolMouvant), qui prend peu à peu de la vitesse ; la caméra bascule un
# peu, pour qu'on sente la pente. La foudre ne l'inverse pas.
class_name PlateauIncline
extends SolMouvant

const SHADER: Shader = preload("res://systemes/visuel/plateau_incline.gdshader")
## La vitesse (m/s) de la pente : le héros, qui court à 6 m/s, peut la remonter.
const VITESSE_PENTE: float = 3.2
## Temps (s) pour atteindre cette vitesse, et pour se redresser.
const DUREE_BASCULE: float = 1.1
const DUREE_RETOUR: float = 0.6
## La caméra se penche d'autant (degrés).
const PENTE_CAMERA: float = 9.0

var avancee: float = 0.0
var redresse: bool = false


static func pencher(lieu: Node3D) -> PlateauIncline:
	var plateau := PlateauIncline.new()
	plateau.vitesse = VITESSE_PENTE
	plateau.top_level = true
	lieu.add_child(plateau)
	return plateau


func _ready() -> void:
	sens = 0.0
	var sol := Salle.limites_du_sol(self, 0.0)
	if not sol.has_area():
		sol = Rect2(-12.0, -12.0, 24.0, 24.0)
	var plan := PlaneMesh.new()
	plan.size = sol.size
	_dessiner(plan, SHADER)
	matiere.set_shader_parameter(&"demi", sol.size / 2.0)
	matiere.render_priority = -14
	(get_node(^"Dessin") as Node3D).position.y = 0.045
	global_position = Vector3(sol.get_center().x, 0.0, sol.get_center().y)
	CameraSuiveuse.pencher(self, PENTE_CAMERA, DUREE_BASCULE)


func _exit_tree() -> void:
	super()
	if not redresse:
		CameraSuiveuse.pencher(self, 0.0, 0.0)


func _physics_process(delta: float) -> void:
	var but := 0.0 if redresse else 1.0
	sens = move_toward(sens, but, delta / (DUREE_RETOUR if redresse else DUREE_BASCULE))
	if redresse and sens <= 0.0:
		queue_free()


## Les mains le lâchent : il retombe à plat.
func redresser() -> void:
	if redresse:
		return
	redresse = true
	CameraSuiveuse.pencher(self, 0.0, DUREE_RETOUR)


func contient(_point: Vector3) -> bool:
	return true


func vitesse_au_point(_point: Vector3) -> Vector3:
	return Vector3.BACK * vitesse * sens


func inverser() -> void:
	pass


func _faire_avancer_le_dessin(delta: float) -> void:
	avancee += vitesse * sens * delta
	matiere.set_shader_parameter(&"avancee", avancee)
	matiere.set_shader_parameter(&"force", sens)
