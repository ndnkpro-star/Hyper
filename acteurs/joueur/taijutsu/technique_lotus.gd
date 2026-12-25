# technique_lotus.gd
# LOTUS (étape 555, spéciale du Taijutsu, demande du 25/12/2026, d'après la « fleur du lotus » d'un
# manga) :
# 1. le héros se TÉLÉPORTE sur un ennemi EN L'AIR (le plus proche ; statut « En l'air », sinon un
#    ennemi projeté qui vole encore) et s'agrippe à lui ;
# 2. ils montent ensemble en basculant, puis redescendent la TÊTE LA PREMIÈRE en tournoyant ;
# 3. l'IMPACT : 115 dégâts pour l'ennemi, et une onde de choc (60 dégâts) qui PROJETTE les autres.
#    Le héros, lui, retombe sur ses pieds d'un salto en arrière.
# - Personne en l'air : la spéciale n'est pas perdue. Un boss : seulement s'il est étourdi (c'est la
#   règle du statut « En l'air »).
# - Rien ne peut toucher le héros pendant ce temps ; une roulade interrompt tout.
# - L'ennemi reste sur place : seul son dessin monte (ProjectionEnnemi.porter). Le héros tourne
#   autour de lui, agrippé.
# - Étape 558 : le tourbillon qui les entoure dans leur chute et la fleur de l'impact sont des
#   effets de l'atelier 3D (lotus_tourbillon.glb, lotus_impact.glb).
# - Étape 559 : il part de la hauteur où est l'ennemi (1 m par coup qui met en l'air).
# Les moments sont comptés dans le temps du coup : tout suit la vitesse d'attaque du héros.
class_name TechniqueLotus
extends TechniqueCoup

enum Etape { ATTENTE, VOL, RETOUR, FINI }

## Les animations de l'atelier 3D (docs/ANIMATIONS_TAIJUTSU_2.md) : agrippé (en boucle), puis la
## réception. Sans elles : la prise du Taijutsu, et le salto.
const ANIMATION_PRISE: String = "Taijutsu_Lotus_Prise"
const ANIMATION_FIN: String = "Taijutsu_Lotus_Fin"

## La fleur s'ouvre juste au-dessus des dalles (m).
const HAUTEUR_FLEUR: float = 0.08

@export var couleur: Color = Color(1.0, 0.5, 0.72)

@export_group("Le vol")
## Le sommet (m). Il est au moins à « montee_min » m au-dessus de l'ennemi (déjà très haut), sans
## dépasser « sommet_max » (on ne les verrait plus).
@export var hauteur_sommet: float = 4.0
@export var montee_min: float = 1.5
@export var sommet_max: float = 6.0
## La hauteur (m) de l'ennemi quand ils touchent le sol, la tête la première.
@export var hauteur_impact: float = 0.4
@export var duree_montee: float = 0.36
@export var duree_suspens: float = 0.1
@export var duree_plongeon: float = 0.4
## Combien de tours ils font sur eux-mêmes en tout.
@export var tours: float = 4.0
## Le héros est agrippé à cette distance (m) du milieu de l'ennemi.
@export var ecart: float = 0.36

@export_group("L'impact")
## Les dégâts de l'onde, et ceux du coup principal dans son fichier (une carte qui augmente les
## dégâts de la spéciale augmente ainsi les deux de la même façon).
@export var degats_onde: float = 60.0
@export var degats_principaux: float = 115.0
@export var rayon_onde: float = 4.5
@export var distance_projection: float = 5.0
@export var duree_a_terre: float = 0.7
## Le salto du héros après l'impact : durée (s), hauteur et recul (m).
@export var duree_retour: float = 0.34
@export var hauteur_retour: float = 1.0
@export var distance_retour: float = 1.9

@export_group("Les dessins")
@export var scene_disparition: PackedScene
@export var scene_apparition: PackedScene
## Le tourbillon de vent autour d'eux dans leur chute (fichier de l'atelier 3D, chargé pendant le
## jeu), et sa taille.
@export_file("*.glb") var fichier_tourbillon: String = \
	"res://modeles/effets/sorts/lotus_tourbillon.glb"
