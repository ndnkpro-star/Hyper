# forme_atelier.gd
# UN objet tiré d'un fichier de l'atelier 3D qui en contient plusieurs (étape 497 : les quatre
# projectiles de l'Horlogerie et du Cirque sont rangés dans projectiles_mondes.glb). On écrit dans
# la scène le fichier et le nom de l'objet ; ses couleurs viennent du « material_override » de la
# scène (matiere_projectiles.tres).
# Chaque fichier n'est lu qu'une fois : toutes les copies partagent la même forme.
class_name FormeAtelier
extends MeshInstance3D

# Les formes déjà lues : « fichier|objet » -> Mesh.
static var _formes: Dictionary = {}

## Le fichier de l'atelier, et le nom de l'objet dedans.
@export_file("*.glb") var fichier: String = ""
@export var objet: String = ""


# (_enter_tree et pas _ready : la forme doit être là quand GardeMateriaux regarde ce nœud.)
func _enter_tree() -> void:
	if mesh == null:
		mesh = FormeAtelier.lire(fichier, objet)


## La forme de cet objet (null si le fichier ou l'objet n'existe pas).
static func lire(chemin: String, nom: String) -> Mesh:
	var cle := chemin + "|" + nom
	if not _formes.has(cle):
		_lire_le_fichier(chemin)
	return _formes.get(cle) as Mesh


static func _lire_le_fichier(chemin: String) -> void:
	if not ResourceLoader.exists(chemin):
		return
	var scene := load(chemin) as PackedScene
	if scene == null:
		return
	var racine := scene.instantiate()
	for enfant in racine.get_children():
		if enfant is MeshInstance3D:
			_formes[chemin + "|" + String(enfant.name)] = (enfant as MeshInstance3D).mesh
	# Les formes sont gardées ici : la scène lue peut disparaître.
	racine.free()
