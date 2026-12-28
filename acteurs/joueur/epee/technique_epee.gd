# technique_epee.gd
# La base des coups d'épée de l'étape 520 (demande du 24/12/2026) : une technique (TechniqueCoup)
# qui sait dessiner la TRACE de la lame (TraceLame) devant le héros.
# Les autres scripts de ce dossier : technique_bond (Coup bondissant, Fend-terre), technique_croix
# (X), technique_harpon (Harpon de lame), technique_assaut (Assaut aérien), technique_grace (Coup de
# grâce, la spéciale). La Demi-lune n'a besoin que de cette base. Les coups du Taijutsu qui laissent
# une trace de lumière s'en servent aussi (étape 554 : Poing éclair, Dragon levant, Bicyclette).
class_name TechniqueEpee
extends TechniqueCoup

## La trace de la lame quand le coup frappe (une scène TraceLame ; vide = aucune) et sa taille (m).
@export var scene_trace: PackedScene
@export var taille_trace: float = 2.0
## Hauteur (m) du centre de l'arc, et de combien il est devant le héros.
@export var hauteur_trace: float = 1.0
@export var avance_trace: float = 0.0
## Penche le plan de la trace sur le côté (degrés), du côté qui la montre le mieux à la caméra :
## vu d'en haut, un coup vertical se lit mieux.
@export var inclinaison: float = 40.0


func dessine_sa_trace() -> bool:
	return true


func frapper() -> void:
	tracer_devant()


# La trace dans le plan « devant / haut » du héros.
func tracer_devant() -> void:
	if scene_trace == null:
		return
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var haut := _haut_de_la_trace(devant)
	var base := Basis(devant, haut, devant.cross(haut))
	var centre := joueur.global_position + Vector3.UP * hauteur_trace + devant * avance_trace
	TraceLame.poser(scene_trace, lieu_des_effets(), centre, base,
		taille_trace * combat._echelle_zone(), couleur())


# Le « haut » du plan de la trace : penché à gauche ou à droite, selon ce que la caméra voit de face
# (du mauvais côté, on verrait la trace par la tranche : un simple trait).
func _haut_de_la_trace(devant: Vector3) -> Vector3:
	var haut := Vector3.UP.rotated(devant, deg_to_rad(inclinaison))
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return haut
	var autre := Vector3.UP.rotated(devant, deg_to_rad(-inclinaison))
	var regard := camera.global_basis.z
	if absf(devant.cross(autre).dot(regard)) > absf(devant.cross(haut).dot(regard)):
		return autre
	return haut


# La couleur du coup : celle de son élément s'il en a un.
func couleur() -> Color:
	return attaque.couleur_affichee()


# Le héros joue cette animation, sauf si celle que l'atelier 3D a faite pour ce coup est déjà en
# route (Attaque.animation).
func animer_sans_l_atelier(nom: String, geste: Attaque.Geste, duree: float) -> void:
	var modele := joueur.modele_anime
	if modele != null and not modele.a_l_animation(attaque.animation):
		jouer_animation(nom, geste, duree)


# Pareil pour tout un coup : l'animation « nom » touche au moment où le coup touche.
func animer_le_coup_sans_l_atelier(nom: String, geste: Attaque.Geste) -> void:
	if joueur.modele_anime == null:
		return
	var moment := attaque.duree_preparation + attaque.duree_active / 2.0
	var part := joueur.modele_anime.description.moment_du_coup
	animer_sans_l_atelier(nom, geste, moment / part / combat.vitesse_du_coup())