@export var taille_tourbillon: float = 1.0
## Sans lui : des anneaux de lumière qui les suivent, un tous les tant de secondes.
@export var scene_spirale: PackedScene
@export var taille_spirale: float = 1.15
@export var intervalle_spirale: float = 0.075
@export var scene_impact: PackedScene
@export var scene_sol: PackedScene
@export var zoom: float = 0.85

var etape: Etape = Etape.ATTENTE
var cible: Ennemi = null
var centre: Vector3 = Vector3.ZERO
var sol: float = 0.0
var direction: Vector3 = Vector3.FORWARD
var hauteur: float = 0.0
var angle: float = 0.0
var avant_spirale: float = 0.0
# D'où ils partent (m), et le plus haut qu'ils montent.
var hauteur_depart: float = 1.0
var sommet: float = 4.0
var tourbillon: ModeleEffet = null
# Le salto de la fin : d'où il part et où il se pose.
var depart_retour: Vector3 = Vector3.ZERO
var arrivee_retour: Vector3 = Vector3.ZERO
# Ce que la technique change, à rendre à la fin.
var tient_le_heros: bool = false
var sans_collision: Ennemi = null
var zoom_avant: float = 0.0


func commencer() -> void:
	tour_en_boule = false
	cible = _ennemi_en_l_air()
	if cible == null:
		ChiffreDegats.afficher_texte(joueur, "Personne en l'air", couleur)
		# Coupé avant de frapper : CombatJoueur.interrompre() rend la spéciale.
		combat.interrompre.call_deferred()
		return
	var lieu := joueur.global_position
	EffetPonctuel.creer(scene_disparition, lieu_des_effets(), lieu)
	sol = lieu.y
	centre = cible.global_position
	direction = _au_sol(centre - lieu).normalized()
	if direction.length() < 0.5:
		direction = _au_sol(joueur.direction_regard()).normalized()
	joueur.peut_tourner = false
	joueur.invulnerable = true
	tient_le_heros = true
	joueur.add_collision_exception_with(cible)
	cible.add_collision_exception_with(joueur)
	sans_collision = cible
	hauteur_depart = ProjectionEnnemi.hauteur_de(cible)
	sommet = clampf(hauteur_depart + montee_min, hauteur_sommet, sommet_max)
	# Il ne retombe plus, n'agit plus, et n'est plus « En l'air » (il le tient).
	ProjectionEnnemi.arreter(cible)
	cible.statuts.retirer(EnLAir.TAG)
	_porter(hauteur_depart, 0.0, 0.0)
	ProjectionEnnemi.tenir_a_terre(cible, _duree_du_vol() + duree_a_terre)
	joueur.reset_physics_interpolation()
	EffetPonctuel.creer(scene_apparition, lieu_des_effets(),
		centre + Vector3.UP * hauteur_depart, 1.6, couleur)
	CameraSuiveuse.suivre_un_point(joueur, cible)
	_zoomer()
	_animer(ANIMATION_PRISE, "Taijutsu_Prise", _duree_du_vol())


# Sans cible, la recharge ne part pas.
func retient_la_recharge() -> bool:
	return cible == null and etape == Etape.ATTENTE


# L'ennemi « En l'air » le plus proche ; sinon, le plus proche de ceux qui volent encore.
func _ennemi_en_l_air() -> Ennemi:
	var en_vol: Ennemi = null
	for ennemi in ennemis_autour(joueur.global_position, 1000.0):
		if not ProjectionEnnemi.peut_projeter(ennemi):
			continue
		if ennemi.statuts.a_le_statut(EnLAir.TAG):
			return ennemi
		if en_vol == null and ProjectionEnnemi.dans_les_airs(ennemi):
			en_vol = ennemi
	return en_vol


func frapper() -> void:
	if tient_le_heros:
		etape = Etape.VOL


func _physics_process(delta: float) -> void:
	if not tient_le_heros or combat.technique != self:
		return
	joueur.invulnerable = true
	joueur.elan = Vector3.ZERO
	joueur.velocity = Vector3.ZERO
	match etape:
		Etape.ATTENTE:
			_porter(hauteur_depart, 0.0, 0.0)
		Etape.VOL:
			if combat.etat == CombatJoueur.Etat.ACTIVE:
				_voler(combat.temps_dans_etat, delta)
		Etape.RETOUR:
			var temps := combat.temps_dans_etat - _duree_du_vol()
			var fini := combat.etat != CombatJoueur.Etat.ACTIVE
			_revenir(1.0 if fini else clampf(temps / duree_retour, 0.0, 1.0))


