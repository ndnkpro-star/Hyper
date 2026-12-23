# grand_decor_cirque.gd
# Le grand décor du Cirque des cauchemars (étape 464) : une fête foraine perdue dans la brume
# violette. Derrière le mur du fond, un grand repère (un chapiteau, une grande roue, des montagnes
# russes ou un clown géant qui regarde jouer) ; sur le mur, des guirlandes d'ampoules, des fanions
# et des masques ; au sol, la piste peinte où l'on se bat.
class_name GrandDecorCirque
extends GrandDecor

## Le grand repère : à quelle distance du mur du fond (m), et le rayon du rocher qui le porte.
const RECUL_REPERE: float = 6.6
const RAYON_PITON: float = 5.4
## La piste : sa hauteur au-dessus des dalles (m), le nombre de ses planches, ses rayons (m).
const HAUTEUR_PISTE: float = 0.012
const PLANCHES: int = 40
const RAYON_PISTE_MIN: float = 2.6
const RAYON_PISTE_MAX: float = 6.2

static var _piste: ArrayMesh = null

## Ce qui pend en haut des murs du fond, l'un après l'autre, et le masque accroché dessous.
@export var guirlandes: PackedStringArray = ["guirlande_ampoules", "guirlande_fanions"]
@export var masque: String = "masque_clown"
@export var masques: int = 1


func preparer(chantier: ConstructeurDecor) -> void:
	var restants := masques
	var rang := chantier.hasard.randi_range(0, 1)
	for bande in chantier._murs_du_nord():
		for place in _places_sur_le_mur(chantier, bande, 4.0, 2.6):
			var guirlande := guirlandes[rang % guirlandes.size()]
			chantier.poser(guirlande, _a_la_hauteur_du_mur(chantier, guirlande, place), true, false)
			if restants > 0 and rang % 2 == 1:
				restants -= 1
				chantier.poser(masque, _a_la_hauteur_du_mur(chantier, masque, place), true, false)
				chantier.murs_pris.append(Vector3(place.origin.x, place.origin.z, 1.4))
			rang += 1
	_poser_les_reperes(chantier, RECUL_REPERE, RAYON_PITON)


func _completer_l_horizon(horizon: HorizonDecor) -> void:
	_porter_les_reperes(horizon, RAYON_PITON, falaise_haut.lightened(0.05))


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var sols := RegleMonde.sols_de(chantier.salle)
	if sols.is_empty():
		return
	var grand := sols[0]
	for sol in sols:
		if sol.get_area() > grand.get_area():
			grand = sol
	var rayon := clampf(minf(grand.size.x, grand.size.y) * 0.42, RAYON_PISTE_MIN, RAYON_PISTE_MAX)
	var piste := FormesDecor.montrer(boite, _la_piste())
	piste.name = "Piste"
	piste.position = Vector3(grand.get_center().x, chantier.centre.y + HAUTEUR_PISTE,
		grand.get_center().y)
	piste.scale = Vector3(rayon, 1.0, rayon)


# La piste, dessinée à plat pour un rayon de 1 m : un anneau de planches rouges et crème, un filet
# doré, et une grande étoile pâle au milieu. Fabriquée une seule fois.
static func _la_piste() -> ArrayMesh:
	if _piste != null:
		return _piste
	var f := FormesDecor.new()
	for k in PLANCHES:
		var couleur := DessinsCirque.ROUGE if k % 2 == 0 else DessinsCirque.CREME
		_arc(f, k, 0.9, 1.0, couleur.darkened(0.12))
		_arc(f, k, 0.86, 0.885, DessinsCirque.OR.darkened(0.2))
	var pointes := DessinsCirque.etoile(0.6, 5, 0.42)
	for k in pointes.size():
		var ici := pointes[k]
		var suite := pointes[(k + 1) % pointes.size()]
		f.triangle(Vector3.ZERO, Vector3(ici.x, 0.0, -ici.y), Vector3(suite.x, 0.0, -suite.y),
			Vector3.UP, DessinsCirque.VIOLET.lightened(0.08 if k % 2 == 0 else 0.0))
	_piste = f.fermer(FormesDecor.materiau_toon(false))
	return _piste


# Un morceau d'anneau, entre deux rayons.
static func _arc(f: FormesDecor, rang: int, dedans: float, dehors: float, couleur: Color) -> void:
	var debut := Vector2.from_angle(TAU * rang / PLANCHES)
	var fin := Vector2.from_angle(TAU * (rang + 1) / PLANCHES)
	f.carre(
		Vector3(debut.x, 0.0, debut.y) * dedans, Vector3(debut.x, 0.0, debut.y) * dehors,
		Vector3(fin.x, 0.0, fin.y) * dehors, Vector3(fin.x, 0.0, fin.y) * dedans,
		Vector3.UP, couleur
	)
