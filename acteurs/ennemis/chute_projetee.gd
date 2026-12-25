# chute_projetee.gd
# La CHUTE d'un ennemi projeté (étape 457, demande du 22/12/2026 : « rend plus dramatique la chute
# des ennemis lorsqu'ils sont projetés »). Un dessin seulement : c'est ProjectionEnnemi qui le
# déplace, et qui avance cette chute à chaque pas.
# 1. VOL : il décolle dans un nuage de poussière et TOURNOIE en l'air (un ou deux tours complets
#    s'il vole loin ; un très gros ennemi bascule d'un bloc).
#    MUR : s'il s'écrase contre un mur, il s'y plaque, la poussière jaillit, et il glisse en bas.
# 2. L'IMPACT : il s'écrase sur le dos (une bête à quatre pattes : sur le flanc), l'écran tremble,
#    la poussière jaillit en couronne et le sol se FISSURE (ImpactChute).
# 3. REBOND : il rebondit une fois, puis reste AU_SOL un court instant.
# 4. RELEVE : il se relève. (Vaincu : il ne se relève pas ; son corps disparaît ensuite.)
# Étape 520 (demande du 24/12/2026) : un ennemi ÉTOURDI tombe à terre lui aussi : il BASCULE sur
# place (tomber()), et reste couché tant que dure son étourdissement. Projeté puis étourdi, pareil.
# « tenu » : le héros le garde au sol (Coup de grâce de l'épée, Foo fighter du Taijutsu).
# Étape 547 : tant qu'il n'est pas debout, il est encore « à terre » ; visé par le Coup de grâce
# pendant qu'il se relève (ou juste après), il retombe à la renverse (recoucher()).
# Étape 555 : le héros le PORTE (porter(), le Lotus du Taijutsu) : il le place lui-même à chaque
# pas (hauteur, tête en bas, vrille). Lâché en route (lacher()), il retombe.
# Le dessin de l'ennemi (son modèle 3D, sinon sa forme simple) est rangé dans un nœud « pivot » :
# c'est lui qu'on penche et qu'on soulève. Les autres animations de l'ennemi (recul des coups,
# flottement d'un fantôme...) continuent à l'intérieur, sans se gêner.
class_name ChuteProjetee
extends RefCounted

enum Phase { VOL, MUR, REBOND, AU_SOL, RELEVE, FINIE, BASCULE, PORTE }

const NOM_PIVOT: String = "PivotChute"
const SCENE_IMPACT: PackedScene = preload("res://acteurs/effets/sorts/impact_chute.tscn")
## Part du vol passée en l'air ; il finit en glissant sur le dos.
const PART_EN_L_AIR: float = 0.88
const DUREE_MUR: float = 0.26
## Porté par le héros : sans nouvelles de lui depuis ce temps (s), il retombe.
const ATTENTE_PORTE: float = 0.15
const DUREE_REBOND: float = 0.26
## (0,2 s avant l'étape 520 : le héros a le temps de le frapper à terre, voir le Coup de grâce.)
const DUREE_AU_SOL: float = 0.5
## Étourdi : le temps (s) de sa chute sur place, et la force de l'impact.
const DUREE_BASCULE: float = 0.3
const FORCE_BASCULE: float = 0.35
const DUREE_RELEVE: float = 0.34
## Le temps (s) où il reste sonné après l'impact : il ne peut pas frapper couché.
const SONNE_APRES_VOL: float = DUREE_REBOND + DUREE_AU_SOL + DUREE_RELEVE * 0.5
## Il fait un tour complet s'il vole au moins à cette distance (m), deux à celle-là.
const DISTANCE_UN_TOUR: float = 2.5
const DISTANCE_DEUX_TOURS: float = 7.5
## Un corps dont le milieu est plus haut que ça (m) est « gros » : il lui faut plus loin.
const MILIEU_GROS: float = 1.35
const DISTANCE_UN_TOUR_GROS: float = 6.0
## Le rebond : cette part de la hauteur du vol, et un petit coup de reins (radians).
const PART_REBOND: float = 0.2
const ANGLE_REBOND: float = 0.35
## La secousse de l'écran : à l'impact d'un vol de 8 m, et contre un mur.
const SECOUSSE_IMPACT: float = 0.4
const SECOUSSE_MUR: float = 0.32
const DISTANCE_FORTE: float = 8.0
## L'image de l'animation « touché » gardée tant qu'il vole ou qu'il est couché.
const PART_POSE: float = 0.35
const DUREE_POSE: float = 0.4
## Beaucoup d'ennemis projetés à la fois : au-delà de tant d'effets à l'écran, plus de nuage au
## départ, puis plus d'impact non plus (les autres effets du jeu gardent leur place).
const EFFETS_MAX_DEPART: int = 5
const EFFETS_MAX_IMPACT: int = 10

