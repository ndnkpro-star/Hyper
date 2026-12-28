# essai_taniere.gd
# Les deux livraisons de l'atelier 3D du 28/12/2026 au soir, jouées pour de vrai :
# - « -- --photos --reglages --pylones » : les pylônes de l'Écho des Ruines, coup par coup, les
#   runes du trait, le court-circuit et le geste du boss (étape 601) ;
# - « -- --photos --reglages --taniere » : le nouveau sol du Glacier, dans chacun de ses plans de
#   salle, avec des ennemis qui préparent leurs attaques dessus (étape 602).
class_name EssaiTaniere
extends RefCounted

const GLACIER: Monde = preload("res://donnees/mondes/glacier.tres")
const BRULURE: Statut = preload("res://donnees/statuts/brulure.tres")
## Les ennemis posés dans chaque salle, et l'attaque que chacun prépare.
const ATTAQUES: Array[Array] = [
	["loup_glaces", "attaque"], ["golem_glace", "attaque"], ["phoque_belier", "attaque_glissade"],
]


# --- Les pylônes de l'Écho --------------------------------------------------------------------

static func les_pylones(photographe: Node) -> void:
	photographe.get_window().size = EssaiLotus.LARGE
	await photographe._images(20)
	var boss := await EssaiEnergie._un_echo(photographe)
	var moment := 0
	for images: int in [4, 8, 8, 8, 10, 60]:
		moment += 1
		await photographe._images(images)
		await PhotosRessenti._photo(photographe, "pylone-%d" % moment)
	var statues := boss._statues()
	print("ESSAI pylône : modèle ", statues[0].modele_anime != null, ", ", _anim(statues[0]),
		", trait ", statues[0].rune != null, ", éclats visibles ", _eclats(statues[0]), " (attendu 0)")
	await _les_coups(photographe, boss, statues[0])
	await photographe._images(40)
	await _la_brulure(photographe, boss)
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	boss = await EssaiEnergie._un_echo(photographe)
	await photographe._images(70)
	await PhotosRessenti._photo(photographe, "debout-0")
	await _frapper(photographe, boss._statues()[0])
	await photographe._images(24)
	await PhotosRessenti._photo(photographe, "debout-1")
	await _frapper(photographe, boss._statues()[0])
	await photographe._images(24)
	await PhotosRessenti._photo(photographe, "debout-2")
	await _frapper(photographe, boss._statues()[0])
	for i in 4:
		await photographe._images(6)
		await PhotosRessenti._photo(photographe, "debout-casse-%d" % i)


# Trois coups : fissure 1, fissure 2, puis il casse pendant que le boss prépare une attaque.
static func _les_coups(photographe: Node, boss: EchoRuines, statue: StatueEcho) -> void:
	for numero in 2:
		await _frapper(photographe, statue)
		var pendant := _anim(statue)
		await photographe._images(5)
		await PhotosRessenti._photo(photographe, "fissure-%d-a" % (numero + 1))
		await photographe._images(30)
		await PhotosRessenti._photo(photographe, "fissure-%d-b" % (numero + 1))
		print("ESSAI pylône, coup ", numero + 1, " : ", pendant, " puis ", _anim(statue),
			", éclats visibles ", _eclats(statue))
	boss.attaque_en_cours = boss.attaque_dalles
	boss._changer_etat(Ennemi.Etat.PREPARATION)
	boss._montrer_les_visees(true)
	await photographe._images(12)
	await _frapper(photographe, statue)
	print("ESSAI pylône, coup 3 : ", _anim(statue), " ; boss : ", _anim(boss), ", état ",
		Ennemi.Etat.keys()[boss.etat], ", anneaux ", _anneaux(photographe), " (attendu 1)")
	for i in 9:
		await PhotosRessenti._photo(photographe, "casse-%d" % i)
		await photographe._images(6)
	print("ESSAI 1 s après : boss ", _anim(boss), ", état ", Ennemi.Etat.keys()[boss.etat],
		", anneaux ", _anneaux(photographe), " (attendu 0), pylônes ", boss._statues().size(),
		" (attendu 2)")


