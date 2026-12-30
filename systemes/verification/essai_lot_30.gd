# essai_lot_30.gd
# Le lot du 30/12/2026 (étapes 612 à 619), joué pour de vrai pendant la séance
# « -- --photos --reglages --lot-30 combat » ou « ... --lot-30 feux » :
# - combat : le répit de 0,5 s après un coup, les esquives parfaites (mêlée, flèche, cercle au sol,
#   trop tôt, sans danger), les cartes précieuses, l'Embrasement 3 et le rayon de M le Maudit ;
# - feux : les malus selon les charges, et le feu à la forme de chaque zone (Blaster, Embrasement 3,
#   marée, fissure, cire et mares des boss), avec un cercle d'attaque par-dessus.
class_name EssaiLot30
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const FEU: Element = preload("res://donnees/elements/feu.tres")
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const RARES: Array[Bonus] = [
	preload("res://donnees/objets/sangsue.tres"),
	preload("res://donnees/objets/derniere_etincelle.tres"),
	preload("res://donnees/objets/enclume_d_hephaistos.tres"),
]
const NORMAUX: Array[Bonus] = [
	preload("res://donnees/objets/plume_du_vent.tres"),
	preload("res://donnees/objets/pile_de_volta.tres"),
]


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	if OS.get_cmdline_user_args().has("feux"):
		await _les_feux(photographe)
		return
	await _le_repit(photographe)
	await _les_esquives(photographe)
	await _le_soleil(photographe)
	await _le_rayon(photographe)
	await _les_cartes(photographe)


# --- Le répit après un coup ------------------------------------------------------------------

static func _un_coup(joueur: Joueur, degats: float) -> float:
	var coup := Coup.new()
	coup.degats = degats
	coup.direction = Vector3.BACK
	var avant := joueur.points_de_vie.actuels
	joueur.recevoir_coup(coup)
	return avant - joueur.points_de_vie.actuels


