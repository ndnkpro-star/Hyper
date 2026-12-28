# fleche_cataclysme.gd
# La FLÈCHE DU CATACLYSME de The Lover (étape 402) : une flèche de lumière de 3 m, pointe en
# forme de cœur, tirée sur l'ennemi qui a le plus de PV. Elle vire vers lui, traverse les murs et
# TRANSPERCE : chaque ennemi touché par son long corps reçoit le coup (150 dégâts, feu + eau),
# une seule fois. Étape 581 : elle passe à travers les boucliers des ennemis (pas ceux des boss) et
# fait TOMBER tous ceux qu'elle touche, même les boss. Une fois la cible touchée, elle file
# tout droit jusqu'au bout de sa portée.
# Faite en code (formes simples qui brillent, partagées par toutes les flèches).
class_name FlecheCataclysme
extends Node3D

const COULEUR: Color = Color(1.0, 0.55, 0.78)
const COULEUR_CORPS: Color = Color(1.0, 0.8, 0.92, 0.85)
const VITESSE: float = 20.0
const VIRAGE: float = 7.0
const PORTEE: float = 30.0
const RAYON_TOUCHE: float = 0.8
## Un boss touché reste à terre ce temps (s).
const DUREE_BOSS_A_TERRE: float = 2.0

static var _materiau_pointe: StandardMaterial3D = null
static var _materiau_corps: StandardMaterial3D = null

var source: Node3D
var joueur: Joueur
var cible: Variant = null
var attaque: Attaque
var longueur: float = 3.0
var multiplicateur: float = 1.0
var direction: Vector3 = Vector3.FORWARD
var distance_parcourue: float = 0.0
var deja_touches: Array[Node3D] = []


# Tire une flèche depuis « depart » vers « la_cible ».
static func tirer(
	lanceur: CompagnonAmour, la_cible: Ennemi, l_attaque: Attaque, depart: Vector3,
	la_longueur: float, le_multiplicateur: float
) -> void:
	var fleche := FlecheCataclysme.new()
	fleche.source = lanceur
	fleche.joueur = lanceur.joueur
	fleche.cible = la_cible
	fleche.attaque = l_attaque
	fleche.longueur = la_longueur
	fleche.multiplicateur = le_multiplicateur
	var vers := la_cible.global_position - depart
	vers.y = 0.0
	fleche.direction = vers.normalized() if vers.length() > 0.05 else Vector3.FORWARD
	fleche.top_level = true
	fleche.position = depart
	var lieu := lanceur.get_tree().current_scene
	lieu.add_child(fleche)
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, lieu, depart, 1.2, COULEUR)


func _ready() -> void:
	# Effacée au changement de salle (comme les pièges).
	add_to_group(&"pieges")
	_construire()
	_orienter()


func _physics_process(delta: float) -> void:
	# Elle vire vers sa cible tant qu'elle ne l'a pas touchée.
	if is_instance_valid(cible) and (cible as Ennemi).peut_etre_touche():
		var vers := (cible as Ennemi).global_position - global_position
		vers.y = 0.0
		if vers.length() > 0.1:
			direction = direction.slerp(vers.normalized(), clampf(VIRAGE * delta, 0.0, 1.0))
			direction = direction.normalized()
	var pas := direction * VITESSE * delta
	global_position += pas
	distance_parcourue += pas.length()
	_orienter()
	_toucher_en_chemin()
	if distance_parcourue >= PORTEE:
		queue_free()


# Les ennemis le long de son corps (de la pointe à la queue) reçoivent le coup.
func _toucher_en_chemin() -> void:
	var pointe := global_position
	var queue := global_position - direction * longueur
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or ennemi in deja_touches or not ennemi.peut_etre_touche():
			continue
		var centre := ennemi.global_position
		centre.y = pointe.y
		var proche := Geometry3D.get_closest_point_to_segment(centre, pointe, queue)
		if proche.distance_to(centre) > RAYON_TOUCHE:
			continue
		deja_touches.append(ennemi)
		_frapper(ennemi)


func _frapper(ennemi: Ennemi) -> void:
	if ennemi == cible:
		cible = null
	var lanceur: Node3D = source if is_instance_valid(source) else joueur
	if not is_instance_valid(lanceur) or attaque == null:
		return
	var coup := attaque.creer_coup(lanceur, direction)
	coup.degats *= multiplicateur
	coup.brise_tout = not ChasseAme.est_un_boss(ennemi)
	var bloquee := _tient_son_bouclier(ennemi)
	ennemi.recevoir_coup(coup)
	if not bloquee and ennemi.etat != Ennemi.Etat.MORT:
		_renverser.call_deferred(ennemi, direction)
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, get_parent(),
		ennemi.global_position + Vector3.UP * 0.8, 1.0, COULEUR)