var ennemi: Ennemi = null
var phase: Phase = Phase.FINIE
# Le temps (s) passé dans la phase en cours, et la durée du vol en l'air.
var temps: float = 0.0
var duree_vol: float = 0.5
var hauteur: float = 1.0
var distance: float = 4.0
var sens: Vector3 = Vector3.FORWARD
var vaincu: bool = false
# Le temps (s) où le héros le garde encore à terre.
var tenu: float = 0.0

var _pivot: Node3D = null
# La hauteur (m) du milieu de son corps debout, et celle de son milieu une fois couché.
var _milieu: float = 0.9
var _milieu_couche: float = 0.4
# La pose : tour vers l'arrière et sur le flanc (radians), hauteur (m), part « couché » (0 à 1),
# et sa rotation de toupie (radians, seulement quand le héros le porte).
var _vrille: float = 0.0
var _angle: float = 0.0
var _flanc: float = 0.0
var _levee: float = 0.0
var _couche: float = 0.0
# La même au début de la phase, et l'angle et le flanc visés à l'arrivée.
var _depart: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _angle_vise: float = 0.0
var _flanc_vise: float = 0.0
# Vrai : l'animation « touché » est figée pour cette chute.
var _pose_tenue: bool = false


func _init(cible: Ennemi) -> void:
	ennemi = cible


# L'ennemi part : « duree » (s) est le temps de tout son trajet au sol.
func commencer(nouveau_sens: Vector3, nouvelle_distance: float, duree: float, saut: float,
		deja_vaincu: bool) -> void:
	sens = nouveau_sens
	distance = nouvelle_distance
	hauteur = saut
	duree_vol = duree * PART_EN_L_AIR
	vaincu = deja_vaincu
	_preparer_le_pivot()
	# Reprojeté en pleine chute : il repart de la pose où il est (moins les tours déjà faits).
	_angle = fposmod(_angle, TAU)
	_choisir_l_arrivee()
	_entrer(Phase.VOL)
	_pose_tenue = false
	if vaincu:
		_finir_sa_mort_en_vol()
	if EffetPonctuel.nombre_actifs < EFFETS_MAX_DEPART:
		_poser_l_effet(ennemi.global_position, 0.75)


# Étourdi : il bascule en arrière, sur place (il ne vole pas). Déjà par terre : il y reste.
func tomber(nouveau_sens: Vector3) -> void:
	if phase != Phase.FINIE and phase != Phase.RELEVE:
		return
	sens = nouveau_sens
	distance = 0.0
	hauteur = 0.5
	vaincu = false
	_preparer_le_pivot()
	_angle = fposmod(_angle, TAU)
	_choisir_l_arrivee()
	_entrer(Phase.BASCULE)
	_pose_tenue = false


# Il se relevait, ou venait de se relever : il retombe à la renverse, comme il était tombé.
func recoucher() -> void:
	if not vaincu:
		tomber(sens)


# Le héros le porte : « levee » (m) au-dessus du sol, basculé de « angle » vers « vers » (PI = la
# tête en bas), et tourné sur lui-même de « vrille ». À rappeler à chaque pas.
func porter(vers: Vector3, levee: float, angle: float, vrille: float) -> void:
	if vaincu:
		return
	if phase != Phase.PORTE:
		sens = vers
		distance = 0.0
		hauteur = 0.5
		_preparer_le_pivot()
		_choisir_l_arrivee()
		_entrer(Phase.PORTE)
		_pose_tenue = false
	temps = 0.0
	_flanc = 0.0
	_couche = 0.0
	_levee = levee
	_angle = angle
	_vrille = vrille


# Le héros le lâche en plein vol : il retombe.
func lacher() -> void:
	if phase == Phase.PORTE:
		_vrille = 0.0
		_entrer(Phase.MUR)


