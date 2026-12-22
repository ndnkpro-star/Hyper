# compagnon_amour.gd
# La BASE des deux compagnons de l'élément Ébullition (Feu 7 + Eau 7, étape 402) : The Lover
# (TheLover) et The Loved (TheLoved). Comme Âme sœur, c'est un corps (CharacterBody3D) ajouté
# au joueur en « top_level » : il le suit de salle en salle, jusqu'à sa mort. Les ennemis
# peuvent le viser et le frapper (groupe des alliés). Son corps : le modèle 3D animé de sa carte
# (AmeliorationCompagnon.modele, fait par l'atelier 3D, étapes 424-425), sinon des formes simples.
# Ce script fait tout ce qui est commun : sa vie (une part des PV max du héros, × l'Os du
# compagnon), sa barre, son nom, ses statuts, les coups reçus, sa mort, le suivi du héros, le
# changement de salle et le chemin à prendre. Chaque compagnon remplace les « crochets » :
# _agir(delta) (ce qu'il fait ; rend sa vitesse voulue), _construire_corps() (formes simples, sans
# modèle), _construire_effets(), _taille_du_corps(), _hauteur_barre(), _degats_recus().
# Sa mort est vue par AppelCompagnon (sur le joueur), qui le fait revenir 30 s plus tard.
class_name CompagnonAmour
extends CharacterBody3D

const COULEUR_DEGATS_RECUS: Color = Color(1.0, 0.45, 0.4)
const DISTANCE_SUIVI: float = 1.8
const DISTANCE_POINT_ATTEINT: float = 0.4
const VITESSE: float = 6.0
const VITESSE_RATTRAPAGE: float = 9.5
const VITESSE_ROTATION: float = 12.0
const DISTANCE_TELEPORTATION: float = 18.0
const ATTENTE_NOUVELLE_SALLE: float = 0.3
const INTERVALLE_CHEMIN: float = 0.3
const DUREE_FLASH: float = 0.12
const HAUTEUR_BARRE: float = 1.85
const LARGEUR_BARRE: float = 0.8
# Le voile posé sur son modèle quand il est touché (comme le flash des formes simples).
const COULEUR_FLASH: Color = Color(1.0, 1.0, 1.0, 0.6)
# Avec un modèle : il reste couché ce temps (s) après la fin de sa chute, avant de disparaître.
const PAUSE_APRES_CHUTE: float = 0.5

static var _materiau_flash: StandardMaterial3D = null

var joueur: Joueur
# Les réglages de sa carte (AmeliorationTheLover ou AmeliorationTheLoved).
var reglages: AmeliorationCompagnon
var vie_max: float = 50.0
var vie: float = 50.0
var est_mort: bool = false
var temps_flash: float = 0.0
var en_route: bool = false
var salle_connue: Node = null
var attente_rejoindre: float = 0.0
var chemin := PackedVector3Array()
var index_chemin: int = 0
var temps_avant_chemin: float = 0.0
var pivot: Node3D
var collision: CollisionShape3D
var forme_barre: QuadMesh
var barre: Node3D
var etiquette: Label3D
var statuts: Statuts
# Les formes de son corps (pour le flash blanc quand il est touché).
var formes: Array[MeshInstance3D] = []
# Son modèle 3D animé (null : il n'a que ses formes simples).
var modele_anime: ModeleAnime = null


func _ready() -> void:
	_construire()
	# Il ne pousse pas le héros, et le héros ne le pousse pas.
	add_collision_exception_with(joueur)
	joueur.add_collision_exception_with(self)
	salle_connue = get_tree().get_first_node_in_group(Salle.GROUPE)
	global_position = _place_pres_du_joueur()
	reset_physics_interpolation()
	vie_max = _vie_max_voulue()
	vie = vie_max
	_mettre_a_jour_barre()
	_apparaitre()


func _physics_process(delta: float) -> void:
	if est_mort or not is_instance_valid(joueur) or reglages == null:
		return
	temps_flash = maxf(temps_flash - delta, 0.0)
	_suivre_la_vie_du_joueur()
	if _rejoindre_le_joueur_si_besoin(delta):
		return
	var vitesse_voulue := _agir(delta)
	velocity.x = vitesse_voulue.x
	velocity.z = vitesse_voulue.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	SolMouvant.transporter(self, delta)
	_mettre_a_jour_visuel(delta)


# --- Crochets (remplacés par chaque compagnon) -----------------------------------------------

# Ce qu'il fait à chaque pas ; rend sa vitesse voulue (au sol).
func _agir(delta: float) -> Vector3:
	return _suivre_le_joueur(delta)


# Son nom et sa couleur (ceux de sa carte).
func _nom() -> String:
	return reglages.nom if reglages != null else "Compagnon"


