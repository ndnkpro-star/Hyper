# ame_soeur.gd
# ÂME SŒUR (sort neutre, étape 289) : une magicienne alliée invoquée par le sort Âme sœur
# (InvocationAmeSoeur). Comme Buddy, c'est un corps (CharacterBody3D) ajouté au joueur, en
# « top_level » : elle le suit de salle en salle, jusqu'à sa mort.
# - Ses PV : 50 % des PV max du héros (× l'Os du compagnon : c'est une invocation).
# - Elle frappe À DISTANCE avec un combo de 4 coups neutres (des traits lumineux) ; le niveau du
#   sort débloque 2, 3 puis 4 coups. Elle suit la VITESSE D'ATTAQUE du héros.
# - Étape 292 : elle garde ses distances (elle recule quand un ennemi la serre de près) et
#   ESQUIVE les attaques (EsquiveAme) : son sort de déplacement la TÉLÉPORTE à 5 m (toutes les
#   6 s) ; sinon, elle s'écarte en courant.
# - Niveau 2 : sort Bouclier (BouclierAme) quand elle ou le héros a 50 % de ses PV ou moins.
# - Niveau 3 : une Météorite (MeteoriteAme) toutes les « recharge_meteorite » secondes ; et
#   (étape 293) deux SANCTUAIRES (SanctuaireAme) toutes les 20 s, où l'on ne perd pas de vie.
# Les ennemis peuvent la viser et la frapper (groupe des alliés, comme Buddy).
# Ses réglages (combo, coups débloqués, bouclier, météorite) sont dans la scène du sort.
class_name AmeSoeur
extends CharacterBody3D

enum Etat { SUIVRE, PREPARATION, RECUPERATION }

const NOM_NOEUD: String = "AmeSoeur"
const COULEUR: Color = Color(0.85, 0.6, 1.0)
const COULEUR_DEGATS_RECUS: Color = Color(1.0, 0.45, 0.4)
const FICHE: DescriptionModele = preload("res://donnees/modeles/ame_soeur.tres")
const SCENE_APPARITION: PackedScene = preload(
	"res://acteurs/effets/sorts/apparition_ame_soeur.tscn")
## Sa place à côté du héros (de l'autre côté que Buddy).
const DECALAGE_SUIVI: Vector3 = Vector3(-1.3, 0.0, 0.9)
const DISTANCE_SUIVI: float = 1.8
const DISTANCE_POINT_ATTEINT: float = 0.4
## Elle attaque les ennemis à moins de cette distance (m) du héros.
const RAYON_CHASSE: float = 11.0
## Elle tire d'aussi loin (m).
const PORTEE_TIR: float = 8.0
## Étape 292 : sa TÉLÉPORTATION (sort de déplacement) : un saut de cette distance (m)...
const DISTANCE_SAUT: float = 5.0
## ... au plus toutes les RECHARGE_SAUT secondes.
const RECHARGE_SAUT: float = 6.0
## Directions essayées pour le saut (en radians autour de la direction voulue), si un mur
## barre la première ; et l'écart (m) toléré entre le point voulu et le sol où l'on marche.
const ANGLES_SAUT: Array[float] = [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]
const ECART_SAUT_MAX: float = 1.0
## Sans téléportation prête, elle esquive en courant de côté : vitesse (m/s) et durée (s).
const VITESSE_ESQUIVE: float = 8.5
const DUREE_ESQUIVE: float = 0.35
## Un ennemi plus proche que ça (m) : elle se téléporte loin de lui (si c'est prêt).
const DISTANCE_COLLEE: float = 2.2
## Elle recule au plus ce temps (s) avant de tirer quand même (coincée contre un mur...).
const RECUL_MAX: float = 1.5
const VITESSE: float = 6.0
const VITESSE_RATTRAPAGE: float = 9.5
const VITESSE_ROTATION: float = 14.0
const DISTANCE_TELEPORTATION: float = 18.0
const ATTENTE_NOUVELLE_SALLE: float = 0.3
const PAUSE_APRES_COMBO: float = 0.8
const INTERVALLE_CHEMIN: float = 0.3
const DUREE_FLASH: float = 0.12
const HAUTEUR_TIR: float = 1.1
const HAUTEUR_BARRE: float = 1.75
const LARGEUR_BARRE: float = 0.8
## Part des PV max du héros.
const PART_VIE: float = 0.5
## Elle lance le Bouclier quand elle ou le héros a cette part de ses PV, ou moins.
const SEUIL_BOUCLIER: float = 0.5
## Taille des projectiles qui explosent (le 4e coup : une grosse orbe).
const TAILLE_ORBE: float = 1.8
## Temps (s) avant sa première météorite.
const PREMIERE_METEORITE: float = 3.0
## Distance (m) jusqu'où elle choisit la cible d'une météorite (autour du héros).
const PORTEE_METEORITE: float = 12.0

