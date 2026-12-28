# maudit.gd
# M le Maudit : un boss qui surgit parfois quand on veut quitter une salle (voir partie.gd).
# Toutes ses attaques portent la Malédiction : chaque coup pose l'ANTI-SOIN sur le joueur
# (aucun soin pendant 4 s). Il garde ses distances et choisit au hasard parmi trois attaques :
# - ZONES MAUDITES : des disques au sol (un sous le joueur, les autres au hasard) qui
#   ralentissent le joueur qui marche dessus, puis explosent 3 s après leur apparition ;
# - RAYON MAUDIT : un rayon continu pendant 3 s, qui suit lentement le joueur (les murs et
#   les piliers l'arrêtent), puis 2 s de repos ;
# - TÉLÉPORTATIONS : 2 à 5 fois de suite, il disparaît et réapparaît ailleurs dans la salle,
#   et lance à chaque fois une boule d'énergie sur le joueur.
# Étape 583 : entre celles-là, trois GRANDES attaques, chacune annoncée par une réplique :
# - LE FESTIN (« À table ! ») : des gueules jaillissent du sol sous le joueur, l'une après l'autre ;
#   la dernière est géante... et si elle attrape M lui-même, il est mordu et reste groggy ;
# - LE BAL DES FAUX (« Dansez ! ») : il disparaît, et ses fantômes traversent la salle un par un en
#   fauchant tout ; le dernier, c'est lui : après, il est essoufflé, c'est le moment de frapper ;
# - L'ÉCLIPSE (« Que la nuit tombe ! ») : la salle s'éteint, une lune noire grossit. Il ne reste que
#   des ronds de lumière, qui s'éteignent un par un : il faut être dans le dernier.
# Et le combat a TROIS ACTES (vie sous les deux tiers, puis sous le tiers) : chaque acte s'ouvre sur
# une éclipse, et tout va plus vite, avec plus de gueules et plus de fantômes.
# Il hérite du boss (Boss) : points de vie, pas interrompu par les coups, apparition...
class_name Maudit
extends Boss

@export_group("Distance")
## Plus près que ça, il recule ; plus loin (ou s'il ne te voit pas), il s'approche.
@export var distance_min_maudit: float = 5.0
@export var distance_max_maudit: float = 10.0

@export_group("Zones maudites")
## L'explosion des zones (dégâts, éléments) ; sa préparation = le temps pour les poser.
@export var attaque_zones: Attaque
@export var nombre_zones: int = 4
@export var rayon_zone: float = 1.6
## Temps (s) entre l'apparition d'une zone et son explosion.
@export var delai_explosion: float = 3.0
## Le statut posé sur le joueur qui marche sur une zone (Entrave : ralenti).
@export var statut_ralenti: Statut
@export var recharge_zones: float = 7.0

@export_group("Rayon maudit")
## Le rayon : « Degats » = dégâts de chaque petit coup ; « Portee » = longueur maximale ;
## « Largeur Rectangle » = largeur ; « Duree Active » = 3 s ; « Duree Recuperation » = 2 s de repos.
@export var attaque_rayon: Attaque
## Temps (s) entre deux petits coups du rayon.
@export var intervalle_rayon: float = 0.25
## Vitesse (degrés par seconde) à laquelle le rayon suit le joueur.
@export var vitesse_rotation_rayon: float = 45.0
@export var recharge_rayon: float = 8.0

@export_group("Téléportations")
## L'attaque « téléportations » (sans dégâts ; sa « Duree Active » doit couvrir toutes les
## téléportations).
@export var attaque_teleportation: Attaque
## La boule d'énergie lancée à chaque téléportation (une attaque à projectile).
@export var attaque_boule: Attaque
@export var teleportations_min: int = 2
@export var teleportations_max: int = 5
## Temps (s) entre deux téléportations.
@export var intervalle_teleportations: float = 0.6
@export var recharge_teleportations: float = 9.0

