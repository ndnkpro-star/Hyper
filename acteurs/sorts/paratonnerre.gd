# paratonnerre.gd
# Le sort PARATONNERRE (foudre, étape 284) : une tige de métal plantée là où est le joueur, qui
# reste « duree » secondes. Toutes les « intervalle » secondes, la foudre tombe dessus puis saute
# sur les « nombre_cibles » ennemis les plus proches (à moins de « portee » m) : chacun reçoit
# l'attaque du sort (dégâts + 1 charge de foudre ; à 5 charges, il est étourdi).
# Frapper le paratonnerre avec l'arme fait tomber un éclair de plus, tout de suite (il est dans
# le groupe des effets qu'on peut frapper, comme les murs de glace : CombatJoueur l'appelle).
# Étape 437 (effets de l'atelier 3D, idées 8a et 8b) : la tige est le modèle paratonnerre.glb
# (ModeleEffet, recopié en coop par les reflets) : elle TOMBE du ciel et se plante (l'écran
# tremble), puis grésille en boucle ; chaque éclair la fait grésiller plus vite un instant, et
# laisse une ÉTOILE noire et violette au sol sous chaque ennemi touché, qui fond. À la fin, la
# tige rétrécit. Sans le fichier : l'ancienne tige faite en code, qui sort du sol.
class_name Paratonnerre
extends EffetSort

const COULEUR: Color = Color(0.7, 0.6, 1.0)
const COULEUR_METAL: Color = Color(0.72, 0.74, 0.82)
const COULEUR_SOCLE: Color = Color(0.32, 0.32, 0.4)
const FICHIER_TIGE: String = "res://modeles/effets/sorts/paratonnerre.glb"
const SCENE_ETOILE: PackedScene = preload("res://acteurs/effets/sorts/etoile_foudre.tscn")
## Le modèle : sa chute (s) et le moment (s) où il se plante (l'écran tremble).
const DUREE_CHUTE: float = 1.0 / 3.0
const MOMENT_PLANTE: float = 0.2
const TREMBLEMENT_PLANTE: float = 0.35
## Le grésillement va tant de fois plus vite juste après un éclair.
const VITESSE_ECLAT: float = 3.0
## Hauteur (m) de la pointe.
const HAUTEUR: float = 2.3
## Temps (s) pour que la tige sorte du sol (et y rentre à la fin).
const DUREE_APPARITION: float = 0.25
## Temps (s) au moins entre deux éclairs provoqués par des coups d'arme.
const PAUSE_COUPS: float = 0.3
## Temps (s) avant le premier éclair.
const PREMIER_ECLAIR: float = 0.4

## Temps (s) pendant lequel le paratonnerre reste.
@export var duree: float = 8.0
## Temps (s) entre deux éclairs.
@export var intervalle: float = 1.0
## Nombre d'ennemis touchés par chaque éclair (les plus proches).
@export var nombre_cibles: int = 3
## Distance (m) jusqu'où la foudre saute.
@export var portee: float = 7.0

var temps: float = 0.0
var avant_eclair: float = 0.0
var pause_coups: float = 0.0
# La pointe brille un instant après chaque éclair.
var eclat: float = 0.0
# Les dessins : la tige (socle, mât, pointe), et le cercle de sa portée au sol.
var tige: Node3D = null
var pointe: MeshInstance3D = null
var cercle: MeshInstance3D = null
# La tige de l'atelier (null : la tige faite en code), et où en est sa chute.
var modele: ModeleEffet = null
var plantee: bool = false
var gresille: bool = false


func commencer() -> void:
	global_position = au_sol(global_position)
	add_to_group(FrappeAuSol.GROUPE_FRAPPABLES)
	_dessiner()
	avant_eclair = PREMIER_ECLAIR


func _physics_process(delta: float) -> void:
	temps += delta
	pause_coups = maxf(pause_coups - delta, 0.0)
	eclat = maxf(eclat - delta, 0.0)
	_animer()
	if temps >= duree:
		queue_free()
		return
	avant_eclair -= delta
	if avant_eclair <= 0.0:
		avant_eclair += intervalle
		_foudroyer()


# Un coup d'arme du joueur sur le paratonnerre (appelé par CombatJoueur) : un éclair de plus.
func frapper(_attaque: Attaque, _partie: int = -1) -> void:
	if pause_coups > 0.0 or temps >= duree:
		return
	pause_coups = PAUSE_COUPS
	_foudroyer()


