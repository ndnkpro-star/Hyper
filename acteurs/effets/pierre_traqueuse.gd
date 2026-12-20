# pierre_traqueuse.gd
# La PIERRE TRAQUEUSE du Marché noir (étape 407, demande du 19/12/2026) : une pierre qui vole
# vers sa cible (le héros, ou l'allié qui l'a provoqué) à 80 % de la vitesse maximale du héros.
# - Si elle la touche, la cible est PÉTRIFIÉE (immobilisée) : le statut est posé directement,
#   sans passer par un coup, donc ni la Substitution ni le Bouclier d'Âme sœur ne l'arrêtent (la
#   roulade, elle, la laisse passer à travers). Le Marché noir est prévenu (quand_touche) : il
#   lance aussitôt sa Ruée d'orage sur la cible immobilisée.
# - Personne d'immobilisé après DUREE_CHASSE secondes : pendant DUREE_OBSTACLES secondes, des
#   rochers sortent du sol DEVANT le héros pour le ralentir (la pierre le poursuit toujours).
#   Après cela, la pierre et les rochers disparaissent (quand_finie).
# Elle est dans le groupe des effets du Marché noir : elle disparaît s'il est vaincu.
# Étape 414 (demande du 20/12/2026) : une TRAÎNÉE de poussière et d'éclats de pierre la suit.
# Étape 416 : tant qu'elle vole, un cercle magique violet tourne sous le Marché noir (il la guide :
# c'est une canalisation) et sous sa cible (CercleCanalisation).
class_name PierreTraqueuse
extends Node3D

const STATUT_PETRIFIE: Statut = preload("res://donnees/statuts/petrifie.tres")
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")
const COULEUR := Color(0.6, 0.56, 0.5)
## Hauteur (m) à laquelle elle vole.
const HAUTEUR_VOL: float = 1.0
## Elle touche sa cible à moins de cette distance (m, à plat).
const RAYON_TOUCHE: float = 0.75
## Sa vitesse : cette part de la vitesse maximale du héros.
const PART_VITESSE: float = 0.8
## Vitesse (m/s) contre une cible qui n'est pas un héros.
const VITESSE_SANS_HEROS: float = 5.0
const DUREE_CHASSE: float = 2.0
const DUREE_OBSTACLES: float = 3.0
## Un rocher toutes les INTERVALLE_OBSTACLES secondes, à DISTANCE_OBSTACLE m devant le héros.
const INTERVALLE_OBSTACLES: float = 0.45
const DISTANCE_OBSTACLE: float = 2.6
const RAYON_OBSTACLE: float = 0.45
## Pas de rocher à moins de cette distance (m) du héros ou d'un allié (ni dans un mur).
const MARGE_OBSTACLE: float = 1.1
## La traînée : poussière beige qui gonfle et s'efface, éclats de pierre qui retombent.
const COULEUR_POUSSIERE := Color(0.8, 0.74, 0.62, 0.55)
const COULEUR_ECLATS := Color(0.5, 0.44, 0.38)
const COULEUR_CERCLE := Color(0.7, 0.45, 1.0)
const DUREE_POUSSIERE: float = 0.9
const DUREE_ECLATS: float = 0.7

# Formes et matériaux de la traînée, partagés par toutes les pierres.
static var _forme_poussiere: QuadMesh = null
static var _forme_eclat: BoxMesh = null

## Ce qu'elle poursuit, et le Marché noir qui l'a lancée.
var cible: Node3D = null
var source: Ennemi = null
## Appelée avec la cible quand elle la touche ; et quand elle disparaît sans avoir touché.
var quand_touche: Callable
var quand_finie: Callable

var temps: float = 0.0
var temps_avant_obstacle: float = 0.0
var finie: bool = false
var rochers: Array[RocherMeteore] = []
var visuel := Node3D.new()
var trainees: Array[CPUParticles3D] = []


