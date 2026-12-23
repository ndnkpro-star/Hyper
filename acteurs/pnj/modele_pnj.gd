# modele_pnj.gd
# Le modèle 3D d'un personnage du hub (étape 479, demande du 23/12/2026) : Zango le Dozo, le
# Voyageur D.D, le Maître d'armes et la Collectionneuse ont le même modèle que la tenue du héros
# qui leur ressemble. Un nœud à poser dans la scène du personnage, avec sa fiche (« modele »).
# - Sa forme simple (les nœuds de « formes_simples ») est cachée si le modèle se charge ; sinon
#   elle reste : rien ne casse si un fichier manque.
# - Il regarde la caméra ; quand le héros s'approche, il se tourne vers lui.
class_name ModelePnj
extends Node3D

## Le héros est « tout près » à moins de cette distance (m) : il le regarde.
const DISTANCE_REGARD: float = 5.0
const VITESSE_ROTATION: float = 5.0
## Tourné vers la caméra (un personnage regarde vers -Z, la caméra du hub est du côté +Z).
const FACE_A_LA_CAMERA: float = PI

## La fiche de son modèle (donnees/modeles/).
@export var modele: DescriptionModele
## Ses anciennes formes simples, cachées quand le modèle est là.
@export var formes_simples: Array[NodePath] = []

var anime: ModeleAnime = null
var heros: Node3D = null


func _ready() -> void:
	rotation.y = FACE_A_LA_CAMERA
	anime = ModeleAnime.creer(self, modele)
	set_process(anime != null)
	if anime == null:
		return
	# (Sans arme en main : l'épée et le kunai de la tenue restent cachés.)
	anime.montrer_objets("")
	for chemin in formes_simples:
		var forme := get_node_or_null(chemin) as Node3D
		if forme != null:
			forme.visible = false


func _process(delta: float) -> void:
	anime.mettre_a_jour(delta, 0.0)
	var angle := FACE_A_LA_CAMERA
	if not is_instance_valid(heros):
		heros = get_tree().get_first_node_in_group(&"joueur") as Node3D
	if heros != null:
		var vers := heros.global_position - global_position
		vers.y = 0.0
		if vers.length() < DISTANCE_REGARD and vers.length() > 0.1:
			angle = atan2(-vers.x, -vers.z)
	global_rotation.y = lerp_angle(
		global_rotation.y, angle, 1.0 - exp(-VITESSE_ROTATION * delta))
