# grand_decor_horlogerie.gd
# Le grand décor de l'Horlogerie (étape 460) : une ville de cuivre au-dessus d'une mer de vapeur.
# Derrière le mur du fond, un grand repère (une tour d'horloge, des engrenages géants, un automate
# endormi ou une fonderie) ; sur le mur, des cadrans allumés, des cheminées qui fument, et des
# engrenages qui avancent d'une dent par seconde.
class_name GrandDecorHorlogerie
extends GrandDecor

## Le grand repère : à quelle distance du mur du fond (m), et le rayon du rocher qui le porte.
const RECUL_REPERE: float = 6.8
const RAYON_PITON: float = 5.2
const COULEUR_VAPEUR := Color(1.0, 0.93, 0.82, 0.3)

## Le cadran accroché aux murs, la cheminée posée dessus, le réverbère du bord de la salle.
@export var cadran: String = "cadran_mural"
@export var cheminee: String = "cheminee_vapeur"
## Combien au plus dans une salle.
@export var cadrans: int = 2
@export var cheminees: int = 3
@export var rouages: int = 4


func preparer(chantier: ConstructeurDecor) -> void:
	var poses: Array[Vector3] = []
	var lieux_des_rouages: Array[Vector3] = []
	var restants := cadrans
	for bande in chantier._murs_du_nord():
		var dessus := Vector3.UP * chantier.decor.hauteur_murs
		var rang := 0
		for place in _places_sur_le_mur(chantier, bande, 2.3, 2.9):
			var milieu := place.origin - place.basis.z * bande.epaisseur * 0.5 + dessus
			match rang % 3:
				0:
					if poses.size() < cheminees:
						chantier.poser(cheminee, Transform3D(place.basis, milieu), true, false)
						poses.append(milieu + Vector3.UP * 1.45)
				1:
					if restants > 0:
						restants -= 1
						chantier.poser(cadran, _a_la_hauteur_du_mur(chantier, cadran, place), true, false)
						chantier.murs_pris.append(Vector3(place.origin.x, place.origin.z, 1.2))
				2:
					var derriere := place.basis.z * (bande.epaisseur * 0.5 + 0.35)
					lieux_des_rouages.append(milieu - derriere + Vector3.DOWN * 0.35)
			rang += 1
	_poser_les_reperes(chantier, RECUL_REPERE, RAYON_PITON)
	chantier.set_meta(&"cheminees", poses)
	chantier.set_meta(&"rouages", lieux_des_rouages)


func _completer_l_horizon(horizon: HorizonDecor) -> void:
	_porter_les_reperes(horizon, RAYON_PITON, falaise_haut.lightened(0.05))


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var machine := RouagesTicTac.new()
	machine.name = "Rouages"
	boite.add_child(machine)
	var lieux: Array[Vector3] = chantier.get_meta(&"rouages")
	for i in mini(lieux.size(), rouages):
		# Un grand et un petit côte à côte : leurs dents se touchent.
		var rayon := chantier.hasard.randf_range(1.35, 1.75)
		machine.ajouter(lieux[i], rayon)
		machine.ajouter(lieux[i] + Vector3(rayon + 0.6, 0.35, -0.1), 0.72)
	var bouches: Array[Vector3] = chantier.get_meta(&"cheminees")
	for bouche in bouches:
		boite.add_child(_vapeur(bouche))


# La vapeur d'une cheminée : quelques gros flocons pâles qui montent et s'effacent.
static func _vapeur(lieu: Vector3) -> CPUParticles3D:
	var flocon := QuadMesh.new()
	flocon.size = Vector2(1.0, 1.0)
	flocon.material = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), COULEUR_VAPEUR, false, true
	)
	var vapeur := CPUParticles3D.new()
	vapeur.name = "Vapeur"
	vapeur.position = lieu
	vapeur.mesh = flocon
	vapeur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vapeur.amount = 9
	vapeur.lifetime = 3.2
	vapeur.preprocess = 3.2
	vapeur.direction = Vector3(0.25, 1.0, 0.0)
	vapeur.spread = 12.0
	vapeur.gravity = Vector3(0.12, 0.1, 0.0)
	vapeur.initial_velocity_min = 0.6
	vapeur.initial_velocity_max = 1.0
	vapeur.scale_amount_min = 0.7
	vapeur.scale_amount_max = 1.1
	var taille := Curve.new()
	taille.add_point(Vector2(0.0, 0.4))
	taille.add_point(Vector2(0.5, 1.0))
	taille.add_point(Vector2(1.0, 0.0))
	vapeur.scale_amount_curve = taille
	return vapeur