# Un malus sur la pierre : il se voit sur elle, sans la tuer.
static func _la_brulure(photographe: Node, boss: EchoRuines) -> void:
	var statue := boss._statues()[0]
	for i in 4:
		statue.statuts.appliquer(BRULURE, photographe.joueur)
	await photographe._images(40)
	await PhotosRessenti._photo(photographe, "pylone-brulure")
	print("ESSAI pylône brûlé : ", statue.points_de_vie.actuels, " points (attendu 3)")


static func _frapper(photographe: Node, statue: StatueEcho) -> void:
	var coup := Coup.new()
	coup.source = photographe.joueur
	coup.degats = 20.0
	statue.recevoir_coup(coup)
	await photographe._images(3)


static func _anim(ennemi: Ennemi) -> String:
	if not is_instance_valid(ennemi) or ennemi.modele_anime == null:
		return "(plus de modèle)"
	return ennemi.modele_anime.lecteur.current_animation


static func _eclats(statue: StatueEcho) -> int:
	var nombre := 0
	for nom in StatueEcho.ECLATS:
		var eclat := statue.modele_anime.find_child(nom, true, false) as Node3D
		if eclat != null and eclat.visible:
			nombre += 1
	return nombre


static func _anneaux(photographe: Node) -> int:
	var nombre := 0
	for noeud in photographe.get_tree().root.find_children("*", "EffetAtelier", true, false):
		var effet := noeud as EffetAtelier
		if effet.fichier.ends_with("court_circuit.glb") and effet.modele != null:
			nombre += 1
	return nombre


# --- Le sol du Glacier ------------------------------------------------------------------------

static func la_taniere(photographe: Node) -> void:
	photographe.get_window().size = EssaiReglages.DEBOUT
	await photographe._images(20)
	var partie: Node = photographe.partie
	partie.mondes.append(GLACIER)
	partie._entrer_dans_monde(partie.mondes.size() - 1)
	await photographe._attendre_la_salle()
	await PhotosRessenti._photo(photographe, "fontaine")
	var plans: Array[PackedScene] = []
	plans.append_array(partie.monde.types_au_choix[0].plans)
	plans.append_array(partie.monde.type_boss.plans)
	for plan in plans:
		await _une_salle(photographe, plan)
	PhotosRessenti.ecrire_tout()


static func _une_salle(photographe: Node, plan: PackedScene) -> void:
	var partie: Node = photographe.partie
	var nom := plan.resource_path.get_file().get_basename()
	var type := partie.monde.type_boss.duplicate() as TypeSalle
	type.plans = [plan]
	partie._changer_de_salle(type)
	await photographe._images(2)
	await photographe._attendre_la_salle()
	photographe.get_tree().call_group(&"ennemis", "queue_free")
	var joueur: Joueur = photographe.joueur
	joueur.points_de_vie.maximum = 5000.0
	joueur.points_de_vie.actuels = 5000.0
	var sol := Salle.limites_du_sol(partie.salle_actuelle.point_depart, 0.0)
	photographe.centre = Vector3(sol.get_center().x, 0.0, sol.get_center().y)
	photographe._placer_le_heros(Vector3(0.0, 0.0, 1.6), Vector3(0.0, 0.0, -2.0))
	await photographe._images(20)
	var x := -2.8
	for cas in ATTAQUES:
		var ennemi: Ennemi = photographe._poser(cas[0], Vector3(x, 0.0, -1.8), 20.0)
		x += 2.8
		await photographe._images(3)
		photographe._attaquer(ennemi, ennemi.get(cas[1]) as Attaque)
	await photographe._images(16)
	await PhotosRessenti._photo(photographe, "sol-" + nom)
	print("ESSAI sol, ", nom, " : ", sol.size, " m, ", _dessins(), " dessins, ", _triangles(),
		" triangles")
	photographe.get_tree().call_group(&"ennemis", "queue_free")
	await photographe._images(3)


static func _dessins() -> int:
	return RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)


static func _triangles() -> int:
	return RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
