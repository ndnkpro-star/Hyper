# grande_aiguille.gd
# La GRANDE AIGUILLE de la Veuve de minuit (étape 503, adaptée à l'étape 507) : l'aiguille de son
# dos grandit jusqu'à 20 m et fait un tour complet de la salle, autour d'elle. Le seul abri est
# dans son dos, SOUS son cadran levé.
# 1. L'annonce : tout le sol rougit, l'abri s'allume en bleu, l'aiguille se déplie devant sa tête.
# 2. partir() : elle tourne, dans un sens tiré au hasard ; un rideau de lumière descend jusqu'au
#    sol. Elle passe AU-DESSUS du cadran levé, qui arrête le rideau.
# Chaque cible n'est jugée qu'une fois, quand l'aiguille passe sur elle : à l'abri, elle ne sent
# rien.
# LA ROULADE NE SUFFIT PAS : celui qui roule à ce moment-là est touché dès que sa roulade
# finit (pendant RATTRAPAGE secondes), sauf s'il a atteint l'abri.
# (Ce nœud est posé à ses pieds ; son avant, -Z, est la direction de l'abri.)
class_name GrandeAiguille
extends Node3D

const LONGUEUR: float = 20.0
const LARGEUR: float = 1.6
## Elle tourne à cette hauteur (m) : juste au-dessus d'elle (accroupie) et de son cadran levé.
const HAUTEUR: float = 4.1
## Où commence son rideau de lumière (m du centre) : au bord de son corps. (L'aiguille, elle, part
## du centre : elle tourne sur un axe planté dans le mécanisme.)
const DEPART: float = 1.6
## La moitié de la largeur de l'abri (m).
const DEMI_ABRI: float = 1.55
## Marge (radians) derrière l'aiguille : on ne la traverse pas en courant contre elle.
const MARGE: float = 0.2
## Temps (s) pendant lequel celui qui roulait peut encore être touché.
const RATTRAPAGE: float = 0.7
const DUREE_DEPLIAGE: float = 0.7
const DUREE_FONDU: float = 0.3
const COULEUR_DANGER := Color(1.0, 0.2, 0.12)
const COULEUR_ABRI := Color(0.25, 0.72, 1.0)
const COULEUR_AIGUILLE := Color(1.0, 0.78, 0.32)
## La traînée de lumière derrière elle : son angle (radians).
const ANGLE_TRAINEE: float = 0.75

# La forme de l'aiguille, faite une seule fois.
static var _forme_aiguille: ArrayMesh = null

# Réglés par le boss avant d'ajouter ce nœud à la salle.
var attaque: Attaque = null
var source: Ennemi = null
## Jusqu'où va l'abri (m d'elle) : la longueur de son cadran levé.
var longueur_abri: float = 5.4
var duree_tour: float = 3.0
## Le sol de la salle, vu de dessus (x, z).
var zone := Rect2()

var temps: float = 0.0
var en_marche: bool = false
var finie: bool = false
var sens: float = 1.0
# L'angle parcouru (0 → TAU).
var parcouru: float = 0.0
var deja_jugees: Array[Node3D] = []
# Ceux qui roulaient quand elle est passée : [la cible, le temps qu'il reste].
var a_rattraper: Array[Array] = []

var pivot := Node3D.new()
var axe: MeshInstance3D = null
var rideau_pres: MeshInstance3D = null
var matiere_danger: StandardMaterial3D = null
var matiere_abri: StandardMaterial3D = null
var matiere_rideau: StandardMaterial3D = null


func _ready() -> void:
	add_to_group(Ennemi.GROUPE_EFFETS)
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	sens = 1.0 if randf() < 0.5 else -1.0
	_dessiner_le_sol()
	_dessiner_l_abri()
	_dessiner_l_aiguille()


func _physics_process(delta: float) -> void:
	temps += delta
	if finie:
		return
	var alerte := clampf(temps / 1.7, 0.0, 1.0)
	matiere_danger.albedo_color.a = 0.1 + 0.16 * alerte + 0.05 * sin(temps * (8.0 + 10.0 * alerte))
	matiere_abri.albedo_color.a = 0.6 + 0.2 * sin(temps * 9.0)
	pivot.scale.z = clampf(temps / DUREE_DEPLIAGE, 0.02, 1.0)
	_rattraper(delta)
	if not en_marche:
		return
	var avant := parcouru
	parcouru = minf(parcouru + TAU * delta / maxf(duree_tour, 0.1), TAU)
	_tourner()
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			_juger(noeud as Node3D, avant)
	if parcouru >= TAU:
		finir()


# --- Ce que le boss demande ---------------------------------------------------------------

## L'élan est fini : elle se met à tourner.
func partir() -> void:
	en_marche = true
	matiere_rideau.albedo_color.a = 0.4
	Ressenti.secouer(0.5)


