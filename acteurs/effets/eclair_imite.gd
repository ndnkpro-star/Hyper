# eclair_imite.gd
# Un éclair annoncé au sol (étape 466) : l'Imitateur du Cirque des cauchemars en fait tomber trois
# quand il recopie un sort de foudre. Une FrappeAuSol, avec un éclair qui tombe du ciel.
class_name EclairImite
extends FrappeAuSol

const HAUTEUR_DU_CIEL: float = 9.0


func _init() -> void:
	couleur = Color(0.75, 0.65, 1.0)
	scene_impact = null
	secousse = false


func _frapper() -> void:
	super()
	TraitLumineux.eclair(
		get_parent(), global_position + Vector3.UP * HAUTEUR_DU_CIEL, global_position, couleur)
