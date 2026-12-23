# automate_tireur.gd
# Un TIREUR À RESSORT de l'Horlogerie (étape 462) : un archer (il garde ses distances) avec un
# ressort dans le dos (nœud « Ressort » de sa scène, voir ressort.gd). C'est la base du Planétaire
# (étape 481), qui a pris la place de l'Arbalétrier à ressort (gardé pour plus tard, voir
# docs/PEAUFINAGE.md). Il ne s'arrête jamais tout à fait : ressort vide, il est seulement AFFAIBLI.
# Il s'éloigne lentement, il ne tire plus, et il reçoit plus de dégâts, jusqu'à ce qu'il soit
# remonté.
class_name AutomateTireur
extends Archer

@onready var ressort: Ressort = $Corps/Ressort


func _poursuivre(delta: float) -> Vector3:
	return super(delta) * ressort.allure()


func _choisir_attaque(distance: float) -> Attaque:
	return null if ressort.est_vide() else super(distance)


func _debut_attaque_active() -> void:
	super()
	ressort.user(ressort.usure_attaque)


func _multiplicateur_degats_recus(coup: Coup) -> float:
	return super(coup) * ressort.facteur_degats()


# Coop : le serveur dit aux téléphones si son ressort est vide.
func etat_special() -> int:
	return 1 if ressort.est_vide() else 0


func recevoir_etat_special(code: int) -> void:
	ressort.recevoir(code == 1)
