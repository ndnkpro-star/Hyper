# projection_joueur.gd
# Les attaques de POUSSÉE des ennemis (étape 295, demande du 18/12/2026) : un coup d'une attaque
# « poussee » (Attaque.poussee) projette le héros 6 m en arrière, en ligne droite (ou plus loin :
# Attaque.distance_poussee, étape 414 : 12 m pour la Ruée d'orage du Marché noir).
# - Sans obstacle : il encaisse debout, glisse sur ses pieds, ralentit et se rattrape, une main au
#   sol (ni chute, ni étourdissement).
# - Étape 633 (atelier 3D) : une grosse charge (Attaque.poussee_au_sol : le Destrier, la Tour en
#   char, la pichenette des Deux Mains, la Ruée d'orage du Marché noir) le fait ROULER au sol en
#   travers du chemin, puis il se relève (0,4 s de plus). De la poussière montre d'où il vient
#   (PoussiereProjection).
# - S'il heurte un obstacle qu'il ne peut pas traverser (mur, pilier, rocher... mais PAS un
#   ennemi) : il s'écrase dos au mur, tombe en avant à plat ventre (animation d'EXACTEMENT 0,5 s),
#   reste un instant au sol puis se relève : il est étourdi 1 s en tout depuis le choc.
# Du coup reçu jusqu'au relevé, il est INTOUCHABLE et ne peut rien faire (ni marcher, ni
# attaquer, ni rouler, ni lancer de sort).
# Le héros garde un ProjectionJoueur (Joueur.projection) le temps de la projection. Un coéquipier
# vu en coop (Coequipier) en garde un aussi, pour rejouer la même pose (sans la physique).
class_name ProjectionJoueur
extends RefCounted

enum Phase { VOL, CHOC, AU_SOL, RELEVE, ROULE, SE_RELEVE, ROULE_LOIN }

## Distance (m) de la projection par défaut, en ligne droite.
const DISTANCE: float = 6.0
## Durée (s) du vol de 6 m : il part très vite et ralentit jusqu'à l'arrêt, au bout des 6 m.
## Un vol plus long dure plus (× racine du rapport des distances : 12 m ≈ 1 s).
const DUREE_VOL: float = 0.7
## Les animations de l'atelier 3D : il encaisse debout (0,7 s : tout le vol) ; il roule, puis se
## relève (12 images de plus, sur place). Au-delà de LOIN mètres, la version longue.
const ANIM_DEBOUT: String = "Projete_Debout"
const ANIM_ROULE: String = "Projete_Roule"
const ANIM_ROULE_LOIN: String = "Projete_Roule_Loin"
const LOIN: float = 9.0
const DUREE_SE_RELEVER: float = 0.4
## Quand il touche le sol, en parts du vol : ses rebonds. Puis la réception, un poing au sol (s).
const REBONDS: Array[float] = [0.24, 0.52, 0.71]
const REBONDS_LOIN: Array[float] = [0.17, 0.4, 0.6, 0.77]
const RECEPTION: float = 0.167
## Part du vol passée en l'air (ensuite, il glisse sur ses pieds).
const PART_EN_L_AIR: float = 0.55
## Hauteur (m) du bond en arrière, et inclinaison (radians) vers l'arrière, jambes devant.
const HAUTEUR_VOL: float = 0.45
const PENCHE_VOL: float = 0.6
## Pendant le vol, il pivote autour des hanches (à tant de m du sol).
const HAUTEUR_HANCHES: float = 0.9
## Le choc contre le mur puis la chute : EXACTEMENT 0,5 s (demande de la personne).
const DUREE_CHOC: float = 0.5
## Dans ces 0,5 s : plaqué dos au mur (jusqu'à 0,1 s), chute en avant (jusqu'à 0,42 s),
## puis un petit rebond.
const FIN_PLAQUE: float = 0.1
const FIN_CHUTE: float = 0.42
const REBOND: float = 0.12
## Couché à plat ventre : le héros a une grosse tête (style chibi), qui touche le sol avant son
## ventre. Il bascule donc de 72° (pas 90°) et il est soulevé de 0,23 m : rien ne passe sous le sol
## (mesuré sur le chevalier avec l'outil de l'atelier 3D). Bras tendus devant lui, au-dessus de la
## tête : l'image « Cheer » (bras levés) prise à 40 %.
const ANGLE_A_PLAT: float = 1.26
const LEVEE_A_PLAT: float = 0.23
const ANIM_A_PLAT: String = "Cheer"
const PART_ANIM_A_PLAT: float = 0.4
## Étourdi 1 s en tout depuis le choc : la chute, un instant au sol, puis il se relève.
const DUREE_ETOURDI: float = 1.0
const DUREE_AU_SOL: float = 0.2
const DUREE_RELEVE: float = DUREE_ETOURDI - DUREE_CHOC - DUREE_AU_SOL
## L'image de l'animation « touché » montrée au choc contre le mur (0 = début, 1 = fin).
const PART_POSE_CHOC: float = 0.3
## Une image d'animation figée est gardée tant de secondes (redemandée à chaque image) : quand la
## projection finit, le modèle reprend tout seul ses animations.
const TENUE_IMAGE: float = 0.05
## Un contact compte comme un MUR si on fonce dedans (pas s'il est seulement frôlé de côté).
const FACE_AU_MUR: float = -0.3
const SECOUSSE_CHOC: float = 0.35
const COULEUR_POUSSIERE: Color = Color(0.78, 0.74, 0.66)
const COULEUR_TEXTE: Color = Color(1.0, 0.86, 0.4)
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")
## Salle d'essai : bouton « Poussée : oui » du menu des outils (méta posée sur le héros) :
## TOUS les coups des ennemis poussent le héros.
const META_ESSAI: StringName = &"poussee_essai"

