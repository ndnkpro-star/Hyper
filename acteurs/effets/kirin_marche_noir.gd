# kirin_marche_noir.gd
# Le KIRIN du Marché noir (étape 407, demande du 19/12/2026) : il canalise le sort Kirin 2
# pendant DUREE secondes (10 s). Un nuage rouge sombre gronde au-dessus de lui.
# - Des ORBES D'EAU ROUGES apparaissent au hasard sur le sol et filent vers lui. Une orbe qui
#   touche le héros lui fait perdre DEGATS_ORBE PV (5) et disparaît... mais une autre apparaît
#   aussitôt pour la remplacer : il en accumule toujours ORBES_REQUISES (100, étape 414) à la fin.
# - À 100 orbes accumulées, le nuage FOUDROIE le héros : DEGATS_FOUDROIEMENT (300, étape 477 ;
#   avant, il mourait à tous les coups). Rien ne les réduit ni ne les évite.
# - Le seul moyen de l'arrêter : la BARRE DE BREAK violette, sous lui. Elle se remplit avec les
#   dégâts qu'il reçoit pendant la canalisation ; à SEUIL_BREAK (3000) dégâts, la canalisation est
#   brisée (quand_brise : il est alors étourdi 3 s).
# Le Marché noir le crée (MarcheNoirBoss) et le prévient de ses dégâts (ajouter_degats).
# Plus DRAMATIQUE (étape 411) : la salle plonge dans le noir, des éclairs l'illuminent par moments
# (un flash sur tout l'écran), et un grand compteur « 23 / 100 » s'affiche en haut de l'écran
# (TexteEcran). Au BREAK, le nuage éclate en gouttes.
# Tout est fabriqué par le code. Il est dans le groupe des effets du Marché noir.
class_name KirinMarcheNoir
extends Node3D

const DUREE: float = 10.0
const ORBES_REQUISES: int = 100
const DEGATS_ORBE: float = 5.0
const DEGATS_FOUDROIEMENT: float = 300.0
const SEUIL_BREAK: float = 3000.0
## Chaque orbe met ce temps (s) à le rejoindre ; elles apparaissent jusqu'à DUREE - TRAJET.
const TRAJET: float = 1.6
## Une orbe qui remplace une orbe attrapée va plus vite (mais pas moins de TRAJET_MIN s).
const TRAJET_MIN: float = 0.35
const RAYON_TOUCHE: float = 0.7
const HAUTEUR_ORBE: float = 1.0
const HAUTEUR_NUAGE: float = 4.2
## Les orbes apparaissent au moins à cette distance (m) de lui, sinon dans ce rayon (salle d'essai).
const DISTANCE_MIN_ORBE: float = 3.5
## ... et pas plus loin que cela (m), devant, derrière et sur les côtés.
const DISTANCE_MAX_ORBE: float = 12.0
const RAYON_SANS_SALLE: float = 10.0
## Le héros a encore ce temps (s) pour finir une roulade avant d'être foudroyé.
const ATTENTE_FOUDROIEMENT_MAX: float = 1.0
const COULEUR_ORBE := Color(1.0, 0.12, 0.2)
const COULEUR_NUAGE := Color(0.32, 0.04, 0.08)
const COULEUR_ECLAIR := Color(1.0, 0.3, 0.35)
const COULEUR_BREAK := Color(0.7, 0.3, 1.0)
const COULEUR_FOND_BARRE := Color(0.05, 0.02, 0.08, 0.8)
const LARGEUR_BARRE: float = 2.2
const EPAISSEUR_BARRE: float = 0.16
## La barre est posée sous lui à l'écran : un peu devant (vers la caméra), au ras du sol.
const DECALAGE_BARRE := Vector3(0.0, 0.05, 1.25)
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
## La salle à cette part de sa lumière pendant la canalisation.
const LUMIERE_SALLE: float = 0.15
## Le grand compteur : à cette hauteur de l'écran (0 = en haut).
const HAUTEUR_COMPTEUR: float = 0.2
const COULEUR_FLASH := Color(1.0, 0.75, 0.8, 0.45)
const NOMBRE_GOUTTES: int = 30
const DUREE_GOUTTES: float = 1.1

