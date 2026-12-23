# grand_decor_glacier.gd
# Le grand décor du Glacier (étapes 447 et 451) : une aurore boréale au-dessus d'une banquise, deux
# grands repères derrière le mur du fond (étape 458 : un mammouth ou un drakkar pris dans la glace,
# un phare gelé, un village d'igloos, un palais de glace, un dragon mort), des guerriers gelés
# contre les murs, des congères, et des traces de pas dans la neige derrière le héros.
class_name GrandDecorGlacier
extends GrandDecor

const SHADER_AURORE: Shader = preload("res://systemes/visuel/grand_decor/aurore.gdshader")
## La distance (m) entre le mur du fond et les grands blocs, et le rayon des pitons qui les portent.
const RECUL_BLOCS: float = 5.2
const RAYON_PITON: float = 5.0
## Un ruban d'aurore : son nombre de morceaux (il est courbe), sa longueur, sa hauteur (m).
const MORCEAUX_AURORE: int = 40
const LONGUEUR_AURORE: float = 64.0
const HAUTEUR_AURORE: float = 8.5
## La lanterne du phare : sa hauteur, la longueur et la largeur de son rayon (m), sa vitesse (degrés
## par seconde).
const HAUTEUR_LANTERNE: float = 6.75
const LONGUEUR_RAYON: float = 13.0
const LARGEUR_RAYON: float = 2.3
const VITESSE_RAYON: float = 32.0
const COULEUR_RAYON := Color(1.0, 0.93, 0.62, 0.42)

@export_group("Aurore boréale")
@export var aurore_verte: Color = Color(0.16, 1.0, 0.55)
@export var aurore_violette: Color = Color(0.55, 0.25, 1.0)
@export var force_aurore: float = 0.62

@export_group("Pris dans la glace")
@export var guerriers: PackedStringArray = ["bloc_guerrier_a", "bloc_guerrier_b"]
@export var nombre_guerriers: int = 3
@export var congeres: PackedStringArray = ["congere_a", "congere_b"]
@export var congeres_par_10_m: float = 1.6


func preparer(chantier: ConstructeurDecor) -> void:
	_poser_les_grands_blocs(chantier)
	for i in nombre_guerriers:
		var bande := chantier.murs_du_fond[chantier.hasard.randi_range(0,
				chantier.murs_du_fond.size() - 1)]
		var piece := chantier._piece(guerriers[i % guerriers.size()])
		if piece != null:
			chantier._poser_contre(piece, bande)
	_pousser_les_congeres(chantier)


# Un bloc à gauche, un autre à droite, derrière le mur du fond : on les voit par-dessus.
func _poser_les_grands_blocs(chantier: ConstructeurDecor) -> void:
	var boite := chantier._boite_des_sols()
	var cote := -1.0 if chantier.hasard.randf() < 0.5 else 1.0
	for nom in _tirer_les_reperes(chantier.hasard):
		var x := boite.get_center().x + cote * clampf(boite.size.x * 0.27, 5.0, 8.5)
		var lieu := Vector3(x, chantier.centre.y - 0.2, boite.position.y - RECUL_BLOCS)
		var tour := Basis(Vector3.UP, -cote * chantier.hasard.randf_range(0.1, 0.4))
		chantier.poser(nom, Transform3D(tour, lieu), true, false)
		if nom == "phare_gele":
			chantier.set_meta(&"phare", lieu + Vector3.UP * HAUTEUR_LANTERNE)
		chantier.dehors_pris.append(Rect2(x - RAYON_PITON, lieu.z - RAYON_PITON, RAYON_PITON * 2.0,
			RAYON_PITON * 2.0))
		cote = -cote


# La neige poussée par le vent au pied des murs.
func _pousser_les_congeres(chantier: ConstructeurDecor) -> void:
	for bande in chantier.murs_du_fond:
		var axes := Basis(bande.le_long, Vector3.UP, bande.normale)
		for _i in roundi(bande.longueur / 10.0 * congeres_par_10_m):
			var distance := chantier.hasard.randf_range(-0.47, 0.47) * bande.longueur
			var point := bande.bas + bande.normale * bande.epaisseur / 2.0 + bande.le_long * distance
			point.y = chantier.centre.y
			if chantier._pres_d_une_porte(point,
					2.6) or not chantier._sur_le_sol(point + bande.normale * 0.4):
				continue
			var nom := congeres[chantier.hasard.randi_range(0, congeres.size() - 1)]
			var taille := Vector3.ONE * chantier.hasard.randf_range(0.8, 1.3)
			chantier.poser(nom, Transform3D(axes * Basis.from_scale(taille), point), false, false)