var phase: Phase = Phase.VOL
# Le temps (s) passé dans la phase en cours.
var temps: float = 0.0
# Le sens de la projection (à plat, de l'attaquant vers le héros).
var sens: Vector3 = Vector3.ZERO
# La hauteur du héros au moment du choc (il retombe de là).
var levee_au_choc: float = 0.0
# La phase déjà montrée sur le modèle (pour lancer l'animation qui va avec, une seule fois).
var phase_posee: int = -1
# La longueur (m) et la durée (s) de CE vol (voir Attaque.distance_poussee).
var distance: float = DISTANCE
var duree_vol: float = DUREE_VOL
# La poussière sous ses pieds.
var poussiere: PoussiereProjection = null
# Son corps est-il posé par une animation de l'atelier 3D ? (elle le lève elle-même)
var geste_atelier: bool = false


# Ce coup pousse-t-il le héros ? (une attaque de poussée, ou le bouton d'essai de la salle d'essai)
static func est_une_poussee(joueur: Joueur, coup: Coup) -> bool:
	return coup.poussee or int(joueur.get_meta(META_ESSAI, 0)) > 0


# Le héros est projeté par ce coup : il lâche tout ce qu'il faisait et part en arrière.
static func commencer(joueur: Joueur, coup: Coup) -> ProjectionJoueur:
	var projection := ProjectionJoueur.new()
	var sens_du_coup := Vector3(coup.direction.x, 0.0, coup.direction.z)
	if sens_du_coup.length() < 0.01:
		# Sans sens connu : il part en arrière (dans son dos).
		sens_du_coup = -joueur.direction_regard()
		sens_du_coup.y = 0.0
	projection.sens = sens_du_coup.normalized()
	if coup.distance_poussee > 0.0:
		projection.distance = coup.distance_poussee
		projection.duree_vol = DUREE_VOL * sqrt(projection.distance / DISTANCE)
	joueur.roulade.arreter()
	joueur.combat.interrompre()
	joueur.elan = Vector3.ZERO
	joueur.recul = Vector3.ZERO
	joueur.marche_glissee = Vector3.ZERO
	# La roulade coupée ne doit pas couper l'animation de la projection (voir Joueur._animer_modele).
	joueur.roulait = false
	# Il fait face à celui qui l'a frappé : il part à reculons.
	joueur.rotation.y = atan2(projection.sens.x, projection.sens.z)
	# Une grosse charge : il roule au sol au lieu d'encaisser debout.
	if coup.poussee_au_sol or int(joueur.get_meta(META_ESSAI, 0)) == 2:
		projection.phase = Phase.ROULE
	projection.poser_la_poussiere(joueur)
	# (les coéquipiers ne connaissent pas la distance : un numéro à part leur dit « loin »)
	var roule_loin := projection.phase == Phase.ROULE and projection.distance > LOIN
	joueur.projete.emit(Phase.ROULE_LOIN if roule_loin else projection.phase)
	return projection


