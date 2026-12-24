# relevement.gd
# RELEVER un pion tombé (étape 512) : les deux cercles de la canalisation, sous le lanceur et là où
# le pion est tombé, et le pion qui se remet debout. Partagé par l'Augure et l'Impératrice (chacun
# a le sien) : la canalisation elle-même est la PRÉPARATION de leur attaque (un coup l'interrompt).
class_name Relevement
extends RefCounted

## Ils relèvent un pion tombé à moins de cette distance (m).
const PORTEE: float = 16.0

var lanceur: Ennemi = null
var tombe: PionTombe = null
var cercles: Array[CercleCanalisation] = []


func commencer(par: Ennemi, voulu: PionTombe, couleur: Color) -> void:
	lanceur = par
	tombe = voulu
	cercles = [
		CercleCanalisation.poser(par, couleur, CercleCanalisation.DIAMETRE_CIBLE),
		CercleCanalisation.poser(voulu, couleur, CercleCanalisation.DIAMETRE_CIBLE, par),
	]


## La canalisation est allée au bout : le pion se relève.
func finir() -> void:
	if is_instance_valid(tombe) and not tombe.is_queued_for_deletion():
		tombe.relever(lanceur)
	arreter()


func arreter() -> void:
	lanceur = null
	tombe = null
	for cercle: Variant in cercles:
		CercleCanalisation.enlever(cercle)
	cercles.clear()
