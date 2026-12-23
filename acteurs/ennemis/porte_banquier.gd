# porte_banquier.gd
# La porte du coffre du Banquier du temps quand il ne la tient PAS (étape 502) :
# - arrachée (tomber) : elle vole et s'écrase au sol, à plat ; juste avant qu'il la reprenne, elle
#   tremble et s'allume ;
# - rappelée (revenir) : elle file vers sa main, éclairée de bleu : c'est LE moment du contre
# parfait ;
# - plantée debout devant lui (planter, Grande aiguille) : un vrai mur, avec l'abri derrière ;
#   transparente si elle cache l'abri ou le héros à la caméra.
# Elle appartient à ses effets (Ennemi.GROUPE_EFFETS) : elle disparaît avec lui.
class_name PorteBanquier
extends Node3D

enum Etat { IMMOBILE, CHUTE, RETOUR }

const SCENE_IMPACT: PackedScene = preload("res://acteurs/effets/sorts/impact_chute.tscn")
const DUREE_CHUTE: float = 0.5
const HAUTEUR_CHUTE: float = 2.6
## Elle est dans sa main à cette part du temps du retour.
const PART_DU_VOL: float = 0.75
## Elle prévient (elle tremble) ce temps (s) avant d'être rappelée.
const ALERTE: float = 1.0
const COULEUR_RETOUR := Color(0.35, 0.75, 1.0)
## Quelqu'un est « dans » la porte plantée à moins de cette marge (m) : on attend qu'il sorte.
const MARGE_CORPS: float = 0.4

var source: BanquierTemps = null
var etat: Etat = Etat.IMMOBILE
var plantee: bool = false
var temps: float = 0.0
var duree: float = 1.0
var depart := Transform3D.IDENTITY
var arrivee := Transform3D.IDENTITY
var materiau := StandardMaterial3D.new()
var mur: StaticBody3D = null
var solides: Array[MeshInstance3D] = []
var materiau_transparent: StandardMaterial3D = null
var transparente: bool = false


func _ready() -> void:
	add_to_group(Ennemi.GROUPE_EFFETS)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	materiau.vertex_color_use_as_albedo = true
	materiau.vertex_color_is_srgb = true
	StyleToon.habiller(materiau)
	# Allumé dès le départ, à force nulle : l'allumer en plein combat ferait une saccade.
	materiau.emission_enabled = true
	materiau.emission = COULEUR_RETOUR
	materiau.emission_energy_multiplier = 0.0
	solides = CorpsBanquier.creer_une_porte(self, materiau)
	materiau_transparent = CorpsBanquier.copie_transparente(materiau)


func _process(delta: float) -> void:
	temps += delta
	if not is_instance_valid(source):
		return
	CorpsBanquier.regler_le_cadran(self, source.heures, temps, source.en_colere)
	var lueur := 0.0
	match etat:
		Etat.CHUTE:
			_voler(clampf(temps / DUREE_CHUTE, 0.0, 1.0))
			if temps >= DUREE_CHUTE:
				_s_ecraser()
		Etat.RETOUR:
			_rentrer(clampf(temps / maxf(duree * PART_DU_VOL, 0.01), 0.0, 1.0))
			lueur = 0.75 + 0.25 * sin(temps * 40.0)
		Etat.IMMOBILE:
			if not plantee and source.temps_sans_porte < ALERTE:
				lueur = 0.35 + 0.3 * sin(temps * 22.0)
				rotation.z = randf_range(-0.05, 0.05)
	materiau.emission_energy_multiplier = lueur
	var cache := plantee and (_cache_l_abri() or CorpsBanquier.cache_le_heros(self, 3.0, 1.7))
	if cache != transparente:
		transparente = cache
		for forme in solides:
			forme.material_override = materiau_transparent if cache else materiau