# Pour un coéquipier vu en coop : la projection reprend à cette phase (VOL ou CHOC).
static func vue_de_loin(ancienne: ProjectionJoueur, nouvelle_phase: int,
		qui: Node3D = null) -> ProjectionJoueur:
	var projection := ancienne
	if projection == null or nouvelle_phase in [Phase.VOL, Phase.ROULE, Phase.ROULE_LOIN]:
		projection = ProjectionJoueur.new()
		if nouvelle_phase == Phase.ROULE_LOIN:
			projection.distance = DISTANCE * 2.0
			projection.duree_vol = DUREE_VOL * sqrt(2.0)
		if nouvelle_phase in [Phase.ROULE, Phase.ROULE_LOIN]:
			projection.phase = Phase.ROULE
		if nouvelle_phase != Phase.CHOC:
			projection.poser_la_poussiere(qui)
	if nouvelle_phase == Phase.CHOC:
		projection.levee_au_choc = 0.0
		if projection.en_vol() and not projection.geste_atelier:
			projection.levee_au_choc = projection._pose().z
		projection.phase = Phase.CHOC
		projection.temps = 0.0
		projection.arreter_la_poussiere()
	return projection


# La vitesse du héros pendant ce pas de physique (avant move_and_slide) : il ralentit de façon
# régulière, de 2 × 6 / 0,7 ≈ 17 m/s jusqu'à 0, et parcourt ainsi exactement 6 m (ou sa distance).
func vitesse(delta: float) -> Vector3:
	if not en_vol():
		return Vector3.ZERO
	var depart := 2.0 * distance / duree_vol
	# La vitesse au milieu du pas : la distance parcourue tombe juste.
	var reste := 1.0 - (temps + delta / 2.0) / duree_vol
	return sens * depart * maxf(reste, 0.0)


# Après le move_and_slide du héros : a-t-il heurté un mur ? Le temps avance.
# Renvoie vrai quand la projection est finie (le héros reprend la main).
func apres_le_mouvement(joueur: Joueur, delta: float) -> bool:
	if en_vol() and _heurte_un_obstacle(joueur):
		_heurter(joueur)
		return false
	return avancer_le_temps(delta)


# Le temps avance (aussi pour un coéquipier vu en coop). Vrai quand c'est fini.
func avancer_le_temps(delta: float) -> bool:
	var avant := temps
	temps += delta
	match phase:
		Phase.VOL:
			# Pas de mur : il a glissé et s'est rattrapé, sans chute.
			if temps >= duree_vol:
				arreter_la_poussiere()
				return true
		Phase.ROULE:
			if temps >= duree_vol:
				phase = Phase.SE_RELEVE
				temps -= duree_vol
		Phase.SE_RELEVE:
			if avant < RECEPTION and temps >= RECEPTION:
				arreter_la_poussiere()
			return temps >= DUREE_SE_RELEVER
		Phase.CHOC:
			if temps >= DUREE_CHOC:
				phase = Phase.AU_SOL
				temps -= DUREE_CHOC
		Phase.AU_SOL:
			if temps >= DUREE_AU_SOL:
				phase = Phase.RELEVE
				temps -= DUREE_AU_SOL
		Phase.RELEVE:
			return temps >= DUREE_RELEVE
	return false