# Un boss protégé en ce moment (cadran de la Veuve fermé, Gambit fermée, bouclier du Roi...).
static func _tient_son_bouclier(ennemi: Ennemi) -> bool:
	if not ChasseAme.est_un_boss(ennemi):
		return false
	return (ennemi.has_method("est_protege") and bool(ennemi.call("est_protege"))) \
		or ennemi.get("bouclier_actif") == true


# Il tombe par terre. Un boss s'effondre comme pour un BREAK, mais moins longtemps (sauf s'il est
# déjà à terre, ou s'il fait quelque chose que rien n'arrête). (Variant : il a pu disparaître.)
static func _renverser(touche: Variant, sens: Vector3) -> void:
	if not is_instance_valid(touche):
		return
	var ennemi := touche as Ennemi
	if ennemi is AnneauSerpent:
		ennemi = (ennemi as AnneauSerpent).tete
	if not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		return
	if ennemi is MainGeante:
		(ennemi as MainGeante).tomber_brisee(DUREE_BOSS_A_TERRE)
		return
	var boss := ennemi as Boss
	if boss == null:
		ProjectionEnnemi.faire_tomber(ennemi, sens)
	elif boss.peut_etre_brise() and boss.temps_etourdi() < DUREE_BOSS_A_TERRE:
		boss.tomber_brise(DUREE_BOSS_A_TERRE)


# Sa pointe (−Z) regarde où elle va.
func _orienter() -> void:
	if direction.length() > 0.01:
		global_basis = Basis.looking_at(direction, Vector3.UP)


func _construire() -> void:
	_preparer_les_materiaux()
	# Le corps : une longue tige de lumière, derrière la pointe.
	var tige := CylinderMesh.new()
	tige.top_radius = 0.06
	tige.bottom_radius = 0.06
	tige.height = longueur
	tige.radial_segments = 8
	tige.rings = 1
	_ajouter(tige, _materiau_corps, Vector3(0.0, 0.0, longueur * 0.5), Vector3(PI * 0.5, 0.0, 0.0))
	# Le halo autour de la tige.
	var halo := CylinderMesh.new()
	halo.top_radius = 0.04
	halo.bottom_radius = 0.16
	halo.height = longueur
	halo.radial_segments = 8
	halo.rings = 1
	_ajouter(halo, _materiau_corps, Vector3(0.0, 0.0, longueur * 0.5), Vector3(PI * 0.5, 0.0, 0.0))
	# La pointe en cœur : deux boules et un cône.
	for cote: float in [-1.0, 1.0]:
		var lobe := SphereMesh.new()
		lobe.radius = 0.17
		lobe.height = 0.34
		lobe.radial_segments = 10
		lobe.rings = 5
		_ajouter(lobe, _materiau_pointe, Vector3(0.12 * cote, 0.0, -0.08), Vector3.ZERO)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.27
	cone.height = 0.4
	cone.radial_segments = 10
	cone.rings = 1
	_ajouter(cone, _materiau_pointe, Vector3(0.0, 0.0, -0.3), Vector3(-PI * 0.5, 0.0, 0.0))
	# Les plumes, au bout.
	for cote: float in [-1.0, 1.0]:
		var plume := BoxMesh.new()
		plume.size = Vector3(0.3, 0.03, 0.45)
		_ajouter(plume, _materiau_pointe, Vector3(0.12 * cote, 0.0, longueur - 0.2),
			Vector3(0.0, 0.35 * cote, 0.0))


func _ajouter(forme: Mesh, materiau: Material, place: Vector3, angles: Vector3) -> void:
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.material_override = materiau
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	noeud.position = place
	noeud.rotation = angles
	add_child(noeud)


static func _preparer_les_materiaux() -> void:
	if _materiau_pointe != null:
		return
	_materiau_pointe = StandardMaterial3D.new()
	_materiau_pointe.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiau_pointe.albedo_color = COULEUR
	_materiau_corps = StandardMaterial3D.new()
	_materiau_corps.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_materiau_corps.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_materiau_corps.albedo_color = COULEUR_CORPS
	GardeMateriaux.garder(_materiau_pointe)
	GardeMateriaux.garder(_materiau_corps)
