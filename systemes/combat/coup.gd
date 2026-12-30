# coup.gd
# Un « coup » : le message envoyé à une cible quand une attaque la touche.
# Il dit qui frappe, avec quelle attaque, combien de dégâts et dans quel sens.
# Il transporte aussi les éléments (feu, foudre...) : c'est par lui que
# passent les synergies.
# RefCounted : un petit objet de données, effacé tout seul quand plus personne
# ne s'en sert (contrairement aux nœuds, il n'est pas dans la scène).
class_name Coup
extends RefCounted

## Le personnage qui frappe.
var source: Node3D
## L'attaque utilisée.
var attaque: Attaque
var degats: float = 0.0
## Force du recul.
var recul: float = 0.0
## Coup de POUSSÉE (Attaque.poussee, étape 295) : le héros touché est projeté (ProjectionJoueur).
var poussee: bool = false
## Longueur (m) du vol de la poussée (Attaque.distance_poussee, étape 414).
var distance_poussee: float = 6.0
## La poussée le fait rouler au sol (Attaque.poussee_au_sol).
var poussee_au_sol: bool = false
## Coup qui projette les ennemis (Attaque.projection, étape 406) : distance (m), 0 = non.
var projection: float = 0.0
## Coup imparable (Attaque.imparable, étape 407) : ni Substitution, ni Bouclier d'Âme sœur.
var imparable: bool = false
## Sens du coup (de l'attaquant vers la cible), pour le recul.
var direction: Vector3 = Vector3.ZERO
## Pour un coup du joueur : la partie du set (Arme.Partie : combo, chargée, spéciale) ;
## -1 sinon (sort, orbe, coup d'un ennemi...).
var partie: int = -1
## Pour un coup du combo : sa place (1, 2, 3...) ; 0 sinon.
var numero: int = 0
## Si vrai, le coup interrompt l'attaque de l'ennemi touché (et l'étourdit un instant).
## Pour le joueur, seuls les gros coups le font (voir Joueur.preparer_coup).
var interrompt: bool = true
## Vrai si le coup vient d'un projectile (boule de feu, shuriken, goutte d'eau...).
var par_projectile: bool = false
## Vrai si le coup vient d'un sort du joueur (boule de feu, bourrasque, torrent...).
var par_sort: bool = false
## Vrai si un AUTRE projectile du même lancer de l'arme (Trois kunai, Grues de papier...) a déjà
## touché cette cible : ce coup ne fait que ses dégâts (ni statut, ni cumul, ni effet d'objet).
## Rempli par Projectile._noter_la_cible_du_lancer() (étape 247, demande du 08/12/2026).
var effets_deja_poses: bool = false
## Les statuts (leur « tag ») que la cible avait juste AVANT ce coup (ex. &"mouille").
## Rempli par la cible quand elle reçoit le coup.
var statuts_avant: Array[StringName] = []
## Les éléments transportés : chacun pose son statut sur la cible.
var elements: Array[Element] = []
## Cumuls posés en plus, par élément (objets élémentaires) : { Element -> nombre }.
var cumuls_bonus: Dictionary = {}
## Durée ajoutée au statut, par élément (objets élémentaires) : { Element -> secondes }.
var duree_bonus: Dictionary = {}


## Ce coup traverse toutes les protections, d'où qu'il vienne (la Flèche du cataclysme, étape 581).
## À ne pas mettre contre un boss : leurs boucliers doivent tenir.
var brise_tout: bool = false


# Un coup FORT brise les boucliers : l'attaque chargée, la spéciale, et les coups du combo réglés
# pour ça (Attaque.brise_boucliers : le Fend-terre, étape 520). Tout nouvel ennemi protégé, mur ou
# rempart doit passer par ici (ou par partie_forte, quand on n'a pas de Coup).
func est_fort() -> bool:
	return brise_tout or partie_forte(partie, attaque)


static func partie_forte(la_partie: int, l_attaque: Attaque) -> bool:
	if la_partie == Arme.Partie.CHARGEE or la_partie == Arme.Partie.SPECIALE:
		return true
	return la_partie == Arme.Partie.COMBO and l_attaque != null and l_attaque.brise_boucliers
