# vol_de_feu.gd
# La BOULE DE FEU niveau 3 (étape 287) : le héros s'envole « duree_vol » secondes, intouchable
# (il est « piloté » : Joueur.pilote). Pendant le vol, les commandes de déplacement ne bougent plus
# le héros mais un CURSEUR au sol (le cercle montre la taille de l'explosion). Le bouton du sort
# tire l'attaque du sort (la grande boule de feu, ses 2 boules en orbite, l'explosion, le sol en
# feu et les éclats) du ciel vers le curseur : elle passe par-dessus les murs et les piliers.
# « tirs_max » tirs au plus (+1 tir et +1 s de vol par utilisation en plus du sort, étape 290 ;
# la caméra suit le curseur pendant le vol). Après le dernier tir, ou à la fin du temps, le héros
# redescend et le sort s'arrête : sa recharge ne démarre qu'à ce moment-là.
# Étape 416 : pendant le vol (une canalisation), un cercle magique tourne au sol sous le héros.
class_name VolDeFeu
extends EffetSort

const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
# Étape 434 : la colonne de lumière qui annonce chaque tir au sol (atelier 3D, idée 1c).
const SCENE_COLONNE: PackedScene = preload("res://acteurs/effets/sorts/colonne_tir_ciel.tscn")
const COULEUR: Color = Color(1.0, 0.42, 0.12)
## Hauteur (m) du vol.
const HAUTEUR_VOL: float = 3.0
## Temps (s) pour monter, et pour redescendre.
const DUREE_MONTEE: float = 0.35
## Les tirs partent à cette hauteur (m) au-dessus des pieds du héros, et visent cette hauteur
## au-dessus du curseur (comme une boule de feu lancée à hauteur de poitrine).
const HAUTEUR_TIR: float = 1.1
## Vitesse (m/s) du curseur (étape 290 : 11 × 1,5).
const VITESSE_CURSEUR: float = 16.5
## Secondes de vol en plus pour chaque utilisation en plus du sort (étape 290).
const SECONDES_PAR_UTILISATION: float = 1.0
## Le curseur reste entre ces distances (m) du héros.
const DISTANCE_MIN: float = 1.5
const DISTANCE_MAX: float = 11.0
## Distance (m) du curseur au début du vol, devant le héros.
const DISTANCE_DEPART: float = 5.0
## Temps (s) au moins entre deux tirs.
const PAUSE_TIRS: float = 0.3
## Après le dernier tir, le héros attend ce temps (s) avant de redescendre.
const ATTENTE_APRES_DERNIER_TIR: float = 0.4
## Taille (m) des boules de feu qui restent à tirer, au-dessus de la tête du héros.
const TAILLE_RESERVE: float = 0.36

## Durée (s) du vol.
@export var duree_vol: float = 5.0
## Nombre de tirs au plus.
@export var tirs_max: int = 3

var temps: float = 0.0
var tirs_faits: int = 0
var pause_tirs: float = 0.0
var moment_dernier_tir: float = 0.0
# Moment (temps) où il a commencé à redescendre (-1 : il vole encore).
var debut_descente: float = -1.0
# Le curseur (un nœud à part, top_level : il ne suit pas l'effet) et son cercle.
var curseur: Node3D = null
var cercle: MeshInstance3D = null
# Les boules de feu qui restent à tirer, au-dessus de la tête du héros.
var reserve: Array[MeshInstance3D] = []
var cercle_heros: CercleCanalisation = null


