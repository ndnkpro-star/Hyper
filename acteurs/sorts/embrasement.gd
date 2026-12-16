# embrasement.gd
# Le sort EMBRASEMENT (feu, étape 282) : les Brûlures des ennemis proches s'embrasent d'un coup.
# Chaque ennemi à moins de « rayon » m du joueur subit les dégâts de l'attaque du sort, plus
# « degats_par_brulure » par cumul de Brûlure qu'il porte. Ces Brûlures sont alors consumées
# (sauf au niveau 3), puis l'explosion en pose de nouvelles (l'élément Feu de l'attaque).
# Niveau 3 : chaque ennemi qui brûlait explose à son tour, un instant après, sur ses voisins.
class_name Embrasement
extends EffetSort

const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const SCENE_IMPACT: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const COULEUR: Color = Color(1.0, 0.42, 0.12)
## Temps (s) entre l'embrasement et les explosions en chaîne (niveau 3).
const DELAI_CHAINE: float = 0.3

## Distance (m) jusqu'où les Brûlures des ennemis s'embrasent.
@export var rayon: float = 7.0
## Dégâts en plus par cumul de Brûlure porté par l'ennemi.
@export var degats_par_brulure: float = 6.0
## Vrai : les Brûlures disparaissent en s'embrasant. Faux (niveau 3) : elles restent.
@export var consume_les_brulures: bool = true
## Niveau 3 : chaque ennemi qui brûlait explose ensuite sur ses voisins à moins de ce rayon (m),
## avec « Attaque Chaine » (0 = pas d'explosion en chaîne).
@export var rayon_chaine: float = 0.0
@export var attaque_chaine: Attaque

# Les ennemis qui brûlaient (pour les explosions en chaîne), et le temps avant qu'elles partent.
var embrases: Array[Ennemi] = []
var temps_avant_chaine: float = 0.0


func commencer() -> void:
	var attaque := sort.attaque
	var centre := global_position
	for ennemi in ennemis_autour(centre, rayon):
		var cumuls := ennemi.statuts.cumuls_de(BRULURE)
		if cumuls > 0:
			embrases.append(ennemi)
			if consume_les_brulures:
				ennemi.statuts.retirer(BRULURE.tag)
			# Une flamme sur chaque ennemi qui brûlait, plus grande s'il brûlait fort.
			EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), ennemi.global_position,
					1.0 + 0.12 * cumuls, COULEUR)
		frapper_ennemi(ennemi, attaque, centre, attaque.degats + degats_par_brulure * cumuls)
	# L'onde de feu autour du joueur.
	DisqueExplosion.afficher(lieu_des_effets(), centre, rayon, COULEUR)
	EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), centre, 2.0, COULEUR)
	if rayon_chaine > 0.0 and attaque_chaine != null and not embrases.is_empty():
		temps_avant_chaine = DELAI_CHAINE
	else:
		queue_free()


func _physics_process(delta: float) -> void:
	if temps_avant_chaine <= 0.0:
		return
	temps_avant_chaine -= delta
	if temps_avant_chaine > 0.0:
		return
	for ennemi in embrases:
		if is_instance_valid(ennemi):
			_exploser_sur_les_voisins(ennemi)
	queue_free()


# Niveau 3 : l'ennemi qui brûlait explose ; ses voisins (pas lui) sont touchés et prennent feu.
func _exploser_sur_les_voisins(ennemi: Ennemi) -> void:
	var centre := ennemi.global_position
	DisqueExplosion.afficher(lieu_des_effets(), centre, rayon_chaine, COULEUR)
	EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), centre, rayon_chaine * 0.5, COULEUR)
	for voisin in ennemis_autour(centre, rayon_chaine):
		if voisin != ennemi:
			frapper_ennemi(voisin, attaque_chaine, centre)
