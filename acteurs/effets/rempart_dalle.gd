# rempart_dalle.gd
# Le REMPART du Porte-dalle (Ruines, étape 297) : il plante sa dalle dans le sol devant lui et
# elle devient un MUR pendant « duree_mur » secondes (8 s). Les archers de la salle viennent se
# cacher derrière (PorteDalle._appeler_les_archers), et lui aussi.
# - Le mur bloque le héros, ses alliés et TOUS les projectiles (c'est un StaticBody3D).
# - Une attaque CHARGÉE ou SPÉCIALE du joueur le CASSE ; un coup de VENT le RENVERSE (il tombe à
#   plat). Dans les deux cas la dalle est perdue : le Porte-dalle en reprend une 10 s plus tard.
# - Sinon, à la fin, le Porte-dalle la reprend en main.
# C'est une FrappeAuSol sans annonce ni attaque (elle ne frappe personne) ; ce qu'on voit, c'est
# la dalle du modèle (porte_dalle_dalle.glb, faite dans l'atelier 3D), plantée debout.
# Coop : chaque téléphone a sa copie (même classe, tournée d'après « angle ») ; une copie cassée
# ou renversée prévient le Porte-dalle le plus proche (son miroir), qui le dit au serveur.
class_name RempartDalle
extends FrappeAuSol

## Le groupe des remparts (le Porte-dalle et ses archers les cherchent).
const GROUPE: StringName = &"remparts"
const ELEMENT_VENT: Element = preload("res://donnees/elements/vent.tres")
const MODELE_DALLE: String = "res://modeles/creatures/porte_dalle_dalle.glb"
# La taille du mur (celle de la dalle du modèle).
const LARGEUR: float = 1.4
const HAUTEUR: float = 1.8
const EPAISSEUR: float = 0.36
const COULEUR_PIERRE := Color(0.72, 0.68, 0.6)
# Il ne devient pas solide si un héros (ou un allié) est à moins de cette marge du mur : il ne
# doit jamais l'enfermer dans la pierre (le Porte-dalle reprend alors sa dalle).
const MARGE_CORPS_MUR: float = 0.4
# Renversé : il tombe pendant ce temps (s), reste à plat, puis s'enfonce dans le sol.
const DUREE_CHUTE: float = 0.45
const DUREE_A_PLAT: float = 1.2
# À la fin, il disparaît pendant ce temps (s) : le Porte-dalle le reprend en main.
const DUREE_RETRAIT: float = 0.2
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

# Le modèle de la dalle et ses matériaux en style toon : partagés par tous les remparts.
static var _scene_dalle: PackedScene = null
static var _materiaux: Dictionary = {}

## Temps (s) pendant lequel le mur reste debout.
var duree_mur: float = 8.0
## Tourné de cet angle (radians, autour de l'axe vertical) : envoyé aux téléphones.
var angle: float = 0.0
## Le Porte-dalle qui l'a planté (null sur une copie de téléphone).
var porteur: PorteDalle = null

## Vrai dès qu'il est cassé, renversé ou repris : il ne réagit plus à rien.
var tombe: bool = false
var corps_mur: StaticBody3D = null
# « pivot » : pour la chute (il tourne autour de sa base) ; « visuel » : la dalle elle-même.
var pivot := Node3D.new()
var visuel := Node3D.new()


func _init() -> void:
	scene_impact = SCENE_POUSSIERE
	secousse = false
	delai = 0.05


func _ready() -> void:
	rotation.y = angle
	duree_effacement = duree_mur
	add_to_group(GROUPE)
	super()
	# Pas de disque au sol : la dalle est déjà plantée.
	disque.visible = false
	remplissage.visible = false
	add_child(pivot)
	pivot.add_child(visuel)
	_creer_le_visuel()


func _teinte_impact() -> Color:
	return COULEUR_PIERRE


func reglages_coop() -> Dictionary:
	return {"duree": duree_mur, "angle": angle}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	duree_mur = float(reglages.get("duree", duree_mur))
	angle = float(reglages.get("angle", angle))


# La dalle devient un mur solide... sauf si quelqu'un se tient là : le Porte-dalle la reprend.
func _frapper() -> void:
	super()
	if _quelqu_un_dedans():
		_rendre_au_porteur()
		return
	corps_mur = StaticBody3D.new()
	corps_mur.name = "RempartDalle"
	var forme := BoxShape3D.new()
	forme.size = Vector3(LARGEUR, HAUTEUR, EPAISSEUR)
	var collision := CollisionShape3D.new()
	collision.shape = forme
	collision.position.y = HAUTEUR / 2.0
	corps_mur.add_child(collision)
	add_child(corps_mur)
	add_to_group(GROUPE_FRAPPABLES)


