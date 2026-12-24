# chocs_physiques.gd
# La taille des corps, pour tout ce qui se touche au sol (étape 429). Tout static : rien à poser
# dans la scène. (Jusqu'à l'étape 521, ce fichier calculait aussi les chocs « au billard » des
# ennemis lancés par la Prise de lutte, remplacée par Foo fighter.)
class_name ChocsPhysiques
extends RefCounted


## Le rayon d'un ennemi au sol, lu dans sa forme de collision (nœud « Collision ») :
## un boss est plus large. 0,5 m si on ne trouve rien.
static func rayon(corps: Node3D) -> float:
	var collision := corps.get_node_or_null("Collision") as CollisionShape3D
	if collision == null or collision.shape == null:
		return 0.5
	var echelle := collision.global_transform.basis.get_scale().x
	var forme := collision.shape
	if forme is CapsuleShape3D:
		return (forme as CapsuleShape3D).radius * echelle
	if forme is SphereShape3D:
		return (forme as SphereShape3D).radius * echelle
	if forme is CylinderShape3D:
		return (forme as CylinderShape3D).radius * echelle
	if forme is BoxShape3D:
		var taille := (forme as BoxShape3D).size
		return maxf(taille.x, taille.z) / 2.0 * echelle
	return 0.5
