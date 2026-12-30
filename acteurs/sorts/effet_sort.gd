# effet_sort.gd
# Un SORT À EFFET (étape 282) : au lieu d'une simple zone devant soi ou d'un projectile, le sort
# pose une scène qui fait tout le travail (Embrasement, Résurgence, Paratonnerre, Envol...).
# Le LanceurSort la crée à chaque lancer (Sort.scene_effet), lui donne le joueur, le sort, la
# direction et la force donnée par les objets, l'ajoute à la salle (à la position du joueur),
# puis appelle commencer().
# L'attaque du sort (Sort.attaque) donne les dégâts et les éléments des coups de l'effet.
# Les effets sont dans le groupe « pieges » : ils disparaissent au changement de salle.
# Chaque sort à effet est un script qui « hérite » de celui-ci et remplace ses crochets.
class_name EffetSort
extends Node3D

# Rempli par le LanceurSort avant l'ajout à la salle.
var lanceur: LanceurSort = null
var joueur: Joueur = null
var sort: Sort = null
# Là où regardait le joueur (à plat), comme pour un sort ordinaire (visée automatique comprise).
var direction: Vector3 = Vector3.FORWARD
# Les objets du joueur peuvent renforcer le sort (ex. la Force) : × les dégâts de ses coups.
var multiplicateur: float = 1.0


func _enter_tree() -> void:
	add_to_group(&"pieges")


# Crochet : l'effet démarre (il est déjà dans la salle, à la position du joueur).
func commencer() -> void:
	pass


# Crochet : vrai si l'effet prend le bouton « sort » pour lui (ex. Boule de feu niv. 3 en vol :
# chaque appui tire). Le LanceurSort appelle alors bouton_sort() au lieu de relancer le sort.
func prend_le_bouton() -> bool:
	return false


func bouton_sort() -> void:
	pass


# Crochet (étape 291) : l'attente avant que le bouton pris par l'effet resserve (ex. l'échange
# de places d'Âme sœur, toutes les 10 s) : x = secondes restantes, y = durée entière.
# Vector2.ZERO = prêt. Le bouton du sort la montre comme une recharge.
func attente_du_bouton() -> Vector2:
	return Vector2.ZERO


# Crochet (étape 522) : ce qu'on écrit sous le bouton tactile du sort (vide = le nom du sort).
func texte_du_bouton() -> String:
	return ""


# Crochet : vrai tant que la recharge du sort doit attendre (elle démarre quand l'effet finit).
func retient_la_recharge() -> bool:
	return false


# Crochet des effets qui pilotent le héros (Joueur.pilote, étape 285) : de combien (m) son
# modèle est soulevé en ce moment.
func hauteur_du_heros() -> float:
	return 0.0


# Crochet (étape 623) : la couleur posée sur le héros piloté (il est fait d'eau pendant la morsure
# de la Résurgence). Transparente = aucune.
func voile_du_heros() -> Color:
	return Color.TRANSPARENT


# Le héros piloté tourne comme une toupie (radians ; TAU = un tour complet). 0 = droit.
func vrille_du_heros() -> float:
	return 0.0


# Prend le héros en main (Joueur.pilote) : il ne marche plus, ne peut plus agir, rien ne le
# touche, jusqu'à lacher_le_heros() (ou la fin de l'effet).
func piloter_le_heros() -> void:
	if is_instance_valid(joueur):
		joueur.pilote = self
		joueur.velocity = Vector3.ZERO
		joueur.elan = Vector3.ZERO
		joueur.recul = Vector3.ZERO


# Vrai si un sort à effet de ce lanceur prend en ce moment le bouton du sort (le vol de la
# Boule de feu niv. 3 : le bouton sert à tirer). Les boutons du sort ne montrent alors pas la
# recharge (elle n'a pas commencé).
static func bouton_pris(un_lanceur: LanceurSort) -> bool:
	if un_lanceur == null or not is_instance_valid(un_lanceur.effet_en_cours):
		return false
	return un_lanceur.effet_en_cours.prend_le_bouton()


func lacher_le_heros() -> void:
	if is_instance_valid(joueur) and joueur.pilote == self:
		joueur.pilote = null


func _exit_tree() -> void:
	# Effet retiré (fin, changement de salle...) : le héros est toujours rendu.
	lacher_le_heros()


# Les ennemis qu'on peut toucher à moins de « rayon » m de ce point (comptés au sol).
func ennemis_autour(centre: Vector3, rayon: float) -> Array[Ennemi]:
	var liste: Array[Ennemi] = []
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		var ecart := ennemi.global_position - centre
		ecart.y = 0.0
		if ecart.length() <= rayon + Attaque.rayon_de(ennemi):
			liste.append(ennemi)
	return liste


# Frappe cette cible avec une attaque du sort, comme un coup de sort (les objets du joueur
# comptent). « depuis » : d'où vient le coup (pour le recul). « degats » < 0 = ceux de l'attaque.
func frapper_ennemi(
	cible: Node3D, attaque: Attaque, depuis: Vector3, degats: float = -1.0
) -> void:
	if not is_instance_valid(cible) or not is_instance_valid(joueur) or attaque == null:
		return
	if not cible.has_method("recevoir_coup"):
		return
	var vers := cible.global_position - depuis
	vers.y = 0.0
	var coup := attaque.creer_coup(joueur, vers)
	coup.par_sort = true
	if degats >= 0.0:
		coup.degats = degats
	coup.degats *= multiplicateur
	joueur.preparer_coup(coup, -1, 0)
	cible.call("recevoir_coup", coup)


# Le point du sol où l'on peut marcher le plus proche de ce point (carte de navigation de la
# salle) : pour ne rien poser dans un mur ou un pilier. Sans carte : le point tel quel.
func au_sol(point: Vector3) -> Vector3:
	var carte := get_world_3d().navigation_map
	if NavigationServer3D.map_get_regions(carte).is_empty():
		return point
	return NavigationServer3D.map_get_closest_point(carte, point)


# Là où le héros peut reprendre pied : ce point, ou le plus proche où aucun ennemi ne le gêne (deux
# corps au même endroit se repoussent très fort), sur le sol où l'on peut marcher.
func place_libre(depart: Vector3) -> Vector3:
	for ecart: float in [0.0, 0.7, 1.3, 1.9]:
		for i in 8:
			var angle := joueur.rotation.y + TAU * i / 8.0
			var point := depart + Vector3(sin(angle), 0.0, cos(angle)) * ecart
			var sol := au_sol(point)
			point = Vector3(sol.x, depart.y, sol.z)
			if ennemis_autour(point, 0.45).is_empty():
				return point
			if ecart <= 0.0:
				break
	return depart


# Le nœud où poser les effets visuels (la salle, là où est le joueur).
func lieu_des_effets() -> Node:
	return get_parent()


# Ajoute à l'effet une forme simple (cylindre, sphère...) d'une couleur unie qui brille toute
# seule, transparente si la couleur l'est (son « a »). Faite en code : elle se recopie chez les
# coéquipiers en coop (RefletsReseau). « parent » : un nœud de l'effet où la poser (vide = l'effet).
func ajouter_forme(forme: PrimitiveMesh, couleur: Color, parent: Node3D = null) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = couleur
	if couleur.a < 1.0:
		materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.disable_receive_shadows = true
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	dessin.material_override = materiau
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else self).add_child(dessin)
	return dessin
