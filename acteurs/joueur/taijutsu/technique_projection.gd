# technique_projection.gd
# Paume du dragon et Retourné acrobatique (étape 419, Taijutsu) : le coup PROJETTE l'ennemi
# (réglage « Projection » de l'attaque, voir ProjectionEnnemi). S'il heurte un mur ou un autre
# ennemi pendant son vol, il est sonné et prend un coup en plus ; l'ennemi heurté aussi
# (ChocTaijutsu).
class_name TechniqueProjection
extends TechniqueCoup

## Dégâts du choc (en plus du coup), pour l'ennemi projeté comme pour celui qu'il heurte.
@export var degats_choc: float = 10.0
## Le statut posé par le choc (Sonné).
@export var statut_choc: Statut
## Le temps (s) pendant lequel le choc peut arriver (le vol dure moins d'une seconde).
@export var duree_choc: float = 1.0


func quand_coup_porte(ennemi: Ennemi, _coup: Coup) -> void:
	if ennemi.etat == Ennemi.Etat.MORT or not ProjectionEnnemi.peut_projeter(ennemi):
		return
	# L'ennemi projeté (aussi en coop : le serveur dira quand il heurte un mur).
	ennemi.armer_collision(degats_choc, duree_choc, joueur, statut_choc)
	# L'ennemi qu'il heurte (en solo : un miroir de la coop ne heurte rien lui-même).
	if not ennemi.miroir:
		ChocTaijutsu.surveiller(ennemi, joueur, degats_choc, duree_choc, statut_choc)
