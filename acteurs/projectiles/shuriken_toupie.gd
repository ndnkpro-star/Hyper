# shuriken_toupie.gd
# La « Toupie céleste », un coup de l'arme de jet (étape 534, demande du 24/12/2026) : un grand
# shuriken qui part 9 m plus loin (3 m avant l'étape 551), S'ARRÊTE et tourne sur place pendant
# 1 s, puis revient vers le joueur. (Son vol est réglé à 8,3 m : il naît à 0,7 m devant lui.)
# - Pendant qu'il tourne sur place, son souffle met EN L'AIR chaque ennemi qu'il touche (statut
#   « En l'air », 1 s : l'ennemi n'agit plus et prend 25 % de dégâts en plus). Les boss et
#   mini-boss restent au sol (simple coup), sauf s'ils sont étourdis.
# - Chaque ennemi peut être touché à l'aller, sur place, puis au retour.
# « extends ShurikenRevenant » : il en reprend l'aller (il ralentit au bout) et le retour vers le
# joueur, par-dessus les murs ; ce script n'ajoute que l'arrêt au milieu.
class_name ShurikenToupie
extends ShurikenRevenant

## Le statut donné aux ennemis touchés sur place (donnees/statuts/en_l_air.tres).
@export var statut_en_l_air: Statut
## Combien de temps (s) il tourne sur place.
@export var duree_toupie: float = 1.0
## Sur place, il tourne tant de fois plus vite.
@export var facteur_rotation: float = 2.2
## Sur place, il grandit un peu, et sa zone avec lui : il attrape aussi ceux qui sont juste à côté.
@export var facteur_zone: float = 1.3
## Le temps (s) qu'il met à grandir, puis à reprendre sa taille en repartant.
@export var duree_agrandissement: float = 0.12

# Vrai pendant qu'il tourne sur place.
var tourne: bool = false
var temps_toupie: float = 0.0
# Sa taille de dessin en vol (celle de la scène).
var taille_en_vol: Vector3 = Vector3.ONE

# Le souffle qui monte du sol (anneaux et traits d'air) : visible seulement sur place.
@onready var souffle: Node3D = $Souffle
@onready var anneaux: Array[Node] = [$Souffle/Anneau1, $Souffle/Anneau2, $Souffle/Anneau3]
@onready var traits_d_air: CPUParticles3D = $Souffle/Traits
@onready var zone: CollisionShape3D = $Zone


func _ready() -> void:
	super()
	taille_en_vol = forme.scale


func _physics_process(delta: float) -> void:
	if not tourne:
		super(delta)
		return
	temps_toupie += delta
	_faire_tourner_la_forme(delta * facteur_rotation)
	if temps_toupie >= duree_toupie:
		_finir_la_toupie()


# Le bout de l'aller (ou un mur) : au lieu de repartir tout de suite, il s'arrête et tourne.
func _faire_demi_tour() -> void:
	if tourne or revient:
		return
	tourne = true
	temps_toupie = 0.0
	zone.scale = Vector3.ONE * facteur_zone
	_changer_de_taille(facteur_zone)
	souffle.global_position.y = 0.0
	souffle.visible = true
	traits_d_air.emitting = true
	# Chaque ennemi peut être touché de nouveau, à commencer par ceux qui sont déjà dessous.
	deja_touches.clear()
	for corps in get_overlapping_bodies():
		_quand_un_corps_entre(corps)


func _finir_la_toupie() -> void:
	tourne = false
	zone.scale = Vector3.ONE
	_changer_de_taille(1.0)
	souffle.visible = false
	traits_d_air.emitting = false
	super._faire_demi_tour()


func _changer_de_taille(facteur: float) -> void:
	var mouvement := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	mouvement.tween_property(forme, "scale", taille_en_vol * facteur, duree_agrandissement)


# Sur place, le coup met en l'air (mêmes ennemis que ceux qu'on peut projeter).
func _toucher(cible: Node3D, sens: Vector3) -> void:
	super(cible, sens)
	var ennemi := cible as Ennemi
	if not tourne or statut_en_l_air == null or ennemi == null:
		return
	if ennemi.etat == Ennemi.Etat.MORT or not ProjectionEnnemi.peut_projeter(ennemi):
		return
	ennemi.statuts.appliquer(statut_en_l_air, null)


# Les anneaux d'air montent du sol l'un après l'autre en s'élargissant, et s'effacent en haut.
func _process(_delta: float) -> void:
	if not tourne:
		return
	for rang in anneaux.size():
		var anneau := anneaux[rang] as MeshInstance3D
		var part := fposmod(temps_toupie * 2.4 + float(rang) / anneaux.size(), 1.0)
		var taille := lerpf(0.7, 1.45, part)
		anneau.position.y = lerpf(0.08, 1.9, part)
		anneau.scale = Vector3(taille, 1.0, taille)
		var matiere := anneau.material_override as StandardMaterial3D
		matiere.albedo_color.a = 0.8 * sin(part * PI)