func _couleur() -> Color:
	return reglages.couleur if reglages != null else Color.WHITE


# Sa place à côté du héros.
func _decalage_suivi() -> Vector3:
	return Vector3(1.3, 0.0, 0.9)


# Ses formes simples (sous « pivot ») quand il n'a pas de modèle : à remplir avec _ajouter_forme().
func _construire_corps() -> void:
	pass


# Ce qu'il a en plus de son corps, modèle ou pas (boule de canalisation, lien, bulle...).
func _construire_effets() -> void:
	pass


# Sa forme de collision : rayon et hauteur (m) de sa capsule.
func _taille_du_corps() -> Vector2:
	return Vector2(0.3, 1.2)


# La hauteur (m) de sa barre de vie (son nom est juste au-dessus).
func _hauteur_barre() -> float:
	return HAUTEUR_BARRE


# Les dégâts qu'il reçoit vraiment (The Loved : -50 % pendant sa provocation).
func _degats_recus(degats: float) -> float:
	return degats


# Juste avant de disparaître (mort ou renvoi) : chacun range ses effets.
func _avant_de_partir() -> void:
	pass


# --- Coups reçus et soins --------------------------------------------------------------------

# Appelée par une attaque ennemie qui le touche (comme pour le joueur).
func recevoir_coup(coup: Coup) -> void:
	if est_mort or SanctuaireAme.protege(self):
		return
	var degats := coup.degats
	# Les ennemis frappent plus fort au fil de la partie (comme contre le joueur).
	if is_instance_valid(coup.source) and coup.source is Ennemi:
		var ennemi := coup.source as Ennemi
		degats *= ennemi.multiplicateur_degats * ennemi.facteur_degats
	_subir(_degats_recus(degats))


func subir_degats_statut(montant: float, _statut: Statut, _source: Node3D) -> void:
	if not est_mort and not SanctuaireAme.protege(self):
		_subir(_degats_recus(montant))


func peut_etre_touche() -> bool:
	return not est_mort


# Il regagne des PV (SoinAllies écrit le « +... » au-dessus de lui).
func soigner(montant: float) -> void:
	if est_mort or montant <= 0.0:
		return
	vie = minf(vie + montant, vie_max)
	_mettre_a_jour_barre()


func est_en_pleine_forme() -> bool:
	return vie >= vie_max - 0.5


# Le sort ou la carte s'arrête sans qu'il meure : il s'en va.
func renvoyer() -> void:
	if est_mort:
		return
	est_mort = true
	remove_from_group(Ennemi.GROUPE_ALLIES)
	_avant_de_partir()
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, joueur.get_parent(), global_position, 1.0,
		_couleur())
	queue_free()


func _subir(degats: float) -> void:
	if degats <= 0.0:
		return
	vie = maxf(vie - degats, 0.0)
	temps_flash = DUREE_FLASH
	ChiffreDegats.afficher(self, degats, COULEUR_DEGATS_RECUS)
	_mettre_a_jour_barre()
	if vie <= 0.0:
		_mourir()
	elif modele_anime != null:
		# Il recule sous le coup, sans couper ce qu'il est en train de faire (un tir, un lien...).
		modele_anime.jouer_action(modele_anime.description.anim_touche, -1.0, false)


# Il tombe et disparaît ; AppelCompagnon le voit (est_mort) et le fera revenir plus tard.
func _mourir() -> void:
	est_mort = true
	remove_from_group(Ennemi.GROUPE_ALLIES)
	_avant_de_partir()
	statuts.vider()
	collision.set_deferred("disabled", true)
	barre.visible = false
	etiquette.visible = false
	ChiffreDegats.afficher_texte(joueur, "%s est tombé" % _nom(), _couleur())
	var animation := create_tween()
	if modele_anime != null:
		# Son animation de mort (il tombe), un instant couché, puis il disparaît.
		modele_anime.voiler(Color.TRANSPARENT)
		modele_anime.mourir()
		animation.tween_interval(_duree_de_la_chute() + PAUSE_APRES_CHUTE)
	else:
		animation.tween_property(pivot, "rotation:x", -PI * 0.5, 0.4)
		animation.tween_interval(0.4)
	animation.tween_property(pivot, "scale", Vector3.ONE * 0.01, 0.3)
	animation.tween_callback(queue_free)


# La durée (s) de l'animation de mort de son modèle.
func _duree_de_la_chute() -> float:
	var nom := modele_anime.description.anim_mort
	if modele_anime.a_l_animation(nom):
		return modele_anime.lecteur.get_animation(nom).length
	return 0.4


func _vie_max_voulue() -> float:
	return joueur.points_de_vie.maximum * reglages.part_vie * ObjetRenfortInvocations.facteur(joueur)


