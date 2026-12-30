# ronde_glace.gd
# La RONDE DE GLACE de la Valseuse de givre (étape 636, idée de la personne, 30/12/2026) : chaque
# fois qu'elle a perdu 30 % de sa vie maximum (à 70, 40 puis 10 %), elle quitte le combat.
# 1. PATINE : elle file vers une place libre et y patine un cercle ; la glace sort derrière elle
#    (CercleDeGlace). Dès cet instant, plus aucun coup ne lui fait rien.
# 2. ENFERMEE : elle tourne au milieu, les bras levés, et quatre DANSEUSES miniatures
#    (DanseuseGivre) sortent de la glace. Chaque danseuse vaincue fissure un quart du cercle.
# 3. La dernière vaincue, le cercle vole en éclats et le combat reprend.
# Si elle est à terre, étourdie, en l'air ou en pleine colère, la ronde attend qu'elle se relève.
# Plusieurs tranches de 30 % perdues d'un coup : une seule ronde.
# Coop : la phase et le nombre de danseuses partent avec l'état de la Valseuse (code / recevoir).
class_name RondeDeGlace
extends RefCounted

enum Phase { AUCUNE, PATINE, ENFERMEE }

const PART_PERDUE: float = 0.3
const NOMBRE: int = 4
const RAYON: float = 2.8
const VITESSE: float = 14.0
const VITESSE_VERS_LE_MILIEU: float = 7.0
# Elle tourne sur elle-même au milieu (radians par seconde).
const VITESSE_PIROUETTE: float = 3.2
# Le cercle se trace à cette distance (m) du héros (la 1re où il y a de la place) : il le voit.
const DISTANCES: Array[float] = [6.0, 7.5, 9.0]
const DIRECTIONS: int = 16
# Il faut ce rayon (m) sans mur ni pilier.
const PLACE_LIBRE: float = RAYON + 0.8
# Les danseuses sortent à cette distance (m) du milieu, à cet écart entre elles et avec le héros.
const DISTANCE_DANSEUSES: float = RAYON + 1.4
const ECART_DANSEUSES: float = 1.6

var valseuse: ValseuseGivre = null
var phase: Phase = Phase.AUCUNE
var restantes: int = 0
# Les tranches de 30 % déjà payées, et : en a-t-elle perdu une autre ?
var tranches: int = 0
var attendue: bool = false
var centre := Vector3.ZERO
var angle: float = 0.0
var sens: float = 1.0
var parcouru: float = 0.0
var sur_le_cercle: bool = false
var vitesse := Vector3.ZERO
var cercle: CercleDeGlace = null
var danseuses: Array[DanseuseGivre] = []


## Sa vie vient de changer.
func noter_la_vie(actuels: float, maximum: float) -> void:
	if actuels > 0.0 and _tranches_perdues(actuels, maximum) > tranches:
		attendue = true


func _tranches_perdues(actuels: float, maximum: float) -> int:
	return floori((1.0 - actuels / maxf(maximum, 1.0)) / PART_PERDUE + 0.001)


## À chaque pas, là où elle pense. Vrai : la ronde la conduit (elle ne fait rien d'autre).
func avancer(delta: float) -> bool:
	if phase == Phase.AUCUNE:
		if not attendue or not _peut_commencer():
			return false
		_commencer()
	var depart := valseuse.global_position
	if phase == Phase.PATINE:
		_patiner(delta)
	else:
		_tourner_au_milieu(delta)
	vitesse = (valseuse.global_position - depart) / maxf(delta, 0.001)
	vitesse.y = 0.0
	if phase == Phase.PATINE and vitesse.length() > 0.1:
		valseuse._regarder_vers(vitesse.normalized())
	return phase != Phase.AUCUNE


func _peut_commencer() -> bool:
	if valseuse.temps_apparition > 0.0 or valseuse.etat == Ennemi.Etat.ETOURDI:
		return false
	if valseuse.statuts.est_immobilise() or BarreBreak.est_brise(valseuse) or ColereBoss.en_cours:
		return false
	# (Sa cinématique de colère va se jouer : elle passe d'abord.)
	for enfant in valseuse.get_children():
		if enfant is ColereBoss:
			return false
	return not ProjectionEnnemi.est_a_terre(valseuse) and not ProjectionEnnemi.dans_les_airs(valseuse)


func _commencer() -> void:
	attendue = false
	tranches = _tranches_perdues(
		valseuse.points_de_vie.actuels, valseuse.points_de_vie.maximum)
	valseuse.quand_la_ronde_commence()
	phase = Phase.PATINE
	restantes = NOMBRE
	centre = _choisir_le_centre()
	var vers := valseuse.global_position - centre
	angle = atan2(vers.z, vers.x)
	sens = 1.0 if randf() < 0.5 else -1.0
	parcouru = 0.0
	sur_le_cercle = false
	_faire_fondre_les_murs()
	cercle = CercleDeGlace.new()
	cercle.source = valseuse
	cercle.rayon = RAYON
	cercle.angle_depart = angle
	cercle.sens = sens
	cercle.attente = valseuse.global_position.distance_to(_point(0.0)) / VITESSE
	cercle.delai = TAU * RAYON / VITESSE
	cercle.top_level = true
	cercle.position = centre
	valseuse.get_parent().add_child(cercle)


# Un point du cercle, après avoir patiné « tour » radians.
func _point(tour: float) -> Vector3:
	var ici := angle + sens * tour
	return centre + Vector3(cos(ici), 0.0, sin(ici)) * RAYON