# Debout jusqu'à la fin ; juste avant, le Porte-dalle la reprend en main.
func _pendant_l_effacement(fin: float) -> void:
	if tombe:
		return
	var reste := duree_effacement * (1.0 - fin)
	if reste <= DUREE_RETRAIT:
		_rendre_au_porteur()


# Un coup de l'arme du joueur (CombatJoueur) ou d'un de ses projectiles (ebrecher) :
# le VENT le renverse, une attaque CHARGÉE ou SPÉCIALE le casse, le reste ne lui fait rien.
func frapper(attaque_recue: Attaque, partie: int = -1) -> void:
	if tombe or corps_mur == null:
		return
	if attaque_recue != null and attaque_recue.elements.has(ELEMENT_VENT):
		renverser()
	elif partie == Arme.Partie.CHARGEE or partie == Arme.Partie.SPECIALE:
		casser()
	else:
		ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_PIERRE)
		var secoue := create_tween()
		secoue.tween_property(visuel, "position:x", 0.05, 0.04)
		secoue.tween_property(visuel, "position:x", -0.05, 0.06)
		secoue.tween_property(visuel, "position:x", 0.0, 0.04)


# Un projectile du joueur s'écrase sur ce corps : si c'est un rempart, il le frappe.
static func ebrecher(corps: Node3D, attaque_recue: Attaque, partie: int) -> void:
	var rempart := corps.get_parent() as RempartDalle if corps != null else null
	if rempart != null:
		rempart.frapper(attaque_recue, partie)


# La Bourrasque (et tout sort de vent qui souffle une zone) renverse les remparts de la zone.
static func souffler(joueur: Node3D, attaque: Attaque, direction: Vector3) -> void:
	if not attaque.elements.has(ELEMENT_VENT):
		return
	for noeud in attaque.trouver_cibles(joueur, direction, GROUPE):
		var rempart := noeud as RempartDalle
		if rempart != null:
			rempart.frapper(attaque, -1)


# Le point (sur la carte de navigation) caché derrière le mur, vu depuis « danger » (le héros),
# à « distance » m du mur, décalé de « decalage » m sur le côté.
func point_derriere(danger: Vector3, distance: float, decalage: float = 0.0) -> Vector3:
	var dos := global_position - danger
	dos.y = 0.0
	if dos.length() < 0.01:
		dos = global_transform.basis.z
	dos = dos.normalized()
	var cote := dos.cross(Vector3.UP)
	var point := global_position + dos * distance + cote * decalage
	var carte := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		point = NavigationServer3D.map_get_closest_point(carte, point)
	return point


# Cassé (attaque chargée ou spéciale) : des éclats de pierre, et il disparaît.
# « prevenir » faux : le Porte-dalle le sait déjà (c'est lui qui le casse).
func casser(prevenir: bool = true) -> void:
	if tombe:
		return
	tombe = true
	_retirer_le_corps()
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 0.9,
		1.6, COULEUR_PIERRE)
	ChiffreDegats.afficher_texte(self, "Brisé !", COULEUR_PIERRE)
	Ressenti.quand_explosion()
	if prevenir:
		_prevenir_le_porteur()
	queue_free()


# Renversé (le vent, ou la mort du Porte-dalle) : il tombe à plat, loin du héros le plus proche,
# reste un instant au sol, puis s'enfonce et disparaît.
func renverser(prevenir: bool = true) -> void:
	if tombe:
		return
	tombe = true
	_retirer_le_corps()
	# Sa chute finit toute seule (la fin du compte à rebours ne doit pas l'effacer avant).
	set_physics_process(false)
	# Il ne fait plus partie des effets de son Porte-dalle : il finit de tomber même s'il meurt.
	source = null
	remove_from_group(Ennemi.GROUPE_EFFETS)
	if prevenir:
		ChiffreDegats.afficher_texte(self, "Renversé !", COULEUR_PIERRE)
		_prevenir_le_porteur()
	# Il tombe du côté opposé au héros (vers l'arrière si le héros est devant).
	var sens := 1.0
	var heros := _heros_le_plus_proche()
	if heros != null and to_local(heros.global_position).z > 0.0:
		sens = -1.0
	var chute := create_tween()
	chute.tween_property(pivot, "rotation:x", sens * PI / 2.0, DUREE_CHUTE) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	chute.tween_callback(_poussiere_de_chute)
	chute.tween_interval(DUREE_A_PLAT)
	chute.tween_property(pivot, "position:y", -EPAISSEUR, 0.4)
	chute.tween_callback(queue_free)