## Son tour est fini (ou le boss est interrompu) : elle s'efface.
func finir() -> void:
	if finie:
		return
	finie = true
	en_marche = false
	var fondu := create_tween().set_parallel(true)
	for matiere in [matiere_danger, matiere_abri, matiere_rideau]:
		fondu.tween_property(matiere, "albedo_color:a", 0.0, DUREE_FONDU)
	fondu.tween_property(pivot, "scale", Vector3(0.05, 0.05, 1.0), DUREE_FONDU)
	fondu.tween_property(axe, "scale", Vector3.ONE * 0.05, DUREE_FONDU)
	fondu.chain().tween_callback(queue_free)


## Ce point (dans le monde) est-il à l'abri, sous le cadran levé ?
func est_a_l_abri(point: Vector3) -> bool:
	var ici := to_local(point)
	return absf(ici.x) <= DEMI_ABRI and ici.z <= 0.3 and ici.z >= -longueur_abri - 0.1


# --- Qui est touché -----------------------------------------------------------------------

func _tourner() -> void:
	# Elle part du côté de la tête (PI), et passe sur l'abri à la moitié du tour.
	pivot.rotation.y = PI + sens * parcouru
	# Le cadran levé arrête le rideau de lumière au-dessus de l'abri.
	var devant := absf(wrapf(pivot.rotation.y, -PI, PI))
	rideau_pres.visible = devant > atan2(DEMI_ABRI, longueur_abri * 0.55)


# L'aiguille vient-elle de passer sur cette cible ?
func _juger(cible: Node3D, avant: float) -> void:
	if cible == null or cible in deja_jugees or not cible.has_method("recevoir_coup"):
		return
	var ici := to_local(cible.global_position)
	# L'angle que l'aiguille doit parcourir pour arriver sur elle.
	var angle := wrapf(sens * (atan2(-ici.x, -ici.z) - PI), 0.0, TAU)
	if angle < avant - MARGE or angle >= parcouru:
		return
	deja_jugees.append(cible)
	if est_a_l_abri(cible.global_position):
		return
	if _peut_toucher(cible):
		_frapper(cible)
	else:
		a_rattraper.append([cible, RATTRAPAGE])


func _rattraper(delta: float) -> void:
	for i in range(a_rattraper.size() - 1, -1, -1):
		var qui: Variant = a_rattraper[i][0]
		a_rattraper[i][1] = float(a_rattraper[i][1]) - delta
		var perdu := not is_instance_valid(qui) or float(a_rattraper[i][1]) <= 0.0
		if not perdu and est_a_l_abri((qui as Node3D).global_position):
			perdu = true
		if not perdu and _peut_toucher(qui as Node3D):
			_frapper(qui as Node3D)
			perdu = true
		if perdu:
			a_rattraper.remove_at(i)


func _peut_toucher(cible: Node3D) -> bool:
	return not cible.has_method("peut_etre_touche") or bool(cible.call("peut_etre_touche"))


# Le coup pousse dans le sens où tourne l'aiguille.
func _frapper(cible: Node3D) -> void:
	var rayon := cible.global_position - global_position
	rayon.y = 0.0
	var pousse := Vector3.UP.cross(rayon) * sens
	if pousse.length() < 0.01:
		pousse = Vector3.FORWARD
	var lanceur: Ennemi = source if is_instance_valid(source) else null
	cible.call("recevoir_coup", attaque.creer_coup(lanceur, pousse.normalized()))


# --- Ce qu'on voit ------------------------------------------------------------------------

# Tout le sol de la salle, en rouge.
func _dessiner_le_sol() -> void:
	var plan := PlaneMesh.new()
	plan.size = zone.size if zone.has_area() else Vector2(40.0, 40.0)
	matiere_danger = _matiere_plate(Color(COULEUR_DANGER, 0.1), -6)
	var sol := _ajouter(self, plan, matiere_danger)
	sol.top_level = true
	var milieu := zone.get_center() if zone.has_area() else \
		Vector2(global_position.x, global_position.z)
	sol.global_transform = Transform3D(Basis.IDENTITY,
		Vector3(milieu.x, global_position.y + 0.035, milieu.y))


# L'abri : une bande bleue dans son dos, et son nom.
func _dessiner_l_abri() -> void:
	var longueur := longueur_abri - 0.6
	var plan := PlaneMesh.new()
	plan.size = Vector2(DEMI_ABRI * 2.0, longueur)
	matiere_abri = _matiere_plate(Color(COULEUR_ABRI, 0.7), 2)
	var bande := _ajouter(self, plan, matiere_abri)
	bande.position = Vector3(0.0, 0.08, -(longueur_abri - longueur / 2.0))
	var nom := Label3D.new()
	nom.text = "Abri"
	nom.font = StyleVerre.police_titres()
	nom.font_size = ChiffreDegats.POLICE_UNIQUE
	nom.outline_size = 16
	nom.pixel_size = 0.011
	nom.modulate = COULEUR_ABRI.lightened(0.35)
	nom.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nom.no_depth_test = true
	# (Devant tout ce qui est transparent, le cadran levé compris, et au bout de l'abri.)
	nom.render_priority = 20
	nom.outline_render_priority = 19
	nom.position = Vector3(0.0, 0.5, 0.5 - longueur_abri)
	add_child(nom)


