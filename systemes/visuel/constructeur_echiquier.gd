# constructeur_echiquier.gd
# Le décor d'une salle de l'Échiquier (étape 509). Comme les Ruines (ConstructeurPleinAir : des murs
# de hauteurs inégales, des arbres dehors), mais le sol est un échiquier géant en ruine
# (SolEchiquier) : des chemins de terre partent du point d'arrivée vers les portes, et des trous
# d'obus sont creusés aux places libres. Dehors, une terre grise.
class_name ConstructeurEchiquier
extends ConstructeurPleinAir

## La terre grise du dehors (de la plus sombre à la plus claire), et la taille de son image.
const TEINTES_TERRE: Array[Color] = [
	Color(0.4, 0.4, 0.42), Color(0.44, 0.44, 0.45), Color(0.49, 0.49, 0.49)
]
const TAILLE_TERRE: int = 64
## Elle est un peu plus bas que la terre de la salle (m).
const NIVEAU_TERRE: float = -0.06
const HAUTEUR_OMBRES: float = 0.026
## Un trou d'obus pour tant de m² de sol (au moins un), et leur rayon (m).
const AIRE_PAR_CRATERE: float = 190.0
const RAYONS_CRATERES := Vector2(0.8, 1.2)
## Un chemin : un point tous les 1,2 m, et de combien il serpente (m).
const PAS_DU_CHEMIN: float = 1.2
const ECART_DU_CHEMIN: float = 0.75
## Il passe à côté du milieu de la salle, à cette distance (m).
const DETOUR: float = 3.4

static var _terre_grise: StandardMaterial3D = null


# Le damier est fait plus tard (_tracer_les_chemins), quand on sait où sont les obstacles.
func _habiller_sol() -> bool:
	ombres.hauteur = HAUTEUR_OMBRES
	return super()


func _choisir_les_coins_pavees() -> void:
	pass


func _paver_les_coins(_morceau: Rect2, _dessus: float) -> void:
	pass


func _etendre_l_herbe() -> void:
	if _terre_grise == null:
		_terre_grise = _peindre_la_terre()
	var boite := _boite_des_sols().grow(MARGE_HERBE)
	var plan := PlaneMesh.new()
	plan.size = boite.size
	var terre := FormesDecor.montrer(salle, plan)
	terre.name = "TerreGrise"
	terre.position = Vector3(boite.get_center().x, centre.y + NIVEAU_TERRE, boite.get_center().y)
	terre.material_override = _terre_grise


# De grandes taches de gris, douces, sans fleurs ni brins d'herbe.
static func _peindre_la_terre() -> StandardMaterial3D:
	var image := Image.create_empty(TAILLE_TERRE, TAILLE_TERRE, false, Image.FORMAT_RGB8)
	for y in TAILLE_TERRE:
		for x in TAILLE_TERRE:
			var vague := sin(TAU * (x + y) / TAILLE_TERRE) + sin(TAU * (2.0 * x - y) / TAILLE_TERRE)
			vague += 0.8 * sin(TAU * (x + 3.0 * y) / TAILLE_TERRE)
			var rang := clampi(roundi(vague * 0.62 + 1.0), 0, TEINTES_TERRE.size() - 1)
			image.set_pixel(x, y, TEINTES_TERRE[rang])
	image.generate_mipmaps()
	var materiau := StandardMaterial3D.new()
	materiau.albedo_texture = ImageTexture.create_from_image(image)
	materiau.uv1_triplanar = true
	materiau.uv1_scale = Vector3.ONE * 0.055
	StyleToon.rendre_toon(materiau)
	return materiau


# Les chemins, puis les trous d'obus aux places libres, puis tout le damier d'un coup.
func _tracer_les_chemins() -> void:
	var damier := SolEchiquier.new(sols, centre, hasard)
	damier.chemins = _choisir_les_chemins()
	damier.crateres = _choisir_les_crateres(damier)
	var forme := damier.construire().fermer(FormesDecor.materiau_toon(false))
	FormesDecor.montrer(salle, forme).name = "Damier"
	dalles_posees = damier.dalles_posees


# Du point d'arrivée jusqu'à une porte, en passant à côté du milieu de la salle ; de là, un autre
# chemin va vers une deuxième porte.
func _choisir_les_chemins() -> Array[PackedVector2Array]:
	var liste: Array[PackedVector2Array] = []
	var cote := -1.0 if hasard.randf() < 0.5 else 1.0
	var carrefour := Vector2(centre.x + cote * DETOUR, centre.z + hasard.randf_range(-1.5, 1.5))
	var debut := carrefour + Vector2(0.0, 6.0)
	if depart != null:
		var point := _place_dans_salle(depart).origin
		debut = Vector2(point.x, point.z)
	liste.append(_serpenter(debut, carrefour))
	var destinations := portes.duplicate()
	var restantes := mini(2, destinations.size())
	while restantes > 0:
		var rang := hasard.randi_range(0, destinations.size() - 1)
		var porte: Vector3 = destinations.pop_at(rang)
		liste.append(_serpenter(carrefour, Vector2(porte.x, porte.z)))
		restantes -= 1
	var gardes: Array[PackedVector2Array] = []
	for chemin in liste:
		if chemin.size() > 1:
			gardes.append(chemin)
	return gardes


# Un chemin qui serpente de « debut » à « fin » ; il s'arrête s'il sort du sol de la salle.
func _serpenter(debut: Vector2, fin: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	var nombre := maxi(2, ceili(debut.distance_to(fin) / PAS_DU_CHEMIN))
	var travers := (fin - debut).orthogonal().normalized()
	var phase := hasard.randf_range(0.0, TAU)
	for i in nombre + 1:
		var part := float(i) / nombre
		# Droit aux deux bouts, il ondule au milieu.
		var ecart := sin(phase + part * TAU * 0.9) * ECART_DU_CHEMIN * sin(PI * part)
		var point := debut.lerp(fin, part) + travers * ecart
		if not _sur_le_sol(Vector3(point.x, 0.0, point.y)):
			break
		points.append(point)
	return points


func _choisir_les_crateres(damier: SolEchiquier) -> Array[Vector3]:
	var liste: Array[Vector3] = []
	var aire := 0.0
	for morceau in sols:
		aire += morceau.get_area()
	for _i in maxi(1, roundi(aire / AIRE_PAR_CRATERE)):
		var rayon := hasard.randf_range(RAYONS_CRATERES.x, RAYONS_CRATERES.y)
		for _essai in ESSAIS * 2:
			var morceau := sols[hasard.randi_range(0, sols.size() - 1)].grow(-rayon * 1.7)
			if not morceau.has_area():
				continue
			var lieu := Vector2(hasard.randf_range(morceau.position.x, morceau.end.x),
				hasard.randf_range(morceau.position.y, morceau.end.y))
			var point := Vector3(lieu.x, centre.y, lieu.y)
			if damier.distance_aux_chemins(lieu) < rayon * 1.5 + SolEchiquier.DEMI_CHEMIN \
				or not _est_libre(point, rayon * 1.6):
				continue
			liste.append(Vector3(lieu.x, lieu.y, rayon))
			places_prises.append(Vector3(lieu.x, lieu.y, rayon * 1.5))
			break
	return liste
