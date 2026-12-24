# mur_pierre.gd
# Le MUR DE PIERRE du Marché noir (étape 407, demande du 19/12/2026) : quand le héros lance un
# sort qui part en projectile, le Marché noir fait sortir du sol un mur de 3 m entre eux deux.
# - C'est un StaticBody3D : il bloque le héros et ses alliés, et ARRÊTE tous les projectiles
#   (Projectile.est_un_obstacle).
# - Le Marché noir peut le FRAPPER (MarcheNoirBoss) : le mur éclate en plusieurs pierres lancées
#   vers le héros (eclater), et disparaît.
# - Le héros peut le briser en COUPS_POUR_BRISER coups de son arme (CombatJoueur appelle
#   frapper(), car il est dans le groupe FrappeAuSol.GROUPE_FRAPPABLES).
# - Le RETOURNER contre le Marché noir (étape 412) : une attaque CHARGÉE ou la SPÉCIALE du héros
#   (de près, ou un projectile de ces coups : Projectile appelle ebrecher) le fait éclater, et les
#   pierres partent vers LUI (retourner). Ce sont les pierres du héros : ses bonus comptent.
# - Il s'enfonce dans le sol tout seul après « duree » secondes, ou si le Marché noir est vaincu
#   (groupe de ses effets).
# Tout est fabriqué par le code (aucun fichier à importer).
class_name MurPierre
extends StaticBody3D

## Le groupe des murs de pierre (le Marché noir y cherche celui qu'il va frapper).
const GROUPE: StringName = &"murs_pierre"
const LARGEUR: float = 3.0
const HAUTEUR: float = 2.2
const EPAISSEUR: float = 0.55
const COULEUR := Color(0.56, 0.52, 0.47)
const COUPS_POUR_BRISER: int = 4
# Il sort du sol en ce temps (s) ; il s'y enfonce en ce temps à la fin.
const DUREE_SORTIE: float = 0.12
const DUREE_ENFONCEMENT: float = 0.5
## Les pierres renvoyées vers le Marché noir.
const NOMBRE_PIERRES_RETOUR: int = 5
const PORTEE_RETOUR: float = 18.0
const COULEUR_RETOUR := Color(1.0, 0.85, 0.5)
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

# La forme et le matériau, partagés par tous les murs.
static var _forme: BoxMesh = null
static var _materiau: StandardMaterial3D = null

## Temps (s) pendant lequel il reste debout.
var duree: float = 8.0
## Le Marché noir qui l'a fait sortir.
var source: Ennemi = null
## L'attaque et la scène des pierres renvoyées vers lui (données par le Marché noir).
var attaque_retour: Attaque = null
var scene_pierre_retour: PackedScene = null

var temps: float = 0.0
var coups_restants: int = COUPS_POUR_BRISER
var tombe: bool = false
var collision: CollisionShape3D = null
var visuel := Node3D.new()


# Pose un mur dans « parent » (la salle), au sol en « lieu », face à « face » (le côté d'où vient
# le danger : le mur s'étend en travers de cette direction).
static func creer(parent: Node, lieu: Vector3, face: Vector3, lanceur: Ennemi) -> MurPierre:
	if parent == null or not parent.is_inside_tree():
		return null
	var mur := MurPierre.new()
	mur.source = lanceur
	mur.top_level = true
	mur.position = Vector3(lieu.x, 0.0, lieu.z)
	var a_plat := Vector3(face.x, 0.0, face.z)
	if a_plat.length() > 0.01:
		# Son épaisseur (axe Z local) suit le sens du danger : sa longueur lui barre la route.
		mur.rotation.y = atan2(a_plat.x, a_plat.z)
	parent.add_child(mur)
	return mur


func _ready() -> void:
	add_to_group(GROUPE)
	add_to_group(FrappeAuSol.GROUPE_FRAPPABLES)
	if source != null:
		add_to_group(Ennemi.GROUPE_EFFETS)
	var forme_physique := BoxShape3D.new()
	forme_physique.size = Vector3(LARGEUR, HAUTEUR, EPAISSEUR)
	collision = CollisionShape3D.new()
	collision.shape = forme_physique
	collision.position.y = HAUTEUR / 2.0
	add_child(collision)
	add_child(visuel)
	_creer_le_visuel()
	visuel.scale = Vector3(1.0, 0.05, 1.0)
	create_tween().tween_property(visuel, "scale", Vector3.ONE, DUREE_SORTIE) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 0.4,
		1.4, COULEUR)


func _physics_process(delta: float) -> void:
	temps += delta
	if not tombe and temps >= duree:
		_s_enfoncer()


# Un coup de l'arme du héros (CombatJoueur) : un coup de moins avant qu'il ne se brise. Une
# attaque chargée ou la spéciale le retourne contre le Marché noir.
func frapper(attaque_recue: Attaque, partie: int = -1) -> void:
	if tombe:
		return
	if _peut_retourner(partie, attaque_recue):
		retourner()
		return
	coups_restants -= 1
	if coups_restants <= 0:
		briser()
		return
	ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR.lightened(0.3))
	var secoue := create_tween()
	secoue.tween_property(visuel, "position:x", 0.07, 0.04)
	secoue.tween_property(visuel, "position:x", -0.07, 0.06)
	secoue.tween_property(visuel, "position:x", 0.0, 0.04)


# Un projectile du héros s'écrase sur ce corps : si c'est un mur de pierre, et que le tir vient
# d'une attaque chargée ou de la spéciale, le mur se retourne contre le Marché noir.
static func ebrecher(corps: Node3D, attaque_recue: Attaque, partie: int) -> void:
	var mur := corps as MurPierre
	if mur != null and not mur.tombe and mur._peut_retourner(partie, attaque_recue):
		mur.retourner()