func commencer() -> void:
	global_position = joueur.global_position
	# Étape 290 : chaque utilisation en plus du sort (objets, cartes : Focus...) donne ici un tir
	# et 1 s de vol de plus, à chaque lancement (Sort.utilisations_dans_l_effet).
	if sort.utilisations_dans_l_effet:
		var en_plus := lanceur.utilisations_en_plus
		tirs_max += en_plus
		duree_vol += en_plus * SECONDES_PAR_UTILISATION
	piloter_le_heros()
	_dessiner()
	curseur.global_position = _garder_le_curseur(joueur.global_position + direction * DISTANCE_DEPART)
	# Pendant le vol, la caméra suit le curseur (étape 290).
	CameraSuiveuse.suivre_un_point(self, curseur)
	# Bras levés pendant tout le vol (animation « bras levés » de l'atelier 3D, étape 423).
	if joueur.modele_anime != null:
		joueur.modele_anime.lever_les_bras(duree_vol + DUREE_MONTEE)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), joueur.global_position, 1.5, COULEUR)
	cercle_heros = CercleCanalisation.poser(joueur, COULEUR, CercleCanalisation.DIAMETRE_HEROS,
		self)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(joueur) or joueur.pilote != self:
		queue_free()
		return
	temps += delta
	pause_tirs = maxf(pause_tirs - delta, 0.0)
	if debut_descente < 0.0:
		_bouger_le_curseur(delta)
		_tourner_le_heros()
		var tout_tire := tirs_faits >= tirs_max
		if temps >= duree_vol or (tout_tire and temps - moment_dernier_tir >= ATTENTE_APRES_DERNIER_TIR):
			_redescendre()
	elif temps - debut_descente >= DUREE_MONTEE:
		_atterrir()
		return
	_animer()


# Le modèle du héros monte, flotte (une petite vague), puis redescend.
func hauteur_du_heros() -> float:
	if debut_descente >= 0.0:
		return HAUTEUR_VOL * (1.0 - clampf((temps - debut_descente) / DUREE_MONTEE, 0.0, 1.0))
	var montee := clampf(temps / DUREE_MONTEE, 0.0, 1.0)
	return montee * (HAUTEUR_VOL + sin(temps * 3.0) * 0.15)


# Pendant le vol, c'est l'effet qui reçoit le bouton du sort : il tire.
func prend_le_bouton() -> bool:
	return true


func bouton_sort() -> void:
	if debut_descente >= 0.0 or tirs_faits >= tirs_max or pause_tirs > 0.0:
		return
	tirs_faits += 1
	pause_tirs = PAUSE_TIRS
	moment_dernier_tir = temps
	_tirer()


# La recharge du sort attend la fin du vol.
func retient_la_recharge() -> bool:
	return true


# Les commandes de déplacement (clavier, stick, joystick tactile) bougent le curseur.
func _bouger_le_curseur(delta: float) -> void:
	var entree := joueur.direction_commandes()
	if entree.length() > 0.01:
		var voulu := curseur.global_position + entree * VITESSE_CURSEUR * delta
		curseur.global_position = _garder_le_curseur(voulu)


# Le curseur reste près du héros (ni dessous, ni trop loin), sur le sol où l'on peut marcher.
func _garder_le_curseur(point: Vector3) -> Vector3:
	var heros := joueur.global_position
	var vers := Vector3(point.x - heros.x, 0.0, point.z - heros.z)
	if vers.length() < 0.01:
		vers = _regard_a_plat()
	vers = vers.limit_length(DISTANCE_MAX)
	if vers.length() < DISTANCE_MIN:
		vers = vers.normalized() * DISTANCE_MIN
	var sol := au_sol(heros + vers)
	return Vector3(sol.x, heros.y, sol.z)


func _regard_a_plat() -> Vector3:
	var regard := joueur.direction_regard()
	regard.y = 0.0
	return regard.normalized() if regard.length() > 0.01 else Vector3.FORWARD


# Le héros regarde toujours le curseur.
func _tourner_le_heros() -> void:
	var vers := curseur.global_position - joueur.global_position
	if Vector2(vers.x, vers.z).length() > 0.1:
		joueur.rotation.y = atan2(-vers.x, -vers.z)


