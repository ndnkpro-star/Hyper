# carte_postale.gd
# La CARTE POSTALE d'un monde (étape 452, idée 8) : quand on y arrive, la caméra commence tout près
# du mur du fond, tournée vers l'horizon, puis elle recule et monte jusqu'à sa place habituelle
# au-dessus du héros, pendant que le nom du monde traverse l'écran. Moins de 3 secondes ; un appui
# (attaque, roulade ou toucher) la termine tout de suite.
# Pendant ce temps, le héros est figé et les ennemis attendent (Salle.en_attente).
# C'est une 2e caméra, posée le temps du vol : la caméra du jeu, elle, ne change pas.
# Rien en coop (les autres joueurs n'attendent pas), ni quand le jeu tourne sans écran.
class_name CartePostale
extends Camera3D

const DUREE: float = 2.9
## Le temps (s) que prend la fin du vol quand on veut passer.
const DUREE_PASSER: float = 0.25
## Le départ : à cette hauteur (m), si loin du mur du fond, si peu penchée vers le bas (degrés).
const HAUTEUR_DEPART: float = 8.0
const RECUL_DEPART: float = 11.0
const INCLINAISON_PORTRAIT: float = 34.0
const INCLINAISON_PAYSAGE: float = 20.0
const DECALAGE_DEPART: float = 5.0

## Ce que le HUD affiche en jeu, caché pendant le survol (l'image d'abord). Pas les menus.
const CACHES: Array[NodePath] = [
	^"Plaque", ^"StatutsHeros", ^"Aide", ^"Sort", ^"CommandesTactiles",
]

## Vrai pendant un survol.
static var en_cours: bool = false

var camera: Camera3D = null
var joueur: Joueur = null
var salle: Salle = null
var depart := Transform3D.IDENTITY
# De 0 (au départ) à 1 (à la place de la caméra du jeu).
var avancee: float = 0.0
var vitesse: float = 1.0 / DUREE
var mode_du_joueur: ProcessMode = PROCESS_MODE_INHERIT
# Les morceaux du HUD cachés, et leur transparence d'avant : [morceau, transparence].
var morceaux_du_hud: Array = []


## Commence le survol de cette salle, avec ce titre. Renvoie null s'il n'y en a pas.
static func jouer(
	camera_du_jeu: Camera3D, heros: Joueur, lieu: Salle, titre: String, sous_titre: String,
	couleur: Color
) -> CartePostale:
	if camera_du_jeu == null or heros == null or lieu == null or not lieu.is_inside_tree():
		return null
	if Reseau.en_coop() or DisplayServer.get_name() == "headless":
		return null
	var carte := CartePostale.new()
	carte.name = "CartePostale"
	carte.camera = camera_du_jeu
	carte.joueur = heros
	carte.salle = lieu
	lieu.add_child(carte)
	TexteEcran.titre(carte, titre, sous_titre, couleur, DUREE - 1.7)
	return carte


func _ready() -> void:
	en_cours = true
	salle.en_attente = true
	mode_du_joueur = joueur.process_mode
	joueur.process_mode = Node.PROCESS_MODE_DISABLED
	_cacher_le_hud()
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fov = camera.fov
	keep_aspect = camera.keep_aspect
	near = camera.near
	far = camera.far
	var boite := ConstructeurDecor.boite_du_sol(salle)
	var cote := -1.0 if randf() < 0.5 else 1.0
	var angle := INCLINAISON_PORTRAIT if Ecran.portrait else INCLINAISON_PAYSAGE
	depart = Transform3D(
		Basis.from_euler(Vector3(-deg_to_rad(angle), cote * 0.22, 0.0)),
		Vector3(boite.get_center().x + cote * DECALAGE_DEPART, boite.end.y + HAUTEUR_DEPART,
			boite.position.z + RECUL_DEPART)
	)
	global_transform = depart
	make_current()


func _exit_tree() -> void:
	# On quitte la salle en plein survol : tout revient quand même.
	_rendre_la_main()


func _process(delta: float) -> void:
	if not is_instance_valid(camera):
		queue_free()
		return
	avancee = minf(avancee + delta * vitesse, 1.0)
	# Un départ lent (on regarde l'horizon), puis un mouvement doux jusqu'au héros.
	var part := smoothstep(0.22, 1.0, avancee)
	global_transform = depart.interpolate_with(camera.global_transform, part)
	fov = camera.fov
	if avancee >= 1.0:
		_rendre_la_main()
		queue_free()


func _input(evenement: InputEvent) -> void:
	var passe := evenement is InputEventScreenTouch and evenement.is_pressed()
	for action: StringName in [&"attaque", &"esquive"]:
		passe = passe or evenement.is_action_pressed(action)
	if passe and avancee > 0.1:
		vitesse = 1.0 / DUREE_PASSER


# Rendus transparents, et pas « visible = false » : chaque morceau garde son propre réglage
# (l'aide des touches, par exemple, reste cachée sur un téléphone).
func _cacher_le_hud() -> void:
	var hud := get_tree().get_first_node_in_group(&"hud")
	if hud == null:
		return
	for chemin in CACHES:
		var morceau := hud.get_node_or_null(chemin) as CanvasItem
		if morceau != null:
			morceaux_du_hud.append([morceau, morceau.modulate.a])
			morceau.modulate.a = 0.0


func _rendre_la_main() -> void:
	if not en_cours:
		return
	en_cours = false
	for couple: Array in morceaux_du_hud:
		if is_instance_valid(couple[0]):
			(couple[0] as CanvasItem).modulate.a = float(couple[1])
	if is_instance_valid(joueur):
		joueur.process_mode = mode_du_joueur
	if is_instance_valid(salle):
		salle.en_attente = false
	if is_instance_valid(camera) and camera.is_inside_tree():
		camera.make_current()
