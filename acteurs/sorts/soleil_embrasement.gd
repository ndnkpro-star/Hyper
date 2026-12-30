# soleil_embrasement.gd
# L'EMBRASEMENT niveau 3 (étape 413, demande du 20/12/2026) : le héros s'envole, les bras levés
# au-dessus de la tête (animation « bras levés » de l'atelier 3D depuis l'étape 423), et un SOLEIL
# DE FEU se forme au-dessus de lui pendant « duree_formation » secondes (3 s).
# - Le soleil AVALE les Brûlures de toute la salle : chaque ennemi qui brûle perd ses cumuls, qui
#   volent jusqu'au soleil en petites flammes (les zones de feu du héros au sol aussi : chacune
#   compte pour « brulures_par_zone » Brûlures et s'éteint). « brulures_max » (50) au plus.
# - Plus il en avale, plus il est grand et fort : son rayon va de « rayon_min » à « rayon_max »
#   (5 m), ses dégâts de ceux de l'attaque du sort (90) à « degats_max » (900). Le soleil a la
#   taille de la zone qu'il va frapper.
# - Pendant ce temps, les commandes de déplacement bougent un CERCLE au sol (comme le vol de la
#   Boule de feu niv. 3) : c'est là que le soleil tombera. Le bouton du sort le lance plus tôt.
# - Au bout des 3 s, le soleil tombe sur le cercle et explose ; le héros redescend.
# - Étape 579 : l'explosion laisse un SOL EN FEU deux fois plus large que le cercle, et le héros est
#   soigné de toutes les Brûlures avalées (comme au niveau 2).
# - Étape 619 (demande du 30/12/2026) : chaque ennemi touché REÇOIT toutes les Brûlures avalées
#   (jusqu'à son maximum), et ce maximum monte de 5 tant que le héros a ce sort
#   (Sort.cumuls_max_en_plus).
# Le héros est piloté (Joueur.pilote) : rien ne le touche pendant le sort.
class_name SoleilEmbrasement
extends EffetSort

const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const SCENE_IMPACT: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const SHADER_FEU: Shader = preload("res://systemes/visuel/feu.gdshader")
const COULEUR: Color = Color(1.0, 0.42, 0.12)
const COULEUR_FLAMME: Color = Color(1.0, 0.72, 0.28)
const COULEUR_COMPTE: Color = Color(1.0, 0.92, 0.6)
## Hauteur (m) du vol ; temps (s) pour monter, et pour redescendre.
const HAUTEUR_VOL: float = 2.5
const DUREE_MONTEE: float = 0.4
const DUREE_DESCENTE: float = 0.35
## Le bas du soleil est à cette hauteur (m) au-dessus des pieds du héros (au-dessus de sa tête).
const HAUTEUR_TETE: float = 1.9
## Temps (s) entre deux vagues de flammes avalées.
const INTERVALLE_ABSORPTION: float = 0.15
## Les dernières flammes partent au plus tard ce temps (s) avant la fin de la formation (elles
## ont le temps d'arriver).
const MARGE_ABSORPTION: float = 0.4
## Temps (s) de vol d'une flamme jusqu'au soleil.
const DUREE_FLAMME: float = 0.35
## Le soleil se forme d'abord (de rien à sa taille) pendant ce temps (s).
const DUREE_NAISSANCE: float = 0.5
## Temps (s) au moins avant que le bouton du sort puisse lancer le soleil plus tôt.
const FORMATION_MIN: float = 0.6
## Temps (s) de la chute du soleil jusqu'au cercle.
const DUREE_CHUTE: float = 0.5
## Le cercle au sol : vitesse (m/s), distances au héros (m), et distance au départ (devant lui).
const VITESSE_CURSEUR: float = 16.5
const DISTANCE_MIN: float = 1.5
const DISTANCE_MAX: float = 11.0
const DISTANCE_DEPART: float = 5.0
## La caméra recule un peu (× sa distance) pour montrer le héros, le soleil et le cercle.
const ZOOM: float = 1.3
## Taille des lettres du compte des Brûlures avalées (police unique, étape 325).
const TAILLE_LETTRES: float = 0.012

