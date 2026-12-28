# technique_balayage.gd
# BALAYAGE LUNAIRE (étape 597, effet de l'atelier 3D livré le 28/12/2026) : un croissant de lune
# suit le pied du héros pendant qu'il balaie le sol autour de lui. Le coup lui-même (dégâts, portée)
# reste dans ses réglages : la technique ne fait que montrer le croissant.
# Il dure le temps du geste (plus court si le héros attaque plus vite) et grandit avec la zone des
# coups (la Surcharge la double). La Poursuite lunaire finit par ce coup : elle hérite d'ici.
class_name TechniqueBalayage
extends TechniqueCoup

## Le croissant de lune (une scène EffetAtelier).
@export var scene_croissant: PackedScene

var croissant: EffetAtelier = null


func commencer() -> void:
	montrer_le_croissant()


func dessine_sa_trace() -> bool:
	return true


func montrer_le_croissant() -> void:
	var temps := attaque.duree_preparation + attaque.duree_active + attaque.duree_recuperation
	croissant = EffetAtelier.poser(scene_croissant, lieu_des_effets(), joueur.global_position,
		combat._echelle_zone(), temps / maxf(combat.vitesse_du_coup(), 0.1))
	_suivre_le_heros()


func _process(_delta: float) -> void:
	_suivre_le_heros()


# Au sol, sous le héros, tourné comme lui (le modèle regarde vers +Z, le héros vers -Z).
func _suivre_le_heros() -> void:
	if not is_instance_valid(croissant):
		return
	var place := joueur.get_global_transform_interpolated().origin
	croissant.global_position = Vector3(place.x, 0.0, place.z)
	croissant.rotation.y = joueur.rotation.y + PI
