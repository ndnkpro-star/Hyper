# kirin_marche_noir.gd
# Le KIRIN du Marché noir (étape 407, demande du 19/12/2026) : il canalise le sort Kirin 2
# pendant DUREE secondes (10 s). Un nuage rouge sombre gronde au-dessus de lui.
# - Des ORBES D'EAU ROUGES apparaissent au hasard sur le sol et filent vers lui. Une orbe qui
#   touche le héros lui fait perdre DEGATS_ORBE PV (5) et disparaît... mais une autre apparaît
#   aussitôt pour la remplacer : il en accumule toujours ORBES_REQUISES (50) à la fin.
# - À 50 orbes accumulées, le nuage FOUDROIE le héros : il meurt.
# - Le seul moyen de l'arrêter : la BARRE DE BREAK violette, sous lui. Elle se remplit avec les
#   dégâts qu'il reçoit pendant la canalisation ; à SEUIL_BREAK (2000) dégâts, la canalisation est
#   brisée (quand_brise : il est alors étourdi 3 s).
# Le Marché noir le crée (MarcheNoirBoss) et le prévient de ses dégâts (ajouter_degats).
# Tout est fabriqué par le code. Il est dans le groupe des effets du Marché noir.
class_name KirinMarcheNoir
extends Node3D

const DUREE: float = 10.0
const ORBES_REQUISES: int = 50
const DEGATS_ORBE: float = 5.0
const SEUIL_BREAK: float = 2000.0
## Chaque orbe met ce temps (s) à le rejoindre ; elles apparaissent jusqu'à DUREE - TRAJET.
const TRAJET: float = 1.6
## Une orbe qui remplace une orbe attrapée va plus vite (mais pas moins de TRAJET_MIN s).
const TRAJET_MIN: float = 0.35
const RAYON_TOUCHE: float = 0.7
const HAUTEUR_ORBE: float = 1.0
const HAUTEUR_NUAGE: float = 4.2
## Les orbes apparaissent au moins à cette distance (m) de lui, sinon dans ce rayon (salle d'essai).
const DISTANCE_MIN_ORBE: float = 3.5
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
var compteur := Label3D.new()
var barre := Node3D.new()
var forme_remplissage: QuadMesh = null
var forme_orbe := SphereMesh.new()
var materiau_orbe := StandardMaterial3D.new()
var materiau_nuage := StandardMaterial3D.new()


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
	ChiffreDegats.afficher_texte(self, "Kirin 2 !", COULEUR_ORBE)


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

# Elles apparaissent régulièrement jusqu'à DUREE - TRAJET (les 50 arrivent ainsi vers 10 s) ;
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
	var sol := Salle.limites_du_sol(source, 1.0)
	var centre := source.global_position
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
			_blesser(touche)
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


# Le héros perd 5 PV (tels quels : ni bonus de difficulté, ni réduction).
func _blesser(joueur: Joueur) -> void:
	if joueur.invincible:
		return
	Statistiques.noter_degats_subis(DEGATS_ORBE)
	joueur.points_de_vie.subir_degats(DEGATS_ORBE)
	ChiffreDegats.afficher(joueur, DEGATS_ORBE, COULEUR_ORBE)


# La fin des 10 s : les orbes encore en vol le rejoignent d'un coup (il en a toujours 50).
func _rassembler_les_dernieres() -> void:
	for orbe in orbes:
		(orbe["forme"] as MeshInstance3D).queue_free()
	orbes.clear()
	accumulees = ORBES_REQUISES
	compteur.text = "%d / %d" % [accumulees, ORBES_REQUISES]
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


# Le nuage frappe chaque héros : il meurt (ses PV tombent à 0, sauf en mode invincible).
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
		ChiffreDegats.afficher_texte(joueur, "Foudroiement !", COULEUR_ECLAIR, 40)
		if not joueur.invincible:
			var reste := joueur.points_de_vie.actuels
			Statistiques.noter_degats_subis(reste)
			joueur.points_de_vie.subir_degats(reste + 1.0)
	Ressenti.quand_explosion()
	if quand_finie.is_valid():
		quand_finie.call()
	_disparaitre()


# --- La barre de break -------------------------------------------------------------------

func _briser() -> void:
	fini = true
	for orbe in orbes:
		var forme := orbe["forme"] as MeshInstance3D
		EffetPonctuel.creer(SCENE_ECLAT, get_parent(), forme.global_position, 0.5, COULEUR_ORBE)
		forme.queue_free()
	orbes.clear()
	ChiffreDegats.afficher_texte(source, "BREAK !", COULEUR_BREAK, 44)
	Ressenti.quand_explosion()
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
func _animer(_delta: float) -> void:
	var part := float(accumulees) / ORBES_REQUISES
	var battement := 1.0 + 0.06 * sin(temps * 9.0)
	nuage.scale = Vector3.ONE * (0.8 + 0.6 * part) * battement
	materiau_nuage.albedo_color = COULEUR_NUAGE.lerp(COULEUR_ORBE, part * 0.6)
	compteur.text = "%d / %d" % [accumulees, ORBES_REQUISES]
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
	compteur.pixel_size = 0.01
	compteur.font_size = 40
	compteur.outline_size = 8
	compteur.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	compteur.no_depth_test = true
	compteur.modulate = COULEUR_ORBE.lightened(0.3)
	compteur.position = Vector3.UP * 1.0
	compteur.text = "0 / %d" % ORBES_REQUISES
	nuage.add_child(compteur)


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
