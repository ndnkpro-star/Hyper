# grand_decor_ruines.gd
# Le grand décor des Ruines (étapes 447 et 449) : un temple effondré et un aqueduc derrière le mur
# du fond, un ruisseau qui passe entre les deux, un arbre géant dont les racines passent par-dessus
# le mur, un vieux bassin aux nénuphars, des statues de gardiens et des fresques.
# Les Ruines sont dans une prairie : pas de « mer » en bas (GrandDecor.avec_mer = faux).
class_name GrandDecorRuines
extends GrandDecor

const SHADER_EAU: Shader = preload("res://systemes/visuel/grand_decor/eau_decor.gdshader")
## Derrière le mur du fond (m) : le ruisseau (sa largeur), le temple, l'aqueduc, les collines.
const RECUL_RUISSEAU: float = 4.7
const LARGEUR_RUISSEAU: float = 2.6
const RECUL_TEMPLE: float = 9.2
const RECUL_AQUEDUC: float = 16.0
const RECUL_COLLINES: float = 25.0
const LONGUEUR_PAYSAGE: float = 80.0
## Les racines de l'arbre géant : à quelle distance du coin elles passent par-dessus le mur (m), et
## jusqu'où l'arbre peut en envoyer une.
const RECUL_RACINE_FOND: float = 2.4
const RECUL_RACINE_COTE: float = 5.4
const PORTEE_RACINES: float = 9.6
## Deux racines ne passent pas à moins de cette distance l'une de l'autre (m).
const ECART_RACINES: float = 4.5
const PIERRE_LOIN := Color(0.7, 0.73, 0.66)
const PIERRE_LOIN_OMBRE := Color(0.5, 0.57, 0.56)
const COLLINES: Array[Color] = [Color(0.5, 0.64, 0.42), Color(0.56, 0.69, 0.52)]

@export_group("Pièces")
@export var temple: String = "fronton_temple"
@export var arbre: String = "arbre_geant"
@export var statues: PackedStringArray = ["statue_gardien_a", "statue_gardien_b"]
@export var nombre_statues: int = 2
@export var colonne_couchee: String = "colonne_couchee"
@export var fresques: PackedStringArray = ["fresque_a", "fresque_b"]

@export_group("Eau")
@export var eau_bord: Color = Color(0.42, 0.76, 0.7)
@export var eau_fond: Color = Color(0.12, 0.42, 0.52)
## Le bassin de la salle : sa taille (m) ; il n'est posé que s'il y a la place.
@export var taille_bassin: Vector2 = Vector2(4.0, 3.0)


func preparer(chantier: ConstructeurDecor) -> void:
	var boite := chantier._boite_des_sols()
	var nord := boite.position.y
	var cote := -1.0 if chantier.hasard.randf() < 0.5 else 1.0
	# Pas d'arbre dans le ruisseau, devant le temple ni devant l'aqueduc.
	var gauche := boite.get_center().x - LONGUEUR_PAYSAGE / 2.0
	chantier.dehors_pris.append(Rect2(gauche, nord - RECUL_RUISSEAU - LARGEUR_RUISSEAU / 2.0 - 0.6,
		LONGUEUR_PAYSAGE, LARGEUR_RUISSEAU + 1.4))
	var x := boite.get_center().x - cote * clampf(boite.size.x * 0.2, 2.5, 6.0)
	chantier.poser(temple, Transform3D(Basis(Vector3.UP, cote * 0.12),
		Vector3(x, chantier.centre.y, nord - RECUL_TEMPLE)), true, false)
	chantier.dehors_pris.append(Rect2(x - 6.0, nord - RECUL_TEMPLE - 2.4, 12.0, 6.0))
	chantier.dehors_pris.append(Rect2(gauche, nord - RECUL_AQUEDUC - 1.5, LONGUEUR_PAYSAGE, 6.0))
	_planter_l_arbre_geant(chantier, boite, cote)
	_creuser_le_bassin(chantier)
	for i in nombre_statues:
		_contre_un_mur(chantier, statues[i % statues.size()])
	_contre_un_mur(chantier, colonne_couchee)
	_accrocher_les_fresques(chantier)


func _contre_un_mur(chantier: ConstructeurDecor, nom: String) -> void:
	var piece := chantier._piece(nom)
	if piece == null or chantier.murs_du_fond.is_empty():
		return
	var rang := chantier.hasard.randi_range(0, chantier.murs_du_fond.size() - 1)
	chantier._poser_contre(piece, chantier.murs_du_fond[rang])


