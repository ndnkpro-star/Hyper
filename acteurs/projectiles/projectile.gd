# projectile.gd
# Un projectile (une flèche, une boule de feu, un shuriken...) : il avance tout droit
# et touche la première cible qu'il rencontre. Les murs et les piliers l'arrêtent :
# on peut s'abriter derrière. Pendant une roulade, il traverse le joueur.
# S'il a un rayon d'explosion, il explose à l'impact et touche tout autour.
# S'il est « perforant », il traverse les cibles (chacune n'est touchée qu'une fois).
# Ses dégâts, sa vitesse et sa portée viennent de l'Attaque qui l'a tiré.
class_name Projectile
extends Area3D

# Tous les projectiles sont dans ce groupe (la Bourrasque les y cherche pour les dissiper).
const GROUPE: StringName = &"projectiles"
# Nom du nœud du sol de chaque lieu (salles, hub, bac à sable) : ce n'est pas un obstacle.
const NOM_SOL: StringName = &"Sol"
## Les corps qu'on peut frapper mais contre lesquels personne ne bute (les Deux Mains, étape 526)
## sont sur cette couche de collision, à part : tout ce qui touche les ennemis par sa zone
## (projectiles, orbes, zones au sol) doit la regarder aussi.
const COUCHE_DES_MAINS: int = 2

## Vitesse de rotation de la forme, en degrés par seconde (un shuriken qui tourne).
@export var rotation_forme: float = 0.0
## L'effet montré à l'impact (explosion de la boule de feu, éclaboussure du Torrent...) : une
## scène EffetPonctuel. S'il y en a un, il remplace le disque de l'explosion.
## (Sa traînée, s'il en a une, est le nœud CPUParticles3D « Trainee » de sa scène.)
@export var scene_impact: PackedScene
## Un tir très large (l'Onde tranchante, étape 629) : seul son MILIEU s'arrête contre un mur ou un
## pilier. Sinon il disparaîtrait dès que son bord en frôle un.
@export var bute_par_le_milieu: bool = false

# Réglés par celui qui tire, avant d'ajouter le projectile à la salle.
var attaque: Attaque
var source: Node3D
var direction: Vector3 = Vector3.FORWARD
# Le groupe des cibles qu'il peut toucher (« joueur » ou « ennemis »).
var groupe_cibles: StringName = &"joueur"
# Pour les projectiles du joueur : la partie du set (Arme.Partie ; -1 pour un sort) et
# la place du coup dans le combo (1, 2, 3 ; 0 sinon). Les objets du joueur en ont besoin.
var partie: int = -1
var numero: int = 0
# Vrai si un sort du joueur l'a lancé (boule de feu, torrent...).
var par_sort: bool = false
# Ses dégâts sont multipliés par ce nombre (ex. la Force du joueur au moment du lancer).
var multiplicateur_degats: float = 1.0
# Projectile en orbite (ex. Boule de feu niv. 2) : il tourne autour de « centre_orbite ».
var centre_orbite: Projectile = null
var angle_orbite: float = 0.0
# Fonction appelée à chaque cible touchée (le joueur s'en sert pour compter
# l'utilisation de son arme). Un « Callable » est une fonction rangée dans une variable.
var quand_cible_touchee: Callable
# Le « lancer » de l'arme du joueur, PARTAGÉ par tous les projectiles d'un même coup (vide pour
# les autres tirs). Sa clé « cibles » range { cible -> le projectile qui l'a touchée en premier } :
# seul ce premier projectile pose ses effets sur elle (voir Coup.effets_deja_poses).
var lancer: Dictionary = {}
# Tir venu du ciel (Boule de feu niv. 3, étape 287) : il traverse murs et piliers
# (« traverse_les_murs »), et explose en arrivant au bout de « portee_imposee » m (le point
# visé) au lieu de disparaître (« explose_en_fin_de_course »). -1 = la portée de l'attaque.
var traverse_les_murs: bool = false
var portee_imposee: float = -1.0
var explose_en_fin_de_course: bool = false
# Taille (m) de l'effet d'impact (-1 = sa taille normale ; ex. les petits tirs de la Rouquine).
var taille_impact: float = -1.0

