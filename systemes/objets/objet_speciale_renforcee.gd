# objet_speciale_renforcee.gd
# Objet : tous les « coups_necessaires » DERNIERS coups du combo (le 3e) qui touchent, la prochaine
# attaque SPÉCIALE fait plus de dégâts (une seule fois, puis on recommence à compter).
# Exemple : la « Médaille du maître d'armes » (donnees/objets/medaille_du_maitre.tres, étape 441,
# demande du 22/12/2026) : tous les 3 troisièmes coups, spéciale +30 %.
# - Un 3e coup qui touche plusieurs ennemis (ou frappe plusieurs fois) compte UNE fois.
# - Quand c'est prêt, un statut (un carré à droite de la barre de vie) reste sur le héros jusqu'à
#   la spéciale. Une spéciale coupée avant de frapper, ou sans dégâts (la Potion), ne le dépense
#   pas.
class_name ObjetSpecialeRenforcee
extends Objet

# Sur le joueur (set_meta) : combien de 3e coups ont touché, et si celui qui part est déjà compté.
const META_COUPS: StringName = &"speciale_renforcee_coups"
const META_A_COMPTER: StringName = &"speciale_renforcee_a_compter"

## La place du coup qui compte dans le combo (3 = le troisième).
@export var numero_du_coup: int = 3
## Combien de fois il doit toucher.
@export var coups_necessaires: int = 3
## Dégâts en plus de la spéciale suivante (0,3 = +30 %).
@export var bonus: float = 0.3
## Le statut posé sur le héros quand la spéciale renforcée est prête.
@export var statut: Statut


func appliquer(joueur: Joueur) -> void:
	super(joueur)
	var quand := _quand_frappe_lancee.bind(joueur)
	if joueur.combat != null and not joueur.combat.frappe_lancee.is_connected(quand):
		joueur.combat.frappe_lancee.connect(quand)


func quand_attaque_lancee(joueur: Joueur, par_sort: bool) -> float:
	if par_sort or joueur.combat == null:
		return 1.0
	var combat := joueur.combat
	if combat.partie_en_cours == Arme.Partie.COMBO:
		# Un nouveau 3e coup part : il comptera une fois, dès qu'il touchera quelqu'un.
		joueur.set_meta(META_A_COMPTER, combat.numero_coup == numero_du_coup)
	elif est_prete(joueur) and _est_la_speciale(combat, combat.attaque_en_cours):
		return 1.0 + bonus
	return 1.0


func quand_coup_porte(joueur: Joueur, _ennemi: Ennemi, coup: Coup) -> void:
	if coup.par_sort or coup.partie != Arme.Partie.COMBO or coup.numero != numero_du_coup:
		return
	if est_prete(joueur) or not bool(joueur.get_meta(META_A_COMPTER, false)):
		return
	joueur.set_meta(META_A_COMPTER, false)
	var coups := int(joueur.get_meta(META_COUPS, 0)) + 1
	if coups < coups_necessaires:
		joueur.set_meta(META_COUPS, coups)
		return
	joueur.set_meta(META_COUPS, 0)
	joueur.statuts.appliquer(statut, joueur)
	ChiffreDegats.afficher_texte(joueur, "Spéciale +%d %% !" % roundi(bonus * 100.0), couleur)


func est_prete(joueur: Joueur) -> bool:
	return statut != null and joueur.statuts.a_le_statut(statut.tag)


# La spéciale frappe : le bonus est dépensé.
func _quand_frappe_lancee(attaque: Attaque, partie: int, _numero: int, joueur: Joueur) -> void:
	if partie != Arme.Partie.SPECIALE or not est_prete(joueur):
		return
	var combat := joueur.combat
	if attaque.degats <= 0.0 or not _est_la_speciale(combat, attaque):
		return
	# (La Marque de rappel qu'on pose seulement : elle ne frappe pas encore.)
	if is_instance_valid(combat.technique) and combat.technique.retient_la_recharge():
		return
	joueur.statuts.retirer(statut.tag)


# Est-ce bien la spéciale de l'arme (pas la Poursuite lunaire offerte par un autre objet) ?
func _est_la_speciale(combat: CombatJoueur, attaque: Attaque) -> bool:
	return combat.partie_en_cours == Arme.Partie.SPECIALE and combat.arme != null \
		and attaque == combat.arme.attaque_speciale
