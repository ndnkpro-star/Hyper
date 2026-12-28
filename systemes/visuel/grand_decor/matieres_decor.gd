# matieres_decor.gd
# Les matières spéciales des grands décors (étape 448) : la glace transparente, la lave qui palpite,
# le verre des vitraux, les fresques peintes. Dans un modèle de l'atelier 3D, une partie spéciale
# est un objet à part avec un nom convenu (« Glace », « Lave », « Verre »...) : c'est ce nom qui
# donne la matière. « Lueur » (étape 458) : ce qui éclaire (fenêtres, lanternes, yeux) ; sa couleur
# dépend de la pièce (LUEURS). « Grille » et « Feuillage » gardent la matière normale (ils sont à
# part pour bouger).
class_name MatieresDecor
extends RefCounted

const DOSSIER_IMAGES: String = "res://modeles/decors/images/"
## Les noms des parties spéciales.
const NOMS: Array[String] = ["Glace", "Lave", "Verre", "Grille", "Feuillage", "Fresque",
	"Lueur"]
const SHADER_LAVE: Shader = preload("res://systemes/visuel/grand_decor/lave.gdshader")
const SHADER_GLACE: Shader = preload("res://systemes/visuel/grand_decor/glace_decor.gdshader")
## La glace d'une porte est bien plus épaisse que celle des blocs : on doit voir la porte de loin,
## alors qu'on doit voir la créature DANS le bloc (0 = invisible, 1 = opaque).
const OPACITE_BLOC: float = 0.34
const OPACITE_PORTE: float = 0.72
## La couleur de la lueur de certaines pièces ; les autres : un jaune chaud.
const LUEUR_CHAUDE := Color(1.0, 0.76, 0.36)
const LUEUR_CADRAN := Color(1.0, 0.88, 0.6)
const LUEUR_CLOWN := Color(1.0, 0.45, 0.2)
const LUEURS: Dictionary = {
	"phare_gele": Color(1.0, 0.93, 0.6), "palais_glace": Color(0.72, 0.97, 1.0),
	"faucheuse": Color(0.45, 1.0, 0.62), "forge_titan": Color(1.0, 0.6, 0.22),
	"crane_dragon": Color(1.0, 0.55, 0.15), "citadelle_noire": Color(1.0, 0.5, 0.16),
	"cadran_mural": LUEUR_CADRAN, "pilier_pendule": LUEUR_CADRAN, "pendulette": LUEUR_CADRAN,
	"porte_horlogerie": LUEUR_CADRAN, "grande_horloge": LUEUR_CADRAN,
	"pilier_chaudiere": Color(1.0, 0.5, 0.14),
	"mur_rideau": Color(1.0, 0.86, 0.3), "cage_fauve": Color(0.6, 1.0, 0.45),
	"boite_surprise": LUEUR_CLOWN, "masque_clown": LUEUR_CLOWN, "porte_cirque": LUEUR_CLOWN,
	"clown_geant": LUEUR_CLOWN,
	# Les portes des boss (portes_boss.glb).
	"porte_boss_ruines": Color(1.0, 0.8, 0.28), "porte_echo_ruines": Color(0.45, 1.0, 0.7),
	"porte_loup_garou": Color(0.5, 0.93, 1.0), "porte_vampire": Color(1.0, 0.2, 0.17),
	"porte_dame_cierges": Color(1.0, 0.78, 0.3), "porte_veuve_minuit": LUEUR_CADRAN,
	"porte_veuve_minuit_b": Color(1.0, 0.22, 0.17),
	"porte_marche_noir_boss": Color(0.82, 0.5, 1.0), "porte_dernier_acte": Color(1.0, 0.88, 0.5),
	"porte_gambit": Color(1.0, 0.8, 0.25),
}

static var _faites: Dictionary = {}


## Vrai si cette partie a une matière à elle (sinon : celle du kit, en style toon).
static func est_speciale(partie: String) -> bool:
	return partie in ["Glace", "Lave", "Verre", "Fresque", "Lueur"]


## La matière d'une partie (« piece » : le nom de la pièce, pour trouver l'image d'un vitrail).
static func de(partie: String, piece: String) -> Material:
	var cle := partie
	if partie in ["Verre", "Fresque", "Lueur"]:
		cle += piece
	elif partie == "Glace" and piece.begins_with("porte"):
		cle += "Porte"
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
			return _glace(OPACITE_PORTE if piece.begins_with("porte") else OPACITE_BLOC)
		"Lave":
			var lave := ShaderMaterial.new()
			lave.shader = SHADER_LAVE
			return lave
		"Verre":
			return _verre(piece)
		"Lueur":
			return _lueur(LUEURS.get(piece, LUEUR_CHAUDE))
	return _fresque(piece)


# La glace : bleue et transparente de face, claire sur les arêtes. (Pas de contour : on verrait
# l'intérieur de la coque sombre à travers.)
static func _glace(opacite: float) -> ShaderMaterial:
	var glace := ShaderMaterial.new()
	glace.shader = SHADER_GLACE
	glace.set_shader_parameter("opacite", opacite)
	glace.set_shader_parameter("opacite_arete", minf(opacite + 0.5, 0.96))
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


# Une fenêtre, une lanterne : une couleur vive, la même de jour comme de nuit.
static func _lueur(couleur: Color) -> StandardMaterial3D:
	var lueur := StandardMaterial3D.new()
	lueur.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lueur.albedo_color = couleur
	return lueur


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
