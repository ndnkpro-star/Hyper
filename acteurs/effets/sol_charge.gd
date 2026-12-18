# sol_charge.gd
# Le « Sol chargé » de Kirin 2 (étape 300) : tous les 2 foudroiements du nuage, une zone de
# 3 m de diamètre s'électrise sous l'ennemi frappé, pendant quelques secondes. Les ennemis qui
# s'y trouvent portent le statut « Sol chargé » (donnees/statuts/sol_charge.tres) : ils
# reçoivent 20 % de dégâts en plus des coups de FOUDRE (éclairs, foudroiements, sorts de
# foudre, coups chargés de foudre...). Voir Statut.element_des_degats_recus.
# Tout est fait en code (un disque bleu au sol qui pétille). Dans le groupe « pieges » : la
# zone disparaît au changement de salle.
class_name SolCharge
extends Node3D

const COULEUR: Color = Color(0.35, 0.65, 1.0)
# Temps (s) entre deux poses du statut sur les ennemis présents (il dure un peu plus).
const INTERVALLE: float = 0.5
# Temps (s) entre deux petits éclairs qui grésillent sur le disque.
const INTERVALLE_ETINCELLES: float = 0.35

var rayon: float = 1.5
var duree: float = 5.0
var statut: Statut
var temps_restant: float = 0.0
var temps_avant_pose: float = 0.0
var temps_avant_etincelle: float = 0.0
var materiau := StandardMaterial3D.new()


# Pose une zone sous « point » (au sol) ; « parent » = le lieu (la salle).
static func poser(
	parent: Node, point: Vector3, rayon_zone: float, duree_zone: float, statut_zone: Statut
) -> void:
	if parent == null or statut_zone == null:
		return
	var zone := SolCharge.new()
	zone.rayon = rayon_zone
	zone.duree = duree_zone
	zone.statut = statut_zone
	zone.top_level = true
	zone.position = Vector3(point.x, point.y + 0.04, point.z)
	parent.add_child(zone)


func _ready() -> void:
	add_to_group(&"pieges")
	temps_restant = duree
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = Color(COULEUR, 0.35)
	var forme := CylinderMesh.new()
	forme.top_radius = rayon
	forme.bottom_radius = rayon
	forme.height = 0.03
	forme.radial_segments = 32
	forme.rings = 1
	var disque := MeshInstance3D.new()
	disque.mesh = forme
	disque.material_override = materiau
	disque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(disque)
	GardeMateriaux.garder(materiau)


func _physics_process(delta: float) -> void:
	temps_restant -= delta
	temps_avant_pose -= delta
	temps_avant_etincelle -= delta
	if temps_avant_pose <= 0.0:
		temps_avant_pose = INTERVALLE
		_charger_les_ennemis()
	if temps_avant_etincelle <= 0.0:
		temps_avant_etincelle = INTERVALLE_ETINCELLES
		_etinceler()
	# Le disque palpite, puis pâlit pendant sa dernière demi-seconde.
	var palpite := 0.3 + 0.08 * sin(temps_restant * 12.0)
	materiau.albedo_color.a = palpite * clampf(temps_restant / 0.5, 0.0, 1.0)
	if temps_restant <= 0.0:
		queue_free()


# Les ennemis dans la zone (vue de dessus) reçoivent le statut (sans source : ce n'est pas un
# coup du joueur, ses objets ne réagissent donc pas, ex. la Sangsue).
func _charger_les_ennemis() -> void:
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		var ecart := ennemi.global_position - global_position
		ecart.y = 0.0
		if ecart.length() <= rayon + Attaque.RAYON_CIBLE:
			ennemi.statuts.appliquer(statut, null)


# Un petit éclair entre deux points du disque.
func _etinceler() -> void:
	var angle := randf() * TAU
	var a := Vector3(cos(angle), 0.05, sin(angle)) * rayon * randf_range(0.2, 0.9)
	var b := a + Vector3(randf_range(-0.6, 0.6), 0.0, randf_range(-0.6, 0.6))
	TraitLumineux.petit_eclair(get_parent(), global_position + a, global_position + b, COULEUR)