static func _le_repit(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	var perdus: Array[float] = [_un_coup(joueur, 10.0)]
	await photographe._images(6)
	await PhotosRessenti._photo(photographe, "repit")
	perdus.append(_un_coup(joueur, 10.0))
	await photographe._images(20)
	perdus.append(_un_coup(joueur, 10.0))
	await photographe._images(8)
	perdus.append(_un_coup(joueur, 10.0))
	print("ESSAI répit : perdus à 0 s, 0,1 s, 0,43 s et 0,57 s : ", perdus, " (attendu 10, 0, 0, 10)")
	await photographe._images(40)


# --- L'esquive parfaite ----------------------------------------------------------------------

# Il roule vers la droite, et on note ce qui se passe pendant les images qui suivent.
static func _rouler(photographe: Node, nom: String, attendu: int) -> void:
	var joueur: Joueur = photographe.joueur
	var avant := joueur.roulade.esquive.reussies
	var vie := joueur.points_de_vie.actuels
	var energie := joueur.endurance.energie
	Input.action_press(&"deplacement_droite")
	Input.action_press(&"esquive")
	await photographe._images(2)
	Input.action_release(&"esquive")
	var plus_lent := 1.0
	var numero := 0
	for i in 60:
		await photographe._images(1)
		plus_lent = minf(plus_lent, Engine.time_scale)
		if joueur.roulade.esquive.reussies > avant and numero < 5:
			numero += 1
			if numero % 2 == 1:
				await PhotosRessenti._photo(photographe, "esquive-%s-%d" % [nom, numero])
		if i == 14:
			Input.action_release(&"deplacement_droite")
	print("ESSAI esquive, ", nom, " : parfaites ", joueur.roulade.esquive.reussies - avant,
		" (attendu ", attendu, "), PV perdus ", snappedf(vie - joueur.points_de_vie.actuels, 0.1),
		", énergie ", energie, " → ", snappedf(joueur.endurance.energie, 0.1), ", jeu au plus lent ",
		snappedf(plus_lent, 0.01), ", vitesse à la fin ", snappedf(Engine.time_scale, 0.01))
	await photographe._images(30)


# Attend que ce coup soit à « avance » secondes de partir.
static func _attendre_le_moment(photographe: Node, ennemi: Ennemi, avance: float) -> void:
	for _i in 400:
		await photographe._images(1)
		if ennemi.etat == Ennemi.Etat.PREPARATION and ennemi.attaque_en_cours != null \
				and ennemi.temps_dans_etat >= ennemi.attaque_en_cours.duree_preparation - avance:
			return
	print("ESSAI esquive : l'attaque ne vient pas")


static func _les_esquives(photographe: Node) -> void:
	var joueur: Joueur = photographe.joueur
	# Au corps à corps : 0,08 s avant le coup (parfaite), puis bien trop tôt (0,5 s).
	for cas: Array in [["melee", 0.08, 1], ["trop-tot", 0.5, 0]]:
		await EssaiNouveautes._place(photographe, "epee")
		var squelette: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, 0.1), 60.0)
		await photographe._images(30)
		joueur.endurance.energie = 200.0
		joueur.endurance.temps_avant_retour = 3.0
		photographe._attaquer(squelette, squelette.attaque)
		await _attendre_le_moment(photographe, squelette, cas[1])
		await _rouler(photographe, cas[0], cas[2])
	# Une flèche qui arrive.
	await EssaiNouveautes._place(photographe, "epee")
	var archer: Ennemi = photographe._poser("archer", Vector3(0.0, 0.0, -5.0), 60.0)
	await photographe._images(30)
	joueur.endurance.energie = 20.0
	joueur.endurance.temps_avant_retour = 5.0
	photographe._attaquer(archer, archer.attaque)
	for _i in 400:
		await photographe._images(1)
		var fleches := photographe.get_tree().get_nodes_in_group(Projectile.GROUPE)
		if not fleches.is_empty() and joueur.global_position.distance_to(
				(fleches[0] as Node3D).global_position) < 2.2:
			break
	await _rouler(photographe, "fleche", 1)
	print("ESSAI esquive, flèche : léthargie ", joueur.endurance.lethargie, " (attendu false)")
	# Un cercle au sol, quitté au dernier moment, puis quitté 0,6 s avant.
	for avance: int in [6, 36]:
		await EssaiNouveautes._place(photographe, "epee")
		joueur.endurance.remplir()
		var frappe := _un_cercle(photographe, joueur.global_position, 1.0)
		await photographe._images(60 - avance)
		await _rouler(photographe, "cercle-%d" % avance, 1 if avance == 6 else 0)
		if is_instance_valid(frappe):
			frappe.queue_free()
	# Sans aucun danger.
	await EssaiNouveautes._place(photographe, "epee")
	await _rouler(photographe, "sans-danger", 0)
	# Sur un téléphone tenu debout.
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	await EssaiNouveautes._place(photographe, "epee")
	_un_cercle(photographe, joueur.global_position, 1.0)
	await photographe._images(54)
	await _rouler(photographe, "debout", 1)
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)


static func _un_cercle(photographe: Node, lieu: Vector3, delai: float) -> FrappeAuSol:
	var frappe := FrappeAuSol.new()
	frappe.attaque = load("res://donnees/attaques/eclair.tres") as Attaque
	frappe.rayon = 1.5
	frappe.delai = delai
	frappe.top_level = true
	frappe.position = lieu
	(photographe.joueur.get_parent() as Node).add_child(frappe)
	return frappe


# --- L'Embrasement 3 et M le Maudit ----------------------------------------------------------

static func _le_soleil(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3(0.0, 0.0, 3.4), Vector3(0.0, 0.0, 0.0))
	var cibles: Array[Ennemi] = []
	for x: float in [-2.2, 0.0, 2.2]:
		cibles.append(photographe._poser("colosse_os", Vector3(x, 0.0, -1.4), 400.0) as Ennemi)
	await photographe._images(40)
	var avant := cibles[0].statuts._cumuls_max_pour(BRULURE, joueur)
	joueur.lanceur_sort.equiper(load("res://donnees/sorts/embrasement_3.tres") as Sort)
	var maximum := cibles[0].statuts._cumuls_max_pour(BRULURE, joueur)
	for i in cibles.size():
		cibles[i].statuts.appliquer(BRULURE, joueur, FEU, 3 + i)
	var poses: Array[int] = []
	for cible in cibles:
		poses.append(cible.statuts.cumuls_de(BRULURE))
	await PhotosRessenti._photo(photographe, "soleil-avant")
	joueur.points_de_vie.actuels = joueur.points_de_vie.maximum * 0.4
	joueur.lanceur_sort.lancer()
	var plus: Array[int] = [0, 0, 0]
	var vie := joueur.points_de_vie.actuels
	var soin := 0.0
	var explosion := -1
	for i in 330:
		await photographe._images(1)
		soin = maxf(soin, joueur.points_de_vie.actuels - vie)
		vie = joueur.points_de_vie.actuels
		# (Sans « as » : l'effet peut être déjà libéré.)
		if explosion < 0 and i > 60 and not is_instance_valid(joueur.lanceur_sort.effet_en_cours):
			explosion = i
			for rang in cibles.size():
				plus[rang] = cibles[rang].statuts.cumuls_de(BRULURE)
			await PhotosRessenti._photo(photographe, "soleil-explosion")
		if explosion > 0 and i in [explosion + 12, explosion + 40, explosion + 90]:
			await PhotosRessenti._photo(photographe, "soleil-%d" % (i - explosion))
	print("ESSAI Embrasement 3 : Brûlures max ", avant, " → ", maximum, " (attendu + 5) ; posées ",
		poses, ", rendues par le soleil ", plus, " (attendu 14 ou plus, 15 au plus) ; soin ",
		snappedf(soin, 0.1), " PV")
	joueur.lanceur_sort.equiper(load("res://donnees/sorts/embrasement.tres") as Sort)
	print("ESSAI Embrasement 1 : Brûlures max ", cibles[0].statuts._cumuls_max_pour(BRULURE, joueur),
		" (attendu ", avant, ")")


