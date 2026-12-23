# patte_au_sol.gd
# Une patte de la « ronde des heures » de la Veuve de minuit (étape 507) : une frappe annoncée au
# sol (FrappeAuSol). Les 12 cercles sont montrés d'un coup, puis se remplissent l'un après l'autre.
# Ils se touchent presque : celui qui a été touché par une patte ne l'est plus par les suivantes.
class_name PatteAuSol
extends FrappeAuSol

const SCENE_CHUTE: PackedScene = preload("res://acteurs/effets/sorts/impact_chute.tscn")

## Ceux que cette ronde a déjà touchés (la même liste pour ses 12 pattes).
var deja: Array[Node3D] = []


func _init() -> void:
	couleur = Color(1.0, 0.4, 0.16)
	visible_pendant_attente = true
	scene_impact = SCENE_CHUTE
	secousse = false


func _teinte_impact() -> Color:
	return ImpactChute.couleur_du_sol(self)


func _frapper() -> void:
	super()
	Ressenti.secouer(0.16)


func _peut_toucher(cible: Node3D, marge: float = MARGE_CORPS) -> bool:
	if cible in deja or not super(cible, marge):
		return false
	deja.append(cible)
	return true