# La foudre tombe du ciel sur la pointe, puis saute sur les ennemis les plus proches.
func _foudroyer() -> void:
	var haut := global_position + Vector3.UP * HAUTEUR
	var ciel := haut + Vector3(0.6, Eclair.HAUTEUR_CIEL, 0.4)
	TraitLumineux.eclair(lieu_des_effets(), ciel, haut, COULEUR)
	eclat = 0.25
	SolMouvant.foudroyer(global_position)
	for ennemi in _les_plus_proches():
		TraitLumineux.eclair(lieu_des_effets(), haut, ennemi.global_position + Vector3.UP, COULEUR)
		DisqueExplosion.afficher(
			lieu_des_effets(), ennemi.global_position, Eclair.RAYON_IMPACT, COULEUR
		)
		_laisser_une_etoile(ennemi.global_position)
		frapper_ennemi(ennemi, sort.attaque, global_position)
		ObjetOrbeEclairs.noter_eclair(joueur, ennemi)


# Les « nombre_cibles » ennemis les plus proches, à portée.
func _les_plus_proches() -> Array[Ennemi]:
	var centre := global_position
	var liste := ennemis_autour(centre, portee)
	liste.sort_custom(
		func(a: Ennemi, b: Ennemi) -> bool:
			return a.global_position.distance_squared_to(centre) \
				< b.global_position.distance_squared_to(centre)
	)
	while liste.size() > nombre_cibles:
		liste.pop_back()
	return liste


# L'étoile de foudre au sol (sous un ennemi touché), tournée au hasard ; elle fond seule.
func _laisser_une_etoile(lieu: Vector3) -> void:
	if modele == null:
		return
	var etoile := EffetAtelier.poser(SCENE_ETOILE, lieu_des_effets(), Vector3(lieu.x,
		global_position.y, lieu.z))
	if etoile != null:
		etoile.basis = Basis(Vector3.UP, randf() * TAU)


# Le cercle de portée au sol, et la tige : le modèle de l'atelier (il tombe du ciel), ou sinon
# une tige faite en code : un socle sombre, un mât de métal, une pointe.
func _dessiner() -> void:
	var disque := CylinderMesh.new()
	disque.top_radius = portee
	disque.bottom_radius = portee
	disque.height = 0.03
	cercle = ajouter_forme(disque, Color(COULEUR, 0.1))
	cercle.position.y = 0.04
	modele = ModeleEffet.creer(self, FICHIER_TIGE, 1.0, true)
	if modele != null:
		modele.jouer("Chute", DUREE_CHUTE)
		return
	tige = Node3D.new()
	add_child(tige)
	var socle := CylinderMesh.new()
	socle.top_radius = 0.22
	socle.bottom_radius = 0.38
	socle.height = 0.25
	ajouter_forme(socle, COULEUR_SOCLE, tige).position.y = 0.125
	var mat := CylinderMesh.new()
	mat.top_radius = 0.05
	mat.bottom_radius = 0.07
	mat.height = HAUTEUR
	ajouter_forme(mat, COULEUR_METAL, tige).position.y = HAUTEUR / 2.0
	var boule := SphereMesh.new()
	boule.radius = 0.16
	boule.height = 0.32
	pointe = ajouter_forme(boule, COULEUR, tige)
	pointe.position.y = HAUTEUR


# La tige sort du sol au début et y rentre à la fin ; la pointe brille après chaque éclair.
func _animer() -> void:
	var sortie := clampf(minf(temps, duree - temps) / DUREE_APPARITION, 0.0, 1.0)
	if modele != null:
		_animer_le_modele()
		var cercle_modele := cercle.material_override as StandardMaterial3D
		cercle_modele.albedo_color.a = 0.1 * minf(sortie, 1.0) + 0.3 * eclat
		return
	tige.scale = Vector3(1.0, maxf(sortie, 0.01), 1.0)
	pointe.scale = Vector3(1.0, 1.0 / maxf(sortie, 0.01), 1.0) * (1.0 + 4.0 * eclat) \
		* maxf(sortie, 0.01)
	var materiau := cercle.material_override as StandardMaterial3D
	materiau.albedo_color.a = 0.1 * sortie + 0.3 * eclat


# La tige de l'atelier : elle se plante (l'écran tremble), grésille en boucle (plus vite juste
# après un éclair), puis rétrécit jusqu'à rien à la fin.
func _animer_le_modele() -> void:
	if not plantee and temps >= MOMENT_PLANTE:
		plantee = true
		Ressenti.secouer(TREMBLEMENT_PLANTE)
	if not gresille and temps >= DUREE_CHUTE:
		gresille = true
		modele.jouer("Gresille", 0.0, true)
	if gresille:
		modele.changer_vitesse(1.0 + (VITESSE_ECLAT - 1.0) * eclat / 0.25)
	var fin := clampf((duree - temps) / DUREE_APPARITION, 0.0, 1.0)
	modele.scale = Vector3.ONE * maxf(fin, 0.001)
