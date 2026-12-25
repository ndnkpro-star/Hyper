# technique_foo_fighter.gd
# FOO FIGHTER (étape 521, demande du 24/12/2026 ; avant : la Prise de lutte, dont elle garde le
# fichier de réglages pour ne pas perdre le choix sauvé des joueurs) :
# 1. SAISIE : le héros attrape l'ennemi le plus proche devant lui et le couche par terre ;
# 2. RAFALE : 17 coups de poing très rapides, chacun aux dégâts d'un coup de l'attaque chargée ;
# 3. LES TROIS GROS COUPS : × 4, × 16, puis il saute et finit par × 42 (toujours les dégâts d'un
#    coup de l'attaque chargée). Ce dernier coup fait une ONDE DE CHOC qui projette tous les
#    ennemis à moins de 4 m, sauf celui qu'il frappe : lui reste à terre 1 seconde de plus.
# - Un boss (ou mini-boss) : seulement s'il est ÉTOURDI. Personne à saisir : la spéciale est rendue.
# - Pendant toute la prise, le héros est CLOUÉ sur place (Joueur.cloue, étape 569) : rien ne peut
#   le déplacer ni le blesser (malus compris), et on ne peut pas non plus rouler.
# - Si l'ennemi est vaincu avant la fin, le héros passe tout de suite au dernier coup.
# Les moments sont comptés dans le temps de la phase active du coup : tout suit la vitesse
# d'attaque du héros.
class_name TechniqueFooFighter
extends TechniqueCoup

enum Etape { SAISIE, RAFALE, GROS_COUPS, FINI }

## L'animation complète (Taijutsu_Foo_Fighter, de l'atelier 3D, étape 546) montre tout. Un modèle
## qui ne l'a pas enchaîne celles du Taijutsu (la prise, la rafale, le poing-canon), le héros penché
## sur l'ennemi.
const PENCHE_RAFALE: float = 0.62
const PENCHE_GROS_COUP: float = 0.8
const VITESSE_MAX: float = 20.0

## Où chercher l'ennemi à attraper : devant (m, cône en degrés), sinon tout autour (m).
@export var portee_prise: float = 2.6
@export var angle_prise: float = 120.0
@export var portee_autour: float = 2.0
@export var couleur: Color = Color(1.0, 0.7, 0.3)

@export_group("Les moments (s)")
@export var duree_saisie: float = 0.36
@export var coups_rafale: int = 17
@export var intervalle_rafale: float = 0.07
@export var moments_gros_coups: PackedFloat32Array = [1.78, 2.14, 2.86]

@export_group("Les dégâts")
## Combien de fois les dégâts d'un coup de l'attaque chargée, pour chacun des trois gros coups.
@export var facteurs_gros_coups: PackedFloat32Array = [4.0, 16.0, 42.0]

@export_group("Le dernier coup")
@export var hauteur_saut: float = 1.7
@export var rayon_onde: float = 4.0
@export var distance_projection: float = 5.0
## La cible reste à terre après le dernier coup (s).
@export var duree_a_terre: float = 1.0
@export var scene_impact: PackedScene
@export var scene_etoile: PackedScene
@export var zoom: float = 0.8

var etape: Etape = Etape.SAISIE
var cible: Ennemi = null
var coups_donnes: int = 0
var gros_coups_donnes: int = 0
var hauteur: float = 0.0
var penche: float = 0.0
var direction: Vector3 = Vector3.FORWARD
# Les coups de la rafale : l'attaque sans ses éléments (seuls le 1er et les gros coups les posent).
var attaque_legere: Attaque = null
# Ce que la technique change, à rendre à la fin.
var tient_le_heros: bool = false
var sans_collision: Ennemi = null
var zoom_avant: float = 1.0
var couche: bool = false


func commencer() -> void:
	tour_en_boule = false
	jouer_animation("Taijutsu_Prise", Attaque.Geste.INVOCATION, 0.4)


func frapper() -> void:
	cible = _ennemi_a_saisir()
	if cible == null:
		# Rien à attraper : la spéciale n'est pas perdue.
		combat._rendre_la_speciale()
		etape = Etape.FINI
		finir_la_frappe()
		return
	attaque_legere = attaque.copier()
	attaque_legere.elements = []
	attaque_legere.facteur_ressenti = 0.3
	tourner_vers(cible.global_position)
	direction = _au_sol(joueur.direction_regard()).normalized()
	joueur.peut_tourner = false
	joueur.invulnerable = true
	joueur.cloue = true
	tient_le_heros = true
	joueur.add_collision_exception_with(cible)
	cible.add_collision_exception_with(joueur)
	sans_collision = cible
	ProjectionEnnemi.tenir_a_terre(cible, attaque.duree_active)
	_zoomer()
	if joueur.modele_anime != null and joueur.modele_anime.a_l_animation(attaque.animation):
		var duree := attaque.duree_active / combat.vitesse_du_coup()
		joueur.modele_anime.jouer_action(attaque.animation, duree)
		Reseau.partager_geste(attaque.animation, 0.0, duree)


