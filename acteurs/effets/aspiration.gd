# aspiration.gd
# L'effet du statut « Aspiration » (étape 165) : tant qu'il dure, le monstre qui le porte devient
# un tourbillon qui ASPIRE tout autour de lui, dans un rayon de 5 m :
# - les autres ennemis glissent vers lui (on les regroupe pour un gros coup) ;
# - les projectiles des ennemis qui volent près de lui sont déviés vers lui, puis avalés ;
# - les Tempêtes de fuego (tornades de feu) sont attirées vers lui.
# Il est posé sur le monstre par le composant Statuts (voir Statut.scene_pendant) et
# disparaît avec le statut. Son dessin (étape 597) est un tourbillon de l'atelier 3D, qui se défait
# en douceur quand le statut finit ; au-delà de TOURBILLONS_MAX à la fois, un simple cercle au sol.
class_name Aspiration
extends Node3D

const COULEUR: Color = Color(0.7, 1.0, 0.85)
const FICHIER: String = "res://modeles/effets/sorts/aspiration.glb"
# Le rayon (m) du tourbillon dans son fichier.
const RAYON_FICHIER: float = 5.0
# Chacun a une soixantaine de petites formes à dessiner : pas plus de tant à la fois.
const TOURBILLONS_MAX: int = 3
# Un projectile ennemi arrivé à cette distance (m, vu de dessus) du centre est avalé.
const DISTANCE_AVALE: float = 0.8
# Les ennemis aspirés s'arrêtent à cette distance du centre (ils ne se marchent pas dessus).
const DISTANCE_MIN: float = 1.3
# Une tornade aspirée s'arrête plus près : elle vient brûler le monstre aspirant.
const DISTANCE_MIN_TORNADE: float = 0.3
# Vitesse (degrés par seconde) à laquelle un projectile est tourné vers le centre
# (240 avant l'étape 174 : l'aspiration est 2 fois moins forte depuis).
const DEVIATION: float = 120.0
# Opacité du simple cercle.
const OPACITE_CERCLE: float = 0.2

# Combien de tourbillons sont montrés en ce moment.
static var _montres: int = 0

## Jusqu'où il aspire (rayon en mètres, vu de dessus).
@export var rayon: float = 5.0
## La vitesse (m/s) à laquelle il attire les ennemis et les tornades (moins pour ceux qui
## résistent au recul, comme le golem de glace). 6 avant l'étape 174.
@export var vitesse: float = 3.0

var tourbillon: ModeleEffet = null


func _ready() -> void:
	# « top_level » : il ne tourne pas et ne grandit pas avec le monstre ; on le replace
	# nous-mêmes sous ses pieds à chaque image.
	top_level = true
	_suivre_le_porteur()
	if _montres < TOURBILLONS_MAX:
		tourbillon = ModeleEffet.creer_a_cote(get_parent() as Node3D, FICHIER)
	if tourbillon == null:
		_ajouter_un_cercle()
		return
	_montres += 1
	tourbillon.scale = Vector3.ONE * rayon / RAYON_FICHIER
	tourbillon.enchainer("Naissance", "Aspire")


# Le statut est fini (ou le monstre est vaincu) : le tourbillon se défait.
func _exit_tree() -> void:
	if tourbillon == null:
		return
	_montres -= 1
	if is_instance_valid(tourbillon):
		tourbillon.finir()
	tourbillon = null


# Un cercle plat posé au sol, semi-transparent, sans lumière ni ombre (les aspirations en trop).
func _ajouter_un_cercle() -> void:
	var forme := TorusMesh.new()
	forme.inner_radius = 0.94
	forme.outer_radius = 1.0
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = Color(COULEUR, OPACITE_CERCLE)
	forme.material = materiau
	var cercle := MeshInstance3D.new()
	cercle.mesh = forme
	cercle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Aplati : un tore de 1 m de rayon, mis à la bonne taille.
	cercle.scale = Vector3(rayon, 0.05, rayon)
	cercle.position.y = 0.08
	add_child(cercle)


# Le tourbillon suit le monstre (sa position « adoucie » entre deux pas de physique).
func _process(_delta: float) -> void:
	var porteur := get_parent() as Node3D
	if is_instance_valid(tourbillon) and porteur != null:
		tourbillon.global_position = porteur.get_global_transform_interpolated().origin


func _physics_process(delta: float) -> void:
	_suivre_le_porteur()
	_aspirer_les_ennemis()
	_aspirer_les_projectiles(delta)
	_aspirer_les_tornades()


func _suivre_le_porteur() -> void:
	var porteur := get_parent() as Node3D
	if porteur != null:
		global_position = porteur.global_position


# L'écart vu de dessus (sans la hauteur) entre ce point et le centre.
func _vers_le_centre(point: Vector3) -> Vector3:
	var ecart := global_position - point
	ecart.y = 0.0
	return ecart


func _aspirer_les_ennemis() -> void:
	var porteur := get_parent()
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or ennemi == porteur or ennemi.etat == Ennemi.Etat.MORT:
			continue
		var ecart := _vers_le_centre(ennemi.global_position)
		var distance := ecart.length()
		if distance > rayon or distance < DISTANCE_MIN:
			continue
		var force := vitesse * (1.0 - ennemi.resistance_recul)
		# (Sans effacer un recul plus fort, s'il vient d'être frappé.)
		if ennemi.recul.length() < force:
			ennemi.recul = ecart / distance * force


# Les projectiles des ennemis (ceux qui visent le joueur) tournent peu à peu vers le centre ;
# arrivés tout près, ils sont avalés.
func _aspirer_les_projectiles(delta: float) -> void:
	for noeud in get_tree().get_nodes_in_group(Projectile.GROUPE):
		var projectile := noeud as Projectile
		if projectile == null or projectile.groupe_cibles != &"joueur" or projectile.a_touche:
			continue
		var ecart := _vers_le_centre(projectile.global_position)
		var distance := ecart.length()
		if distance > rayon:
			continue
		if distance < DISTANCE_AVALE:
			projectile.dissiper(COULEUR)
			continue
		var actuel := Vector3(projectile.direction.x, 0.0, projectile.direction.z)
		if actuel.length() < 0.01:
			continue
		var voulu := ecart / distance
		# slerp : on tourne la direction vers le centre, un peu à chaque image.
		var part := clampf(deg_to_rad(DEVIATION) * delta, 0.0, 1.0)
		projectile.direction = actuel.normalized().slerp(voulu, part).normalized()
		# Il « regarde » sa nouvelle direction (une flèche vole pointe en avant).
		projectile.look_at(projectile.global_position + projectile.direction, Vector3.UP)


func _aspirer_les_tornades() -> void:
	for noeud in get_tree().get_nodes_in_group(TornadeFeu.GROUPE):
		var tornade := noeud as TornadeFeu
		if tornade == null:
			continue
		var ecart := _vers_le_centre(tornade.global_position)
		var distance := ecart.length()
		if distance > rayon or distance < DISTANCE_MIN_TORNADE:
			continue
		if tornade.recul.length() < vitesse:
			tornade.recul = ecart / distance * vitesse
