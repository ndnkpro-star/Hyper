# zone_soin_amour.gd
# La ZONE DE SOIN de The Loved (étape 403) : un disque rose au sol (3 m de diamètre) posé là où
# il se tient. Pendant 6 s, chaque seconde, le héros et ses alliés qui sont dedans regagnent
# 30 PV (The Loved compris). Effacée au changement de salle (groupe « pieges »).
# Faite en code (formes simples qui brillent).
class_name ZoneSoinAmour
extends Node3D

const COULEUR: Color = Color(1.0, 0.5, 0.72, 0.35)
const COULEUR_BORD: Color = Color(1.0, 0.75, 0.88)
const INTERVALLE_SOIN: float = 1.0

var joueur: Joueur
var rayon: float = 1.5
var soin: float = 30.0
var duree: float = 6.0
var temps: float = 0.0
var soins_faits: int = 0
var disque: MeshInstance3D
var bord: MeshInstance3D


# Pose une zone au sol en « point ».
static func poser(
	le_joueur: Joueur, point: Vector3, le_rayon: float, le_soin: float, la_duree: float
) -> ZoneSoinAmour:
	var zone := ZoneSoinAmour.new()
	zone.joueur = le_joueur
	zone.rayon = le_rayon
	zone.soin = le_soin
	zone.duree = la_duree
	zone.top_level = true
	zone.position = point
	le_joueur.get_tree().current_scene.add_child(zone)
	return zone


func _ready() -> void:
	add_to_group(&"pieges")
	_construire()


func _physics_process(delta: float) -> void:
	temps += delta
	if not is_instance_valid(joueur) or temps >= duree + 0.3:
		queue_free()
		return
	# Un soin chaque seconde (le 1er tout de suite).
	var soins_voulus := mini(floori(temps / INTERVALLE_SOIN) + 1, ceili(duree / INTERVALLE_SOIN))
	while soins_faits < soins_voulus:
		soins_faits += 1
		_soigner_ceux_qui_sont_dedans()
	# Le disque palpite, puis s'efface à la fin.
	var fin := clampf((duree - temps) / 0.5, 0.0, 1.0)
	var battement := 1.0 + 0.04 * sin(temps * 6.0)
	disque.scale = Vector3(battement, 1.0, battement) * maxf(fin, 0.01)
	bord.scale = disque.scale
	bord.rotation.y += delta * 1.5


func _soigner_ceux_qui_sont_dedans() -> void:
	for allie in SoinAllies.allies_de(joueur):
		var ecart := allie.global_position - global_position
		ecart.y = 0.0
		if ecart.length() <= rayon:
			SoinAllies.soigner(allie, soin)


func _construire() -> void:
	var forme_disque := CylinderMesh.new()
	forme_disque.top_radius = rayon
	forme_disque.bottom_radius = rayon
	forme_disque.height = 0.04
	forme_disque.radial_segments = 32
	forme_disque.rings = 1
	disque = _ajouter(forme_disque, COULEUR, true)
	disque.position.y = 0.05
	var forme_bord := TorusMesh.new()
	forme_bord.inner_radius = rayon - 0.08
	forme_bord.outer_radius = rayon
	forme_bord.rings = 32
	forme_bord.ring_segments = 6
	bord = _ajouter(forme_bord, COULEUR_BORD, false)
	bord.position.y = 0.07


func _ajouter(forme: Mesh, couleur: Color, transparente: bool) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = couleur
	if transparente:
		materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.material_override = materiau
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(noeud)
	return noeud
