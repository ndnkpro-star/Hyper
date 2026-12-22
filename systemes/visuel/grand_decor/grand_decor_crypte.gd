# grand_decor_crypte.gd
# Le grand décor de la Crypte (étapes 447 et 450) : une ville de tours dans une mer de brume, un
# grand repère qui en sort (étape 458 : une cathédrale, une colline de tombes, un clocher brisé ou
# une faucheuse géante), des vitraux qui dessinent leurs couleurs sur le sol, un grand arc brisé
# derrière chaque porte, des départs de voûte cassés et des gargouilles sur les murs.
class_name GrandDecorCrypte
extends GrandDecor

## Le grand repère : à quelle distance du mur du fond (m), et le rayon du rocher qui le porte.
const RECUL_REPERE: float = 6.8
const RAYON_PITON: float = 5.0

@export_group("Vitraux")
## Les vitraux (une pièce et une image du même nom), tirés chacun à leur tour.
@export var vitraux: PackedStringArray = ["vitrail_a", "vitrail_b", "vitrail_c"]
## Combien au plus par mur : au fond, et sur les côtés.
@export var vitraux_au_fond: int = 4
@export var vitraux_sur_un_cote: int = 1
## La force de leur lumière au sol, et sa longueur (m).
@export var force_lumiere: float = 0.6
@export var longueur_lumiere: float = 4.6

@export_group("Architecture gothique")
@export var arc: String = "arc_ogive"
@export var depart_de_voute: String = "depart_voute"
@export var gargouilles: PackedStringArray = ["gargouille_a", "gargouille_b"]


func preparer(chantier: ConstructeurDecor) -> void:
	var numero := chantier.hasard.randi_range(0, 2)
	var fenetres: Dictionary = {}
	for bande in chantier.murs_du_fond:
		var au_fond := bande.normale.z > 0.7
		var maximum := vitraux_au_fond if au_fond else vitraux_sur_un_cote
		var places := _places_sur_le_mur(chantier, bande, 3.1, 2.7)
		_choisir(places, maximum, chantier.hasard)
		for place in places:
			var nom := vitraux[numero % vitraux.size()]
			numero += 1
			chantier.poser(nom, place, true, false)
			if not fenetres.has(nom):
				fenetres[nom] = []
			(fenetres[nom] as Array).append(place)
			_reserver_devant(chantier, place, 1.0)
		if au_fond:
			_dresser_les_voutes(chantier, bande)
	_dresser_les_arcs(chantier)
	_poser_les_reperes(chantier, RECUL_REPERE, RAYON_PITON)
	chantier.set_meta(&"vitraux", fenetres)


func _completer_l_horizon(horizon: HorizonDecor) -> void:
	_porter_les_reperes(horizon, RAYON_PITON, falaise_haut.lightened(0.05))


# Garde au plus « maximum » places, en retirant au hasard.
func _choisir(places: Array[Transform3D], maximum: int, hasard: RandomNumberGenerator) -> void:
	while places.size() > maximum:
		places.remove_at(hasard.randi_range(0, places.size() - 1))


# Rien d'accroché à cet endroit du mur, et pas de tonneau devant.
func _reserver_devant(chantier: ConstructeurDecor, place: Transform3D, rayon: float) -> void:
	chantier.murs_pris.append(Vector3(place.origin.x, place.origin.z, rayon))
	var devant := place.origin + place.basis.z * 0.7
	chantier.places_prises.append(Vector3(devant.x, devant.z, 0.5))


# Entre les vitraux du mur du fond : des demi-colonnes d'où part une voûte cassée, et des
# gargouilles accroupies en haut du mur.
func _dresser_les_voutes(chantier: ConstructeurDecor, bande: ConstructeurDecor.BandeDecor) -> void:
	var rang := 0
	for place in _places_sur_le_mur(chantier, bande, 1.55, 2.4):
		if chantier._mur_est_pris(place.origin, 0.55):
			continue
		if rang % 2 == 0:
			chantier.poser(depart_de_voute, place, true, false)
			_reserver_devant(chantier, place, 0.6)
		else:
			var nom := gargouilles[int(rang / 2.0) % gargouilles.size()]
			# Près d'une porte, le grand arc prend la place : celle aux ailes repliées.
			if chantier._pres_d_une_porte(place.origin, 4.3):
				nom = gargouilles[0]
			var haut := place.translated(Vector3.UP * chantier.decor.hauteur_murs)
			haut.origin -= place.basis.z * bande.epaisseur * 0.4
			haut.basis = haut.basis.scaled(Vector3.ONE * 1.25)
			chantier.poser(nom, haut, true, false)
		rang += 1


# Un grand arc brisé dans le mur, derrière chaque porte.
func _dresser_les_arcs(chantier: ConstructeurDecor) -> void:
	for porte in chantier.portes:
		for bande in chantier._murs_du_nord():
			var ecart := porte.x - bande.bas.x
			var derriere := porte.z - bande.bas.z
			if absf(ecart) < bande.longueur / 2.0 and derriere > 0.0 and derriere < 4.0:
				var axes := Basis(bande.le_long, Vector3.UP, bande.normale)
				var lieu := Vector3(porte.x, chantier.centre.y,
						bande.bas.z + bande.epaisseur * 0.12)
				chantier.poser(arc, Transform3D(axes, lieu), true, false)
				chantier.murs_pris.append(Vector3(porte.x, lieu.z, 2.4))


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var fenetres := chantier.get_meta(&"vitraux", {}) as Dictionary
	for nom: String in fenetres:
		var lumiere := FormesDecor.new()
		for place: Transform3D in fenetres[nom]:
			_projeter(lumiere, place)
		var forme := lumiere.fermer(_matiere_de_lumiere(nom))
		if forme != null:
			FormesDecor.montrer(boite, forme).name = "Lumiere_" + nom


# La lumière d'un vitrail : son dessin couché sur le sol, un peu de travers et de plus en plus
# large, et un rayon pâle entre la fenêtre et le sol.
func _projeter(lumiere: FormesDecor, place: Transform3D) -> void:
	var fort := Color(force_lumiere, force_lumiere, force_lumiere)
	var pale := fort * 0.42
	var debut := 0.75
	var fin := debut + longueur_lumiere
	var biais := 0.9
	var teintes: Array[Color] = [pale, pale, fort, fort]
	lumiere.image(
		place * Vector3(-1.15 + biais, 0.03, fin), place * Vector3(1.15 + biais, 0.03, fin),
		place * Vector3(0.72, 0.03, debut), place * Vector3(-0.72, 0.03, debut),
		Rect2(0.0, 0.0, 1.0, 1.0), teintes
	)
	var rayon := fort * 0.16
	var eteint := Color(0.0, 0.0, 0.0)
	var degrade: Array[Color] = [rayon, rayon, eteint, eteint]
	lumiere.image(
		place * Vector3(-0.6, 2.5, 0.2), place * Vector3(0.6, 2.5, 0.2),
		place * Vector3(1.05 + biais, 0.1, fin * 0.9), place * Vector3(-1.05 + biais, 0.1,
				fin * 0.9),
		Rect2(0.0, 0.1, 1.0, 0.8), degrade
	)


# La lumière s'ajoute à ce qui est derrière : sur un sol sombre, elle colore ; elle ne cache rien.
static func _matiere_de_lumiere(nom: String) -> StandardMaterial3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	materiau.cull_mode = BaseMaterial3D.CULL_DISABLED
	materiau.albedo_texture = MatieresDecor.image(nom)
	materiau.vertex_color_use_as_albedo = true
	materiau.disable_fog = true
	materiau.render_priority = -16
	return materiau
