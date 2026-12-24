# roue_loterie.gd
# La grande roue de la Loterie (étape 200 ; refaite à l'étape 519, demande du 24/12/2026 : « plus
# belle et plus théâtrale ») : une roue de laque et d'or, dans son petit théâtre penché vers la
# caméra (TheatreLoterie : cadre, rideaux, ampoules, projecteurs).
# Tout est construit en code, à partir de la liste des lots (« remplir »).
# - « tourner(index) » : la roue prend son élan à l'envers, fait plusieurs tours, ralentit... et,
#   une fois sur deux, hésite au bord de la part voisine avant de tomber sur ce lot. Les
#   chevilles d'or repoussent l'aiguille au passage. Le signal « arretee » prévient à la fin.
#   (Un appui sur Attaque accélère.)
# - « celebrer(index) » : la part gagnée clignote, tout s'allume, pluie d'or.
# - « disparaitre() » : les rideaux se ferment et le théâtre descend sous la scène.
class_name RoueLoterie
extends StaticBody3D

signal arretee(index: int)

const RAYON: float = 1.7
## La hauteur du centre de la roue (son axe).
const HAUTEUR_CENTRE: float = 2.15
## L'inclinaison du théâtre vers l'arrière (en degrés), pour la caméra vue de haut.
const INCLINAISON: float = 36.0
const COULEUR_OR: Color = Color(0.93, 0.7, 0.29)
const COULEUR_ANNONCE_OR: Color = Color(1.0, 0.86, 0.5)
## Les ampoules courent à cette allure : au repos, et au plus vite pendant le tirage.
const ALLURE_REPOS: float = 2.5
const ALLURE_TIRAGE: float = 16.0
## L'aiguille : une cheville la pousse quand elle est à moins de cette part d'une part de roue.
const PART_CONTACT: float = 0.16
const ANGLE_AIGUILLE: float = 0.55
const RETOUR_AIGUILLE: float = 9.0
## Une fois sur deux, la roue hésite au bord de la part d'avant.
const CHANCE_SUSPENSE: float = 0.5
const PROFONDEUR_TRAPPE: float = 7.0

## Durée d'un tirage (en secondes) et nombre de tours au moins.
@export var duree_tirage: float = 4.4
@export var tours: int = 5

var nombre_lots: int = 0
var en_rotation: bool = false
# Le pivot penché (tout le théâtre), le disque qui tourne et l'aiguille accrochée en haut.
var pivot: Node3D = null
var theatre: TheatreLoterie = null
var disque: Node3D = null
var aiguille: Node3D = null
var animation: Tween = null
var _angle_avant: float = 0.0


func _process(delta: float) -> void:
	if disque == null or nombre_lots == 0:
		return
	_bouger_l_aiguille(delta)
	var vitesse := absf(disque.rotation.z - _angle_avant) / maxf(delta, 0.001)
	_angle_avant = disque.rotation.z
	if en_rotation:
		theatre.allure = clampf(vitesse * 2.2, ALLURE_REPOS, ALLURE_TIRAGE)
		if animation != null and Input.is_action_just_pressed("attaque"):
			animation.set_speed_scale(3.0)


# Construit la roue : une part par lot, avec sa couleur et son emoji.
# « lots » : une liste de dictionnaires { "icone", "couleur" }.
func remplir(lots: Array[Dictionary]) -> void:
	nombre_lots = lots.size()
	_construire_le_socle()
	pivot = Node3D.new()
	pivot.position = Vector3(0.0, HAUTEUR_CENTRE, 0.0)
	pivot.rotation.x = deg_to_rad(-INCLINAISON)
	add_child(pivot)
	theatre = TheatreLoterie.new()
	pivot.add_child(theatre)
	disque = Node3D.new()
	# Au départ, l'aiguille est au milieu d'une part.
	disque.rotation.z = PI / nombre_lots
	pivot.add_child(disque)
	_construire_le_disque(lots)
	_construire_l_aiguille()


# Les rideaux s'ouvrent sur la roue (le héros approche).
func lever_les_rideaux() -> void:
	if not theatre.ouvert:
		theatre.ouvrir()


