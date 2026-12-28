# the_loved.gd
# THE LOVED (carte de l'élément Ébullition, étape 403) : un gros ours rose gardien, allié du
# héros. Il arrive dès qu'on prend la carte (AppelCompagnon), reste jusqu'à sa mort,
# et revient tout seul 30 s après. Étape 581 : il COURT là où il y a le plus d'ennemis, pour que ce
# soit lui qu'ils attaquent. Toutes les 15 s, dès qu'il est au milieu d'eux :
# 1. CHARME (4 s) : tous les ennemis à moins de 16 m sont charmés (Provocation : 2 fois plus lents,
#    ils marchent jusqu'à lui et ne visent que lui), et il ne prend que la moitié des dégâts
#    (bulle rose autour de lui) ;
# 2. ZONE DE SOIN (6 s) : il pose autour de lui un disque de 3 m de diamètre (ZoneSoinAmour) :
#    chaque seconde, le héros et ses alliés qui sont dedans regagnent 30 PV. Il y reste.
# Sans ennemi, il suit le héros, à pied (étape 404 : jamais de téléportation, même loin).
# À SA MORT : la petite scène de l'Ébullition, puis il explose (DernierBattement : 3 fois les PV max
# du héros, à 6 m).
# Tous ses réglages sont dans sa carte (AmeliorationTheLoved).
# Étape 425 : son modèle de l'atelier 3D (the_loved.glb : ours de 2,5 m, cœur sur le ventre,
# petites ailes, auréole) : Idle, Walking_A / Running_A, Cheer (provocation), Spellcast_Long
# (zone de soin), Hit_A, Death_A. Plus grand : collision, bulle et barre de vie suivent.
# Étape 428 : THE LOVED 2 (même classe, carte the_loved_2.tres) : zone de soin 2 fois plus large,
# et une canalisation de 3 s sur le héros tous les 200 dégâts encaissés (CanalisationLoved).
class_name TheLoved
extends CompagnonAmour

enum Etat { SUIVI, PROVOCATION, SOIN }

const COULEUR_CORPS: Color = Color(0.9, 0.36, 0.52)
const COULEUR_PEAU: Color = Color(1.0, 0.86, 0.76)
const COULEUR_BOUCLIER: Color = Color(1.0, 0.3, 0.45)
const COULEUR_OR: Color = Color(1.0, 0.85, 0.35)
const COULEUR_BULLE: Color = Color(1.0, 0.45, 0.65, 0.28)
const COULEUR_PROVOQUES: Color = Color(1.0, 0.5, 0.72)
const INTERVALLE_RAPPEL: float = 1.0
const DUREE_ONDE: float = 0.45
# Où il y a le plus d'ennemis : recalculé toutes les INTERVALLE_FOULE s ; deux ennemis à moins de
# RAYON_FOULE m l'un de l'autre sont dans le même groupe ; un boss compte pour POIDS_BOSS ennemis.
const INTERVALLE_FOULE: float = 0.4
const RAYON_FOULE: float = 6.0
const POIDS_BOSS: float = 3.0
# Il est « au milieu d'eux » à cette distance (m) ; au bout d'ATTENTE_MAX s de course, il charme
# d'où il est.
const DISTANCE_AU_MILIEU: float = 2.5
const ATTENTE_MAX: float = 3.0
# Avec son modèle (2,5 m, 2,78 m avec l'auréole) : sa collision, sa bulle et sa barre de vie.
const TAILLE_CORPS_MODELE: Vector2 = Vector2(0.7, 2.5)
const HAUTEUR_BARRE_MODELE: float = 3.0
const RAYON_BULLE_MODELE: float = 1.7
const CENTRE_BULLE_MODELE: float = 1.3
const RAYON_BULLE: float = 0.95
const CENTRE_BULLE: float = 0.8

# Vrai pendant sa provocation (lu par Provocation.est_provoque()).
var provoque: bool = false
var etat: Etat = Etat.SUIVI
var temps_etat: float = 0.0
# Secondes avant la prochaine provocation (la 1re : dès qu'un ennemi est proche).
var avant_cycle: float = 0.0
var avant_rappel: float = 0.0
var temps_total: float = 0.0
var bulle: MeshInstance3D
var onde: MeshInstance3D
var temps_onde: float = -1.0
var foule: Vector3
var avant_foule: float = 0.0
var temps_de_course: float = 0.0
# La canalisation de The Loved 2 (rien tant que sa carte ne la règle pas).
var canalisation: CanalisationLoved


