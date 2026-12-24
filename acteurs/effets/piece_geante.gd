# piece_geante.gd
# Une PIÈCE D'ÉCHECS GÉANTE (étape 526), abattue par une des Deux Mains : elle reste plantée
# quelques secondes dans le damier, comme un pilier. C'est un vrai obstacle (StaticBody3D) : on s'y
# cogne, les tirs s'y écrasent, on peut s'abriter derrière. Puis elle s'enfonce dans le sol.
# dessin() : la même pièce sans rien de solide (celle que tient la main, celles qui glissent).
class_name PieceGeante
extends StaticBody3D

const DUREE_ENFONCEMENT: float = 0.7
## Personne ne doit se retrouver exactement au même point qu'elle : elle se décale d'autant (m).
const ECART_MIN: float = 0.4

var sorte: StringName = FormesEchecs.TOUR
var camp: int = Camp.BLANC
var duree: float = 7.0
## La main qui l'a abattue (elle disparaît avec elle).
var source: Ennemi = null
## Appelée quand elle s'enfonce (le Pion géant laisse la place à un vrai pion).
var quand_finie: Callable = Callable()

var temps: float = 0.0
var s_enfonce: bool = false
var collision := CollisionShape3D.new()
var visuel: MeshInstance3D = null


## L'image d'une pièce, son pied à l'origine.
static func dessin(sa_sorte: StringName, son_camp: int) -> MeshInstance3D:
	var forme := MeshInstance3D.new()
	forme.mesh = FormesEchecs.piece(sa_sorte, son_camp)
	return forme


static func planter(lieu: Node, sa_sorte: StringName, son_camp: int, point: Vector3,
		temps_debout: float, par: Ennemi) -> PieceGeante:
	var piece := PieceGeante.new()
	piece.sorte = sa_sorte
	piece.camp = son_camp
	piece.duree = temps_debout
	piece.source = par
	piece.top_level = true
	piece.position = Vector3(point.x, 0.0, point.z)
	lieu.add_child(piece)
	return piece


func _ready() -> void:
	add_to_group(Ennemi.GROUPE_EFFETS)
	var hauteur := hauteur_totale()
	var forme := CylinderShape3D.new()
	forme.radius = float(FormesEchecs.RAYONS[sorte]) * 0.92
	forme.height = hauteur
	collision.shape = forme
	collision.position.y = hauteur / 2.0
	add_child(collision)
	visuel = dessin(sorte, camp)
	add_child(visuel)
	_se_decaler()
	# Elle s'écrase un peu sous le choc, puis se redresse.
	visuel.scale = Vector3(1.18, 0.78, 1.18)
	create_tween().tween_property(visuel, "scale", Vector3.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(delta: float) -> void:
	temps += delta
	if temps >= duree and not s_enfonce:
		s_enfoncer()


func hauteur_totale() -> float:
	return float(FormesEchecs.HAUTEURS[sorte])


# Tombée pile sur quelqu'un : elle se décale un peu (deux corps au même point s'éjectent).
func _se_decaler() -> void:
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES, &"ennemis"]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps := noeud as Node3D
			if corps == null or corps == source:
				continue
			var ecart := position - corps.global_position
			ecart.y = 0.0
			if ecart.length() < ECART_MIN:
				position += Vector3(ECART_MIN, 0.0, 0.0)
				return


func s_enfoncer() -> void:
	if s_enfonce:
		return
	s_enfonce = true
	collision.set_deferred("disabled", true)
	if quand_finie.is_valid():
		quand_finie.call()
	var animation := create_tween()
	animation.tween_property(visuel, "position:y", -hauteur_totale() - 0.2,
		DUREE_ENFONCEMENT).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	animation.tween_callback(queue_free)