## Temps (s) pour que le soleil soit complet (il tombe alors tout seul).
@export var duree_formation: float = 3.0
## Brûlures avalées au plus (le soleil est alors à son plus grand et à son plus fort).
@export var brulures_max: int = 50
## Dégâts au plus (Brûlures au maximum) ; sans Brûlure : ceux de l'attaque du sort.
@export var degats_max: float = 900.0
## Rayon (m) de la zone frappée (et du soleil), sans Brûlure et au maximum.
@export var rayon_min: float = 1.5
@export var rayon_max: float = 5.0
## Une zone de feu du héros au sol compte pour autant de Brûlures.
@export var brulures_par_zone: int = 2
## PV rendus au héros par Brûlure avalée.
@export var soin_par_brulure: float = 1.0
## Le sol en feu laissé par l'explosion : la scène, et son rayon (× celui du cercle).
@export var scene_sol_en_feu: PackedScene
@export var facteur_sol_en_feu: float = 2.0

var temps: float = 0.0
var avant_absorption: float = 0.0
# Brûlures parties vers le soleil (sa force), et arrivées (sa taille visible).
var brulures_prises: int = 0
var brulures_arrivees: int = 0
var rayon_affiche: float = 0.0
var rayon_dessine: float = -1.0
var pulsation: float = 0.0
# Moment (temps) où le soleil est lancé (-1 : il se forme encore).
var moment_lancer: float = -1.0
var explose: bool = false
var depart_chute: Vector3 = Vector3.ZERO
var centre_chute: Vector3 = Vector3.ZERO
# Les dessins : le cercle au sol (top_level : il ne suit pas l'effet), le soleil, le compte.
var curseur: Node3D = null
var anneau: TorusMesh = null
var fond: CylinderMesh = null
var soleil: Node3D = null
var boule: MeshInstance3D = null
var halo: MeshInstance3D = null
var compte: Label3D = null
# Le point que suit la caméra (entre le héros et le cercle).
var point_camera: Node3D = null
var forme_flamme: SphereMesh = null
var materiau_flamme: StandardMaterial3D = null
# En coop, un ennemi est un miroir : ses statuts reviennent du serveur, qui ne sait pas que ses
# Brûlures sont avalées. On retient ce qu'on lui a déjà pris (n° de l'ennemi -> Brûlures), pour ne
# pas les avaler deux fois.
var pris_aux_miroirs: Dictionary = {}
# Le cercle magique sous le héros tant qu'il forme le soleil (une canalisation, étape 416).
var cercle_heros: CercleCanalisation = null


func commencer() -> void:
	global_position = joueur.global_position
	piloter_le_heros()
	_dessiner()
	curseur.global_position = _garder_le_curseur(joueur.global_position + direction * DISTANCE_DEPART)
	point_camera.global_position = joueur.global_position
	CameraSuiveuse.suivre_un_point(self, point_camera)
	CameraSuiveuse.zoomer(self, ZOOM, 0.5)
	if joueur.modele_anime != null:
		# Bras levés pendant toute la formation (animation de l'atelier 3D, étape 423).
		joueur.modele_anime.lever_les_bras(duree_formation + DUREE_MONTEE)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), joueur.global_position, 1.5, COULEUR)
	cercle_heros = CercleCanalisation.poser(joueur, COULEUR, CercleCanalisation.DIAMETRE_HEROS,
		self)


func _physics_process(delta: float) -> void:
	temps += delta
	if moment_lancer < 0.0:
		if not is_instance_valid(joueur) or joueur.pilote != self:
			queue_free()
			return
		_bouger_le_curseur(delta)
		_tourner_le_heros()
		_absorber(delta)
		if temps >= duree_formation:
			_lancer()
	else:
		if is_instance_valid(joueur) and joueur.pilote == self \
				and temps - moment_lancer >= DUREE_DESCENTE:
			lacher_le_heros()
		_faire_tomber()
		if explose:
			return
	_animer(delta)


func _exit_tree() -> void:
	super()
	# Sort coupé avant la fin (changement de salle...) : la caméra revient tout de suite.
	if not explose and is_inside_tree():
		CameraSuiveuse.zoomer(self, 1.0, 0.0)


# Le héros monte, flotte (une petite vague), puis redescend quand le soleil part.
func hauteur_du_heros() -> float:
	if moment_lancer >= 0.0:
		return HAUTEUR_VOL * (1.0 - clampf((temps - moment_lancer) / DUREE_DESCENTE, 0.0, 1.0))
	var montee := clampf(temps / DUREE_MONTEE, 0.0, 1.0)
	return montee * (HAUTEUR_VOL + sin(temps * 2.5) * 0.12)


# Pendant le sort, c'est l'effet qui reçoit le bouton du sort : il lance le soleil plus tôt.
func prend_le_bouton() -> bool:
	return true


func bouton_sort() -> void:
	if moment_lancer < 0.0 and temps >= FORMATION_MIN:
		_lancer()


# La recharge du sort attend la fin de l'effet.
func retient_la_recharge() -> bool:
	return true


