# embrasement.gd
# Le sort EMBRASEMENT (feu, étape 282) : les Brûlures des ennemis proches s'embrasent d'un coup.
# Chaque ennemi à moins de « rayon » m du joueur subit les dégâts de l'attaque du sort, plus
# « degats_par_brulure » par cumul de Brûlure qu'il porte. Ces Brûlures sont alors consumées,
# puis l'explosion en pose de nouvelles (l'élément Feu de l'attaque).
# Niveau 2 (étape 579) : chaque Brûlure consumée rend « soin_par_brulure » PV au héros.
# Niveau 3 (étape 413) : un autre script, SoleilEmbrasement (le soleil qui avale les Brûlures).
# Étape 436 (effets de l'atelier 3D, idées 6a et 6b) : une COLONNE de flammes jaillit de chaque
# ennemi touché, plus haute s'il brûlait fort (1 à 3 m), et un ANNEAU de chaleur part du héros
# jusqu'au bout de la zone. Sans les fichiers, les anciens effets (flammes, disque au sol).
class_name Embrasement
extends EffetSort

const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const SCENE_IMPACT: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const SCENE_COLONNE: PackedScene = preload("res://acteurs/effets/sorts/colonne_embrasement.tscn")
const SCENE_ANNEAU: PackedScene = preload("res://acteurs/effets/sorts/anneau_embrasement.tscn")
const COULEUR: Color = Color(1.0, 0.42, 0.12)
const COULEUR_SOIN: Color = Color(0.45, 1.0, 0.5)
## La colonne atteint sa plus grande hauteur (HAUTEUR_COLONNE_MAX m) à tant de Brûlures.
const BRULURES_COLONNE_MAX: float = 10.0
const HAUTEUR_COLONNE_MAX: float = 3.0

## Distance (m) jusqu'où les Brûlures des ennemis s'embrasent.
@export var rayon: float = 7.0
## Dégâts en plus par cumul de Brûlure porté par l'ennemi.
@export var degats_par_brulure: float = 12.0
## PV rendus au héros par cumul de Brûlure consumé (0 = aucun).
@export var soin_par_brulure: float = 0.0


func commencer() -> void:
	var attaque := sort.attaque
	var centre := global_position
	var consumees := 0
	for ennemi in ennemis_autour(centre, rayon):
		var cumuls := ennemi.statuts.cumuls_de(BRULURE)
		if cumuls > 0:
			ennemi.statuts.retirer(BRULURE.tag)
			consumees += cumuls
		_faire_jaillir_la_colonne(ennemi, cumuls)
		frapper_ennemi(ennemi, attaque, centre, attaque.degats + degats_par_brulure * cumuls)
	rendre_la_vie(joueur, consumees * soin_par_brulure)
	# L'onde de feu autour du joueur : l'anneau de chaleur (ou l'ancien disque au sol).
	var anneau := EffetAtelier.poser(SCENE_ANNEAU, lieu_des_effets(), centre, rayon)
	if anneau == null or anneau.modele == null:
		if anneau != null:
			anneau.queue_free()
		DisqueExplosion.afficher(lieu_des_effets(), centre, rayon, COULEUR)
	EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), centre, 2.0, COULEUR)
	queue_free()


# Le feu avalé soigne le héros (niveaux 2 et 3).
static func rendre_la_vie(le_heros: Joueur, montant: float) -> void:
	if montant <= 0.0 or not is_instance_valid(le_heros):
		return
	var rendus := le_heros.soigner(montant)
	if rendus > 0.0:
		ChiffreDegats.afficher(le_heros, rendus, COULEUR_SOIN)


# Une colonne de flammes sous l'ennemi, haute de 1 m (sans Brûlure) à 3 m (10 Brûlures ou plus) :
# seule la hauteur grandit. Sans le fichier : l'ancienne flamme, si l'ennemi brûlait.
func _faire_jaillir_la_colonne(ennemi: Ennemi, cumuls: int) -> void:
	var lieu := ennemi.global_position
	var colonne := EffetAtelier.poser(SCENE_COLONNE, lieu_des_effets(), lieu)
	if colonne != null and colonne.modele != null:
		var part := clampf(cumuls / BRULURES_COLONNE_MAX, 0.0, 1.0)
		colonne.basis = Basis.from_scale(Vector3(1.0, lerpf(1.0, HAUTEUR_COLONNE_MAX, part), 1.0))
		return
	if colonne != null:
		colonne.queue_free()
	if cumuls > 0:
		# Une flamme sur chaque ennemi qui brûlait, plus grande s'il brûlait fort.
		EffetPonctuel.creer(SCENE_IMPACT, lieu_des_effets(), lieu, 1.0 + 0.12 * cumuls, COULEUR)
