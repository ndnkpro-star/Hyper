# corps_elastique.gd
# Le corps ÉLASTIQUE du héros (étape 486, demande du 23/12/2026) :
# - quand il FONCE (roulade, Traversée, Ruée d'orage, bond du Taijutsu...), il s'étire dans le sens
#   où il regarde, d'autant plus qu'il va vite ; à l'arrivée, il s'écrase un peu et rebondit ;
# - rebondir() : le même rebond, à la demande (une carte choisie arrive sur lui, il monte de
#   niveau).
# On ne regarde pas ce qui le fait bouger, seulement sa VITESSE réelle : tout ce qui le fait foncer
# l'étire, même un futur sort. Une téléportation (très loin en un seul pas) ne compte pas.
# Seule la taille du modèle 3D change : ni sa collision, ni sa vitesse.
# Gardé par le Joueur, appelé à chaque pas par Joueur._animer_modele().
class_name CorpsElastique
extends RefCounted

## Il s'étire quand il va plus vite que sa marche × ce nombre...
const SEUIL: float = 1.35
## ... et tout à fait quand il dépasse ce seuil de cette vitesse (m/s).
const VITESSE_PLEINE: float = 7.0
## Plus vite que ça (m/s), c'est une téléportation.
const VITESSE_MAX: float = 60.0
## Étiré au plus : ce qu'il gagne en longueur, ce qu'il perd en largeur et en hauteur.
const ALLONGEMENT: float = 0.38
const AFFINEMENT: float = 0.14
## La rapidité (par seconde) avec laquelle sa forme rejoint celle qu'on veut.
const SOUPLESSE: float = 26.0
## Le rebond : sa durée (s), ce qu'il perd en hauteur et gagne en largeur au plus fort.
const DUREE_REBOND: float = 0.36
const ECRASEMENT: float = 0.2
const ELARGISSEMENT: float = 0.13

# Combien il est étiré (0 à 1), et le temps depuis le début du rebond (-1 = pas de rebond).
var etirement: float = 0.0
var temps_rebond: float = -1.0
var force_rebond: float = 1.0
var fonce: bool = false
var ancien_lieu: Vector3 = Vector3.INF


# Il s'écrase, puis rebondit (force : 1 = normal).
func rebondir(force: float = 1.0) -> void:
	temps_rebond = 0.0
	force_rebond = force


# « vitesse_marche » : sa vitesse de marche du moment (m/s), bonus compris.
func suivre(joueur: Joueur, delta: float, vitesse_marche: float) -> void:
	var voulu := _etirement_voulu(joueur, delta, vitesse_marche)
	etirement = lerpf(etirement, voulu, 1.0 - exp(-SOUPLESSE * delta))
	if voulu > 0.5:
		fonce = true
	elif fonce and voulu <= 0.0:
		# Fin de la course : il s'écrase un peu en s'arrêtant.
		fonce = false
		rebondir()
	var forme := Vector3(
		1.0 - AFFINEMENT * etirement, 1.0 - AFFINEMENT * etirement, 1.0 + ALLONGEMENT * etirement
	)
	if temps_rebond >= 0.0:
		temps_rebond += delta
		var part := _rebond() * force_rebond
		forme *= Vector3(1.0 + ELARGISSEMENT * part, 1.0 - ECRASEMENT * part,
			1.0 + ELARGISSEMENT * part)
		if temps_rebond >= DUREE_REBOND:
			temps_rebond = -1.0
	joueur.modele_anime.scale = joueur.modele_anime.echelle_normale * forme


# 0 = il marche (ou il est projeté, tombé...) ; 1 = il fonce.
func _etirement_voulu(joueur: Joueur, delta: float, vitesse_marche: float) -> float:
	var lieu := joueur.global_position
	var pas := lieu - ancien_lieu
	var premier := not ancien_lieu.is_finite()
	ancien_lieu = lieu
	if premier or delta <= 0.0 or joueur.est_mort or joueur.projection != null:
		return 0.0
	pas.y = 0.0
	var vitesse := pas.length() / delta
	if vitesse > VITESSE_MAX:
		return 0.0
	return clampf((vitesse - vitesse_marche * SEUIL) / VITESSE_PLEINE, 0.0, 1.0)


# 1 au début (écrasé), puis il dépasse sa taille et se calme.
func _rebond() -> float:
	var r := minf(temps_rebond / DUREE_REBOND, 1.0)
	return (1.0 - r) * (1.0 - r) * cos(r * PI * 2.5)
