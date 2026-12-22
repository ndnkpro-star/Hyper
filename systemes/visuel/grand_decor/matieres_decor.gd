# matieres_decor.gd
# Les matières spéciales des grands décors (étape 448) : la glace transparente, la lave qui palpite,
# le verre des vitraux, les fresques peintes. Dans un modèle de l'atelier 3D, une partie spéciale
# est un objet à part avec un nom convenu (« Glace », « Lave », « Verre »...) : c'est ce nom qui
# donne la matière. « Grille » et « Feuillage » gardent la matière normale (ils sont à part pour
# bouger).
class_name MatieresDecor
extends RefCounted

const DOSSIER_IMAGES: String = "res://modeles/decors/images/"
## Les noms des parties spéciales.
const NOMS: Array[String] = ["Glace", "Lave", "Verre", "Grille", "Feuillage", "Fresque"]
const SHADER_LAVE: Shader = preload("res://systemes/visuel/grand_decor/lave.gdshader")

static var _faites: Dictionary = {}


## Vrai si cette partie a une matière à elle (sinon : celle du kit, en style toon).
static func est_speciale(partie: String) -> bool:
	return partie in ["Glace", "Lave", "Verre", "Fresque"]


## La matière d'une partie (« piece » : le nom de la pièce, pour trouver l'image d'un vitrail).
static func de(partie: String, piece: String) -> Material:
	var cle := partie + piece if partie in ["Verre", "Fresque"] else partie
	if not _faites.has(cle):
		_faites[cle] = _faire(partie, piece)
	return _faites[cle] as Material


## Une image du dossier (null si elle n'existe pas).
static func image(nom: String) -> Texture2D:
	var chemin := DOSSIER_IMAGES + nom + ".png"
	return load(chemin) as Texture2D if ResourceLoader.exists(chemin) else null


static func _faire(partie: String, piece: String) -> Material:
	match partie:
		"Glace":
			return _glace()
		"Lave":
			var lave := ShaderMaterial.new()
			lave.shader = SHADER_LAVE
			return lave
		"Verre":
			return _verre(piece)
	return _fresque(piece)


# La glace : bleutée, transparente, en facettes claires et sombres. (Pas de contour : on verrait
# l'intérieur de la coque sombre à travers.)
static func _glace() -> StandardMaterial3D:
	var glace := StandardMaterial3D.new()
	StyleToon.rendre_toon(glace)
	glace.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glace.albedo_color = Color(0.5, 0.76, 0.96, 0.34)
	glace.vertex_color_use_as_albedo = true
	glace.vertex_color_is_srgb = true
	glace.emission_enabled = true
	glace.emission = Color(0.05, 0.14, 0.24)
	return glace


# Le verre d'un vitrail : il brille tout seul, comme si la lune était derrière.
static func _verre(piece: String) -> StandardMaterial3D:
	var verre := StandardMaterial3D.new()
	verre.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	verre.albedo_texture = image(piece)
	verre.albedo_color = Color(1.35, 1.35, 1.35)
	verre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	verre.alpha_scissor_threshold = 0.4
	verre.cull_mode = BaseMaterial3D.CULL_DISABLED
	return verre


# Une fresque : une image peinte sur le mur, éclairée comme lui, avec des trous là où la
# peinture est tombée.
static func _fresque(piece: String) -> StandardMaterial3D:
	var peinture := StandardMaterial3D.new()
	StyleToon.rendre_toon(peinture)
	peinture.albedo_texture = image(piece)
	peinture.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	peinture.alpha_scissor_threshold = 0.5
	peinture.cull_mode = BaseMaterial3D.CULL_DISABLED
	return peinture
