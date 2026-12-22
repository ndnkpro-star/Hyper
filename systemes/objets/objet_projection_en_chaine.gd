# objet_projection_en_chaine.gd
# Objet : un ennemi PROJETÉ qui en touche un autre le blesse et le projette à son tour (un peu).
# Exemple : les « Quilles de Borée » (donnees/objets/quilles_de_boree.tres, étape 441, demande du
# 22/12/2026) : 50 dégâts, projeté à 2 m. Le touché vole : il peut en toucher un autre, et ainsi
# de suite (un ennemi n'est touché qu'une fois par réaction en chaîne).
# C'est ProjectionEnnemi (le vol) qui surveille les contacts et appelle heurter().
# Un boss touché prend les dégâts, mais il ne vole que s'il est étourdi (étape 440).
class_name ObjetProjectionEnChaine
extends Objet

# Sur l'ennemi (set_meta) : le moment à partir duquel il peut être touché de nouveau.
const META_PROCHAIN_CHOC: StringName = &"projection_en_chaine_prochain"
## Le petit éclat du choc : sa taille (m).
const TAILLE_ECLAT: float = 1.2

## Dégâts de l'ennemi touché par un ennemi projeté.
@export var degats: float = 50.0
## Distance (m) sur laquelle il est projeté à son tour.
@export var distance: float = 2.0
## Un même ennemi ne peut pas être touché plus d'une fois pendant ce temps (s).
@export var delai_par_ennemi: float = 1.0
## Le nom du choc, pour le coup (vide de recul et d'élément).
@export var attaque: Attaque


# L'objet de ce genre que possède « joueur » (null s'il n'en a pas).
static func de(joueur: Joueur) -> ObjetProjectionEnChaine:
	if not is_instance_valid(joueur):
		return null
	for objet in joueur.objets:
		if objet is ObjetProjectionEnChaine:
			return objet as ObjetProjectionEnChaine
	return null


# Un ennemi projeté vient de toucher « touche ». « deja » : les ennemis déjà pris dans cette
# réaction en chaîne (la même liste est transmise au vol suivant).
func heurter(joueur: Joueur, touche: Ennemi, sens: Vector3, deja: Array) -> void:
	deja.append(touche)
	var maintenant := Time.get_ticks_msec()
	if maintenant < int(touche.get_meta(META_PROCHAIN_CHOC, 0)):
		return
	touche.set_meta(META_PROCHAIN_CHOC, maintenant + roundi(delai_par_ennemi * 1000.0))
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, touche.get_parent(),
		touche.global_position + Vector3.UP * 0.8, TAILLE_ECLAT, couleur)
	var coup := attaque.creer_coup(joueur, sens)
	coup.degats = degats
	joueur.preparer_coup(coup, -1, 0)
	touche.recevoir_coup(coup)
	# (Vaincu par le choc : son corps vole quand même, et peut en toucher un autre.)
	if is_instance_valid(touche):
		ProjectionEnnemi.projeter(touche, sens, distance, joueur, false, false, deja)