var joueur: Joueur
var reglages: InvocationAmeSoeur
var etat: Etat = Etat.SUIVRE
var temps_dans_etat: float = 0.0
var cible: Ennemi = null
var numero_coup: int = 0
var attaque_en_cours: Attaque = null
var pause_restante: float = 0.0
var en_route: bool = false
var vie_max: float = 50.0
var vie: float = 50.0
var est_morte: bool = false
var temps_flash: float = 0.0
var avant_bouclier: float = 0.0
var avant_meteorite: float = PREMIERE_METEORITE
var avant_sanctuaires: float = 0.0
var avant_saut: float = 1.0
var esquive_restante: float = 0.0
var sens_esquive := Vector3.ZERO
var temps_recul: float = 0.0
var salle_connue: Node = null
var attente_rejoindre: float = 0.0
var chemin := PackedVector3Array()
var index_chemin: int = 0
var temps_avant_chemin: float = 0.0
var modele_anime: ModeleAnime = null
var pivot: Node3D
var collision: CollisionShape3D
var forme_barre: QuadMesh
var barre: Node3D
var etiquette: Label3D
var statuts: Statuts


# L'invoque à côté du joueur, avec les réglages du sort.
static func invoquer(le_joueur: Joueur, ses_reglages: InvocationAmeSoeur) -> AmeSoeur:
	var ame := AmeSoeur.new()
	ame.name = NOM_NOEUD
	ame.joueur = le_joueur
	ame.reglages = ses_reglages
	ame.top_level = true
	le_joueur.add_child(ame)
	return ame


func _ready() -> void:
	_construire()
	# Elle ne pousse pas le héros, et le héros ne la pousse pas.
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
	if est_morte or not is_instance_valid(joueur) or reglages == null:
		return
	temps_flash = maxf(temps_flash - delta, 0.0)
	_suivre_la_vie_du_joueur()
	if _rejoindre_le_joueur_si_besoin(delta):
		return
	_verifier_bouclier(delta)
	_verifier_meteorite(delta)
	_verifier_sanctuaires(delta)
	var esquive := _esquiver(delta)
	var vitesse_voulue := Vector3.ZERO
	match etat:
		Etat.SUIVRE:
			if esquive == Vector3.ZERO:
				vitesse_voulue = _se_deplacer(delta)
		Etat.PREPARATION:
			temps_dans_etat += delta * _rythme()
			_viser(delta)
			if temps_dans_etat >= attaque_en_cours.duree_preparation:
				_tirer()
				_changer_etat(Etat.RECUPERATION)
		Etat.RECUPERATION:
			temps_dans_etat += delta * _rythme()
			if temps_dans_etat >= attaque_en_cours.duree_active + attaque_en_cours.duree_recuperation:
				_coup_suivant()
	if esquive != Vector3.ZERO:
		vitesse_voulue = esquive
	velocity.x = vitesse_voulue.x
	velocity.z = vitesse_voulue.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	SolMouvant.transporter(self, delta)
	_mettre_a_jour_visuel(delta)


# --- Coups reçus -------------------------------------------------------------------------

