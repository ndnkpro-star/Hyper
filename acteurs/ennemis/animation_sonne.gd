# animation_sonne.gd
# L'animation d'un ennemi SONNÉ (étape 511) : une entrée (le bouclier vole en éclats, les chevaux
# s'écroulent...), puis une boucle (il titube) tant que le statut dure. Partagée par toutes les
# pièces de l'Échiquier et l'Impératrice : chacune donne les noms de ses animations.
class_name AnimationSonne
extends RefCounted

## Les statuts qui la déclenchent.
const TAGS: Array[StringName] = [&"groggy", &"sans_defense"]

var entree: String = ""
var duree_entree: float = 0.6
var boucle: String = ""
var duree_boucle: float = 1.5
var en_cours: bool = false
var temps: float = 0.0


func _init(nom_entree: String, duree: float, nom_boucle: String, tour: float) -> void:
	entree = nom_entree
	duree_entree = duree
	boucle = nom_boucle
	duree_boucle = tour


## À appeler à chaque pas, APRÈS l'animation normale de l'ennemi.
func suivre(statuts: Statuts, modele: ModeleAnime, delta: float) -> void:
	var sonne := false
	for tag in TAGS:
		sonne = sonne or statuts.a_le_statut(tag)
	if sonne and not en_cours:
		temps = 0.0
		modele.jouer_action(entree, duree_entree)
	elif sonne:
		temps += delta
		if temps >= duree_entree * 0.95:
			modele.jouer_en_boucle(boucle, duree_boucle, 0.25)
		elif modele.action != entree and modele.a_l_animation(entree) and not modele.est_mort:
			# Un autre coup l'a coupée : elle reprend où elle en était (ce qu'il a perdu ne revient
			# pas dans ses mains).
			modele.jouer_action(entree, duree_entree)
			modele.lecteur.seek(
				modele.lecteur.get_animation(entree).length * temps / duree_entree, true)
	elif en_cours:
		modele.arreter_action()
	en_cours = sonne
