# technique_tigre.gd
# CHARGE DU TIGRE (étape 572, demande du 25/12/2026, Taijutsu) : le héros court très vite sur un
# ennemi (la course du Rush : voir TechniqueRush), GLISSE sur les 2 derniers mètres en freinant, les
# poings ramenés à la hanche, puis frappe des DEUX POINGS : tous ceux qui sont devant lui sont
# PROJETÉS (Attaque.projection ; un boss, seulement s'il est étourdi).
# Sa cible, comme pour le Rush : d'abord un ennemi qu'il vient de projeter, même encore en l'air.
# Livrés par l'atelier 3D (étape 574) : son geste « Taijutsu_Charge_Tigre » (il glisse de profil,
# puis frappe un poing au-dessus de l'autre : la gueule du tigre), et la tête d'un tigre bleu qui
# rugit quand les poings touchent (« Scene Tigre »). Un modèle sans ce geste se penche en arrière
# en glissant, puis tend les deux bras (Taijutsu_Prise).
class_name TechniqueTigre
extends TechniqueRush

const SCENE_FREINAGE: PackedScene = preload("res://acteurs/effets/sorts/trace_glissade.tscn")
# Sans l'animation de l'atelier : penché en arrière en glissant, en avant en frappant (radians).
const PENCHE_GLISSADE: float = -0.38
const PENCHE_COUP: float = 0.3

@export_group("Glissade")
## Un petit nuage de poussière sous ses pieds tous les tant de secondes.
@export var intervalle_poussiere: float = 0.08
## La taille (m) de l'onde au sol quand les deux poings touchent.
@export var taille_onde: float = 1.3
## La tête du tigre qui rugit devant lui, même dans le vide (une scène EffetAtelier).
@export var scene_tigre: PackedScene

var avant_poussiere: float = 0.0
var trace_posee: bool = false


# La glissade : il ne quitte pas le sol, et laisse deux traces de freinage derrière lui.
func _lancer_la_jambe(delta: float) -> void:
	if not trace_posee:
		trace_posee = true
		_poser_la_trace()
	avant_poussiere -= delta
	if avant_poussiere <= 0.0:
		avant_poussiere = intervalle_poussiere
		_soulever_la_poussiere(0.34)
	_laisser_une_silhouette(delta)
	super(delta)


func _poser_la_trace() -> void:
	var reste := maxf(course_sans_cible - parcouru, 0.0)
	if cible != null:
		reste = _reste_a_courir()
	if reste < 0.4:
		return
	var trace := EffetPonctuel.creer(SCENE_FREINAGE, lieu_des_effets(),
		_au_ras_du_sol(joueur.global_position), minf(reste, longueur_elan))
	if trace != null:
		trace.global_basis = Basis.looking_at(direction, Vector3.UP)


func _soulever_la_poussiere(taille: float) -> void:
	EffetPonctuel.creer(ChuteProjetee.SCENE_IMPACT, lieu_des_effets(),
		_au_ras_du_sol(joueur.global_position), taille, ImpactChute.couleur_du_sol(joueur))


# Les deux poings : une onde au sol devant lui, en plus de l'éclat sur chaque ennemi touché.
func _donner_le_coup() -> void:
	super()
	EffetPonctuel.creer(ChuteProjetee.SCENE_IMPACT, lieu_des_effets(),
		_au_ras_du_sol(joueur.global_position + direction * 0.9), taille_onde,
		ImpactChute.couleur_du_sol(joueur))
	_faire_rugir_le_tigre()


# Il jaillit des poings, tourné vers le coup, et reste sur place. Sa gueule s'arrête là où le coup
# s'arrête : il grandit donc avec la zone du coup (la Surcharge la double).
func _faire_rugir_le_tigre() -> void:
	var effet := EffetAtelier.poser(scene_tigre, lieu_des_effets(),
		_au_ras_du_sol(joueur.global_position), combat._echelle_zone())
	if effet == null:
		return
	if effet.modele == null:
		effet.queue_free()
		return
	effet.rotation.y = atan2(direction.x, direction.z)


# C'est l'attaque elle-même qui projette (Attaque.projection, voir ReactionCoup).
func _mettre_a_terre(_ennemi: Ennemi, _sens: Vector3) -> void:
	pass


# --- Sans l'animation de l'atelier ----------------------------------------------------------------

func vrille_du_heros() -> float:
	return 0.0


func tour_du_heros() -> float:
	var modele := joueur.modele_anime
	if phase == Phase.COURSE:
		return 0.0 if modele != null and modele.a_l_animation(ANIMATION_COURSE) else 0.3
	if phase != Phase.ELAN:
		return 0.0
	var part := clampf(temps * combat.vitesse_du_coup() / duree_elan, 0.0, 1.0)
	return lerpf(PENCHE_GLISSADE * smoothstep(0.0, 0.25, part), PENCHE_COUP,
		smoothstep(0.7, 1.0, part))
