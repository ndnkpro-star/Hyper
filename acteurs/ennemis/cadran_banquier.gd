# cadran_banquier.gd
# Le cadran de lumière au sol, autour du Banquier du temps (étape 502) : il montre l'heure de sa
# banque même quand il tourne le dos, et, quand il a perdu sa porte, le temps qu'il lui reste avant
# de la reprendre (le moment du contre parfait approche quand la couronne blanche se vide).
# Un seul dessin (cadran_sol.gdshader). Il suit le boss sans tourner avec lui : midi reste en haut
# de l'écran. Sous les zones des attaques (render_priority), pour ne jamais les cacher.
class_name CadranBanquier
extends MeshInstance3D

const SHADER: Shader = preload("res://systemes/visuel/cadran_sol.gdshader")
const COTE: float = 5.8
const HAUTEUR: float = 0.045
## Temps (s) pour apparaître ou s'effacer.
const DUREE_FONDU: float = 0.3

var banquier: BanquierTemps = null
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
	var place := banquier.get_global_transform_interpolated().origin
	global_transform = Transform3D(Basis.IDENTITY, place + Vector3.UP * HAUTEUR)
	var visible_voulu := banquier.etat != Ennemi.Etat.MORT and banquier.temps_apparition <= 0.0 \
		and banquier.porte != BanquierTemps.Porte.PLANTEE
	force = move_toward(force, 1.0 if visible_voulu else 0.0, delta / DUREE_FONDU)
	visible = force > 0.0
	matiere.set_shader_parameter(&"force", force)
	matiere.set_shader_parameter(&"heures", banquier.heures)
	var reste := -1.0
	if banquier.porte == BanquierTemps.Porte.AU_SOL:
		reste = banquier.temps_sans_porte / maxf(banquier.duree_sans_porte, 0.01)
	elif banquier.porte == BanquierTemps.Porte.REPRISE:
		reste = 0.0
	matiere.set_shader_parameter(&"reste", reste)
