# porte_monde.gd
# La PORTE d'un monde (étape 448, idée 9) : une arche moussue dans les Ruines, une grille qui se
# lève dans la Crypte, une porte de glace, une bouche de lave... Elle habille un Portail : c'est
# toujours le rond de lumière, devant elle, qui fait changer de salle ; elle ne bloque personne.
# Elle sort du sol quand la salle est finie, puis son voile de lumière s'allume (à la couleur de la
# salle suivante). La pièce est choisie par DecorMonde.porte.
class_name PorteMonde
extends Node3D

const SHADER_VOILE: Shader = preload("res://systemes/visuel/grand_decor/voile_porte.gdshader")
## Où elle se tient, derrière le rond de lumière (m), et où l'on écrit le nom de la salle.
const RECUL: float = 0.85
const HAUTEUR_TEXTE: float = 4.1
## La montée hors du sol : sa durée (s) et sa profondeur de départ (m).
const DUREE_MONTEE: float = 0.7
const PROFONDEUR: float = 3.9
## La hauteur (m) dont se lève la grille, si la porte en a une. Elle rentre dans la pierre de
## l'arche : le haut de ses barreaux ne dépasse jamais HAUT_GRILLE.
const LEVEE_GRILLE: float = 2.3
const HAUT_GRILLE: float = 3.3
const TAILLE_VOILE := Vector2(1.75, 2.55)

## Où l'on écrit le nom de la salle (au-dessus de la porte), et d'où elle sort du sol (m).
var hauteur_texte: float = HAUTEUR_TEXTE
var profondeur: float = PROFONDEUR
var grille: Node3D = null
var hauteur_grille: float = 0.0
# Le haut de la grille quand elle est baissée (m).
var sommet_grille: float = HAUT_GRILLE
var voile := ShaderMaterial.new()


## La porte de la salle d'un boss : chaque boss a la sienne (portes_boss.glb), appelée « porte_ »
## + le nom de sa scène. Certains en ont deux (« _b »).
static func du_boss(boss: PackedScene) -> String:
	if boss == null:
		return ""
	var nom := "porte_" + boss.resource_path.get_file().get_basename()
	return nom + "_b" if nom == "porte_veuve_minuit" and randf() < 0.5 else nom


## La porte de ce monde (ou « piece », la porte d'un boss), ou null s'il n'en a pas (le portail
## garde alors son simple halo).
static func creer(decor: DecorMonde, couleur: Color, piece: String = "") -> PorteMonde:
	if decor == null or (decor.porte.is_empty() and piece.is_empty()):
		return null
	var constructeur := ConstructeurDecor.new(decor, null)
	var modele := constructeur.monter(piece) if not piece.is_empty() else null
	var boite := constructeur.boite_de(piece) if modele != null else AABB()
	if modele == null:
		modele = constructeur.monter(decor.porte)
	if modele == null:
		return null
	var porte := PorteMonde.new()
	porte.name = "PorteMonde"
	porte.add_child(modele)
	porte.hauteur_texte = maxf(HAUTEUR_TEXTE, boite.end.y + 0.8)
	porte.profondeur = maxf(PROFONDEUR, boite.end.y + 0.2)
	porte.grille = modele.get_node_or_null(^"Grille") as Node3D
	if porte.grille != null:
		porte.hauteur_grille = porte.grille.position.y
		var forme := porte.grille as MeshInstance3D
		if forme != null:
			porte.sommet_grille = forme.get_aabb().end.y
	porte._tendre_le_voile(couleur)
	return porte


func _ready() -> void:
	position = Vector3(0.0, -profondeur, -RECUL)
	var montee := create_tween()
	montee.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	montee.tween_property(self, ^"position:y", 0.0, DUREE_MONTEE)


## De 0 (la porte s'ouvre) à 1 (on peut passer).
func allumer(avancement: float) -> void:
	voile.set_shader_parameter("allumage", avancement)
	if grille != null:
		var levee := LEVEE_GRILLE * smoothstep(0.35, 1.0, avancement)
		grille.position.y = hauteur_grille + levee
		# Plus elle monte, moins il en reste sous la pierre : on la raccourcit d'autant.
		grille.scale.y = clampf((HAUT_GRILLE - levee) / maxf(sommet_grille, 0.1), 0.1, 1.0)


func _tendre_le_voile(couleur: Color) -> void:
	voile.shader = SHADER_VOILE
	voile.set_shader_parameter("bruit", GrandDecor.IMAGE_BRUIT)
	voile.set_shader_parameter("couleur", couleur)
	voile.set_shader_parameter("allumage", 0.0)
	var carre := QuadMesh.new()
	carre.size = TAILLE_VOILE
	var forme := MeshInstance3D.new()
	forme.name = "Voile"
	forme.mesh = carre
	forme.material_override = voile
	forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	forme.position = Vector3(0.0, TAILLE_VOILE.y / 2.0 + 0.05, -0.05)
	add_child(forme)
