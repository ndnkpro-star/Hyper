# cadran_veuve.gd
# Le cadran de LUMIÈRE au sol, sous la Veuve de minuit (étape 506). Son vrai cadran est sur son
# dos ; celui-ci ne sert que lorsqu'on ne peut plus le lire :
# - cadran OUVERT : une couronne blanche se vide, le temps qu'il reste avant qu'il se referme (le
#   moment du contre parfait) ;
# - au PLAFOND : son ombre, avec ses 12 pattes. C'est un cadran : quand il marque minuit, elle
#   tombe dessus. Dans le quart rouge, l'ombre ne bouge plus : il faut en sortir.
# Un seul dessin (cadran_sol.gdshader), sous les zones des attaques (render_priority).
class_name CadranVeuve
extends MeshInstance3D

const SHADER: Shader = preload("res://systemes/visuel/cadran_sol.gdshader")
const COTE: float = 14.0
const HAUTEUR: float = 0.045
## La couronne : autour de son corps (cadran ouvert), ou au bord de l'endroit où elle va tomber.
const COURONNE_OUVERT := Vector2(3.0, 3.45)
const LARGEUR_COURONNE_OMBRE: float = 0.75
## Temps (s) pour apparaître ou s'effacer.
const DUREE_FONDU: float = 0.25

var veuve: VeuveMinuit = null
var matiere := ShaderMaterial.new()
var force: float = 0.0


func _ready() -> void:
	var plan := PlaneMesh.new()
	plan.size = Vector2(COTE, COTE)
	mesh = plan
	matiere.shader = SHADER
	matiere.render_priority = -10
	material_override = matiere
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# « top_level » : il ne suit ni la rotation ni la taille du boss, on le place nous-mêmes.
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	var place := veuve.get_global_transform_interpolated().origin
	global_transform = Transform3D(Basis.IDENTITY, Vector3(place.x, place.y + HAUTEUR, place.z))
	var vivante := veuve.etat != Ennemi.Etat.MORT and veuve.temps_apparition <= 0.0
	var ombre := veuve.est_au_plafond()
	var ouvert := veuve.couvercle == VeuveMinuit.Couvercle.OUVERT \
		or veuve.couvercle == VeuveMinuit.Couvercle.REFERME
	force = move_toward(force, 1.0 if vivante and (ombre or ouvert) else 0.0, delta / DUREE_FONDU)
	visible = force > 0.0
	if not visible:
		return
	var couronne := COURONNE_OUVERT
	if ombre:
		var bord := veuve.attaque_plafond.portee
		couronne = Vector2(bord - LARGEUR_COURONNE_OMBRE, bord)
	matiere.set_shader_parameter(&"force", force)
	matiere.set_shader_parameter(&"rayon_dedans", couronne.x)
	matiere.set_shader_parameter(&"rayon_dehors", couronne.y)
	matiere.set_shader_parameter(&"ombre", 1.0 if ombre else 0.0)
	matiere.set_shader_parameter(&"heures", veuve.heure_du_plafond() if ombre else 0.0)
	var reste := -1.0
	if not ombre:
		reste = veuve.temps_ouvert / maxf(veuve.duree_ouvert, 0.01) \
			if veuve.couvercle == VeuveMinuit.Couvercle.OUVERT else 0.0
	matiere.set_shader_parameter(&"reste", reste)
