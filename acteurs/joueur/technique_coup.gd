# technique_coup.gd
# Ce qu'un coup du héros fait EN PLUS de ses réglages (étape 417, arme Taijutsu) : lancer un ennemi
# en l'air, l'attirer, bondir sur lui, rebondir d'un ennemi à l'autre, poser une marque...
# C'est la racine d'une scène (réglage « Scene Technique » de l'attaque, dans donnees/armes/...).
# CombatJoueur la crée quand le coup part, la pose sur le héros, et la retire quand le coup finit
# (ou quand il est coupé : roulade, spéciale, changement de salle...).
# Comme pour les ennemis, chaque technique remplace les « crochets » qui l'intéressent :
# commencer(), frapper(), quand_coup_porte(), terminer()... Son _physics_process() passe juste
# après celui du combat (elle est ajoutée au héros après lui).
class_name TechniqueCoup
extends Node3D

## Le groupe des cibles du héros.
const GROUPE_CIBLES: StringName = &"ennemis"

# Remplis à la création (voir remplacer()).
var combat: CombatJoueur = null
var joueur: Joueur = null
var attaque: Attaque = null
# La partie du set (Arme.Partie) et la place du coup dans le combo (1, 2, 3 ; 0 hors combo).
var partie: int = 0
var numero: int = 0
# Pendant tour_du_heros() : roulé en boule (un salto), ou droit (seulement penché en avant).
var tour_en_boule: bool = true


# Range la technique du coup d'avant (s'il y en a une), puis crée celle de « l_attaque » (si elle en
# a une). Appelé par CombatJoueur quand un coup part (et avec l_attaque = null quand il finit).
static func remplacer(
	ancienne: TechniqueCoup, le_combat: CombatJoueur, l_attaque: Attaque
) -> TechniqueCoup:
	if is_instance_valid(ancienne) and not ancienne.is_queued_for_deletion():
		ancienne.terminer()
		ancienne.queue_free()
	if le_combat == null or l_attaque == null or l_attaque.scene_technique == null:
		return null
	var technique := l_attaque.scene_technique.instantiate() as TechniqueCoup
	if technique == null:
		return null
	technique.combat = le_combat
	technique.joueur = le_combat.joueur
	technique.attaque = l_attaque
	technique.partie = le_combat.partie_en_cours
	technique.numero = le_combat.numero_coup
	le_combat.joueur.add_child(technique)
	le_combat.frappe_lancee.connect(technique._quand_frappe_lancee)
	technique.commencer()
	return technique


# --- Les crochets (à remplacer) -------------------------------------------------------------

# Le coup part (début de sa préparation).
func commencer() -> void:
	pass


# Le coup frappe (début de sa phase active).
func frapper() -> void:
	pass


# Un coup du héros vient de toucher cet ennemi pendant la technique (même s'il l'a vaincu).
func quand_coup_porte(_ennemi: Ennemi, _coup: Coup) -> void:
	pass


# Le coup est fini (ou coupé) : tout ce que la technique a changé doit être rendu ici.
func terminer() -> void:
	pass


# Pour une spéciale : vrai = sa recharge ne commence pas (ex. la Marque de rappel, posée au 1er
# appui : la recharge ne part qu'après la téléportation).
func retient_la_recharge() -> bool:
	return false


# Vrai : c'est la technique qui lance les projectiles du coup (Shuriken explosif, étape 563), pas le
# combat. (L'attaque garde sa scène de projectile : l'aide à la visée en a besoin.)
func lance_les_tirs() -> bool:
	return false


# Vrai : la technique dessine elle-même la trace du coup (une lame, un croissant de lune) ; la zone
# du coup, au sol, se fait alors discrète.
func dessine_sa_trace() -> bool:
	return false


# Le modèle du héros est soulevé d'autant de mètres (un bond, un coup sauté...). 0 = au sol.
func hauteur_du_heros() -> float:
	return 0.0


# Le modèle du héros tourne sur lui-même vers l'avant (radians ; TAU = un salto complet). 0 = droit.
func tour_du_heros() -> float:
	return 0.0


# Le modèle du héros tourne comme une toupie (radians ; TAU = un tour complet). 0 = droit.
func vrille_du_heros() -> float:
	return 0.0


func _quand_frappe_lancee(_attaque: Attaque, _partie: int, _numero: int) -> void:
	# (Seulement la technique du coup EN COURS : l'ancienne peut attendre d'être libérée.)
	if combat != null and combat.technique == self:
		frapper()


# --- Outils ---------------------------------------------------------------------------------