# Est-il en train d'avancer (debout ou en roulant) ?
func en_vol() -> bool:
	return phase == Phase.VOL or phase == Phase.ROULE


func poser_la_poussiere(qui: Node3D) -> void:
	poussiere = PoussiereProjection.creer(qui, distance, phase == Phase.ROULE)
	if poussiere == null or phase != Phase.ROULE:
		return
	var chocs: Array[float] = []
	for part in (REBONDS_LOIN if distance > LOIN else REBONDS):
		chocs.append(part * duree_vol)
	poussiere.annoncer_les_chocs(chocs)


func arreter_la_poussiere() -> void:
	if is_instance_valid(poussiere):
		poussiere.arreter()
	poussiere = null


# Il roule, puis se relève : l'image de l'animation est calée sur le chemin parcouru (0 à 1).
func _part_du_roule(longueur: float) -> float:
	if phase == Phase.ROULE:
		return (longueur - DUREE_SE_RELEVER) * temps / duree_vol / longueur
	return (longueur - DUREE_SE_RELEVER + temps) / longueur


# Pose le modèle (à chaque image) : l'animation qui va avec la phase, et son inclinaison.
func poser(anime: ModeleAnime) -> void:
	if anime == null:
		return
	# Les gestes de l'atelier 3D : ils penchent, couchent et relèvent déjà le héros eux-mêmes.
	var roule := ANIM_ROULE_LOIN if distance > LOIN else ANIM_ROULE
	if phase == Phase.VOL and anime.a_l_animation(ANIM_DEBOUT):
		geste_atelier = true
		if phase_posee != phase:
			anime.jouer_action(ANIM_DEBOUT, duree_vol)
			anime.pivoter_en_avant(0.0, 0.0)
		phase_posee = phase
		return
	if phase in [Phase.ROULE, Phase.SE_RELEVE] and anime.a_l_animation(roule):
		geste_atelier = true
		if phase_posee != phase:
			anime.pivoter_en_avant(0.0, 0.0)
		phase_posee = phase
		anime.figer(roule, _part_du_roule(anime.lecteur.get_animation(roule).length), TENUE_IMAGE)
		return
	if en_vol():
		if phase_posee != phase:
			anime.jouer_action(anime.description.anim_touche, duree_vol)
	else:
		# Choc, chute, au sol, relevé : on montre nous-mêmes l'image voulue, à chaque image.
		var image := _image_figee(anime.description.anim_touche)
		anime.figer(String(image[0]), float(image[1]), TENUE_IMAGE)
	phase_posee = phase
	var pose := _pose()
	anime.pivoter_en_avant(pose.x, pose.y, pose.z, false)


# Le héros fonce-t-il dans un obstacle ? Tout ce qui l'arrête compte (mur, pilier, rocher,
# coffre...), sauf un ennemi, le sol et un contact seulement frôlé de côté.
func _heurte_un_obstacle(joueur: Joueur) -> bool:
	for index in joueur.get_slide_collision_count():
		var contact := joueur.get_slide_collision(index)
		var normale := contact.get_normal()
		if absf(normale.y) > 0.5 or contact.get_collider() is Ennemi:
			continue
		if normale.dot(sens) < FACE_AU_MUR:
			return true
	return false


# Le choc contre le mur : tout s'arrête, l'écran tremble, un nuage de poussière, et la chute.
func _heurter(joueur: Joueur) -> void:
	arreter_la_poussiere()
	levee_au_choc = 0.0 if geste_atelier else _pose().z
	phase = Phase.CHOC
	temps = 0.0
	joueur.velocity = Vector3.ZERO
	Ressenti.secouer(SECOUSSE_CHOC)
	var dos := joueur.global_position + sens * 0.4 + Vector3.UP * 1.0
	EffetPonctuel.creer(SCENE_POUSSIERE, joueur.get_tree().current_scene, dos, 1.2, COULEUR_POUSSIERE)
	ChiffreDegats.afficher_texte(joueur, "Étourdi !", COULEUR_TEXTE)
	joueur.projete.emit(Phase.CHOC)