@export_group("Grandes attaques (étape 583)")
## Temps (s) entre la fin d'une grande attaque et le début de la suivante, à l'acte 1, 2 et 3.
@export var pause_grandes: Array[float] = [6.0, 4.5, 3.0]
## Le Festin : l'attaque de chaque gueule (la géante fait 1,6 fois plus mal), leur nombre par acte.
@export var attaque_festin: Attaque
@export var nombre_gueules: Array[int] = [6, 8, 10]
@export var rayon_gueule: float = 1.5
@export var rayon_geante: float = 3.4
## Temps (s) pour voir le trou avant qu'elle ne morde, puis entre deux gueules, par acte.
@export var delai_gueule: Array[float] = [0.75, 0.66, 0.58]
@export var intervalle_gueules: Array[float] = [0.42, 0.36, 0.3]
## Mordu par sa propre gueule : la part de sa vie qu'il perd, et le temps (s) où il reste groggy.
@export_range(0.0, 0.2) var part_vie_mordu: float = 0.04
@export var duree_mordu: float = 2.5
@export var statut_groggy: Statut
## Le Bal des faux : l'attaque de chaque fantôme (la sienne fait 1,5 fois plus mal).
@export var attaque_bal: Attaque
@export var nombre_fantomes: Array[int] = [5, 7, 9]
@export var delai_fantome: Array[float] = [0.9, 0.8, 0.7]
@export var intervalle_fantomes: Array[float] = [0.55, 0.47, 0.42]
## L'Éclipse : sa frappe, le temps (s) avant que la lune tombe, et le nombre de lumières, par acte.
@export var attaque_eclipse: Attaque
@export var duree_eclipse: Array[float] = [5.2, 4.8, 4.4]
@export var nombre_lumieres: Array[int] = [3, 3, 4]
@export var recharge_eclipse: float = 32.0

var temps_avant_zones: float = 1.5
var temps_avant_rayon: float = 3.0
var temps_avant_teleportations: float = 4.5
# Rayon en cours : le temps avant le prochain petit coup, et sa longueur actuelle.
var temps_avant_coup_rayon: float = 0.0
var longueur_rayon: float = 0.0
var rayon_visuel: MeshInstance3D = null
# Téléportations en cours : combien il en reste, et le temps avant la prochaine.
var teleportations_restantes: int = 0
var temps_avant_teleportation: float = 0.0
# L'acte (1 à 3), et les grandes attaques : la prochaine, ce qu'il reste à faire de celle en cours.
var acte: int = 1
var temps_avant_grande: float = 3.5
var temps_avant_eclipse: float = 18.0
var derniere_grande: Attaque = null
var restantes: int = 0
var temps_avant_suivante: float = 0.0
var angle_bal: float = 0.0
var sortie_du_bal: Vector3 = Vector3.ZERO
var couche_normale: int = 0


func _ready() -> void:
	super()
	# Il luit d'un violet sombre.
	materiau.emission_enabled = true
	materiau.emission = couleur.lightened(0.2)
	materiau.emission_energy_multiplier = 0.4
	couche_normale = collision_layer
	_creer_rayon_visuel()


func _physics_process(delta: float) -> void:
	# Coop : un miroir ne pense pas (ses attaques, invocations, téléportations... viennent du serveur).
	if miroir:
		super(delta)
		return
	temps_avant_zones = maxf(temps_avant_zones - delta, 0.0)
	temps_avant_rayon = maxf(temps_avant_rayon - delta, 0.0)
	temps_avant_teleportations = maxf(temps_avant_teleportations - delta, 0.0)
	temps_avant_grande = maxf(temps_avant_grande - delta, 0.0)
	temps_avant_eclipse = maxf(temps_avant_eclipse - delta, 0.0)
	_changer_d_acte()
	super(delta)
	_mettre_a_jour_rayon(delta)
	_mettre_a_jour_teleportations(delta)
	_mettre_a_jour_festin(delta)
	_mettre_a_jour_bal(delta)


# Il garde ses distances (comme l'archer) au lieu de foncer sur le joueur.
func _poursuivre(delta: float) -> Vector3:
	if cible == null:
		return Vector3.ZERO
	var vers_cible := cible.global_position - global_position
	vers_cible.y = 0.0
	var distance := vers_cible.length()
	_tourner_vers_cible(delta)
	var choix := _choisir_attaque(distance)
	if choix != null:
		attaque_en_cours = choix
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	if distance < distance_min_maudit:
		return _direction_de_fuite(cible.global_position) * vitesse
	if distance > distance_max_maudit or not _voit_la_cible():
		return direction_vers(cible.global_position, delta) * vitesse
	return Vector3.ZERO


