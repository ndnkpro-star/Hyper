# objet_orbe_deplacement.gd
# Objet de VENT (étape 518, demande du 24/12/2026) : un ennemi que le joueur DÉPLACE (repoussé,
# attiré ou projeté) laisse une ORBE D'EAU là où il se tenait : la même que celle de l'élément Eau
# (soin pour le joueur, dégâts pour l'ennemi qui la touche, nourrit Kirin et le Typhon mystique).
# Deux limites, pour que la salle ne déborde pas : un même ennemi n'en laisse qu'une toutes les
# ECART_MIN ms, et il n'en naît plus quand il y en a déjà ORBES_MAX au sol.
# Fichier : donnees/objets/sillage_d_ecume.tres.
class_name ObjetOrbeDeplacement
extends Objet

const ECART_MIN: int = 1000
const ORBES_MAX: int = 20
const META_DERNIERE: StringName = &"derniere_orbe_sillage"

## L'élément dont l'orbe est créée (donnees/elements/eau.tres : sa « scene_orbe »).
@export var element_orbe: Element


# (Appelé au moment où il commence à bouger : il est encore à son ancienne place.)
func quand_ennemi_deplace(joueur: Joueur, ennemi: Ennemi) -> void:
	if element_orbe == null or element_orbe.scene_orbe == null or not ennemi.is_inside_tree():
		return
	var maintenant := Time.get_ticks_msec()
	if maintenant - int(ennemi.get_meta(META_DERNIERE, -ECART_MIN)) < ECART_MIN:
		return
	if joueur.get_tree().get_nodes_in_group(&"orbes").size() >= ORBES_MAX:
		return
	ennemi.set_meta(META_DERNIERE, maintenant)
	_poser.call_deferred(joueur, ennemi.get_parent(), ennemi.global_position)


func _poser(joueur: Joueur, lieu_ou_rien: Variant, place: Vector3) -> void:
	if not is_instance_valid(joueur) or not is_instance_valid(lieu_ou_rien):
		return
	var lieu := lieu_ou_rien as Node3D
	if lieu == null or not lieu.is_inside_tree():
		return
	var orbe := element_orbe.scene_orbe.instantiate() as Node3D
	orbe.set("lanceur", joueur)
	lieu.add_child(orbe)
	orbe.global_position = Vector3(place.x, 0.0, place.z)
