# forme_roue.gd
# Le DESSIN de la roue du Ten-Chi-Jin (étape 582) : le modèle de l'atelier 3D, « la scie »
# (28/12/2026), 2 m de diamètre, avec le contour noir du jeu.
# C'est le nœud « Forme » de sa scène : shuriken_roue.gd le fait tourner autour de son axe local Y
# (couché en travers par la scène). En coop, les autres téléphones le recopient avec ce script.
class_name FormeRoue
extends Node3D

const FICHIER: String = "res://modeles/effets/sorts/shuriken_roue.glb"


func _ready() -> void:
	var modele := ModeleEffet.creer(self, FICHIER)
	if modele == null:
		return
	# Le modèle est debout et roule vers +Z, autour de son axe X : ici cet axe est Y, et l'avant est
	# -Z.
	modele.basis = Basis(Vector3(0.0, 1.0, 0.0), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.0, -1.0))
	StyleToon.contourer(modele)
