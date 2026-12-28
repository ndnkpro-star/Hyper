# kunai_ciel.gd
# Le kunai explosif du Ten-Chi-Jin (étape 582, arme de jet) : lancé vers un ennemi EN L'AIR, il
# monte droit sur lui, l'attrape où qu'il soit et explose : 40 dégâts, l'ennemi est projeté.
# Il passe au-dessus des murs et des autres ennemis (ceux qui sont tout près sont soufflés aussi).
class_name KunaiCiel
extends Projectile

## Il explose à cette distance (m) du corps, du côté d'où il vient : le souffle pousse au loin.
const ECART: float = 0.45
const PORTEE_MAX: float = 26.0

var cible: Ennemi = null
var visee: Vector3 = Vector3.ZERO


# Remplace celle du Projectile.
func _physics_process(delta: float) -> void:
	_allumer_la_trainee()
	if a_touche:
		return
	if is_instance_valid(cible) and cible.etat != Ennemi.Etat.MORT:
		visee = cible.global_position + Vector3.UP * (0.9 + ProjectionEnnemi.hauteur_de(cible))
	var vers := visee - global_position
	var pas := attaque.vitesse_projectile * delta
	if vers.length() <= pas + ECART:
		_eclater_en_l_air()
		return
	direction = vers.normalized()
	global_position += direction * pas
	distance_parcourue += pas
	if absf(direction.y) < 0.97:
		look_at(global_position + direction, Vector3.UP)
	if distance_parcourue > PORTEE_MAX:
		_disparaitre()


func _eclater_en_l_air() -> void:
	a_touche = true
	var sens := Vector3(direction.x, 0.0, direction.z)
	if sens.length() < 0.05 and is_instance_valid(source):
		sens = -source.global_basis.z
	global_position = visee - sens.normalized() * ECART
	_exploser()
	_apres_impact(cible if is_instance_valid(cible) else null)
	_disparaitre()


# Il ne s'arrête sur rien d'autre que sa cible.
func _quand_un_corps_entre(_corps: Node3D) -> void:
	pass
