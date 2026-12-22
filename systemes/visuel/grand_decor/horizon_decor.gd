# horizon_decor.gd
# Construit l'horizon d'une salle (étape 447, idée 3) d'après les réglages d'un GrandDecor : une
# étendue tout en bas (la « mer »), la falaise qui porte la salle, et trois plans de silhouettes
# derrière les murs, de plus en plus pâles. Comme elles sont vraiment loin, elles glissent moins
# vite que la salle quand la caméra suit le héros : c'est ce qui donne la profondeur.
# Trois dessins par image en tout : la mer, la falaise, les silhouettes.
class_name HorizonDecor
extends RefCounted

## Jusqu'où (m) s'étend la mer autour de la salle.
const MARGE_MER: float = 90.0
## Les trois plans de silhouettes : à quelle distance du mur du fond (m), et tous les combien.
const DISTANCES: Array[float] = [6.0, 14.0, 26.0]
const ECARTS: Array[float] = [5.5, 6.5, 8.0]
## Jusqu'où (m) ils dépassent la salle à gauche et à droite.
const DEPASSEMENTS: Array[float] = [12.0, 20.0, 34.0]
## La part de la couleur du lointain dans chaque plan.
const PALEUR: Array[float] = [0.0, 0.32, 0.6]
const FENETRE := Color(1.0, 0.72, 0.32)

var fiche: GrandDecor
var chantier: ConstructeurDecor
var hasard := RandomNumberGenerator.new()
var formes := FormesDecor.new()
var bas: float = 0.0


func _init(reglages: GrandDecor, constructeur: ConstructeurDecor) -> void:
	fiche = reglages
	chantier = constructeur
	hasard.seed = constructeur.hasard.seed + 2
	bas = constructeur.centre.y - reglages.profondeur


func construire(parent: Node3D) -> void:
	_etendre_la_mer(parent)
	for sol in chantier.sols:
		_tailler_la_falaise(sol.grow(1.0))
	for plan in 3:
		_dresser_un_plan(plan)
	_dresser_les_cotes()
	var forme := formes.fermer(FormesDecor.materiau_aplat())
	if forme != null:
		FormesDecor.montrer(parent, forme).name = "Silhouettes"


func _etendre_la_mer(parent: Node3D) -> void:
	var boite := chantier._boite_des_sols().grow(MARGE_MER)
	var plan := PlaneMesh.new()
	plan.size = boite.size
	plan.material = GrandDecor.matiere(GrandDecor.SHADER_MER, {
		"couleur_sombre": fiche.mer_sombre, "couleur_claire": fiche.mer_claire,
		"couleur_fissures": fiche.mer_fissures, "couleur_loin": fiche.mer_loin,
		"echelle": fiche.echelle_mer, "vitesse": fiche.vitesse_mer,
		"fissures": fiche.fissures, "force_fissures": fiche.force_fissures,
		"seuil_fissures": fiche.seuil_fissures,
		"milieu": boite.get_center(),
	})
	var mer := FormesDecor.montrer(parent, plan)
	mer.name = "Mer"
	mer.position = Vector3(boite.get_center().x, bas, boite.get_center().y)


# La roche sous la salle, qu'on voit au bas de l'écran : des pans irréguliers qui s'enfoncent.
# (Pas du côté nord : on ne le voit jamais.)
func _tailler_la_falaise(sol: Rect2) -> void:
	var no := Vector3(sol.position.x, 0.0, sol.position.y)
	var ne := Vector3(sol.end.x, 0.0, sol.position.y)
	var se := Vector3(sol.end.x, 0.0, sol.end.y)
	var so := Vector3(sol.position.x, 0.0, sol.end.y)
	_un_cote_de_falaise(ne, se, Vector3.RIGHT)
	_un_cote_de_falaise(se, so, Vector3.BACK)
	_un_cote_de_falaise(so, no, Vector3.LEFT)