## Le Marché noir qui canalise (sa « source ») : le nuage et la barre le suivent.
var source: Ennemi = null
## Appelée quand la canalisation est brisée (la barre est pleine) ; et quand elle est finie
## (foudroiement lancé).
var quand_brise: Callable
var quand_finie: Callable

var temps: float = 0.0
var accumulees: int = 0
var degats_recus: float = 0.0
var orbes_lancees: int = 0
var fini: bool = false
var attente_foudroiement: float = -1.0
# Les orbes en vol : chacune est un Dictionary {forme, vitesse}.
var orbes: Array[Dictionary] = []
var nuage := Node3D.new()
var compteur: TexteEcran = null
var flash := ColorRect.new()
var avant_eclair_salle: float = 0.6
var barre := Node3D.new()
var forme_remplissage: QuadMesh = null
var forme_orbe := SphereMesh.new()
var materiau_orbe := StandardMaterial3D.new()
var materiau_nuage := StandardMaterial3D.new()
# Les cercles magiques de la canalisation (étape 416) : sous lui et sous chaque héros visé.
var cercles: Array = []


func _ready() -> void:
	top_level = true
	if source != null:
		add_to_group(Ennemi.GROUPE_EFFETS)
	forme_orbe.radius = 0.28
	forme_orbe.height = 0.56
	forme_orbe.radial_segments = 8
	forme_orbe.rings = 4
	materiau_orbe.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_orbe.albedo_color = COULEUR_ORBE
	GardeMateriaux.garder(materiau_orbe)
	_creer_le_nuage()
	_creer_la_barre()
	_creer_le_flash()
	ObscuriteSalle.assombrir(self, LUMIERE_SALLE, 0.8)
	compteur = TexteEcran.compteur(self, "0 / %d" % ORBES_REQUISES, _couleur_compteur(0.0),
		HAUTEUR_COMPTEUR)
	_poser_les_cercles()


# Un cercle magique rouge sous lui (il canalise) et sous chaque héros (la cible du foudroiement).
func _poser_les_cercles() -> void:
	if is_instance_valid(source):
		cercles.append(CercleCanalisation.poser(source, COULEUR_ORBE,
			CercleCanalisation.DIAMETRE_BOSS, self))
	for noeud in get_tree().get_nodes_in_group(Ennemi.GROUPE_CIBLES):
		var joueur := noeud as Joueur
		if joueur != null and not joueur.est_mort:
			cercles.append(CercleCanalisation.poser(joueur, COULEUR_ECLAIR,
				CercleCanalisation.DIAMETRE_HEROS, self))


# Quoi qu'il arrive (break, foudroiement, Marché noir vaincu...) : la lumière revient et le
# grand compteur s'en va.
func _exit_tree() -> void:
	if is_instance_valid(compteur):
		compteur.fermer()
	compteur = null
	for cercle: Variant in cercles:
		CercleCanalisation.enlever(cercle)
	cercles.clear()
	ObscuriteSalle.eclaircir(self, 0.6)


func _physics_process(delta: float) -> void:
	if fini:
		return
	if not is_instance_valid(source) or source.etat == Ennemi.Etat.MORT:
		_disparaitre()
		return
	_suivre_la_source()
	if attente_foudroiement >= 0.0:
		_attendre_le_foudroiement(delta)
		return
	temps += delta
	_faire_apparaitre_les_orbes()
	_deplacer_les_orbes(delta)
	_animer(delta)
	if accumulees >= ORBES_REQUISES or temps >= DUREE:
		_rassembler_les_dernieres()
		attente_foudroiement = 0.0


# Le Marché noir a reçu des dégâts pendant la canalisation : la barre de break se remplit.
func ajouter_degats(montant: float) -> void:
	if fini or attente_foudroiement >= 0.0 or montant <= 0.0:
		return
	degats_recus += montant
	_montrer_la_barre()
	if degats_recus >= SEUIL_BREAK:
		_briser()