func _physics_process(_delta: float) -> void:
	# Plantée sur quelqu'un : elle ne devient solide que lorsqu'il en est sorti.
	if plantee and mur == null and not _quelqu_un_dedans():
		_devenir_solide()


# --- Ce que le boss demande ---------------------------------------------------------------

## Elle s'envole de là où elle est, et retombe à plat à cet endroit, le cadran vers le ciel.
func tomber(lieu: Vector3) -> void:
	_quitter_le_sol()
	depart = global_transform
	# (Un demi-tour : midi vers le haut de l'écran.)
	arrivee = Transform3D(Basis(Vector3.UP, PI),
		lieu + Vector3.UP * CorpsBanquier.EPAISSEUR_PORTE / 2.0)
	etat = Etat.CHUTE


## Elle file vers la main du boss ; « duree_totale » : le temps qu'il met à la reprendre.
func revenir(duree_totale: float) -> void:
	_quitter_le_sol()
	depart = global_transform
	duree = duree_totale
	etat = Etat.RETOUR


## Debout à cet endroit, face à la direction « angle » (celle où le boss regarde).
func planter(lieu: Vector3, angle: float) -> void:
	plantee = true
	etat = Etat.IMMOBILE
	global_transform = Transform3D(
		Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, -PI / 2.0),
		lieu + Vector3.UP * CorpsBanquier.RAYON_PORTE)
	EffetPonctuel.creer(SCENE_IMPACT, get_parent(), lieu, 1.5, ImpactChute.couleur_du_sol(self))


# --- Ses mouvements -----------------------------------------------------------------------

func _quitter_le_sol() -> void:
	temps = 0.0
	plantee = false
	if mur != null:
		mur.queue_free()
		mur = null


# Un vol en cloche, en tournant sur elle-même.
func _voler(t: float) -> void:
	var pose := depart.orthonormalized().interpolate_with(arrivee, t)
	pose.origin.y += 4.0 * HAUTEUR_CHUTE * t * (1.0 - t)
	pose.basis = pose.basis * Basis(Vector3.RIGHT, TAU * (1.0 - t) * (1.0 - t))
	global_transform = pose


func _s_ecraser() -> void:
	etat = Etat.IMMOBILE
	global_transform = arrivee
	Ressenti.secouer(0.3)
	EffetPonctuel.creer(SCENE_IMPACT, get_parent(), Vector3(arrivee.origin.x,
		source.global_position.y, arrivee.origin.z), 1.7, ImpactChute.couleur_du_sol(self))


func _rentrer(t: float) -> void:
	var main := source.habit.place_de_la_porte()
	var avancee := smoothstep(0.0, 1.0, t)
	var pose := depart.orthonormalized().interpolate_with(main.orthonormalized(), avancee)
	pose.origin.y += sin(PI * avancee) * 1.2
	global_transform = pose


# La caméra regarde depuis le sud : plantée au sud du boss, elle est devant l'abri.
func _cache_l_abri() -> bool:
	return global_position.z - source.global_position.z > 0.8


# --- Un vrai mur --------------------------------------------------------------------------

func _quelqu_un_dedans() -> bool:
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps := noeud as Node3D
			if corps == null:
				continue
			var ici := to_local(corps.global_position)
			if absf(ici.x) < CorpsBanquier.RAYON_PORTE + MARGE_CORPS \
					and absf(ici.y) < CorpsBanquier.EPAISSEUR_PORTE / 2.0 + MARGE_CORPS:
				return true
	return false


func _devenir_solide() -> void:
	mur = StaticBody3D.new()
	mur.name = "PorteBanquier"
	var forme := BoxShape3D.new()
	forme.size = Vector3(CorpsBanquier.RAYON_PORTE * 2.0, CorpsBanquier.EPAISSEUR_PORTE,
		CorpsBanquier.RAYON_PORTE * 2.0)
	var collision := CollisionShape3D.new()
	collision.shape = forme
	mur.add_child(collision)
	add_child(mur)
