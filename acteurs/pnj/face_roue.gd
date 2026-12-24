# face_roue.gd
# La face de la grande roue de la Loterie (étape 273, fluidité) : ses parts colorées, leurs
# séparations dorées, et pour chaque part son emoji (au bord) et son texte (plus près du centre).
# Étape 519 : des parts en pierres précieuses (dégradés), des joncs d'or, des médaillons.
# Tout est dessiné UNE SEULE FOIS dans une image (un SubViewport, une « fenêtre » hors écran
# qui ne se redessine pas), et cette image est collée sur un disque : 1 seul dessin par image
# de jeu. Avant, chaque séparation et chaque texte était un objet 3D à part (une soixantaine de
# dessins par image) : la salle de la Loterie ramait sur téléphone.
# FaceRoue.creer(disque, lots, rayon) : ajoute la face au disque qui tourne. Le nœud FaceRoue
# lui-même est la « toile » (un Control) qu'on dessine dans l'image, avec _draw().
class_name FaceRoue
extends Control

# Taille de l'image (en pixels, carrée) : assez pour des textes nets quand la caméra s'approche.
const TAILLE_IMAGE: int = 1024
# Nombre de côtés du disque (et de petits morceaux d'arc de chaque part).
const COTES_DISQUE: int = 64
const PAS_PAR_PART: int = 10
const COULEUR_OR: Color = Color(0.96, 0.75, 0.34)
const COULEUR_OR_SOMBRE: Color = Color(0.55, 0.35, 0.12)
const COULEUR_TEXTE: Color = Color(1.0, 0.93, 0.76)
const COULEUR_CONTOUR: Color = Color(0.07, 0.03, 0.06)
const COULEUR_FOND: Color = Color(0.09, 0.06, 0.1)
const POLICE_TITRE: String = "res://interface/polices/titres.ttf"
# Les places et tailles des dessins, en parts du rayon de la roue (étape 519 : laque et or).
const BORD_PARTS: float = 0.9
const RAYON_MEDAILLON: float = 0.72
const TAILLE_MEDAILLON: float = 0.145
const RAYON_TEXTE: float = 0.46
const DEBUT_SEPARATION: float = 0.2
const LARGEUR_SEPARATION: float = 0.02
# Hauteur des lettres : celle de l'emoji, et celle du texte quand il y a 8 lots ou moins.
const HAUTEUR_EMOJI: float = 0.18
const HAUTEUR_TEXTE: float = 0.165
const EPAISSEUR_CONTOUR: float = 0.035
# La face est juste devant le corps en bois de la roue.
const ECART_DEVANT: float = 0.09

# Les lots { "icone", "texte", "couleur" } et le rayon de la roue (m), réglés par creer().
var lots: Array[Dictionary] = []
var rayon: float = 1.7


# Crée la face de la roue (un disque de ce rayon) et l'ajoute à « disque ».
# « lots » : une liste de dictionnaires { "icone", "texte", "couleur" }.
static func creer(disque: Node3D, les_lots: Array[Dictionary], le_rayon: float) -> MeshInstance3D:
	# La fenêtre hors écran : fond transparent, sans 3D, dessinée une seule fois.
	var vue := SubViewport.new()
	vue.name = "ImageFace"
	vue.size = Vector2i(TAILLE_IMAGE, TAILLE_IMAGE)
	vue.transparent_bg = true
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ONCE
	# La toile : la fenêtre la dessine une fois (_draw, plus bas).
	var toile := FaceRoue.new()
	toile.lots = les_lots
	toile.rayon = le_rayon
	toile.size = Vector2(TAILLE_IMAGE, TAILLE_IMAGE)
	toile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vue.gui_disable_input = true
	vue.add_child(toile)
	disque.add_child(vue)
	# Le disque qui montre l'image (opaque : le même genre de matériau que le décor).
	var materiau := StandardMaterial3D.new()
	materiau.albedo_texture = vue.get_texture()
	materiau.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	StyleToon.rendre_toon(materiau)
	var face := MeshInstance3D.new()
	face.name = "Face"
	face.mesh = _disque(le_rayon)
	face.material_override = materiau
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	face.position = Vector3(0.0, 0.0, ECART_DEVANT)
	disque.add_child(face)
	return face


# Un disque plat face à +z, dont l'image couvre tout le carré autour de lui.
static func _disque(rayon_disque: float) -> ArrayMesh:
	var outil := SurfaceTool.new()
	outil.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in COTES_DISQUE:
		var a := TAU * i / COTES_DISQUE
		var b := TAU * (i + 1) / COTES_DISQUE
		# Le centre, puis deux points du bord (sens des aiguilles d'une montre, vu de face).
		for point: Vector2 in [Vector2.ZERO, Vector2(sin(a), cos(a)), Vector2(sin(b), cos(b))]:
			outil.set_normal(Vector3.BACK)
			# L'image : (0, 0) en haut à gauche, (1, 1) en bas à droite.
			outil.set_uv(Vector2(0.5 + point.x * 0.5, 0.5 - point.y * 0.5))
			outil.add_vertex(Vector3(point.x, point.y, 0.0) * rayon_disque)
	return outil.commit()