# --- Les orbes ---------------------------------------------------------------------------

# Elles apparaissent régulièrement jusqu'à DUREE - TRAJET (les 100 arrivent ainsi vers 10 s) ;
# une orbe attrapée par le héros est remplacée tout de suite (voir _deplacer_les_orbes).
func _faire_apparaitre_les_orbes() -> void:
	var periode := maxf(DUREE - TRAJET, 0.1)
	var voulues := mini(ceili(ORBES_REQUISES * clampf(temps / periode, 0.0, 1.0)), ORBES_REQUISES)
	while orbes_lancees < voulues and accumulees + orbes.size() < ORBES_REQUISES:
		orbes_lancees += 1
		_lancer_une_orbe(TRAJET)


# Une orbe part d'un point au hasard (« orbes_lancees » ne compte que les orbes prévues : une
# orbe de remplacement ne retarde pas les suivantes).
func _lancer_une_orbe(trajet: float) -> void:
	var depart := _point_au_hasard()
	var forme := MeshInstance3D.new()
	forme.mesh = forme_orbe
	forme.material_override = materiau_orbe
	forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	forme.top_level = true
	forme.position = depart + Vector3.UP * HAUTEUR_ORBE
	add_child(forme)
	var distance := depart.distance_to(source.global_position)
	orbes.append({"forme": forme, "vitesse": maxf(distance / maxf(trajet, 0.1), 2.0)})


# Un point du sol au hasard, pas trop près de lui.
func _point_au_hasard() -> Vector3:
	var centre := source.global_position
	# Jamais trop loin de lui : la salle a grandi (étape 443), pas la difficulté du combat.
	var autour := Rect2(centre.x, centre.z, 0.0, 0.0).grow(DISTANCE_MAX_ORBE)
	var sol := Salle.limites_du_sol(source, 1.0).intersection(autour)
	var point := centre
	for essai in 8:
		if sol.has_area():
			point = Vector3(randf_range(sol.position.x, sol.end.x), 0.0,
				randf_range(sol.position.y, sol.end.y))
		else:
			point = centre + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) \
				* randf_range(DISTANCE_MIN_ORBE, RAYON_SANS_SALLE)
		point.y = 0.0
		var carte := get_world_3d().navigation_map
		if not NavigationServer3D.map_get_regions(carte).is_empty():
			point = NavigationServer3D.map_get_closest_point(carte, point)
		if Vector2(point.x - centre.x, point.z - centre.z).length() >= DISTANCE_MIN_ORBE:
			break
	return point


# Elles filent vers lui. Une orbe qui touche le héros lui retire 5 PV et en fait naître une autre.
func _deplacer_les_orbes(delta: float) -> void:
	var but := source.global_position + Vector3.UP * HAUTEUR_ORBE
	var heros := get_tree().get_nodes_in_group(Ennemi.GROUPE_CIBLES)
	for i in range(orbes.size() - 1, -1, -1):
		var orbe := orbes[i]
		var forme := orbe["forme"] as MeshInstance3D
		forme.global_position = forme.global_position.move_toward(but, float(orbe["vitesse"]) * delta)
		if forme.global_position.distance_to(but) <= 0.3:
			orbes.remove_at(i)
			forme.queue_free()
			accumulees += 1
			continue
		var touche := _heros_touche(forme.global_position, heros)
		if touche != null:
			orbes.remove_at(i)
			forme.queue_free()
			_blesser(touche, DEGATS_ORBE)
			ChiffreDegats.afficher(touche, DEGATS_ORBE, COULEUR_ORBE)
			EffetPonctuel.creer(SCENE_ECLAT, get_parent(), touche.global_position + Vector3.UP,
				0.6, COULEUR_ORBE)
			var reste := DUREE - temps - 0.1
			_lancer_une_orbe(clampf(reste, TRAJET_MIN, TRAJET))