# Juste disparaître (le Porte-dalle l'a repris, ou le serveur dit qu'il l'a repris).
func retirer() -> void:
	tombe = true
	_retirer_le_corps()
	queue_free()


func _rendre_au_porteur() -> void:
	if is_instance_valid(porteur):
		porteur.rempart_fini(self)
	retirer()


# Le Porte-dalle perd sa dalle : le sien (seul ou sur le serveur), ou le plus proche (sur un
# téléphone, c'est un miroir : il le dit au serveur).
func _prevenir_le_porteur() -> void:
	var qui := porteur if is_instance_valid(porteur) else PorteDalle.le_plus_proche(self, 4.0)
	if qui != null:
		qui.perdre_sa_dalle_au_mur()


func _poussiere_de_chute() -> void:
	# Le milieu de la dalle couchée : devant ou derrière son pied, selon le côté de la chute.
	var cote := 1.0 if pivot.rotation.x > 0.0 else -1.0
	var a_plat := global_transform.basis.z * (HAUTEUR / 2.0) * cote
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + a_plat, 1.4,
		COULEUR_PIERRE)
	Ressenti.quand_explosion()


func _retirer_le_corps() -> void:
	remove_from_group(GROUPE_FRAPPABLES)
	if corps_mur != null:
		corps_mur.queue_free()
		corps_mur = null


func _heros_le_plus_proche() -> Node3D:
	var meilleur: Node3D = null
	for noeud in get_tree().get_nodes_in_group(Ennemi.GROUPE_CIBLES):
		var heros := noeud as Node3D
		if heros == null:
			continue
		if meilleur == null or global_position.distance_to(heros.global_position) \
				< global_position.distance_to(meilleur.global_position):
			meilleur = heros
	return meilleur


# Quelqu'un (le héros, un coéquipier, un allié) se tient-il là où le mur va se dresser ?
func _quelqu_un_dedans() -> bool:
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps := noeud as Node3D
			if corps == null:
				continue
			# Le point vu « dans le repère du mur » : x le long du mur, z dans son épaisseur.
			var local := global_transform.affine_inverse() * corps.global_position
			var dedans_x := absf(local.x) <= LARGEUR / 2.0 + MARGE_CORPS_MUR
			if dedans_x and absf(local.z) <= EPAISSEUR / 2.0 + MARGE_CORPS_MUR:
				return true
	return false


# Ce qu'on voit : la dalle du modèle (demi-tour, comme le modèle du Porte-dalle : sa face regarde
# devant), en style toon. Sans le fichier : un simple bloc de pierre.
func _creer_le_visuel() -> void:
	visuel.rotation.y = PI
	visuel.position.y = -0.02
	if _scene_dalle == null and ResourceLoader.exists(MODELE_DALLE):
		_scene_dalle = load(MODELE_DALLE) as PackedScene
	if _scene_dalle == null:
		var bloc := MeshInstance3D.new()
		var forme := BoxMesh.new()
		forme.size = Vector3(LARGEUR, HAUTEUR, EPAISSEUR)
		bloc.mesh = forme
		bloc.position.y = HAUTEUR / 2.0
		bloc.material_override = _materiau_de(null)
		visuel.add_child(bloc)
		return
	var dalle := _scene_dalle.instantiate() as Node3D
	visuel.add_child(dalle)
	for trouve in dalle.find_children("*", "MeshInstance3D", true, false):
		var forme_dalle := trouve as MeshInstance3D
		if forme_dalle.mesh == null:
			continue
		for index in forme_dalle.mesh.get_surface_count():
			var source_materiau := forme_dalle.get_active_material(index) as BaseMaterial3D
			forme_dalle.set_surface_override_material(index, _materiau_de(source_materiau))


# La copie en style toon (avec contour) d'un matériau de la dalle, faite une seule fois.
static func _materiau_de(source_materiau: BaseMaterial3D) -> BaseMaterial3D:
	if not _materiaux.has(source_materiau):
		var copie: BaseMaterial3D = null
		if source_materiau != null:
			copie = source_materiau.duplicate() as BaseMaterial3D
		else:
			copie = StandardMaterial3D.new()
			copie.albedo_color = COULEUR_PIERRE
		StyleToon.habiller(copie)
		GardeMateriaux.garder(copie)
		_materiaux[source_materiau] = copie
	return _materiaux[source_materiau] as BaseMaterial3D