func _un_cote_de_falaise(debut: Vector3, fin: Vector3, dehors: Vector3) -> void:
	var nombre := maxi(2, roundi(debut.distance_to(fin) / 2.6))
	var haut := chantier.centre.y - 0.12
	var hauts: Array[Vector3] = []
	var milieux: Array[Vector3] = []
	var pieds: Array[Vector3] = []
	for i in nombre + 1:
		var point := debut.lerp(fin, float(i) / nombre)
		hauts.append(Vector3(point.x, haut, point.z))
		var avance := point + dehors * hasard.randf_range(-0.2, 0.7)
		milieux.append(Vector3(avance.x, lerpf(haut, bas, hasard.randf_range(0.25, 0.45)),
				avance.z))
		var pied := point + dehors * hasard.randf_range(0.3, 1.6)
		pieds.append(Vector3(pied.x, bas - 0.5, pied.z))
	for i in nombre:
		var teinte := fiche.falaise_haut.darkened(hasard.randf_range(0.0, 0.22))
		var moyen := teinte.lerp(fiche.falaise_bas, 0.4)
		formes.carre_degrade(hauts[i], hauts[i + 1], milieux[i + 1], milieux[i], dehors, teinte,
				moyen)
		formes.carre_degrade(
			milieux[i], milieux[i + 1], pieds[i + 1], pieds[i], dehors, moyen, fiche.falaise_bas
		)


# Un plan de silhouettes derrière le mur du fond.
func _dresser_un_plan(plan: int) -> void:
	var boite := chantier._boite_des_sols()
	var x := boite.position.x - DEPASSEMENTS[plan]
	while x < boite.end.x + DEPASSEMENTS[plan]:
		var recul := DISTANCES[plan] + hasard.randf_range(-1.5, 2.5)
		var lieu := Vector2(x + hasard.randf_range(-1.5, 1.5), boite.position.y - recul)
		var sommet := chantier.centre.y + fiche.sommets[plan] + hasard.randf_range(-3.0, 0.6)
		if plan > 0 or not _est_reserve(lieu):
			_dresser(lieu, sommet, PALEUR[plan])
		x += ECARTS[plan] * hasard.randf_range(0.8, 1.25)


# Des silhouettes plus basses à gauche et à droite de la salle.
func _dresser_les_cotes() -> void:
	var boite := chantier._boite_des_sols()
	var z := boite.position.y
	while z < boite.end.y + 4.0:
		for cote: float in [-1.0, 1.0]:
			var bord := boite.position.x if cote < 0.0 else boite.end.x
			var lieu := Vector2(bord + cote * hasard.randf_range(6.5, 11.0), z)
			var sommet := chantier.centre.y + fiche.sommets.x - hasard.randf_range(1.5, 4.0)
			if not _est_reserve(lieu):
				_dresser(lieu, sommet, 0.12)
		z += hasard.randf_range(6.0, 9.0)


func _est_reserve(lieu: Vector2) -> bool:
	for pris in chantier.dehors_pris:
		if pris.grow(1.5).has_point(lieu):
			return true
	return false


func _dresser(lieu: Vector2, sommet: float, paleur: float) -> void:
	if fiche.silhouette == 1:
		_une_tour(lieu, sommet, paleur)
	else:
		_une_montagne(lieu, sommet, paleur)


# Une montagne à 6 pans : le pied se fond dans la mer, le sommet a sa couleur.
func _une_montagne(lieu: Vector2, sommet: float, paleur: float) -> void:
	var clair := fiche.silhouette_claire.lerp(fiche.mer_loin, paleur)
	var ombre := fiche.silhouette_ombre.lerp(fiche.mer_loin, paleur)
	var neige := fiche.silhouette_sommet.lerp(fiche.mer_loin, paleur * 0.8)
	var pied := fiche.mer_claire.lerp(fiche.mer_loin, paleur)
	var hauteur := maxf(sommet - bas, 1.5)
	var rayon := hauteur * fiche.largeur_silhouettes * hasard.randf_range(0.8, 1.25)
	var etage := bas + hauteur * (1.0 - fiche.part_sommet)
	var milieu := Vector3(lieu.x, bas - 0.5, lieu.y)
	var penche := Vector3(hasard.randf_range(-0.5, 0.5), 0.0, hasard.randf_range(-0.4, 0.4))
	var pointe := Vector3(lieu.x, sommet, lieu.y) + penche
	var bas_points: Array[Vector3] = []
	var haut_points: Array[Vector3] = []
	var depart := hasard.randf_range(0.0, TAU)
	for k in 6:
		var sens := Vector3(cos(depart + TAU * k / 6.0), 0.0, sin(depart + TAU * k / 6.0))
		bas_points.append(milieu + sens * rayon * hasard.randf_range(0.85, 1.2))
		var r := rayon * fiche.part_sommet * hasard.randf_range(0.75, 1.2)
		var h := etage + hasard.randf_range(-0.12, 0.12) * hauteur
		haut_points.append(Vector3(lieu.x, h, lieu.y) + penche * 0.5 + sens * r)
	for k in 6:
		var s := (k + 1) % 6
		var dehors := (bas_points[k] + bas_points[s]) * 0.5 - milieu
		# Le jour vient de la gauche : ces pans-là sont clairs, les autres à l'ombre.
		var au_jour := dehors.normalized().dot(Vector3(-0.8, 0.0, 0.6)) > 0.15
		var teinte := clair if au_jour else ombre
		formes.carre_degrade(
			haut_points[k], haut_points[s], bas_points[s], bas_points[k], dehors, teinte, pied
		)
		var haut := neige if au_jour else neige.lerp(ombre, 0.45)
		formes.triangle(haut_points[k], haut_points[s], pointe, dehors, haut)


