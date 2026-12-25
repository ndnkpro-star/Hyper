# pose_figee.gd
# Une COPIE FIGÉE d'une forme qui suit un squelette (étape 550) : la même forme (le même fichier,
# rien de neuf en mémoire), avec une copie de la position de ses os à cet instant. Elle ne bouge
# plus. Sert aux silhouettes du héros (SilhouetteRemanente) et à la litière cassée de César.
# Pourquoi pas « bake_mesh_from_current_skeleton_pose » de Godot ? Parce qu'elle RELIT la forme
# dans la mémoire de la puce graphique : tout le jeu attend, et l'iPhone le supporte mal
# (l'image coupée). RÈGLE : ne jamais relire la puce graphique pendant un combat.
class_name PoseFigee
extends MeshInstance3D

# Notre squelette, dans le moteur de dessin (vide tant qu'il ne sert pas).
var squelette := RID()


# Prend la pose de « forme », à sa place. À appeler une fois dans le jeu (après add_child).
func prendre(forme: MeshInstance3D) -> void:
	visible = is_instance_valid(forme) and forme.mesh != null and forme.is_visible_in_tree()
	if not visible:
		return
	mesh = forme.mesh
	global_transform = forme.global_transform
	var peau := forme.get_skin_reference()
	if peau == null:
		RenderingServer.instance_attach_skeleton(get_instance(), RID())
		return
	if not squelette.is_valid():
		squelette = RenderingServer.skeleton_create()
	# Les os sont dans la mémoire du jeu, pas dans celle de la puce : personne n'attend.
	var os := peau.get_skeleton()
	var nombre := RenderingServer.skeleton_get_bone_count(os)
	RenderingServer.skeleton_allocate_data(squelette, nombre)
	for i in nombre:
		RenderingServer.skeleton_bone_set_transform(
			squelette, i, RenderingServer.skeleton_bone_get_transform(os, i))
	RenderingServer.instance_attach_skeleton(get_instance(), squelette)


func _exit_tree() -> void:
	if squelette.is_valid():
		RenderingServer.instance_attach_skeleton(get_instance(), RID())
		RenderingServer.free_rid(squelette)
		squelette = RID()