# Le rayon (m) de la zone frappée (et du soleil) pour ce nombre de Brûlures avalées.
func _rayon_de(brulures: int) -> float:
	return lerpf(rayon_min, rayon_max, _part_de(brulures))


func _part_de(brulures: int) -> float:
	return clampf(brulures / float(maxi(brulures_max, 1)), 0.0, 1.0)


# Toutes les INTERVALLE_ABSORPTION secondes, une vague de flammes part vers le soleil. Chaque
# ennemi donne une part de ses Brûlures : assez pour qu'il n'en ait plus à la fin (les Brûlures
# posées entre-temps sont avalées aussi).
func _absorber(delta: float) -> void:
	avant_absorption -= delta
	var fin := duree_formation - MARGE_ABSORPTION
	if avant_absorption > 0.0 or temps > fin or brulures_prises >= brulures_max:
		return
	avant_absorption = INTERVALLE_ABSORPTION
	var vagues_restantes := maxi(ceili((fin - temps) / INTERVALLE_ABSORPTION), 1)
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or ennemi.statuts == null:
			continue
		var cumuls := ennemi.statuts.cumuls_de(BRULURE)
		if ennemi.miroir:
			cumuls -= int(pris_aux_miroirs.get(ennemi.get_instance_id(), 0))
		var pris := mini(ceili(cumuls / float(vagues_restantes)), brulures_max - brulures_prises)
		if pris <= 0:
			continue
		ennemi.statuts.retirer_cumuls(BRULURE.tag, pris)
		if ennemi.miroir:
			var numero := ennemi.get_instance_id()
			pris_aux_miroirs[numero] = int(pris_aux_miroirs.get(numero, 0)) + pris
		_envoyer_une_flamme(ennemi.global_position + Vector3.UP, pris)
	for noeud in get_tree().get_nodes_in_group(ZoneElement.GROUPE):
		var zone := noeud as ZoneElement
		if zone == null or zone.is_queued_for_deletion() or zone.source != joueur:
			continue
		if zone.element == null or zone.element.statut != BRULURE:
			continue
		var pris_zone := mini(brulures_par_zone, brulures_max - brulures_prises)
		if pris_zone <= 0:
			return
		_envoyer_une_flamme(zone.global_position + Vector3.UP * 0.3, pris_zone)
		zone.queue_free()


# Une petite flamme vole d'ici jusqu'au soleil (en arc) ; elle compte tout de suite pour sa force,
# et pour sa taille quand elle arrive.
func _envoyer_une_flamme(depart: Vector3, nombre: int) -> void:
	brulures_prises += nombre
	var flamme := MeshInstance3D.new()
	flamme.mesh = forme_flamme
	flamme.material_override = materiau_flamme
	flamme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flamme.top_level = true
	add_child(flamme)
	flamme.global_position = depart
	flamme.scale = Vector3.ONE * minf(0.6 + 0.25 * nombre, 1.8)
	var vol := create_tween()
	vol.tween_method(_placer_la_flamme.bind(flamme, depart), 0.0, 1.0, DUREE_FLAMME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	vol.tween_callback(_flamme_arrivee.bind(flamme, nombre))


func _placer_la_flamme(avancee: float, flamme: MeshInstance3D, depart: Vector3) -> void:
	if not is_instance_valid(flamme) or not is_instance_valid(soleil):
		return
	var point := depart.lerp(soleil.global_position, avancee)
	point.y += sin(PI * avancee) * 1.5
	flamme.global_position = point


func _flamme_arrivee(flamme: MeshInstance3D, nombre: int) -> void:
	if is_instance_valid(flamme):
		flamme.queue_free()
	brulures_arrivees += nombre
	pulsation = 0.12
	if is_instance_valid(compte):
		compte.text = "%d / %d" % [mini(brulures_arrivees, brulures_max), brulures_max]


# Le soleil part vers le cercle ; le héros redescend.
func _lancer() -> void:
	moment_lancer = temps
	CercleCanalisation.enlever(cercle_heros)
	cercle_heros = null
	depart_chute = soleil.global_position
	centre_chute = curseur.global_position
	compte.visible = false
	if joueur.modele_anime != null and joueur.modele != null:
		joueur.modele_anime.jouer_action(joueur.modele.anim_sort, DUREE_CHUTE)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), depart_chute, 2.0, COULEUR)