func _ready() -> void:
	top_level = true
	if source != null:
		add_to_group(Ennemi.GROUPE_EFFETS)
	add_child(visuel)
	var forme := SphereMesh.new()
	forme.radius = 0.42
	forme.height = 0.7
	forme.radial_segments = 6
	forme.rings = 3
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = COULEUR
	materiau.emission_enabled = true
	materiau.emission = Color(0.55, 0.3, 0.85)
	materiau.emission_energy_multiplier = 0.5
	StyleToon.habiller(materiau)
	var pierre := MeshInstance3D.new()
	pierre.mesh = forme
	pierre.material_override = materiau
	visuel.add_child(pierre)
	_creer_la_trainee()
	# Les cercles s'en vont d'eux-mêmes quand la pierre disparaît (elle est leur « lanceur »).
	if is_instance_valid(source):
		CercleCanalisation.poser(source, COULEUR_CERCLE, CercleCanalisation.DIAMETRE_BOSS, self)
	if is_instance_valid(cible):
		CercleCanalisation.poser(cible, COULEUR_CERCLE, CercleCanalisation.DIAMETRE_HEROS, self)


# La traînée : les particules restent là où elles sont nées (local_coords faux), derrière la pierre.
func _creer_la_trainee() -> void:
	if _forme_poussiere == null:
		_forme_poussiere = QuadMesh.new()
		_forme_poussiere.size = Vector2(0.7, 0.7)
		var materiau := MateriauxEffets.materiau_lumineux(
			MateriauxEffets.image_ronde(), Color.WHITE, false, false)
		materiau.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		materiau.vertex_color_use_as_albedo = true
		_forme_poussiere.material = materiau
		GardeMateriaux.garder(materiau)
		_forme_eclat = BoxMesh.new()
		_forme_eclat.size = Vector3(0.11, 0.08, 0.1)
		var materiau_eclat := StandardMaterial3D.new()
		materiau_eclat.albedo_color = COULEUR_ECLATS
		StyleToon.rendre_toon(materiau_eclat)
		_forme_eclat.material = materiau_eclat
		GardeMateriaux.garder(materiau_eclat)
	var poussiere := _nouvelle_trainee(_forme_poussiere, 30, DUREE_POUSSIERE)
	poussiere.emission_sphere_radius = 0.3
	poussiere.direction = Vector3.UP
	poussiere.spread = 180.0
	poussiere.gravity = Vector3(0.0, 0.25, 0.0)
	poussiere.initial_velocity_min = 0.1
	poussiere.initial_velocity_max = 0.5
	poussiere.damping_min = 0.6
	poussiere.damping_max = 1.2
	poussiere.scale_amount_min = 0.5
	poussiere.scale_amount_max = 1.0
	var grossit := Curve.new()
	grossit.add_point(Vector2(0.0, 0.5))
	grossit.add_point(Vector2(1.0, 1.6))
	poussiere.scale_amount_curve = grossit
	var efface := Gradient.new()
	efface.set_color(0, COULEUR_POUSSIERE)
	efface.set_color(1, Color(COULEUR_POUSSIERE, 0.0))
	poussiere.color_ramp = efface
	var eclats := _nouvelle_trainee(_forme_eclat, 16, DUREE_ECLATS)
	eclats.emission_sphere_radius = 0.25
	eclats.direction = Vector3.UP
	eclats.spread = 70.0
	eclats.gravity = Vector3(0.0, -12.0, 0.0)
	eclats.initial_velocity_min = 1.5
	eclats.initial_velocity_max = 3.0
	eclats.angular_velocity_min = -360.0
	eclats.angular_velocity_max = 360.0
	eclats.scale_amount_min = 0.6
	eclats.scale_amount_max = 1.4


func _nouvelle_trainee(forme: Mesh, nombre: int, duree: float) -> CPUParticles3D:
	var trainee := CPUParticles3D.new()
	trainee.mesh = forme
	trainee.amount = nombre
	trainee.lifetime = duree
	trainee.local_coords = false
	trainee.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	trainee.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trainee)
	trainees.append(trainee)
	return trainee


func _physics_process(delta: float) -> void:
	if finie:
		return
	temps += delta
	visuel.rotation += Vector3(3.0, 2.2, 0.0) * delta
	if not is_instance_valid(cible) or (cible is Joueur and (cible as Joueur).est_mort):
		_finir(false)
		return
	# Elle vole droit vers sa cible (elle passe par-dessus les obstacles : c'est de la magie).
	var point := cible.global_position + Vector3.UP * HAUTEUR_VOL
	global_position = global_position.move_toward(point, _vitesse() * delta)
	var ecart := cible.global_position - global_position
	if Vector2(ecart.x, ecart.z).length() <= RAYON_TOUCHE and _peut_toucher():
		_toucher()
		return
	if temps >= DUREE_CHASSE:
		_faire_sortir_des_obstacles(delta)
	if temps >= DUREE_CHASSE + DUREE_OBSTACLES:
		_finir(false)


