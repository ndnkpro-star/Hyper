# objet_cendre.gd
# Objet NEUTRE « Cendre de grâce » (étape 552, demande du 25/12/2026) : chaque ennemi TUÉ PAR LA
# SPÉCIALE de l'arme augmente les dégâts de la spéciale jusqu'à la fin de la partie :
# - ennemi normal : + « part_par_ennemi » (1 %) ; boss et mini-boss : + « part_par_boss » (5 %) ;
# - créature invoquée (groupe « invocations ») : rien.
# Comme « La buveuse » (objet_buveuse.gd), mais pour la spéciale au lieu du sort. Le total est noté
# sur le joueur (il repart de 0 à chaque partie).
# Fichier : donnees/objets/cendre_de_grace.tres.
class_name ObjetCendre
extends Objet

# Sur le joueur : la part gagnée (0,07 = + 7 %). Sur l'ennemi : déjà compté / dernier coup d'une
# spéciale (coop).
const META_PART: StringName = &"cendre_part"
const META_COMPTE: StringName = &"cendre_compte"
const META_SPECIALE: StringName = &"cendre_speciale"

## Dégâts de la spéciale en plus par ennemi (0,01 = + 1 %).
@export var part_par_ennemi: float = 0.01
## Dégâts de la spéciale en plus par boss (0,05 = + 5 %).
@export var part_par_boss: float = 0.05


# Ce que la cendre a déjà gagné : 0,07 = + 7 % de dégâts pour la spéciale.
static func part_gagnee(joueur: Joueur) -> float:
	return float(joueur.get_meta(META_PART, 0.0))


# Un coup de la spéciale (frappe, technique, projectile, piège...), jamais un sort.
static func vient_de_la_speciale(coup: Coup) -> bool:
	return coup.partie == Arme.Partie.SPECIALE and not coup.par_sort


func modifier_coup(joueur: Joueur, coup: Coup, _partie: int, _numero: int) -> void:
	if vient_de_la_speciale(coup):
		coup.degats *= 1.0 + part_gagnee(joueur)


func quand_coup_porte(joueur: Joueur, ennemi: Ennemi, coup: Coup) -> void:
	if ennemi.etat == Ennemi.Etat.MORT:
		if vient_de_la_speciale(coup):
			_gagner(joueur, ennemi)
	elif ennemi.miroir:
		# Coop : c'est le serveur qui dira qu'il est mort (quand_ennemi_vaincu) : on retient
		# seulement d'où venait le dernier coup.
		ennemi.set_meta(META_SPECIALE, vient_de_la_speciale(coup))


func quand_ennemi_vaincu(joueur: Joueur, ennemi: Node3D) -> void:
	var vaincu := ennemi as Ennemi
	if vaincu != null and vaincu.miroir and bool(vaincu.get_meta(META_SPECIALE, false)):
		_gagner(joueur, vaincu)


func _gagner(joueur: Joueur, ennemi: Ennemi) -> void:
	if ennemi.has_meta(META_COMPTE) or ennemi.is_in_group(&"invocations"):
		return
	ennemi.set_meta(META_COMPTE, true)
	var total := part_gagnee(joueur) + (
		part_par_boss if Boss.compte_comme_boss(ennemi) else part_par_ennemi)
	joueur.set_meta(META_PART, total)
	ChiffreDegats.afficher_texte(
		joueur, "Cendre de grâce : +%d %%" % roundi(total * 100.0), couleur)