# Appelée par une attaque ennemie qui la touche (comme pour le joueur).
func recevoir_coup(coup: Coup) -> void:
	if est_morte or SanctuaireAme.protege(self):
		return
	if BouclierAme.absorber(self, statuts):
		return
	var degats := coup.degats
	# Les ennemis frappent plus fort au fil de la partie (comme contre le joueur).
	if is_instance_valid(coup.source) and coup.source is Ennemi:
		var ennemi := coup.source as Ennemi
		degats *= ennemi.multiplicateur_degats * ennemi.facteur_degats
	_subir(degats)


func subir_degats_statut(montant: float, _statut: Statut, _source: Node3D) -> void:
	if not est_morte and not SanctuaireAme.protege(self):
		_subir(montant)


func peut_etre_touche() -> bool:
	return not est_morte


# Elle regagne des PV (le Lien d'amour de The Lover, la zone de soin de The Loved : étape 402).
func soigner(montant: float) -> void:
	if est_morte or montant <= 0.0:
		return
	vie = minf(vie + montant, vie_max)
	_mettre_a_jour_barre()


func _subir(degats: float) -> void:
	if degats <= 0.0:
		return
	vie = maxf(vie - degats, 0.0)
	temps_flash = DUREE_FLASH
	ChiffreDegats.afficher(self, degats, COULEUR_DEGATS_RECUS)
	_mettre_a_jour_barre()
	if vie <= 0.0:
		_mourir()


# Elle tombe, puis disparaît. Le sort le voit (est_morte) : sa recharge démarre.
func _mourir() -> void:
	est_morte = true
	remove_from_group(Ennemi.GROUPE_ALLIES)
	cible = null
	statuts.vider()
	collision.set_deferred("disabled", true)
	barre.visible = false
	etiquette.visible = false
	ChiffreDegats.afficher_texte(joueur, "Âme sœur est tombée", COULEUR)
	var animation := create_tween()
	if modele_anime != null:
		modele_anime.voiler(Color.TRANSPARENT)
		modele_anime.mourir()
		animation.tween_interval(0.8)
	animation.tween_property(pivot, "scale", Vector3.ONE * 0.01, 0.3)
	animation.tween_callback(queue_free)


# Le sort s'arrête sans qu'elle meure (le joueur a changé de sort) : elle s'en va.
func renvoyer() -> void:
	if est_morte:
		return
	est_morte = true
	remove_from_group(Ennemi.GROUPE_ALLIES)
	EffetPonctuel.creer(
		LanceurSort.SCENE_ECLAT_LANCER, joueur.get_parent(), global_position, 1.0, COULEUR
	)
	queue_free()


# --- Vie -------------------------------------------------------------------------------------

func _vie_max_voulue() -> float:
	return joueur.points_de_vie.maximum * PART_VIE * ObjetRenfortInvocations.facteur(joueur)


# Les PV max du héros changent (montée de niveau, objet) : les siens suivent (même part gardée).
func _suivre_la_vie_du_joueur() -> void:
	var voulue := _vie_max_voulue()
	if absf(voulue - vie_max) < 0.5:
		return
	var part := vie / maxf(vie_max, 1.0)
	vie_max = voulue
	vie = vie_max * part
	_mettre_a_jour_barre()


# Son rythme d'attaque : celui du héros (statuts, objets...), × l'Os du compagnon.
func _rythme() -> float:
	return maxf(joueur.facteur_vitesse_attaque, 0.1) * ObjetRenfortInvocations.facteur(joueur)


# La force de ses coups (× l'Os du compagnon, × ses statuts : le Lien d'amour, +20 %).
func _force() -> float:
	return ObjetRenfortInvocations.facteur(joueur) * statuts.produit(&"facteur_degats_infliges")


# --- Déplacements --------------------------------------------------------------------------