var distance_parcourue: float = 0.0
# Vrai dès qu'il a touché quelque chose (il ne touche qu'une fois, même s'il
# rencontre deux corps au même instant).
var a_touche: bool = false
# Les cibles déjà traversées (projectile perforant).
var deja_touches: Array[Node3D] = []
# Vrai quand sa traînée a été allumée (une seule fois).
var trainee_allumee: bool = false

# get_node_or_null : le nœud « Forme » s'il existe (sinon null, sans erreur).
@onready var forme: Node3D = get_node_or_null("Forme") as Node3D
# Sa traînée de particules (nœud « Trainee » de sa scène), s'il en a une.
@onready var trainee: CPUParticles3D = get_node_or_null("Trainee") as CPUParticles3D


func _ready() -> void:
	add_to_group(GROUPE)
	collision_mask |= COUCHE_DES_MAINS
	body_entered.connect(_quand_un_corps_entre)
	# Le projectile « regarde » dans sa direction (un kunai vole pointe en avant).
	if direction.length() > 0.01:
		look_at(global_position + direction, Vector3.UP)
	CoupsElementaires.habiller(self)


func _physics_process(delta: float) -> void:
	_allumer_la_trainee()
	_faire_tourner_la_forme(delta)
	# En orbite : il tourne autour du projectile central (tant qu'il vole encore).
	if is_instance_valid(centre_orbite) and not centre_orbite.a_touche:
		angle_orbite += deg_to_rad(attaque.vitesse_orbite) * delta
		var autour := Vector3(cos(angle_orbite), 0.0, sin(angle_orbite)) * attaque.rayon_orbite
		global_position = centre_orbite.global_position + autour
		direction = centre_orbite.direction
		distance_parcourue = centre_orbite.distance_parcourue
		return
	var pas := attaque.vitesse_projectile * delta
	global_position += direction * pas
	# Au-dessus d'un tapis roulant (Horlogerie, étape 461), il est emporté un peu de côté.
	global_position += SolMouvant.vitesse_sous(global_position) * delta
	distance_parcourue += pas
	if bute_par_le_milieu and _buter_par_le_milieu(pas):
		return
	if groupe_cibles == Ennemi.GROUPE_CIBLES:
		EsquiveParfaite.quand_un_tir_passe(self)
	# Trop loin : il disparaît (ou explose, s'il visait un point).
	var portee := portee_imposee if portee_imposee >= 0.0 else attaque.portee_projectile
	if distance_parcourue >= portee:
		if explose_en_fin_de_course and not a_touche:
			_exploser_au_bout()
		_disparaitre()


# Au bout de sa course (le point visé) : il explose là, comme sur une cible.
func _exploser_au_bout() -> void:
	a_touche = true
	if attaque.rayon_explosion > 0.0:
		_exploser()
	_apres_impact(null)


# La traînée ne s'allume qu'au premier pas du projectile : celui qui tire le place APRÈS l'avoir
# ajouté à la salle, et ses premières particules naîtraient sinon là où il a été créé.
func _allumer_la_trainee() -> void:
	if trainee_allumee or a_touche:
		return
	trainee_allumee = true
	if trainee != null:
		trainee.emitting = true


func _faire_tourner_la_forme(delta: float) -> void:
	if forme != null and rotation_forme != 0.0:
		forme.rotate_y(deg_to_rad(rotation_forme) * delta)


func _quand_un_corps_entre(corps: Node3D) -> void:
	if a_touche or corps == source or corps in deja_touches:
		return
	if _est_une_cible(corps):
		if attaque.perforant:
			# Il traverse : il touche cette cible et continue sa route.
			deja_touches.append(corps)
			_toucher(corps, direction)
			return
		a_touche = true
		if attaque.rayon_explosion > 0.0:
			_exploser()
		else:
			_toucher(corps, direction)
		_apres_impact(corps)
		_disparaitre()
	elif Projectile.est_un_obstacle(corps) and not traverse_les_murs and not bute_par_le_milieu:
		_s_ecraser(corps)


