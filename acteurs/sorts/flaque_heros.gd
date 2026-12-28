# flaque_heros.gd
# Le héros changé en FLAQUE D'EAU (étape 522, demande du 24/12/2026), pendant une Résurgence :
# il fond, et une flaque vive glisse dans l'eau de la source (elle ne peut pas en sortir) tant que
# le bouton du sort reste appuyé.
# - Les ennemis SOUS LESQUELS il passe perdent « degats_par_seconde » PV par seconde.
# - Niveau 2 : il régénère, et une orbe d'eau naît chaque seconde derrière lui. Niveau 3 : plus
#   de dégâts et de soin.
# - Étape 579 : elle file 30 % plus vite, passe SOUS les murs et les obstacles, et au niveau 2 elle
#   MORD : quand elle passe sous un ennemi, l'eau jaillit et une gueule se referme sur lui.
# - Une flaque ne se touche pas : rien ne le blesse (le héros est « piloté », Joueur.pilote).
# Posée par Resurgence (son enfant) ; elle ne fait que le mouvement, les coups et le dessin.
class_name FlaqueHeros
extends Node3D

const COULEUR := Color(0.3, 0.64, 1.0, 0.94)
const COULEUR_CREUX := Color(0.16, 0.42, 0.86, 0.9)
const COULEUR_REFLET := Color(0.86, 0.96, 1.0, 0.95)
## Rayon (m) de la flaque : elle touche les ennemis au-dessus d'elle.
const RAYON: float = 0.75
## Vitesse : × la marche du héros. Et le temps (s) pour prendre cette vitesse.
const FACTEUR_VITESSE: float = 1.755
## Temps (s) avant de pouvoir remordre le même ennemi.
const REPOS_MORSURE: float = 1.3
const ELAN: float = 9.0
## Temps (s) entre deux coups sur le même ennemi.
const INTERVALLE_COUPS: float = 0.5
const GOUTTES: int = 5
const DUREE_ONDE: float = 0.7

var source: Resurgence = null
var joueur: Joueur = null
var vitesse: Vector3 = Vector3.ZERO
var temps: float = 0.0
var avant_coups: float = 0.0
var avant_soin: float = 1.0
var avant_orbe: float = 1.0
# Les couches de collision du héros, à lui rendre.
var couche_avant: int = 1
var masque_avant: int = 1
# L'attaque du sort, sans son élément ni recul (la source pose déjà le Mouillé).
var attaque: Attaque = null
var corps: Node3D = null
var gouttes: Array[MeshInstance3D] = []
var ondes: Array[MeshInstance3D] = []
# Les ennemis mordus il y a peu : n° de l'ennemi -> moment (temps) où on peut le remordre.
var mordus: Dictionary = {}


# Le héros fond : son modèle disparaît, les ennemis passent au-dessus de lui.
func commencer(la_source: Resurgence) -> void:
	source = la_source
	joueur = source.joueur
	source.piloter_le_heros()
	attaque = source.sort.attaque.copier()
	attaque.elements = []
	attaque.recul = 0.0
	attaque.facteur_ressenti = 0.3
	couche_avant = joueur.collision_layer
	masque_avant = joueur.collision_mask
	joueur.collision_layer = 0
	joueur.collision_mask = 0
	_montrer_le_heros(false)
	_dessiner()
	global_position = joueur.global_position
	EffetPonctuel.creer(Resurgence.SCENE_ECLABOUSSURE, source.lieu_des_effets(),
		joueur.global_position, 1.3, Resurgence.COULEUR)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(joueur) or joueur.pilote != source:
		return
	temps += delta
	_glisser(delta)
	_animer(delta)
	avant_coups -= delta
	if avant_coups <= 0.0:
		avant_coups += INTERVALLE_COUPS
		_blesser_au_dessus()
	if source.degats_morsure > 0.0:
		_mordre_au_dessus()
	if source.soin_flaque > 0.0:
		avant_soin -= delta
		if avant_soin <= 0.0:
			avant_soin += 1.0
			joueur.soigner(source.soin_flaque)
	if source.orbes_flaque:
		avant_orbe -= delta
		if avant_orbe <= 0.0:
			avant_orbe += 1.0
			source.poser_une_orbe(global_position - _sens() * 1.1)