func _heros_touche(point: Vector3, heros: Array[Node]) -> Joueur:
	for noeud in heros:
		var joueur := noeud as Joueur
		if joueur == null or not joueur.peut_etre_touche() or SanctuaireAme.protege(joueur):
			continue
		var ecart := joueur.global_position + Vector3.UP * HAUTEUR_ORBE - point
		if Vector2(ecart.x, ecart.z).length() <= RAYON_TOUCHE and absf(ecart.y) <= 1.2:
			return joueur
	return null


# Le héros perd ces PV (tels quels : ni bonus de difficulté, ni réduction).
func _blesser(joueur: Joueur, degats: float) -> void:
	if joueur.invincible:
		return
	Statistiques.noter_degats_subis(degats)
	joueur.points_de_vie.subir_degats(degats)


# La fin des 10 s : les orbes encore en vol le rejoignent d'un coup (il en a toujours 100).
func _rassembler_les_dernieres() -> void:
	for orbe in orbes:
		(orbe["forme"] as MeshInstance3D).queue_free()
	orbes.clear()
	accumulees = ORBES_REQUISES
	_montrer_le_compte()
	barre.visible = false


# --- Le foudroiement ---------------------------------------------------------------------

# Le héros finit sa roulade (1 s au plus), puis il est foudroyé.
func _attendre_le_foudroiement(delta: float) -> void:
	attente_foudroiement += delta
	var tous_prets := true
	for noeud in get_tree().get_nodes_in_group(Ennemi.GROUPE_CIBLES):
		var joueur := noeud as Joueur
		if joueur != null and not joueur.est_mort and not joueur.peut_etre_touche():
			tous_prets = false
	if tous_prets or attente_foudroiement >= ATTENTE_FOUDROIEMENT_MAX:
		_foudroyer()


# Le nuage frappe chaque héros : 300 dégâts. S'il y survit, c'est un coup reçu comme un autre (son
# combo s'arrête, la Rouquine s'en va...), et le combat continue.
func _foudroyer() -> void:
	fini = true
	for noeud in get_tree().get_nodes_in_group(Ennemi.GROUPE_CIBLES):
		var joueur := noeud as Joueur
		if joueur == null or joueur.est_mort:
			continue
		var lieu := joueur.get_parent()
		TraitLumineux.eclair(lieu, nuage.global_position, joueur.global_position + Vector3.UP,
			COULEUR_ECLAIR)
		DisqueExplosion.afficher(lieu, joueur.global_position, 1.6, COULEUR_ECLAIR)
		ChiffreDegats.afficher_texte(joueur, "Foudroiement ! %d" % roundi(DEGATS_FOUDROIEMENT),
			COULEUR_ECLAIR, 40)
		_blesser(joueur, DEGATS_FOUDROIEMENT)
		if joueur.invincible or joueur.est_mort:
			continue
		joueur.temps_flash = 0.15
		if joueur.modele_anime != null:
			joueur.modele_anime.jouer_action(joueur.modele.anim_touche, 0.35, false)
		joueur.coup_recu.emit(_coup_de_foudre())
	Ressenti.quand_explosion()
	if quand_finie.is_valid():
		quand_finie.call()
	_disparaitre()


# Le message « le héros est touché » du foudroiement (ses PV sont déjà retirés).
func _coup_de_foudre() -> Coup:
	var coup := Coup.new()
	coup.source = source
	coup.degats = DEGATS_FOUDROIEMENT
	coup.imparable = true
	return coup


# --- La barre de break -------------------------------------------------------------------

func _briser() -> void:
	fini = true
	for orbe in orbes:
		var forme := orbe["forme"] as MeshInstance3D
		EffetPonctuel.creer(SCENE_ECLAT, get_parent(), forme.global_position, 0.5, COULEUR_ORBE)
		forme.queue_free()
	orbes.clear()
	# (Le grand « BREAK ! », le ralenti et le zoom : MiseEnSceneMarcheNoir.montrer_le_break.)
	_eclater_le_nuage()
	if quand_brise.is_valid():
		quand_brise.call()
	_disparaitre()