func _agir(delta: float) -> Vector3:
	var r := reglages as AmeliorationTheLoved
	temps_etat += delta
	temps_total += delta
	avant_cycle -= delta
	# The Loved 2 : pendant sa canalisation, il reste sur place, tourné vers le héros.
	var canalise := canalisation.avancer(delta, r)
	if canalise:
		_tourner_vers(joueur.global_position - global_position, delta)
	match etat:
		Etat.PROVOCATION:
			# Les ennemis qui s'approchent pendant la provocation sont provoqués aussi.
			avant_rappel -= delta
			if avant_rappel <= 0.0:
				avant_rappel = INTERVALLE_RAPPEL
				Provocation.provoquer(self, global_position, r.rayon_provocation)
			var proche := _ennemi_le_plus_proche()
			if proche != null and not canalise:
				_tourner_vers(proche.global_position - global_position, delta)
			if temps_etat >= r.duree_provocation:
				_poser_la_zone_de_soin(r)
			return Vector3.ZERO
		Etat.SOIN:
			if temps_etat >= r.duree_soin:
				_changer_etat(Etat.SUIVI)
			return Vector3.ZERO
	if canalise:
		return Vector3.ZERO
	return _aller_dans_la_foule(delta, r)


# Il court là où il y a le plus d'ennemis ; arrivé au milieu d'eux, il les charme (si c'est prêt).
func _aller_dans_la_foule(delta: float, r: AmeliorationTheLoved) -> Vector3:
	avant_foule -= delta
	if avant_foule <= 0.0:
		avant_foule = INTERVALLE_FOULE
		foule = _coeur_de_la_foule()
	if not foule.is_finite():
		temps_de_course = 0.0
		return _suivre_le_joueur(delta)
	var vers := foule - global_position
	vers.y = 0.0
	temps_de_course += delta
	var arrive := vers.length() <= DISTANCE_AU_MILIEU
	if avant_cycle <= 0.0 and (arrive or temps_de_course >= ATTENTE_MAX):
		_provoquer(r)
		return Vector3.ZERO
	if arrive:
		var proche := _ennemi_le_plus_proche()
		if proche != null:
			_tourner_vers(proche.global_position - global_position, delta)
		return Vector3.ZERO
	_tourner_vers(vers, delta)
	return _direction_vers(foule, delta) * VITESSE_RATTRAPAGE * ObjetRenfortInvocations.facteur(joueur)


# Le milieu du plus gros groupe d'ennemis (à égalité, le plus proche de lui). INF : personne.
func _coeur_de_la_foule() -> Vector3:
	var meilleur := Vector3.INF
	var meilleure_note := -INF
	var ennemis := _ennemis_autour(global_position, INF)
	for ennemi in ennemis:
		var poids := 0.0
		var milieu := Vector3.ZERO
		for autre in ennemis:
			if autre.global_position.distance_to(ennemi.global_position) > RAYON_FOULE:
				continue
			var son_poids := POIDS_BOSS if ChasseAme.est_un_boss(autre) else 1.0
			poids += son_poids
			milieu += autre.global_position * son_poids
		milieu /= poids
		var note := poids - milieu.distance_to(global_position) * 0.02
		if note > meilleure_note:
			meilleure_note = note
			meilleur = milieu
	return _au_sol(meilleur) if meilleur.is_finite() else meilleur


func _provoquer(r: AmeliorationTheLoved) -> void:
	_changer_etat(Etat.PROVOCATION)
	avant_cycle = r.intervalle_cycle
	avant_rappel = INTERVALLE_RAPPEL
	temps_de_course = 0.0
	provoque = true
	bulle.visible = true
	temps_onde = 0.0
	onde.visible = true
	# Il lève les bras (« venez ! »), puis reprend sa garde (Idle).
	if modele_anime != null:
		modele_anime.jouer_action(modele_anime.description.anim_invocation)
	ChiffreDegats.afficher_texte(self, "Charme !", _couleur())
	for ennemi in Provocation.provoquer(self, global_position, r.rayon_provocation):
		ChiffreDegats.afficher_texte(ennemi, "❤", COULEUR_PROVOQUES)


func _poser_la_zone_de_soin(r: AmeliorationTheLoved) -> void:
	_finir_la_provocation()
	_changer_etat(Etat.SOIN)
	ZoneSoinAmour.poser(joueur, global_position, r.rayon_soin, r.soin_par_seconde, r.duree_soin)
	if modele_anime != null:
		modele_anime.jouer_action(modele_anime.description.anim_sort)
	ChiffreDegats.afficher_texte(self, "Zone de soin", ZoneSoinAmour.COULEUR_BORD)


func _finir_la_provocation() -> void:
	provoque = false
	bulle.visible = false


func _changer_etat(nouvel_etat: Etat) -> void:
	etat = nouvel_etat
	temps_etat = 0.0