# Un mur, un pilier : le projectile s'y écrase (et explose s'il le peut).
func _s_ecraser(corps: Node3D) -> void:
	a_touche = true
	# Un projectile du joueur ébrèche un mur de glace de la Valseuse (étape 253), ou frappe
	# le Rempart d'un Porte-dalle (étape 297 : chargé ou spécial, il le casse).
	if groupe_cibles == &"ennemis":
		MurGlace.ebrecher(corps, attaque)
		RempartDalle.ebrecher(corps, attaque, partie)
		MurPierre.ebrecher(corps, attaque, partie)  # Étape 412 : mur du Marché noir retourné.
		CercleDeGlace.bloquer(corps)  # Étape 636 : rien ne casse le cercle de la Valseuse.
	if attaque.rayon_explosion > 0.0:
		_exploser()
	_apres_impact(null)
	_disparaitre()


# Y a-t-il un mur sur le chemin que son milieu vient de faire ? (Un rayon, qui ne garde que les
# obstacles : le sol et les ennemis ne l'arrêtent pas.)
func _buter_par_le_milieu(pas: float) -> bool:
	if a_touche or traverse_les_murs:
		return a_touche
	var requete := PhysicsRayQueryParameters3D.create(
		global_position - direction * pas, global_position + direction * 0.2, collision_mask)
	var exclus: Array[RID] = []
	for i in 8:
		requete.exclude = exclus
		var choc := get_world_3d().direct_space_state.intersect_ray(requete)
		if choc.is_empty():
			return false
		if Projectile.est_un_obstacle(choc["collider"] as Node3D):
			_s_ecraser(choc["collider"] as Node3D)
			return true
		exclus.append(choc["rid"])
	return false


# Vrai pour un mur, un pilier, un rocher... sur lequel un projectile s'arrête. Le SOL ne compte
# pas : un gros projectile (Shuriken géant agrandi par la Surcharge) le frôlait dès son lancer et
# disparaissait aussitôt, sans rien toucher (corrigé à l'étape 247).
static func est_un_obstacle(corps: Node3D) -> bool:
	return corps is StaticBody3D and corps.name != NOM_SOL


# Crée les projectiles en orbite autour de celui-ci (appelé par le lanceur, une fois
# le projectile placé dans la salle). Ils ont la même attaque et le même lanceur.
func creer_satellites() -> void:
	var nombre := attaque.projectiles_en_orbite
	for i in nombre:
		var satellite := attaque.scene_projectile.instantiate() as Projectile
		_copier_reglages(satellite, attaque)
		satellite.direction = direction
		satellite.centre_orbite = self
		satellite.portee_imposee = portee_imposee
		satellite.explose_en_fin_de_course = explose_en_fin_de_course
		satellite.angle_orbite = TAU * i / float(nombre)
		get_parent().add_child(satellite)
		var autour := Vector3(cos(satellite.angle_orbite), 0.0, sin(satellite.angle_orbite))
		satellite.global_position = global_position + autour * attaque.rayon_orbite
		satellite.reset_physics_interpolation()


# Après l'impact : une zone au sol (ex. le feu), et les éclats (le projectile se divise).
# Ajoutés « en différé » (call_deferred) : on est au milieu d'un calcul de collisions.
func _apres_impact(cible: Node3D) -> void:
	var salle := get_parent()
	# L'effet de l'impact (ex. l'éclaboussure du Torrent). Pour une explosion, il est déjà
	# montré par _afficher_explosion(), à la taille de l'explosion.
	if attaque.rayon_explosion <= 0.0:
		EffetPonctuel.creer(scene_impact, salle, global_position, taille_impact)
	if attaque.scene_zone_impact != null:
		var zone := attaque.scene_zone_impact.instantiate() as ZoneElement
		zone.element = attaque.elements[0] if not attaque.elements.is_empty() else null
		zone.source = source
		zone.position = salle.to_local(Vector3(global_position.x, 0.02, global_position.z))
		salle.add_child.call_deferred(zone)
	var eclats := attaque.attaque_eclats
	if attaque.eclats_a_l_impact <= 0 or eclats == null or eclats.scene_projectile == null:
		return
	var nombre := attaque.eclats_a_l_impact
	# Les éclats partent à plat (un tir venu du ciel descend : eux ne s'enfoncent pas dans le sol).
	var a_plat := Vector3(direction.x, 0.0, direction.z)
	a_plat = a_plat.normalized() if a_plat.length() > 0.01 else Vector3.FORWARD
	for i in nombre:
		var angle := 0.0
		if nombre > 1:
			angle = lerpf(-attaque.ecart_eclats / 2.0, attaque.ecart_eclats / 2.0, i / float(nombre - 1))
		var eclat := eclats.scene_projectile.instantiate() as Projectile
		_copier_reglages(eclat, eclats)
		eclat.direction = a_plat.rotated(Vector3.UP, deg_to_rad(angle))
		# Il ne retouche pas tout de suite la cible qu'on vient de frapper.
		if cible != null:
			eclat.deja_touches.append(cible)
		eclat.position = salle.to_local(global_position + eclat.direction * 0.4)
		salle.add_child.call_deferred(eclat)