# Une attaque prête, tirée au hasard (le rayon seulement s'il te voit et que tu es à portée).
func _choisir_attaque(distance: float) -> Attaque:
	var grande := _choisir_une_grande()
	if grande != null:
		return grande
	var possibles: Array[Attaque] = []
	if attaque_zones != null and temps_avant_zones <= 0.0:
		possibles.append(attaque_zones)
	var a_portee := attaque_rayon != null and distance <= attaque_rayon.portee
	if a_portee and temps_avant_rayon <= 0.0 and _voit_la_cible():
		possibles.append(attaque_rayon)
	var peut_teleporter := attaque_teleportation != null and attaque_boule != null
	if peut_teleporter and temps_avant_teleportations <= 0.0:
		possibles.append(attaque_teleportation)
	if possibles.is_empty():
		return null
	var choix := possibles.pick_random() as Attaque
	if choix == attaque_zones:
		temps_avant_zones = recharge_zones
	elif choix == attaque_rayon:
		temps_avant_rayon = recharge_rayon
	else:
		temps_avant_teleportations = recharge_teleportations
	return choix


func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_zones:
		_poser_zones()
	elif attaque_en_cours == attaque_rayon:
		temps_avant_coup_rayon = 0.0
	elif attaque_en_cours == attaque_teleportation:
		teleportations_restantes = randi_range(teleportations_min, teleportations_max)
		temps_avant_teleportation = 0.0
	elif attaque_en_cours == attaque_festin:
		restantes = nombre_gueules[acte - 1]
		temps_avant_suivante = 0.0
	elif attaque_en_cours == attaque_bal:
		_disparaitre_pour_le_bal()
	elif attaque_en_cours == attaque_eclipse:
		_lever_la_lune()
	else:
		super()


# Aucun coup au corps à corps : ses attaques passent par les zones, le rayon et les boules.
func _toucher_les_cibles() -> void:
	pass


# Une zone sous le joueur, les autres au hasard dans la salle.
func _poser_zones() -> void:
	var limites := Salle.limites_du_sol(self, rayon_zone)
	for i in nombre_zones:
		var place := global_position
		if i == 0 and cible != null:
			place = cible.global_position
		elif limites.has_area():
			place = Vector3(
				randf_range(limites.position.x, limites.end.x), 0.0,
				randf_range(limites.position.y, limites.end.y)
			)
		var zone := ZoneMaudite.new()
		zone.attaque = attaque_zones
		zone.source = self
		zone.statut_ralenti = statut_ralenti
		zone.rayon = rayon_zone
		zone.delai = delai_explosion
		zone.couleur = attaque_zones.couleur
		get_parent().add_child(zone)
		zone.global_position = Vector3(place.x, 0.0, place.z)


# --- Le rayon --------------------------------------------------------------------------

func _creer_rayon_visuel() -> void:
	var forme := BoxMesh.new()
	forme.size = Vector3(0.4, 0.4, 1.0)
	var materiau_rayon := StandardMaterial3D.new()
	materiau_rayon.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_rayon.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var couleur_rayon := attaque_rayon.couleur if attaque_rayon != null else couleur
	materiau_rayon.albedo_color = Color(couleur_rayon.lightened(0.3), 0.75)
	rayon_visuel = MeshInstance3D.new()
	rayon_visuel.mesh = forme
	rayon_visuel.material_override = materiau_rayon
	rayon_visuel.visible = false
	add_child(rayon_visuel)


func _rayon_actif() -> bool:
	return attaque_rayon != null and attaque_en_cours == attaque_rayon and etat == Etat.ACTIVE


# Pendant le rayon : il se tourne lentement vers le joueur, le rayon s'arrête au premier
# mur ou pilier, et touche le joueur à petits coups réguliers.
func _mettre_a_jour_rayon(delta: float) -> void:
	if not _rayon_actif():
		rayon_visuel.visible = false
		return
	if cible != null:
		var vers_cible := cible.global_position - global_position
		var angle_voulu := atan2(-vers_cible.x, -vers_cible.z)
		rotation.y = rotate_toward(rotation.y, angle_voulu, deg_to_rad(vitesse_rotation_rayon) * delta)
	longueur_rayon = _longueur_libre(attaque_rayon.portee)
	rayon_visuel.visible = true
	rayon_visuel.scale = Vector3(1.0, 1.0, longueur_rayon)
	rayon_visuel.position = Vector3(0.0, 1.2, -longueur_rayon / 2.0)
	temps_avant_coup_rayon -= delta
	if temps_avant_coup_rayon > 0.0:
		return
	temps_avant_coup_rayon = intervalle_rayon
	if cible != null and _cible_dans_le_rayon():
		cible.call("recevoir_coup", attaque_rayon.creer_coup(self, direction_regard()))


