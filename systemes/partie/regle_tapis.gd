# regle_tapis.gd
# La règle de l'Horlogerie (étape 461) : dans chaque salle, une grande roue dentée et des tapis
# roulants, posés à plat dans le sol, transportent tout ce qui est dessus (voir SolMouvant). La
# foudre inverse leur sens. Leur place est tirée au hasard dans chaque salle, sans rien toucher.
class_name RegleTapis
extends RegleMonde

## Nombre d'essais pour trouver une place à chaque chose.
const ESSAIS: int = 90

## Combien de grandes roues et de tapis dans une salle (moins, s'il n'y a pas la place).
@export var nombre_roues: int = 1
@export var nombre_tapis: int = 3
## Vitesse (m/s) à laquelle tapis et bord des roues transportent.
@export var vitesse: float = 2.2
## Largeur des tapis (m), et leurs longueurs possibles : on essaie d'abord les plus longues.
@export var largeur_tapis: float = 2.6
@export var longueurs_tapis: PackedFloat32Array = PackedFloat32Array([12.0, 9.0, 6.5, 4.5])
## Rayon des grandes roues (m) : d'abord la plus grande, sinon la petite.
@export var rayons_roues: PackedFloat32Array = PackedFloat32Array([3.0, 2.2])


func installer(salle: Node3D, graine: int) -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = graine
	var sols := sols_de(salle)
	var prises := places_interdites(salle)
	if sols.is_empty():
		return
	for i in nombre_roues:
		_poser_une_roue(salle, hasard, sols, prises)
	for i in nombre_tapis:
		_poser_un_tapis(salle, hasard, sols, prises)


func _poser_une_roue(salle: Node3D, hasard: RandomNumberGenerator, sols: Array[Rect2],
		prises: Array[Rect2]) -> void:
	for rayon in rayons_roues:
		var cote := (rayon + GrandeRoue.BORD) * 2.0
		var zone := _trouver(hasard, Vector2(cote, cote), sols, prises)
		if zone.size.x <= 0.0:
			continue
		var roue := GrandeRoue.creer(rayon, vitesse)
		roue.name = "GrandeRoue"
		roue.sens_de_depart(1.0 if hasard.randf() < 0.5 else -1.0)
		_mettre(salle, roue, zone, prises)
		return


func _poser_un_tapis(salle: Node3D, hasard: RandomNumberGenerator, sols: Array[Rect2],
		prises: Array[Rect2]) -> void:
	# En long ou en travers ; l'autre sens si le premier ne tient pas.
	var en_travers := hasard.randf() < 0.5
	for longueur in longueurs_tapis:
		for essai in 2:
			var travers := en_travers if essai == 0 else not en_travers
			var taille := Vector2(longueur, largeur_tapis) if travers \
				else Vector2(largeur_tapis, longueur)
			var zone := _trouver(hasard, taille, sols, prises)
			if zone.size.x <= 0.0:
				continue
			var tapis := TapisRoulant.creer(largeur_tapis, longueur, vitesse)
			tapis.name = "TapisRoulant"
			tapis.rotation.y = PI / 2.0 if travers else 0.0
			tapis.sens_de_depart(1.0 if hasard.randf() < 0.5 else -1.0)
			_mettre(salle, tapis, zone, prises)
			return


func _mettre(salle: Node3D, sol: SolMouvant, zone: Rect2, prises: Array[Rect2]) -> void:
	var centre := zone.get_center()
	sol.position = Vector3(centre.x, 0.0, centre.y)
	salle.add_child(sol, true)
	# Un passage d'un mètre reste libre autour.
	prises.append(zone.grow(1.0))


# Une place libre de cette taille, tirée au hasard (taille nulle si on n'en trouve pas).
func _trouver(hasard: RandomNumberGenerator, taille: Vector2, sols: Array[Rect2],
		prises: Array[Rect2]) -> Rect2:
	for i in ESSAIS:
		var sol := sols[hasard.randi_range(0, sols.size() - 1)]
		if sol.size.x < taille.x or sol.size.y < taille.y:
			continue
		var coin := Vector2(
			hasard.randf_range(sol.position.x, sol.end.x - taille.x),
			hasard.randf_range(sol.position.y, sol.end.y - taille.y))
		var zone := Rect2(coin, taille)
		if est_libre(zone, sols, prises):
			return zone
	return Rect2()
