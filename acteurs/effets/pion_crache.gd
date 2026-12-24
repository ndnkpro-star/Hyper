# pion_crache.gd
# Un PION GÉANT craché par Gambit (étape 527) : il sort de sa gueule, monte, et retombe sur le
# cercle rouge en tournant sur lui-même. Il reste planté un court instant (PieceGeante), puis
# s'enfonce, et un vrai pion en sort (sauf s'il y en a déjà assez : c'est Gambit qui le dit).
class_name PionCrache
extends Node3D

const RAYON: float = 2.2
const HAUTEUR_DU_VOL: float = 5.5
const TEMPS_DEBOUT: float = 1.1

var gambit: Gambit = null
var attaque: Attaque = null
var camp: int = Camp.NOIR
var depart: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.ZERO
var duree: float = 1.0
## Elle le crache un peu plus tard (s) : la zone est déjà montrée.
var attente: float = 0.0
var temps: float = 0.0
var pion := Node3D.new()
var zone: FrappePiece = null


static func lancer(par: Gambit, son_attaque: Attaque, bouche: Vector3, point: Vector3,
		son_camp: int, vol: float, retard: float) -> void:
	var crache := PionCrache.new()
	crache.gambit = par
	crache.attaque = son_attaque
	crache.camp = son_camp
	crache.depart = bouche
	crache.arrivee = Vector3(point.x, 0.0, point.z)
	crache.duree = vol
	crache.attente = retard
	crache.top_level = true
	crache.position = bouche
	par.get_parent().add_child(crache)


func _ready() -> void:
	add_to_group(Ennemi.GROUPE_EFFETS)
	# Il tourne autour de son milieu.
	var forme := PieceGeante.dessin(FormesEchecs.PION, camp)
	forme.position.y = -float(FormesEchecs.HAUTEURS[FormesEchecs.PION]) / 2.0
	pion.add_child(forme)
	pion.visible = false
	add_child(pion)
	zone = FrappePiece.poser(get_parent(), gambit, attaque, FrappePiece.Zone.CERCLE, arrivee,
		0.0, RAYON, duree + attente)


func _physics_process(delta: float) -> void:
	temps += delta
	var part := clampf((temps - attente) / maxf(duree, 0.01), 0.0, 1.0)
	pion.visible = temps >= attente
	var demi := float(FormesEchecs.HAUTEURS[FormesEchecs.PION]) / 2.0
	global_position = depart.lerp(arrivee + Vector3.UP * demi, part) \
		+ Vector3.UP * 4.0 * HAUTEUR_DU_VOL * part * (1.0 - part)
	pion.rotation.x = TAU * 2.0 * part
	pion.scale = Vector3.ONE * lerpf(0.35, 1.0, minf(part * 3.0, 1.0))
	if part >= 1.0:
		_s_ecraser()


# (Gambit vaincue, ses effets disparaissent : la zone part avec lui.)
func _s_ecraser() -> void:
	if is_instance_valid(zone):
		zone.frapper()
	if is_instance_valid(gambit):
		var plante := PieceGeante.planter(get_parent(), FormesEchecs.PION, camp, arrivee,
			TEMPS_DEBOUT, gambit)
		plante.quand_finie = gambit.laisser_un_pion.bind(camp, arrivee)
	queue_free()