# Elle rejoint le bord du cercle, puis en fait le tour.
func _patiner(delta: float) -> void:
	var pas := VITESSE * delta
	if not sur_le_cercle:
		valseuse.global_position = valseuse.global_position.move_toward(_point(0.0), pas)
		sur_le_cercle = valseuse.global_position.distance_to(_point(0.0)) < 0.05
		return
	parcouru = minf(parcouru + pas / RAYON, TAU)
	valseuse.global_position = _point(parcouru)
	if parcouru >= TAU:
		phase = Phase.ENFERMEE
		_appeler_les_danseuses()
		valseuse.quand_elle_s_enferme()


func _tourner_au_milieu(delta: float) -> void:
	valseuse.global_position = valseuse.global_position.move_toward(
		centre, VITESSE_VERS_LE_MILIEU * delta)
	valseuse.rotation.y += sens * VITESSE_PIROUETTE * delta
	var vivantes := 0
	for danseuse: Variant in danseuses:
		if is_instance_valid(danseuse) and (danseuse as Ennemi).etat != Ennemi.Etat.MORT:
			vivantes += 1
	restantes = vivantes
	if vivantes > 0:
		if is_instance_valid(cercle):
			cercle.fissurer(vivantes)
		return
	danseuses.clear()
	phase = Phase.AUCUNE
	if is_instance_valid(cercle):
		cercle.se_briser()
	valseuse.quand_la_ronde_finit()


## Elle est vaincue (ou retirée) pendant sa ronde : le cercle se brise.
func abandonner() -> void:
	attendue = false
	phase = Phase.AUCUNE
	danseuses.clear()
	if is_instance_valid(cercle):
		cercle.se_briser()


# --- La place du cercle ----------------------------------------------------------------------

# Autour du héros, la place libre la plus proche d'elle ; sinon le milieu de la salle.
func _choisir_le_centre() -> Vector3:
	var sol := Salle.limites_du_sol(valseuse, PLACE_LIBRE)
	var ici := valseuse.global_position
	var heros := valseuse.cible.global_position if is_instance_valid(valseuse.cible) else ici
	for distance in DISTANCES:
		var meilleur := Vector3.INF
		for i in DIRECTIONS:
			var tour := TAU * i / DIRECTIONS
			var point := heros + Vector3(cos(tour), 0.0, sin(tour)) * distance
			point.y = ici.y
			if sol.has_area() and not sol.has_point(Vector2(point.x, point.z)):
				continue
			var plus_loin := point.distance_to(ici) >= meilleur.distance_to(ici)
			if not plus_loin and _place_libre(point):
				meilleur = point
		if meilleur != Vector3.INF:
			return meilleur
	var milieu := sol.get_center()
	return Vector3(milieu.x, ici.y, milieu.y) if sol.has_area() else ici


# Ni mur, ni pilier, ni miroir de givre à cet endroit (ses murs de glace, eux, fondront).
func _place_libre(point: Vector3) -> bool:
	var forme := CylinderShape3D.new()
	forme.radius = PLACE_LIBRE
	forme.height = 1.0
	var demande := PhysicsShapeQueryParameters3D.new()
	demande.shape = forme
	demande.transform = Transform3D(Basis.IDENTITY, point + Vector3.UP * 1.1)
	for trouve in valseuse.get_world_3d().direct_space_state.intersect_shape(demande, 32):
		var corps := trouve["collider"] as Node
		if corps is MiroirGivre or (corps is StaticBody3D and not corps.get_parent() is MurGlace):
			return false
	var au_sol := valseuse._au_sol_le_plus_proche(point)
	return Vector2(au_sol.x - point.x, au_sol.z - point.z).length() < 0.4


func _faire_fondre_les_murs() -> void:
	for noeud in valseuse.get_tree().get_nodes_in_group(MurGlace.GROUPE):
		var mur := noeud as MurGlace
		if mur != null and mur.global_position.distance_to(centre) < RAYON + 2.5:
			mur.fondre()


# --- Les danseuses ---------------------------------------------------------------------------

func _appeler_les_danseuses() -> void:
	danseuses.clear()
	var places: Array[Vector3] = []
	var heros := valseuse.cible.global_position if is_instance_valid(valseuse.cible) else centre
	for i in NOMBRE:
		var danseuse := valseuse.scene_danseuse.instantiate() as DanseuseGivre
		danseuse.renforcer_vie(valseuse.multiplicateur_vie_invocations)
		danseuse.multiplicateur_degats = valseuse.multiplicateur_degats
		danseuse.add_to_group(&"invocations")
		valseuse.get_parent().add_child(danseuse)
		danseuse.global_position = _place_de_danseuse(i, places, heros)
		danseuse.reset_physics_interpolation()
		places.append(danseuse.global_position)
		danseuses.append(danseuse)


# Tout autour du cercle, jamais deux au même endroit ni sur le héros.
func _place_de_danseuse(numero: int, prises: Array[Vector3], heros: Vector3) -> Vector3:
	var vers := heros - centre
	var debut := atan2(vers.z, vers.x) + TAU / NOMBRE * (numero + 0.5)
	var point := centre
	for essai in 12:
		var tour := debut + ceilf(essai / 2.0) * 0.4 * (1.0 if essai % 2 == 0 else -1.0)
		var voulu := centre + Vector3(cos(tour), 0.0, sin(tour)) * DISTANCE_DANSEUSES
		point = valseuse._au_sol_le_plus_proche(voulu)
		var libre := point.distance_to(heros) >= ECART_DANSEUSES
		for autre in prises:
			libre = libre and point.distance_to(autre) >= ECART_DANSEUSES
		if libre:
			break
	return point


# --- Coop ------------------------------------------------------------------------------------

func code() -> int:
	return int(phase) | (restantes << 2)


func recevoir(nouveau: int) -> void:
	phase = (nouveau & 3) as Phase
	restantes = nouveau >> 2
