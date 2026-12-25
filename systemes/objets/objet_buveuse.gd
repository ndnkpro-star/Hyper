# objet_buveuse.gd
# Objet NEUTRE « La buveuse » (étape 518, demande du 24/12/2026) : chaque ennemi TUÉ PAR LE SORT du
# joueur augmente TOUS ses dégâts jusqu'à la fin de la partie :
# - ennemi normal : + « part_par_ennemi » (1 %) ; boss et mini-boss : + « part_par_boss » (5 %) ;
# - créature invoquée (groupe « invocations ») : rien, sinon un boss qui en appelle sans fin la
#   remplirait toute seule.
# « Tué par le sort » : le coup qui le termine vient du sort (projectile, zone, fée Rouquine...), ou
# de l'Âme sœur, l'alliée appelée par un sort.
# Le total est noté sur le joueur (il repart de 0 à chaque partie).
# Fichier : donnees/objets/la_buveuse.tres.
class_name ObjetBuveuse
extends Objet

# Sur le joueur : la part gagnée (0,07 = + 7 %). Sur l'ennemi : déjà bu / dernier coup d'un sort.
const META_PART: StringName = &"buveuse_part"
const META_BU: StringName = &"buveuse_bu"
const META_SORT: StringName = &"buveuse_sort"

## Dégâts en plus par ennemi (0,01 = + 1 %).
@export var part_par_ennemi: float = 0.01
## Dégâts en plus par boss (0,05 = + 5 %).
@export var part_par_boss: float = 0.05


# Ce qu'elle a déjà bu : 0,07 = + 7 % de dégâts.
static func part_gagnee(joueur: Joueur) -> float:
	return float(joueur.get_meta(META_PART, 0.0))


func modifier_coup(joueur: Joueur, coup: Coup, _partie: int, _numero: int) -> void:
	coup.degats *= 1.0 + part_gagnee(joueur)


func quand_coup_porte(joueur: Joueur, ennemi: Ennemi, coup: Coup) -> void:
	if ennemi.etat == Ennemi.Etat.MORT:
		if coup.par_sort:
			_boire(joueur, ennemi)
	elif ennemi.miroir:
		# Coop : c'est le serveur qui dira qu'il est mort (quand_ennemi_vaincu) : on retient
		# seulement d'où venait le dernier coup.
		ennemi.set_meta(META_SORT, coup.par_sort)


func quand_ennemi_vaincu(joueur: Joueur, ennemi: Node3D) -> void:
	var vaincu := ennemi as Ennemi
	if vaincu == null:
		return
	var par_l_ame := is_instance_valid(vaincu.dernier_attaquant) \
		and vaincu.dernier_attaquant is AmeSoeur
	if par_l_ame or (vaincu.miroir and bool(vaincu.get_meta(META_SORT, false))):
		_boire(joueur, vaincu)


func _boire(joueur: Joueur, ennemi: Ennemi) -> void:
	if ennemi.has_meta(META_BU) or ennemi.is_in_group(&"invocations"):
		return
	ennemi.set_meta(META_BU, true)
	var total := part_gagnee(joueur) + (
		part_par_boss if Boss.compte_comme_boss(ennemi) else part_par_ennemi)
	joueur.set_meta(META_PART, total)
	ChiffreDegats.afficher_texte(joueur, "La buveuse : +%d %%" % roundi(total * 100.0), couleur)