# Les PV max du héros changent (montée de niveau, objet) : les siens suivent (même part gardée).
func _suivre_la_vie_du_joueur() -> void:
	var voulue := _vie_max_voulue()
	if absf(voulue - vie_max) < 0.5:
		return
	var part := vie / maxf(vie_max, 1.0)
	vie_max = voulue
	vie = vie_max * part
	_mettre_a_jour_barre()


# La force de ses coups : × l'Os du compagnon, × ses statuts (le Lien d'amour : +20 %).
func _force() -> float:
	return ObjetRenfortInvocations.facteur(joueur) * statuts.produit(&"facteur_degats_infliges")


# --- Déplacements ----------------------------------------------------------------------------

func _suivre_le_joueur(delta: float) -> Vector3:
	var place := joueur.global_position + _decalage_suivi()
	var vers_place := place - global_position
	vers_place.y = 0.0
	var distance := vers_place.length()
	if distance > DISTANCE_SUIVI:
		en_route = true
	elif distance < DISTANCE_POINT_ATTEINT:
		en_route = false
	if not en_route:
		_tourner_vers(-joueur.global_transform.basis.z, delta)
		return Vector3.ZERO
	_tourner_vers(vers_place, delta)
	var vitesse := VITESSE_RATTRAPAGE if distance > 5.0 else VITESSE
	return _direction_vers(place, delta) * vitesse * ObjetRenfortInvocations.facteur(joueur)


# Les ennemis qu'on peut toucher à moins de « rayon » m de « centre ».
func _ennemis_autour(centre: Vector3, rayon: float) -> Array[Ennemi]:
	var liste: Array[Ennemi] = []
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi != null and ennemi.peut_etre_touche() \
				and ennemi.global_position.distance_to(centre) <= rayon:
			liste.append(ennemi)
	return liste


# L'ennemi le plus proche de lui (null s'il n'y en a pas).
func _ennemi_le_plus_proche() -> Ennemi:
	var meilleur: Ennemi = null
	var meilleure_distance := INF
	for ennemi in _ennemis_autour(global_position, INF):
		var distance := global_position.distance_to(ennemi.global_position)
		if distance < meilleure_distance:
			meilleur = ennemi
			meilleure_distance = distance
	return meilleur


# Nouvelle salle, ou trop loin du héros (sauf The Loved) : il le rejoint d'un coup.
# Après un changement de salle, il est caché et attend que l'écran se rallume (comme Buddy).
# Vrai pendant l'attente.
func _rejoindre_le_joueur_si_besoin(delta: float) -> bool:
	var salle := get_tree().get_first_node_in_group(Salle.GROUPE)
	if salle != salle_connue:
		salle_connue = salle
		attente_rejoindre = ATTENTE_NOUVELLE_SALLE
		visible = false
		velocity = Vector3.ZERO
		_quand_la_salle_change()
	if attente_rejoindre > 0.0:
		attente_rejoindre -= delta
		if attente_rejoindre > 0.0 or ArriveeBuddy.changement_en_cours(self):
			return true
		_rejoindre()
		return false
	if _se_teleporte_si_trop_loin() \
			and global_position.distance_to(joueur.global_position) > DISTANCE_TELEPORTATION:
		_rejoindre()
	return false


# Crochet : la salle change (chacun arrête ce qu'il faisait).
func _quand_la_salle_change() -> void:
	pass


# Crochet : vrai s'il rejoint le héros d'un coup quand il est trop loin (The Loved : jamais,
# étape 404 ; il marche jusqu'à lui).
func _se_teleporte_si_trop_loin() -> bool:
	return true


func _rejoindre() -> void:
	chemin.clear()
	global_position = _place_pres_du_joueur()
	reset_physics_interpolation()
	visible = true
	_apparaitre()


# Sa place à côté du héros, ramenée sur le sol où l'on marche (pas dans un mur).
func _place_pres_du_joueur() -> Vector3:
	return _au_sol(joueur.global_position + _decalage_suivi())


# Le point du sol où l'on peut marcher le plus proche de « point » (s'il n'est pas trop loin).
func _au_sol(point: Vector3) -> Vector3:
	var carte := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(carte) > 0:
		var proche := NavigationServer3D.map_get_closest_point(carte, point)
		if proche.distance_to(point) < 3.0:
			return proche
	return point


# La direction à prendre pour aller vers « point » en contournant les obstacles (carte de
# navigation de la salle, comme les ennemis ; sans carte : tout droit).
func _direction_vers(point: Vector3, delta: float) -> Vector3:
	var tout_droit := point - global_position
	tout_droit.y = 0.0
	temps_avant_chemin -= delta
	if temps_avant_chemin <= 0.0:
		temps_avant_chemin = INTERVALLE_CHEMIN
		chemin = PackedVector3Array()
		index_chemin = 0
		var carte := get_world_3d().navigation_map
		if NavigationServer3D.map_get_iteration_id(carte) > 0:
			chemin = NavigationServer3D.map_get_path(carte, global_position, point, true)
			index_chemin = 1
	while index_chemin < chemin.size():
		var vers_point := chemin[index_chemin] - global_position
		vers_point.y = 0.0
		if vers_point.length() > DISTANCE_POINT_ATTEINT:
			return vers_point.normalized()
		index_chemin += 1
	return tout_droit.normalized() if tout_droit.length() > 0.05 else Vector3.ZERO


