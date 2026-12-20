# embrasement.gd
# Le sort EMBRASEMENT (feu, étape 282) : les Brûlures des ennemis proches s'embrasent d'un coup.
# Chaque ennemi à moins de « rayon » m du joueur subit les dégâts de l'attaque du sort, plus
# « degats_par_brulure » par cumul de Brûlure qu'il porte. Ces Brûlures sont alors consumées,
# puis l'explosion en pose de nouvelles (l'élément Feu de l'attaque).
# Niveau 3 (étape 413) : un autre script, SoleilEmbrasement (le soleil qui avale les Brûlures).
class_name Embrasement
extends EffetSort

const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const SCENE_IMPACT: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const COULEUR: Color = Color(1.0, 0.42, 0.12)

## Distance (m) jusqu'où les Brûlures des ennemis s'embrasent.
@export var rayon: float = 7.0
## Dégâts en plus par cumul de Brûlure porté par l'ennemi.
@export var degats_par_brulure: float = 6.0


func commencer() -> void:
	var attaque := sort.attaque
	var centre := global_position
	for ennemi in ennemis_autour(centre, rayon):
		var cumuls := ennemi.statuts.cumuls_de(BRULURE)
		if cumuls > 0:
			ennemi.statuts.retirer(BRULURE.tag)
			# Une flamme sur chaque ennemi qui brûlait, plus grande s'il brûlait fort.
			EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), ennemi.global_position,
					1.0 + 0.12 * cumuls, COULEUR)
		frapper_ennemi(ennemi, attaque, centre, attaque.degats + degats_par_brulure * cumuls)
	# L'onde de feu autour du joueur.
	DisqueExplosion.afficher(lieu_des_effets(), centre, rayon, COULEUR)
	EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), centre, 2.0, COULEUR)
	queue_free()
