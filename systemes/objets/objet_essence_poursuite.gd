# objet_essence_poursuite.gd
# Objet : l'« Essence de poursuite » (donnees/objets/essence_de_poursuite.tres, étape 441, demande
# du 22/12/2026) : la PREMIÈRE projection que subit un ennemi (ou un boss) ÉTOURDI déclenche chez
# le héros la « Poursuite lunaire » (la spéciale du Taijutsu), avec n'importe quelle arme : il se
# téléporte derrière l'ennemi projeté, l'arrête net et enchaîne son Balayage lunaire.
# C'est gratuit : la vraie spéciale du héros n'est pas dépensée.
# « Première » : une seule fois par étourdissement (l'ennemi doit être étourdi de nouveau).
# C'est ProjectionEnnemi.projeter qui appelle quand_projete() ; la Poursuite elle-même attend que
# le héros puisse agir (voir PoursuiteImposee).
class_name ObjetEssencePoursuite
extends Objet

# Sur l'ennemi (set_meta) : la fin (Time.get_ticks_msec) de l'étourdissement déjà utilisé.
const META_FIN: StringName = &"essence_poursuite_fin"

## La spéciale déclenchée (donnees/armes/taijutsu/poursuite_lunaire.tres).
@export var speciale: SpecialeArme


# « cible » est projetée par le héros « joueur » (appelé juste avant qu'elle s'envole).
static func quand_projete(joueur: Joueur, cible: Ennemi) -> void:
	if not is_instance_valid(joueur) or cible.etat == Ennemi.Etat.MORT:
		return
	for objet in joueur.objets:
		if objet is ObjetEssencePoursuite:
			(objet as ObjetEssencePoursuite)._declencher(joueur, cible)
			return


func _declencher(joueur: Joueur, cible: Ennemi) -> void:
	if speciale == null or speciale.attaque == null:
		return
	var reste := ProjectionEnnemi.etourdi_restant(cible)
	if cible is Boss:
		reste = (cible as Boss).temps_etourdi()
	var maintenant := Time.get_ticks_msec()
	if reste <= 0.0 or maintenant < int(cible.get_meta(META_FIN, 0)):
		return
	cible.set_meta(META_FIN, maintenant + roundi(reste * 1000.0) + 100)
	PoursuiteImposee.lancer(joueur, cible, speciale.attaque)
