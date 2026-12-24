# projectile_distant.gd
# Sur un TÉLÉPHONE en coop : l'image d'un projectile ennemi calculé par le serveur (flèche, boule
# de feu...). Il ne touche personne : c'est le serveur qui décide des coups. On voit juste arriver
# le tir, pour pouvoir l'esquiver.
class_name ProjectileDistant
extends Node3D

var cible: Vector3 = Vector3.ZERO


# « elements » : ceux que porte l'Onde tranchante d'un coéquipier (BourrasqueOnde, étape 539).
static func creer(
	parent: Node, chemin_scene: String, lieu: Vector3, elements := PackedStringArray()
) -> ProjectileDistant:
	var image := ProjectileDistant.new()
	image.name = "ProjectileDistant"
	image.cible = lieu
	parent.add_child(image)
	image.global_position = lieu
	var scene := load(chemin_scene) as PackedScene
	if scene != null:
		var vrai := scene.instantiate() as Node3D
		var forme := vrai.get_node_or_null(^"Forme") as Node3D
		if forme != null:
			var copie := forme.duplicate() as Node3D
			if copie is BourrasqueOnde:
				(copie as BourrasqueOnde).recevoir_coop(elements)
			image.add_child(copie)
		vrai.free()
	return image


# Le vrai tir a disparu : son image aussi (une bourrasque se défait sur place).
func partir() -> void:
	for enfant in get_children():
		if enfant is BourrasqueOnde:
			(enfant as BourrasqueOnde).finir()
	queue_free()


func recevoir(lieu: Vector3, angle: float) -> void:
	cible = lieu
	rotation.y = angle


func _process(delta: float) -> void:
	global_position = global_position.lerp(cible, 1.0 - exp(-20.0 * delta))
