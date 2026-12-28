# technique_poursuite.gd
# POURSUITE LUNAIRE (étape 430, 3e spéciale du Taijutsu, demande du 21/12/2026) : le héros se
# TÉLÉPORTE derrière le dernier ennemi qu'il a projeté (s'il y en a plusieurs : d'abord celui
# qu'un coup du COMBO a projeté ; voir ProjectionEnnemi.dernier_projete), l'ARRÊTE net dans son
# vol, puis enchaîne aussitôt le Balayage lunaire : c'est l'attaque de la spéciale elle-même
# (Balayage lunaire × 4 : 48 dégâts, tout autour, sans recul ; × 3 avant l'étape 569).
# Étape 597 (atelier 3D) : il laisse son reflet bleu, se défait en étoiles, file jusqu'à l'ennemi et
# se reforme derrière lui ; puis le croissant du Balayage (voir TechniqueBalayage).
# Aucun ennemi projeté depuis « memoire » secondes : rien ne se passe, la spéciale est rendue.
class_name TechniquePoursuite
extends TechniqueBalayage

# Combien de temps (s) son reflet reste là où il a disparu.
const DUREE_REFLET: float = 0.45

## Depuis combien de temps (s) au plus l'ennemi doit avoir été projeté.
@export var memoire: float = 3.0
## Où le héros réapparaît : à cette distance (m) derrière l'ennemi (vu depuis le héros).
@export var distance_derriere: float = 1.3
## Les étoiles (scènes EffetAtelier) : là où le héros disparaît, sur son chemin, et là où il
## réapparaît.
@export var scene_disparition: PackedScene
@export var scene_trajet: PackedScene
@export var scene_apparition: PackedScene
## La couleur des textes.
@export var couleur: Color = Color(0.75, 0.85, 1.0)

# L'ennemi poursuivi (null : personne, la spéciale est rendue).
var cible: Ennemi = null


func commencer() -> void:
	cible = ProjectionEnnemi.dernier_projete(joueur, memoire)
	if cible == null:
		ChiffreDegats.afficher_texte(joueur, "Aucun ennemi projeté", couleur)
		# Le coup est coupé avant de frapper : CombatJoueur.interrompre() rend la spéciale.
		if combat != null:
			combat.interrompre.call_deferred()
		return
	ProjectionEnnemi.arreter(cible)
	_se_teleporter_derriere(cible)
	montrer_le_croissant()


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
	SilhouetteNeon.laisser_neon(joueur.modele_anime, SilhouetteNeon.CORPS_LUNE,
		SilhouetteNeon.BORD_LUNE, DUREE_REFLET)
	_semer_des_etoiles(scene_disparition, depart, _au_sol(ennemi.global_position - depart))
	var trajet := EffetAtelier.poser(scene_trajet, lieu_des_effets(), depart)
	if trajet != null:
		trajet.etirer(depart, arrivee)
	joueur.global_position = arrivee
	joueur.velocity = Vector3.ZERO
	joueur.elan = Vector3.ZERO
	joueur.recul = Vector3.ZERO
	joueur.reset_physics_interpolation()
	tourner_vers(ennemi.global_position)
	_semer_des_etoiles(scene_apparition, arrivee, _au_sol(joueur.direction_regard()))
	ChiffreDegats.afficher_texte(joueur, "Poursuite !", couleur)


# Un effet posé au sol, tourné dans ce sens.
func _semer_des_etoiles(scene: PackedScene, place: Vector3, sens: Vector3) -> void:
	var effet := EffetAtelier.poser(scene, lieu_des_effets(), place)
	if effet != null and sens.length() > 0.05:
		effet.rotation.y = atan2(sens.x, sens.z)