# L'ennemi à attraper : devant, sinon tout autour. Un boss debout ne se laisse pas prendre.
func _ennemi_a_saisir() -> Ennemi:
	var refuses: Array = []
	for essai in 6:
		var trouve := ennemi_devant(portee_prise, angle_prise, refuses)
		if trouve == null:
			trouve = ennemi_le_plus_proche(joueur.global_position, portee_autour, refuses)
		if trouve == null:
			break
		if ProjectionEnnemi.peut_projeter(trouve):
			return trouve
		refuses.append(trouve)
	var message := "Personne à saisir"
	for refuse: Ennemi in refuses:
		message = "Il faut l'étourdir !" if refuse is Boss else "Trop bien protégé !"
	ChiffreDegats.afficher_texte(joueur, message, couleur)
	return null


func _physics_process(delta: float) -> void:
	if etape == Etape.FINI or not tient_le_heros or combat.technique != self:
		return
	if combat.etat != CombatJoueur.Etat.ACTIVE:
		return
	joueur.invulnerable = true
	var temps := combat.temps_dans_etat
	if not _cible_vivante():
		cible = null
		# Vaincu trop tôt : le héros passe au dernier coup.
		var dernier := moments_gros_coups[moments_gros_coups.size() - 1]
		if gros_coups_donnes < moments_gros_coups.size() and temps < dernier - 0.42:
			gros_coups_donnes = moments_gros_coups.size() - 1
			etape = Etape.GROS_COUPS
			combat.temps_dans_etat = dernier - 0.42
			temps = combat.temps_dans_etat
			_avancer_l_animation(temps)
	match etape:
		Etape.SAISIE:
			_saisir(temps, delta)
		Etape.RAFALE:
			_marteler(temps)
		Etape.GROS_COUPS:
			_cogner(temps)


# L'animation complète saute elle aussi à ce moment du coup (sinon elle finirait sa rafale).
func _avancer_l_animation(temps: float) -> void:
	var modele := joueur.modele_anime
	if modele == null or modele.lecteur == null or modele.action != attaque.animation:
		return
	var longueur := modele.lecteur.get_animation(attaque.animation).length
	modele.lecteur.seek(longueur * temps / attaque.duree_active, true)
	modele.temps_action = (attaque.duree_active - temps) / combat.vitesse_du_coup()
	Reseau.partager_geste("Taijutsu_Poing_Final", 0.0, modele.temps_action)


func _cible_vivante() -> bool:
	return is_instance_valid(cible) and cible.etat != Ennemi.Etat.MORT


# 1. L'ennemi est tiré devant le héros, puis plaqué au sol.
func _saisir(temps: float, delta: float) -> void:
	var ecart := ChocsPhysiques.rayon(cible) + 0.55
	var place := joueur.global_position + direction * ecart
	var reste := maxf(duree_saisie * 0.7 - temps, delta)
	var vers := _au_sol(place - cible.global_position)
	cible.recul = (vers / reste).limit_length(VITESSE_MAX) if vers.length() > 0.05 else Vector3.ZERO
	if not couche and temps >= duree_saisie * 0.45:
		couche = true
		ProjectionEnnemi.faire_tomber(cible, direction)
		ProjectionEnnemi.tenir_a_terre(cible, _temps_restant() + duree_a_terre)
	if temps < duree_saisie:
		return
	cible.recul = Vector3.ZERO
	etape = Etape.RAFALE
	penche = PENCHE_RAFALE
	var tour := intervalle_rafale * 2.0 / combat.vitesse_du_coup()
	var duree := coups_rafale * intervalle_rafale / combat.vitesse_du_coup()
	if joueur.modele_anime != null and not joueur.modele_anime.a_l_animation(attaque.animation):
		joueur.modele_anime.jouer_en_boucle("Taijutsu_Rafale", tour, duree)
		Reseau.partager_geste("Taijutsu_Rafale", tour, duree)


# 2. Les 17 coups de poing.
func _marteler(temps: float) -> void:
	while coups_donnes < coups_rafale and _cible_vivante() \
			and temps >= duree_saisie + coups_donnes * intervalle_rafale:
		var avec_element := coups_donnes == 0
		var lieu := _point_du_corps()
		frapper_ennemi(cible, attaque if avec_element else attaque_legere,
			joueur.global_position, _degats_d_un_coup())
		if coups_donnes % 2 == 0:
			EffetPonctuel.creer(scene_etoile, lieu_des_effets(), lieu, 0.55, couleur)
		Ressenti.secouer(0.05)
		coups_donnes += 1
	if coups_donnes >= coups_rafale:
		etape = Etape.GROS_COUPS
		_armer_le_poing()