# L'arbre géant derrière un coin du fond ; une racine passe par-dessus le mur du fond, une autre
# par-dessus le mur du côté, et d'autres courent sur le sol de la salle.
func _planter_l_arbre_geant(chantier: ConstructeurDecor, boite: Rect2, cote: float) -> void:
	var coin := boite.position if cote < 0.0 else Vector2(boite.end.x, boite.position.y)
	var lieu := Vector3(coin.x + cote * 3.2, chantier.centre.y, coin.y - 3.0)
	var tour := Basis(Vector3.UP, chantier.hasard.randf_range(0.0, TAU))
	chantier.poser(arbre, Transform3D(tour, lieu), true, true)
	chantier.dehors_pris.append(Rect2(lieu.x - 5.0, lieu.z - 4.5, 10.0, 9.0))
	var racines: Array[Vector3] = []
	for bande in chantier.murs_du_fond:
		if bande.normale.z > 0.7:
			_essayer_une_racine(chantier, bande, lieu, racines)
	for bande in chantier.murs_du_fond:
		if bande.normale.x * cote < -0.7:
			_essayer_une_racine(chantier, bande, lieu, racines)


# Une racine par-dessus ce mur, si l'arbre (« lieu ») n'est pas trop loin et si une autre racine
# (« racines » : celles déjà posées) n'est pas tout près.
func _essayer_une_racine(
	chantier: ConstructeurDecor, bande: ConstructeurDecor.BandeDecor, lieu: Vector3,
	racines: Array[Vector3]
) -> void:
	# Près du coin sur le mur du fond, plus loin sur le mur du côté : elles ne s'emmêlent pas.
	var recul := RECUL_RACINE_FOND if bande.normale.z > 0.7 else RECUL_RACINE_COTE
	var bout := bande.le_long * maxf(bande.longueur / 2.0 - recul, 0.0)
	var pied := bande.bas + bout
	if _a_plat(pied - lieu) > _a_plat(bande.bas - bout - lieu):
		pied = bande.bas - bout
	if _a_plat(pied - lieu) > PORTEE_RACINES:
		return
	for autre in racines:
		if _a_plat(pied - autre) < ECART_RACINES:
			return
	if _passer_une_racine(chantier, bande, pied):
		racines.append(pied)


# La longueur d'un déplacement vu de dessus (sans la hauteur).
static func _a_plat(ecart: Vector3) -> float:
	return Vector2(ecart.x, ecart.z).length()


# Rend faux si une porte est trop près : rien n'est posé.
func _passer_une_racine(
	chantier: ConstructeurDecor, bande: ConstructeurDecor.BandeDecor, pied: Vector3
) -> bool:
	pied.y = chantier.centre.y
	if chantier._pres_d_une_porte(pied, 3.6):
		return false
	var axes := Basis(bande.le_long, Vector3.UP, bande.normale)
	chantier.poser("racine_mur", Transform3D(axes, pied), true, true)
	var devant := pied + bande.normale * (bande.epaisseur / 2.0 + 0.7)
	for i in 2:
		var nom := "racine_sol_a" if i == 0 else "racine_sol_b"
		var tour := axes * Basis(Vector3.UP, (0.5 - i) * 1.1)
		chantier.poser(nom, Transform3D(tour, devant + bande.le_long * (0.8 * i - 0.4)), true,
				false)
	chantier.places_prises.append(Vector3(devant.x, devant.z, 1.5))
	chantier.murs_pris.append(Vector3(pied.x, pied.z, 2.0))
	return true


# Un bassin au ras du sol, à une place libre : la margelle en pierre, des nénuphars, des roseaux.
# (L'eau elle-même est faite dans _ajouter_le_reste.)
func _creuser_le_bassin(chantier: ConstructeurDecor) -> void:
	var demi := taille_bassin / 2.0
	var rayon := demi.length() + 0.4
	for _essai in 60:
		var sol := chantier.sols[chantier.hasard.randi_range(0,
				chantier.sols.size() - 1)].grow(-demi.x - 0.9)
		if not sol.has_area():
			continue
		var lieu := Vector3(chantier.hasard.randf_range(sol.position.x, sol.end.x),
				chantier.centre.y,
			chantier.hasard.randf_range(sol.position.y, sol.end.y))
		if not chantier._est_libre(lieu, rayon):
			continue
		chantier.places_prises.append(Vector3(lieu.x, lieu.z, rayon))
		chantier.set_meta(&"bassin", lieu)
		_border_le_bassin(chantier, lieu, demi)
		return


