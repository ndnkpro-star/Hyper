# objet_recharge_combo.gd
# Objet : à chaque 3e coup du combo, la recharge de l'attaque SPÉCIALE avance de « secondes » s.
# Exemple : le « Tambour de Raijin » (donnees/objets/tambour_de_raijin.tres, étape 570, demande du
# 25/12/2026).
# - Il suffit de DONNER le 3e coup : pas besoin qu'il touche.
# - Une spéciale qui se recharge en coups (la Potion) : elle avance de « coups » coup(s).
class_name ObjetRechargeCombo
extends Objet

## La place du coup qui compte dans le combo (3 = le troisième).
@export var numero_du_coup: int = 3
## Secondes de recharge en moins à chaque fois.
@export var secondes: float = 1.0
## Pour une spéciale qui se recharge en coups : combien de coups en moins.
@export var coups: int = 1


func appliquer(joueur: Joueur) -> void:
	super(joueur)
	var quand := _quand_frappe_lancee.bind(joueur)
	if joueur.combat != null and not joueur.combat.frappe_lancee.is_connected(quand):
		joueur.combat.frappe_lancee.connect(quand)


# Le coup part (sa préparation est finie) : est-ce le 3e du combo ?
func _quand_frappe_lancee(_attaque: Attaque, partie: int, numero: int, joueur: Joueur) -> void:
	if partie != Arme.Partie.COMBO or numero != numero_du_coup:
		return
	var combat := joueur.combat
	if combat.coups_avant_speciale > 0:
		# (Comme si un coup de plus avait touché : c'est CombatJoueur qui dit « prête ! ».)
		for i in coups:
			var compte := Coup.new()
			compte.partie = Arme.Partie.COMBO
			combat.compter_coup_pour_la_speciale(compte)
		return
	if combat.recharge_speciale <= 0.0:
		return
	combat.recharge_speciale = maxf(combat.recharge_speciale - secondes, 0.0)
	var texte := "Spéciale prête !" if combat.recharge_speciale <= 0.0 \
		else "Spéciale -%d s" % roundi(secondes)
	ChiffreDegats.afficher_texte(joueur, texte, couleur)
