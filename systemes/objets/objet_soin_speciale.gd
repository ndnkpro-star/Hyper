# objet_soin_speciale.gd
# Objet d'EAU (étape 578, demande du 28/12/2026) : un ennemi achevé par l'attaque SPÉCIALE rend
# « soin » points de vie au héros (5).
# Pour savoir quel coup l'a achevé : ReactionCoup note le dernier coup reçu sur chaque ennemi.
# Fichier : donnees/objets/lotus_des_naiades.tres.
class_name ObjetSoinSpeciale
extends Objet

const COULEUR_SOIN: Color = Color(0.35, 1.0, 0.55)
const META_PARTIE: StringName = &"partie_du_dernier_coup"
const META_MOMENT: StringName = &"moment_du_dernier_coup"
# Le coup compte s'il a moins de ce nombre de pas de physique (en coop, la mort arrive par le
# réseau, un peu après).
const PAS_MAX: int = 20

@export var soin: float = 5.0


## Note le coup que cet ennemi vient de recevoir (appelée par ReactionCoup.reagir).
static func noter(cible: Ennemi, coup: Coup) -> void:
	cible.set_meta(META_PARTIE, coup.partie)
	cible.set_meta(META_MOMENT, Engine.get_physics_frames())


## Cet ennemi vaincu a-t-il été achevé par l'attaque spéciale ? (Aussi pour l'énergie du Coup de
## grâce : Endurance.)
static func acheve_par_la_speciale(ennemi: Node3D) -> bool:
	return int(ennemi.get_meta(META_PARTIE, -1)) == Arme.Partie.SPECIALE \
		and Engine.get_physics_frames() - int(ennemi.get_meta(META_MOMENT, 0)) <= PAS_MAX


func quand_ennemi_vaincu(joueur: Joueur, ennemi: Node3D) -> void:
	if not acheve_par_la_speciale(ennemi):
		return
	var rendu := joueur.soigner(soin)
	if rendu > 0.0:
		ChiffreDegats.afficher(joueur, rendu, COULEUR_SOIN)
