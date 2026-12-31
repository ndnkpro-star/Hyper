# nuee_vampire.gd
# LA NUÉE du Vampire (atelier 3D, étape 638) : il éclate en chauves-souris, elles filent comme un
# ruban vers le héros (chacune à sa vitesse : les traînardes s'étirent derrière), tournoient, et
# s'envolent de tous côtés quand il se reforme.
# Toutes sont dessinées ensemble : 7 dessins en tout (MultiMesh), au lieu de 84 avant.
# Un dessin seulement : rien ne touche personne. Posée par vampire.gd : partir(), puis arriver().
class_name NueeVampire
extends Node3D

const MODELE: String = "res://modeles/creatures/chauve_souris.glb"
const NOMBRE: int = 18
## Les ailes tournent autour de ce point (m, dans la chauve-souris).
const CHARNIERE := Vector3(0.05, 0.02, 0.0)
const CONTOUR: float = 0.028
const BATTEMENTS_PAR_SECONDE: float = 5.5
## Quand il se reforme : elles s'envolent pendant ce temps (s).
const DUREE_ENVOL: float = 0.55
const ORDRE: Array[String] = ["corps", "aile_gauche", "aile_droite"]
const HABILLEE: StringName = &"habillee"

static var _formes: Array[Mesh] = []

var lots: Array[MultiMesh] = []
var temps: float = 0.0
var depuis_arrivee: float = 0.0
var en_vol: bool = false
# Pour chacune : sa place dans le monde, sa vitesse, et son vol autour du centre.
var places := PackedVector3Array()
var elans := PackedVector3Array()
var reglages: Array[Dictionary] = []


func _ready() -> void:
	visible = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	places.resize(NOMBRE)
	elans.resize(NOMBRE)
	for forme in _charger():
		var lot := MultiMesh.new()
		lot.transform_format = MultiMesh.TRANSFORM_3D
		lot.mesh = forme
		lot.instance_count = NOMBRE
		lots.append(lot)
		var dessin := MultiMeshInstance3D.new()
		dessin.multimesh = lot
		dessin.top_level = true
		dessin.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 20, 120))
		add_child(dessin)
	for i in NOMBRE:
		reglages.append({
			"rayon": randf_range(0.35, 1.15),
			"hauteur": randf_range(0.6, 2.3),
			"angle": TAU * i / float(NOMBRE),
			"tour": randf_range(5.0, 9.0) * (1.0 if i % 3 != 0 else -1.0),
			"phase": randf() * TAU,
			# Les premières, puis les traînardes.
			"ressort": lerpf(26.0, 7.0, i / float(NOMBRE - 1)),
			"taille": randf_range(0.85, 1.25),
		})


# Les trois formes du fichier, en style toon, préparées une seule fois. (On habille les formes du
# fichier elles-mêmes, dont personne d'autre ne se sert : les copier ferait relire la mémoire de la
# puce graphique, interdit pendant le jeu. HABILLEE : c'est déjà fait. Lâchées par Rangement.)
static func _charger() -> Array[Mesh]:
	if not _formes.is_empty() or not ResourceLoader.exists(MODELE):
		return _formes
	var scene := (load(MODELE) as PackedScene).instantiate()
	for nom in ORDRE:
		var objet := scene.find_child(nom, true, false) as MeshInstance3D
		var forme := objet.mesh
		_formes.append(forme)
		if forme.has_meta(HABILLEE):
			continue
		forme.set_meta(HABILLEE, true)
		for index in forme.get_surface_count():
			var materiau := forme.surface_get_material(index).duplicate() as BaseMaterial3D
			if materiau.emission_enabled:
				StyleToon.rendre_toon(materiau)
			else:
				StyleToon.habiller(materiau, CONTOUR)
			GardeMateriaux.garder(materiau, GardeMateriaux.Usage.EN_NOMBRE)
			forme.surface_set_material(index, materiau)
	scene.free()
	return _formes


## Il éclate : elles sortent toutes de son corps.
func partir() -> void:
	en_vol = true
	visible = true
	temps = 0.0
	var centre := _centre()
	for i in NOMBRE:
		var a := randf() * TAU
		places[i] = centre + Vector3(cos(a) * 0.45, randf_range(0.5, 2.3), sin(a) * 0.45)
		elans[i] = Vector3(cos(a), 0.3, sin(a)) * 3.0
	_dessiner()


## Il se reforme : elles s'envolent et disparaissent.
func arriver() -> void:
	if not en_vol:
		return
	en_vol = false
	depuis_arrivee = 0.0
	var centre := _centre()
	for i in NOMBRE:
		var dehors := places[i] - centre
		dehors.y = 0.0
		dehors = dehors.normalized() if dehors.length() > 0.1 else Vector3.RIGHT.rotated(
			Vector3.UP, reglages[i]["angle"])
		elans[i] = dehors * randf_range(3.5, 7.0) + Vector3.UP * randf_range(1.5, 4.5)


func _centre() -> Vector3:
	var parent := get_parent() as Node3D
	return parent.get_global_transform_interpolated().origin if parent != null else global_position


func _process(delta: float) -> void:
	if not visible:
		return
	temps += delta
	if en_vol:
		var centre := _centre()
		for i in NOMBRE:
			var r := reglages[i]
			var a: float = r["angle"] + r["tour"] * temps
			var but := centre + Vector3(cos(a) * r["rayon"], r["hauteur"], sin(a) * r["rayon"])
			var avant := places[i]
			places[i] = avant.lerp(but, 1.0 - exp(-float(r["ressort"]) * delta))
			elans[i] = (places[i] - avant) / maxf(delta, 0.001)
	else:
		depuis_arrivee += delta
		if depuis_arrivee >= DUREE_ENVOL:
			visible = false
			return
		for i in NOMBRE:
			places[i] += elans[i] * delta
	_dessiner()


func _dessiner() -> void:
	if lots.is_empty():
		return
	var gonfle := minf(temps / 0.10, 1.0)
	if not en_vol:
		gonfle *= 1.0 - smoothstep(0.35, 1.0, depuis_arrivee / DUREE_ENVOL)
	for i in NOMBRE:
		var r := reglages[i]
		var plat := Vector3(elans[i].x, 0.0, elans[i].z)
		var base := Basis.IDENTITY
		if plat.length() > 0.05:
			base = Basis.looking_at(plat, Vector3.UP, true)
		var corps := Transform3D(base.scaled(Vector3.ONE * maxf(gonfle * r["taille"], 0.001)), places[i])
		var aile := sin(temps * TAU * BATTEMENTS_PAR_SECONDE + r["phase"]) * 0.75 + 0.15
		lots[0].set_instance_transform(i, corps)
		lots[1].set_instance_transform(i, corps * Transform3D(Basis(Vector3.BACK, aile), CHARNIERE))
		lots[2].set_instance_transform(i, corps * Transform3D(Basis(Vector3.BACK, -aile),
			CHARNIERE * Vector3(-1, 1, 1)))
