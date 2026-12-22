# lanceur_couteaux.gd
# Le LANCEUR DE COUTEAUX du Cirque des cauchemars (étape 466), les yeux bandés.
# - Il garde ses distances (comme l'archer), puis dessine au sol la SILHOUETTE du héros, là où il
#   se trouve : elle se remplit de rouge, et les couteaux tombent dedans.
# - Il en dessine plusieurs de suite, chacune à la nouvelle place du héros : il faut continuer à
#   bouger, et sortir du contour à chaque fois.
class_name LanceurCouteaux
extends Archer

## Le nombre de silhouettes d'affilée, et le temps (s) entre deux.
@export var nombre_silhouettes: int = 3
@export var intervalle_silhouettes: float = 0.6
## Le temps (s) pour sortir du contour.
@export var delai_couteaux: float = 0.95

var silhouettes_dessinees: int = 0


func _debut_attaque_active() -> void:
	temps_avant_tir = recharge_tir
	silhouettes_dessinees = 0


# Pendant tout son numéro (la phase active) : une silhouette, puis une autre...
func _toucher_les_cibles() -> void:
	if cible == null or silhouettes_dessinees >= nombre_silhouettes:
		return
	_tourner_vers_cible(get_physics_process_delta_time())
	if temps_dans_etat < silhouettes_dessinees * intervalle_silhouettes:
		return
	silhouettes_dessinees += 1
	var dessin := SilhouetteCouteaux.new()
	dessin.attaque = attaque_en_cours
	dessin.source = self
	dessin.delai = delai_couteaux
	var vers := cible.global_position - global_position
	dessin.orientation = atan2(-vers.x, -vers.z)
	var place := cible.global_position
	place.y = global_position.y
	get_parent().add_child(dessin)
	dessin.global_position = place
