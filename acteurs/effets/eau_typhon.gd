# eau_typhon.gd
# Le DESSIN du Typhon mystique (étapes 535 et 536, choix de la personne le 24/12/2026) :
# - Typhon 1 et 2 : un RUBAN d'eau. Chaque orbe laisse une traînée ; ensemble, elles forment un
#   anneau d'eau autour du héros (ruban_typhon.gdshader) ;
# - Typhon 3 : un DRAGON d'eau. Les orbes deviennent son corps, enroulé autour du héros ; la 1re
#   reste devant lui : c'est la perle qu'il poursuit (dragon_typhon.gdshader). Plus il y a d'orbes,
#   plus il est long et gros.
# Aucun effet de jeu : les coups viennent toujours des orbes (TyphonMystique). Une seule forme,
# déformée par la carte graphique, donc un seul dessin. En coop, RefletsReseau recrée ce même nœud
# chez les autres (etat() / suivre_a_distance()).
class_name EauTyphon
extends MeshInstance3D

const FICHIER: String = "res://modeles/effets/typhon_eau.glb"
const SHADER_RUBAN: Shader = preload("res://acteurs/effets/ruban_typhon.gdshader")
const SHADER_DRAGON: Shader = preload("res://acteurs/effets/dragon_typhon.gdshader")
const COULEUR_GOUTTES := Color(0.72, 0.92, 1.0, 0.95)
# Temps (s) pour apparaître et pour disparaître.
const DUREE_ARRIVEE: float = 0.35
const DUREE_DEPART: float = 0.3
# Le dragon, lui, rentre dans sa perle : la queue d'abord, la tête en dernier.
const DUREE_RETOUR_DRAGON: float = 0.5
# Le dragon : la vitesse (m/s) à laquelle son corps s'allonge, sa plus petite et sa plus grande
# longueur (m), ce qu'il a en plus derrière la dernière orbe, et sa grosseur (avec 1, puis avec
# « ORBES_ADULTE » orbes ou plus).
const VITESSE_ALLONGEMENT: float = 18.0
const LONGUEUR_MIN: float = 4.5
const LONGUEUR_MAX: float = 14.5
const LONGUEUR_QUEUE: float = 2.6
const GROSSEUR_JEUNE: float = 0.62
const GROSSEUR_ADULTE: float = 0.86
const ORBES_ADULTE: int = 9

# Le héros qu'il suit (null pour la copie d'un coéquipier : elle est placée par les messages).
var porteur: Node3D = null
var dragon: bool = false
var actif: bool = false
var orbes: int = 1
var rayon: float = 2.0
var hauteur: float = 0.8
# L'angle de la 1re orbe maintenant et au pas de physique d'avant, et sa vitesse (radians/s).
var angle: float = 0.0
var angle_avant: float = 0.0
var vitesse: float = 0.0
var presence: float = 0.0
var longueur: float = 0.0
var grosseur: float = GROSSEUR_JEUNE
var matiere: ShaderMaterial = null
var gouttes: CPUParticles3D = null


func _ready() -> void:
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# La carte graphique déforme la forme : on dit nous-mêmes la place qu'elle prend.
	custom_aabb = AABB(Vector3(-4.0, -0.5, -4.0), Vector3(8.0, 4.5, 8.0))
	_changer_de_forme()
	gouttes = _creer_les_gouttes()
	visible = false


## Le typhon commence (ou change de carte) : ruban ou dragon, à la taille de ses orbes.
func commencer(reglages: AmeliorationTyphon) -> void:
	if dragon != reglages.dragon:
		dragon = reglages.dragon
		_changer_de_forme()
	rayon = reglages.rayon
	hauteur = OrbeEau.HAUTEUR_CAPTUREE * reglages.taille_orbes
	angle = 0.0
	angle_avant = 0.0
	presence = 0.0
	longueur = 0.0
	actif = true
	visible = true
	global_position = porteur.global_position
	reset_physics_interpolation()


## À chaque pas : l'angle de la 1re orbe, leur nombre et leur vitesse (radians/s).
func suivre(nouvel_angle: float, nombre: int, nouvelle_vitesse: float) -> void:
	angle_avant = angle
	angle = nouvel_angle
	orbes = nombre
	vitesse = nouvelle_vitesse


## Vrai si le corps du dragon est déjà passé sur l'orbe numéro « rang » (elle ne se dessine plus).
func recouvre(rang: int) -> bool:
	if not dragon or rang == 0:
		return false
	var distance := TAU * rayon * (1.0 - rang / float(orbes))
	return presence >= 1.0 and longueur > distance


func arreter() -> void:
	actif = false


func _physics_process(_delta: float) -> void:
	if visible and porteur != null:
		global_position = porteur.global_position