func _faire_tomber() -> void:
	var avancee := clampf((temps - moment_lancer) / DUREE_CHUTE, 0.0, 1.0)
	# Il prend sa taille finale (toutes les flammes parties comptent) pendant la chute.
	rayon_affiche = lerpf(rayon_affiche, _rayon_de(brulures_prises), avancee)
	var arrivee := centre_chute + Vector3.UP * rayon_affiche * 0.3
	soleil.global_position = depart_chute.lerp(arrivee, avancee * avancee)
	if avancee >= 1.0 and not explose:
		_exploser()


# L'explosion : tous les ennemis dans le cercle prennent les dégâts (et de nouvelles Brûlures,
# l'élément Feu de l'attaque du sort).
func _exploser() -> void:
	explose = true
	var part := _part_de(brulures_prises)
	var rayon := _rayon_de(brulures_prises)
	var degats := lerpf(sort.attaque.degats, degats_max, part)
	for ennemi in ennemis_autour(centre_chute, rayon):
		frapper_ennemi(ennemi, sort.attaque, centre_chute, degats)
		_rendre_les_brulures(ennemi)
	_embraser_le_sol(rayon * facteur_sol_en_feu)
	Embrasement.rendre_la_vie(joueur, brulures_prises * soin_par_brulure)
	DisqueExplosion.afficher(lieu_des_effets(), centre_chute, rayon, COULEUR)
	EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), centre_chute, maxf(rayon, 1.5), COULEUR)
	Ressenti.quand_explosion()
	Ressenti.secouer(0.3 + 0.5 * part)
	CameraSuiveuse.zoomer(self, 1.0, 0.6)
	lacher_le_heros()
	queue_free()


# Toutes les Brûlures avalées par le soleil, sur cet ennemi (s'il tient encore debout).
func _rendre_les_brulures(cible: Node3D) -> void:
	var ennemi := cible as Ennemi
	if brulures_prises <= 0 or ennemi == null or ennemi.statuts == null \
			or ennemi.etat == Ennemi.Etat.MORT:
		return
	ennemi.statuts.appliquer(BRULURE, joueur, sort.element_du_sort(), brulures_prises)


# Un grand rond de sol en feu, qui pose des Brûlures à ceux qui y restent.
func _embraser_le_sol(rayon: float) -> void:
	if scene_sol_en_feu == null:
		return
	var zone := scene_sol_en_feu.instantiate() as ZoneRonde
	zone.element = sort.element_du_sort()
	zone.source = joueur
	zone.grandeur = rayon
	zone.position = Vector3(centre_chute.x, joueur.global_position.y + 0.02, centre_chute.z)
	lieu_des_effets().add_child(zone)


# Les commandes de déplacement (clavier, stick, joystick tactile) bougent le cercle.
func _bouger_le_curseur(delta: float) -> void:
	var entree := joueur.direction_commandes()
	if entree.length() > 0.01:
		var voulu := curseur.global_position + entree * VITESSE_CURSEUR * delta
		curseur.global_position = _garder_le_curseur(voulu)


# Le cercle reste près du héros (ni dessous, ni trop loin), sur le sol où l'on peut marcher.
func _garder_le_curseur(point: Vector3) -> Vector3:
	var heros := joueur.global_position
	var vers := Vector3(point.x - heros.x, 0.0, point.z - heros.z)
	if vers.length() < 0.01:
		vers = _regard_a_plat()
	vers = vers.limit_length(DISTANCE_MAX)
	if vers.length() < DISTANCE_MIN:
		vers = vers.normalized() * DISTANCE_MIN
	var sol := au_sol(heros + vers)
	return Vector3(sol.x, heros.y, sol.z)


func _regard_a_plat() -> Vector3:
	var regard := joueur.direction_regard()
	regard.y = 0.0
	return regard.normalized() if regard.length() > 0.01 else Vector3.FORWARD


# Le héros regarde toujours le cercle.
func _tourner_le_heros() -> void:
	var vers := curseur.global_position - joueur.global_position
	if Vector2(vers.x, vers.z).length() > 0.1:
		joueur.rotation.y = atan2(-vers.x, -vers.z)


# À chaque image : le soleil grossit (il naît, puis suit les flammes arrivées) au-dessus de la tête
# du héros, le cercle au sol a la même taille, la caméra regarde entre le héros et le cercle.
func _animer(delta: float) -> void:
	if moment_lancer < 0.0:
		var naissance := clampf(temps / DUREE_NAISSANCE, 0.0, 1.0)
		var voulu := _rayon_de(brulures_arrivees) * naissance
		rayon_affiche = lerpf(rayon_affiche, voulu, 1.0 - exp(-6.0 * delta))
		var hauteur := hauteur_du_heros() + HAUTEUR_TETE + rayon_affiche
		soleil.global_position = joueur.global_position + Vector3.UP * hauteur
		point_camera.global_position = (joueur.global_position + curseur.global_position) * 0.5
	pulsation = move_toward(pulsation, 0.0, delta * 0.5)
	var battement := 1.0 + 0.03 * sin(temps * 9.0) + pulsation
	boule.scale = Vector3.ONE * maxf(rayon_affiche, 0.05) * battement
	boule.rotation.y += delta * 0.8
	halo.scale = Vector3.ONE * maxf(rayon_affiche, 0.05) * 1.7 * battement
	_regler_le_cercle(maxf(rayon_affiche, 0.3))


