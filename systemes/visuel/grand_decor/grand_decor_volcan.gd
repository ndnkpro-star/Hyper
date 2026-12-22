# grand_decor_volcan.gd
# Le grand décor du Volcan (étape 447, idée 28) : la salle est perchée au-dessus d'une mer de lave,
# et le grand volcan, derrière, entre en éruption de temps en temps (EruptionLointaine). De l'autre
# côté, un grand repère (étape 458) : la forge d'un titan, un crâne de dragon, une citadelle noire
# ou des orgues de basalte.
class_name GrandDecorVolcan
extends GrandDecor

## Le grand repère : à quelle distance du mur du fond (m), et le rayon du rocher qui le porte.
const RECUL_REPERE: float = 6.4
const RAYON_PITON: float = 5.0

@export_group("Le grand volcan")
@export var volcan: String = "volcan_lointain"
## Sa taille (1 = 30 m de large et 14 m de haut) et la hauteur du bord de son cratère à cette
## taille.
@export var taille: float = 0.72
@export var hauteur_cratere: float = 13.0
## À combien de mètres derrière le mur du fond.
@export var recul: float = 19.0


func preparer(chantier: ConstructeurDecor) -> void:
	var lieu := _lieu_du_volcan(chantier)
	var place := Transform3D(Basis.from_scale(Vector3.ONE * taille), lieu)
	chantier.poser(volcan, place, false, false)
	var milieu := chantier._boite_des_sols().get_center().x
	_poser_les_reperes(chantier, RECUL_REPERE, RAYON_PITON, -signf(lieu.x - milieu))


func _completer_l_horizon(horizon: HorizonDecor) -> void:
	_porter_les_reperes(horizon, RAYON_PITON, falaise_haut)


# À gauche ou à droite du milieu : jamais juste derrière la porte du centre.
func _lieu_du_volcan(chantier: ConstructeurDecor) -> Vector3:
	var boite := chantier._boite_des_sols()
	var cote := -1.0 if roundi(boite.size.x) % 2 == 0 else 1.0
	return Vector3(
		boite.get_center().x + cote * 5.5, chantier.centre.y - profondeur, boite.position.y - recul
	)


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var eruption := EruptionLointaine.new()
	eruption.name = "Eruption"
	eruption.position = _lieu_du_volcan(chantier) + Vector3.UP * (hauteur_cratere * taille - 0.4)
	boite.add_child(eruption)
