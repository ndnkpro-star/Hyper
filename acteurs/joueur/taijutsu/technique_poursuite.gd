# technique_poursuite.gd
# POURSUITE LUNAIRE (étape 430, 3e spéciale du Taijutsu, demande du 21/12/2026) : le héros se
# TÉLÉPORTE derrière le dernier ennemi qu'il a projeté (s'il y en a plusieurs : d'abord celui
# qu'un coup du COMBO a projeté ; voir ProjectionEnnemi.dernier_projete), l'ARRÊTE net dans son
# vol, puis enchaîne aussitôt le Balayage lunaire : c'est l'attaque de la spéciale elle-même
# (Balayage lunaire × 3 : 36 dégâts, tout autour, sans recul).
# L'objet Essence de poursuite (étape 441) la déclenche tout seul, avec un ennemi précis : il est
# donné par « cible_imposee » (voir PoursuiteImposee).
# Aucun ennemi projeté depuis « memoire » secondes : rien ne se passe, la spéciale est rendue.
class_name TechniquePoursuite
extends TechniqueCoup

# L'ennemi imposé par l'Essence de poursuite, rempli juste avant de lancer le coup (sinon null).
static var cible_imposee: Ennemi = null

## Depuis combien de temps (s) au plus l'ennemi doit avoir été projeté.
@export var memoire: float = 3.0
## Où le héros réapparaît : à cette distance (m) derrière l'ennemi (vu depuis le héros).
@export var distance_derriere: float = 1.3
## L'effet (une scène EffetPonctuel) là où le héros disparaît, et là où il réapparaît.
@export var scene_disparition: PackedScene
@export var scene_apparition: PackedScene
## La couleur des effets.
@export var couleur: Color = Color(0.75, 0.85, 1.0)

# L'ennemi poursuivi (null : personne, la spéciale est rendue).
var cible: Ennemi = null


func commencer() -> void:
	cible = cible_imposee
	if cible == null:
		cible = ProjectionEnnemi.dernier_projete(joueur, memoire)
	if cible == null:
		ChiffreDegats.afficher_texte(joueur, "Aucun ennemi projeté", couleur)
		# Le coup est coupé avant de frapper : CombatJoueur.interrompre() rend la spéciale.
		if combat != null:
			combat.interrompre.call_deferred()
		return
	ProjectionEnnemi.arreter(cible)
	_se_teleporter_derriere(cible)


# Sans cible, la recharge ne part pas : la spéciale reste prête.
func retient_la_recharge() -> bool:
	return cible == null


# Le Balayage part : l'ennemi poursuivi est bien arrêté (au cas où il glissait encore).
func frapper() -> void:
	if is_instance_valid(cible):
		ProjectionEnnemi.arreter(cible)


func _se_teleporter_derriere(ennemi: Ennemi) -> void:
	var depart := joueur.global_position
	var sens := _au_sol(ennemi.global_position - depart)
	if sens.length() < 0.1:
		sens = _au_sol(-ennemi.direction_regard())
	var voulu := ennemi.global_position + sens.normalized() * distance_derriere
	var place := au_sol(voulu)
	var arrivee := Vector3(place.x, depart.y, place.z)
	EffetPonctuel.creer(scene_disparition, lieu_des_effets(), depart + Vector3.UP * 0.8, -1.0, couleur)
	joueur.global_position = arrivee
	joueur.velocity = Vector3.ZERO
	joueur.elan = Vector3.ZERO
	joueur.recul = Vector3.ZERO
	joueur.reset_physics_interpolation()
	tourner_vers(ennemi.global_position)
	EffetPonctuel.creer(scene_apparition, lieu_des_effets(), arrivee + Vector3.UP * 0.8, -1.0, couleur)
	ChiffreDegats.afficher_texte(joueur, "Poursuite !", couleur)
