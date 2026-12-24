# source_resurgence.gd
# Le DESSIN de la source du sort Résurgence (étape 530, demande du 24/12/2026 : « que le sort gagne
# en visibilité ») : la surface de l'eau avec sa bordure d'écume (source_resurgence.gdshader), un
# grand jet au centre coiffé d'un champignon d'eau, des petits jets autour (plus nombreux à chaque
# niveau) qui jaillissent à tour de rôle, et des gouttes qui retombent et qui dansent sur le bord.
# Seulement des dessins : le sort lui-même est dans Resurgence, qui appelle animer() à chaque pas.
# Les formes simples passent aussi chez les coéquipiers (RefletsReseau) ; la surface et les
# gouttes, non : ils voient le disque bleu dessous.
class_name SourceResurgence
extends Node3D

const SHADER: Shader = preload("res://acteurs/sorts/source_resurgence.gdshader")
const BLEU := Color(0.2, 0.56, 1.0)
const CLAIR := Color(0.5, 0.82, 1.0)
const ECUME := Color(0.93, 0.99, 1.0)
## Opacité du disque bleu sous la surface.
const OPACITE_FOND: float = 0.3
## Hauteur (m) du grand jet et des petits, et la place des petits (part du rayon).
const HAUTEUR_JET: float = 2.1
const HAUTEUR_PETIT_JET: float = 1.25
const PLACE_PETITS_JETS: float = 0.62
## Temps (s) entre deux jaillissements d'un même petit jet, et la part où il est en l'air.
const PERIODE_JETS: float = 2.2
const PART_JET: float = 0.42
## Temps (s) que met l'onde du Mouillé à atteindre le bord.
const DUREE_POULS: float = 0.55
## Dessinée avant les cercles rouges des attaques ennemies : ils restent visibles par-dessus.
const PRIORITE: int = -12

static var _carre: ArrayMesh = null

var sort: EffetSort = null
var rayon: float = 3.0
var temps: float = 0.0
var pouls: float = 1.0
var fond: MeshInstance3D = null
var surface: ShaderMaterial = null
var plaque: MeshInstance3D = null
# Le grand jet : l'eau, son coeur blanc, le champignon et l'écume à son pied.
var jet: MeshInstance3D = null
var coeur: MeshInstance3D = null
var chapeau: MeshInstance3D = null
var pied: MeshInstance3D = null
var petits_jets: Array[MeshInstance3D] = []
var gouttes: Array[CPUParticles3D] = []


# « nombre_de_jets » : les petits jets autour du grand.
func construire(l_effet: EffetSort, nouveau_rayon: float, nombre_de_jets: int) -> void:
	sort = l_effet
	rayon = nouveau_rayon
	_poser_l_eau()
	_poser_les_jets(nombre_de_jets)
	gouttes.append(_pluie_de_gouttes(26, 0.95, HAUTEUR_JET, 0.12, 2.6, 4.2, 48.0, -10.0))
	gouttes.append(_pluie_de_gouttes(clampi(roundi(rayon * 9.0), 24, 60), 0.75, 0.1,
		rayon - 0.25, 1.3, 2.6, 14.0, -6.0))


# L'onde brillante de chaque Mouillé part de la source.
func battre() -> void:
	pouls = 0.0


# « presence » : 0 = pas encore là (ou déjà partie), 1 = pleine. « crachat » > 0 : elle vient de
# cracher une orbe, le grand jet monte plus haut.
func animer(delta: float, presence: float, crachat: float) -> void:
	temps += delta
	pouls = minf(pouls + delta / DUREE_POULS, 1.0)
	# L'eau s'étale en dépassant un peu, puis se pose.
	var etendue := maxf(presence * (1.0 + 0.22 * sin(PI * presence)), 0.02)
	(fond.material_override as StandardMaterial3D).albedo_color.a = OPACITE_FOND * presence
	fond.scale = Vector3(etendue, 1.0, etendue)
	plaque.scale = Vector3(rayon * etendue, 1.0, rayon * etendue)
	surface.set_shader_parameter("presence", presence)
	surface.set_shader_parameter("pouls", pouls)
	_animer_le_grand_jet(presence, crachat)
	for i in petits_jets.size():
		_animer_un_petit_jet(petits_jets[i], i, presence)
	for pluie in gouttes:
		pluie.emitting = presence > 0.6


func _animer_le_grand_jet(presence: float, crachat: float) -> void:
	var vague := sin(temps * 6.0)
	var haut := maxf(presence * (1.0 + 0.07 * vague + 1.6 * crachat), 0.01)
	var large := presence * (1.0 + 0.07 * sin(temps * 8.5)) + 0.01
	jet.scale = Vector3(large, haut, large)
	jet.position.y = HAUTEUR_JET * 0.5 * haut
	coeur.scale = Vector3(large, haut * 1.06, large)
	coeur.position.y = HAUTEUR_JET * 0.53 * haut
	chapeau.position.y = HAUTEUR_JET * haut
	var ouvert := maxf(presence, 0.01) * (1.0 + 0.1 * sin(temps * 6.0 + 1.2))
	chapeau.scale = Vector3(ouvert, 0.42 * (2.0 - ouvert), ouvert)
	pied.scale = Vector3(1.0 + 0.12 * vague, 0.5, 1.0 + 0.12 * vague) * maxf(presence, 0.01)