# Pendant sa provocation, il ne prend que la moitié des dégâts. The Loved 2 les compte pour sa
# canalisation.
func _degats_recus(degats: float) -> float:
	var r := reglages as AmeliorationTheLoved
	var recus := degats * (1.0 - r.reduction_degats) if provoque else degats
	canalisation.encaisser(recus, r)
	return recus


func _quand_la_salle_change() -> void:
	_finir_la_provocation()
	_changer_etat(Etat.SUIVI)
	if modele_anime != null:
		modele_anime.arreter_action()


# Il ne se téléporte jamais parce que le héros est loin (étape 404) : il marche jusqu'à lui
# (il ne rejoint le héros d'un coup qu'en changeant de salle).
func _se_teleporte_si_trop_loin() -> bool:
	return false


# Il meurt : la petite scène de l'Ébullition, puis son cœur explose (étape 581).
func _mourir() -> void:
	super()
	DernierBattement.poser(self, reglages as AmeliorationTheLoved)


func _avant_de_partir() -> void:
	_finir_la_provocation()
	canalisation.arreter()


# --- Dessin ----------------------------------------------------------------------------------

func _mettre_a_jour_visuel(delta: float) -> void:
	super(delta)
	if bulle.visible:
		bulle.scale = Vector3.ONE * (1.0 + 0.05 * sin(temps_total * 8.0))
	# L'onde de la provocation : un anneau qui s'élargit jusqu'au bord de la zone provoquée.
	if temps_onde >= 0.0:
		temps_onde += delta
		var avancee := clampf(temps_onde / DUREE_ONDE, 0.0, 1.0)
		var rayon := lerpf(0.5, (reglages as AmeliorationTheLoved).rayon_provocation, avancee)
		onde.scale = Vector3(rayon, 1.0, rayon)
		if avancee >= 1.0:
			temps_onde = -1.0
			onde.visible = false


func _taille_du_corps() -> Vector2:
	return TAILLE_CORPS_MODELE if modele_anime != null else super()


func _hauteur_barre() -> float:
	return HAUTEUR_BARRE_MODELE if modele_anime != null else HAUTEUR_BARRE


func _construire_corps() -> void:
	var corps := CapsuleMesh.new()
	corps.radius = 0.32
	corps.height = 1.05
	_ajouter_forme(corps, COULEUR_CORPS, Vector3(0.0, 0.6, 0.0))
	var tete := SphereMesh.new()
	tete.radius = 0.21
	tete.height = 0.42
	_ajouter_forme(tete, COULEUR_PEAU, Vector3(0.0, 1.3, 0.0))
	var couronne := TorusMesh.new()
	couronne.inner_radius = 0.13
	couronne.outer_radius = 0.18
	_ajouter_forme(couronne, COULEUR_OR, Vector3(0.0, 1.47, 0.0), true)
	_construire_le_bouclier()


func _construire_effets() -> void:
	# La bulle de la provocation (cachée le reste du temps), autour de son corps.
	var rayon := RAYON_BULLE_MODELE if modele_anime != null else RAYON_BULLE
	var centre := CENTRE_BULLE_MODELE if modele_anime != null else CENTRE_BULLE
	var forme_bulle := SphereMesh.new()
	forme_bulle.radius = rayon
	forme_bulle.height = rayon * 2.0
	bulle = _ajouter_forme(forme_bulle, COULEUR_BULLE, Vector3(0.0, centre, 0.0), true)
	(bulle.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bulle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bulle.visible = false
	# L'onde au sol (anneau de rayon 1, agrandi jusqu'au rayon de provocation).
	var forme_onde := TorusMesh.new()
	forme_onde.inner_radius = 0.93
	forme_onde.outer_radius = 1.0
	forme_onde.rings = 40
	forme_onde.ring_segments = 4
	onde = _ajouter_forme(forme_onde, COULEUR_PROVOQUES, Vector3(0.0, 0.08, 0.0), true)
	onde.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	onde.visible = false
	canalisation = CanalisationLoved.new(self)


# Le bouclier en cœur, devant lui : deux boules et un cône, aplatis.
func _construire_le_bouclier() -> void:
	for cote: float in [-1.0, 1.0]:
		var lobe := SphereMesh.new()
		lobe.radius = 0.17
		lobe.height = 0.34
		var forme := _ajouter_forme(lobe, COULEUR_BOUCLIER, Vector3(0.12 * cote, 0.88, -0.4))
		forme.scale = Vector3(1.0, 1.0, 0.35)
	var pointe := CylinderMesh.new()
	pointe.top_radius = 0.29
	pointe.bottom_radius = 0.0
	pointe.height = 0.38
	var forme_pointe := _ajouter_forme(pointe, COULEUR_BOUCLIER, Vector3(0.0, 0.66, -0.4))
	forme_pointe.scale = Vector3(1.0, 1.0, 0.35)