# Donne à un nouveau projectile (satellite, éclat) les réglages de celui-ci, avec son attaque.
func _copier_reglages(nouveau: Projectile, son_attaque: Attaque) -> void:
	nouveau.attaque = son_attaque
	nouveau.source = source
	nouveau.groupe_cibles = groupe_cibles
	nouveau.partie = partie
	nouveau.numero = numero
	nouveau.par_sort = par_sort
	nouveau.multiplicateur_degats = multiplicateur_degats
	nouveau.quand_cible_touchee = quand_cible_touchee
	nouveau.lancer = lancer
	nouveau.traverse_les_murs = traverse_les_murs


# Le projectile est soufflé (ex. par la Bourrasque) : il disparaît sans rien toucher
# (et sans exploser).
func dissiper(couleur: Color) -> void:
	a_touche = true
	ChiffreDegats.afficher_texte(self, "Dissipé", couleur)
	_disparaitre()


# Le projectile s'en va. Sa traînée (des particules laissées derrière lui) reste un instant :
# on la confie à la salle, elle arrête d'en lancer, et disparaît quand les dernières sont
# éteintes. (Une traînée est en coordonnées du monde : les particules restent où elles sont.)
func _disparaitre() -> void:
	trainee_allumee = true
	if is_instance_valid(trainee) and trainee.get_parent() == self and get_parent() != null:
		trainee.reparent(get_parent())
		trainee.emitting = false
		get_tree().create_timer(trainee.lifetime).timeout.connect(trainee.queue_free)
	# La bourrasque de l'Onde tranchante se défait là où elle est (étape 539).
	if is_instance_valid(forme) and forme is BourrasqueOnde:
		(forme as BourrasqueOnde).finir()
	queue_free()


# Une cible qu'on peut toucher maintenant ? (Un joueur en roulade ne l'est pas.)
func _est_une_cible(corps: Node3D) -> bool:
	# (Un tir d'ennemi touche aussi les alliés du joueur : Buddy.)
	var allie_vise := groupe_cibles == Ennemi.GROUPE_CIBLES and corps.is_in_group(Ennemi.GROUPE_ALLIES)
	if not corps.is_in_group(groupe_cibles) and not allie_vise:
		return false
	if corps.has_method("peut_etre_touche") and not corps.call("peut_etre_touche"):
		if groupe_cibles == Ennemi.GROUPE_CIBLES:
			EsquiveParfaite.frole(corps)
		return false
	return true


# Envoie un coup à une cible, et prévient celui qui a tiré.
func _toucher(cible: Node3D, sens: Vector3) -> void:
	if cible.has_method("recevoir_coup"):
		var coup := _creer_coup(sens)
		_noter_la_cible_du_lancer(cible, coup)
		cible.call("recevoir_coup", coup)
		# Vol de vie (ex. les orbes de sang du vampire) : le tireur se soigne.
		if attaque.vol_de_vie > 0.0 and is_instance_valid(source) and source.has_method("voler_vie"):
			source.call("voler_vie", coup.degats * attaque.vol_de_vie)
	if quand_cible_touchee.is_valid():
		quand_cible_touchee.call(cible)


