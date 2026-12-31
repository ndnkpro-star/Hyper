# rempart_de_glace.gd
# Le REMPART de la Ronde de glace (étape 641, modèle de l'atelier 3D) : quatre quarts de cercle, une
# vague de glace figée derrière les patins de la Valseuse.
# CercleDeGlace lui dit seulement où en est la ronde : avancer(part), fissurer(quart), eclater().
# Un seul dessin par quart (quatre pour tout le cercle) ; la même matière pour tous.
# Sans le fichier 3D, creer() renvoie null : le cercle dessine alors ses blocs simples.
class_name RempartDeGlace
extends Node3D

const FICHIER: String = "res://modeles/effets/rempart_glace.glb"
const QUARTS: int = 4
const LUEUR := Color(0.35, 0.6, 0.85)

# Gardés tant qu'on est dans le même monde (voir Rangement).
static var _scene: PackedScene = null
static var _matiere: StandardMaterial3D = null

var lecteurs: Array[AnimationPlayer] = []
var fissures: Array[bool] = [false, false, false, false]


## Lit le fichier 3D et fait sa matière. Appelé derrière l'écran « Chargement… » du Glacier : la
## première ronde ne fait pas hésiter le téléphone. Faux si le modèle manque.
static func preparer() -> bool:
	if _scene != null:
		return true
	if not ResourceLoader.exists(FICHIER):
		return false
	_scene = load(FICHIER) as PackedScene
	var modele := _scene.instantiate()
	var formes := modele.find_children("*", "MeshInstance3D", true, false)
	var forme := formes[0] as MeshInstance3D
	_matiere = forme.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
	modele.free()
	_matiere.cull_mode = BaseMaterial3D.CULL_BACK
	# (On ne voit que la face de devant de la glace, pas toutes les autres au travers.)
	_matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	_matiere.emission_enabled = true
	_matiere.emission = LUEUR
	_matiere.emission_energy_multiplier = 0.12
	StyleToon.rendre_toon(_matiere)
	GardeMateriaux.garder(_matiere)
	return true


## « angle » : là où elle commence à patiner (radians) ; « sens » : 1, ou -1 (le cercle est alors
## dessiné à l'envers).
static func creer(parent: Node3D, angle: float, sens: float) -> RempartDeGlace:
	if not preparer():
		return null
	var rempart := RempartDeGlace.new()
	for quart in QUARTS:
		var morceau := _scene.instantiate() as Node3D
		morceau.rotation.y = -(angle + sens * TAU * quart / QUARTS)
		morceau.scale = Vector3(1.0, 1.0, sens)
		rempart.add_child(morceau)
		for noeud in morceau.find_children("*", "MeshInstance3D", true, false):
			var forme := noeud as MeshInstance3D
			forme.material_override = _matiere
			forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lecteur := morceau.find_child("AnimationPlayer", true, false) as AnimationPlayer
		lecteur.play(&"Pousse", 0.0, 0.0)
		lecteur.seek(0.0, true)
		morceau.visible = false
		rempart.lecteurs.append(lecteur)
	parent.add_child(rempart)
	return rempart


## Elle a patiné cette part (0 à 1) du cercle : la glace sort juste derrière elle.
func avancer(part: float) -> void:
	for quart in QUARTS:
		var ici := clampf(part * QUARTS - quart, 0.0, 1.0)
		var lecteur := lecteurs[quart]
		(lecteur.get_parent() as Node3D).visible = ici > 0.0
		lecteur.seek(ici * lecteur.get_animation(&"Pousse").length, true)


## Une danseuse est vaincue : ce quart s'affaisse de moitié, et reste ainsi.
func fissurer(quart: int) -> void:
	if not fissures[quart]:
		fissures[quart] = true
		lecteurs[quart].play(&"Fissure", 0.0, 1.0)


## La dernière : tout vole en éclats.
func eclater() -> void:
	for quart in QUARTS:
		lecteurs[quart].play(&"Eclat" if fissures[quart] else &"Eclat_neuf", 0.0, 1.0)