# Plaqué au sol sur-le-champ, en plein vol ou en se relevant (le Coup de grâce le cloue par terre).
func plaquer() -> void:
	if phase in [Phase.VOL, Phase.MUR, Phase.BASCULE, Phase.RELEVE, Phase.PORTE]:
		_s_ecraser(FORCE_BASCULE)


# Le temps (s) avant qu'il touche le sol (0 : il y est déjà, ou il est debout).
func temps_avant_le_sol() -> float:
	match phase:
		Phase.VOL:
			return maxf(duree_vol - temps, 0.0)
		Phase.MUR:
			return maxf(DUREE_MUR - temps, 0.0)
		Phase.BASCULE:
			return maxf(DUREE_BASCULE - temps, 0.0)
	return 0.0


# Est-il à terre (couché, ou pas encore debout) ? C'est là que le Coup de grâce peut le frapper.
func est_a_terre() -> bool:
	match phase:
		Phase.REBOND, Phase.AU_SOL, Phase.RELEVE:
			return true
		Phase.BASCULE:
			return temps >= DUREE_BASCULE * 0.6
	return false


# Un pas de temps. Renvoie vrai quand la chute est finie.
func avancer(delta: float) -> bool:
	if phase == Phase.FINIE:
		return true
	if not vaincu and ennemi.etat == Ennemi.Etat.MORT:
		_mourir_en_route()
	temps += delta
	tenu = maxf(tenu - delta, 0.0)
	match phase:
		Phase.PORTE:
			_tenir_la_pose()
			if temps > ATTENTE_PORTE:
				lacher()
		Phase.BASCULE:
			_basculer(clampf(temps / DUREE_BASCULE, 0.0, 1.0))
			if temps >= DUREE_BASCULE:
				_s_ecraser(FORCE_BASCULE)
		Phase.VOL:
			_voler(clampf(temps / duree_vol, 0.0, 1.0))
			if temps >= duree_vol:
				_s_ecraser(clampf(distance / DISTANCE_FORTE, 0.35, 1.0))
		Phase.MUR:
			_glisser_du_mur(clampf(temps / DUREE_MUR, 0.0, 1.0))
			if temps >= DUREE_MUR:
				_s_ecraser(0.4)
		Phase.REBOND:
			_rebondir(clampf(temps / DUREE_REBOND, 0.0, 1.0))
			if temps >= DUREE_REBOND:
				_entrer(Phase.AU_SOL)
		Phase.AU_SOL:
			if vaincu and temps >= DUREE_AU_SOL:
				# Vaincu : il reste couché (son corps rétrécit ensuite).
				_entrer(Phase.FINIE)
			elif temps >= DUREE_AU_SOL and not _reste_couche():
				_entrer(Phase.RELEVE)
			else:
				_tenir_la_pose()
		Phase.RELEVE:
			_se_relever(clampf(temps / DUREE_RELEVE, 0.0, 1.0))
			if temps >= DUREE_RELEVE:
				remettre_debout()
	_poser()
	return phase == Phase.FINIE


# Il vient de heurter un mur en plein vol : il s'y écrase, puis glisse en bas.
func heurter_un_mur() -> void:
	if phase != Phase.VOL:
		return
	_entrer(Phase.MUR)
	var lieu := ennemi.global_position + sens * 0.45 + Vector3.UP * (_milieu + _levee)
	_poser_l_effet(lieu, 0.9)
	Ressenti.secouer(SECOUSSE_MUR)


# Tout de suite debout, à sa place (son vol est arrêté net, ou sa chute est finie).
func remettre_debout() -> void:
	phase = Phase.FINIE
	_vrille = 0.0
	_angle = 0.0
	_flanc = 0.0
	_levee = 0.0
	_couche = 0.0
	if is_instance_valid(_pivot):
		_pivot.transform = Transform3D.IDENTITY


# --- Les phases -------------------------------------------------------------------------

func _entrer(nouvelle: Phase) -> void:
	phase = nouvelle
	temps = 0.0
	_depart = [_angle, _flanc, _levee, _couche]


