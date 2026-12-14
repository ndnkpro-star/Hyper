# objet_salle_parfaite.gd
# Objets NEUTRES qui récompensent chaque « Salle parfaite ! » (étape 280, demande du 14/12/2026 ;
# voir SallesParfaites, niveaux/commun/salles_parfaites.gd) :
# - 💍 Anneau de Midas (donnees/objets/anneau_de_midas.tres) : + « or_par_salle » (15) pièces d'or ;
# - 💍 Anneau du précurseur (anneau_du_precurseur.tres) : + « part_experience » (10 %) de
#   l'expérience gagnée dans la salle (choix de la personne : « 10 % de l'XP de la salle »).
# SallesParfaites.terminer() appelle ObjetSalleParfaite.recompenser(joueur, experience).
class_name ObjetSalleParfaite
extends Objet

const COULEUR_EXPERIENCE: Color = Color(0.55, 0.85, 1.0)

## Pièces d'or gagnées à chaque salle parfaite.
@export var or_par_salle: int = 0
## Part de l'expérience gagnée dans la salle, donnée en plus à chaque salle parfaite (0,1 = 10 %).
@export var part_experience: float = 0.0


# Une salle parfaite : chaque anneau du joueur donne sa récompense (les anneaux s'additionnent).
# « experience_de_la_salle » : l'expérience gagnée depuis l'entrée dans la salle.
# « static » : ObjetSalleParfaite.recompenser(joueur, 120.0).
static func recompenser(joueur: Joueur, experience_de_la_salle: float) -> void:
	if not is_instance_valid(joueur) or joueur.est_mort:
		return
	var pieces := 0
	var part := 0.0
	for objet in joueur.objets:
		var anneau := objet as ObjetSalleParfaite
		if anneau != null:
			pieces += anneau.or_par_salle
			part += anneau.part_experience
	if pieces > 0:
		joueur.gagner_or(pieces)
		ChiffreDegats.afficher_texte(joueur, "+%d or" % pieces, PieceOr.COULEUR_OR)
	var experience := experience_de_la_salle * part
	if experience > 0.0:
		joueur.experience.gagner(experience)
		# Coop : l'expérience est commune, les coéquipiers la reçoivent aussi (comme la Loterie).
		Reseau.partager_experience(experience)
		ChiffreDegats.afficher_texte(joueur, "+%d XP" % maxi(roundi(experience), 1),
			COULEUR_EXPERIENCE)
