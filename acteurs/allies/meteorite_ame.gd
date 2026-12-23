# meteorite_ame.gd
# La MÉTÉORITE d'Âme sœur (sort Âme sœur niveau 3, étape 289) : un cercle lilas s'annonce au sol
# (« ANNONCE » secondes), puis une pierre lumineuse tombe du ciel et explose : chaque ennemi à
# moins du rayon de l'attaque (3 m) reçoit ses dégâts (250), venant d'Âme sœur (sa victoire
# compte pour le joueur). Elle est dans le groupe « pieges » : retirée au changement de salle.
# Tout est fabriqué par le code : aucun fichier à importer.
class_name MeteoriteAme
extends Node3D

const COULEUR: Color = Color(0.75, 0.45, 1.0)
const COULEUR_PIERRE: Color = Color(0.45, 0.3, 0.6)
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
## Temps (s) entre l'apparition du cercle et l'impact.
const ANNONCE: float = 0.9
## Hauteur (m) d'où tombe la pierre.
const HAUTEUR_CHUTE: float = 9.0
## Temps (s) de la chute (à la fin de l'annonce).
const DUREE_CHUTE: float = 0.35

var attaque: Attaque = null
# Âme sœur (la source des coups) ; null si elle a disparu entre-temps : le joueur.
var lanceuse: Node3D = null
var joueur: Joueur = null
var multiplicateur: float = 1.0
var temps: float = 0.0
var cercle: MeshInstance3D = null
var remplissage: MeshInstance3D = null
var pierre: MeshInstance3D = null


# Lance une météorite sur ce point du sol.
static func lancer(
	une_lanceuse: Node3D, son_joueur: Joueur, point: Vector3, son_attaque: Attaque, force: float
) -> void:
	var meteorite := MeteoriteAme.new()
	meteorite.lanceuse = une_lanceuse
	meteorite.joueur = son_joueur
	meteorite.attaque = son_attaque
	meteorite.multiplicateur = force
	meteorite.top_level = true
	son_joueur.get_parent().add_child(meteorite)
	meteorite.global_position = point


func _ready() -> void:
	add_to_group(&"pieges")
	var rayon := maxf(attaque.rayon_explosion, 1.0)
	var anneau := TorusMesh.new()
	anneau.inner_radius = rayon - 0.12
	anneau.outer_radius = rayon
	anneau.rings = 40
	anneau.ring_segments = 6
	cercle = _forme(anneau, Color(COULEUR, 0.8))
	cercle.position.y = 0.08
	var disque := CylinderMesh.new()
	disque.top_radius = rayon
	disque.bottom_radius = rayon
	disque.height = 0.02
	remplissage = _forme(disque, Color(COULEUR, 0.3))
	remplissage.position.y = 0.05
	remplissage.scale = Vector3(0.05, 1.0, 0.05)
	var boule := SphereMesh.new()
	boule.radius = 0.55
	boule.height = 1.1
	pierre = _forme(boule, COULEUR_PIERRE)
	var lueur := SphereMesh.new()
	lueur.radius = 0.85
	lueur.height = 1.7
	_forme(lueur, Color(COULEUR, 0.35), pierre)
	pierre.visible = false


func _physics_process(delta: float) -> void:
	temps += delta
	var part := clampf(temps / ANNONCE, 0.0, 1.0)
	remplissage.scale = Vector3(part, 1.0, part)
	var debut_chute := ANNONCE - DUREE_CHUTE
	if temps >= debut_chute:
		pierre.visible = true
		var chute := clampf((temps - debut_chute) / DUREE_CHUTE, 0.0, 1.0)
		pierre.position = Vector3(1.5 * (1.0 - chute), HAUTEUR_CHUTE * (1.0 - chute * chute), 0.0)
		pierre.rotate_x(delta * 6.0)
	if temps >= ANNONCE:
		_exploser()
		queue_free()


func _exploser() -> void:
	var source: Node3D = lanceuse if is_instance_valid(lanceuse) else joueur
	if not is_instance_valid(source) or attaque == null:
		return
	var centre := global_position
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		var ecart := ennemi.global_position - centre
		ecart.y = 0.0
		if ecart.length() > attaque.rayon_explosion + Attaque.rayon_de(ennemi):
			continue
		var coup := attaque.creer_coup(source, ecart)
		coup.degats *= multiplicateur
		ennemi.recevoir_coup(coup)
	var lieu := get_parent()
	DisqueExplosion.afficher(lieu, centre, attaque.rayon_explosion, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, lieu, centre + Vector3.UP * 0.5, attaque.rayon_explosion, COULEUR)
	Ressenti.quand_explosion()


func _forme(forme: PrimitiveMesh, couleur: Color, parent: Node3D = null) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = couleur
	if couleur.a < 1.0:
		materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	dessin.material_override = materiau
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else self).add_child(dessin)
	return dessin
