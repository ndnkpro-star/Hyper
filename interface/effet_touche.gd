# effet_touche.gd
# Le héros vient d'être touché : ça se VOIT (étape 484, demande du 23/12/2026).
# 1. Les bords de l'écran deviennent ROUGES un instant, surtout du CÔTÉ d'où vient le coup : on sait
#    tout de suite qui nous a frappés. Plus le coup est fort (en part des PV max), plus c'est rouge.
# 2. Des étincelles jaillissent du héros, à la couleur de l'élément du coup (rouges sans élément) :
#    les mêmes que sur les ennemis (ReactionCoup).
# Le tremblement de l'écran et la micro-pause, eux, sont dans Ressenti.quand_joueur_touche().
# 3. Quand il lui reste peu de vie (moins du quart, étape 490), les bords rouges BATTENT comme un
#    cœur, de plus en plus fort à mesure que la vie baisse (pas pendant les menus). La barre de vie
#    bat en même temps (PlaqueJoueur lit battement_du_coeur()).
# Un coup esquivé, bloqué ou évité ne montre rien (signal Joueur.coup_recu) ; une brûlure ou un
# poison qui dure non plus (seulement son chiffre).
# Nœud du HUD, dessiné SOUS le reste de l'interface : les barres et les boutons restent lisibles.
class_name EffetTouche
extends ColorRect

## Durée (s, en temps réel) du retour à la normale après un coup.
const DUREE: float = 0.55
## Force du rouge (0 à 1) pour un petit coup, puis pour un coup qui enlève PART_FORTE des PV max.
const FORCE_MIN: float = 0.5
const FORCE_MAX: float = 1.0
const PART_FORTE: float = 0.25
## Où naissent les étincelles : hauteur (m) sur le héros, et avance vers le frappeur.
const HAUTEUR_ETINCELLES: float = 1.0
const AVANCE_ETINCELLES: float = 0.4
const COULEUR_ETINCELLES: Color = Color(1.0, 0.25, 0.2)
## Le voile est dessiné (transparent) pendant les premières images : la carte graphique prépare son
## programme tout de suite, et pas au premier coup reçu (sinon, un à-coup).
const IMAGES_DE_PREPARATION: int = 5
## La vie est basse en dessous de cette part ; force du battement juste en dessous, puis presque
## mort ; et durée (s) d'un battement (poum-poum, puis un silence).
const PART_VIE_BASSE: float = 0.25
const FORCE_COEUR_MIN: float = 0.4
const FORCE_COEUR_MAX: float = 0.8
const DUREE_BATTEMENT: float = 0.95
## Le rouge qui reste entre deux battements (part de la force).
const REPOS_DU_COEUR: float = 0.25

var joueur: Joueur = null
# 1 au moment du coup, puis 0 ; et la force de ce coup.
var _reste: float = 0.0
var _force: float = 0.0
var _images_dessinees: int = 0
var _dernier_instant: float = 0.0
# La force des battements en ce moment (0 = la vie n'est pas basse).
var _coeur: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dernier_instant = Time.get_ticks_msec() / 1000.0
	_montrer()


# En temps réel : la micro-pause du coup ne fige pas l'effet.
func _process(_delta: float) -> void:
	var instant := Time.get_ticks_msec() / 1000.0
	var pas := clampf(instant - _dernier_instant, 0.0, 0.1)
	_dernier_instant = instant
	if not is_instance_valid(joueur):
		_brancher()
	_images_dessinees = mini(_images_dessinees + 1, IMAGES_DE_PREPARATION)
	if _reste > 0.0:
		_reste = maxf(_reste - pas / DUREE, 0.0)
		_montrer()
	_faire_battre_le_coeur(pas)
	visible = _reste > 0.0 or _coeur > 0.0 or _images_dessinees < IMAGES_DE_PREPARATION


