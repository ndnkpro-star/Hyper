# sanctuaire_ame.gd
# Le SANCTUAIRE d'Âme sœur (sort Âme sœur niveau 3, étape 293, demande du 17/12/2026) : une zone
# ronde au sol (5 m de diamètre), lilas et dorée, qui dure « duree » secondes. Tant que le héros
# ou une invocation (Buddy, Âme sœur) se tient dedans, il NE PERD PAS DE VIE : les coups et les
# dégâts des malus (brûlure...) ne lui font rien (Joueur, Buddy et AmeSoeur demandent
# SanctuaireAme.protege() au début de recevoir_coup / subir_degats_statut).
# Âme sœur en pose DEUX d'un coup (poser_les_deux) : sous le héros et sous elle.
# Dans le groupe « pieges » : retiré au changement de salle. Fabriqué par le code.
class_name SanctuaireAme
extends Node3D

const GROUPE: StringName = &"sanctuaires_ame"
const COULEUR: Color = Color(0.85, 0.6, 1.0)
const COULEUR_BORD: Color = Color(1.0, 0.85, 0.45)
## Deux sanctuaires : leurs centres sont au moins à cette distance (m) l'un de l'autre.
const ECART_MIN: float = 4.5
## Temps (s) pour apparaître et pour s'effacer.
const DUREE_FONDU: float = 0.3
## Hauteur (m) du voile de lumière qui monte du bord.
const HAUTEUR_VOILE: float = 1.4

var rayon: float = 2.5
var duree: float = 8.0
var temps: float = 0.0
# 1 quand il vient de protéger quelqu'un (le bord brille), redescend vers 0.
var eclat: float = 0.0
var materiau_disque: StandardMaterial3D
var materiau_bord: StandardMaterial3D
var materiau_voile: StandardMaterial3D


# Pose deux sanctuaires : un sous le héros, un sous Âme sœur (ou, si elle est trop près de lui,
# un peu plus loin de son côté, pour que les deux zones ne se recouvrent pas).
static func poser_les_deux(joueur: Joueur, place_ame: Vector3, son_rayon: float,
		sa_duree: float) -> void:
	var lieu := joueur.get_parent()
	var centre_heros := joueur.global_position
	var vers_ame := place_ame - centre_heros
	vers_ame.y = 0.0
	var second := place_ame
	if vers_ame.length() < ECART_MIN:
		var sens := vers_ame.normalized() if vers_ame.length() > 0.1 \
			else -joueur.global_transform.basis.z
		sens.y = 0.0
		second = centre_heros + sens.normalized() * ECART_MIN
		var carte := joueur.get_world_3d().navigation_map
		if not NavigationServer3D.map_get_regions(carte).is_empty():
			second = NavigationServer3D.map_get_closest_point(carte, second)
	for centre: Vector3 in [centre_heros, second]:
		var sanctuaire := SanctuaireAme.new()
		sanctuaire.rayon = son_rayon
		sanctuaire.duree = sa_duree
		sanctuaire.top_level = true
		lieu.add_child(sanctuaire)
		sanctuaire.global_position = Vector3(centre.x, centre_heros.y, centre.z)


# Vrai si ce corps (le héros, Buddy, Âme sœur) se tient dans un sanctuaire : il ne perd pas
# de vie. Le sanctuaire qui le protège brille un instant.
static func protege(corps: Node3D) -> bool:
	if corps == null or not corps.is_inside_tree():
		return false
	for noeud in corps.get_tree().get_nodes_in_group(GROUPE):
		var sanctuaire := noeud as SanctuaireAme
		if sanctuaire == null or sanctuaire.temps >= sanctuaire.duree:
			continue
		var ecart := corps.global_position - sanctuaire.global_position
		ecart.y = 0.0
		if ecart.length() <= sanctuaire.rayon:
			sanctuaire.eclat = 1.0
			return true
	return false


func _ready() -> void:
	add_to_group(GROUPE)
	add_to_group(&"pieges")
	var disque := CylinderMesh.new()
	disque.top_radius = rayon
	disque.bottom_radius = rayon
	disque.height = 0.02
	materiau_disque = _materiau(Color(COULEUR, 0.22))
	_forme(disque, materiau_disque, 0.05)
	var anneau := TorusMesh.new()
	anneau.inner_radius = rayon - 0.14
	anneau.outer_radius = rayon
	anneau.rings = 48
	anneau.ring_segments = 6
	materiau_bord = _materiau(Color(COULEUR_BORD, 0.85))
	_forme(anneau, materiau_bord, 0.08)
	# Le voile : un cylindre ouvert (sans dessus ni dessous), à peine visible.
	var voile := CylinderMesh.new()
	voile.top_radius = rayon
	voile.bottom_radius = rayon
	voile.height = HAUTEUR_VOILE
	voile.cap_top = false
	voile.cap_bottom = false
	materiau_voile = _materiau(Color(COULEUR, 0.12))
	materiau_voile.cull_mode = BaseMaterial3D.CULL_DISABLED
	_forme(voile, materiau_voile, HAUTEUR_VOILE / 2.0)
	scale = Vector3(0.05, 1.0, 0.05)


func _physics_process(delta: float) -> void:
	temps += delta
	eclat = maxf(eclat - delta * 2.5, 0.0)
	# Il s'ouvre, palpite doucement, brille quand il protège, puis s'efface.
	var ouverture := clampf(temps / DUREE_FONDU, 0.0, 1.0)
	var fin := clampf((duree - temps) / DUREE_FONDU, 0.0, 1.0)
	var taille := ouverture * (2.0 - ouverture)
	scale = Vector3(maxf(taille, 0.05), 1.0, maxf(taille, 0.05))
	var pouls := 0.85 + 0.15 * sin(temps * 4.0)
	var force := fin * pouls
	materiau_disque.albedo_color.a = (0.22 + 0.2 * eclat) * force
	materiau_bord.albedo_color = Color(COULEUR_BORD.lerp(Color.WHITE, eclat), 0.85 * force)
	materiau_voile.albedo_color.a = (0.12 + 0.15 * eclat) * force
	if temps >= duree:
		queue_free()


func _materiau(couleur: Color) -> StandardMaterial3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = couleur
	return materiau


func _forme(forme: PrimitiveMesh, materiau: StandardMaterial3D, hauteur: float) -> void:
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	dessin.material_override = materiau
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dessin.position.y = hauteur
	add_child(dessin)