# Dessine la face dans l'image. Un angle se compte depuis le haut, dans le sens des aiguilles
# d'une montre (comme sur la roue) ; dans l'image, y descend.
func _draw() -> void:
	var nombre := lots.size()
	if nombre == 0:
		return
	var centre := Vector2.ONE * TAILLE_IMAGE / 2.0
	# Pixels pour un rayon de roue.
	var echelle := TAILLE_IMAGE / 2.0
	var part := TAU / nombre
	# La laque noire du bord.
	draw_circle(centre, echelle, COULEUR_FOND)
	# Les parts : une pierre précieuse chacune, sombre au centre et vive au bord.
	for i in nombre:
		_dessiner_une_part(centre, echelle, i * part, part, lots[i]["couleur"] as Color)
	# Deux joncs d'or au bord, un autre autour du moyeu.
	_cercle(centre, BORD_PARTS * echelle, 0.03 * echelle, COULEUR_OR_SOMBRE)
	_cercle(centre, BORD_PARTS * echelle, 0.016 * echelle, COULEUR_OR)
	_cercle(centre, 0.985 * echelle, 0.02 * echelle, COULEUR_OR)
	_cercle(centre, 0.3 * echelle, 0.012 * echelle, COULEUR_OR)
	# Les séparations dorées, puis le médaillon et le texte de chaque part.
	var police := get_theme_default_font()
	var police_titre := load(POLICE_TITRE) as Font
	var taille_emoji := roundi(HAUTEUR_EMOJI * echelle)
	# Plus de 8 lots : les parts sont plus étroites, le texte un peu plus petit.
	var taille_texte := roundi(HAUTEUR_TEXTE * echelle * minf(1.0, 8.0 / nombre))
	var contour := roundi(EPAISSEUR_CONTOUR * echelle)
	for i in nombre:
		var direction := _direction(i * part)
		for filet: Array in [[1.0, COULEUR_OR_SOMBRE], [0.45, COULEUR_OR]]:
			draw_line(
				centre + direction * DEBUT_SEPARATION * echelle,
				centre + direction * BORD_PARTS * echelle, filet[1] as Color,
				LARGEUR_SEPARATION * echelle * float(filet[0]), true
			)
		var milieu := i * part + part / 2.0
		var lieu := centre + _direction(milieu) * RAYON_MEDAILLON * echelle
		var couleur := lots[i]["couleur"] as Color
		draw_circle(lieu, TAILLE_MEDAILLON * echelle, COULEUR_OR)
		draw_circle(lieu, (TAILLE_MEDAILLON - 0.016) * echelle, couleur.darkened(0.72))
		_ecrire(police, str(lots[i]["icone"]), taille_emoji, 0, lieu, milieu)
		_ecrire(police_titre, str(lots[i]["texte"]), taille_texte, contour,
			centre + _direction(milieu) * RAYON_TEXTE * echelle, milieu)
	draw_set_transform(Vector2.ZERO)


# Une part : des petits morceaux en dégradé (4 couleurs par morceau), un liseré sombre au bord.
func _dessiner_une_part(centre: Vector2, echelle: float, debut: float, part: float,
		couleur: Color) -> void:
	var etages: Array[Array] = [
		[0.0, couleur.darkened(0.78)], [0.42, couleur.darkened(0.45)],
		[0.8, couleur], [BORD_PARTS, couleur.darkened(0.3)],
	]
	for k in PAS_PAR_PART:
		var u := _direction(debut + k * part / PAS_PAR_PART)
		var v := _direction(debut + (k + 1) * part / PAS_PAR_PART)
		for e in etages.size() - 1:
			var dedans := float(etages[e][0]) * echelle
			var dehors := float(etages[e + 1][0]) * echelle
			var sombre := etages[e][1] as Color
			var vive := etages[e + 1][1] as Color
			var points := PackedVector2Array([centre + u * dehors, centre + v * dehors])
			var teintes := PackedColorArray([vive, vive, sombre])
			points.append(centre + v * dedans)
			if dedans > 0.0:
				points.append(centre + u * dedans)
				teintes.append(sombre)
			draw_polygon(points, teintes)


func _cercle(centre: Vector2, rayon_cercle: float, epaisseur: float, couleur: Color) -> void:
	draw_arc(centre, rayon_cercle, 0.0, TAU, 96, couleur, epaisseur, true)


# La direction (dans l'image) d'un angle compté depuis le haut, dans le sens des aiguilles
# d'une montre.
static func _direction(angle: float) -> Vector2:
	return Vector2(sin(angle), -cos(angle))


# Écrit un texte centré sur « lieu », son haut tourné vers le bord de la roue (comme sur une
# vraie roue), avec un contour sombre pour bien le lire sur toutes les couleurs.
func _ecrire(
	police: Font, texte: String, taille: int, contour: int, lieu: Vector2,
	angle: float
) -> void:
	if texte.is_empty() or police == null:
		return
	draw_set_transform(lieu, angle)
	var largeur := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x + 4.0
	# La ligne de base : le texte est centré en hauteur sur « lieu ».
	var base := (police.get_ascent(taille) - police.get_descent(taille)) / 2.0
	var depart := Vector2(-largeur / 2.0, base)
	if contour > 0:
		draw_string_outline(police, depart, texte, HORIZONTAL_ALIGNMENT_CENTER, largeur,
			taille, contour, COULEUR_CONTOUR)
	# (Un emoji garde ses propres couleurs : on ne teinte que les textes.)
	draw_string(police, depart, texte, HORIZONTAL_ALIGNMENT_CENTER, largeur, taille,
		COULEUR_TEXTE if contour > 0 else Color.WHITE)
