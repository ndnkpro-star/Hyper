# technique_rappel.gd
# La spéciale de base du Taijutsu (étape 417, idée de la personne) : la MARQUE DE RAPPEL.
# - 1er appui : le héros pose une marque au sol, à ses pieds (MarqueRappel). La recharge ne part
#   pas : la spéciale reste prête.
# - 2e appui : il est téléporté sur la marque (fumée là où il part et là où il arrive), qui
#   disparaît ; la recharge part alors.
# Changer de salle efface la marque : le prochain appui en pose une nouvelle.
class_name TechniqueRappel
extends TechniqueCoup

## L'effet (une scène EffetPonctuel) là où le héros disparaît, et là où il réapparaît.
@export var scene_disparition: PackedScene
@export var scene_apparition: PackedScene
## La couleur de la marque et des effets.
@export var couleur: Color = Color(0.55, 0.85, 1.0)
## L'animation (faite par l'atelier 3D) du retour sur la marque. (Celle de la pose est
## l'« Animation » de l'attaque, jouée quand la spéciale part.)
@export var animation_rappel: String = "Taijutsu_Rappel"

# Vrai si cet appui pose la marque (il n'y en a pas encore), faux s'il ramène le héros dessus.
var pose: bool = true


func commencer() -> void:
	pose = MarqueRappel.de(joueur) == null
	if not pose:
		jouer_animation(animation_rappel, Attaque.Geste.INVOCATION, 0.4)


func retient_la_recharge() -> bool:
	return pose


func frapper() -> void:
	if pose:
		MarqueRappel.poser(joueur, au_sol(joueur.global_position), couleur)
		ChiffreDegats.afficher_texte(joueur, "Marque posée", couleur)
		return
	var marque := MarqueRappel.de(joueur)
	if marque == null:
		return
	var depart := joueur.global_position
	var arrivee := Vector3(marque.global_position.x, depart.y, marque.global_position.z)
	marque.queue_free()
	EffetPonctuel.creer(scene_disparition, lieu_des_effets(), depart + Vector3.UP * 0.8, -1.0, couleur)
	joueur.global_position = arrivee
	joueur.velocity = Vector3.ZERO
	joueur.elan = Vector3.ZERO
	joueur.recul = Vector3.ZERO
	joueur.reset_physics_interpolation()
	EffetPonctuel.creer(scene_apparition, lieu_des_effets(), arrivee + Vector3.UP * 0.8, -1.0, couleur)
