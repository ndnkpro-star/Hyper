# spectacle_loterie.gd
# Ce qui se passe AUTOUR de la roue pendant un tirage de la Loterie (étape 519) : le héros regarde
# (figé), la salle s'éteint, la caméra s'avance sur la roue, les projecteurs s'allument ; puis le
# lot s'affiche en grand, l'écran tremble, et tout redevient comme avant.
# Règle : tout ce qu'il change est rendu, même si la salle disparaît en plein spectacle.
# En coop, personne n'est figé et la caméra ne bouge pas (la partie continue pour les autres).
class_name SpectacleLoterie
extends Node3D

## Le temps que la salle s'éteigne, avant que la roue parte (en secondes).
const DUREE_ENTREE: float = 0.9
const PART_LUMIERE: float = 0.13
## La caméra : deux distances (téléphone debout, puis couché) et le point qu'elle regarde.
const ZOOM_DEBOUT: float = 0.8
const ZOOM_COUCHE: float = 0.72
const POINT_REGARDE := Vector3(0.0, 1.9, 0.3)
const DUREE_TITRE: float = 1.3

var roue: RoueLoterie = null
var joueur_fige: Joueur = null
var assombrie: bool = false
var camera_prise: bool = false
# Le nom du lot, tant qu'il traverse l'écran.
var titre: TexteEcran = null


# Pose le spectacle à côté de la roue, et le commence.
static func commencer(la_roue: RoueLoterie) -> SpectacleLoterie:
	var spectacle := SpectacleLoterie.new()
	spectacle.roue = la_roue
	spectacle.position = la_roue.position + POINT_REGARDE
	la_roue.get_parent().add_child(spectacle)
	return spectacle


func _ready() -> void:
	roue.lever_les_rideaux()
	roue.theatre.commencer_le_spectacle()
	if not ObscuriteSalle.est_assombrie(self):
		assombrie = true
		ObscuriteSalle.assombrir(self, PART_LUMIERE, 0.7)
	if Reseau.en_coop():
		return
	joueur_fige = get_tree().get_first_node_in_group(&"joueur") as Joueur
	if joueur_fige != null:
		joueur_fige.arreter_actions()
		joueur_fige.process_mode = Node.PROCESS_MODE_DISABLED
	camera_prise = true
	CameraSuiveuse.suivre_un_point(self, self)
	CameraSuiveuse.zoomer(self, ZOOM_DEBOUT if Ecran.portrait else ZOOM_COUCHE, 1.1)


# Le lot est tombé.
func annoncer(nom: String, detail: String) -> void:
	Ressenti.secouer(0.55)
	titre = TexteEcran.titre(self, nom, detail, StyleVerre.DORE, DUREE_TITRE)


# Étape 562 : attend que le nom du lot ait quitté l'écran. (Avant, la fenêtre de choix du Super
# bingo s'ouvrait 0,3 s trop tôt : elle met le jeu en pause, et le titre restait figé dessus.)
func attendre_la_fin_du_titre() -> void:
	while is_instance_valid(titre) and is_inside_tree():
		await get_tree().process_frame


# La salle se rallume, la caméra revient sur le héros, qui peut bouger.
func finir() -> void:
	_tout_rendre(0.8)
	roue.theatre.finir_le_spectacle(0.5)
	queue_free()


func _exit_tree() -> void:
	_tout_rendre(0.0)


func _tout_rendre(duree: float) -> void:
	if assombrie:
		assombrie = false
		ObscuriteSalle.eclaircir(self, duree)
	if joueur_fige != null:
		if is_instance_valid(joueur_fige):
			joueur_fige.process_mode = Node.PROCESS_MODE_INHERIT
		joueur_fige = null
	if camera_prise and is_inside_tree():
		camera_prise = false
		CameraSuiveuse.suivre_un_point(self, null)
		CameraSuiveuse.zoomer(self, 1.0, duree)
