# objet_explosion_victoire.gd
# Objet de FEU (étape 518, demande du 24/12/2026) : un ennemi qui meurt EXPLOSE. L'explosion touche
# tous les ennemis à « rayon » mètres (3) et leur retire « part_de_vie » (30 %) des PV MAX de celui
# qui vient de mourir : plus il était solide, plus elle fait mal. Elle pose aussi 1 Brûlure.
# Un ennemi achevé par une explosion explose à son tour, un instant plus tard : réaction en chaîne.
# Fichier : donnees/objets/derniere_etincelle.tres.
class_name ObjetExplosionVictoire
extends Objet

# Le temps (s) entre la mort et l'explosion : on voit la chaîne se propager.
const DELAI: float = 0.14
const HAUTEUR: float = 0.6

## Le rayon (m) de l'explosion.
@export var rayon: float = 3.0
## La part des PV max du mort infligée à chaque voisin (0,3 = 30 %).
@export var part_de_vie: float = 0.3
## Le coup : ses éléments, son recul, sa couleur (ses dégâts viennent de « part_de_vie »).
@export var attaque: Attaque
## L'effet de l'explosion (une scène EffetPonctuel).
@export var scene_explosion: PackedScene


func quand_ennemi_vaincu(joueur: Joueur, ennemi: Node3D) -> void:
	var mort := ennemi as Ennemi
	if mort == null or attaque == null or not mort.is_inside_tree():
		return
	var centre := mort.global_position
	var degats := mort.points_de_vie.maximum * part_de_vie
	var lieu := mort.get_parent()
	joueur.get_tree().create_timer(DELAI, false).timeout.connect(
		_exploser.bind(joueur, lieu, centre, degats)
	)


# (Variant : le joueur ou la salle ont pu disparaître entre-temps.)
func _exploser(heros: Variant, salle: Variant, centre: Vector3, degats: float) -> void:
	if not is_instance_valid(heros) or not is_instance_valid(salle):
		return
	var joueur := heros as Joueur
	var lieu := salle as Node3D
	if lieu == null or not lieu.is_inside_tree():
		return
	EffetPonctuel.creer(scene_explosion, lieu, centre + Vector3.UP * HAUTEUR, rayon)
	Ressenti.quand_explosion()
	for noeud in joueur.get_tree().get_nodes_in_group(&"ennemis"):
		var voisin := noeud as Ennemi
		if voisin == null or not voisin.peut_etre_touche():
			continue
		var ecart := voisin.global_position - centre
		ecart.y = 0.0
		if ecart.length() > rayon + Attaque.rayon_de(voisin):
			continue
		# (Pas Joueur.preparer_coup : c'est une part fixe des PV du mort, sans bonus en plus.)
		var coup := attaque.creer_coup(joueur, ecart)
		coup.degats = degats
		coup.partie = -1
		voisin.recevoir_coup(coup)
