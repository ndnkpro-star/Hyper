# salles_parfaites.gd
# « Salle parfaite ! » (étape 279, demande du 14/12/2026) : une salle de COMBAT finie sans avoir
# perdu un seul PV. La partie (partie.gd) garde un SallesParfaites : elle l'appelle quand le
# joueur entre dans une salle (commencer) et quand la salle est finie (terminer).
# Les dégâts reçus sont lus dans Statistiques.degats_subis (tous les coups et malus qui ont retiré
# des PV au joueur depuis le début de la partie) : s'ils ont monté depuis l'entrée dans la salle,
# elle n'est pas parfaite. Un coup évité (roulade, Substitution, protection) ne compte pas.
# Les salles sans ennemis (fontaine, coffre-fort de Midas, Parieur, Loterie, antichambre...) ne
# comptent pas : elles ne font ni avancer ni casser la série.
# Série : plusieurs salles parfaites d'affilée → « Salle parfaite ! (3 d'affilée) ».
# Étape 280 : les anneaux (ObjetSalleParfaite) récompensent chaque salle parfaite ; l'Anneau du
# précurseur a besoin de l'expérience gagnée dans la salle (notée à l'entrée, comparée à la fin).
class_name SallesParfaites
extends RefCounted

const COULEUR: Color = Color(1.0, 0.92, 0.45)
const TAILLE_ANNONCE: int = 30
## Une poussière de dégât (arrondi de calcul) ne casse pas la salle parfaite.
const DEGATS_NEGLIGEABLES: float = 0.01

## Nombre de salles parfaites d'affilée (remis à 0 par une salle de combat où l'on est touché).
var serie: int = 0
## Nombre de salles parfaites depuis le début de la partie (partie.gd : à 14, le passage vers
## l'Horlogerie, _ajouter_les_mondes_a_part).
var total: int = 0
## La salle en cours a-t-elle des ennemis ? Et les dégâts reçus (depuis le début de la partie)
## au moment où le joueur y est entré.
var salle_de_combat: bool = false
var degats_a_l_entree: float = 0.0
## L'expérience totale du joueur (tous niveaux compris) à son entrée dans la salle.
var experience_a_l_entree: float = 0.0


# Le joueur entre dans une salle.
func commencer(salle: Salle, joueur: Joueur) -> void:
	salle_de_combat = salle.type != null and not salle.type.vagues.is_empty()
	degats_a_l_entree = Statistiques.degats_subis
	experience_a_l_entree = SallesParfaites.experience_totale(joueur)


# La salle est finie : parfaite ? Si oui, on l'annonce et on renvoie vrai.
func terminer(joueur: Joueur, hud: Hud) -> bool:
	if not salle_de_combat:
		return false
	salle_de_combat = false
	var touche := Statistiques.degats_subis > degats_a_l_entree + DEGATS_NEGLIGEABLES
	if touche or joueur.est_mort:
		serie = 0
		return false
	serie += 1
	total += 1
	if hud != null:
		hud.annoncer(texte_annonce(serie), COULEUR, TAILLE_ANNONCE)
	# Les anneaux (Midas : or ; précurseur : part de l'expérience gagnée dans la salle).
	var experience := SallesParfaites.experience_totale(joueur) - experience_a_l_entree
	ObjetSalleParfaite.recompenser(joueur, maxf(experience, 0.0))
	return true


# Toute l'expérience gagnée depuis le niveau 1 : celle des niveaux passés, la jauge en cours, et
# celle du combat qui n'est pas encore donnée.
static func experience_totale(joueur: Joueur) -> float:
	if not is_instance_valid(joueur) or joueur.experience == null:
		return 0.0
	var experience := joueur.experience
	var total := experience.actuelle + experience.reserve
	for niveau_passe in range(1, experience.niveau):
		total += experience.necessaire_au_niveau(niveau_passe)
	return total


# « Salle parfaite ! », puis « Salle parfaite ! (2 d'affilée) »...
static func texte_annonce(nombre: int) -> String:
	if nombre <= 1:
		return "Salle parfaite !"
	return "Salle parfaite ! (%d d'affilée)" % nombre