# Hors combat, elle suit le héros ; s'il y a un ennemi près de lui, elle s'en approche
# jusqu'à portée de tir, puis tire.
func _se_deplacer(delta: float) -> Vector3:
	pause_restante = maxf(pause_restante - delta * _rythme(), 0.0)
	if not _cible_valable(cible):
		cible = _chercher_cible()
		numero_coup = 0
	if cible == null or joueur.est_mort:
		temps_recul = 0.0
		return _suivre_le_joueur(delta)
	var vers_cible := cible.global_position - global_position
	vers_cible.y = 0.0
	_tourner_vers(vers_cible, delta)
	var distance := vers_cible.length()
	var vitesse := VITESSE * ObjetRenfortInvocations.facteur(joueur)
	# Étape 292 : elle tire de loin. Un ennemi la serre de trop près : elle recule d'abord
	# (ou se téléporte loin de lui s'il est collé à elle), puis elle tire.
	var trop_pres := EsquiveAme.ennemi_trop_pres(self)
	if trop_pres == null:
		temps_recul = 0.0
	elif temps_recul < RECUL_MAX:
		temps_recul += delta
		var loin := global_position - trop_pres.global_position
		loin.y = 0.0
		if loin.length() < DISTANCE_COLLEE and avant_saut <= 0.0 \
				and _se_teleporter(loin.normalized() if loin.length() > 0.01 else Vector3.BACK):
			return Vector3.ZERO
		return _direction_vers(EsquiveAme.point_de_recul(self, trop_pres), delta) * vitesse
	if pause_restante <= 0.0 and distance <= PORTEE_TIR:
		_commencer_coup()
		return Vector3.ZERO
	if distance <= PORTEE_TIR:
		return Vector3.ZERO
	return _direction_vers(cible.global_position, delta) * vitesse


func _suivre_le_joueur(delta: float) -> Vector3:
	var place := joueur.global_position + DECALAGE_SUIVI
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


func _cible_valable(ennemi: Variant) -> bool:  # (Variant : la cible peut être déjà libérée.)
	if not is_instance_valid(ennemi) or not (ennemi as Node).is_in_group(&"ennemis"):
		return false
	if not (ennemi as Ennemi).peut_etre_touche():
		return false
	return (ennemi as Ennemi).global_position.distance_to(joueur.global_position) <= RAYON_CHASSE + 2.0


# L'ennemi le plus proche d'elle, parmi ceux qui sont près du héros (null s'il n'y en a pas).
func _chercher_cible() -> Ennemi:
	var meilleure: Ennemi = null
	var meilleure_distance := INF
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		if ennemi.global_position.distance_to(joueur.global_position) > RAYON_CHASSE:
			continue
		var distance := global_position.distance_to(ennemi.global_position)
		if distance < meilleure_distance:
			meilleure = ennemi
			meilleure_distance = distance
	return meilleure


# Nouvelle salle, ou trop loin du héros : elle le rejoint d'un coup. Après un changement de
# salle, elle est cachée et attend que l'écran se rallume (comme Buddy). Vrai pendant l'attente.
func _rejoindre_le_joueur_si_besoin(delta: float) -> bool:
	var salle := get_tree().get_first_node_in_group(Salle.GROUPE)
	if salle != salle_connue:
		salle_connue = salle
		attente_rejoindre = ATTENTE_NOUVELLE_SALLE
		cible = null
		visible = false
		velocity = Vector3.ZERO
	if attente_rejoindre > 0.0:
		attente_rejoindre -= delta
		if attente_rejoindre > 0.0 or ArriveeBuddy.changement_en_cours(self):
			return true
		_rejoindre()
		return false
	if global_position.distance_to(joueur.global_position) > DISTANCE_TELEPORTATION:
		_rejoindre()
	return false


func _rejoindre() -> void:
	_changer_etat(Etat.SUIVRE)
	cible = null
	chemin.clear()
	global_position = _place_pres_du_joueur()
	reset_physics_interpolation()
	visible = true
	_apparaitre()


# Sa place à côté du héros, ramenée sur le sol où l'on marche (pas dans un mur).
func _place_pres_du_joueur() -> Vector3:
	var place := joueur.global_position + DECALAGE_SUIVI
	var carte := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(carte) > 0:
		var proche := NavigationServer3D.map_get_closest_point(carte, place)
		if proche.distance_to(place) < 3.0:
			place = proche
	return place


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
	return tout_droit.normalized()


func _tourner_vers(direction: Vector3, delta: float) -> void:
	if Vector2(direction.x, direction.z).length() < 0.01:
		return
	var angle := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, angle, clampf(VITESSE_ROTATION * delta, 0.0, 1.0))


