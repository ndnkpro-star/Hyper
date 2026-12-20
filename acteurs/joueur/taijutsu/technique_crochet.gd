# technique_crochet.gd
# Crochet-tornade (étape 419, Taijutsu) : pendant que le coup se prépare, le héros tourne sur
# lui-même et ATTIRE les ennemis proches (comme le Tourbillon de vent) ; puis le crochet frappe
# tout autour de lui (zone de 360° de l'attaque). Les boss ne bougent presque pas (leur
# résistance au recul).
class_name TechniqueCrochet
extends TechniqueCoup

## Rayon (m) où les ennemis sont attirés, et à quelle vitesse (m/s).
@export var rayon_attraction: float = 5.0
@export var vitesse_attraction: float = 9.0
## On n'attire plus un ennemi déjà à moins de ce nombre de mètres.
@export var distance_min: float = 1.2
## L'effet au moment du coup (une scène EffetPonctuel, ex. le souffle du vent), et sa taille.
@export var scene_effet: PackedScene
@export var taille_effet: float = 2.4
@export var couleur: Color = Color(0.85, 0.95, 1.0)


func _physics_process(_delta: float) -> void:
	if combat == null or combat.technique != self or combat.etat != CombatJoueur.Etat.PREPARATION:
		return
	for ennemi in ennemis_autour(joueur.global_position, rayon_attraction):
		var vers_heros := _au_sol(joueur.global_position - ennemi.global_position)
		var distance := vers_heros.length()
		if distance < distance_min:
			continue
		var vitesse := vitesse_attraction * (1.0 - ennemi.resistance_recul)
		# (Sans effacer un recul plus fort, s'il vient d'être frappé.)
		if ennemi.recul.length() < vitesse:
			ennemi.recul = vers_heros / distance * vitesse


func frapper() -> void:
	if scene_effet != null:
		var lieu := joueur.global_position + Vector3.UP * 0.6
		EffetPonctuel.creer(scene_effet, lieu_des_effets(), lieu, taille_effet, couleur)
