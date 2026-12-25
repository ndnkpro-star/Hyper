# technique_poing_eclair.gd
# Poing éclair (étape 554, Taijutsu, demande du 25/12/2026 : le poing électrique d'un jeu de combat
# célèbre) : le héros plonge d'un pas en avant et remonte le poing droit, crépitant d'électricité.
# L'ennemi touché est lancé EN L'AIR (statut « En l'air », voir TechniqueEnLAir.soulever).
# Étape 558 : l'éclat autour du poing est un effet de l'atelier 3D (poing_eclair.glb), posé sur sa
# main quand elle arrive en haut, au milieu du coup.
# L'électricité est un dessin : ce coup ne pose pas de Foudre (sauf avec les cartes de l'élément).
class_name TechniquePoingEclair
extends TechniqueEpee

## Le statut posé (donnees/statuts/en_l_air.tres), et ses secondes en plus.
@export var statut: Statut
@export var duree_en_plus: float = 0.2
## L'éclat autour du poing (une scène EffetAtelier). Sans lui : de petits éclairs faits par le jeu.
@export var scene_eclat: PackedScene
@export var nombre_eclairs: int = 4
@export var taille_eclairs: float = 0.85
## La couleur franche des éclairs (la trace du poing garde celle du coup).
@export var couleur_eclairs: Color = Color(0.24, 0.55, 1.0)
## Les éclairs qui montent avec l'ennemi touché : combien, et jusqu'à quelle hauteur (m).
@export var eclairs_montants: int = 3
@export var hauteur_montants: float = 2.9
## Autour de tant d'ennemis au plus (chaque éclair a plusieurs morceaux à dessiner).
@export var ennemis_electrises: int = 3

var electrises: int = 0
# Il a frappé, mais l'éclat attend que le poing soit en haut.
var eclat_a_venir: bool = false


func commencer() -> void:
	animer_le_coup_sans_l_atelier("Taijutsu_Uppercut", Attaque.Geste.COUP_DE_POING)


# Il frappe : la trace monte avec le poing.
func frapper() -> void:
	super()
	eclat_a_venir = true


# Au milieu du coup, le poing est en haut : l'air crépite.
func _physics_process(_delta: float) -> void:
	if not eclat_a_venir or combat.technique != self:
		return
	if combat.etat == CombatJoueur.Etat.ACTIVE and combat._progression(attaque.duree_active) < 0.5:
		return
	eclat_a_venir = false
	_eclater()


func _eclater() -> void:
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var droite := devant.cross(Vector3.UP)
	var main := joueur.global_position + devant * 0.38 + droite * 0.06 + Vector3.UP * 1.5
	if joueur.modele_anime != null:
		main = joueur.modele_anime.place_de_la_main(main)
	main += devant * 0.12
	var effet := EffetAtelier.poser(scene_eclat, lieu_des_effets(), main)
	if effet != null and effet.modele != null:
		effet.rotation.y = atan2(devant.x, devant.z)
		return
	if effet != null:
		effet.queue_free()
	_crepiter(main)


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
