# resurgence.gd
# Le sort RÉSURGENCE (eau, étape 283) : une source jaillit du sol, là où est le joueur, et reste
# « duree » secondes. Autour d'elle, une flaque de « rayon » m :
# - les ennemis dans l'eau prennent 1 Mouillé toutes les « intervalle_mouille » secondes ;
# - toutes les « intervalle_orbes » secondes, la source crache une orbe d'eau (celle du sort,
#   Sort.scene_orbe) qui retombe dans la flaque : le joueur la ramasse pour se soigner.
# Niveau 3 : à la fin, la source jaillit une dernière fois : l'attaque du sort frappe tous les
# ennemis dans l'eau.
# Étape 522 (demande du 24/12/2026) : dans l'eau, le héros garde le bouton du sort appuyé et se
# change en FLAQUE (FlaqueHeros) : il glisse dans l'eau, rien ne le touche, et il blesse les ennemis
# au-dessus de lui.
# Étape 623 (demande du 30/12/2026) : dès le niveau 2, plus de dégâts continus : quand la flaque
# passe sous un ennemi, le héros d'eau jaillit et MORD (MorsureFlaque), toutes les 0,5 s au plus.
# Étape 530 (demande du 24/12/2026) : le sort se lance aussi pendant un coup ou une roulade, sans le
# couper (Sort.lancable_a_tout_moment). Avec plusieurs utilisations : DANS l'eau, le bouton change
# toujours le héros en flaque ; dehors, il pose une autre source. Son dessin : SourceResurgence.
class_name Resurgence
extends EffetSort

## Toutes les sources de la salle : la flaque du héros peut passer de l'une à l'autre.
const GROUPE: StringName = &"resurgences"
const SCENE_ECLABOUSSURE: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
## La grande gerbe d'eau de l'atelier 3D : quand la source jaillit, et à la fin au niveau 3.
const SCENE_GERBE: PackedScene = preload("res://acteurs/effets/sorts/impact_torrent.tscn")
const COULEUR: Color = Color(0.3, 0.6, 1.0)
## Temps (s) pour que la flaque apparaisse, et pour qu'elle disparaisse à la fin.
const DUREE_FONDU: float = 0.4

## Temps (s) pendant lequel la source reste.
@export var duree: float = 8.0
## Taille (m) de la flaque autour de la source.
@export var rayon: float = 3.0
## Temps (s) entre deux Mouillé posés sur les ennemis dans l'eau.
@export var intervalle_mouille: float = 1.0
## Temps (s) entre deux orbes d'eau crachées.
@export var intervalle_orbes: float = 2.0
## Les petits jets d'eau autour du grand (un dessin : plus nombreux à chaque niveau).
@export var petits_jets: int = 3
## Niveau 3 : la source jaillit à la fin (l'attaque du sort sur tous les ennemis dans l'eau).
@export var jaillit_a_la_fin: bool = false

@export_group("Le héros en flaque d'eau")
## Niveau 1 : dégâts par seconde aux ennemis au-dessus de lui (0 = aucun).
@export var degats_flaque: float = 10.0
## Dès le niveau 2 : dégâts de la morsure, quand il passe sous un ennemi (0 = aucune). Elle pose
## aussi 1 Mouillé.
@export var degats_morsure: float = 0.0
## Temps (s) entre deux morsures.
@export var intervalle_morsure: float = 0.5
## PV qu'il régénère par seconde (0 = aucun).
@export var soin_flaque: float = 0.0
## Une orbe d'eau naît derrière lui chaque seconde.
@export var orbes_flaque: bool = false

var temps: float = 0.0
var avant_mouille: float = 0.0
var avant_orbe: float = 0.0
# Temps restant du « crachat » (la colonne grandit un instant quand elle crache une orbe).
var crachat: float = 0.0
# L'élément du sort (Eau) : son statut est le Mouillé.
var element: Element = null
# L'eau, les jets et les gouttes.
var dessin: SourceResurgence = null
# Le héros changé en flaque (null : il ne l'est pas).
var flaque_heros: FlaqueHeros = null
# Bouton appuyé dans l'eau en pleine roulade : la flaque attend la fin de la roulade.
var flaque_demandee: bool = false


func commencer() -> void:
	add_to_group(GROUPE)
	element = sort.element_du_sort()
	global_position = au_sol(global_position)
	dessin = SourceResurgence.new()
	add_child(dessin)
	dessin.construire(self, rayon, petits_jets)
	avant_mouille = intervalle_mouille
	avant_orbe = minf(1.0, intervalle_orbes)
	_faire_jaillir(1.7)


func _physics_process(delta: float) -> void:
	temps += delta
	_animer(delta)
	if not Input.is_action_pressed("sort"):
		flaque_demandee = false
		if flaque_heros != null:
			_redevenir_soi()
	elif flaque_demandee and joueur.peut_agir():
		flaque_demandee = false
		if prend_le_bouton():
			_devenir_une_flaque()
	if temps >= duree:
		_finir()
		return
	avant_mouille -= delta
	if avant_mouille <= 0.0:
		avant_mouille += intervalle_mouille
		_mouiller()
	avant_orbe -= delta
	if avant_orbe <= 0.0:
		avant_orbe += intervalle_orbes
		_cracher_une_orbe()


