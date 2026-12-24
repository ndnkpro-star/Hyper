# lame_harpon.gd
# L'épée lancée au bout de sa chaîne (étape 520, Harpon de lame) : la lame et les maillons tendus
# jusqu'à la main du héros. Un dessin seulement : TechniqueHarpon la déplace (placer()).
# Faite de formes simples : les coéquipiers la voient aussi (RefletsReseau).
class_name LameHarpon
extends Node3D

const MAILLONS: int = 11
const COULEUR_ACIER := Color(0.86, 0.89, 0.95)
const COULEUR_GARDE := Color(0.95, 0.76, 0.32)
const COULEUR_CHAINE := Color(0.5, 0.52, 0.6)

static var _maillon: TorusMesh = null

var lame: Node3D = null
var maillons: Array[MeshInstance3D] = []


func _ready() -> void:
	top_level = true
	lame = Node3D.new()
	add_child(lame)
	var acier := _materiau(COULEUR_ACIER)
	var dore := _materiau(COULEUR_GARDE)
	_ajouter(Vector3(0.11, 0.035, 0.72), Vector3(0.0, 0.0, -0.42), acier)
	_ajouter(Vector3(0.05, 0.03, 0.16), Vector3(0.0, 0.0, -0.84), acier)
	_ajouter(Vector3(0.34, 0.06, 0.07), Vector3.ZERO, dore)
	_ajouter(Vector3(0.06, 0.06, 0.22), Vector3(0.0, 0.0, 0.14), dore)
	if _maillon == null:
		_maillon = TorusMesh.new()
		_maillon.inner_radius = 0.045
		_maillon.outer_radius = 0.085
		_maillon.rings = 8
		_maillon.ring_segments = 5
	var fer := _materiau(COULEUR_CHAINE)
	for i in MAILLONS:
		var maillon := MeshInstance3D.new()
		maillon.mesh = _maillon
		maillon.material_override = fer
		maillon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(maillon)
		maillons.append(maillon)


# La lame est en « pointe » (sa garde), tournée vers « sens » ; la chaîne va jusqu'à « main ».
func placer(main: Vector3, pointe: Vector3, sens: Vector3, vrille: float) -> void:
	if lame == null:
		return
	lame.global_transform = Transform3D(
		Basis.looking_at(sens, Vector3.UP) * Basis(Vector3.BACK, vrille), pointe)
	var fil := pointe - main
	var tendue := fil.length() > 0.2
	var axe := fil.normalized() if tendue else sens
	var debout := Basis.looking_at(axe, Vector3.UP)
	for i in maillons.size():
		var part := (i + 0.5) / maillons.size()
		var maillon := maillons[i]
		maillon.visible = tendue
		# Un maillon sur deux est tourné d'un quart de tour, et la chaîne pend un peu.
		var base := debout * Basis(Vector3.BACK, PI / 2.0 * (i % 2)) \
			* Basis.from_scale(Vector3(1.0, 1.0, 1.35))
		var creux := Vector3.DOWN * sin(PI * part) * 0.12
		maillon.global_transform = Transform3D(base, main + fil * part + creux)


func _ajouter(taille: Vector3, place: Vector3, materiau: Material) -> void:
	var boite := BoxMesh.new()
	boite.size = taille
	var piece := MeshInstance3D.new()
	piece.mesh = boite
	piece.material_override = materiau
	piece.position = place
	lame.add_child(piece)


static func _materiau(couleur: Color) -> StandardMaterial3D:
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = couleur
	StyleToon.habiller(materiau)
	return materiau