# La longueur du rayon devant lui, jusqu'au premier mur ou pilier (au plus « portee »).
func _longueur_libre(portee: float) -> float:
	var depart := global_position + Vector3(0.0, 1.2, 0.0)
	var requete := PhysicsRayQueryParameters3D.create(depart, depart + direction_regard() * portee)
	# Les personnages ne l'arrêtent pas : on ne garde que les corps immobiles.
	var ignores: Array[RID] = [get_rid()]
	for essai in 4:
		requete.exclude = ignores
		var resultat := get_world_3d().direct_space_state.intersect_ray(requete)
		if resultat.is_empty():
			return portee
		if resultat["collider"] is StaticBody3D:
			return depart.distance_to(resultat["position"])
		ignores.append(resultat["rid"])
	return portee


# Le joueur est-il dans le rayon ? (devant lui, assez près, et pas trop sur le côté)
func _cible_dans_le_rayon() -> bool:
	var vers_cible := cible.global_position - global_position
	vers_cible.y = 0.0
	var direction := direction_regard()
	var le_long := vers_cible.dot(direction)
	var de_cote := (vers_cible - direction * le_long).length()
	var demi_largeur := attaque_rayon.largeur_rectangle / 2.0 + 0.4
	return le_long > 0.0 and le_long <= longueur_rayon and de_cote <= demi_largeur


# --- Les téléportations -----------------------------------------------------------------

func _mettre_a_jour_teleportations(delta: float) -> void:
	if attaque_en_cours != attaque_teleportation or etat != Etat.ACTIVE:
		return
	temps_avant_teleportation -= delta
	if temps_avant_teleportation > 0.0:
		return
	if teleportations_restantes <= 0:
		_changer_etat(Etat.RECUPERATION)
		return
	teleportations_restantes -= 1
	temps_avant_teleportation = intervalle_teleportations
	_se_teleporter()
	_lancer_boule()


func _se_teleporter() -> void:
	var arrivee := _point_de_teleportation()
	_eclair(global_position)
	global_position = Vector3(arrivee.x, global_position.y, arrivee.z)
	reset_physics_interpolation()
	_eclair(global_position)
	if cible != null:
		_regarder_vers(cible.global_position - global_position)


# Un point au hasard dans la salle, sur la carte de navigation, ni trop près ni trop
# loin du joueur (on essaie plusieurs fois ; sinon il reste où il est).
func _point_de_teleportation() -> Vector3:
	var limites := Salle.limites_du_sol(self, 1.2)
	if not limites.has_area():
		return global_position
	var carte := get_world_3d().navigation_map
	var avec_carte := not NavigationServer3D.map_get_regions(carte).is_empty()
	for essai in 12:
		var point := Vector3(
			randf_range(limites.position.x, limites.end.x), 0.0,
			randf_range(limites.position.y, limites.end.y)
		)
		if avec_carte:
			point = NavigationServer3D.map_get_closest_point(carte, point)
		if cible == null:
			return point
		var distance := Vector2(point.x - cible.global_position.x, point.z - cible.global_position.z)
		if distance.length() >= 4.0 and distance.length() <= 12.0:
			return point
	return global_position


# Un éclair violet au sol, là où il disparaît et là où il réapparaît.
func _eclair(position_eclair: Vector3) -> void:
	var cercle := CercleApparition.creer(couleur.lightened(0.3), 0.25)
	get_parent().add_child(cercle)
	cercle.global_position = Vector3(position_eclair.x, 0.03, position_eclair.z)


# Une boule d'énergie droit sur le joueur.
func _lancer_boule() -> void:
	if cible == null or attaque_boule.scene_projectile == null:
		return
	var direction := cible.global_position - global_position
	direction.y = 0.0
	direction = direction.normalized()
	var boule := attaque_boule.scene_projectile.instantiate() as Projectile
	boule.attaque = attaque_boule
	boule.source = self
	boule.direction = direction
	boule.groupe_cibles = GROUPE_CIBLES
	get_parent().add_child(boule)
	boule.global_position = global_position + Vector3(0.0, 1.3, 0.0) + direction * 0.9
	boule.reset_physics_interpolation()