# La source apparaît puis s'efface (0 = invisible, 1 = pleine).
func _animer(delta: float) -> void:
	crachat = maxf(crachat - delta, 0.0)
	var presence := clampf(minf(temps, duree - temps) / DUREE_FONDU, 0.0, 1.0)
	dessin.animer(delta, presence, crachat)


# Une grande gerbe d'eau au centre de la source.
func _faire_jaillir(taille: float) -> void:
	EffetPonctuel.creer(SCENE_GERBE, lieu_des_effets(), global_position, taille)
	EffetPonctuel.creer(SCENE_ECLABOUSSURE, lieu_des_effets(), global_position, taille * 1.2, COULEUR)


# Chaque ennemi dans l'eau prend 1 Mouillé (une onde brillante montre le moment).
func _mouiller() -> void:
	dessin.battre()
	if element == null:
		return
	for ennemi in ennemis_autour(global_position, rayon):
		ennemi.appliquer_element(element, joueur)


# Une orbe d'eau retombe quelque part dans la flaque (sur le sol où l'on peut marcher).
func _cracher_une_orbe() -> void:
	var angle := randf() * TAU
	var distance := randf_range(1.0, maxf(rayon - 0.4, 1.2))
	poser_une_orbe(global_position + Vector3(cos(angle), 0.0, sin(angle)) * distance)
	# La colonne « crache » : elle grandit un instant.
	crachat = 0.3


# Une orbe d'eau près de ce point (là où l'on peut marcher).
func poser_une_orbe(lieu: Vector3) -> void:
	if sort.scene_orbe == null:
		return
	var point := au_sol(lieu)
	var orbe := sort.scene_orbe.instantiate() as Node3D
	orbe.set("lanceur", joueur)
	lieu_des_effets().add_child(orbe)
	orbe.global_position = Vector3(point.x, 0.0, point.z)
	EffetPonctuel.creer(SCENE_ECLABOUSSURE, lieu_des_effets(), orbe.global_position, 0.8, COULEUR)


# --- Le héros en flaque d'eau (étape 522) ---------------------------------------------------

# Le héros est dans l'eau (de cette source ou d'une autre) : le bouton sert à se changer en flaque,
# même s'il reste des utilisations du sort (étape 530). Hors de l'eau, il lance une autre source.
func prend_le_bouton() -> bool:
	if flaque_heros != null:
		return true
	return temps < duree - DUREE_FONDU and _heros_dans_l_eau()


func bouton_sort() -> void:
	if flaque_heros != null:
		return
	if joueur.peut_agir():
		_devenir_une_flaque()
	else:
		flaque_demandee = true


func _devenir_une_flaque() -> void:
	joueur.combat.interrompre()
	flaque_heros = FlaqueHeros.new()
	add_child(flaque_heros)
	flaque_heros.commencer(self)


func texte_du_bouton() -> String:
	return "Flaque (tenir)" if prend_le_bouton() else ""


# Pendant la morsure, le héros d'eau bondit hors de la flaque (voir MorsureFlaque).
func hauteur_du_heros() -> float:
	if flaque_heros == null or flaque_heros.morsure == null:
		return 0.0
	return flaque_heros.morsure.hauteur()


func voile_du_heros() -> Color:
	return MorsureFlaque.VOILE if flaque_heros != null else Color.TRANSPARENT


func _heros_dans_l_eau() -> bool:
	return garder_dans_l_eau(joueur.global_position).distance_to(joueur.global_position) < 0.1


# Ce point s'il est dans l'eau d'une source ; sinon, le bord de l'eau le plus proche.
func garder_dans_l_eau(point: Vector3) -> Vector3:
	var meilleur := point
	var plus_pres := INF
	for noeud in get_tree().get_nodes_in_group(GROUPE):
		var source := noeud as Resurgence
		if source == null or source.is_queued_for_deletion():
			continue
		var vers := point - source.global_position
		vers.y = 0.0
		var hors := vers.length() - source.rayon
		if hors <= 0.0:
			return point
		if hors < plus_pres:
			plus_pres = hors
			var bord := source.global_position + vers.limit_length(source.rayon)
			meilleur = Vector3(bord.x, point.y, bord.z)
	return meilleur


func _redevenir_soi(en_jeu: bool = true) -> void:
	if flaque_heros == null:
		return
	var flaque_finie := flaque_heros
	flaque_heros = null
	flaque_finie.finir(en_jeu)
	lacher_le_heros()


func _exit_tree() -> void:
	# Changement de salle en pleine flaque : le héros est toujours rendu.
	_redevenir_soi(false)
	super()


# Fin : niveau 3, un dernier jaillissement frappe tous les ennemis dans l'eau.
func _finir() -> void:
	_redevenir_soi()
	if jaillit_a_la_fin:
		var attaque := sort.attaque
		for ennemi in ennemis_autour(global_position, rayon):
			frapper_ennemi(ennemi, attaque, global_position)
		DisqueExplosion.afficher(lieu_des_effets(), global_position, rayon, COULEUR)
		_faire_jaillir(3.0)
	queue_free()