# Elle glisse dans l'eau : jamais hors d'une source, ni hors du sol de la salle. Les murs et les
# obstacles du milieu ne l'arrêtent pas : l'eau passe dessous (étape 579).
func _glisser(delta: float) -> void:
	var voulue := joueur.direction_commandes() * joueur.vitesse * FACTEUR_VITESSE \
		* joueur._facteur_vitesse_deplacement()
	vitesse = vitesse.lerp(voulue, clampf(ELAN * delta, 0.0, 1.0))
	var place := source.garder_dans_l_eau(joueur.global_position + vitesse * delta)
	joueur.global_position = Salle.garder_sur_le_sol(source, place)
	global_position = joueur.global_position
	if vitesse.length() > 0.4:
		joueur.rotation.y = atan2(-vitesse.x, -vitesse.z)


func _sens() -> Vector3:
	var sens := joueur.direction_regard()
	sens.y = 0.0
	return sens.normalized()


# Les ennemis au-dessus de la flaque (sans Mouillé en plus : la source s'en charge).
func _blesser_au_dessus() -> void:
	for ennemi in source.ennemis_autour(global_position, RAYON):
		source.frapper_ennemi(ennemi, attaque, global_position,
			source.degats_flaque * INTERVALLE_COUPS)


# Une gueule d'eau jaillit sous chaque ennemi au-dessus de la flaque, et se referme sur lui. (Au
# plus une à la fois par ennemi, puis REPOS_MORSURE secondes de repos.)
func _mordre_au_dessus() -> void:
	for ennemi in source.ennemis_autour(global_position, RAYON):
		var numero := ennemi.get_instance_id()
		if temps < float(mordus.get(numero, 0.0)):
			continue
		mordus[numero] = temps + REPOS_MORSURE
		var gueule := Machoires.new()
		gueule.taille = clampf(0.75 + 0.55 * Attaque.rayon_de(ennemi), 0.9, 2.2)
		gueule.proie = ennemi
		gueule.top_level = true
		gueule.position = Vector3(ennemi.global_position.x, global_position.y,
			ennemi.global_position.z)
		source.add_child(gueule)
		# (C'est la source qui fait les dégâts : le héros a pu redevenir lui-même entre-temps.)
		gueule.mord.connect(source.mordre.bind(ennemi, gueule, attaque))
		EffetPonctuel.creer(Resurgence.SCENE_ECLABOUSSURE, source.lieu_des_effets(),
			gueule.position, 1.4, Resurgence.COULEUR)


# --- Le dessin : une goutte aplatie qui s'étire en glissant, ses gouttes et ses ondes -----------

func _dessiner() -> void:
	corps = Node3D.new()
	add_child(corps)
	_boule(corps, 0.78, Vector3(0.0, 0.07, 0.0), Vector3(1.0, 0.16, 1.0), COULEUR_CREUX)
	_boule(corps, 0.6, Vector3(0.0, 0.12, -0.04), Vector3(1.0, 0.3, 1.0), COULEUR)
	_boule(corps, 0.3, Vector3(0.0, 0.2, -0.2), Vector3(1.0, 0.6, 1.0), COULEUR)
	_boule(corps, 0.16, Vector3(-0.2, 0.29, -0.16), Vector3(1.3, 0.35, 0.7), COULEUR_REFLET)
	_boule(corps, 0.08, Vector3(0.14, 0.33, -0.3), Vector3(1.0, 0.5, 1.0), COULEUR_REFLET)
	for i in GOUTTES:
		gouttes.append(_boule(self, 0.17, Vector3.ZERO, Vector3(1.0, 0.5, 1.0), COULEUR))
	for i in 2:
		var anneau := TorusMesh.new()
		anneau.inner_radius = 0.93
		anneau.outer_radius = 1.0
		anneau.rings = 32
		anneau.ring_segments = 5
		var onde := source.ajouter_forme(anneau, Color(COULEUR_REFLET, 0.7), self)
		onde.top_level = true
		onde.position = global_position + Vector3.UP * 0.09
		ondes.append(onde)