func _dessiner_l_aiguille() -> void:
	add_child(pivot)
	pivot.rotation.y = PI
	pivot.scale.z = 0.02
	if _forme_aiguille == null:
		_forme_aiguille = _fabriquer_l_aiguille()
	var forme := _ajouter(pivot, _forme_aiguille, FormesDecor.materiau_toon())
	forme.position.y = HAUTEUR
	# L'axe ne s'allonge pas avec elle : il est posé à côté du pivot.
	axe = _ajouter(self, _fabriquer_l_axe(), FormesDecor.materiau_toon())
	axe.position.y = HAUTEUR
	# Le rideau de lumière, de l'aiguille jusqu'au sol : une part près du boss (que le cadran levé
	# peut arrêter), et tout le reste.
	matiere_rideau = _matiere_plate(Color(COULEUR_AIGUILLE, 0.14), 1)
	rideau_pres = _ajouter(pivot, _rideau(DEPART, longueur_abri + 0.3), matiere_rideau)
	_ajouter(pivot, _rideau(longueur_abri + 0.3, LONGUEUR), matiere_rideau)
	var matiere_trainee := _matiere_plate(Color(COULEUR_AIGUILLE, 0.6), 1)
	matiere_trainee.vertex_color_use_as_albedo = true
	var trainee := _ajouter(pivot, _trainee(), matiere_trainee)
	trainee.position.y = 0.1


# La même forme que dans la commande : 20 m, droite, une pointe de flèche au bout (vers -Z).
static func _fabriquer_l_aiguille() -> ArrayMesh:
	var f := FormesDecor.new()
	var laiton := COULEUR_AIGUILLE
	var pointe := LONGUEUR - 2.6
	f.boite(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, (1.1 - pointe) / 2.0)),
		Vector3(LARGEUR * 0.42, 0.34, pointe + 1.1), laiton, 0.7)
	var fleche := PackedVector2Array([Vector2(-LARGEUR * 0.8, 0.0), Vector2(0.0, 2.6),
		Vector2(LARGEUR * 0.8, 0.0), Vector2(0.0, 0.5)])
	f.profil(fleche, 0.4, Transform3D(Basis(Vector3.RIGHT, -PI / 2.0),
		Vector3(0.0, 0.2, -pointe + 0.4)), laiton)
	return f.fermer(null)


# Son axe : une tige de laiton plantée dans le mécanisme, et un moyeu rond à tête de rubis.
static func _fabriquer_l_axe() -> ArrayMesh:
	var f := FormesDecor.new()
	f.cone(Vector3(0.0, -1.5, 0.0), 0.24, 0.24, 1.5, 10, Color(0.62, 0.36, 0.2))
	f.cone(Vector3(0.0, -0.24, 0.0), 0.74, 0.74, 0.48, 18, Color(0.78, 0.5, 0.24))
	f.cone(Vector3(0.0, 0.24, 0.0), 0.36, 0.24, 0.14, 12, FormesVeuve.RUBIS)
	return f.fermer(null)


# Un mur de lumière debout, le long de l'aiguille, de « debut » à « fin » mètres.
func _rideau(debut: float, fin: float) -> ArrayMesh:
	var a := Vector3(0.0, 0.02, -debut)
	var b := Vector3(0.0, 0.02, -fin)
	var haut := Vector3.UP * (HAUTEUR + 0.1)
	return _triangles(PackedVector3Array([a, b, b + haut, a, b + haut, a + haut]),
		PackedColorArray())


# Un éventail de lumière au sol, derrière elle, de plus en plus pâle.
func _trainee() -> ArrayMesh:
	var points := PackedVector3Array()
	var teintes := PackedColorArray()
	const PARTS: int = 6
	for i in PARTS:
		for rang: Array in [[0, i], [1, i], [1, i + 1], [0, i], [1, i + 1], [0, i + 1]]:
			var part := float(rang[1]) / PARTS
			var direction := Vector3.FORWARD.rotated(Vector3.UP, -sens * ANGLE_TRAINEE * part)
			points.append(direction * (LONGUEUR if rang[0] == 1 else longueur_abri + 0.3))
			teintes.append(Color(1.0, 1.0, 1.0, (1.0 - part) * (1.0 - part)))
	return _triangles(points, teintes)


func _triangles(points: PackedVector3Array, teintes: PackedColorArray) -> ArrayMesh:
	var tableaux: Array = []
	tableaux.resize(Mesh.ARRAY_MAX)
	tableaux[Mesh.ARRAY_VERTEX] = points
	if not teintes.is_empty():
		tableaux[Mesh.ARRAY_COLOR] = teintes
	var forme := ArrayMesh.new()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tableaux)
	return forme


# Une couleur à plat, transparente, qui ne dépend pas de la lumière.
func _matiere_plate(teinte: Color, priorite: int) -> StandardMaterial3D:
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere.cull_mode = BaseMaterial3D.CULL_DISABLED
	matiere.albedo_color = teinte
	matiere.render_priority = priorite
	return matiere


func _ajouter(parent: Node3D, forme: Mesh, matiere: Material) -> MeshInstance3D:
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.material_override = matiere
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(noeud)
	return noeud