# Un tir : l'attaque du sort, du ciel jusqu'au curseur. Elle traverse les murs et explose en
# arrivant (ou sur le premier ennemi qu'elle rencontre en chemin).
func _tirer() -> void:
	var attaque := sort.attaque
	if attaque == null or attaque.scene_projectile == null:
		return
	var cible := curseur.global_position + Vector3.UP * HAUTEUR_TIR
	var depart := joueur.global_position + Vector3.UP * (hauteur_du_heros() + HAUTEUR_TIR)
	# Pas tout droit vers le bas (le projectile ne saurait pas comment se tourner).
	if Vector2(cible.x - depart.x, cible.z - depart.z).length() < 0.3:
		depart -= _regard_a_plat() * 0.6
	var vers := cible - depart
	var projectile := attaque.scene_projectile.instantiate() as Projectile
	projectile.attaque = attaque
	projectile.source = joueur
	projectile.direction = vers.normalized()
	projectile.groupe_cibles = &"ennemis"
	projectile.par_sort = true
	projectile.multiplicateur_degats = multiplicateur
	projectile.traverse_les_murs = true
	projectile.portee_imposee = vers.length()
	projectile.explose_en_fin_de_course = true
	lieu_des_effets().add_child(projectile)
	projectile.global_position = depart
	projectile.reset_physics_interpolation()
	projectile.creer_satellites()
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), depart, 1.0, COULEUR)
	# La colonne descend du ciel sur le curseur et se resserre quand le tir arrive.
	var vol := vers.length() / maxf(attaque.vitesse_projectile, 0.1)
	EffetAtelier.poser(SCENE_COLONNE, lieu_des_effets(), curseur.global_position, -1.0, vol)


func _redescendre() -> void:
	debut_descente = temps
	# Il baisse les bras pour redescendre (le vol peut finir avant la fin prévue : tout est tiré).
	if joueur.modele_anime != null:
		joueur.modele_anime.arreter_action()
	CercleCanalisation.enlever(cercle_heros)
	cercle_heros = null
	# La caméra revient sur le héros.
	CameraSuiveuse.suivre_un_point(self, null)
	if is_instance_valid(curseur):
		curseur.visible = false


func _atterrir() -> void:
	lacher_le_heros()
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), joueur.global_position, 1.5, COULEUR)
	queue_free()


# Les dessins : le curseur (cercle de la taille de l'explosion + point au centre), une lueur de
# feu au sol sous le héros, et les boules qui restent à tirer.
func _dessiner() -> void:
	curseur = Node3D.new()
	curseur.top_level = true
	add_child(curseur)
	var rayon := maxf(sort.attaque.rayon_explosion if sort.attaque != null else 0.0, 1.0)
	var anneau := TorusMesh.new()
	anneau.inner_radius = rayon - 0.15
	anneau.outer_radius = rayon
	anneau.rings = 48
	anneau.ring_segments = 6
	cercle = ajouter_forme(anneau, Color(COULEUR, 0.85), curseur)
	cercle.position = Vector3.UP * 0.08
	var fond := CylinderMesh.new()
	fond.top_radius = rayon
	fond.bottom_radius = rayon
	fond.height = 0.02
	ajouter_forme(fond, Color(COULEUR, 0.14), curseur).position = Vector3.UP * 0.05
	var centre := CylinderMesh.new()
	centre.top_radius = 0.3
	centre.bottom_radius = 0.3
	centre.height = 0.04
	ajouter_forme(centre, Color(1.0, 0.85, 0.4, 0.9), curseur).position = Vector3.UP * 0.07
	var lueur := CylinderMesh.new()
	lueur.top_radius = 0.9
	lueur.bottom_radius = 0.9
	lueur.height = 0.02
	ajouter_forme(lueur, Color(COULEUR, 0.3)).position = Vector3.UP * 0.04
	for i in tirs_max:
		var boule := SphereMesh.new()
		boule.radius = TAILLE_RESERVE * 0.5
		boule.height = TAILLE_RESERVE
		boule.radial_segments = 12
		boule.rings = 6
		reserve.append(ajouter_forme(boule, Color(1.0, 0.6, 0.2)))


func _animer() -> void:
	if is_instance_valid(cercle):
		var battement := 1.0 + 0.04 * sin(temps * 8.0)
		cercle.scale = Vector3(battement, 1.0, battement)
	# Les boules qui restent tournent au-dessus de la tête du héros (une de moins à chaque tir).
	var restantes := tirs_max - tirs_faits
	var hauteur := hauteur_du_heros() + 2.4
	for i in reserve.size():
		var boule := reserve[i]
		boule.visible = i < restantes and debut_descente < 0.0
		var angle := temps * 2.5 + TAU * i / float(maxi(restantes, 1))
		boule.position = Vector3(cos(angle) * 0.5, hauteur, sin(angle) * 0.5)