# 80 % de la vitesse maximale du héros (ses bonus de vitesse comptent, pas ses ralentissements).
func _vitesse() -> float:
	var joueur := cible as Joueur
	if joueur == null:
		return VITESSE_SANS_HEROS
	var statuts_vitesse := maxf(joueur.statuts.produit(&"facteur_vitesse"), 1.0)
	return PART_VITESSE * joueur.vitesse * (1.0 + joueur.bonus_vitesse) * statuts_vitesse


# En roulade (ou protégé par un Sanctuaire d'Âme sœur), la pierre passe à travers.
func _peut_toucher() -> bool:
	if SanctuaireAme.protege(cible):
		return false
	if cible.has_method("peut_etre_touche"):
		return bool(cible.call("peut_etre_touche"))
	return true


# Touchée : la cible est pétrifiée, et le Marché noir est prévenu.
func _toucher() -> void:
	var ses_statuts := cible.get("statuts") as Statuts
	if ses_statuts != null:
		ses_statuts.appliquer(STATUT_PETRIFIE, source if is_instance_valid(source) else null)
	ChiffreDegats.afficher_texte(cible, "Pétrifié !", COULEUR.lightened(0.3))
	_finir(true)


# Des rochers sortent du sol devant le héros (là où il va), un toutes les 0,45 s.
func _faire_sortir_des_obstacles(delta: float) -> void:
	temps_avant_obstacle -= delta
	if temps_avant_obstacle > 0.0:
		return
	temps_avant_obstacle = INTERVALLE_OBSTACLES
	var lieu := get_parent()
	if lieu == null:
		return
	# Devant : là où il court ; immobile, dans le sens où il fuit la pierre.
	var devant := Vector3.ZERO
	if cible is CharacterBody3D:
		devant = (cible as CharacterBody3D).velocity
	devant.y = 0.0
	if devant.length() < 0.5:
		devant = cible.global_position - global_position
		devant.y = 0.0
	if devant.length() < 0.01:
		return
	devant = devant.normalized().rotated(Vector3.UP, randf_range(-0.35, 0.35))
	var point := cible.global_position + devant * DISTANCE_OBSTACLE
	point.y = 0.0
	if not _place_libre(point):
		return
	var reste := DUREE_CHASSE + DUREE_OBSTACLES - temps
	var rocher := RocherMeteore.creer(lieu, point, RAYON_OBSTACLE, maxf(reste, 0.2), source)
	if rocher != null:
		rochers.append(rocher)


# Un point sur le sol de la salle (carte de navigation), loin du héros et de ses alliés.
func _place_libre(point: Vector3) -> bool:
	var carte := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		var au_sol := NavigationServer3D.map_get_closest_point(carte, point)
		if Vector2(au_sol.x - point.x, au_sol.z - point.z).length() > 0.5:
			return false
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps := noeud as Node3D
			if corps == null:
				continue
			var ecart := corps.global_position - point
			if Vector2(ecart.x, ecart.z).length() < RAYON_OBSTACLE + MARGE_OBSTACLE:
				return false
	return true


# Elle s'effrite, et ses rochers s'enfoncent dans le sol.
func _finir(touchee: bool) -> void:
	if finie:
		return
	finie = true
	for rocher in rochers:
		if is_instance_valid(rocher):
			rocher.duree = minf(rocher.duree, rocher.temps)
	var lieu := get_parent()
	if lieu != null:
		EffetPonctuel.creer(SCENE_POUSSIERE, lieu, global_position, 0.9, COULEUR)
		# La traînée reste dans la salle le temps que ses dernières particules s'effacent.
		for trainee in trainees:
			trainee.emitting = false
			trainee.reparent(lieu)
			get_tree().create_timer(trainee.lifetime + 0.1).timeout.connect(trainee.queue_free)
	if touchee and quand_touche.is_valid():
		quand_touche.call(cible)
	elif not touchee and quand_finie.is_valid():
		quand_finie.call()
	queue_free()
