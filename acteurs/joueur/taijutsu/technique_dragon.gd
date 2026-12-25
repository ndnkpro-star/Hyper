# technique_dragon.gd
# Dragon levant (étape 554, Taijutsu, demande du 25/12/2026 : l'uppercut sauté d'un jeu de combat
# célèbre) : le héros jaillit du sol en tournant sur lui-même, le poing levé vers le ciel. Tous les
# ennemis autour de lui sont lancés EN L'AIR. Tant qu'il monte, rien ne peut le toucher.
# Étape 558 : un petit dragon de flammes dorées monte en spirale autour de lui (effet de l'atelier
# 3D, dragon_levant.glb). Il remplace les anneaux de lumière et la trace du poing.
# Les dégâts et la zone viennent des réglages du coup ; ici : le saut, la vrille et le dessin.
class_name TechniqueDragon
extends TechniqueEpee

## Le statut posé (donnees/statuts/en_l_air.tres), et ses secondes en plus.
@export var statut: Statut
@export var duree_en_plus: float = 0.4
## Le saut : sa hauteur (m), et la part du coup où il est tout en haut.
@export var hauteur_saut: float = 1.9
@export var part_montee: float = 0.5
## Combien de tours il fait sur lui-même en montant.
@export var tours: int = 2
## Le dragon (une scène EffetAtelier), posé aux pieds du héros : il reste sur place.
@export var scene_dragon: PackedScene
## Sans lui : une spirale de lumière autour de lui (une scène TraceLame) : à ces parts du coup.
@export var scene_spirale: PackedScene
@export var taille_spirale: float = 1.25
@export var parts_spirale: PackedFloat32Array = [0.06, 0.2, 0.34]
@export var intervalle_silhouettes: float = 0.05
## L'impact au sol quand il jaillit (une scène EffetPonctuel).
@export var scene_impact: PackedScene

var part: float = 0.0
var hauteur: float = 0.0
var spirales: int = 0
var avant_silhouette: float = 0.0
var protege: bool = false
var dragon_pose: bool = false


func commencer() -> void:
	animer_le_coup_sans_l_atelier("Taijutsu_Uppercut", Attaque.Geste.COUP_DE_POING)


func frapper() -> void:
	dragon_pose = _faire_monter_le_dragon()
	if not dragon_pose:
		super()
	joueur.invulnerable = true
	protege = true
	EffetPonctuel.creer(scene_impact, lieu_des_effets(), joueur.global_position, 1.1,
		ImpactChute.couleur_du_sol(joueur))
	Ressenti.secouer(0.15)


func quand_coup_porte(ennemi: Ennemi, coup: Coup) -> void:
	if coup.partie == partie:
		TechniqueEnLAir.soulever(ennemi, statut, duree_en_plus)


func _physics_process(delta: float) -> void:
	if not protege and part <= 0.0:
		return
	if combat.technique != self or combat.etat != CombatJoueur.Etat.ACTIVE:
		hauteur = 0.0
		return
	part = combat._progression(attaque.duree_active)
	if part < part_montee:
		# Il jaillit, et ralentit en haut.
		hauteur = hauteur_saut * (1.0 - pow(1.0 - part / part_montee, 2.4))
		joueur.invulnerable = true
		_laisser_une_silhouette(delta)
	else:
		hauteur = hauteur_saut * (1.0 - pow((part - part_montee) / (1.0 - part_montee), 2.0))
		_rendre_la_protection()
	while not dragon_pose and spirales < parts_spirale.size() and part >= parts_spirale[spirales]:
		spirales += 1
		_tracer_la_spirale()


# Le dragon monte aussi longtemps que dure le coup. Faux : pas de dragon (fichier absent, ou trop
# d'effets à l'écran).
func _faire_monter_le_dragon() -> bool:
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var effet := EffetAtelier.poser(scene_dragon, lieu_des_effets(), joueur.global_position, 1.0,
		attaque.duree_active / combat.vitesse_du_coup())
	if effet == null:
		return false
	if effet.modele == null:
		effet.queue_free()
		return false
	effet.rotation.y = atan2(devant.x, devant.z)
	return true


# Un anneau de lumière à plat, à la hauteur où il est : l'un après l'autre, ils montent avec lui.
func _tracer_la_spirale() -> void:
	var devant := _au_sol(joueur.direction_regard()).normalized()
	TraceLame.poser(scene_spirale, lieu_des_effets(),
		joueur.global_position + Vector3.UP * (hauteur + 0.6),
		Basis(devant, Vector3.UP.cross(devant), Vector3.UP), taille_spirale, couleur())


func _laisser_une_silhouette(delta: float) -> void:
	avant_silhouette -= delta
	if avant_silhouette > 0.0:
		return
	avant_silhouette = intervalle_silhouettes
	SilhouetteRemanente.laisser(joueur.modele_anime, Color(couleur(), 0.4), 0.28)


func _rendre_la_protection() -> void:
	if protege and is_instance_valid(joueur):
		rendre_vulnerable()
	protege = false


func terminer() -> void:
	hauteur = 0.0
	part = 0.0
	_rendre_la_protection()


func hauteur_du_heros() -> float:
	return hauteur


# (Seulement si l'animation de l'atelier 3D ne tourne pas déjà : voir Joueur._animer_modele.)
func vrille_du_heros() -> float:
	return TAU * tours * smoothstep(0.0, part_montee + 0.1, part)
