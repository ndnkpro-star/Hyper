# automate.gd
# Un AUTOMATE de l'Horlogerie qui se bat au corps à corps (étape 462) : le Soldat à clé et le
# Garde de cuivre. C'est un ennemi de base, plus un RESSORT (nœud « Ressort » de sa scène, voir
# ressort.gd, où sont tous les réglages) : remonté, il se bat ; vide, il s'arrête.
# L'Arbalétrier a le même ressort, mais il tire de loin : voir automate_tireur.gd.
class_name Automate
extends Ennemi

@onready var ressort: Ressort = $Corps/Ressort


## Protégé : rien ne peut le blesser ni le déplacer en ce moment (Garde de cuivre remonté).
func est_protege() -> bool:
	return ressort.bloque_les_coups and not ressort.est_vide()


# Ressort vide : il ne suit plus personne et n'attaque plus. Sinon, il va à l'allure du ressort.
func _poursuivre(delta: float) -> Vector3:
	if ressort.est_vide():
		return Vector3.ZERO
	return super(delta) * ressort.allure()


func _debut_attaque_active() -> void:
	ressort.user(ressort.usure_attaque)


func recevoir_coup(coup: Coup) -> void:
	if etat != Etat.MORT and ressort.bloque(coup):
		return
	super(coup)


# Une zone au sol (une traînée de feu...) ne pose rien non plus sur un automate protégé.
func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if est_protege():
		return
	super(element, source, nombre_cumuls)


func _multiplicateur_degats_recus(coup: Coup) -> float:
	return super(coup) * ressort.facteur_degats()


# Coop : le serveur dit aux téléphones si son ressort est vide.
func etat_special() -> int:
	return 1 if ressort.est_vide() else 0


func recevoir_etat_special(code: int) -> void:
	ressort.recevoir(code == 1)