# Combien de tours, et comment il retombe : sur le dos, sur le flanc (à quatre pattes), ou debout
# si l'animation de sa mort le couche déjà.
func _choisir_l_arrivee() -> void:
	var gros := _milieu > MILIEU_GROS
	var tours := 0
	if distance >= (DISTANCE_UN_TOUR_GROS if gros else DISTANCE_UN_TOUR):
		tours = 2 if distance >= DISTANCE_DEUX_TOURS and not gros else 1
	var fiche := ennemi.modele if ennemi.modele_anime != null else null
	_flanc_vise = 0.0
	_angle_vise = TAU * tours
	if vaincu and fiche != null and not fiche.anim_mort.is_empty():
		return
	if fiche != null and fiche.quatre_pattes:
		_flanc_vise = PI / 2.0
	else:
		_angle_vise += PI / 2.0


# Couché à l'arrivée ? (faux si l'animation de sa mort s'en charge)
func _finit_couche() -> bool:
	return _flanc_vise > 0.0 or fposmod(_angle_vise, TAU) > 0.1


func _voler(t: float) -> void:
	# Il tourne très vite au début, puis un peu moins.
	var tour := 1.0 - pow(1.0 - t, 1.35)
	_angle = lerpf(_depart[0], _angle_vise, tour)
	_flanc = lerpf(_depart[1], _flanc_vise, smoothstep(0.4, 1.0, t))
	# Une parabole : 0 au départ, « hauteur » au milieu, 0 à l'arrivée.
	_levee = 4.0 * hauteur * t * (1.0 - t) + _depart[2] * (1.0 - t)
	_couche = lerpf(_depart[3], 1.0 if _finit_couche() else 0.0, smoothstep(0.7, 1.0, t))
	_tenir_la_pose()


# Étourdi : il part en arrière d'un bloc, de plus en plus vite.
func _basculer(t: float) -> void:
	var chute := t * t
	var fin := _depart[0] + wrapf(_angle_vise - _depart[0], -PI, PI)
	_angle = lerpf(_depart[0], fin, chute)
	_flanc = lerpf(_depart[1], _flanc_vise, chute)
	_levee = _depart[2] * (1.0 - chute)
	_couche = lerpf(_depart[3], 1.0 if _finit_couche() else 0.0, chute)
	_tenir_la_pose()


# Il reste couché : le héros le tient, ou il est encore étourdi (il se relève juste à temps).
func _reste_couche() -> bool:
	return tenu > 0.0 or ProjectionEnnemi.etourdi_restant(ennemi) > DUREE_RELEVE * 0.7


# Plaqué contre le mur, il glisse de plus en plus vite, et finit au sol.
func _glisser_du_mur(t: float) -> void:
	var chute := t * t
	# Il ne finit pas ses tours : il retombe par le plus court chemin.
	var fin := _depart[0] + wrapf(_angle_vise - _depart[0], -PI, PI)
	_angle = lerpf(_depart[0], fin, chute)
	_flanc = lerpf(_depart[1], _flanc_vise, chute)
	_levee = _depart[2] * (1.0 - chute)
	_couche = lerpf(_depart[3], 1.0 if _finit_couche() else 0.0, chute)
	_tenir_la_pose()


func _s_ecraser(force: float) -> void:
	_vrille = 0.0
	_angle = _angle_vise
	_flanc = _flanc_vise
	_levee = 0.0
	_couche = 1.0 if _finit_couche() else 0.0
	_entrer(Phase.REBOND)
	# Plus il est gros, plus l'impact est large.
	var taille := lerpf(1.0, 1.7, force) * clampf(_milieu / 0.9, 0.8, 1.8)
	_poser_l_effet(ennemi.global_position, taille)
	Ressenti.secouer(SECOUSSE_IMPACT * force)


func _rebondir(t: float) -> void:
	var bond := sin(PI * t)
	_levee = maxf(hauteur * PART_REBOND, 0.15) * bond
	if _finit_couche():
		_angle = _angle_vise - (ANGLE_REBOND * bond if _flanc_vise <= 0.0 else 0.0)
		_flanc = _flanc_vise - (ANGLE_REBOND * bond if _flanc_vise > 0.0 else 0.0)
	_tenir_la_pose()