func _border_le_bassin(chantier: ConstructeurDecor, lieu: Vector3, demi: Vector2) -> void:
	for cote: float in [-1.0, 1.0]:
		_aligner_des_margelles(chantier, lieu + Vector3(0.0, 0.0, cote * demi.y), 0.0, demi.x)
		_aligner_des_margelles(chantier, lieu + Vector3(cote * demi.x, 0.0, 0.0), PI / 2.0, demi.y)
		for autre: float in [-1.0, 1.0]:
			var coin := lieu + Vector3(cote * demi.x, 0.0, autre * demi.y)
			chantier.poser("margelle_angle", Transform3D(Basis(), coin))
	for i in 5:
		var dans := Vector3(chantier.hasard.randf_range(-0.72, 0.72) * demi.x, 0.08,
			chantier.hasard.randf_range(-0.68, 0.68) * demi.y)
		var tour := Basis(Vector3.UP, chantier.hasard.randf_range(0.0, TAU))
		tour = tour.scaled(Vector3.ONE * chantier.hasard.randf_range(0.85, 1.25))
		var nom := "nenuphar_b" if i % 3 == 0 else "nenuphar_a"
		chantier.poser(nom, Transform3D(tour, lieu + dans), false, false)
	for coin: Vector2 in [Vector2(-0.8, -0.72), Vector2(0.84, -0.66)]:
		var place := lieu + Vector3(coin.x * demi.x, 0.0, coin.y * demi.y)
		chantier.poser("roseaux", Transform3D(Basis(Vector3.UP, coin.x * 3.0), place), false, false)


# Un bord du bassin : des pierres de 2 m bout à bout, juste un peu étirées pour tomber juste.
func _aligner_des_margelles(
	chantier: ConstructeurDecor, milieu: Vector3, angle: float, demi: float
) -> void:
	var tour := Basis(Vector3.UP, angle)
	var nombre := maxi(roundi(demi), 1)
	var pas := demi * 2.0 / nombre
	for i in nombre:
		var lieu := milieu + tour * Vector3((i + 0.5) * pas - demi, 0.0, 0.0)
		var taille := Basis.from_scale(Vector3(pas / 2.0, 1.0, 1.0))
		chantier.poser("margelle_droite", Transform3D(tour * taille, lieu))


# Une fresque sur un ou deux pans de mur encore hauts (loin des portes).
func _accrocher_les_fresques(chantier: ConstructeurDecor) -> void:
	var plein_air := chantier as ConstructeurPleinAir
	if plein_air == null:
		return
	var posees := 0
	for pan in plein_air.pans_hauts:
		if posees >= fresques.size():
			return
		var place := Transform3D(pan.basis, Vector3(pan.origin.x, chantier.centre.y, pan.origin.z))
		if chantier._pres_d_une_porte(pan.origin, 2.2) or chantier._mur_est_pris(pan.origin, 1.3):
			continue
		chantier.poser(fresques[posees], place, true, false)
		chantier.murs_pris.append(Vector3(pan.origin.x, pan.origin.z, 1.4))
		posees += 1


func _ajouter_le_reste(chantier: ConstructeurDecor, boite: Node3D) -> void:
	var sols := chantier._boite_des_sols()
	var nord := Vector3(sols.get_center().x, chantier.centre.y, sols.position.y)
	var ruisseau := _dessiner_le_ruisseau(nord + Vector3.FORWARD * RECUL_RUISSEAU)
	FormesDecor.montrer(boite, ruisseau.fermer(_matiere_d_eau(Vector2(1.3, 0.0)))).name = "Ruisseau"
	if chantier.has_meta(&"bassin"):
		var bassin := _dessiner_le_bassin(chantier.get_meta(&"bassin") as Vector3)
		FormesDecor.montrer(boite, bassin.fermer(_matiere_d_eau(Vector2(0.12,
				0.05)))).name = "Bassin"
	var loin := FormesDecor.new()
	_dresser_l_aqueduc(loin, nord + Vector3.FORWARD * RECUL_AQUEDUC, chantier.hasard.seed)
	_lever_les_collines(loin, nord + Vector3.FORWARD * RECUL_COLLINES)
	FormesDecor.montrer(boite, loin.fermer(FormesDecor.materiau_aplat())).name = "Lointain"