func _duree_du_vol() -> float:
	return duree_montee + duree_suspens + duree_plongeon


# 1 et 2. La montée, l'instant suspendu tout en haut, puis la chute.
func _voler(temps: float, delta: float) -> void:
	var montee := clampf(temps / duree_montee, 0.0, 1.0)
	var chute := clampf((temps - duree_montee - duree_suspens) / duree_plongeon, 0.0, 1.0)
	# Il monte vite et ralentit en haut ; il tombe de plus en plus vite.
	var levee := lerpf(hauteur_depart, sommet, 1.0 - pow(1.0 - montee, 2.2))
	levee = lerpf(levee, hauteur_impact, pow(chute, 1.8))
	var bascule := PI * smoothstep(0.15, 1.0, montee)
	var tour := TAU * tours * pow(clampf(temps / _duree_du_vol(), 0.0, 1.0), 2.4)
	_porter(levee, bascule, tour)
	if chute > 0.0 and tourbillon == null:
		_lancer_le_tourbillon()
	if tourbillon != null:
		_placer_le_tourbillon(levee, tour)
	elif chute > 0.0:
		avant_spirale -= delta
		if avant_spirale <= 0.0:
			avant_spirale = intervalle_spirale
			_tracer_la_spirale(levee)
	if chute >= 1.0:
		_s_ecraser()


# Les deux corps, agrippés l'un à l'autre : « levee » m au-dessus du sol, basculés de « bascule »
# (PI = la tête en bas), tournés de « tour » sur eux-mêmes.
func _porter(levee: float, bascule: float, tour: float) -> void:
	if is_instance_valid(cible) and cible.etat != Ennemi.Etat.MORT:
		centre = cible.global_position
	else:
		# Vaincu ou parti en route : le héros finit son plongeon sans lui.
		cible = null
	var vers := direction.rotated(Vector3.UP, tour)
	var place := centre - vers * ecart * cos(bascule)
	joueur.global_position = Vector3(place.x, sol, place.z)
	joueur.rotation.y = atan2(-vers.x, -vers.z)
	hauteur = levee + ecart * sin(bascule)
	angle = bascule
	ProjectionEnnemi.porter(cible, direction, levee, bascule, tour)


# Le tourbillon, la pointe en bas. (Fichier absent : on dessine les anneaux de lumière.)
func _lancer_le_tourbillon() -> void:
	tourbillon = ModeleEffet.creer(self, fichier_tourbillon)
	if tourbillon == null:
		return
	tourbillon.top_level = true
	# Posé à chaque pas de physique, exactement avec eux.
	tourbillon.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	tourbillon.scale = Vector3.ONE * taille_tourbillon
	tourbillon.jouer("Tourne", 0.0, true)


# Il entoure les deux têtes : leur milieu est à côté de l'ennemi, autour de qui ils tournent.
func _placer_le_tourbillon(levee: float, tour: float) -> void:
	var vers := direction.rotated(Vector3.UP, tour)
	var place := centre + vers * 0.27 + Vector3.UP.cross(vers) * 0.29
	tourbillon.global_position = Vector3(place.x, sol + maxf(levee - 1.0, 0.0), place.z)


func _arreter_le_tourbillon() -> void:
	if is_instance_valid(tourbillon):
		tourbillon.queue_free()
	tourbillon = null


func _tracer_la_spirale(levee: float) -> void:
	var devant := _au_sol(joueur.direction_regard()).normalized()
	TraceLame.poser(scene_spirale, lieu_des_effets(), centre + Vector3.UP * (levee + 0.9),
		Basis(devant, Vector3.UP.cross(devant), Vector3.UP), taille_spirale, couleur)
	SilhouetteRemanente.laisser(joueur.modele_anime, Color(couleur, 0.4), 0.25)