# Le rond au sol (VisuelArc) seulement pour le rayon : on voit le couloir qu'il va balayer.
func _mettre_a_jour_visuel() -> void:
	super()
	if attaque_en_cours != attaque_rayon:
		visuel_arc.cacher()
	if modele_anime != null:
		# Pendant son bal, son modèle attend sous le sol : on ne voit que ses fantômes. Pendant
		# l'éclipse, il flotte.
		var hauteur := -30.0 if est_au_bal() else 0.0
		if attaque_en_cours == attaque_eclipse and etat == Etat.ACTIVE:
			hauteur = minf(temps_dans_etat * 1.6, 1.0) + 0.12 * sin(temps_dans_etat * 3.0)
		modele_anime.position.y = hauteur


# --- Les trois actes et les grandes attaques (étape 583) ----------------------------------

# Sa vie passe sous les deux tiers, puis sous le tiers : l'acte suivant commence.
func _changer_d_acte() -> void:
	var part := points_de_vie.actuels / maxf(points_de_vie.maximum, 1.0)
	var voulu := 1 if part > 0.66 else (2 if part > 0.33 else 3)
	if voulu <= acte or etat != Etat.POURSUITE or temps_apparition > 0.0:
		return
	acte = voulu
	vitesse *= 1.15
	intervalle_teleportations *= 0.82
	temps_avant_grande = 1.2
	temps_avant_eclipse = 0.0
	_eclair(global_position)
	Ressenti.secouer(0.6)
	TexteEcran.titre(self, "ACTE II" if acte == 2 else "ACTE III",
		"Le public retient son souffle" if acte == 2 else "Personne ne quitte la salle",
		couleur_entree, 0.8, 0.26)


# La prochaine grande attaque, si c'est le moment : l'éclipse d'abord, sinon pas deux fois la même.
func _choisir_une_grande() -> Attaque:
	if temps_avant_grande > 0.0 or attaque_festin == null or attaque_bal == null:
		return null
	var choix := attaque_festin if derniere_grande != attaque_festin else attaque_bal
	if attaque_eclipse != null and temps_avant_eclipse <= 0.0:
		choix = attaque_eclipse
		temps_avant_eclipse = recharge_eclipse
	else:
		if derniere_grande == null and randf() < 0.5:
			choix = attaque_bal
		derniere_grande = choix
	# (Le compte repart quand elle finit : voir _changer_etat.)
	temps_avant_grande = pause_grandes[acte - 1]
	var repliques := {attaque_festin: "À table !", attaque_bal: "Dansez !",
		attaque_eclipse: "Que la nuit tombe !"}
	var hud := get_tree().get_first_node_in_group(&"hud") as Hud
	if hud != null:
		hud.annoncer("« %s »" % str(repliques[choix]), couleur_entree)
	if choix == attaque_eclipse:
		_aller_au_centre()
	return choix


func _est_une_grande(attaque: Attaque) -> bool:
	return attaque != null and (attaque == attaque_festin or attaque == attaque_bal
		or attaque == attaque_eclipse)


## Est-il en train de danser avec ses fantômes ? (On ne le voit pas, on ne peut pas le toucher.)
func est_au_bal() -> bool:
	return attaque_bal != null and attaque_en_cours == attaque_bal and etat == Etat.ACTIVE


func peut_etre_touche() -> bool:
	return super() and not est_au_bal()


func recevoir_coup(coup: Coup) -> void:
	if not est_au_bal():
		super(coup)


# La fin d'une grande attaque (normale, ou coupée : étourdi, brisé, vaincu) : il redevient solide,
# et ce qui n'a pas encore frappé s'éteint s'il a été arrêté.
func _changer_etat(nouvel_etat: Etat) -> void:
	var grande_finie := etat == Etat.ACTIVE and nouvel_etat != Etat.ACTIVE \
		and _est_une_grande(attaque_en_cours)
	if grande_finie:
		temps_avant_grande = pause_grandes[acte - 1]
		collision_layer = couche_normale
		restantes = 0
		if modele_anime != null:
			modele_anime.position.y = 0.0
		if nouvel_etat != Etat.RECUPERATION:
			_arreter_ses_effets()
	super(nouvel_etat)