func _montrer_la_barre() -> void:
	var part := clampf(degats_recus / SEUIL_BREAK, 0.0, 1.0)
	forme_remplissage.size.x = LARGEUR_BARRE * part
	forme_remplissage.center_offset.x = -LARGEUR_BARRE * (1.0 - part) / 2.0


# --- Ce qu'on voit -----------------------------------------------------------------------

func _suivre_la_source() -> void:
	global_position = source.global_position
	barre.global_position = source.global_position + DECALAGE_BARRE


# Le nuage gronde et grossit à mesure que les orbes s'accumulent ; le compteur suit.
func _animer(delta: float) -> void:
	var part := float(accumulees) / ORBES_REQUISES
	var battement := 1.0 + 0.06 * sin(temps * 9.0)
	nuage.scale = Vector3.ONE * (0.8 + 0.6 * part) * battement
	materiau_nuage.albedo_color = COULEUR_NUAGE.lerp(COULEUR_ORBE, part * 0.6)
	_montrer_le_compte()
	avant_eclair_salle -= delta
	if avant_eclair_salle <= 0.0:
		avant_eclair_salle = randf_range(0.6, 1.5) * (1.0 - 0.45 * part)
		_eclair_dans_la_salle()
	if randf() < 0.02 + 0.08 * part:
		var depart := nuage.global_position + Vector3(randf_range(-1.0, 1.0), 0.0, 0.0)
		var arrivee := depart + Vector3(randf_range(-1.2, 1.2), -1.4, randf_range(-0.6, 0.6))
		TraitLumineux.petit_eclair(get_parent(), depart, arrivee, COULEUR_ECLAIR)


func _creer_le_nuage() -> void:
	materiau_nuage.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_nuage.albedo_color = COULEUR_NUAGE
	GardeMateriaux.garder(materiau_nuage)
	nuage.position = Vector3.UP * HAUTEUR_NUAGE
	add_child(nuage)
	var forme := SphereMesh.new()
	forme.radius = 0.7
	forme.height = 1.0
	forme.radial_segments = 8
	forme.rings = 4
	for i in 5:
		var boule := MeshInstance3D.new()
		boule.mesh = forme
		boule.material_override = materiau_nuage
		boule.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boule.position = Vector3((i - 2) * 0.6, 0.15 * (i % 2), 0.25 * ((i + 1) % 2))
		boule.scale = Vector3.ONE * (1.25 - 0.18 * absf(i - 2))
		nuage.add_child(boule)


# --- La salle dans le noir, les éclairs, le compteur ---------------------------------------

# Le grand compteur : de plus en plus rouge à mesure que les orbes s'accumulent.
func _montrer_le_compte() -> void:
	if is_instance_valid(compteur):
		var part := float(accumulees) / ORBES_REQUISES
		compteur.changer("%d / %d" % [accumulees, ORBES_REQUISES], _couleur_compteur(part))


static func _couleur_compteur(part: float) -> Color:
	return Color(1.0, 0.8, 0.85).lerp(COULEUR_ORBE, clampf(part, 0.0, 1.0))


# Un grand éclair tombe du ciel quelque part dans la salle : tout l'écran s'illumine un instant.
func _eclair_dans_la_salle() -> void:
	var lieu := get_parent()
	if lieu == null:
		return
	var point := _point_au_hasard()
	TraitLumineux.eclair(lieu, point + Vector3(randf_range(-1.5, 1.5), 9.0, randf_range(-1.5, 1.5)),
		point, COULEUR_ECLAIR)
	DisqueExplosion.afficher(lieu, point, 0.9, COULEUR_ECLAIR)
	flash.color = COULEUR_FLASH
	var fondu := flash.create_tween().set_ignore_time_scale(true)
	fondu.tween_property(flash, "color:a", 0.0, 0.22)
	Ressenti.secouer(0.1)


# Le flash des éclairs : un voile clair sur tout l'écran (sa couleur s'ajoute à l'image).
func _creer_le_flash() -> void:
	var couche := CanvasLayer.new()
	couche.layer = TexteEcran.COUCHE - 1
	add_child(couche)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.color = Color(COULEUR_FLASH, 0.0)
	var melange := CanvasItemMaterial.new()
	melange.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flash.material = melange
	couche.add_child(flash)