# Plusieurs projectiles d'un même lancer de l'arme (Trois kunai, Grues de papier, marques de la
# Danse des ombres...) : seul le PREMIER qui touche une cible lui pose ses effets (statuts, cumuls,
# objets) ; ceux qui la touchent après ne font que leurs dégâts. Le même projectile qui la touche
# encore (la Toupie céleste, au retour) pose de nouveau ses effets. (Étape 247.)
# get_or_add() : la valeur de la clé, créée (ici un dictionnaire vide) si elle n'existe pas.
func _noter_la_cible_du_lancer(cible: Node3D, coup: Coup) -> void:
	if lancer.is_empty():
		return
	var cibles: Dictionary = lancer.get_or_add("cibles", {})
	var premier: Variant = cibles.get(cible)
	if premier == null:
		cibles[cible] = get_instance_id()
	elif premier != get_instance_id():
		coup.effets_deja_poses = true


# Touche toutes les cibles dans le rayon d'explosion.
func _exploser() -> void:
	for noeud in _cibles_possibles():
		var cible := noeud as Node3D
		if cible == null or not cible.has_method("recevoir_coup"):
			continue
		if cible.has_method("peut_etre_touche") and not cible.call("peut_etre_touche"):
			continue
		var vers_cible := cible.global_position - global_position
		vers_cible.y = 0.0
		if vers_cible.length() <= attaque.rayon_explosion + Attaque.rayon_de(cible):
			_toucher(cible, vers_cible)
	_afficher_explosion()


# Les nœuds qu'il peut toucher : ceux du groupe visé ; un tir d'ennemi (qui vise le joueur)
# touche aussi les alliés du joueur (Buddy).
func _cibles_possibles() -> Array[Node]:
	var cibles := get_tree().get_nodes_in_group(groupe_cibles)
	if groupe_cibles == Ennemi.GROUPE_CIBLES:
		cibles.append_array(get_tree().get_nodes_in_group(Ennemi.GROUPE_ALLIES))
		cibles.append_array(get_tree().get_nodes_in_group(EsquiveParfaite.GROUPE))
	return cibles


# Fabrique le coup. Si c'est le joueur qui a tiré, ses objets peuvent le modifier.
func _creer_coup(sens: Vector3) -> Coup:
	# Le tireur a peut-être été vaincu entre-temps.
	var tireur: Node3D = source if is_instance_valid(source) else null
	var coup := attaque.creer_coup(tireur, sens)
	coup.par_projectile = true
	coup.par_sort = par_sort
	coup.degats *= multiplicateur_degats
	if tireur is Joueur:
		(tireur as Joueur).preparer_coup(coup, partie, numero)
	return coup


# L'effet de l'impact à la taille de l'explosion (ex. la boule de feu : flammes, braises,
# onde au sol jusqu'au bord de la zone touchée). Sans effet : un disque de la couleur de
# l'attaque, qui grandit puis s'efface.
func _afficher_explosion() -> void:
	Ressenti.quand_explosion()
	if scene_impact != null:
		EffetPonctuel.creer(scene_impact, get_parent(), global_position, attaque.rayon_explosion)
		return
	var disque := MeshInstance3D.new()
	var forme_disque := CylinderMesh.new()
	forme_disque.top_radius = attaque.rayon_explosion
	forme_disque.bottom_radius = attaque.rayon_explosion
	forme_disque.height = 0.05
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = Color(attaque.couleur_affichee(), 0.6)
	forme_disque.material = materiau
	disque.mesh = forme_disque
	disque.top_level = true
	disque.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	get_parent().add_child(disque)
	disque.global_position = Vector3(global_position.x, 0.06, global_position.z)
	disque.scale = Vector3(0.3, 1.0, 0.3)
	var animation := disque.create_tween().set_parallel(true)
	animation.tween_property(disque, "scale", Vector3.ONE, 0.2)
	animation.tween_property(materiau, "albedo_color:a", 0.0, 0.4)
	animation.chain().tween_callback(disque.queue_free)