func _arreter_ses_effets() -> void:
	for effet in get_tree().get_nodes_in_group(GROUPE_EFFETS):
		if effet.get("source") == self and effet.has_method("annuler"):
			effet.call("annuler")


func _attaque_plus_forte(attaque: Attaque, facteur: float) -> Attaque:
	var copie := attaque.copier()
	copie.degats *= facteur
	return copie


# --- Le Festin -----------------------------------------------------------------------------

func _mettre_a_jour_festin(delta: float) -> void:
	if attaque_en_cours != attaque_festin or etat != Etat.ACTIVE:
		return
	temps_avant_suivante -= delta
	if temps_avant_suivante > 0.0:
		return
	if restantes <= 0:
		_changer_etat(Etat.RECUPERATION)
		return
	restantes -= 1
	var geante := restantes == 0
	var delai := delai_gueule[acte - 1] * (1.6 if geante else 1.0)
	temps_avant_suivante = delai + 0.3 if geante else intervalle_gueules[acte - 1]
	if restantes == 1:
		temps_avant_suivante += 0.35
	_ouvrir_une_gueule(geante, delai)


# Une sur deux s'ouvre là où le joueur VA : courir tout droit ne suffit pas.
func _ouvrir_une_gueule(geante: bool, delai: float) -> void:
	var lieu := cible.global_position if cible != null else global_position
	var marcheur := cible as CharacterBody3D
	if marcheur != null and not geante and restantes % 2 == 1:
		lieu += Vector3(marcheur.velocity.x, 0.0, marcheur.velocity.z).limit_length(7.0) * delai * 0.8
	lieu = Salle.garder_sur_le_sol(self, lieu)
	var gueule := GueuleMaudite.new()
	gueule.source = self
	gueule.attaque = _attaque_plus_forte(attaque_festin, 1.6) if geante else attaque_festin
	gueule.geante = geante
	gueule.rayon = rayon_geante if geante else rayon_gueule
	gueule.delai = delai
	gueule.position = Vector3(lieu.x, 0.04, lieu.z)
	gueule.top_level = true
	get_parent().add_child(gueule)


## Sa propre gueule géante l'a attrapé (GueuleMaudite) : il souffre, et reste groggy.
func mordu() -> void:
	if etat == Etat.MORT or est_au_bal():
		return
	var degats := points_de_vie.maximum * part_vie_mordu
	ChiffreDegats.afficher(self, degats, couleur_entree, true)
	statuts.appliquer(statut_groggy, null, null, 1, duree_mordu - statut_groggy.duree)
	points_de_vie.subir_degats(degats, 2.0)


# --- Le Bal des faux -----------------------------------------------------------------------

func _disparaitre_pour_le_bal() -> void:
	restantes = nombre_fantomes[acte - 1]
	temps_avant_suivante = 0.35
	angle_bal = randf() * TAU
	sortie_du_bal = global_position
	# On passe à travers lui : il n'est plus vraiment là.
	collision_layer = 0
	_eclair(global_position)


func _mettre_a_jour_bal(delta: float) -> void:
	if not est_au_bal():
		return
	temps_avant_suivante -= delta
	if temps_avant_suivante > 0.0:
		return
	if restantes <= 0:
		_revenir_du_bal()
		return
	restantes -= 1
	var dernier := restantes == 0
	var delai := delai_fantome[acte - 1] * (1.25 if dernier else 1.0)
	temps_avant_suivante = delai + FaucheMaudite.DUREE_TRAIT if dernier \
		else intervalle_fantomes[acte - 1] + (0.3 if restantes == 1 else 0.0)
	# (L'angle d'or : deux fantômes de suite ne viennent jamais du même côté.)
	angle_bal += TAU * 0.382
	var sortie := _envoyer_un_fantome(angle_bal, delai, dernier)
	# Au dernier acte, ils viennent par deux, en croix.
	if acte == 3 and not dernier and restantes % 2 == 0:
		_envoyer_un_fantome(angle_bal + PI / 2.0, delai, false)
	if dernier:
		sortie_du_bal = sortie