# La pose du modèle : Vector3(angle vers l'avant (radians), hauteur du pivot (m), levée (m)).
func _pose() -> Vector3:
	match phase:
		Phase.VOL, Phase.ROULE:
			var avancee := clampf(temps / duree_vol, 0.0, 1.0)
			var en_l_air := avancee / PART_EN_L_AIR
			var levee := HAUTEUR_VOL * sin(PI * en_l_air) if en_l_air < 1.0 else 0.0
			# Il se penche en arrière d'un coup (1/8 du vol), puis se redresse en ralentissant.
			var penche := -PENCHE_VOL * minf(avancee * 8.0, 1.0) * (1.0 - avancee)
			return Vector3(penche, HAUTEUR_HANCHES, levee)
		Phase.CHOC:
			return _pose_du_choc()
		Phase.AU_SOL:
			return Vector3(ANGLE_A_PLAT, 0.0, LEVEE_A_PLAT)
		Phase.RELEVE:
			var avancee := clampf(temps / DUREE_RELEVE, 0.0, 1.0)
			var angle := ANGLE_A_PLAT * (1.0 - avancee) * (1.0 - avancee)
			return Vector3(angle, 0.0, _levee_couche(angle))
	return Vector3.ZERO


# Plus il est penché, plus il est soulevé (LEVEE_A_PLAT une fois couché).
static func _levee_couche(angle: float) -> float:
	return LEVEE_A_PLAT * clampf(sin(angle) / sin(ANGLE_A_PLAT), 0.0, 1.0)


# L'image de l'animation à montrer après le choc : [nom, part (0 à 1)].
# Plaqué au mur : l'image « touché » du choc. Pendant la chute : la fin de l'animation « touché »
# (il revient droit), puis il lève les bras (« Cheer ») et finit bras tendus devant lui, au sol.
# En se relevant, il baisse les bras (l'épée ne passe pas sous le sol).
func _image_figee(anim_touche: String) -> Array:
	if phase == Phase.CHOC and temps < FIN_CHUTE:
		var chute := clampf((temps - FIN_PLAQUE) / (FIN_CHUTE - FIN_PLAQUE), 0.0, 1.0)
		if chute < 0.5:
			return [anim_touche, lerpf(PART_POSE_CHOC, 1.0, chute * 2.0)]
		return [ANIM_A_PLAT, PART_ANIM_A_PLAT * (chute - 0.5) * 2.0]
	if phase == Phase.RELEVE:
		var releve := clampf(temps / DUREE_RELEVE, 0.0, 1.0)
		return [ANIM_A_PLAT, PART_ANIM_A_PLAT * (1.0 - releve)]
	return [ANIM_A_PLAT, PART_ANIM_A_PLAT]


# Les 0,5 s du choc : plaqué dos au mur (il retombe sur ses pieds), puis il bascule en avant de
# plus en plus vite (comme une chute) autour de ses pieds, à plat ventre, et rebondit un peu.
func _pose_du_choc() -> Vector3:
	if temps < FIN_PLAQUE:
		var plaque := temps / FIN_PLAQUE
		return Vector3(0.0, 0.0, levee_au_choc * (1.0 - plaque))
	if temps < FIN_CHUTE:
		var chute := (temps - FIN_PLAQUE) / (FIN_CHUTE - FIN_PLAQUE)
		var penche := ANGLE_A_PLAT * chute * chute
		return Vector3(penche, 0.0, _levee_couche(penche))
	var rebond := clampf((temps - FIN_CHUTE) / (DUREE_CHOC - FIN_CHUTE), 0.0, 1.0)
	var angle := ANGLE_A_PLAT - REBOND * sin(PI * rebond)
	return Vector3(angle, 0.0, _levee_couche(angle))
