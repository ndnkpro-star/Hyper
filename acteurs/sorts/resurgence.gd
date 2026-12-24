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
# au-dessus de lui. S'il reste des utilisations du sort, l'appui lance d'abord une autre source.
class_name Resurgence
extends EffetSort

## Toutes les sources de la salle : la flaque du héros peut passer de l'une à l'autre.
const GROUPE: StringName = &"resurgences"
const SCENE_ECLABOUSSURE: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
const COULEUR: Color = Color(0.3, 0.6, 1.0)
## Temps (s) pour que la flaque apparaisse, et pour qu'elle disparaisse à la fin.
const DUREE_FONDU: float = 0.4
## Opacité de la flaque (0 = invisible, 1 = opaque).
const OPACITE_EAU: float = 0.35

## Temps (s) pendant lequel la source reste.
@export var duree: float = 8.0
## Taille (m) de la flaque autour de la source.
@export var rayon: float = 3.0
## Temps (s) entre deux Mouillé posés sur les ennemis dans l'eau.
@export var intervalle_mouille: float = 1.0
## Temps (s) entre deux orbes d'eau crachées.
@export var intervalle_orbes: float = 2.0
## Niveau 3 : la source jaillit à la fin (l'attaque du sort sur tous les ennemis dans l'eau).
@export var jaillit_a_la_fin: bool = false

@export_group("Le héros en flaque d'eau")
## Dégâts par seconde aux ennemis au-dessus de lui.
@export var degats_flaque: float = 10.0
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
# Les dessins : la flaque, la colonne d'eau et la bulle qui danse au-dessus.
var flaque: MeshInstance3D = null
var colonne: MeshInstance3D = null
var bulle: MeshInstance3D = null
# Le héros changé en flaque (null : il ne l'est pas).
var flaque_heros: FlaqueHeros = null


func commencer() -> void:
	add_to_group(GROUPE)
	element = sort.element_du_sort()
	global_position = au_sol(global_position)
	_dessiner()
	avant_mouille = intervalle_mouille
	avant_orbe = minf(1.0, intervalle_orbes)
	EffetPonctuel.creer(SCENE_ECLABOUSSURE, lieu_des_effets(), global_position, 1.5, COULEUR)


func _physics_process(delta: float) -> void:
	temps += delta
	_animer()
	if flaque_heros != null and not Input.is_action_pressed("sort"):
		_redevenir_soi()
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


# Une flaque bleue au sol, une colonne d'eau au centre et une bulle au-dessus.
func _dessiner() -> void:
	var disque := CylinderMesh.new()
	disque.top_radius = rayon
	disque.bottom_radius = rayon
	disque.height = 0.04
	flaque = ajouter_forme(disque, Color(COULEUR, OPACITE_EAU))
	flaque.position.y = 0.05
	var cylindre := CylinderMesh.new()
	cylindre.top_radius = 0.12
	cylindre.bottom_radius = 0.35
	cylindre.height = 0.9
	colonne = ajouter_forme(cylindre, Color(0.55, 0.8, 1.0, 0.7))
	colonne.position.y = 0.45
	var sphere := SphereMesh.new()
	sphere.radius = 0.25
	sphere.height = 0.5
	bulle = ajouter_forme(sphere, Color(0.75, 0.9, 1.0, 0.8))


# La flaque apparaît puis s'efface, la colonne ondule, la bulle danse.
func _animer() -> void:
	crachat = maxf(crachat - get_physics_process_delta_time(), 0.0)
	var visibilite := clampf(minf(temps, duree - temps) / DUREE_FONDU, 0.0, 1.0)
	var materiau := flaque.material_override as StandardMaterial3D
	materiau.albedo_color.a = OPACITE_EAU * visibilite
	flaque.scale = Vector3(lerpf(0.3, 1.0, visibilite), 1.0, lerpf(0.3, 1.0, visibilite))
	var vague := sin(temps * 6.0)
	var hauteur := visibilite * (1.0 + 0.15 * vague + 2.0 * crachat)
	colonne.scale = Vector3(1.0 + 0.08 * vague, maxf(hauteur, 0.01), 1.0 + 0.08 * vague)
	colonne.position.y = 0.45 * colonne.scale.y
	bulle.position.y = 0.95 * visibilite + 0.12 * sin(temps * 4.0)
	bulle.scale = Vector3.ONE * maxf(visibilite, 0.01)


# Chaque ennemi dans l'eau prend 1 Mouillé (une petite onde montre le moment).
func _mouiller() -> void:
	if element == null:
		return
	for ennemi in ennemis_autour(global_position, rayon):
		ennemi.appliquer_element(element, joueur)
	DisqueExplosion.afficher(lieu_des_effets(), global_position, rayon, COULEUR)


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

# Plus aucune utilisation du sort, et le héros dans l'eau : le bouton sert à se changer en flaque.
func prend_le_bouton() -> bool:
	if flaque_heros != null:
		return true
	return lanceur.charges <= 0 and temps < duree - DUREE_FONDU and _heros_dans_l_eau() \
		and joueur.peut_agir()


func bouton_sort() -> void:
	if flaque_heros != null:
		return
	joueur.combat.interrompre()
	flaque_heros = FlaqueHeros.new()
	add_child(flaque_heros)
	flaque_heros.commencer(self)


func texte_du_bouton() -> String:
	return "Flaque (tenir)" if prend_le_bouton() else ""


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
		EffetPonctuel.creer(SCENE_ECLABOUSSURE, lieu_des_effets(), global_position, rayon, COULEUR)
	queue_free()