func _matiere_d_eau(courant: Vector2) -> ShaderMaterial:
	var materiau := GrandDecor.matiere(SHADER_EAU, {
		"couleur_bord": eau_bord, "couleur_fond": eau_fond, "courant": courant,
	})
	materiau.render_priority = -17
	return materiau


# Un ruban d'eau qui serpente derrière la salle (rouge = 0 sur les rives, 1 au milieu).
func _dessiner_le_ruisseau(milieu: Vector3) -> FormesDecor:
	var eau := FormesDecor.new()
	var rive := Color(0.0, 0.0, 0.0)
	var fond := Color(1.0, 1.0, 1.0)
	var centres: Array[Vector3] = []
	var nombre := 40
	for i in nombre + 1:
		var x := (float(i) / nombre - 0.5) * LONGUEUR_PAYSAGE
		centres.append(milieu + Vector3(x, 0.05, sin(x * 0.31) * 0.65 + sin(x * 0.13) * 0.5))
	for i in nombre:
		var large := Vector3.BACK * LARGEUR_RUISSEAU / 2.0
		var a := centres[i]
		var b := centres[i + 1]
		eau.carre_degrade(a, b, b + large, a + large, Vector3.UP, fond, rive)
		eau.carre_degrade(a, b, b - large, a - large, Vector3.UP, fond, rive)
	return eau


# L'eau du bassin : claire au bord, sombre au milieu.
func _dessiner_le_bassin(lieu: Vector3) -> FormesDecor:
	var eau := FormesDecor.new()
	var demi := Vector3(taille_bassin.x / 2.0, 0.0, taille_bassin.y / 2.0)
	var haut := lieu + Vector3.UP * 0.075
	var coins: Array[Vector3] = [
		Vector3(-1.0, 0.0, -1.0), Vector3(1.0, 0.0, -1.0), Vector3(1.0, 0.0, 1.0), Vector3(-1.0,
				0.0, 1.0)
	]
	var rive := Color(0.2, 0.2, 0.2)
	var fond := Color(0.95, 0.95, 0.95)
	for i in 4:
		var a := coins[i] * demi
		var b := coins[(i + 1) % 4] * demi
		eau.carre_degrade(haut + a, haut + b, haut + b * 0.55, haut + a * 0.55, Vector3.UP, rive,
				fond)
	eau.carre(haut + coins[0] * demi * 0.55, haut + coins[1] * demi * 0.55,
		haut + coins[2] * demi * 0.55, haut + coins[3] * demi * 0.55, Vector3.UP, fond)
	return eau


# Un vieil aqueduc au loin : des arches, dont quelques-unes sont tombées.
func _dresser_l_aqueduc(loin: FormesDecor, milieu: Vector3, graine: int) -> void:
	var arche := FormesDecor.dessin_plein_cintre(2.9, 2.6, 0.85, 0.75)
	var hasard := RandomNumberGenerator.new()
	hasard.seed = graine + 5
	for i in range(-9, 10):
		var place := Transform3D(Basis(), milieu + Vector3(i * 4.3, 0.0, 0.0))
		if hasard.randf() < 0.24:
			# Une arche tombée : il reste un pilier et des pierres.
			loin.boite(place.translated(Vector3.LEFT * 2.1), Vector3(1.0, hasard.randf_range(1.2,
					3.6), 1.1),
				PIERRE_LOIN_OMBRE)
			continue
		loin.profil(arche, 1.0, place, PIERRE_LOIN)
		loin.boite(place.translated(Vector3(0.0, 0.0, 0.42)), Vector3(4.6, 0.3, 0.5),
				PIERRE_LOIN_OMBRE)


# Des collines rondes et pâles, tout au fond.
func _lever_les_collines(loin: FormesDecor, milieu: Vector3) -> void:
	for i in range(-5, 6):
		var recul := 3.5 * absf(sin(i * 2.1))
		var centre := milieu + Vector3(i * 9.0, -1.2, -recul)
		loin.boule(centre, Vector3(8.0, 4.6 + 2.0 * sin(i * 1.3), 5.0), COLLINES[absi(i) % 2],
				0.03, true)