# 3. Les trois gros coups ; avant le dernier, il s'élève au-dessus de l'ennemi.
func _cogner(temps: float) -> void:
	if gros_coups_donnes >= moments_gros_coups.size():
		return
	var dernier := gros_coups_donnes == moments_gros_coups.size() - 1
	var moment := moments_gros_coups[gros_coups_donnes]
	if dernier:
		# Il monte pendant 0,42 s, puis retombe comme une pierre.
		var part := clampf(inverse_lerp(moment - 0.42, moment, temps), 0.0, 1.0)
		hauteur = hauteur_saut * (sin(PI * 0.5 * minf(part / 0.7, 1.0))
			if part < 0.7 else 1.0 - pow((part - 0.7) / 0.3, 2.0))
		penche = PENCHE_GROS_COUP * part
	if temps < moment:
		return
	hauteur = 0.0
	penche = PENCHE_GROS_COUP
	var facteur := facteurs_gros_coups[gros_coups_donnes]
	gros_coups_donnes += 1
	_donner_un_gros_coup(facteur, dernier)
	if dernier:
		_onde_de_choc()
		etape = Etape.FINI
		_rendre_le_zoom()
	else:
		_armer_le_poing()


func _donner_un_gros_coup(facteur: float, dernier: bool) -> void:
	var lieu := joueur.global_position + direction * 0.8
	if _cible_vivante():
		lieu = Vector3(cible.global_position.x, joueur.global_position.y, cible.global_position.z)
		if dernier:
			ProjectionEnnemi.tenir_a_terre(cible, duree_a_terre)
		frapper_ennemi(cible, attaque, joueur.global_position, _degats_d_un_coup() * facteur)
	var taille := rayon_onde if dernier else lerpf(1.1, 1.9, clampf(facteur / 16.0, 0.0, 1.0))
	EffetPonctuel.creer(scene_impact, lieu_des_effets(), lieu, taille,
		ImpactChute.couleur_du_sol(joueur))
	EffetPonctuel.creer(scene_etoile, lieu_des_effets(), lieu + Vector3.UP * 0.5,
		2.4 if dernier else 1.3, couleur)
	Ressenti.secouer(0.65 if dernier else 0.3)
	if dernier:
		Ressenti.ralenti(0.2, 0.22)


# Le dernier coup projette tous les autres, à 4 m autour de l'ennemi frappé.
func _onde_de_choc() -> void:
	var centre := joueur.global_position + direction * 0.8
	if is_instance_valid(cible):
		centre = cible.global_position
	for autre in ennemis_autour(centre, rayon_onde):
		if autre == cible or not ProjectionEnnemi.peut_projeter(autre):
			continue
		var sens := _au_sol(autre.global_position - centre)
		ProjectionEnnemi.projeter(autre, sens, distance_projection, joueur)


# Les dégâts d'un coup de poing de l'attaque chargée de l'arme (la Rafale), cartes comprises.
func _degats_d_un_coup() -> float:
	var rafale := combat.arme.attaque_chargee if combat.arme != null else null
	return rafale.degats if rafale != null else attaque.degats


# Le geste d'un gros coup, pour qu'il touche pile au bon moment.
func _armer_le_poing() -> void:
	if joueur.modele_anime == null or joueur.modele_anime.a_l_animation(attaque.animation):
		return
	var moment := moments_gros_coups[gros_coups_donnes]
	var avant := maxf(moment - combat.temps_dans_etat, 0.1) / combat.vitesse_du_coup()
	var duree := avant / joueur.modele_anime.description.moment_du_coup
	jouer_animation("Taijutsu_Poing_Final", Attaque.Geste.COUP_DE_POING, duree)
	Reseau.partager_geste("Taijutsu_Poing_Final", 0.0, duree)


func _point_du_corps() -> Vector3:
	var hasard := Vector3(randf_range(-0.35, 0.35), randf_range(0.35, 0.7), randf_range(-0.35, 0.35))
	return cible.global_position + hasard


func _temps_restant() -> float:
	return maxf(attaque.duree_active - combat.temps_dans_etat, 0.0) / combat.vitesse_du_coup()


# La caméra s'approche un peu pendant la prise.
func _zoomer() -> void:
	var camera := joueur.get_viewport().get_camera_3d() as CameraSuiveuse
	if camera == null:
		return
	zoom_avant = camera.zoom_voulu
	CameraSuiveuse.zoomer(joueur, zoom_avant * zoom, 0.35)


func _rendre_le_zoom() -> void:
	if zoom_avant > 0.0 and tient_le_heros:
		CameraSuiveuse.zoomer(joueur, zoom_avant, 0.45)
	zoom_avant = 0.0


func terminer() -> void:
	hauteur = 0.0
	penche = 0.0
	if is_instance_valid(sans_collision):
		if is_instance_valid(joueur):
			joueur.remove_collision_exception_with(sans_collision)
			sans_collision.remove_collision_exception_with(joueur)
		if etape == Etape.SAISIE:
			sans_collision.recul = Vector3.ZERO
	sans_collision = null
	if not tient_le_heros or not is_instance_valid(joueur):
		return
	_rendre_le_zoom()
	joueur.cloue = false
	rendre_vulnerable()
	tient_le_heros = false


func hauteur_du_heros() -> float:
	return hauteur


func tour_du_heros() -> float:
	return penche