# Le BREAK : le nuage éclate en gouttes rouges qui retombent (elles tombent au ralenti, comme
# le reste du jeu, pendant le ralenti du break).
func _eclater_le_nuage() -> void:
	var lieu := get_parent()
	if lieu == null:
		return
	EffetPonctuel.creer(SCENE_ECLAT, lieu, nuage.global_position, 1.8, COULEUR_ORBE)
	var gouttes := Node3D.new()
	gouttes.top_level = true
	lieu.add_child(gouttes)
	gouttes.global_position = nuage.global_position
	var formes: Array[MeshInstance3D] = []
	var vitesses: Array[Vector3] = []
	for i in NOMBRE_GOUTTES:
		var goutte := MeshInstance3D.new()
		goutte.mesh = forme_orbe
		goutte.material_override = materiau_orbe
		goutte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		goutte.scale = Vector3.ONE * randf_range(0.25, 0.5)
		gouttes.add_child(goutte)
		formes.append(goutte)
		var sens := Vector3(randf_range(-1.0, 1.0), randf_range(0.1, 1.0), randf_range(-1.0, 1.0))
		vitesses.append(sens.normalized() * randf_range(3.0, 7.5))
	var plancher := -nuage.global_position.y + 0.1
	var animation := gouttes.create_tween()
	animation.tween_method(_placer_les_gouttes.bind(formes, vitesses, plancher),
		0.0, DUREE_GOUTTES, DUREE_GOUTTES)
	animation.tween_callback(gouttes.queue_free)


# Au temps « t » (s) : chaque goutte suit sa courbe (lancée, puis la pesanteur), sans passer sous
# le sol (« plancher »), et rapetisse à la fin.
static func _placer_les_gouttes(t: float, formes: Array[MeshInstance3D], vitesses: Array[Vector3],
		plancher: float) -> void:
	var reste := clampf(1.0 - t / DUREE_GOUTTES, 0.0, 1.0)
	for i in formes.size():
		if not is_instance_valid(formes[i]):
			continue
		var place := vitesses[i] * t + Vector3.DOWN * 4.9 * t * t
		place.y = maxf(place.y, plancher)
		formes[i].position = place
		formes[i].scale = Vector3.ONE * 0.4 * sqrt(reste)


# Deux bandes face à la caméra : le fond sombre et le remplissage violet (vide au départ).
func _creer_la_barre() -> void:
	barre.top_level = true
	add_child(barre)
	var fond_forme := QuadMesh.new()
	fond_forme.size = Vector2(LARGEUR_BARRE + 0.08, EPAISSEUR_BARRE + 0.08)
	barre.add_child(_bande(fond_forme, COULEUR_FOND_BARRE, 0))
	forme_remplissage = QuadMesh.new()
	forme_remplissage.size = Vector2(0.0, EPAISSEUR_BARRE)
	barre.add_child(_bande(forme_remplissage, COULEUR_BREAK, 1))
	var titre := Label3D.new()
	titre.pixel_size = 0.006
	titre.font_size = 40
	titre.outline_size = 8
	titre.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	titre.no_depth_test = true
	titre.modulate = COULEUR_BREAK.lightened(0.35)
	titre.text = "BREAK"
	titre.position = Vector3(0.0, 0.25, 0.0)
	barre.add_child(titre)
	_montrer_la_barre()


static func _bande(forme: QuadMesh, couleur: Color, priorite: int) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	materiau.no_depth_test = true
	materiau.render_priority = priorite
	materiau.albedo_color = couleur
	var bande := MeshInstance3D.new()
	bande.mesh = forme
	bande.material_override = materiau
	bande.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return bande


# Tout s'efface (le nuage, les orbes, la barre).
func _disparaitre() -> void:
	fini = true
	for orbe in orbes:
		(orbe["forme"] as MeshInstance3D).queue_free()
	orbes.clear()
	queue_free()