func _tourner_vers(direction: Vector3, delta: float) -> void:
	if Vector2(direction.x, direction.z).length() < 0.01:
		return
	var angle := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, angle, clampf(VITESSE_ROTATION * delta, 0.0, 1.0))


# --- Dessin ----------------------------------------------------------------------------------

func _apparaitre() -> void:
	add_child(CercleApparition.creer(_couleur(), 0.6))


func _mettre_a_jour_visuel(delta: float) -> void:
	if modele_anime != null:
		# Repos, ou déplacement selon sa vitesse (vol pour The Lover, marche ou course pour The Loved).
		modele_anime.mettre_a_jour(delta, Vector2(velocity.x, velocity.z).length())
		modele_anime.voiler(COULEUR_FLASH if temps_flash > 0.0 else Color.TRANSPARENT)
	var voile: Material = _flash() if temps_flash > 0.0 else null
	for forme in formes:
		if forme.material_overlay != voile:
			forme.material_overlay = voile


# Ajoute une forme simple sous « pivot » (style toon : couleur en aplats + contour).
func _ajouter_forme(maillage: Mesh, couleur: Color, place: Vector3, brille: bool = false
) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.albedo_color = couleur
	if brille:
		materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		StyleToon.habiller(materiau)
	var forme := MeshInstance3D.new()
	forme.mesh = maillage
	forme.material_override = materiau
	forme.position = place
	pivot.add_child(forme)
	formes.append(forme)
	return forme


func _mettre_a_jour_barre() -> void:
	if forme_barre == null:
		return
	var part := clampf(vie / maxf(vie_max, 1.0), 0.0, 1.0)
	forme_barre.size.x = LARGEUR_BARRE * part
	# La barre se vide vers la gauche : son centre glisse à gauche.
	forme_barre.center_offset.x = -LARGEUR_BARRE * (1.0 - part) / 2.0


static func _flash() -> StandardMaterial3D:
	if _materiau_flash == null:
		_materiau_flash = StandardMaterial3D.new()
		_materiau_flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materiau_flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiau_flash.albedo_color = Color(1.0, 1.0, 1.0, 0.6)
		GardeMateriaux.garder(_materiau_flash)
	return _materiau_flash


# La fabrique : son corps (modèle ou formes simples), sa forme de collision, son nom, sa barre
# de vie, ses statuts.
func _construire() -> void:
	pivot = Node3D.new()
	add_child(pivot)
	modele_anime = ModeleAnime.creer(pivot, reglages.modele if reglages != null else null)
	if modele_anime == null:
		_construire_corps()
	_construire_effets()
	var taille := _taille_du_corps()
	var forme := CapsuleShape3D.new()
	forme.radius = taille.x
	forme.height = taille.y
	collision = CollisionShape3D.new()
	collision.shape = forme
	collision.position.y = taille.y / 2.0
	add_child(collision)
	_construire_barre()
	statuts = Statuts.new()
	statuts.name = "Statuts"
	statuts.hauteur_textes = _hauteur_barre() + 0.55
	add_child(statuts)
	add_to_group(Ennemi.GROUPE_ALLIES)


func _construire_barre() -> void:
	barre = Node3D.new()
	barre.position.y = _hauteur_barre()
	add_child(barre)
	var fond := MeshInstance3D.new()
	var forme_fond := QuadMesh.new()
	forme_fond.size = Vector2(LARGEUR_BARRE + 0.06, 0.13)
	fond.mesh = forme_fond
	fond.material_override = Buddy._materiau_barre(Color(0.08, 0.06, 0.04, 0.85), 0)
	barre.add_child(fond)
	var remplie := MeshInstance3D.new()
	forme_barre = QuadMesh.new()
	forme_barre.size = Vector2(LARGEUR_BARRE, 0.08)
	remplie.mesh = forme_barre
	remplie.material_override = Buddy._materiau_barre(_couleur(), 1)
	barre.add_child(remplie)
	etiquette = Label3D.new()
	etiquette.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiquette.no_depth_test = true
	etiquette.font_size = 28
	etiquette.outline_size = 8
	etiquette.pixel_size = 0.01
	etiquette.modulate = _couleur()
	etiquette.text = _nom()
	etiquette.position.y = _hauteur_barre() + 0.22
	add_child(etiquette)
