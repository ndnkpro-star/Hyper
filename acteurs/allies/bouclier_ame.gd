# bouclier_ame.gd
# Le BOUCLIER d'Âme sœur (sort Âme sœur niveau 2, étape 289) : le statut « bouclier_ame »
# (donnees/statuts/bouclier_ame.tres, une bulle lilas autour du porteur) BLOQUE le premier coup
# reçu, puis disparaît. Âme sœur le lance sur elle ET sur le héros (AmeSoeur._verifier_bouclier).
# absorber() est appelé au début de recevoir_coup() du héros et d'Âme sœur.
# « RefCounted » + fonctions « static » : un simple outil, sans nœud.
class_name BouclierAme
extends RefCounted

const TAG: StringName = &"bouclier_ame"
const COULEUR: Color = Color(0.85, 0.65, 1.0)
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")


# Vrai si le porteur a le bouclier : le coup est bloqué (rien ne passe) et le bouclier se brise.
static func absorber(porteur: Node3D, ses_statuts: Statuts) -> bool:
	if ses_statuts == null or not ses_statuts.a_le_statut(TAG):
		return false
	ses_statuts.retirer(TAG)
	ChiffreDegats.afficher_bloque(porteur, COULEUR, "Bloqué !")
	var lieu := porteur.get_parent()
	if lieu != null:
		EffetPonctuel.creer(SCENE_ECLAT, lieu, porteur.global_position + Vector3.UP * 0.8, 1.2, COULEUR)
	return true