static func _le_rayon(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._placer_le_heros(Vector3(0.0, 0.0, 5.6), Vector3(0.0, 0.0, -5.6))
	var maudit := photographe._poser("maudit", Vector3(0.0, 0.0, -5.8), 1.0) as Maudit
	for _i in 400:
		await photographe._images(1)
		if maudit.temps_apparition <= 0.0:
			break
	photographe._attaquer(maudit, maudit.attaque_rayon)
	var vie := joueur.points_de_vie.actuels
	await _attendre_le_moment(photographe, maudit, 0.1)
	await PhotosRessenti._photo(photographe, "maudit-annonce")
	await photographe._images(60)
	await PhotosRessenti._photo(photographe, "maudit-rayon")
	await photographe._images(130)
	print("ESSAI Maudit : portée ", maudit.attaque_rayon.portee, " (attendu 28), chance ",
		photographe.partie.chance_maudit, " (attendu 0,00625), PV perdus en 3 s de rayon à ",
		snappedf(joueur.global_position.distance_to(maudit.global_position), 0.1), " m : ",
		snappedf(vie - joueur.points_de_vie.actuels, 0.1))


# --- Les cartes précieuses -------------------------------------------------------------------

static func _les_cartes(photographe: Node) -> void:
	var hud := photographe.get_tree().get_first_node_in_group(&"hud") as Node
	await EssaiNouveautes._place(photographe, "epee")
	var melange: Array[Bonus] = [NORMAUX[0], RARES[0], NORMAUX[1]]
	for debout: bool in [false, true]:
		photographe.get_window().size = EssaiReglages.DEBOUT if debout else EssaiLotus.LARGE
		await photographe._images(20)
		var nom := "debout" if debout else "large"
		hud.call(&"_afficher_choix", 1, "Trésor !", "Choisis un trésor", melange)
		for i in 4:
			await PhotosRessenti._attendre(photographe, 0.9 if i == 0 else 0.7)
			await PhotosRessenti._photo(photographe, "cartes-%s-%d" % [nom, i])
		hud.call(&"_fermer_choix")
		photographe.get_tree().paused = false
		await photographe._images(20)
	# La boutique : une rare trop chère (éteinte), une qu'on peut acheter.
	photographe.joueur.or_possede = 60
	hud.call(&"ouvrir_boutique", [RARES[1], RARES[2], NORMAUX[0]] as Array[Bonus])
	await PhotosRessenti._attendre(photographe, 1.2)
	await PhotosRessenti._photo(photographe, "cartes-boutique")
	hud.call(&"_fermer_choix")
	photographe.get_tree().paused = false
	await photographe._images(20)
	# Le menu Pause, une fois l'objet pris (carte compacte).
	photographe.joueur.appliquer_bonus(RARES[0])
	photographe.joueur.appliquer_bonus(NORMAUX[1])
	hud.call(&"ouvrir_pause")
	var onglets := hud.get(&"inventaire") as TabContainer
	onglets.current_tab = 1
	await PhotosRessenti._attendre(photographe, 0.8)
	await PhotosRessenti._photo(photographe, "cartes-inventaire")
	hud.call(&"fermer_pause")
	photographe.get_tree().paused = false
	await photographe._images(10)


# --- Le feu à la forme des zones -------------------------------------------------------------

static func _les_feux(photographe: Node) -> void:
	await _un_feu(photographe, "maree", _la_maree)
	await _un_feu(photographe, "fissure", _la_fissure)
	await _un_feu(photographe, "cire", _la_cire)
	await _un_feu(photographe, "mare", _les_mares)
	await _un_feu(photographe, "sol-embrase", _le_sol_embrase)
	await EssaiLivraison._le_blaster(photographe)
	await EssaiLivraison._les_feux(photographe)
	await EssaiLivraison._les_malus(photographe)


# Une zone de feu, puis un cercle d'attaque posé dessus : on doit toujours le voir.
static func _un_feu(photographe: Node, nom: String, poser: Callable) -> void:
	await EssaiNouveautes._place(photographe, "epee")
	photographe._placer_le_heros(Vector3(0.0, 0.0, 3.6), Vector3(0.0, 0.0, 0.0))
	photographe.joueur.invincible = true
	var lieu := photographe.joueur.get_parent() as Node
	poser.call(photographe, lieu)
	await photographe._images(50)
	await PhotosRessenti._photo(photographe, "feu-%s-1" % nom)
	var cercle := _un_cercle(photographe, photographe.centre + Vector3(0.6, 0.0, -1.0), 1.6)
	cercle.couleur = Color(1.0, 0.2, 0.1)
	await photographe._images(60)
	await PhotosRessenti._photo(photographe, "feu-%s-2" % nom)
	await photographe._images(90)
	await PhotosRessenti._photo(photographe, "feu-%s-3" % nom)
	print("ESSAI feu, ", nom, " : flammes en tout ", FeuAuSol._flammes_allumees)
	await photographe._images(200)
	print("ESSAI feu, ", nom, ", à la fin : flammes ", FeuAuSol._flammes_allumees)
	photographe.joueur.invincible = false


static func _la_maree(photographe: Node, lieu: Node) -> void:
	var maree := MareeLave.new()
	maree.element = FEU
	var sol := Salle.limites_du_sol(photographe.partie.salle_actuelle.point_depart, 0.0)
	maree.zone = Rect2(sol.position, Vector2(sol.size.x / 2.0 + 1.0, sol.size.y))
	maree.hauteur_sol = photographe.joueur.global_position.y
	maree.duree_annonce = 0.4
	maree.duree = 4.5
	lieu.add_child(maree)


static func _la_fissure(photographe: Node, lieu: Node) -> void:
	var fissure := FissureLave.new()
	fissure.element = FEU
	fissure.duree = 4.5
	lieu.add_child(fissure)
	fissure.global_position = photographe.centre + Vector3(-2.0, 0.0, 1.6)
	fissure.rotation.y = -0.7


static func _la_cire(photographe: Node, lieu: Node) -> void:
	for i in 6:
		var flamme := CireAuSol.new()
		flamme.enflammee = true
		flamme.element_feu = FEU
		flamme.rayon = 0.9
		flamme.delai = 0.1
		flamme.duree_flaque = 4.0
		flamme.top_level = true
		flamme.position = photographe.centre + Vector3(-3.6 + 1.3 * i, 0.0, -0.6 - 0.25 * i)
		lieu.add_child(flamme)


static func _les_mares(photographe: Node, lieu: Node) -> void:
	for i in 3:
		var mare := MareSerpent.new()
		mare.element = FEU
		mare.rayon = 1.7
		mare.delai = 0.2
		mare.duree_mare = 4.5
		mare.top_level = true
		mare.position = photographe.centre + Vector3(-3.8 + 3.8 * i, 0.0, -0.6)
		lieu.add_child(mare)
		if i == 2:
			photographe.get_tree().create_timer(1.6, false).timeout.connect(mare.durcir)


static func _le_sol_embrase(photographe: Node, lieu: Node) -> void:
	# (Contre un bord de la salle : le rond est coupé.)
	var scene := load("res://acteurs/effets/zone_ronde.tscn") as PackedScene
	var zone := scene.instantiate() as ZoneRonde
	zone.element = FEU
	zone.source = photographe.joueur
	zone.grandeur = 6.0
	zone.duree = 4.0
	zone.position = photographe.centre + Vector3(-4.0, 0.02, -2.0)
	lieu.add_child(zone)
