# danseuse_givre.gd
# Une DANSEUSE DE GIVRE (étape 636) : la Valseuse en miniature. Quatre d'entre elles sortent de la
# glace quand la Valseuse s'enferme dans son cercle (RondeDeGlace) ; les vaincre toutes le brise.
# - Elles dansent une RONDE autour du héros, à égale distance les unes des autres.
# - Chacune son tour (toutes les INTERVALLE s), l'une d'elles s'arrête, se tourne vers lui et le
#   traverse d'une GLISSADE (son attaque : une charge ; le couloir s'allume au sol avant).
# - Un coup les interrompt ; elles ne rapportent rien (sinon on ferait durer le combat).
# L'heure de la ronde est celle du jeu : elles restent ensemble sans se parler.
class_name DanseuseGivre
extends Ennemi

const GROUPE: StringName = &"danseuses_givre"
const RAYON_RONDE: float = 4.4
## Un tour de ronde (s), et le temps entre deux glissades.
const DUREE_TOUR: float = 6.5
const INTERVALLE: float = 1.5
# Seule, elle n'attaque qu'un tour sur deux.
const TOURS_AU_MOINS: int = 2
# Elle glisse si le héros est entre ces distances (m).
const DISTANCE_MIN: float = 1.2
const DISTANCE_MAX: float = 7.0
# Elle ralentit à cette distance (m) de sa place, et contourne le cercle de glace d'autant.
const FREINAGE: float = 0.7
const MARGE_CERCLE: float = 0.9

var dernier_tour: int = -1


func _ready() -> void:
	super()
	add_to_group(GROUPE)


func _poursuivre(delta: float) -> Vector3:
	if cible == null:
		return Vector3.ZERO
	var rang := 0
	var nombre := 0
	for noeud in get_tree().get_nodes_in_group(GROUPE):
		var danseuse := noeud as DanseuseGivre
		if danseuse == null or danseuse.etat == Etat.MORT:
			continue
		if danseuse == self:
			rang = nombre
		nombre += 1
	if _est_mon_tour(rang, nombre):
		attaque_en_cours = attaque
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	var place := _place_dans_la_ronde(rang, nombre)
	var reste := place - global_position
	reste.y = 0.0
	var direction := direction_vers(place, delta)
	if reste.length() < 0.1 or direction == Vector3.ZERO:
		_tourner_vers_cible(delta)
		return Vector3.ZERO
	# Elle regarde où elle glisse.
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z),
		clampf(vitesse_rotation * delta, 0.0, 1.0))
	return direction * vitesse * clampf(reste.length() / FREINAGE, 0.0, 1.0)


static func _heure() -> float:
	return Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)


func _est_mon_tour(rang: int, nombre: int) -> bool:
	var tour := floori(_heure() / INTERVALLE)
	if tour == dernier_tour or tour % maxi(nombre, TOURS_AU_MOINS) != rang:
		return false
	var distance := global_position.distance_to(cible.global_position)
	if distance < DISTANCE_MIN or distance > DISTANCE_MAX or not _voit_la_cible():
		return false
	dernier_tour = tour
	return true


func _place_dans_la_ronde(rang: int, nombre: int) -> Vector3:
	var angle := TAU * (_heure() / DUREE_TOUR + float(rang) / maxi(nombre, 1))
	var place := cible.global_position + Vector3(cos(angle), 0.0, sin(angle)) * RAYON_RONDE
	var sol := Salle.limites_du_sol(self, 1.0)
	if sol.has_area():
		place.x = clampf(place.x, sol.position.x, sol.end.x)
		place.z = clampf(place.z, sol.position.y, sol.end.y)
	# Jamais dans le cercle de glace : elle passe à côté.
	var cercle := get_tree().get_first_node_in_group(CercleDeGlace.GROUPE) as CercleDeGlace
	if cercle != null:
		var vers := place - cercle.global_position
		vers.y = 0.0
		var limite := cercle.rayon + MARGE_CERCLE
		if vers.length() < limite:
			var sens := vers.normalized() if vers.length() > 0.05 else Vector3.BACK
			place = cercle.global_position + sens * limite
	place.y = global_position.y
	return place


# La glissade : elle traverse le héros (sans s'y cogner), et ressort de l'autre côté.
func _debut_attaque_active() -> void:
	_traverser_les_heros(true)


func _changer_etat(nouvel_etat: Etat) -> void:
	if etat == Etat.ACTIVE and nouvel_etat != Etat.ACTIVE and not miroir:
		_traverser_les_heros(false)
	super(nouvel_etat)


func _traverser_les_heros(oui: bool) -> void:
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var heros := noeud as PhysicsBody3D
		if heros != null and oui:
			add_collision_exception_with(heros)
		elif heros != null:
			remove_collision_exception_with(heros)
