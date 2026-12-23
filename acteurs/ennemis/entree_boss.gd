# entree_boss.gd
# L'ENTRÉE THÉÂTRALE des boss (étape 415, demande du 20/12/2026 : « Ajoute à tous les boss
# l'entrée théâtrale comme pour le Marché noir ») : les 8 boss de monde (salle du boss) et
# M le Maudit. Le Marché noir garde la sienne (MiseEnSceneMarcheNoir) ; les mini-boss n'en ont pas.
# - Tout se fige : le héros ne bouge plus (ni Buddy, ni Âme sœur, qui sont ses enfants), et le
#   boss attend, tourné vers lui (il reste « en apparition » : il ne fait rien, rien ne le
#   touche).
# - La caméra s'approche du boss et la salle s'assombrit pendant qu'il sort de terre.
# - Une fois arrivé : une onde de sa couleur au sol, de la poussière, l'écran tremble, et un grand
#   titre traverse l'écran : son nom et une phrase (Boss.sous_titre_entree).
# - Puis tout repart : la caméra revient sur le héros, la lumière revient, le combat commence.
# Rien en coop (le serveur fait vivre les boss, et chaque joueur serait figé à un moment différent).
# Ce nœud est un enfant du boss : il ne change rien aux règles du combat, il ne fait que ce
# qu'on voit.
class_name EntreeBoss
extends Node3D

## L'entrée en scène dure ce temps (s) après l'apparition du boss.
const DUREE_PRESENTATION: float = 2.6
## Pendant ce temps, la caméra est presque deux fois plus près, et la salle à 35 % de sa lumière.
const ZOOM: float = 0.55
const LUMIERE: float = 0.35
## La caméra vise ce point au-dessus de ses pieds (m).
const HAUTEUR_CAMERA: float = 1.2
## L'onde au sol quand il arrive : de cette taille (m) à TAILLE_ONDE, en DUREE_ONDE secondes.
const TAILLE_ONDE: float = 9.0
const DUREE_ONDE: float = 0.6
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

var boss: Boss = null
var en_cours: bool = false
var joueur_fige: Joueur = null
var point_camera := Node3D.new()


## Le boss qui vient d'entrer dans l'arbre a-t-il droit à son entrée en scène ? Si oui, elle
## commence (juste après : le boss est posé à sa place après son add_child). Appelée par
## Boss._ready().
static func preparer(nouveau: Boss) -> void:
	if nouveau.sous_titre_entree.is_empty() or nouveau.miroir or Reseau.en_coop():
		return
	if nouveau.is_in_group(&"invocations"):
		return
	# Boss de la salle du boss, M le Maudit, ou boss appelé dans la salle d'essai (menu des outils).
	if not (nouveau.fin_de_salle_a_sa_mort or nouveau is Maudit
			or nouveau.is_in_group(BarreBoss.GROUPE)):
		return
	var entree := EntreeBoss.new()
	entree.boss = nouveau
	nouveau.add_child(entree)
	entree._commencer.call_deferred()


func _ready() -> void:
	point_camera.position = Vector3.UP * HAUTEUR_CAMERA * boss.recul_camera
	add_child(point_camera)


func _process(_delta: float) -> void:
	if en_cours and is_instance_valid(boss):
		point_camera.global_position = boss.point_a_filmer()


func _exit_tree() -> void:
	# Le boss disparaît en pleine entrée en scène (on quitte la partie...) : tout revient.
	if en_cours:
		_finir(0.0)