func _process(delta: float) -> void:
	if not visible:
		return
	var duree := DUREE_ARRIVEE
	if not actif:
		duree = DUREE_RETOUR_DRAGON if dragon else DUREE_DEPART
	presence = move_toward(presence, 1.0 if actif else 0.0, delta / duree)
	gouttes.emitting = actif
	if presence <= 0.0 and not actif:
		visible = false
		return
	# L'image se dessine entre deux pas de physique, comme les orbes.
	var vu := angle
	if porteur != null and actif:
		vu = lerpf(angle_avant, angle, Engine.get_physics_interpolation_fraction())
	else:
		angle += vitesse * delta
	matiere.set_shader_parameter("tour", fposmod(vu, TAU))
	matiere.set_shader_parameter("rayon", rayon)
	matiere.set_shader_parameter("hauteur", hauteur)
	if dragon:
		_animer_le_dragon(delta)
	else:
		matiere.set_shader_parameter("orbes", float(orbes))
		matiere.set_shader_parameter("presence", presence)


func _animer_le_dragon(delta: float) -> void:
	# Le corps passe sur toutes les orbes (la dernière est juste derrière la perle).
	var cercle := TAU * rayon * (orbes - 1) / float(maxi(orbes, 1))
	var voulue := clampf(cercle + LONGUEUR_QUEUE, LONGUEUR_MIN, LONGUEUR_MAX)
	if actif:
		longueur = move_toward(longueur, voulue, VITESSE_ALLONGEMENT * delta)
	var age := clampf((orbes - 1) / float(ORBES_ADULTE - 1), 0.0, 1.0)
	grosseur = lerpf(GROSSEUR_JEUNE, GROSSEUR_ADULTE, age)
	# Il jaillit en dépassant un peu sa taille, puis se pose.
	var jaillit := presence * (1.0 + 0.35 * sin(PI * presence))
	var reste := 1.0
	if not actif:
		# Il rentre dans la perle : son corps raccourcit d'abord, sa tête disparaît à la fin.
		reste = clampf((presence - 0.2) / 0.8, 0.0, 1.0)
		jaillit = clampf(presence / 0.35, 0.0, 1.0)
	matiere.set_shader_parameter("longueur", maxf(longueur * reste, 0.5))
	matiere.set_shader_parameter("grosseur", maxf(grosseur * jaillit, 0.01))


func _changer_de_forme() -> void:
	mesh = FormeAtelier.lire(FICHIER, "Dragon" if dragon else "Ruban")
	matiere = ShaderMaterial.new()
	matiere.shader = SHADER_DRAGON if dragon else SHADER_RUBAN
	material_override = matiere


# Les gouttes que l'eau sème en tournant : elles restent sur place quand le héros avance.
func _creer_les_gouttes() -> CPUParticles3D:
	var pluie := CPUParticles3D.new()
	pluie.amount = 26
	pluie.lifetime = 0.7
	pluie.lifetime_randomness = 0.4
	var carre := QuadMesh.new()
	var lumiere := MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color.WHITE, false, true)
	lumiere.vertex_color_use_as_albedo = true
	carre.material = lumiere
	pluie.mesh = carre
	pluie.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	pluie.emission_ring_axis = Vector3.UP
	pluie.emission_ring_height = 0.3
	pluie.emission_ring_radius = rayon + 0.2
	pluie.emission_ring_inner_radius = maxf(rayon - 0.2, 0.0)
	pluie.direction = Vector3.UP
	pluie.spread = 60.0
	pluie.gravity = Vector3(0.0, -8.0, 0.0)
	pluie.initial_velocity_min = 0.8
	pluie.initial_velocity_max = 2.4
	pluie.scale_amount_min = 0.08
	pluie.scale_amount_max = 0.2
	pluie.color = COULEUR_GOUTTES
	pluie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pluie.position.y = hauteur
	pluie.emitting = false
	add_child(pluie)
	return pluie


# --- Coop : ce que les autres doivent savoir pour dessiner la même eau ----------------------

func etat() -> Array:
	return [actif, dragon, orbes, fposmod(angle, TAU), vitesse, rayon, hauteur]


func suivre_a_distance(nouvel_etat: Array) -> void:
	if nouvel_etat.size() < 7:
		return
	if actif != bool(nouvel_etat[0]):
		actif = not actif
		longueur = 0.0 if actif else longueur
	if dragon != bool(nouvel_etat[1]):
		dragon = not dragon
		_changer_de_forme()
	orbes = maxi(int(nouvel_etat[2]), 1)
	# Entre deux messages, l'eau continue de tourner toute seule : on corrige en douceur.
	var ecart := wrapf(float(nouvel_etat[3]) - angle, -PI, PI)
	angle += ecart if absf(ecart) > 0.8 else ecart * 0.3
	vitesse = float(nouvel_etat[4])
	rayon = float(nouvel_etat[5])
	hauteur = float(nouvel_etat[6])
