# marque_rappel.gd
# La MARQUE DE RAPPEL (étape 417, spéciale de base du Taijutsu) : un cercle de lumière posé au sol
# au 1er appui sur la spéciale ; au 2e appui, le héros y est téléporté (voir TechniqueRappel).
# Une seule marque par héros (une nouvelle remplace l'ancienne). Elle reste jusqu'à la
# téléportation, ou jusqu'au changement de salle (groupe « pieges », vidé par la partie).
# Faite en code (formes simples qui brillent) : elle se recopie chez les coéquipiers
# (RefletsReseau).
class_name MarqueRappel
extends Node3D

const GROUPE: StringName = &"marques_rappel"
## Rayon (m) du cercle, et hauteur (m) de la colonne de lumière.
const RAYON: float = 0.75
const HAUTEUR_COLONNE: float = 1.6
## Vitesse de rotation (tours par seconde) et rythme du battement (par seconde).
const ROTATION: float = 0.35
const BATTEMENT: float = 2.5

# Le héros à qui elle appartient.
var joueur: Node3D = null
var couleur: Color = Color(0.55, 0.85, 1.0)
var anneau: MeshInstance3D = null
var colonne: MeshInstance3D = null
var materiau_colonne := StandardMaterial3D.new()
var temps: float = 0.0


# La marque de ce héros dans la salle, ou null.
static func de(heros: Node3D) -> MarqueRappel:
	if heros == null or not heros.is_inside_tree():
		return null
	for noeud in heros.get_tree().get_nodes_in_group(GROUPE):
		var marque := noeud as MarqueRappel
		if marque != null and marque.joueur == heros and not marque.is_queued_for_deletion():
			return marque
	return null


# Pose une marque pour ce héros, à ce point du sol (l'ancienne, s'il y en a une, disparaît).
static func poser(heros: Node3D, point: Vector3, teinte: Color) -> MarqueRappel:
	var ancienne := de(heros)
	if ancienne != null:
		ancienne.queue_free()
	var marque := MarqueRappel.new()
	marque.joueur = heros
	marque.couleur = teinte
	marque.top_level = true
	marque.position = point
	heros.get_parent().add_child(marque)
	return marque


func _ready() -> void:
	add_to_group(GROUPE)
	add_to_group(&"pieges")
	# Le disque, l'anneau (qui tourne) et la colonne de lumière (qui bat).
	var disque := CylinderMesh.new()
	disque.top_radius = RAYON
	disque.bottom_radius = RAYON
	disque.height = 0.02
	_ajouter(disque, Color(couleur, 0.25), Vector3(0.0, 0.03, 0.0))
	var tore := TorusMesh.new()
	tore.inner_radius = RAYON * 0.82
	tore.outer_radius = RAYON
	tore.rings = 24
	tore.ring_segments = 4
	anneau = _ajouter(tore, Color(couleur, 0.85), Vector3(0.0, 0.05, 0.0))
	anneau.scale = Vector3(1.0, 0.25, 1.0)
	# Deux traits en croix dans l'anneau : on voit qu'il tourne.
	for angle in [0.0, PI / 2.0]:
		var trait_lumineux := BoxMesh.new()
		trait_lumineux.size = Vector3(RAYON * 1.6, 0.02, 0.06)
		var croix := _ajouter(trait_lumineux, Color(couleur, 0.7), Vector3.ZERO, anneau)
		croix.rotation.y = angle
	var tube := CylinderMesh.new()
	tube.top_radius = RAYON * 0.55
	tube.bottom_radius = RAYON * 0.7
	tube.height = HAUTEUR_COLONNE
	tube.cap_top = false
	tube.cap_bottom = false
	colonne = _ajouter(tube, Color(couleur, 0.18), Vector3(0.0, HAUTEUR_COLONNE / 2.0, 0.0))
	materiau_colonne = colonne.material_override as StandardMaterial3D


func _process(delta: float) -> void:
	temps += delta
	if anneau != null:
		anneau.rotation.y = temps * TAU * ROTATION
	if colonne != null:
		materiau_colonne.albedo_color.a = 0.12 + 0.1 * (0.5 + 0.5 * sin(temps * TAU * BATTEMENT / 2.0))


# Une forme simple d'une couleur unie qui brille toute seule (transparente si « teinte.a » < 1).
func _ajouter(
	forme: PrimitiveMesh, teinte: Color, place: Vector3, parent: Node3D = null
) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = teinte
	materiau.cull_mode = BaseMaterial3D.CULL_DISABLED
	if teinte.a < 1.0:
		materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.material_override = materiau
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	noeud.position = place
	if parent != null:
		parent.add_child(noeud)
	else:
		add_child(noeud)
	return noeud
