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
## Les petits éclairs autour du poing, puis autour de l'ennemi touché.
@export var nombre_eclairs: int = 4
@export var taille_eclairs: float = 0.85
@export var taille_impact: float = 0.8
## Les gros éclairs qui montent avec l'ennemi touché : combien, et jusqu'à quelle hauteur (m).
@export var gros_eclairs: int = 2
@export var hauteur_gros_eclairs: float = 2.9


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
	var en_l_air := TechniqueEnLAir.soulever(ennemi, statut, duree_en_plus)
	var lieu := ennemi.global_position + Vector3.UP * (1.7 if en_l_air else 0.9)
	_crepiter(lieu)
	_jaillir(ennemi.global_position)
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, lieu_des_effets(),
		ennemi.global_position, taille_impact, couleur())
	Ressenti.secouer(0.18)


# Les gros éclairs : du sol jusqu'au-dessus de l'ennemi, de chaque côté du poing.
func _jaillir(pied: Vector3) -> void:
	var cote := _au_sol(joueur.global_transform.basis.x).normalized()
	for i in gros_eclairs:
		var ecart := cote * (0.55 if i % 2 == 0 else -0.55)
		TraitLumineux.eclair(lieu_des_effets(), pied + ecart + Vector3.UP * 0.2,
			pied - ecart * 0.7 + Vector3.UP * hauteur_gros_eclairs, couleur())


# Quelques petits éclairs, dans tous les sens, autour de ce point.
func _crepiter(centre: Vector3) -> void:
	for i in nombre_eclairs:
		var angle := TAU * (i + randf() * 0.7) / nombre_eclairs
		var sens := Vector3(cos(angle), randf_range(-0.5, 0.9), sin(angle)).normalized()
		TraitLumineux.petit_eclair(lieu_des_effets(), centre + sens * 0.12,
			centre + sens * taille_eclairs, couleur())