func _boule(parent: Node3D, rayon: float, place: Vector3, echelle: Vector3,
		couleur: Color) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = rayon
	sphere.height = rayon * 2.0
	sphere.radial_segments = 20
	sphere.rings = 8
	var boule := source.ajouter_forme(sphere, couleur, parent)
	boule.position = place
	boule.scale = echelle
	return boule


func _animer(_delta: float) -> void:
	var allure := clampf(vitesse.length() / 8.0, 0.0, 1.0)
	corps.rotation.y = joueur.rotation.y
	var vague := sin(temps * 9.0) * 0.07
	corps.scale = Vector3(1.0 + vague - 0.22 * allure, 1.0 + 0.25 * allure - vague,
		1.0 - vague + 0.5 * allure)
	# Les gouttes : autour quand il ne bouge pas, en traîne derrière quand il file.
	var arriere := -_sens()
	var cote := arriere.cross(Vector3.UP)
	for i in gouttes.size():
		var angle := TAU * i / float(gouttes.size()) + temps * 1.6
		var autour := Vector3(cos(angle), 0.0, sin(angle)) * (0.85 + 0.08 * sin(temps * 5.0 + i))
		var traine := arriere * (0.75 + 0.32 * i) + cote * sin(temps * 8.0 + i * 1.9) * 0.22
		var goutte := gouttes[i]
		goutte.position = autour.lerp(traine, allure)
		goutte.position.y = 0.06 + absf(sin(temps * 7.0 + i * 1.3)) * 0.16 * (0.4 + allure)
		goutte.scale = Vector3(1.0, 0.5, 1.0) * lerpf(1.0, 0.55, i / float(gouttes.size()))
	# Deux ondes qui s'élargissent à la surface, l'une après l'autre.
	for i in ondes.size():
		var part := fposmod(temps / DUREE_ONDE + i * 0.5, 1.0)
		var onde := ondes[i]
		if part < 0.06:
			onde.position = global_position + Vector3.UP * 0.09
		onde.scale = Vector3(1.0, 0.3, 1.0) * lerpf(0.5, 1.5, part)
		(onde.material_override as StandardMaterial3D).albedo_color.a = 0.6 * (1.0 - part)


# --- Il redevient lui-même --------------------------------------------------------------------

# Appelé par la source : le héros ressort de l'eau (là où aucun ennemi ne le gêne). « en_jeu »
# faux : la salle change, on le rend seulement (rien à dessiner dans une salle qui part).
func finir(en_jeu: bool) -> void:
	if is_instance_valid(joueur):
		if en_jeu:
			joueur.global_position = _place_libre(joueur.global_position)
			joueur.reset_physics_interpolation()
			EffetPonctuel.creer(Resurgence.SCENE_ECLABOUSSURE, source.lieu_des_effets(),
				joueur.global_position, 1.6, Resurgence.COULEUR)
			joueur.elastique.rebondir(1.0)
		joueur.collision_layer = couche_avant
		joueur.collision_mask = masque_avant
		_montrer_le_heros(true)
	queue_free()


# Deux corps au même endroit se repoussent très fort : on ressort à côté des ennemis.
func _place_libre(depart: Vector3) -> Vector3:
	for ecart: float in [0.0, 0.7, 1.3, 1.9]:
		for i in 8:
			var angle := joueur.rotation.y + TAU * i / 8.0
			var point := depart + Vector3(sin(angle), 0.0, cos(angle)) * ecart
			var sol := source.au_sol(point)
			point = Vector3(sol.x, depart.y, sol.z)
			if source.ennemis_autour(point, 0.45).is_empty():
				return point
			if ecart <= 0.0:
				break
	return depart


func _montrer_le_heros(oui: bool) -> void:
	if joueur.modele_anime != null:
		joueur.modele_anime.visible = oui
	else:
		joueur.corps.visible = oui
