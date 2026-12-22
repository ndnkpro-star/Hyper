# selon_qualite.gd
# Une boîte qui range une partie du décor (étape 445) : tout ce qu'elle contient se voit seulement
# si la qualité de l'image (menu Pause > Options, Options.qualite) est au moins « minimum ».
# Un objet caché n'est pas dessiné : il ne coûte rien. Le changement se voit tout de suite, sans
# changer de salle.
# En qualité Économe, les formes de « avec_ombre » ne font plus d'ombre portée (les ombres de
# contact, peintes au sol, suffisent) : le soleil n'a presque plus que les personnages à dessiner.
class_name SelonQualite
extends Node3D

## La qualité à partir de laquelle ce décor se voit (0 = toujours, 1 = Normale, 2 = Belle).
var minimum: int = 0
## Les formes dont l'ombre portée s'éteint en qualité Économe.
var avec_ombre: Array[GeometryInstance3D] = []
## Les formes qui ont deux matériaux (étape 451, la neige) : [forme, le simple (Économe), le beau].
var deux_matieres: Array = []


## Une boîte neuve, avec ce nom et cette qualité minimale.
static func creer(nom: String, qualite_minimum: int) -> SelonQualite:
	var boite := SelonQualite.new()
	boite.name = nom
	boite.minimum = qualite_minimum
	return boite


func _ready() -> void:
	Options.qualite_changee.connect(_suivre_la_qualite)
	_suivre_la_qualite()


func _suivre_la_qualite() -> void:
	visible = Options.qualite >= minimum
	var ombre := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if Options.qualite == Options.Qualite.ECONOME:
		ombre = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for forme in avec_ombre:
		if is_instance_valid(forme):
			forme.cast_shadow = ombre
	for trio: Array in deux_matieres:
		var dessin := trio[0] as GeometryInstance3D
		if is_instance_valid(dessin):
			var simple := Options.qualite == Options.Qualite.ECONOME
			dessin.material_override = (trio[1] if simple else trio[2]) as Material