# Chacun son tour : il monte d'un coup, puis retombe.
func _animer_un_petit_jet(petit: MeshInstance3D, rang: int, presence: float) -> void:
	var part := fposmod(temps / PERIODE_JETS + rang / float(petits_jets.size()), 1.0) / PART_JET
	var haut := 0.0
	if part < 1.0:
		haut = sin(PI * pow(part, 0.7)) * presence
	petit.visible = haut > 0.03
	petit.scale = Vector3(1.0, maxf(haut, 0.03), 1.0)
	petit.position.y = HAUTEUR_PETIT_JET * 0.5 * petit.scale.y


# --- La construction ------------------------------------------------------------------------

func _poser_l_eau() -> void:
	var disque := CylinderMesh.new()
	disque.top_radius = rayon
	disque.bottom_radius = rayon
	disque.height = 0.03
	fond = _forme(disque, Color(BLEU, OPACITE_FOND))
	fond.position.y = 0.045
	surface = ShaderMaterial.new()
	surface.shader = SHADER
	surface.render_priority = PRIORITE + 1
	surface.set_shader_parameter("rayon", rayon)
	plaque = MeshInstance3D.new()
	plaque.mesh = _forme_carree()
	plaque.material_override = surface
	plaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plaque.position.y = 0.075
	add_child(plaque)


func _poser_les_jets(nombre: int) -> void:
	jet = _forme(_cone(0.2, 0.42, HAUTEUR_JET), Color(CLAIR, 0.6))
	coeur = _forme(_cone(0.09, 0.2, HAUTEUR_JET), ECUME)
	var boule := SphereMesh.new()
	boule.radius = 0.55
	boule.height = 1.1
	boule.radial_segments = 20
	boule.rings = 8
	chapeau = _forme(boule, Color(CLAIR.lerp(ECUME, 0.45), 0.85))
	var anneau := TorusMesh.new()
	anneau.inner_radius = 0.4
	anneau.outer_radius = 0.72
	anneau.rings = 24
	anneau.ring_segments = 6
	pied = _forme(anneau, Color(ECUME, 0.9))
	pied.position.y = 0.1
	for i in nombre:
		var angle := TAU * i / float(nombre) + 0.5
		var petit := _forme(_cone(0.07, 0.2, HAUTEUR_PETIT_JET), Color(CLAIR.lerp(ECUME, 0.5), 0.9))
		petit.position = Vector3(cos(angle), 0.0, sin(angle)) * rayon * PLACE_PETITS_JETS
		petits_jets.append(petit)


func _forme(forme: PrimitiveMesh, couleur: Color) -> MeshInstance3D:
	var dessin := sort.ajouter_forme(forme, couleur, self)
	(dessin.material_override as StandardMaterial3D).render_priority = \
		PRIORITE if forme is CylinderMesh and (forme as CylinderMesh).height < 0.1 else 0
	return dessin


func _cone(haut: float, bas: float, hauteur: float) -> CylinderMesh:
	var cone := CylinderMesh.new()
	cone.top_radius = haut
	cone.bottom_radius = bas
	cone.height = hauteur
	cone.radial_segments = 14
	cone.rings = 1
	return cone


# Des gouttes qui jaillissent sans arrêt d'un anneau de « largeur » m de rayon, à « hauteur » m.
func _pluie_de_gouttes(nombre: int, vie: float, hauteur: float, largeur: float,
		vitesse_min: float, vitesse_max: float, ecart: float, pesanteur: float) -> CPUParticles3D:
	var pluie := CPUParticles3D.new()
	pluie.amount = nombre
	pluie.lifetime = vie
	pluie.lifetime_randomness = 0.35
	var carre := QuadMesh.new()
	carre.material = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color.WHITE, false, true)
	(carre.material as StandardMaterial3D).vertex_color_use_as_albedo = true
	pluie.mesh = carre
	pluie.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	pluie.emission_ring_axis = Vector3.UP
	pluie.emission_ring_height = 0.05
	pluie.emission_ring_radius = largeur
	pluie.emission_ring_inner_radius = maxf(largeur - 0.25, 0.0)
	pluie.direction = Vector3.UP
	pluie.spread = ecart
	pluie.gravity = Vector3(0.0, pesanteur, 0.0)
	pluie.initial_velocity_min = vitesse_min
	pluie.initial_velocity_max = vitesse_max
	pluie.scale_amount_min = 0.14
	pluie.scale_amount_max = 0.3
	pluie.color = Color(CLAIR.lerp(ECUME, 0.6), 0.95)
	pluie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pluie.position.y = hauteur
	pluie.emitting = false
	add_child(pluie)
	return pluie


# Un carré à plat de -1,1 à 1,1 (partagé). Un ArrayMesh : la coop ne le recopie pas.
static func _forme_carree() -> ArrayMesh:
	if _carre == null:
		var plan := PlaneMesh.new()
		plan.size = Vector2(2.2, 2.2)
		_carre = ArrayMesh.new()
		_carre.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plan.get_mesh_arrays())
	return _carre