func _peut_retourner(partie: int, attaque_recue: Attaque) -> bool:
	if not Coup.partie_forte(partie, attaque_recue):
		return false
	return attaque_retour != null and scene_pierre_retour != null and is_instance_valid(source) \
		and source.etat != Ennemi.Etat.MORT


# Retour à l'envoyeur : le mur éclate et ses pierres filent vers le Marché noir (chacune vise
# droit sur lui). Elles appartiennent au héros (ses bonus de dégâts comptent) ; si le Marché noir
# est en l'air, elles passent sous lui.
func retourner() -> void:
	var lieu := get_parent()
	if lieu == null or not is_instance_valid(source):
		briser()
		return
	var heros := get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Node3D
	var but := source.global_position + Vector3.UP * 1.0
	var centre := global_position + Vector3.UP * 1.0
	var cote := global_transform.basis.x
	for i in NOMBRE_PIERRES_RETOUR:
		var part := -1.0 + 2.0 * i / maxf(NOMBRE_PIERRES_RETOUR - 1, 1)
		var depart := centre + cote * part * LARGEUR * 0.45
		var vers := but - depart
		vers.y = 0.0
		var pierre := scene_pierre_retour.instantiate() as Projectile
		pierre.attaque = attaque_retour
		pierre.source = heros
		pierre.groupe_cibles = &"ennemis"
		pierre.direction = vers.normalized() if vers.length() > 0.01 else global_transform.basis.z
		pierre.traverse_les_murs = true
		pierre.portee_imposee = PORTEE_RETOUR
		lieu.add_child(pierre)
		pierre.global_position = depart
		pierre.reset_physics_interpolation()
	ChiffreDegats.afficher_texte(self, "Retour à l'envoyeur !", COULEUR_RETOUR, 40)
	Ressenti.secouer(0.4)
	briser(false)


# Le Marché noir le frappe : il éclate en « nombre » pierres lancées vers « cible » (en éventail).
func eclater(attaque: Attaque, scene_pierre: PackedScene, nombre: int, cible: Node3D) -> void:
	if tombe:
		return
	var lieu := get_parent()
	if scene_pierre != null and attaque != null and lieu != null:
		var centre := global_position + Vector3.UP * 1.0
		var vers := Vector3.FORWARD
		if is_instance_valid(cible):
			vers = cible.global_position - global_position
		vers.y = 0.0
		vers = vers.normalized() if vers.length() > 0.01 else global_transform.basis.z
		var cote := vers.cross(Vector3.UP).normalized()
		for i in nombre:
			# De -1 à 1 : les pierres partent de tout le long du mur, un peu écartées.
			var part := 0.0 if nombre <= 1 else -1.0 + 2.0 * i / (nombre - 1)
			var pierre := scene_pierre.instantiate() as Projectile
			pierre.attaque = attaque
			pierre.source = source if is_instance_valid(source) else null
			pierre.groupe_cibles = Ennemi.GROUPE_CIBLES
			pierre.direction = vers.rotated(Vector3.UP, -part * 0.35).normalized()
			# Les pierres partent du mur, qu'elles traversent (il se brise au même moment).
			pierre.traverse_les_murs = true
			pierre.portee_imposee = 16.0
			lieu.add_child(pierre)
			pierre.global_position = centre + cote * part * LARGEUR * 0.45 + vers * 0.5
			pierre.reset_physics_interpolation()
	briser()


# Il se brise : de la poussière, et il disparaît (« avec_texte » : « Brisé ! » au-dessus de lui).
func briser(avec_texte: bool = true) -> void:
	if tombe:
		return
	tombe = true
	_retirer()
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 1.0,
		2.0, COULEUR)
	if avec_texte:
		ChiffreDegats.afficher_texte(self, "Brisé !", COULEUR.lightened(0.3))
	Ressenti.quand_explosion()
	queue_free()


# Fin de sa durée (ou Marché noir vaincu) : il ne bloque plus rien et s'enfonce dans le sol.
func _s_enfoncer() -> void:
	tombe = true
	_retirer()
	var animation := create_tween()
	animation.tween_property(visuel, "position:y", -HAUTEUR, DUREE_ENFONCEMENT) \
		.set_ease(Tween.EASE_IN)
	animation.tween_callback(queue_free)


func _retirer() -> void:
	remove_from_group(GROUPE)
	remove_from_group(FrappeAuSol.GROUPE_FRAPPABLES)
	if collision != null:
		collision.set_deferred("disabled", true)


# Ce qu'on voit : un bloc de pierre grise en style toon, avec 3 pierres plus claires dessus.
func _creer_le_visuel() -> void:
	if _forme == null:
		_forme = BoxMesh.new()
		_forme.size = Vector3(LARGEUR, HAUTEUR, EPAISSEUR)
		_materiau = StandardMaterial3D.new()
		_materiau.albedo_color = COULEUR
		StyleToon.habiller(_materiau)
		GardeMateriaux.garder(_materiau)
	var bloc := MeshInstance3D.new()
	bloc.mesh = _forme
	bloc.material_override = _materiau
	bloc.position.y = HAUTEUR / 2.0
	visuel.add_child(bloc)
	for i in 3:
		var bosse := MeshInstance3D.new()
		bosse.mesh = _forme
		bosse.material_override = _materiau
		bosse.scale = Vector3(0.22, 0.16, 1.15)
		bosse.position = Vector3((i - 1) * 0.95, HAUTEUR * (0.35 + 0.22 * (i % 2)), 0.0)
		bosse.rotation.z = 0.3 * (i - 1)
		visuel.add_child(bosse)
