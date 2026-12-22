# objet_soin_statut.gd
# Effet déclenché : chaque malus (statut) que le joueur pose sur un ennemi lui rend
# des points de vie, et aussi (si coché) chaque fois qu'un malus « agit », c'est-à-dire
# inflige des dégâts dans le temps (ex. chaque petit coup de la brûlure).
# Étape 255 : la Sangsue ne coche plus « aussi_quand_il_agit », et un malus posé par une ZONE au
# sol (flammes, traînée de la Tempête de fuego...) ne soigne pas : seulement les malus des coups.
# Étape 439 : un plafond, « soin_max_par_seconde » (Sangsue : 1 PV par seconde au plus) ; les malus
# posés pendant l'attente ne soignent pas (ils ne sont pas gardés pour plus tard).
# Exemple : la « Sangsue » (donnees/objets/sangsue.tres).
class_name ObjetSoinStatut
extends Objet

const COULEUR_SOIN: Color = Color(0.35, 1.0, 0.55)
# Sur le joueur (set_meta) : le moment (Time.get_ticks_msec) à partir duquel l'objet peut de
# nouveau soigner. (L'objet est un fichier partagé : ce qui change se note sur le joueur.)
const META_PROCHAIN_SOIN: String = "prochain_soin_statut_"

## Points de vie rendus à chaque malus posé.
@export var soin_par_statut: float = 1.0
## Les statuts qui comptent (laisser vide : tous les statuts).
@export var statuts_concernes: Array[Statut] = []
## Si coché : soigne aussi chaque fois qu'un malus inflige ses dégâts (brûlure...).
@export var aussi_quand_il_agit: bool = true
## Points de vie rendus au plus par seconde (0 = sans limite). Sangsue : 1.
@export var soin_max_par_seconde: float = 0.0


func quand_statut_pose(joueur: Joueur, _ennemi: Ennemi, statut: Statut) -> void:
	# Posé par une zone au sol (un effet, pas un coup) : pas de soin.
	if ZoneElement.pose_en_cours:
		return
	_soigner(joueur, statut)


func quand_statut_agit(joueur: Joueur, _ennemi: Ennemi, statut: Statut, _degats: float) -> void:
	if aussi_quand_il_agit:
		_soigner(joueur, statut)


func _soigner(joueur: Joueur, statut: Statut) -> void:
	if not statuts_concernes.is_empty() and not statut in statuts_concernes:
		return
	# Déjà au maximum de points de vie : rien à soigner (et pas de chiffre affiché).
	if joueur.points_de_vie.actuels >= joueur.points_de_vie.maximum:
		return
	var maintenant := Time.get_ticks_msec()
	var cle := StringName(META_PROCHAIN_SOIN + resource_path.get_file().get_basename())
	if soin_max_par_seconde > 0.0 and maintenant < int(joueur.get_meta(cle, 0)):
		return
	var rendu := joueur.soigner(soin_par_statut)
	if rendu <= 0.0:
		return
	if soin_max_par_seconde > 0.0:
		# 1 PV rendu avec un plafond de 1 PV par seconde : 1 seconde d'attente.
		var attente := roundi(1000.0 * soin_par_statut / soin_max_par_seconde)
		joueur.set_meta(cle, maintenant + attente)
	ChiffreDegats.afficher(joueur, rendu, COULEUR_SOIN)
