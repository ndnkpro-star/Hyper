# metamorphose.gd
# La MÉTAMORPHOSE (étape 294, demande du 17/12/2026) : posée par la Rouquine niveau 4 (fée
# relancée trois fois). C'est la scène « pendant » du statut Métamorphosé
# (donnees/statuts/metamorphose.tres : 4 s, immobilise = il n'attaque plus et ne vise plus,
# dégâts reçus × 2). Elle est ajoutée sous l'ennemi tant que le statut dure :
# - « pouf » d'étincelles, l'ennemi disparaît (son corps et son modèle sont cachés) ;
# - une petite grenouille (le modèle des grenouilles de Buddy) sautille au hasard autour de lui ;
# - à la fin du statut, nouveau « pouf » : l'ennemi revient tel quel.
# peut_transformer() dit quels ennemis peuvent l'être (jamais un boss).
class_name Metamorphose
extends Node3D

const FICHE: DescriptionModele = preload("res://donnees/modeles/grenouille_verte.tres")
const SCENE_POUF: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const COULEUR: Color = Color(0.55, 1.0, 0.5)
const TAG: StringName = &"metamorphose"
## Les sauts : distance (m) au plus de sa place, durée (s) d'un saut, hauteur (m), pause (s).
const RAYON_SAUTS: float = 1.0
const DUREE_SAUT: float = 0.4
const HAUTEUR_SAUT: float = 0.45
const PAUSE_SAUT: float = 0.25
## Taille de la grenouille (× sa fiche).
const TAILLE: float = 1.1

var porteur: Ennemi = null
var grenouille: Node3D = null
var modele: ModeleAnime = null
# Ce qu'on a caché chez l'ennemi (pour le remontrer à la fin).
var caches: Array[Node3D] = []
var temps_saut: float = 0.0
var depart_saut := Vector3.ZERO
var arrivee_saut := Vector3.ZERO


# Cet ennemi peut-il être changé en grenouille ? Pas un boss (ni mini-boss, ni M le Maudit), ni un
# morceau de boss (anneau du Serpent, statue de l'Écho, miroir de la Valseuse, une des Deux
# Mains), ni s'il l'est déjà.
static func peut_transformer(ennemi: Ennemi) -> bool:
	if ennemi == null or not ennemi.peut_etre_touche():
		return false
	if Boss.compte_comme_boss(ennemi):
		return false
	if ennemi is AnneauSerpent or ennemi is StatueEcho or ennemi is MiroirGivre:
		return false
	return not ennemi.statuts.a_le_statut(TAG)


func _ready() -> void:
	porteur = get_parent() as Ennemi
	_pouf()
	if porteur != null:
		for noeud: Node3D in [porteur.corps, porteur.modele_anime]:
			if noeud != null and noeud.visible:
				noeud.visible = false
				caches.append(noeud)
	grenouille = Node3D.new()
	add_child(grenouille)
	modele = ModeleAnime.creer(grenouille, FICHE)
	if modele == null:
		# Pas de modèle (fichier absent) : une boule verte.
		var boule := MeshInstance3D.new()
		var forme := SphereMesh.new()
		forme.radius = 0.3
		forme.height = 0.45
		var materiau := StandardMaterial3D.new()
		materiau.albedo_color = COULEUR
		forme.material = materiau
		boule.mesh = forme
		boule.position.y = 0.25
		grenouille.add_child(boule)
	grenouille.scale = Vector3.ONE * TAILLE
	_nouveau_saut()


func _process(delta: float) -> void:
	# (Si quelque chose remontre l'ennemi entre-temps, on le recache.)
	for noeud in caches:
		if is_instance_valid(noeud) and noeud.visible:
			noeud.visible = false
	temps_saut += delta
	var part := clampf(temps_saut / DUREE_SAUT, 0.0, 1.0)
	var position_sol := depart_saut.lerp(arrivee_saut, part)
	grenouille.position = position_sol + Vector3.UP * sin(PI * part) * HAUTEUR_SAUT
	if modele != null:
		modele.mettre_a_jour(delta, 2.5 if part < 1.0 else 0.0)
	if temps_saut >= DUREE_SAUT + PAUSE_SAUT:
		_nouveau_saut()


# Un nouveau saut, vers un point au hasard autour de la place de l'ennemi.
func _nouveau_saut() -> void:
	temps_saut = 0.0
	depart_saut = Vector3(grenouille.position.x, 0.0, grenouille.position.z)
	var angle := randf() * TAU
	arrivee_saut = Vector3(cos(angle), 0.0, sin(angle)) * randf_range(0.3, RAYON_SAUTS)
	var vers := arrivee_saut - depart_saut
	if Vector2(vers.x, vers.z).length() > 0.05:
		grenouille.rotation.y = atan2(-vers.x, -vers.z)


# Fin du statut (ou ennemi vaincu) : l'ennemi revient, avec un « pouf » si c'est la fin du
# statut (l'effet seul est retiré ; pas quand toute la salle s'en va : on ne peut alors rien
# y ajouter).
func _exit_tree() -> void:
	for noeud in caches:
		if is_instance_valid(noeud):
			noeud.visible = true
	caches.clear()
	if is_queued_for_deletion() and is_instance_valid(porteur) \
			and not porteur.is_queued_for_deletion():
		_pouf()


func _pouf() -> void:
	if porteur == null or not is_instance_valid(porteur) or not porteur.is_inside_tree():
		return
	var lieu := porteur.get_parent()
	if lieu == null or not lieu.is_inside_tree():
		return
	EffetPonctuel.creer(SCENE_POUF, lieu, porteur.global_position + Vector3.UP * 0.6, 1.0, COULEUR)
