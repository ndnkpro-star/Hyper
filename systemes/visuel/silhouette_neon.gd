# silhouette_neon.gd
# Les images rémanentes « néon » (atelier 3D, idée 6B choisie le 28/12/2026) : le corps du héros en
# violet très sombre, entouré d'un liseré qui brille. Même travail que SilhouetteRemanente (mêmes
# copies figées, même réserve de 10 au plus, rien n'est relu dans la puce graphique) : seul le
# matériau change. Le liseré est une 2e passe (next_pass) : la même forme un peu gonflée, dont on ne
# voit que l'arrière, comme le contour noir du jeu.
# - SilhouetteNeon.laisser_neon(modele) : la Surcharge (violet).
# - SilhouetteNeon.laisser_neon(modele, SilhouetteNeon.CORPS_LUNE, SilhouetteNeon.BORD_LUNE, 0.45) :
#   le départ de la Poursuite lunaire (bleu de lune).
class_name SilhouetteNeon
extends SilhouetteRemanente

## Violet de la Surcharge : le corps, puis le liseré (plus fort que 1 : il a son halo).
const CORPS: Color = Color(0.10, 0.01, 0.30, 0.95)
const BORD: Color = Color(1.5, 0.45, 2.3, 1.0)
## Bleu de lune de la Poursuite lunaire.
const CORPS_LUNE: Color = Color(0.36, 0.58, 1.0, 0.55)
const BORD_LUNE: Color = Color(1.05, 1.3, 1.6, 1.0)
## Durée de vie (s) : plus longue que l'ancienne (0,35), pour voir une vraie file d'images.
const DUREE_NEON: float = 0.55
## Épaisseur (m) du liseré : au départ, puis quand l'image s'éteint.
const EPAISSEUR: float = 0.075
const EPAISSEUR_FIN: float = 0.03
const META_NEON: StringName = &"silhouettes_neon"

var couleur_bord: Color = BORD
var lisere: StandardMaterial3D = null


static func laisser_neon(
	modele: ModeleAnime, corps: Color = CORPS, bord: Color = BORD, duree_vie: float = DUREE_NEON
) -> SilhouetteNeon:
	if modele == null or not is_instance_valid(modele) or not modele.is_visible_in_tree():
		return null
	var silhouette := _une_neon(modele)
	if silhouette == null:
		return null
	silhouette.couleur_bord = bord
	silhouette._montrer(modele, corps, maxf(duree_vie, 0.05))
	silhouette._regler(0.0)
	return silhouette


static func _une_neon(modele: ModeleAnime) -> SilhouetteNeon:
	var reserve: Array = modele.get_meta(META_NEON, [])
	for noeud: Node3D in reserve:
		if not noeud.visible:
			return noeud as SilhouetteNeon
	if reserve.size() >= NOMBRE_MAX:
		return null
	var neuve := SilhouetteNeon.new()
	neuve.name = "SilhouetteNeon"
	neuve.materiau = _nouveau_materiau()
	# Le corps écrit sa profondeur : le liseré ne se voit donc qu'AUTOUR de lui.
	neuve.materiau.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	neuve.lisere = _nouveau_materiau()
	neuve.lisere.cull_mode = BaseMaterial3D.CULL_FRONT
	neuve.lisere.grow = true
	neuve.materiau.next_pass = neuve.lisere
	neuve.top_level = true
	neuve.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	neuve.process_mode = Node.PROCESS_MODE_PAUSABLE
	modele.add_child(neuve)
	reserve.append(neuve)
	modele.set_meta(META_NEON, reserve)
	return neuve


func _process(delta: float) -> void:
	super(delta)
	_regler(clampf(temps / duree, 0.0, 1.0))


# Elle garde sa taille (une file nette) ; le liseré s'amincit et vire au violet profond, puis tout
# s'éteint à la fin.
func _regler(part: float) -> void:
	scale = Vector3.ONE * lerpf(1.0, 0.96, part)
	var reste := 1.0 - smoothstep(0.55, 1.0, part)
	materiau.albedo_color.a = opacite * reste
	var sombre := Color(couleur_bord.r * 0.42, couleur_bord.g * 0.25, couleur_bord.b * 0.62)
	lisere.albedo_color = couleur_bord.lerp(sombre, part)
	lisere.albedo_color.a = reste
	lisere.grow_amount = lerpf(EPAISSEUR, EPAISSEUR_FIN, part)