# Les grands blocs reposent sur des pitons de glace qui montent de la banquise.
func _completer_l_horizon(horizon: HorizonDecor) -> void:
	for pris in horizon.chantier.dehors_pris:
		var centre := Vector3(pris.get_center().x, horizon.chantier.centre.y - 0.1,
				pris.get_center().y)
		horizon.piton(centre, RAYON_PITON, silhouette_sommet)


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var sols := chantier._boite_des_sols()
	var nord := Vector3(sols.get_center().x, chantier.centre.y, sols.position.y)
	_tendre_une_aurore(boite, nord + Vector3(-4.0, -3.0, -11.0), 1.0, 0.0)
	_tendre_une_aurore(boite, nord + Vector3(9.0, -1.5, -18.0), 0.7, 2.7)
	# Un troisième rideau, seulement en qualité Belle.
	var belle := SelonQualite.creer("AuroreBelle", Options.Qualite.BELLE)
	boite.add_child(belle)
	_tendre_une_aurore(belle, nord + Vector3(-14.0, -2.0, -24.0), 0.8, 5.1)
	if chantier.has_meta(&"phare"):
		_allumer_le_phare(boite, chantier.get_meta(&"phare") as Vector3)
	var traces := TracesDePas.new()
	traces.name = "TracesDePas"
	traces.hauteur = chantier.centre.y
	boite.add_child(traces)


# Le phare éclaire la banquise : deux rayons pâles, opposés, qui tournent lentement.
func _allumer_le_phare(boite: Node3D, lieu: Vector3) -> void:
	var rayon := FormesDecor.new()
	var eteint := Color(COULEUR_RAYON, 0.0)
	for cote: float in [-1.0, 1.0]:
		var bout := Vector3(cote * LONGUEUR_RAYON, -2.6, 0.0)
		for large: Vector3 in [Vector3.BACK, Vector3.UP * 0.5]:
			rayon.carre_degrade(large * 0.35, large * -0.35, bout - large * LARGEUR_RAYON,
					bout + large * LARGEUR_RAYON, Vector3.UP, COULEUR_RAYON, eteint)
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	materiau.cull_mode = BaseMaterial3D.CULL_DISABLED
	materiau.vertex_color_use_as_albedo = true
	materiau.disable_fog = true
	var axe := TourneSurPlace.new()
	axe.name = "RayonPhare"
	axe.vitesse = VITESSE_RAYON
	axe.position = lieu
	boite.add_child(axe)
	FormesDecor.montrer(axe, rayon.fermer(materiau))


# Un ruban d'aurore, en S vu de dessus.
func _tendre_une_aurore(parent: Node3D, lieu: Vector3, force: float, decalage: float) -> void:
	var ruban := FormesDecor.new()
	var blanc: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]
	var points: Array[Vector3] = []
	for i in MORCEAUX_AURORE + 1:
		var t := float(i) / MORCEAUX_AURORE
		var recul := 2.6 * sin(t * 7.0 + decalage) - 5.0 * pow(absf(t - 0.5) * 2.0, 2.0)
		points.append(Vector3((t - 0.5) * LONGUEUR_AURORE, 0.0, recul))
	for i in MORCEAUX_AURORE:
		var a := points[i]
		var b := points[i + 1]
		var haut := Vector3.UP * HAUTEUR_AURORE
		var zone := Rect2(float(i) / MORCEAUX_AURORE, 0.0, 1.0 / MORCEAUX_AURORE, 1.0)
		ruban.image(a + haut, b + haut, b, a, zone, blanc)
	var materiau := GrandDecor.matiere(SHADER_AURORE, {
		"couleur_bas": aurore_verte, "couleur_haut": aurore_violette,
		"force": force_aurore * force, "decalage": decalage,
	})
	var rideau := FormesDecor.montrer(parent, ruban.fermer(materiau))
	rideau.name = "Aurore%d" % roundi(decalage * 10.0)
	rideau.position = lieu
