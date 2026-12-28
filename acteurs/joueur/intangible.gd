# intangible.gd
# Le héros INTANGIBLE pendant ses combos d'arme (étape 579) : un statut du héros peut le demander
# (Statut.intangible_en_combo : la Surcharge niveau 3). Du premier coup du combo jusqu'à la fin du
# dernier (plus un petit instant, pour relier deux coups), aucune attaque ne le touche.
# Les malus qu'il porte déjà continuent : ils sont en lui.
class_name Intangible
extends RefCounted

## Temps (ms) où il le reste encore après un coup, pour relier deux coups d'un même combo.
const LIAISON: int = 200
## Le moment du dernier coup (gardé sur le héros).
const META_DERNIER_COUP: StringName = &"intangible_dernier_coup"
## Le voile du héros : la couleur des éclairs de la Surcharge.
const COULEUR: Color = Color(0.72, 0.62, 1.0, 0.62)


static func est_intangible(joueur: Joueur) -> bool:
	if joueur == null or joueur.statuts == null or joueur.combat == null:
		return false
	if not _statut_le_permet(joueur.statuts):
		return false
	var combat := joueur.combat
	var maintenant := Time.get_ticks_msec()
	if combat.attaque_en_cours != null and combat.partie_en_cours == Arme.Partie.COMBO:
		joueur.set_meta(META_DERNIER_COUP, maintenant)
		return true
	return maintenant - int(joueur.get_meta(META_DERNIER_COUP, -LIAISON)) < LIAISON


static func _statut_le_permet(statuts: Statuts) -> bool:
	for valeur in statuts.actifs.values():
		if (valeur as Statuts.StatutActif).statut.intangible_en_combo:
			return true
	return false
