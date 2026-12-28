# materiau_zone.gd
# LE TRAIT DE LUMIÈRE : la matière de toutes les zones au sol (là où un coup touche), voir
# zone_lumiere.gdshader. Elle remplace le StandardMaterial3D d'avant, et s'en sert pareil :
# albedo_color (la couleur, et son opacité) peut changer à chaque image, même dans un tween.
# On lui dit d'abord sa forme : part(), rectangle(), croix() ou unie().
class_name MateriauZone
extends ShaderMaterial

enum Forme { PART, RECTANGLE, CROIX, UNIE }

const SHADER: Shader = preload("res://systemes/visuel/zone_lumiere.gdshader")

# Les plaques (deux triangles) déjà fabriquées, partagées. Clé : le rectangle couvert (m).
static var _plaques: Dictionary = {}

var albedo_color := Color(1.0, 0.45, 0.1, 0.45):
	set(valeur):
		albedo_color = valeur
		set_shader_parameter(&"couleur", valeur)
## L'opacité à partir de laquelle la zone est bien visible (0,45 : celle d'un coup du héros).
var pleine: float = 0.45:
	set(valeur):
		pleine = valeur
		set_shader_parameter(&"pleine", valeur)
## Où en est le front de lumière, de 0 à 1 (quand il touche le bord, le coup part) ; -1 : pas de
## front.
var avancement: float = -1.0:
	set(valeur):
		if valeur != avancement:
			avancement = valeur
			set_shader_parameter(&"avancement", valeur)
## 1 : le coup vient de tomber, toute la zone est pleine de lumière.
var eclat: float = 0.0:
	set(valeur):
		if valeur != eclat:
			eclat = valeur
			set_shader_parameter(&"eclat", valeur)
## Vrai : la forme qui porte cette matière EST le front (on l'agrandit de 0 jusqu'au bord).
var remplissage: bool = false:
	set(valeur):
		remplissage = valeur
		set_shader_parameter(&"remplissage", valeur)

# Le rectangle que la forme couvre, vu de dessus (x, et y = l'avant).
var _couvre := Rect2(-1.0, -1.0, 2.0, 2.0)


func _init() -> void:
	shader = SHADER
	albedo_color = albedo_color


## Une part de cercle devant le personnage (360 = un disque), au bout d'un couloir s'il y en a un.
func part(rayon: float, angle_degres: float = 360.0, couloir: float = 0.0) -> MateriauZone:
	var demi := deg_to_rad(angle_degres) / 2.0
	_regler(Forme.PART, rayon, 0.0)
	set_shader_parameter(&"demi_angle", demi if angle_degres < 359.0 else 4.0)
	set_shader_parameter(&"couloir", couloir)
	var cote := rayon * sin(minf(demi, PI / 2.0))
	var bas := minf(rayon * cos(minf(demi, PI)) + couloir, 0.0)
	_couvre = Rect2(-cote, bas, 2.0 * cote, couloir + rayon - bas)
	return self


## Un rectangle devant le personnage ; « autour » : avec un disque de ce rayon autour de lui.
func rectangle(largeur: float, longueur: float, autour: float = 0.0) -> MateriauZone:
	_regler(Forme.RECTANGLE, longueur, largeur / 2.0)
	set_shader_parameter(&"autour", autour if autour > largeur / 2.0 else 0.0)
	var cote := maxf(largeur / 2.0, autour)
	_couvre = Rect2(-cote, -autour, 2.0 * cote, longueur + autour)
	return self


## Une croix : quatre branches de « rayon » m, larges de « largeur » m ; « tour » : l'angle (rad).
func croix(largeur: float, rayon: float, tour: float = 0.0) -> MateriauZone:
	_regler(Forme.CROIX, rayon, largeur / 2.0)
	set_shader_parameter(&"tour", tour)
	_couvre = Rect2(-rayon, -rayon, 2.0 * rayon, 2.0 * rayon)
	return self


## Une couleur unie, comme avant : pour une forme dessinée ailleurs (la silhouette de craie).
func unie() -> MateriauZone:
	set_shader_parameter(&"forme", Forme.UNIE)
	return self


## Tourner la forme (rad) : la page de Gambit se remplit vers +X (-PI / 2).
func tournee(angle: float) -> MateriauZone:
	set_shader_parameter(&"tour", angle)
	return self


## La forme à mettre dans le MeshInstance3D : une plaque de deux triangles, à la bonne taille.
func plaque() -> Mesh:
	var marge := _couvre.grow(0.03)
	var cle := Rect2(marge.position.snappedf(0.01), marge.size.snappedf(0.01))
	var forme := _plaques.get(cle) as PlaneMesh
	if forme == null:
		if _plaques.size() > 60:
			_plaques.clear()
		forme = PlaneMesh.new()
		forme.size = cle.size
		var milieu := cle.get_center()
		forme.center_offset = Vector3(milieu.x, 0.0, -milieu.y)
		_plaques[cle] = forme
	return forme


func _regler(forme: Forme, rayon: float, demi_largeur: float) -> void:
	set_shader_parameter(&"forme", forme)
	set_shader_parameter(&"rayon", rayon)
	set_shader_parameter(&"demi_largeur", demi_largeur)
	set_shader_parameter(&"couloir", 0.0)
	set_shader_parameter(&"autour", 0.0)