# Le battement d'un cœur, de 0 à 1, le même pour toute l'interface : un grand coup, un plus petit,
# puis un silence.
static func battement_du_coeur() -> float:
	var t := fmod(Time.get_ticks_msec() / 1000.0, DUREE_BATTEMENT) / DUREE_BATTEMENT
	var grand := (t - 0.12) / 0.075
	var petit := (t - 0.38) / 0.085
	return minf(exp(-grand * grand) + 0.6 * exp(-petit * petit), 1.0)


# Il arrive et s'en va en douceur (un soin, un menu qui s'ouvre).
func _faire_battre_le_coeur(pas: float) -> void:
	var voulu := 0.0
	if is_instance_valid(joueur) and not joueur.est_mort and not get_tree().paused:
		var vie := joueur.points_de_vie
		var part := vie.actuels / maxf(vie.maximum, 1.0)
		if part < PART_VIE_BASSE:
			voulu = lerpf(FORCE_COEUR_MAX, FORCE_COEUR_MIN, part / PART_VIE_BASSE)
	var avant := _coeur
	_coeur = move_toward(_coeur, voulu, pas * 2.5)
	if _coeur > 0.0 or avant > 0.0:
		var force := _coeur * lerpf(REPOS_DU_COEUR, 1.0, battement_du_coeur())
		(material as ShaderMaterial).set_shader_parameter(&"coeur", force)


# Le héros de CE joueur (les doublures des coéquipiers ne sont pas des Joueur).
func _brancher() -> void:
	for noeud in get_tree().get_nodes_in_group(&"joueur"):
		if noeud is Joueur:
			joueur = noeud as Joueur
			joueur.coup_recu.connect(_quand_coup_recu)
			return


func _quand_coup_recu(coup: Coup) -> void:
	if coup.degats <= 0.0:
		return
	var sens := _sens_du_coup(coup)
	var part := coup.degats / maxf(joueur.points_de_vie.maximum, 1.0)
	var nouvelle := lerpf(FORCE_MIN, FORCE_MAX, clampf(part / PART_FORTE, 0.0, 1.0))
	# Plusieurs coups de suite : on garde le plus fort (l'écran ne clignote pas).
	_force = maxf(nouvelle, _force * _reste)
	_reste = 1.0
	(material as ShaderMaterial).set_shader_parameter(&"cote", _cote_de_l_ecran(sens))
	_montrer()
	visible = true
	ReactionCoup.etinceler(_lieu_des_etincelles(), joueur.global_position
		+ Vector3.UP * HAUTEUR_ETINCELLES - sens * AVANCE_ETINCELLES, sens, coup.elements,
		COULEUR_ETINCELLES)


# Dans la salle, comme celles des ennemis : ce sont les mêmes émetteurs, réutilisés à tour de rôle.
func _lieu_des_etincelles() -> Node:
	var salle := get_tree().get_first_node_in_group(Salle.GROUPE)
	return salle if salle != null else joueur.get_parent()


# Le rouge s'efface vite au début, puis doucement.
func _montrer() -> void:
	(material as ShaderMaterial).set_shader_parameter(&"force", _force * _reste * _reste)


# Le sens du coup au sol (du frappeur vers nous) ; Vector3.ZERO si on ne le connaît pas.
func _sens_du_coup(coup: Coup) -> Vector3:
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z)
	if sens.length() < 0.01 and is_instance_valid(coup.source):
		sens = joueur.global_position - coup.source.global_position
		sens.y = 0.0
	return sens.normalized() if sens.length() >= 0.01 else Vector3.ZERO


# Le côté de l'ÉCRAN d'où vient le coup : on regarde où la caméra dessine le héros, et un point
# à 1 m de lui vers le frappeur. Vector2.ZERO = partout pareil.
func _cote_de_l_ecran(sens: Vector3) -> Vector2:
	var camera := get_viewport().get_camera_3d()
	if camera == null or sens == Vector3.ZERO:
		return Vector2.ZERO
	var heros := camera.unproject_position(joueur.global_position)
	var frappeur := camera.unproject_position(joueur.global_position - sens)
	return (frappeur - heros).normalized()