# Un couloir qui traverse le joueur, d'un bord du sol à l'autre. Renvoie où il finit.
func _envoyer_un_fantome(angle: float, delai: float, dernier: bool) -> Vector3:
	var milieu := cible.global_position if cible != null else global_position
	var sens := Vector3(-sin(angle), 0.0, -cos(angle))
	var depart := _bord_du_sol(milieu, -sens)
	var arrivee := _bord_du_sol(milieu, sens)
	var fauche := FaucheMaudite.new()
	fauche.source = self
	fauche.attaque = _attaque_plus_forte(attaque_bal, 1.5) if dernier else attaque_bal
	fauche.delai = delai
	fauche.angle = angle
	fauche.largeur = 2.7 if dernier else 1.8
	fauche.longueur = maxf(depart.distance_to(arrivee), 4.0)
	fauche.position = Vector3(depart.x, 0.04, depart.z)
	fauche.top_level = true
	get_parent().add_child(fauche)
	return arrivee


# En marchant dans ce sens, le dernier point qui est encore sur le sol (9 m au plus).
func _bord_du_sol(depuis: Vector3, sens: Vector3) -> Vector3:
	var rectangles := Salle.rectangles_du_sol(self)
	var point := Vector3(depuis.x, 0.0, depuis.z)
	for pas in 18:
		var suivant := point + sens * 0.5
		var dedans := rectangles.is_empty()
		for rectangle in rectangles:
			dedans = dedans or rectangle.grow(-0.5).has_point(Vector2(suivant.x, suivant.z))
		if not dedans:
			break
		point = suivant
	return point


# C'était lui, le dernier : il réapparaît au bout de sa course, essoufflé.
func _revenir_du_bal() -> void:
	var carte := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		sortie_du_bal = NavigationServer3D.map_get_closest_point(carte, sortie_du_bal)
	global_position = Vector3(sortie_du_bal.x, global_position.y, sortie_du_bal.z)
	reset_physics_interpolation()
	_eclair(global_position)
	if cible != null:
		_regarder_vers(cible.global_position - global_position)
	_changer_etat(Etat.RECUPERATION)


# --- L'Éclipse -----------------------------------------------------------------------------

# Il se place au milieu de la salle, au centre de la scène.
func _aller_au_centre() -> void:
	var sol := Salle.limites_du_sol(self, 1.5)
	if not sol.has_area():
		return
	var milieu := Vector3(sol.get_center().x, 0.0, sol.get_center().y)
	var carte := get_world_3d().navigation_map
	if not NavigationServer3D.map_get_regions(carte).is_empty():
		milieu = NavigationServer3D.map_get_closest_point(carte, milieu)
	_eclair(global_position)
	global_position = Vector3(milieu.x, global_position.y, milieu.z)
	reset_physics_interpolation()
	_eclair(global_position)


func _lever_la_lune() -> void:
	var eclipse := EclipseMaudite.new()
	eclipse.source = self
	eclipse.attaque = attaque_eclipse
	eclipse.delai = duree_eclipse[acte - 1]
	eclipse.lumieres = _choisir_les_lumieres(nombre_lumieres[acte - 1])
	eclipse.position = Vector3(global_position.x, 0.04, global_position.z)
	eclipse.top_level = true
	get_parent().add_child(eclipse)
	if modele_anime != null:
		modele_anime.lever_les_bras(eclipse.delai)


# Des places tout autour de lui, sur le sol où on peut marcher, dans le désordre : rien ne dit
# laquelle restera allumée.
func _choisir_les_lumieres(nombre: int) -> PackedVector3Array:
	var lumieres := PackedVector3Array()
	var carte := get_world_3d().navigation_map
	var avec_carte := not NavigationServer3D.map_get_regions(carte).is_empty()
	var angle := randf() * TAU
	for i in nombre:
		var sens := Vector3.FORWARD.rotated(Vector3.UP, angle + TAU * i / nombre + randf() * 0.5)
		var place := Salle.garder_sur_le_sol(self, global_position + sens * randf_range(4.2, 6.0))
		if avec_carte:
			place = NavigationServer3D.map_get_closest_point(carte, place)
		lumieres.append(Vector3(place.x, 0.0, place.z))
	for i in range(nombre - 1, 0, -1):
		var autre := randi_range(0, i)
		var gardee := lumieres[i]
		lumieres[i] = lumieres[autre]
		lumieres[autre] = gardee
	return lumieres