# Fait tourner la roue jusqu'au lot « index » (plusieurs tours, puis elle ralentit).
func tourner(index: int) -> void:
	if en_rotation or disque == null or nombre_lots == 0:
		return
	lever_les_rideaux()
	en_rotation = true
	var part := TAU / nombre_lots
	# L'aiguille est en haut. Le milieu de la part « index » est à l'angle (index + 0,5) × part,
	# compté dans le sens des aiguilles d'une montre depuis le haut ; on s'arrête un peu au
	# hasard dans la part (sans toucher ses bords).
	var cible := (index + 0.5) * part + randf_range(-0.22, 0.22) * part
	# On tourne dans le sens des aiguilles d'une montre : l'angle de rotation (z) diminue.
	var depart := disque.rotation.z
	var base := depart - TAU * tours
	var arrivee := base - fposmod(base - cible, TAU)
	animation = create_tween()
	# L'élan : un quart de part à l'envers.
	animation.tween_property(disque, "rotation:z", depart + 0.32, 0.55) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# EASE_OUT + TRANS_QUART : rapide au début, puis un long ralentissement.
	if randf() < CHANCE_SUSPENSE:
		# Elle s'arrête presque, une cheville contre l'aiguille... puis tombe du bon côté.
		var bord := arrivee - cible + (index + 1) * part + 0.05 * part
		animation.tween_property(disque, "rotation:z", bord, duree_tirage) \
			.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		animation.tween_interval(0.25)
		animation.tween_property(disque, "rotation:z", arrivee, 0.6) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		animation.tween_property(disque, "rotation:z", arrivee, duree_tirage) \
			.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	await animation.finished
	animation = null
	en_rotation = false
	theatre.allure = ALLURE_REPOS
	arretee.emit(index)


# Le lot gagné : sa part clignote, toutes les ampoules s'allument, pluie d'or.
func celebrer(index: int) -> void:
	theatre.feter()
	var part := TAU / nombre_lots
	var etabli := FormesDecor.new()
	for k in 10:
		var a := (index + k / 10.0) * part
		var b := (index + (k + 1) / 10.0) * part
		var u := Vector3(sin(a), cos(a), 0.0)
		var v := Vector3(sin(b), cos(b), 0.0)
		etabli.carre(u * 0.4, v * 0.4, v * RAYON, u * RAYON, Vector3.BACK, Color.WHITE)
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	matiere.albedo_color = Color(1.0, 0.85, 0.5, 0.0)
	var eclat := FormesDecor.montrer(disque, etabli.fermer(matiere))
	eclat.position.z = 0.13
	var clignotement := create_tween().set_loops(8)
	clignotement.tween_property(matiere, "albedo_color:a", 0.62, 0.12)
	clignotement.tween_property(matiere, "albedo_color:a", 0.12, 0.26)


# Les rideaux se ferment, puis tout le théâtre descend sous la scène ; il est ensuite retiré.
func disparaitre() -> void:
	theatre.fermer(0.6)
	await get_tree().create_timer(0.75, false).timeout
	var descente := create_tween()
	descente.tween_property(self, "position:y", position.y - PROFONDEUR_TRAPPE, 0.9) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await descente.finished
	queue_free()


# --- L'aiguille -------------------------------------------------------------------------------

# Une cheville est plantée au bord de chaque part. Quand elle arrive sous l'aiguille, elle la
# pousse vers la droite ; une fois passée, l'aiguille revient d'un coup.
func _bouger_l_aiguille(delta: float) -> void:
	var part := TAU / nombre_lots
	var reste := fposmod(disque.rotation.z, part) / part
	var voulu := 0.0
	if reste < PART_CONTACT:
		voulu = ANGLE_AIGUILLE * (1.0 - reste / PART_CONTACT)
	if voulu >= aiguille.rotation.z:
		aiguille.rotation.z = voulu
	else:
		aiguille.rotation.z = maxf(voulu, aiguille.rotation.z - RETOUR_AIGUILLE * delta)


func _construire_l_aiguille() -> void:
	var etabli := FormesDecor.new()
	# Une goutte d'or, la pointe en bas, et son rubis.
	var goutte := PackedVector2Array([
		Vector2(0.0, -0.62), Vector2(0.1, -0.3), Vector2(0.17, -0.08), Vector2(0.13, 0.1),
		Vector2(0.0, 0.17), Vector2(-0.13, 0.1), Vector2(-0.17, -0.08), Vector2(-0.1, -0.3),
	])
	etabli.profil(goutte, 0.1, Transform3D.IDENTITY, COULEUR_OR)
	etabli.boule(Vector3(0.0, -0.02, 0.06), Vector3(0.095, 0.095, 0.07), TheatreLoterie.RUBIS,
		0.0, true)
	aiguille = Node3D.new()
	aiguille.position = Vector3(0.0, RAYON + 0.44, 0.36)
	pivot.add_child(aiguille)
	FormesDecor.montrer(aiguille, etabli.fermer(FormesDecor.materiau_toon()), true)