func _direction_regard() -> Vector3:
	var devant := -global_transform.basis.z
	devant.y = 0.0
	return devant.normalized()


# --- Esquive et téléportation (étape 292) -------------------------------------------------

# Une attaque arrive sur elle (EsquiveAme) : elle se téléporte (si son sort de déplacement est
# prêt), sinon elle court de côté un court instant. Rend la vitesse de l'esquive en cours
# (ZERO = pas d'esquive).
func _esquiver(delta: float) -> Vector3:
	avant_saut = maxf(avant_saut - delta, 0.0)
	var vitesse := VITESSE_ESQUIVE * ObjetRenfortInvocations.facteur(joueur)
	if esquive_restante > 0.0:
		esquive_restante -= delta
		return sens_esquive * vitesse
	var sens := EsquiveAme.sens_d_esquive(self)
	if sens == Vector3.ZERO:
		return Vector3.ZERO
	if etat == Etat.PREPARATION:
		# Son coup est annulé : elle le reprendra après l'esquive.
		_changer_etat(Etat.SUIVRE)
	if avant_saut <= 0.0 and _se_teleporter(sens):
		return Vector3.ZERO
	sens_esquive = sens
	esquive_restante = DUREE_ESQUIVE
	return sens * vitesse


# Son sort de déplacement : elle se téléporte à DISTANCE_SAUT m dans la direction « sens » (ou un
# peu à côté si un mur barre la route), sur le sol où l'on marche. Faux si aucune place ne va.
func _se_teleporter(sens: Vector3) -> bool:
	var carte := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(carte) <= 0:
		return false
	for angle: float in ANGLES_SAUT:
		var voulu := global_position + sens.rotated(Vector3.UP, angle) * DISTANCE_SAUT
		var arrivee := NavigationServer3D.map_get_closest_point(carte, voulu)
		if Vector2(arrivee.x - voulu.x, arrivee.z - voulu.z).length() > ECART_SAUT_MAX:
			continue
		var depart := global_position
		global_position = arrivee
		reset_physics_interpolation()
		velocity = Vector3.ZERO
		chemin.clear()
		avant_saut = RECHARGE_SAUT
		esquive_restante = 0.0
		# Un éclat lilas là où elle était, un trait jusqu'à sa nouvelle place, et son cercle.
		var lieu := joueur.get_parent()
		var haut := Vector3.UP * HAUTEUR_TIR
		EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, lieu, depart + haut, 1.0, COULEUR)
		TraitLumineux.tracer(lieu, depart + haut, arrivee + haut, COULEUR)
		_apparaitre()
		return true
	return false


# --- Le combo (à distance) ---------------------------------------------------------------

func _commencer_coup() -> void:
	var coups := reglages.combo
	if coups.is_empty():
		return
	numero_coup = mini(numero_coup, mini(reglages.coups_debloques, coups.size()) - 1)
	attaque_en_cours = coups[numero_coup]
	_changer_etat(Etat.PREPARATION)
	if modele_anime != null:
		modele_anime.jouer_attaque(attaque_en_cours, _rythme())


# Pendant la préparation, elle reste tournée vers sa cible.
func _viser(delta: float) -> void:
	if _cible_valable(cible):
		var vers_cible := cible.global_position - global_position
		_tourner_vers(vers_cible, delta)


# Le coup part : ses projectiles (un éventail s'il y en a plusieurs) vers la cible.
func _tirer() -> void:
	var attaque := attaque_en_cours
	if attaque == null or attaque.scene_projectile == null:
		return
	var direction := _direction_regard()
	if _cible_valable(cible):
		var vers_cible := cible.global_position - global_position
		vers_cible.y = 0.0
		if vers_cible.length() > 0.1:
			direction = vers_cible.normalized()
	var lieu := joueur.get_parent()
	for sens in attaque.directions_projectiles(direction):
		var projectile := attaque.scene_projectile.instantiate() as Projectile
		projectile.attaque = attaque
		projectile.source = self
		projectile.direction = sens
		projectile.groupe_cibles = &"ennemis"
		projectile.multiplicateur_degats = _force()
		if attaque.rayon_explosion > 0.0:
			projectile.scale = Vector3.ONE * TAILLE_ORBE
		lieu.add_child(projectile)
		projectile.global_position = global_position + Vector3.UP * HAUTEUR_TIR + sens * 0.4
		projectile.reset_physics_interpolation()


