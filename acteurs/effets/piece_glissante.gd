# piece_glissante.gd
# Une pièce géante qui DÉVALE le plateau penché (colère des Deux Mains, étape 526). Son couloir se
# dessine d'abord en rouge, du haut au bas de la salle ; puis elle passe, couchée, à toute vitesse :
# elle touche une fois chacun de ceux qui sont sur sa route. On s'écarte, ou on roule au bon moment.
# Rien de solide. Elle s'arrête avec la main qui penche le plateau (groupe de ses effets).
class_name PieceGlissante
extends Node3D

const DUREE_ANNONCE: float = 0.95
const VITESSE: float = 15.0
const LARGEUR: float = 2.5
## Couchée, elle roule un peu sur elle-même.
const VITESSE_ROULIS: float = 5.5
const DUREE_FONDU: float = 0.3

var attaque: Attaque = null
var source: Ennemi = null
var sorte: StringName = FormesEchecs.TOUR
var camp: int = Camp.BLANC
var longueur: float = 30.0

var temps: float = 0.0
var parcouru: float = 0.0
var fini: float = 0.0
var touches: Array[Node3D] = []
var materiau := StandardMaterial3D.new()
var couloir := MeshInstance3D.new()
var piece := Node3D.new()


## « depart » : en haut du plateau ; elle descend vers +Z, sur « long » m.
static func lancer(lieu: Node, par: Ennemi, son_attaque: Attaque, sa_sorte: StringName,
		son_camp: int, depart: Vector3, long: float) -> PieceGlissante:
	var glissante := PieceGlissante.new()
	glissante.source = par
	glissante.attaque = son_attaque
	glissante.sorte = sa_sorte
	glissante.camp = son_camp
	glissante.longueur = long
	glissante.top_level = true
	glissante.position = Vector3(depart.x, 0.0, depart.z)
	lieu.add_child(glissante)
	return glissante


func _ready() -> void:
	add_to_group(Ennemi.GROUPE_EFFETS)
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = Color(FrappePiece.COULEUR, 0.0)
	var plan := PlaneMesh.new()
	plan.size = Vector2(LARGEUR, longueur)
	couloir.mesh = plan
	couloir.material_override = materiau
	couloir.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	couloir.position = Vector3(0.0, 0.07, longueur / 2.0)
	add_child(couloir)
	# Couchée sur le côté, le pied devant ; elle tourne autour de son milieu.
	var forme := PieceGeante.dessin(sorte, camp)
	forme.rotation.x = -PI / 2.0
	forme.position.z = float(FormesEchecs.HAUTEURS[sorte]) / 2.0
	piece.add_child(forme)
	piece.position.y = float(FormesEchecs.RAYONS[sorte])
	piece.visible = false
	add_child(piece)


func _physics_process(delta: float) -> void:
	temps += delta
	if temps < DUREE_ANNONCE:
		var part := temps / DUREE_ANNONCE
		materiau.albedo_color.a = 0.16 + 0.3 * part + 0.1 * sin(temps * 24.0)
		return
	if fini > 0.0:
		fini += delta
		piece.position.y -= 5.0 * delta
		if fini >= DUREE_FONDU:
			queue_free()
		return
	if not piece.visible:
		piece.visible = true
		piece.reset_physics_interpolation()
	parcouru += VITESSE * delta
	piece.position.z = parcouru
	piece.rotation.z += VITESSE_ROULIS * delta
	materiau.albedo_color.a = 0.42 * (1.0 - parcouru / longueur)
	_toucher()
	if parcouru >= longueur:
		fini = 0.001
		EffetPonctuel.creer(FrappePiece.SCENE_CHUTE, get_parent(), piece.global_position, 1.6,
			ImpactChute.couleur_du_sol(self))


func _toucher() -> void:
	var lanceur: Ennemi = source if is_instance_valid(source) else null
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var cible := noeud as Node3D
			if cible == null or cible in touches or not cible.has_method("recevoir_coup"):
				continue
			var ecart := cible.global_position - piece.global_position
			if absf(ecart.x) > LARGEUR / 2.0 + FrappeAuSol.MARGE_CORPS or absf(ecart.z) > 1.5:
				continue
			if cible.has_method("peut_etre_touche") and not cible.call("peut_etre_touche"):
				continue
			touches.append(cible)
			cible.call("recevoir_coup", attaque.creer_coup(lanceur, Vector3.BACK))
