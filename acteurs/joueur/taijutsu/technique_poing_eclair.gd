# technique_poing_eclair.gd
# Poing éclair (étape 554, Taijutsu, demande du 25/12/2026 : le poing électrique d'un jeu de combat
# célèbre) : le héros plonge d'un pas en avant et remonte le poing droit, crépitant d'électricité.
# L'ennemi touché est lancé EN L'AIR (statut « En l'air », voir TechniqueEnLAir.soulever).
# L'électricité est un dessin : ce coup ne pose pas de Foudre (sauf avec les cartes de l'élément).
class_name TechniquePoingEclair
extends TechniqueEpee

## Le statut posé (donnees/statuts/en_l_air.tres), et ses secondes en plus.
@export var statut: Statut
@export var duree_en_plus: float = 0.2
## Les petits éclairs autour du poing.
@export var nombre_eclairs: int = 4
@export var taille_eclairs: float = 0.85
## La couleur franche des éclairs (la trace du poing garde celle du coup).
@export var couleur_eclairs: Color = Color(0.16, 0.42, 1.0)
## Les éclairs qui montent avec l'ennemi touché : combien, et jusqu'à quelle hauteur (m).
@export var eclairs_montants: int = 3
@export var hauteur_montants: float = 2.9
## Autour de tant d'ennemis au plus (chaque éclair a plusieurs morceaux à dessiner).
@export var ennemis_electrises: int = 3

var electrises: int = 0


func commencer() -> void:
	animer_le_coup_sans_l_atelier("Taijutsu_Uppercut", Attaque.Geste.COUP_DE_POING)


# Il frappe : la trace monte avec le poing, et l'air crépite.
func frapper() -> void:
	super()
	var devant := _au_sol(joueur.direction_regard()).normalized()
	_crepiter(joueur.global_position + devant * 0.75 + Vector3.UP * 0.9)


func quand_coup_porte(ennemi: Ennemi, coup: Coup) -> void:
	if coup.partie != partie:
		return
	TechniqueEnLAir.soulever(ennemi, statut, duree_en_plus)
	if electrises < ennemis_electrises:
		electrises += 1
		_jaillir(ennemi.global_position)
	Ressenti.secouer(0.18)


# Du sol jusqu'au-dessus de l'ennemi, tout autour de lui.
func _jaillir(pied: Vector3) -> void:
	for i in eclairs_montants:
		var ecart := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / eclairs_montants) * 0.6
		TraitLumineux.arc_electrique(lieu_des_effets(), pied + ecart + Vector3.UP * 0.15,
			pied + ecart.rotated(Vector3.UP, 1.4) + Vector3.UP * hauteur_montants, couleur_eclairs)


# Quelques petits éclairs, dans tous les sens, autour de ce point.
func _crepiter(centre: Vector3) -> void:
	for i in nombre_eclairs:
		var angle := TAU * (i + randf() * 0.7) / nombre_eclairs
		var sens := Vector3(cos(angle), randf_range(-0.5, 0.9), sin(angle)).normalized()
		TraitLumineux.arc_electrique(lieu_des_effets(), centre + sens * 0.12,
			centre + sens * taille_eclairs, couleur_eclairs)
