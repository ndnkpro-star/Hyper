# page_echiquier.gd
# UNE PAGE DU LIVRE de Gambit (étape 527) : une moitié du sol devient rouge, la zone se remplit
# depuis le milieu de la salle ; au tout dernier moment, une page géante en damier se tourne et
# s'abat dessus. Elle touche tout ce qui s'y trouve (pas pendant une roulade), et elle écrase les
# pions, des deux couleurs.
# Le nœud est au milieu de la salle, son côté « utile » vers +X (retourné si c'est l'autre moitié).
class_name PageEchiquier
extends FrappeAuSol

const COULEUR := Color(1.0, 0.27, 0.16)
const SHADER: Shader = preload("res://acteurs/effets/page_echiquier.gdshader")
## Le temps (s) que met la page à se tourner, et l'angle d'où elle part (rad).
const DUREE_TOUR: float = 0.55
const DEPART: float = deg_to_rad(165.0)

## La moitié du sol, vue de dessus (x et z, dans le monde).
var moitie: Rect2 = Rect2()
var page := MeshInstance3D.new()
var matiere_page := ShaderMaterial.new()


static func poser(par: Gambit, son_attaque: Attaque, centre: Vector3, sol: Rect2, cote: float,
		temps_annonce: float) -> PageEchiquier:
	var nouvelle := PageEchiquier.new()
	nouvelle.source = par
	nouvelle.attaque = son_attaque
	nouvelle.delai = temps_annonce
	var bord := sol.end.x if cote > 0.0 else sol.position.x
	nouvelle.moitie = Rect2(minf(centre.x, bord), sol.position.y, absf(bord - centre.x),
		sol.size.y)
	nouvelle.top_level = true
	nouvelle.position = Vector3(centre.x, 0.0, sol.get_center().y)
	nouvelle.rotation.y = 0.0 if cote > 0.0 else PI
	par.get_parent().add_child(nouvelle)
	return nouvelle


func _init() -> void:
	couleur = COULEUR
	scene_impact = null
	duree_effacement = 0.55


func _ready() -> void:
	super()
	var forme := PlaneMesh.new()
	forme.size = moitie.size
	forme.subdivide_width = 14
	# Sa reliure est au milieu de la salle.
	forme.center_offset = Vector3(moitie.size.x / 2.0, 0.0, 0.0)
	page.mesh = forme
	matiere_page.shader = SHADER
	matiere_page.set_shader_parameter(&"taille", moitie.size)
	page.material_override = matiere_page
	page.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	page.position.y = 0.12
	page.visible = false
	add_child(page)


## Elle ne tombera pas (Gambit a été sonnée).
func annuler() -> void:
	if not a_frappe:
		queue_free()


func _creer_disque(hauteur: float, materiau: Material) -> MeshInstance3D:
	(materiau as MateriauZone).rectangle(moitie.size.y, moitie.size.x).tournee(-PI / 2.0)
	var forme := PlaneMesh.new()
	forme.size = moitie.size
	forme.center_offset = Vector3(moitie.size.x / 2.0, 0.0, 0.0)
	var nappe := MeshInstance3D.new()
	nappe.mesh = forme
	nappe.material_override = materiau
	nappe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nappe.position.y = hauteur + 0.03
	add_child(nappe)
	return nappe


# La zone se remplit depuis la reliure ; à la fin, la page se tourne.
func _pendant_l_annonce(ecoule: float) -> void:
	var part := clampf(ecoule / maxf(delai, 0.01), 0.0, 1.0)
	remplissage.scale = Vector3(part, 1.0, 1.0)
	var tour := clampf((ecoule - delai + DUREE_TOUR) / DUREE_TOUR, 0.0, 1.0)
	page.visible = tour > 0.0
	if page.visible:
		page.rotation.z = DEPART * (1.0 - tour * tour)
		matiere_page.set_shader_parameter(&"courbe", 3.2 * sin(PI * tour))
		matiere_page.set_shader_parameter(&"opacite", 0.62)


func _frapper() -> void:
	super()
	disque.visible = false
	remplissage.visible = false
	page.rotation.z = 0.0
	matiere_page.set_shader_parameter(&"courbe", 0.0)
	Ressenti.secouer(0.8)
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var pion := noeud as PionGladiateur
		if pion != null and _dans_la_moitie(pion.global_position, 0.0):
			pion.s_effondrer()
	# La poussière jaillit tout le long du bord.
	for i in 5:
		var place := to_global(Vector3(moitie.size.x * 0.55, 0.0,
			moitie.size.y * (0.18 * i - 0.36)))
		EffetPonctuel.creer(FrappePiece.SCENE_CHUTE, get_parent(), place, 2.4,
			ImpactChute.couleur_du_sol(self))


func _pendant_l_effacement(fin: float) -> void:
	matiere_page.set_shader_parameter(&"opacite", 0.62 * (1.0 - fin))


func _peut_toucher(cible: Node3D, _marge: float = MARGE_CORPS) -> bool:
	if cible == null or not cible.has_method("recevoir_coup"):
		return false
	if cible.has_method("peut_etre_touche") and not cible.call("peut_etre_touche"):
		return false
	return _dans_la_moitie(cible.global_position, 0.0)


func _dans_la_moitie(point: Vector3, marge: float) -> bool:
	return moitie.grow(marge).has_point(Vector2(point.x, point.z))


# Le souffle de la page repousse vers le bord.
func _sens_vers(_cible: Node3D) -> Vector3:
	return global_basis.x