func _coup_suivant() -> void:
	numero_coup += 1
	if numero_coup >= mini(reglages.coups_debloques, reglages.combo.size()) \
			or not _cible_valable(cible):
		numero_coup = 0
		pause_restante = PAUSE_APRES_COMBO
		# Combo fini : si un ennemi la serre encore, elle recule de nouveau avant le suivant.
		temps_recul = 0.0
	_changer_etat(Etat.SUIVRE)


func _changer_etat(nouvel_etat: Etat) -> void:
	etat = nouvel_etat
	temps_dans_etat = 0.0


# --- Sorts d'Âme sœur (niveaux 2 et 3) ------------------------------------------------

# NIVEAU 2 : le Bouclier, sur elle et sur le héros, quand l'un des deux a 50 % de ses PV ou moins.
func _verifier_bouclier(delta: float) -> void:
	if reglages.statut_bouclier == null:
		return
	avant_bouclier = maxf(avant_bouclier - delta, 0.0)
	if avant_bouclier > 0.0:
		return
	var pv := joueur.points_de_vie
	var heros_blesse := not joueur.est_mort and pv.actuels <= pv.maximum * SEUIL_BOUCLIER
	if not heros_blesse and vie > vie_max * SEUIL_BOUCLIER:
		return
	avant_bouclier = reglages.recharge_bouclier
	statuts.appliquer(reglages.statut_bouclier, self)
	if not joueur.est_mort:
		joueur.statuts.appliquer(reglages.statut_bouclier, joueur)
		ChiffreDegats.afficher_texte(joueur, reglages.statut_bouclier.nom, COULEUR)
	ChiffreDegats.afficher_texte(self, "Bouclier !", COULEUR)
	_faire_un_geste(FICHE.anim_sort)


# NIVEAU 3 : une Météorite sur l'ennemi qui a le plus de voisins, près du héros.
func _verifier_meteorite(delta: float) -> void:
	if reglages.attaque_meteorite == null or joueur.est_mort:
		return
	avant_meteorite -= delta
	if avant_meteorite > 0.0:
		return
	var visee := _cible_de_la_meteorite()
	if visee == null:
		# Personne : elle réessaie un peu plus tard.
		avant_meteorite = 0.5
		return
	avant_meteorite = reglages.recharge_meteorite
	MeteoriteAme.lancer(self, joueur, visee.global_position, reglages.attaque_meteorite, _force())
	ChiffreDegats.afficher_texte(self, "Météorite !", COULEUR)
	_faire_un_geste(FICHE.anim_invocation)


# NIVEAU 3 (étape 293) : deux Sanctuaires, sous le héros et sous elle, quand un combat a lieu
# (un ennemi près du héros) ; puis plus rien pendant « recharge_sanctuaires » secondes.
func _verifier_sanctuaires(delta: float) -> void:
	if reglages.duree_sanctuaires <= 0.0 or joueur.est_mort:
		return
	avant_sanctuaires -= delta
	if avant_sanctuaires > 0.0:
		return
	if _chercher_cible() == null:
		# Pas de combat : elle les garde pour plus tard.
		avant_sanctuaires = 0.5
		return
	avant_sanctuaires = reglages.recharge_sanctuaires
	SanctuaireAme.poser_les_deux(
		joueur, global_position, reglages.rayon_sanctuaires, reglages.duree_sanctuaires
	)
	ChiffreDegats.afficher_texte(self, "Sanctuaires !", COULEUR)
	_faire_un_geste(FICHE.anim_sort)


func _cible_de_la_meteorite() -> Ennemi:
	var ennemis: Array[Ennemi] = []
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		if ennemi.global_position.distance_to(joueur.global_position) <= PORTEE_METEORITE:
			ennemis.append(ennemi)
	var meilleur: Ennemi = null
	var meilleur_compte := -1
	var rayon := reglages.attaque_meteorite.rayon_explosion
	for ennemi in ennemis:
		var compte := 0
		for autre in ennemis:
			if ennemi.global_position.distance_to(autre.global_position) <= rayon:
				compte += 1
		if compte > meilleur_compte:
			meilleur_compte = compte
			meilleur = ennemi
	return meilleur


