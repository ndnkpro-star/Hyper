# essai_tigre.gd
# Le lot du 25/12/2026, 4e partie (étapes 569 à 572), joué pour de vrai pendant la séance
# « -- --photos --reglages --tigre » :
# - les dégâts changés : Rush (40), chaque explosion de l'arme de jet (40), Poursuite lunaire (48) ;
# - la Charge du tigre : course, glissade de 2 m, les deux poings et la projection ; de près, sur un
#   groupe, contre un mur, contre un boss debout, et sans personne ;
# - le Foo fighter : rien ne déplace le héros, rien ne le blesse ;
# - le Tambour de Raijin : 1 s de recharge en moins à chaque 3e coup ;
# - la Rouquine : le carré du temps qu'il lui reste, et ses sphères rouges.
# Avec « --tigre --court » : seulement le Tambour.
class_name EssaiTigre
extends RefCounted

const PROFIL := EssaiReglages.PROFIL
const COTE := EssaiLotus.COTE
const DEPART := EssaiRush.DEPART
const TIGRE: String = "taijutsu/charge_tigre"
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
const TAMBOUR: Bonus = preload("res://donnees/objets/tambour_de_raijin.tres")


static func tout(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	if OS.get_cmdline_user_args().has("--court"):
		await _le_tambour(photographe)
		return
	for coup: String in ["taijutsu/rush", "jet/shuriken_explosif", "jet/parchemin_explosif",
			"jet/danse_des_ombres"]:
		await _des_degats(photographe, coup)
	await _la_chargee_du_jet(photographe)
	await _la_poursuite(photographe)
	await _la_charge(photographe, "devant", "squelette", 6.0, true)
	await _la_charge(photographe, "colle", "squelette", 1.2, false)
	await _la_charge(photographe, "boss", "boss_ruines", 5.0, true)
	await _un_groupe(photographe)
	await _contre_un_mur(photographe)
	await _dans_le_vide(photographe)
	await _le_tambour(photographe)
	await _le_foo_fighter(photographe)
	await _la_rouquine(photographe)


# --- Les dégâts -------------------------------------------------------------------------------

# Chaque perte de vie de l'ennemi pendant ce coup (attendu : écrit dans les réglages).
static func _les_pertes(photographe: Node, cible: Ennemi, images: int) -> Array[float]:
	var pertes: Array[float] = []
	var vie := cible.points_de_vie.actuels
	for i in images:
		await photographe._images(1)
		if not is_instance_valid(cible):
			break
		if cible.points_de_vie.actuels < vie - 0.01:
			pertes.append(EssaiRush._a(vie - cible.points_de_vie.actuels))
			vie = cible.points_de_vie.actuels
	return pertes


static func _des_degats(photographe: Node, coup: String) -> void:
	var cible := await EssaiRush._en_place(photographe, coup.get_slice("/", 0), "squelette", 3.0)
	photographe._frapper(coup)
	print("ESSAI dégâts ", coup, " : ", await _les_pertes(photographe, cible, 200))


static func _la_chargee_du_jet(photographe: Node) -> void:
	var cible := await EssaiRush._en_place(photographe, "jet", "squelette", 4.0)
	var combat: CombatJoueur = photographe.joueur.combat
	combat._lancer(combat.arme.attaque_chargee, false, Arme.Partie.CHARGEE)
	print("ESSAI dégâts ", combat.arme.attaque_chargee.nom, " : ",
		await _les_pertes(photographe, cible, 120))


static func _la_poursuite(photographe: Node) -> void:
	var cible := await EssaiRush._en_place(photographe, "taijutsu", "squelette", 2.0)
	var joueur: Joueur = photographe.joueur
	var speciale := load("res://donnees/armes/taijutsu/poursuite_lunaire.tres") as SpecialeArme
	joueur.combat.arme.equiper_speciale(speciale)
	ProjectionEnnemi.projeter(cible, PROFIL, 4.0, joueur, true)
	await photographe._images(12)
	joueur.combat._lancer_speciale()
	var pertes := await _les_pertes(photographe, cible, 90)
	print("ESSAI dégâts Poursuite lunaire : ", pertes, ", recharge écrite ", speciale.recharge, " s")


# --- La Charge du tigre --------------------------------------------------------------------------

static func _suivre_la_charge(
		photographe: Node, nom: String, cible: Ennemi, photos: bool) -> void:
	var joueur: Joueur = photographe.joueur
	var vie := cible.points_de_vie.actuels
	var depart := EssaiRush._distance(photographe, cible)
	var avant := cible.global_position
	var touche := -1.0
	var place_du_coup := Vector3.ZERO
	var horloge := EssaiRush.Horloge.new()
	photographe.add_child(horloge)
	photographe._frapper(TIGRE)
	for i in 130:
		await photographe._images(1)
		if touche < 0.0 and cible.points_de_vie.actuels < vie - 0.01:
			touche = horloge.temps
			place_du_coup = joueur.global_position
		if photos and i % 4 == 0 and i <= 92:
			await PhotosRessenti._photo(photographe, "tigre-%s-%03d" % [nom, i])
	horloge.queue_free()
	print("ESSAI tigre ", nom, " : ennemi à ", EssaiRush._a(depart), " m, touché à ",
		EssaiRush._a(touche), " s par un héros à ",
		EssaiRush._a(Vector2(place_du_coup.x - avant.x, place_du_coup.z - avant.z).length()),
		" m, ", EssaiRush._a(vie - cible.points_de_vie.actuels), " dégâts, repoussé de ",
		EssaiRush._a(avant.distance_to(cible.global_position)), " m, ",
		EssaiNouveautes._heros(joueur))


static func _la_charge(
		photographe: Node, nom: String, ennemi: String, distance: float, photos: bool) -> void:
	var cible := await EssaiRush._en_place(photographe, "taijutsu", ennemi, distance)
	await _suivre_la_charge(photographe, nom, cible, photos)


static func _un_groupe(photographe: Node) -> void:
	var cible := await EssaiRush._en_place(photographe, "taijutsu", "squelette", 4.5)
	var autres: Array[Ennemi] = []
	for cote: float in [-1.0, 1.0]:
		autres.append(photographe._poser(
			"squelette", DEPART + PROFIL * 4.7 + COTE * cote, 60.0) as Ennemi)
	await photographe._images(40)
	var vies: Array[float] = []
	for autre in autres:
		vies.append(autre.points_de_vie.actuels)
	await _suivre_la_charge(photographe, "groupe", cible, true)
	for i in autres.size():
		print("ESSAI tigre groupe, un voisin perd ",
			EssaiRush._a(vies[i] - autres[i].points_de_vie.actuels), " PV, finit à ",
			EssaiRush._a(EssaiRush._distance(photographe, autres[i])), " m")


# Un pilier entre le héros et l'ennemi : il s'arrête devant, sans le traverser.
static func _contre_un_mur(photographe: Node) -> void:
	var cible := await EssaiRush._en_place(photographe, "taijutsu", "squelette", 6.5)
	var mur := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var boite := BoxShape3D.new()
	boite.size = Vector3(0.6, 3.0, 5.0)
	collision.shape = boite
	mur.add_child(collision)
	photographe.joueur.get_parent().add_child(mur)
	mur.global_position = photographe.centre + DEPART + PROFIL * 3.4 + Vector3.UP * 1.5
	mur.rotation.y = atan2(-PROFIL.z, PROFIL.x)
	await photographe._images(4)
	await _suivre_la_charge(photographe, "mur", cible, false)
	mur.queue_free()


static func _dans_le_vide(photographe: Node) -> void:
	await EssaiRush._en_place(photographe, "taijutsu", "", 0.0)
	var joueur: Joueur = photographe.joueur
	var avant := joueur.global_position
	photographe._frapper(TIGRE)
	await PhotosRessenti._suivre(photographe, "tigre-vide", [10, 20, 28, 34, 40, 50, 64])
	await photographe._images(60)
	print("ESSAI tigre dans le vide : avance de ",
		EssaiRush._a(avant.distance_to(joueur.global_position)), " m, ",
		EssaiNouveautes._heros(joueur))


# --- Le Foo fighter ---------------------------------------------------------------------------

# Pendant la prise : le joueur pousse le joystick, un ennemi frappe et pousse, et le héros brûle.
static func _le_foo_fighter(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "taijutsu")
	var joueur: Joueur = photographe.joueur
	var cible: Ennemi = photographe._poser("squelette", Vector3(0.0, 0.0, -0.3), 60.0)
	var voisin: Ennemi = photographe._poser("squelette", Vector3(1.4, 0.0, 1.6), 60.0)
	await photographe._images(40)
	joueur.statuts.appliquer(BRULURE, cible, null, 5)
	joueur.combat._lancer_speciale()
	for i in 60:
		if joueur.cloue:
			break
		await photographe._images(1)
	var place := joueur.global_position
	var vie := joueur.points_de_vie.actuels
	var ecart := 0.0
	var images := 0
	Input.action_press(&"deplacement_droite")
	while joueur.cloue and images < 400:
		if images % 20 == 5:
			var coup := Coup.new()
			coup.source = voisin
			coup.degats = 30.0
			coup.direction = Vector3.LEFT
			coup.recul = 12.0
			coup.poussee = true
			joueur.recevoir_coup(coup)
			joueur.statuts.appliquer(BRULURE, voisin, null, 2)
			Input.action_press(&"esquive")
		elif images % 20 == 8:
			Input.action_release(&"esquive")
		await photographe._images(1)
		images += 1
		if joueur.cloue:
			ecart = maxf(ecart, place.distance_to(joueur.global_position))
	Input.action_release(&"deplacement_droite")
	Input.action_release(&"esquive")
	print("ESSAI foo fighter : cloué ", EssaiRush._a(images / 60.0), " s, déplacé de ",
		snappedf(ecart, 0.001), " m, PV perdus ",
		EssaiRush._a(vie - joueur.points_de_vie.actuels), " (attendu 0 et 0)")
	await photographe._images(60)
	print("ESSAI foo fighter fini : cloué ", joueur.cloue, ", ", EssaiNouveautes._heros(joueur))
	joueur.statuts.vider()


# --- Le Tambour de Raijin -----------------------------------------------------------------------

# Le joueur martèle le bouton d'attaque dans le vide : à chaque 3e coup, 1 s de moins. (L'arme de
# jet : le combo de départ de l'épée n'a que deux coups.)
static func _le_tambour(photographe: Node) -> void:
	await EssaiNouveautes._place(photographe, "jet")
	var joueur: Joueur = photographe.joueur
	joueur.objets.clear()
	joueur.appliquer_bonus(TAMBOUR)
	joueur.combat.recharge_speciale = 30.0
	var avant := 30.0
	var sauts: Array[String] = []
	var frappes: Array[int] = []
	var noter := func(_attaque: Attaque, partie: int, numero: int) -> void:
		frappes.append(numero if partie == Arme.Partie.COMBO else -1)
	joueur.combat.frappe_lancee.connect(noter)
	for i in 300:
		if i % 10 == 0:
			Input.action_press(&"attaque")
		elif i % 10 == 3:
			Input.action_release(&"attaque")
		await photographe._images(1)
		if avant - joueur.combat.recharge_speciale > 0.5:
			sauts.append("%.2f s à l'image %d (coup n° %d)" % [
				avant - joueur.combat.recharge_speciale, i, joueur.combat.index_combo])
			if sauts.size() == 1:
				await PhotosRessenti._photo(photographe, "tambour")
		avant = joueur.combat.recharge_speciale
	Input.action_release(&"attaque")
	joueur.combat.frappe_lancee.disconnect(noter)
	print("ESSAI tambour : ", sauts, " ; il reste ", EssaiRush._a(avant), " s sur 30 après 5 s ; ",
		"frappes ", frappes, ", peut agir ", joueur.peut_agir(), ", état ", joueur.combat.etat,
		", objets ", joueur.objets.size())
	joueur.objets.clear()


# --- La Rouquine -------------------------------------------------------------------------------

static func _la_rouquine(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await EssaiNouveautes._place(photographe, "epee")
	var joueur: Joueur = photographe.joueur
	photographe._lancer_le_sort("rouquine")
	await photographe._images(90)
	var fee := joueur.lanceur_sort.effet_en_cours as Rouquine
	_dire_la_fee(joueur, fee, "arrivée")
	await PhotosRessenti._photo(photographe, "rouquine-1")
	fee._relancer()
	await PhotosRessenti._suivre(photographe, "rouquine-2", [10, 40, 80])
	_dire_la_fee(joueur, fee, "relancée")
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	await PhotosRessenti._photo(photographe, "rouquine-2-large")
	fee.temps = fee.duree - 1.0
	await PhotosRessenti._suivre(photographe, "rouquine-fin", [10, 30])
	await photographe._images(60)
	print("ESSAI rouquine partie : carrés ", PresencesInvocations.du_heros(joueur).size())


static func _dire_la_fee(joueur: Joueur, fee: Rouquine, moment: String) -> void:
	var montrees := fee.spheres.filter(func(sphere: MeshInstance3D) -> bool: return sphere.visible)
	print("ESSAI rouquine ", moment, " : niveau ", fee.niveau_fee, ", sphères ", montrees.size(),
		", carré ", PresencesInvocations.du_heros(joueur))