# --- La roue ----------------------------------------------------------------------------------

func _construire_le_disque(lots: Array[Dictionary]) -> void:
	# Le corps (bois sombre) et la jante d'or, puis la face peinte (une seule image).
	var corps := CylinderMesh.new()
	corps.top_radius = RAYON
	corps.bottom_radius = RAYON
	corps.height = 0.16
	var matiere := StandardMaterial3D.new()
	matiere.albedo_color = TheatreLoterie.OR_SOMBRE
	StyleToon.rendre_toon(matiere)
	var forme := FormesDecor.montrer(disque, corps, true)
	forme.material_override = matiere
	forme.rotation.x = PI / 2.0
	FaceRoue.creer(disque, lots, RAYON)
	# Les chevilles d'or, une au bord de chaque part, et le moyeu : une étoile autour d'un rubis.
	var etabli := FormesDecor.new()
	for i in nombre_lots:
		var angle := TAU * i / nombre_lots
		var place := Vector3(sin(angle), cos(angle), 0.0) * (RAYON - 0.07)
		etabli.boule(place + Vector3.BACK * 0.15, Vector3.ONE * 0.062, COULEUR_OR)
	var moyeu := Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0.0, 0.0, 0.09))
	etabli.cone(Vector3.ZERO, 0.4, 0.36, 0.07, 20, TheatreLoterie.OR_SOMBRE, moyeu)
	etabli.cone(Vector3.UP * 0.07, 0.3, 0.24, 0.07, 20, COULEUR_OR, moyeu)
	etabli.cone(Vector3.UP * 0.14, 0.2, 0.18, 0.03, 20, TheatreLoterie.NOIR, moyeu)
	etabli.boule(Vector3(0.0, 0.0, 0.26), Vector3(0.14, 0.14, 0.09), TheatreLoterie.RUBIS, 0.0, true)
	FormesDecor.montrer(disque, etabli.fermer(FormesDecor.materiau_toon(false)))


# Le meuble : un grand coin de laque noire qui porte le théâtre penché, sa marche bordée d'or et
# un tapis de velours déroulé vers le public : épais (étape 531), il passe au-dessus des dalles du
# premier monde, qui dépassent de l'herbe de 5 cm (avant, il se mélangeait à elles).
func _construire_le_socle() -> void:
	var penche := deg_to_rad(INCLINAISON)
	var demi := TheatreLoterie.DEMI_LARGEUR + 0.1
	var bas := _point_penche(TheatreLoterie.BAS - 0.2, -0.5, penche)
	var haut := _point_penche(TheatreLoterie.HAUT + 0.1, -0.5, penche)
	var etabli := FormesDecor.new()
	var noir := TheatreLoterie.NOIR
	for cote: float in [-1.0, 1.0]:
		var x := Vector3(cote * demi, 0.0, 0.0)
		var pied_avant := Vector3(0.0, 0.0, bas.z)
		var pied_arriere := Vector3(0.0, 0.0, haut.z)
		etabli.triangle(x + bas, x + haut, x + pied_arriere, Vector3(cote, 0.0, 0.0), noir)
		etabli.triangle(x + bas, x + pied_arriere, x + pied_avant, Vector3(cote, 0.0, 0.0), noir)
	etabli.boite(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, bas.z + 0.2)),
		Vector3(demi * 2.0 + 0.9, 0.16, 1.5), TheatreLoterie.NOIR_CLAIR)
	etabli.boite(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.1, bas.z + 0.2)),
		Vector3(demi * 2.0 + 0.98, 0.045, 1.58), COULEUR_OR)
	# Le tapis : la marche, puis le sol.
	var devant := bas.z + 1.02
	for bande: Array in [[1.0, 0.085, COULEUR_OR], [0.86, 0.1, TheatreLoterie.VELOURS]]:
		var large := float(bande[0])
		var epaisseur := float(bande[1])
		var longueur := 2.1 - (1.0 - large)
		etabli.boite(
			Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, devant + longueur / 2.0)),
			Vector3(large * 2.0, epaisseur, longueur), bande[2] as Color
		)
	FormesDecor.montrer(self, etabli.fermer(FormesDecor.materiau_toon(false)), true)


# Un point du plan penché (sa hauteur dans ce plan, son avancée), dans le repère du meuble.
func _point_penche(y: float, z: float, penche: float) -> Vector3:
	return Vector3(
		0.0, HAUTEUR_CENTRE + y * cos(penche) + z * sin(penche),
		-y * sin(penche) + z * cos(penche)
	)