func _commencer() -> void:
	if boss == null or not is_inside_tree() or boss.etat == Ennemi.Etat.MORT:
		return
	en_cours = true
	# Le boss attend (« en apparition » : immobile, intouchable) jusqu'à la fin.
	boss.temps_apparition = maxf(boss.temps_apparition, 0.0) + DUREE_PRESENTATION + 0.2
	var avant_titre := maxf(boss.duree_apparition, 0.3)
	# Le héros se fige (comme tout son nœud : son modèle, Buddy, Âme sœur, ses sorts...).
	joueur_fige = get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Joueur
	if joueur_fige != null:
		joueur_fige.process_mode = Node.PROCESS_MODE_DISABLED
		_tourner_le_boss_vers(joueur_fige.global_position)
	CameraSuiveuse.suivre_un_point(self, point_camera)
	CameraSuiveuse.zoomer(self, ZOOM * boss.recul_camera, 0.7)
	ObscuriteSalle.assombrir(self, LUMIERE, 0.6)
	# La suite, au temps réel (le ralenti du jeu ne la ralentit pas).
	var suite := create_tween().set_ignore_time_scale(true)
	suite.tween_interval(avant_titre + 0.1)
	suite.tween_callback(_arriver)
	suite.tween_interval(DUREE_PRESENTATION)
	suite.tween_callback(_finir.bind(0.6))


# Il fait face au héros (vers -Z, comme tous les ennemis).
func _tourner_le_boss_vers(point: Vector3) -> void:
	var vers := point - boss.global_position
	vers.y = 0.0
	if vers.length() > 0.1:
		boss.look_at(boss.global_position + vers, Vector3.UP)


# Il est arrivé : l'onde au sol, la poussière, l'écran qui tremble, un geste, et son titre.
func _arriver() -> void:
	if not en_cours or not is_instance_valid(boss):
		return
	var couleur := boss.couleur_entree
	var lieu := boss.get_parent()
	if lieu != null:
		_poser_l_onde(lieu, boss.global_position, couleur)
		EffetPonctuel.creer(SCENE_POUSSIERE, lieu, boss.global_position + Vector3.UP * 0.3, 2.4,
			Color(0.55, 0.5, 0.45))
	Ressenti.secouer(0.5)
	if boss.modele_anime != null and boss.modele_anime.description != null:
		boss.modele_anime.jouer_action(boss.modele_anime.description.anim_sort, 1.0)
	TexteEcran.titre(self, boss.nom_annonce, boss.sous_titre_entree, StyleVerre.DORE,
		DUREE_PRESENTATION - 1.6)


# Une onde de lumière de sa couleur, à plat sur le sol, qui s'étend et s'efface.
func _poser_l_onde(lieu: Node, centre: Vector3, couleur: Color) -> void:
	var onde := MeshInstance3D.new()
	var forme := PlaneMesh.new()
	forme.size = Vector2.ONE
	onde.mesh = forme
	var materiau := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_anneau(), couleur,
		true, false)
	GardeMateriaux.garder(materiau)
	onde.material_override = materiau
	onde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	onde.top_level = true
	onde.position = Vector3(centre.x, 0.08, centre.z)
	onde.scale = Vector3.ONE * 0.8
	lieu.add_child(onde)
	var animation := onde.create_tween().set_parallel(true).set_ignore_time_scale(true)
	animation.tween_property(onde, "scale", Vector3.ONE * TAILLE_ONDE, DUREE_ONDE) \
		.set_ease(Tween.EASE_OUT)
	animation.tween_property(materiau, "albedo_color:a", 0.0, DUREE_ONDE).set_ease(Tween.EASE_IN)
	animation.chain().tween_callback(onde.queue_free)


# Le combat commence : le héros reprend vie, la caméra revient sur lui, la lumière revient.
func _finir(duree: float) -> void:
	if not en_cours:
		return
	en_cours = false
	if is_instance_valid(boss):
		boss.temps_apparition = 0.0
	if is_instance_valid(joueur_fige):
		joueur_fige.process_mode = Node.PROCESS_MODE_INHERIT
	joueur_fige = null
	if not is_inside_tree():
		return
	CameraSuiveuse.suivre_un_point(self, null)
	CameraSuiveuse.zoomer(self, 1.0, duree)
	ObscuriteSalle.eclaircir(self, duree * 1.3)