# 3. La tête la première dans le sol.
func _s_ecraser() -> void:
	etape = Etape.RETOUR
	_arreter_le_tourbillon()
	depart_retour = joueur.global_position
	var arriere := -direction
	arrivee_retour = au_sol(centre + arriere * distance_retour)
	CameraSuiveuse.suivre_un_point(joueur, null)
	_rendre_le_zoom()
	if is_instance_valid(cible):
		ProjectionEnnemi.plaquer(cible)
		ProjectionEnnemi.tenir_a_terre(cible, duree_a_terre)
		frapper_ennemi(cible, attaque, centre + arriere)
	_onde_de_choc()
	EffetPonctuel.creer(scene_sol, lieu_des_effets(), centre, 2.4,
		ImpactChute.couleur_du_sol(joueur))
	# La fleur a la taille de l'onde de choc.
	EffetAtelier.poser(scene_impact, lieu_des_effets(), centre + Vector3.UP * HAUTEUR_FLEUR,
		rayon_onde * combat._echelle_zone())
	Ressenti.secouer(0.8)
	Ressenti.ralenti(0.2, 0.24)
	_animer(ANIMATION_FIN, "", duree_retour + attaque.duree_recuperation)


# L'onde : tous les autres ennemis proches sont blessés et projetés loin de l'impact.
func _onde_de_choc() -> void:
	var onde := attaque.copier()
	onde.recul = 2.0
	onde.projection = distance_projection
	var facteur := attaque.degats / maxf(degats_principaux, 1.0)
	for autre in ennemis_autour(centre, rayon_onde * combat._echelle_zone()):
		if autre != cible:
			frapper_ennemi(autre, onde, centre, degats_onde * facteur)


# Le héros se dégage d'un salto en arrière et retombe debout.
func _revenir(part: float) -> void:
	var place := depart_retour.lerp(arrivee_retour, 1.0 - pow(1.0 - part, 1.6))
	joueur.global_position = Vector3(place.x, sol, place.z)
	tourner_vers(Vector3(centre.x, joueur.global_position.y, centre.z))
	hauteur = hauteur_impact * (1.0 - part) + hauteur_retour * sin(PI * part)
	# De la tête en bas à debout : il finit son tour.
	angle = lerpf(PI, TAU, smoothstep(0.0, 0.85, part))
	if part >= 1.0:
		hauteur = 0.0
		angle = 0.0
		etape = Etape.FINI
		finir_la_frappe()


# L'animation de l'atelier 3D si le modèle l'a ; sinon « secours » (vide = rien).
func _animer(nom: String, secours: String, duree: float) -> void:
	var modele := joueur.modele_anime
	if modele == null:
		return
	var temps := duree / combat.vitesse_du_coup()
	if modele.a_l_animation(nom):
		if nom == ANIMATION_PRISE:
			modele.jouer_en_boucle(nom, 0.4, temps)
		else:
			modele.jouer_action(nom, temps)
	elif modele.a_l_animation(secours):
		# Les bras refermés devant lui, figés.
		modele.figer(secours, 0.5, temps)
	else:
		modele.arreter_action()


# La caméra s'approche un peu.
func _zoomer() -> void:
	var camera := joueur.get_viewport().get_camera_3d() as CameraSuiveuse
	if camera != null:
		zoom_avant = camera.zoom_voulu
		CameraSuiveuse.zoomer(joueur, zoom_avant * zoom, 0.3)


func _rendre_le_zoom() -> void:
	if zoom_avant > 0.0:
		CameraSuiveuse.zoomer(joueur, zoom_avant, 0.4)
	zoom_avant = 0.0


func terminer() -> void:
	_arreter_le_tourbillon()
	hauteur = 0.0
	angle = 0.0
	if tient_le_heros and is_instance_valid(joueur) and etape in [Etape.ATTENTE, Etape.VOL]:
		# Coupé en plein vol (une roulade...) : il le lâche, et se retrouve à côté de lui.
		ProjectionEnnemi.lacher(cible)
		var place := au_sol(centre - direction * 1.2)
		joueur.global_position = Vector3(place.x, sol, place.z)
	if is_instance_valid(sans_collision):
		if is_instance_valid(joueur):
			joueur.remove_collision_exception_with(sans_collision)
			sans_collision.remove_collision_exception_with(joueur)
	sans_collision = null
	if not tient_le_heros or not is_instance_valid(joueur):
		return
	tient_le_heros = false
	CameraSuiveuse.suivre_un_point(joueur, null)
	_rendre_le_zoom()
	rendre_vulnerable()
	joueur.peut_tourner = true
	joueur.reset_physics_interpolation()


func hauteur_du_heros() -> float:
	return hauteur


func tour_du_heros() -> float:
	return angle
