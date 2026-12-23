# pouvoirs_rouquine.gd
# Les POUVOIRS de la Rouquine selon son NIVEAU DE FÉE (étape 294, demande du 17/12/2026). La fée
# arrive au niveau 1 ; chaque fois que le joueur relance le sort pendant qu'elle est là, elle gagne
# un niveau (4 au plus). Les pouvoirs s'ajoutent :
# - niveau 2 : toutes les 2 s, des ÉCLAIRS tombent sur les ennemis proches du héros (4 au plus) ;
# - niveau 3 : toutes les 5 s, elle lance 10 GOUTTES d'eau qui filent vers les ennemis ;
# - niveau 4 : toutes les 8 s, MÉTAMORPHOSE : un ennemi proche (pas un boss) devient une grenouille
#   pendant 4 s (statut Métamorphosé : il n'attaque plus, dégâts reçus × 2).
# Les temps passent plus vite avec la vitesse de la fée (« pas » donné par Rouquine).
# « RefCounted » : un simple objet de données, gardé par la Rouquine.
class_name PouvoirsRouquine
extends RefCounted

const ATTAQUE_ECLAIR: Attaque = preload("res://donnees/attaques/eclair_sort.tres")
const COULEUR_ECLAIR: Color = Color(0.7, 0.85, 1.0)
const INTERVALLE_ECLAIRS: float = 2.0
## Rayon (m) autour du héros où tombent les éclairs, et leur nombre au plus.
const RAYON_ECLAIRS: float = 7.0
const ECLAIRS_MAX: int = 4
const SCENE_GOUTTE: PackedScene = preload("res://acteurs/projectiles/goutte_eau.tscn")
const ATTAQUE_GOUTTE: Attaque = preload("res://donnees/attaques/goutte_rouquine.tres")
const INTERVALLE_GOUTTES: float = 5.0
const NOMBRE_GOUTTES: int = 10
## Temps (s) pendant lequel les gouttes flottent autour d'elle avant de partir.
const DELAI_GOUTTES: float = 0.4
## Rayon (m) autour du héros où les gouttes cherchent des ennemis.
const PORTEE_GOUTTES: float = 12.0
const STATUT_METAMORPHOSE: Statut = preload("res://donnees/statuts/metamorphose.tres")
const INTERVALLE_METAMORPHOSE: float = 8.0
const RAYON_METAMORPHOSE: float = 9.0
const COULEUR_METAMORPHOSE: Color = Color(0.55, 1.0, 0.5)
## Sans cible, un pouvoir réessaie après ce temps (s).
const NOUVEL_ESSAI: float = 0.3

var avant_eclairs: float = 0.0
var avant_gouttes: float = 0.0
var avant_metamorphose: float = 0.0


# À chaque image (pas = temps écoulé × vitesse de la fée) : les pouvoirs de son niveau.
func mettre_a_jour(fee: Rouquine, pas: float) -> void:
	if fee.niveau_fee >= 2:
		avant_eclairs -= pas
		if avant_eclairs <= 0.0:
			avant_eclairs = INTERVALLE_ECLAIRS if _eclairs(fee) else NOUVEL_ESSAI
	if fee.niveau_fee >= 3:
		avant_gouttes -= pas
		if avant_gouttes <= 0.0:
			avant_gouttes = INTERVALLE_GOUTTES if _gouttes(fee) else NOUVEL_ESSAI
	if fee.niveau_fee >= 4:
		avant_metamorphose -= pas
		if avant_metamorphose <= 0.0:
			avant_metamorphose = INTERVALLE_METAMORPHOSE if _metamorphose(fee) else NOUVEL_ESSAI


# NIVEAU 2 : un éclair du ciel sur chacun des ennemis les plus proches du héros.
func _eclairs(fee: Rouquine) -> bool:
	var proches := _du_plus_proche(fee.ennemis_autour(fee.joueur.global_position, RAYON_ECLAIRS),
		fee.joueur.global_position)
	if proches.is_empty():
		return false
	var lieu := fee.lieu_des_effets()
	for i in mini(proches.size(), ECLAIRS_MAX):
		var ennemi := proches[i]
		var depart := Eclair.depuis_le_ciel(ennemi)
		TraitLumineux.eclair(lieu, depart, ennemi.global_position + Vector3.UP, COULEUR_ECLAIR)
		DisqueExplosion.afficher(lieu, ennemi.global_position, Eclair.RAYON_IMPACT, COULEUR_ECLAIR)
		fee.frapper_ennemi(ennemi, ATTAQUE_ECLAIR, depart, ATTAQUE_ECLAIR.degats * fee.renfort)
		ObjetOrbeEclairs.noter_eclair(fee.joueur, ennemi)
	return true


# NIVEAU 3 : 10 gouttes d'eau en cercle autour d'elle, qui filent ensuite vers les ennemis
# (le 1er vers le plus proche, le 2e vers le suivant...).
func _gouttes(fee: Rouquine) -> bool:
	var cibles := _du_plus_proche(fee.ennemis_autour(fee.joueur.global_position, PORTEE_GOUTTES),
		fee.global_position)
	if cibles.is_empty():
		return false
	var lieu := fee.lieu_des_effets()
	for i in NOMBRE_GOUTTES:
		var goutte := SCENE_GOUTTE.instantiate() as ProjectileChercheur
		goutte.attaque = ATTAQUE_GOUTTE
		goutte.source = fee.joueur
		goutte.groupe_cibles = &"ennemis"
		goutte.par_sort = true
		goutte.multiplicateur_degats = fee.multiplicateur * fee.renfort
		goutte.delai = DELAI_GOUTTES
		goutte.cible = cibles[i % cibles.size()]
		lieu.add_child(goutte)
		var angle := TAU * i / float(NOMBRE_GOUTTES)
		var ecart := Vector3(cos(angle) * 0.7, 0.1, sin(angle) * 0.7)
		goutte.global_position = fee.global_position + ecart
		goutte.reset_physics_interpolation()
	return true


# NIVEAU 4 : l'ennemi le plus solide (le plus de PV) qui peut l'être devient une grenouille.
func _metamorphose(fee: Rouquine) -> bool:
	var choisi: Ennemi = null
	var plus_de_vie := -1.0
	for ennemi in fee.ennemis_autour(fee.joueur.global_position, RAYON_METAMORPHOSE):
		if not Metamorphose.peut_transformer(ennemi):
			continue
		var vie := ennemi.points_de_vie.actuels if ennemi.points_de_vie != null else 0.0
		if vie > plus_de_vie:
			plus_de_vie = vie
			choisi = ennemi
	if choisi == null:
		return false
	choisi.statuts.appliquer(STATUT_METAMORPHOSE, fee.joueur)
	TraitLumineux.tracer(fee.lieu_des_effets(), fee.global_position,
		choisi.global_position + Vector3.UP * 0.8, COULEUR_METAMORPHOSE)
	ChiffreDegats.afficher_texte(choisi, "Pouf !", COULEUR_METAMORPHOSE)
	return true


# Les ennemis, du plus proche au plus loin de « point ».
func _du_plus_proche(ennemis: Array[Ennemi], point: Vector3) -> Array[Ennemi]:
	var tries := ennemis.duplicate()
	tries.sort_custom(func(a: Ennemi, b: Ennemi) -> bool:
		return a.global_position.distance_squared_to(point) \
			< b.global_position.distance_squared_to(point))
	return tries