# Le cercle au sol (anneau + fond) prend ce rayon (refait seulement s'il a assez changé).
func _regler_le_cercle(rayon: float) -> void:
	if absf(rayon - rayon_dessine) < 0.05:
		return
	rayon_dessine = rayon
	anneau.inner_radius = maxf(rayon - 0.18, 0.05)
	anneau.outer_radius = rayon
	fond.top_radius = rayon
	fond.bottom_radius = rayon


# Les dessins : le cercle au sol, une lueur sous le héros, le soleil (le shader de feu sur une
# sphère + un halo), le compte des Brûlures avalées, la forme des flammes.
func _dessiner() -> void:
	curseur = Node3D.new()
	curseur.top_level = true
	add_child(curseur)
	anneau = TorusMesh.new()
	anneau.rings = 48
	anneau.ring_segments = 6
	ajouter_forme(anneau, Color(COULEUR, 0.85), curseur).position = Vector3.UP * 0.08
	fond = CylinderMesh.new()
	fond.height = 0.02
	ajouter_forme(fond, Color(COULEUR, 0.16), curseur).position = Vector3.UP * 0.05
	var centre := CylinderMesh.new()
	centre.top_radius = 0.3
	centre.bottom_radius = 0.3
	centre.height = 0.04
	ajouter_forme(centre, Color(1.0, 0.85, 0.4, 0.9), curseur).position = Vector3.UP * 0.07
	_regler_le_cercle(0.3)
	var lueur := CylinderMesh.new()
	lueur.top_radius = 0.9
	lueur.bottom_radius = 0.9
	lueur.height = 0.02
	ajouter_forme(lueur, Color(COULEUR, 0.3)).position = Vector3.UP * 0.04
	point_camera = Node3D.new()
	point_camera.top_level = true
	add_child(point_camera)
	soleil = Node3D.new()
	soleil.top_level = true
	add_child(soleil)
	_creer_le_soleil()
	compte = Label3D.new()
	compte.text = "0 / %d" % brulures_max
	compte.font_size = ChiffreDegats.POLICE_UNIQUE
	compte.pixel_size = TAILLE_LETTRES
	compte.outline_size = 16
	compte.modulate = COULEUR_COMPTE
	compte.outline_modulate = Color(0.35, 0.08, 0.0)
	compte.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	compte.no_depth_test = true
	compte.render_priority = 10
	compte.outline_render_priority = 9
	soleil.add_child(compte)
	forme_flamme = SphereMesh.new()
	forme_flamme.radius = 0.16
	forme_flamme.height = 0.32
	forme_flamme.radial_segments = 8
	forme_flamme.rings = 4
	materiau_flamme = StandardMaterial3D.new()
	materiau_flamme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_flamme.albedo_color = COULEUR_FLAMME
	GardeMateriaux.garder(materiau_flamme)


# Le soleil : une sphère de rayon 1 (agrandie au rayon voulu) avec le shader de feu (centre
# presque blanc, bords rouges, flammes qui ondulent vers le haut) et un halo qui brille.
func _creer_le_soleil() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 32
	sphere.rings = 16
	var materiau := ShaderMaterial.new()
	materiau.shader = SHADER_FEU
	materiau.set_shader_parameter("axe", Vector3.UP)
	materiau.set_shader_parameter("cote_chaud", -1.0)
	materiau.set_shader_parameter("cote_froid", 1.6)
	materiau.set_shader_parameter("ondulation", 0.06)
	GardeMateriaux.garder(materiau)
	boule = MeshInstance3D.new()
	boule.mesh = sphere
	boule.material_override = materiau
	boule.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	soleil.add_child(boule)
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	var materiau_halo := MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(1.0, 0.55, 0.15, 0.55), true, true)
	GardeMateriaux.garder(materiau_halo)
	halo = MeshInstance3D.new()
	halo.mesh = quad
	halo.material_override = materiau_halo
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	soleil.add_child(halo)
	boule.scale = Vector3.ONE * 0.05
	halo.scale = Vector3.ONE * 0.05
