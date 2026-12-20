# cercle_canalisation.gd
# Le CERCLE MAGIQUE des canalisations (étape 416, demande du 20/12/2026 : « Ajoute le cercle magique
# sous tous les sorts / ennemis / alliés qui sont en canalisation ou qui sont la cible d'une
# canalisation »). Le même dessin que le cercle de l'envol du Marché noir : deux anneaux de
# lumière (celui du milieu tourne dans l'autre sens), une étoile à cinq branches et huit points.
# - poser(porteur, couleur, diametre, lanceur) : un cercle à plat sous « porteur » (il le suit :
#   c'est son enfant). « lanceur » = celui qui canalise : s'il disparaît, le cercle s'en va aussi
#   (le cercle posé sous une CIBLE ne reste jamais en plan).
# - retirer() : il rétrécit et disparaît. CercleCanalisation.enlever(cercle) fait de même sans
#   risque (même si le cercle n'existe plus).
# Rien qu'à voir : il ne change rien au jeu.
class_name CercleCanalisation
extends Node3D

## Tailles (m) conseillées : sous un héros ou un allié, sous un boss, sous une cible.
const DIAMETRE_HEROS: float = 2.4
const DIAMETRE_BOSS: float = 3.6
const DIAMETRE_CIBLE: float = 2.0
const HAUTEUR: float = 0.05
const VITESSE_ANNEAU: float = 1.1
const VITESSE_ETOILE: float = 2.6
const DUREE_APPARITION: float = 0.3
const DUREE_DISPARITION: float = 0.25

# La forme (un carré de 1 m, à plat) et les matériaux par couleur, partagés par tous les cercles.
static var _forme: PlaneMesh = null
static var _materiaux: Dictionary = {}

var couleur: Color = Color.WHITE
var diametre: float = DIAMETRE_HEROS
var lanceur: Node = null
var suit_un_lanceur: bool = false
var etoile := Node3D.new()
var en_retrait: bool = false
var animation: Tween = null


## Un cercle magique sous « porteur » (null si le porteur n'est pas là).
static func poser(porteur: Node3D, couleur_voulue: Color, diametre_voulu: float,
		lanceur_suivi: Node = null) -> CercleCanalisation:
	if not is_instance_valid(porteur) or not porteur.is_inside_tree():
		return null
	var cercle := CercleCanalisation.new()
	cercle.couleur = couleur_voulue
	cercle.diametre = diametre_voulu
	cercle.lanceur = lanceur_suivi
	cercle.suit_un_lanceur = lanceur_suivi != null
	porteur.add_child(cercle)
	return cercle


## Retire ce cercle (s'il existe encore). Variant : la variable peut garder un cercle libéré.
static func enlever(cercle: Variant) -> void:
	if is_instance_valid(cercle):
		(cercle as CercleCanalisation).retirer()


func _ready() -> void:
	position = Vector3.UP * HAUTEUR
	_construire()
	scale = Vector3.ONE * 0.05
	animation = create_tween()
	animation.tween_property(self, "scale", Vector3.ONE, DUREE_APPARITION) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	rotation.y += VITESSE_ANNEAU * delta
	etoile.rotation.y -= VITESSE_ETOILE * delta
	if suit_un_lanceur and not is_instance_valid(lanceur):
		retirer()


## Il rétrécit et disparaît.
func retirer() -> void:
	if en_retrait:
		return
	en_retrait = true
	suit_un_lanceur = false
	if animation != null:
		animation.kill()
	if not is_inside_tree():
		queue_free()
		return
	animation = create_tween()
	animation.tween_property(self, "scale", Vector3.ONE * 0.05, DUREE_DISPARITION)
	animation.tween_callback(queue_free)


# Deux anneaux, une étoile à cinq branches (dans l'anneau du milieu) et huit points lumineux.
func _construire() -> void:
	var materiaux := CercleCanalisation._materiaux_de(couleur)
	add_child(_plaque(diametre, materiaux[0]))
	add_child(etoile)
	etoile.add_child(_plaque(diametre * 0.7, materiaux[0]))
	var rayon_etoile := diametre * 0.3
	for i in 5:
		var a := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5.0) * rayon_etoile
		var b := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + 2) / 5.0) * rayon_etoile
		var bande := _plaque(1.0, materiaux[1])
		bande.scale = Vector3(0.07 * diametre / DIAMETRE_BOSS + 0.03, 1.0, a.distance_to(b))
		bande.position = (a + b) / 2.0
		bande.rotation.y = atan2(b.x - a.x, b.z - a.z)
		etoile.add_child(bande)
	for i in 8:
		var point := _plaque(diametre * 0.11, materiaux[2])
		point.position = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0) * diametre * 0.43
		add_child(point)


# Une plaque carrée posée à plat (« taille » m de côté).
func _plaque(taille: float, materiau: StandardMaterial3D) -> MeshInstance3D:
	if _forme == null:
		_forme = PlaneMesh.new()
		_forme.size = Vector2.ONE
	var plaque := MeshInstance3D.new()
	plaque.mesh = _forme
	plaque.material_override = materiau
	plaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plaque.scale = Vector3(taille, 1.0, taille)
	return plaque


# [anneau, bande, point] pour cette couleur (faits une seule fois par couleur).
static func _materiaux_de(couleur_voulue: Color) -> Array:
	var cle := couleur_voulue.to_html()
	if _materiaux.has(cle):
		return _materiaux[cle]
	var anneau := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_anneau(),
		couleur_voulue, true, false)
	var point := MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(),
		couleur_voulue, true, false)
	var bande := StandardMaterial3D.new()
	bande.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bande.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bande.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	bande.albedo_color = Color(couleur_voulue, 0.85)
	for materiau: StandardMaterial3D in [anneau, bande, point]:
		materiau.disable_receive_shadows = true
		GardeMateriaux.garder(materiau)
	var liste := [anneau, bande, point]
	_materiaux[cle] = liste
	return liste