func _faire_un_geste(nom: String) -> void:
	if modele_anime != null and etat == Etat.SUIVRE:
		modele_anime.jouer_action(nom, 0.6, false)


# --- Dessin --------------------------------------------------------------------------------

# Elle apparaît (en arrivant, en rejoignant le héros) : un cercle lilas au sol.
# Son apparition : le cercle magique de l'atelier 3D (étape 438, idée 12a), pendant que son
# modèle sort du sol de bas en haut (de 0,3 à 0,8 s) ; sans le fichier, l'ancien petit cercle.
func _apparaitre() -> void:
	var lieu := joueur.get_parent()
	var cercle_magique := EffetAtelier.poser(SCENE_APPARITION, lieu, global_position)
	if cercle_magique == null or cercle_magique.modele == null:
		if cercle_magique != null:
			cercle_magique.queue_free()
		add_child(CercleApparition.creer(COULEUR, 0.6))
		if modele_anime != null:
			modele_anime.apparaitre(0.6)
		return
	if modele_anime != null:
		var normale := modele_anime.echelle_normale
		modele_anime.scale = Vector3(normale.x, normale.y * 0.02, normale.z)
		var sortie := create_tween()
		sortie.tween_interval(0.3)
		sortie.tween_property(modele_anime, "scale", normale, 0.5) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _mettre_a_jour_visuel(delta: float) -> void:
	if modele_anime != null:
		modele_anime.mettre_a_jour(delta, Vector2(velocity.x, velocity.z).length())
		var voile := Color(1.0, 1.0, 1.0, 0.6) if temps_flash > 0.0 else Color.TRANSPARENT
		modele_anime.voiler(voile)


func _mettre_a_jour_barre() -> void:
	var part := clampf(vie / maxf(vie_max, 1.0), 0.0, 1.0)
	forme_barre.size.x = LARGEUR_BARRE * part
	# La barre se vide vers la gauche : son centre glisse à gauche.
	forme_barre.center_offset.x = -LARGEUR_BARRE * (1.0 - part) / 2.0


# La fabrique : sa forme de collision, son modèle, son nom, sa barre de vie, ses statuts.
func _construire() -> void:
	var forme := CapsuleShape3D.new()
	forme.radius = 0.3
	forme.height = 1.2
	collision = CollisionShape3D.new()
	collision.shape = forme
	collision.position.y = 0.6
	add_child(collision)
	pivot = Node3D.new()
	add_child(pivot)
	modele_anime = ModeleAnime.creer(pivot, FICHE)
	if modele_anime != null:
		modele_anime.montrer_objets("")
	else:
		# Pas de modèle (fichier absent) : une capsule lilas.
		var corps := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.3
		capsule.height = 1.2
		var materiau := StandardMaterial3D.new()
		materiau.albedo_color = COULEUR
		capsule.material = materiau
		corps.mesh = capsule
		corps.position.y = 0.6
		pivot.add_child(corps)
	_construire_barre()
	statuts = Statuts.new()
	statuts.name = "Statuts"
	statuts.hauteur_textes = HAUTEUR_BARRE + 0.55
	add_child(statuts)
	add_to_group(Ennemi.GROUPE_ALLIES)


func _construire_barre() -> void:
	barre = Node3D.new()
	barre.position.y = HAUTEUR_BARRE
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
	remplie.material_override = Buddy._materiau_barre(COULEUR, 1)
	barre.add_child(remplie)
	etiquette = Label3D.new()
	etiquette.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiquette.no_depth_test = true
	etiquette.font_size = 28
	etiquette.outline_size = 8
	etiquette.pixel_size = 0.01
	etiquette.modulate = COULEUR
	etiquette.text = "Âme sœur"
	etiquette.position.y = HAUTEUR_BARRE + 0.22
	add_child(etiquette)
