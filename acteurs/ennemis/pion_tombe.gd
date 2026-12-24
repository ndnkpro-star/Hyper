# pion_tombe.gd
# La place où un PION est tombé (étape 511). L'Augure et l'Impératrice peuvent l'y RELEVER : il se
# remet debout avec une partie de ses points de vie. Un pion relevé ne peut pas l'être une 2e fois,
# et ne rapporte rien (on ne gagne pas d'expérience sans fin).
# Un simple repère, sans image : le cercle de la canalisation montre où il va se relever.
class_name PionTombe
extends Node3D

const GROUPE: StringName = &"pions_tombes"
## Il ne peut plus être relevé après ce temps (s).
const DUREE: float = 45.0
## La part de sa vie qu'il retrouve.
const PART_DE_VIE: float = 0.6

var camp: int = Camp.BLANC
var scene: String = ""
var temps: float = 0.0


static func poser(pion: PieceEchecs) -> void:
	var tombe := PionTombe.new()
	tombe.camp = pion.camp
	tombe.scene = pion.scene_file_path
	tombe.top_level = true
	tombe.position = pion.global_position
	pion.get_parent().add_child(tombe)


## Le pion tombé de ce camp le plus proche (null : aucun à moins de « distance » m).
static func le_plus_proche(noeud: Node3D, son_camp: int, distance: float) -> PionTombe:
	var meilleur: PionTombe = null
	var meilleure_distance := distance
	for autre in noeud.get_tree().get_nodes_in_group(GROUPE):
		var tombe := autre as PionTombe
		if tombe == null or tombe.camp != son_camp or tombe.is_queued_for_deletion():
			continue
		var ecart := tombe.global_position.distance_to(noeud.global_position)
		if ecart <= meilleure_distance:
			meilleur = tombe
			meilleure_distance = ecart
	return meilleur


func _ready() -> void:
	add_to_group(GROUPE)


func _physics_process(delta: float) -> void:
	temps += delta
	if temps >= DUREE:
		queue_free()


## Il se relève (« par » : l'Augure ou l'Impératrice, dont il prend la difficulté).
func relever(par: Ennemi) -> void:
	queue_free()
	var place := Camp.place_libre(self, global_position)
	if place == Vector3.INF or not ResourceLoader.exists(scene):
		return
	var pion := (load(scene) as PackedScene).instantiate() as PieceEchecs
	pion.camp = camp
	pion.releve = true
	pion.renforcer_vie(par.multiplicateur_vie_invocations * PART_DE_VIE)
	pion.multiplicateur_vie_invocations = par.multiplicateur_vie_invocations
	pion.multiplicateur_degats = par.multiplicateur_degats
	pion.experience_donnee = 0.0
	pion.or_donne = 0
	pion.essence_donnee = 0
	get_parent().add_child(pion)
	pion.global_position = place
	pion.reset_physics_interpolation()
	ChiffreDegats.afficher_texte(pion, "Debout !", Camp.couleur(camp))