# Les ennemis qu'on peut toucher à moins de « rayon » m de ce point (comptés au sol), du plus
# proche au plus loin.
func ennemis_autour(centre: Vector3, rayon: float) -> Array[Ennemi]:
	var liste: Array[Ennemi] = []
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		if _au_sol(ennemi.global_position - centre).length() <= rayon + Attaque.rayon_de(ennemi):
			liste.append(ennemi)
	liste.sort_custom(func(a: Ennemi, b: Ennemi) -> bool:
		return _au_sol(a.global_position - centre).length() \
			< _au_sol(b.global_position - centre).length())
	return liste


# L'ennemi le plus proche de ce point, à moins de « rayon » m, sauf ceux de « exclus »
# (null = aucun).
func ennemi_le_plus_proche(centre: Vector3, rayon: float, exclus: Array = []) -> Ennemi:
	for ennemi in ennemis_autour(centre, rayon):
		if not ennemi in exclus:
			return ennemi
	return null


# Frappe cette cible avec « l_attaque », comme un coup de l'arme (les objets du héros comptent, et
# l'arme compte une utilisation au 1er ennemi touché). « depuis » : d'où vient le coup (pour le
# recul). « degats » < 0 = ceux de l'attaque.
func frapper_ennemi(
		cible: Node3D, l_attaque: Attaque, depuis: Vector3, degats: float = -1.0) -> void:
	if not is_instance_valid(cible) or not is_instance_valid(joueur) or l_attaque == null:
		return
	if not cible.has_method("recevoir_coup"):
		return
	if combat != null and not combat.attaque_a_touche and Jeu.en_partie and cible is Ennemi:
		Progression.ajouter_utilisation(combat.arme_originale)
		Statistiques.noter_utilisation_arme()
	if combat != null:
		combat.attaque_a_touche = true
	var coup := l_attaque.creer_coup(joueur, _au_sol(cible.global_position - depuis))
	if degats >= 0.0:
		coup.degats = degats
	coup.degats *= combat.multiplicateur_degats if combat != null else 1.0
	joueur.preparer_coup(coup, partie, numero)
	cible.call("recevoir_coup", coup)


# L'ennemi le plus proche DEVANT le héros (dans un cône de « angle » degrés), à moins de
# « rayon » m ; null s'il n'y en a pas.
func ennemi_devant(rayon: float, angle: float, exclus: Array = []) -> Ennemi:
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var cosinus := cos(deg_to_rad(angle / 2.0))
	for ennemi in ennemis_autour(joueur.global_position, rayon):
		var vers := _au_sol(ennemi.global_position - joueur.global_position)
		if ennemi in exclus:
			continue
		if vers.length() < 0.5 or vers.normalized().dot(devant) >= cosinus:
			return ennemi
	return null


# Coupe court la phase active du coup en cours (ex. le Pied volant a touché : il rebondit
# déjà) : le combat passe à la récupération à l'image suivante.
func finir_la_frappe() -> void:
	if combat != null and combat.technique == self and combat.etat == CombatJoueur.Etat.ACTIVE:
		combat.temps_dans_etat = attaque.duree_active


# Tourne le héros vers ce point (vu de dessus).
func tourner_vers(point: Vector3) -> void:
	var vers := _au_sol(point - joueur.global_position)
	if vers.length() > 0.01:
		joueur.rotation.y = atan2(-vers.x, -vers.z)


# À la fin d'une technique qui rend le héros invulnérable : il le reste seulement si une roulade (ou
# ce qui la suit : le Voile du zéphyr) le protège encore.
func rendre_vulnerable() -> void:
	var roulade := joueur.roulade
	joueur.invulnerable = roulade.en_cours or roulade.invulnerabilite_apres > 0.0


# Le point du sol où l'on peut marcher le plus proche de ce point (carte de navigation de la
# salle) : pour ne rien poser, ni personne, dans un mur ou un pilier.
func au_sol(point: Vector3) -> Vector3:
	var carte := get_world_3d().navigation_map
	if NavigationServer3D.map_get_regions(carte).is_empty():
		return point
	return NavigationServer3D.map_get_closest_point(carte, point)


# Le nœud où poser les effets visuels (la salle, là où est le héros).
func lieu_des_effets() -> Node:
	return joueur.get_parent() if is_instance_valid(joueur) else get_parent()


# Le héros joue cette animation (celle livrée par l'atelier si son modèle l'a, sinon celle du
# geste « secours »), pendant « duree » secondes.
func jouer_animation(nom: String, secours: Attaque.Geste, duree: float) -> void:
	var modele := joueur.modele_anime if is_instance_valid(joueur) else null
	if modele == null:
		return
	if not modele.a_l_animation(nom):
		nom = modele.description.animation_du_geste(secours)
	modele.jouer_action(nom, duree)


# Un écart « vu de dessus » (sans la hauteur).
static func _au_sol(ecart: Vector3) -> Vector3:
	return Vector3(ecart.x, 0.0, ecart.z)