func _se_relever(t: float) -> void:
	var doux := smoothstep(0.0, 1.0, t)
	# Debout = un nombre entier de tours : le plus proche, vers l'avant.
	var debout := TAU * floorf((_depart[0] + 0.1) / TAU)
	_angle = lerpf(_depart[0], debout, doux)
	_flanc = lerpf(_depart[1], 0.0, doux)
	_levee = 0.0
	_couche = lerpf(_depart[3], 0.0, doux)


# --- La mort en vol ---------------------------------------------------------------------

# Vaincu pendant sa chute (ex. par une épée de Damoclès) : il ne se relèvera pas.
func _mourir_en_route() -> void:
	vaincu = true
	_choisir_l_arrivee()
	if phase == Phase.VOL:
		# On garde la pose du moment : il la quitte en douceur jusqu'à l'arrivée.
		var reste := maxf(duree_vol - temps, 0.12)
		_entrer(Phase.VOL)
		duree_vol = reste
		hauteur *= 0.4
		_finir_sa_mort_en_vol()
	elif phase == Phase.PORTE:
		lacher()
	elif phase != Phase.MUR and not _finit_couche():
		# Couché : l'animation de sa mort part de la position debout, le pivot l'y ramène.
		_entrer(Phase.RELEVE)


# Son animation de mort (il s'effondre) doit être presque finie quand il touche le sol.
func _finir_sa_mort_en_vol() -> void:
	var anime := ennemi.modele_anime
	if anime == null or anime.lecteur == null or not anime.a_l_animation(anime.description.anim_mort):
		return
	var longueur := anime.lecteur.get_animation(anime.description.anim_mort).length
	anime.lecteur.speed_scale = clampf(longueur * 0.9 / maxf(duree_vol, 0.1), 1.0, 4.0)


# --- Le dessin --------------------------------------------------------------------------

# Range le dessin de l'ennemi dans le pivot (la 1re fois), et mesure son corps.
func _preparer_le_pivot() -> void:
	if is_instance_valid(_pivot):
		return
	var corps := ennemi.corps
	var centre := corps.global_transform * corps.get_aabb().get_center()
	_milieu = clampf(centre.y - ennemi.global_position.y, 0.35, 2.6)
	var a_plat := 0.62 if ennemi.modele_anime != null and ennemi.modele.quatre_pattes else 0.45
	_milieu_couche = clampf(_milieu * a_plat, 0.2, 0.9)
	_pivot = Node3D.new()
	_pivot.name = NOM_PIVOT
	ennemi.add_child(_pivot)
	# (Faux : on garde sa place par rapport à son parent, qui est au même endroit.)
	corps.reparent(_pivot, false)
	if ennemi.modele_anime != null:
		ennemi.modele_anime.reparent(_pivot, false)


# L'animation « touché », figée : les bras et les jambes suivent.
func _tenir_la_pose() -> void:
	var anime := ennemi.modele_anime
	if anime == null or vaincu:
		return
	var nom := anime.description.anim_touche
	# (On ne la refait que si une autre animation l'a remplacée, ou si elle va se finir.)
	if not _pose_tenue or anime.action != nom or anime.temps_action < 0.1:
		anime.figer(nom, PART_POSE, DUREE_POSE)
		_pose_tenue = true


# Tourne le pivot autour du milieu du corps, et le soulève (ou l'abaisse, une fois couché).
func _poser() -> void:
	if not is_instance_valid(_pivot) or phase == Phase.FINIE:
		return
	# L'axe de côté : tourner autour fait basculer le haut du corps vers « sens ».
	var axe_monde := Vector3.UP.cross(sens)
	var axe := (ennemi.global_transform.basis.inverse() * axe_monde).normalized()
	var base := Basis(Vector3.UP, _vrille) * Basis(axe, _angle) * Basis(Vector3.BACK, _flanc)
	var centre := Vector3(0.0, _milieu, 0.0)
	var haut := _levee + (_milieu_couche - _milieu) * _couche
	_pivot.transform = Transform3D(base, centre + Vector3.UP * haut - base * centre)


func _poser_l_effet(lieu: Vector3, taille: float) -> void:
	if EffetPonctuel.nombre_actifs >= EFFETS_MAX_IMPACT:
		return
	EffetPonctuel.creer(SCENE_IMPACT, ennemi.get_parent(), lieu, taille,
		ImpactChute.couleur_du_sol(ennemi))