# Une tour carrée au toit pointu, avec une ou deux fenêtres allumées.
func _une_tour(lieu: Vector2, sommet: float, paleur: float) -> void:
	var clair := fiche.silhouette_claire.lerp(fiche.mer_loin, paleur)
	var ombre := fiche.silhouette_ombre.lerp(fiche.mer_loin, paleur)
	var toit := fiche.silhouette_sommet.lerp(fiche.mer_loin, paleur)
	var demi := hasard.randf_range(0.9, 1.9)
	var fleche := demi * hasard.randf_range(2.0, 3.2)
	var haut := sommet - fleche
	var place := Transform3D(
		Basis(Vector3.UP, hasard.randf_range(-0.6, 0.6)), Vector3(lieu.x, 0.0, lieu.y)
	)
	var coins: Array[Vector2] = [
		Vector2(-1.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, -1.0), Vector2(-1.0, -1.0)
	]
	# Trois faces (pas celle du nord), et les quatre pans du toit, qui déborde un peu.
	for k in 4:
		var p := coins[k] * demi
		var q := coins[(k + 1) % 4] * demi
		var dehors := place.basis * Vector3(p.x + q.x, 0.0, p.y + q.y)
		var teinte := clair if k == 0 or k == 3 else ombre
		if k != 2:
			formes.carre_degrade(
				place * Vector3(p.x, haut, p.y), place * Vector3(q.x, haut, q.y),
				place * Vector3(q.x, bas - 0.5, q.y), place * Vector3(p.x, bas - 0.5, p.y),
				dehors, teinte, fiche.mer_claire.lerp(fiche.mer_loin, paleur)
			)
		formes.triangle(
			place * Vector3(p.x * 1.25, haut, p.y * 1.25), place * Vector3(q.x * 1.25, haut,
					q.y * 1.25),
			place * Vector3(0.0, sommet, 0.0), dehors + Vector3.UP * demi,
			toit if k == 0 or k == 3 else toit.darkened(0.3)
		)
	var lumiere := FENETRE.lerp(fiche.mer_loin, paleur * 0.7)
	for i in hasard.randi_range(1, 2):
		var x := hasard.randf_range(-0.45, 0.45) * demi
		var y := haut - 0.7 - 1.5 * i
		formes.carre(
			place * Vector3(x - 0.16, y, demi + 0.03), place * Vector3(x + 0.16, y, demi + 0.03),
			place * Vector3(x + 0.16, y - 0.6, demi + 0.03), place * Vector3(x - 0.16, y - 0.6,
					demi + 0.03),
			place.basis.z, lumiere
		)


## Un piton (glace, roche) qui monte de la mer jusqu'à « haut » : il porte quelque chose
## (un navire pris dans la glace...).
func piton(centre: Vector3, rayon: float, couleur: Color) -> void:
	for k in 9:
		var a := TAU * k / 9.0
		var b := TAU * (k + 1) / 9.0
		var da := Vector3(cos(a), 0.0, sin(a) * 0.8)
		var db := Vector3(cos(b), 0.0, sin(b) * 0.8)
		var ra := rayon * (1.0 + 0.12 * sin(k * 2.6))
		var rb := rayon * (1.0 + 0.12 * sin(((k + 1) % 9) * 2.6))
		var pa := Vector3(centre.x, bas - 0.5, centre.z) + da * ra * 1.45
		var pb := Vector3(centre.x, bas - 0.5, centre.z) + db * rb * 1.45
		var teinte := fiche.falaise_haut.darkened(0.14 * (k % 2))
		formes.triangle(centre, centre + da * ra, centre + db * rb, Vector3.UP, couleur)
		formes.carre_degrade(
			centre + da * ra, centre + db * rb, pb, pa, da + db, teinte, fiche.falaise_bas
		)
