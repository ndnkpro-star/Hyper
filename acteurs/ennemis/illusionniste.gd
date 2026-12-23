# illusionniste.gd
# L'ILLUSIONNISTE du Cirque des cauchemars (étape 466) : « vrai ou faux ? »
# - Il garde ses distances (comme l'archer) et lance des cartes à jouer en éventail.
# - De temps en temps, il disparaît dans un nuage : trois Illusionnistes apparaissent autour du
#   héros. Un seul est vrai, et lui seul a une OMBRE (un disque noir à ses pieds).
# - Frapper un faux : il éclate, et une carte part vers le héros.
# - Frapper le vrai : « Démasqué ! », ses copies s'évanouissent et il reste sonné un moment.
# Les copies sont de vrais ennemis de la même scène (« faux » = vrai), sans récompense.
class_name Illusionniste
extends Archer

const STATUT_SONNE: Statut = preload("res://donnees/statuts/sonne.tres")
const SCENE_FUMEE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")
const COULEUR_MAGIE := Color(0.85, 0.65, 1.0)
const RAYON_OMBRE: float = 0.72
# Il s'enroule dans sa cape (animation « Tour ») pendant ce temps (s), puis disparaît.
const DUREE_CAPE: float = 0.6
# Interrompu pendant ce geste : il recommencera dans ce temps (s).
const ATTENTE_TOUR_RATE: float = 1.5
const TEINTE_OMBRE := Color(0.02, 0.0, 0.04, 0.72)

## Temps (s) entre deux tours de magie, et durée d'un tour (les copies s'évanouissent à la fin).
@export var recharge_tour: float = 6.0
@export var duree_tour: float = 8.0
@export var nombre_copies: int = 2
## À quelle distance (m) du héros les trois apparaissent.
@export var rayon_tour: float = 5.0
## Temps (s) pendant lequel il reste sonné quand on le démasque.
@export var duree_demasque: float = 2.2
@export var nombre_cartes: int = 3
@export var ecart_cartes: float = 15.0

## Vrai : c'est une copie.
var faux: bool = false
var original: Illusionniste = null
var copies: Array[Ennemi] = []
var temps_du_tour: float = 3.0
var ombre: MeshInstance3D = null
## Le temps (s) qu'il lui reste à s'enrouler dans sa cape (0 = il ne le fait pas).
var temps_de_cape: float = 0.0
## Il vient d'être démasqué : penaud jusqu'à la fin de son étourdissement.
var demasque: bool = false
var demasque_joue: bool = false


func _ready() -> void:
	super()
	if faux:
		_retirer_les_ombres()


func _physics_process(delta: float) -> void:
	super(delta)
	if miroir or etat == Etat.MORT or temps_apparition > 0.0:
		return
	temps_du_tour -= delta
	if faux:
		if temps_du_tour <= 0.0 or not is_instance_valid(original):
			_se_dissiper()
		return
	if ombre != null and not _a_des_copies():
		_montrer_l_ombre(false)
	if temps_de_cape > 0.0:
		_finir_le_geste_de_cape(delta)
	elif temps_du_tour <= 0.0 and etat == Etat.POURSUITE and cible != null:
		temps_de_cape = DUREE_CAPE
		if modele_anime != null:
			modele_anime.jouer_action("Tour")


# Le grand geste de cape : il ne bouge plus, puis disparaît. Un coup qui l'étourdit gâche son tour.
func _finir_le_geste_de_cape(delta: float) -> void:
	temps_de_cape = maxf(temps_de_cape - delta, 0.0)
	if etat != Etat.POURSUITE or cible == null:
		temps_de_cape = 0.0
		temps_du_tour = ATTENTE_TOUR_RATE
	elif temps_de_cape <= 0.0:
		_faire_le_tour()


func _poursuivre(delta: float) -> Vector3:
	if temps_de_cape > 0.0:
		_tourner_vers_cible(delta)
		return Vector3.ZERO
	return super(delta)


# Un éventail de cartes (un faux n'en lance qu'une à la fois).
func _debut_attaque_active() -> void:
	temps_avant_tir = recharge_tir
	_lancer_les_cartes(1 if faux else nombre_cartes)


func _lancer_les_cartes(nombre: int) -> void:
	if attaque == null or attaque.scene_projectile == null:
		return
	for i in nombre:
		var angle := deg_to_rad(ecart_cartes) * (i - (nombre - 1) * 0.5)
		var carte := attaque.scene_projectile.instantiate() as Projectile
		carte.attaque = attaque
		carte.source = self
		carte.direction = direction_regard().rotated(Vector3.UP, angle)
		get_parent().add_child(carte)
		carte.global_position = global_position + Vector3.UP * 1.1 + carte.direction * 0.6


func recevoir_coup(coup: Coup) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	if faux:
		ChiffreDegats.afficher_texte(self, "Raté !", COULEUR_MAGIE)
		if cible != null:
			_lancer_les_cartes(1)
		_se_dissiper()
		return
	var cache := _a_des_copies()
	super(coup)
	if cache and etat != Etat.MORT:
		_etre_demasque()


# Une copie n'est que de la fumée : ni brûlure, ni élément.
func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not faux:
		super(element, source, nombre_cumuls)


func subir_degats_statut(montant: float, statut: Statut, source: Node3D) -> void:
	if not faux:
		super(montant, statut, source)


func _mourir() -> void:
	_effacer_les_copies()
	_montrer_l_ombre(false)
	super()


# --- Le tour de magie ------------------------------------------------------------------------

func _faire_le_tour() -> void:
	temps_du_tour = duree_tour + recharge_tour
	var places := _places_autour(cible.global_position, nombre_copies + 1)
	places.shuffle()
	_fumer()
	global_position = places[0]
	reset_physics_interpolation()
	_se_presenter()
	_montrer_l_ombre(true)
	for i in nombre_copies:
		copies.append(_nouvelle_copie(places[i + 1]))
	ChiffreDegats.afficher_texte(cible, "Vrai ou faux ?", COULEUR_MAGIE)


func _nouvelle_copie(place: Vector3) -> Illusionniste:
	var copie := (load(scene_file_path) as PackedScene).instantiate() as Illusionniste
	copie.faux = true
	copie.original = self
	copie.duree_apparition = 0.0
	copie.multiplicateur_degats = multiplicateur_degats
	copie.temps_du_tour = duree_tour
	# Aussi grand et doré que lui, si c'est un élite.
	if has_meta(Elite.META):
		copie.set_meta(Elite.META, get_meta(Elite.META))
	(copie.get_node("PointsDeVie") as PointsDeVie).maximum = points_de_vie.maximum
	get_parent().add_child(copie)
	copie.global_position = place
	copie.reset_physics_interpolation()
	# La même vie que lui : sa barre ne le trahit pas.
	copie.points_de_vie.actuels = points_de_vie.actuels
	copie.points_de_vie.points_changes.emit(points_de_vie.actuels, points_de_vie.maximum)
	copie.cible = cible
	copie._se_presenter()
	return copie


# Ils surgissent ensemble, tournés vers le héros, et tireront au même moment.
func _se_presenter() -> void:
	_fumer()
	temps_avant_tir = 0.9
	if cible != null:
		var vers := cible.global_position - global_position
		rotation.y = atan2(-vers.x, -vers.z)
	# Tous les trois reprennent leur repos au même instant : rien ne doit trahir le vrai.
	if modele_anime != null and modele_anime.lecteur != null:
		modele_anime.arreter_action()
		modele_anime.lecteur.play(modele.anim_repos, 0.0)
		modele_anime.lecteur.seek(0.0, true)


# Des places sur le sol, tout autour du héros.
func _places_autour(centre: Vector3, nombre: int) -> Array[Vector3]:
	var places: Array[Vector3] = []
	var depart := randf() * TAU
	for i in nombre:
		var angle := depart + TAU * i / nombre
		var point := centre + Vector3(cos(angle), 0.0, sin(angle)) * rayon_tour
		var au_sol := _au_sol_le_plus_proche(point)
		places.append(Vector3(au_sol.x, global_position.y, au_sol.z))
	return places


func _etre_demasque() -> void:
	ChiffreDegats.afficher_texte(self, "Démasqué !", COULEUR_MAGIE)
	_effacer_les_copies()
	_montrer_l_ombre(false)
	temps_du_tour = recharge_tour + duree_demasque
	statuts.appliquer(STATUT_SONNE, null, null, 1, duree_demasque - STATUT_SONNE.duree)
	demasque = true
	demasque_joue = false


# Démasqué : il sursaute, puis reste penaud, le chapeau sur les yeux.
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	if not demasque:
		return
	if not statuts.a_le_statut(STATUT_SONNE.tag):
		demasque = false
		modele_anime.changer_de_posture()
	elif not demasque_joue and etat == Etat.ETOURDI:
		demasque_joue = true
		modele_anime.changer_de_posture("Demasque_boucle")
		modele_anime.jouer_action("Demasque")


func _a_des_copies() -> bool:
	for copie: Variant in copies:
		if is_instance_valid(copie) and (copie as Ennemi).etat != Etat.MORT:
			return true
	return false


func _effacer_les_copies() -> void:
	for copie: Variant in copies:
		if is_instance_valid(copie):
			(copie as Illusionniste)._se_dissiper()
	copies.clear()


# Une copie s'en va en fumée (ce n'est pas une victoire : ni expérience, ni or).
func _se_dissiper() -> void:
	if etat == Etat.MORT:
		return
	_changer_etat(Etat.MORT)
	remove_from_group(&"ennemis")
	collision.set_deferred("disabled", true)
	_fumer()
	queue_free()


func _fumer() -> void:
	EffetPonctuel.creer(SCENE_FUMEE, get_parent(), global_position)


# --- L'ombre du vrai -------------------------------------------------------------------------

# Un disque noir à ses pieds : bien visible à toutes les qualités d'image, même sans ombres.
func _montrer_l_ombre(visible_maintenant: bool) -> void:
	if not visible_maintenant:
		if ombre != null:
			ombre.queue_free()
			ombre = null
		return
	if ombre != null:
		return
	var disque := CylinderMesh.new()
	disque.top_radius = RAYON_OMBRE
	disque.bottom_radius = RAYON_OMBRE
	disque.height = 0.01
	disque.radial_segments = 20
	disque.rings = 1
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	matiere.albedo_color = TEINTE_OMBRE
	ombre = MeshInstance3D.new()
	ombre.mesh = disque
	ombre.material_override = matiere
	ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ombre.position.y = 0.03
	add_child(ombre)


# Un faux ne porte aucune ombre.
func _retirer_les_ombres() -> void:
	for noeud in find_children("*", "GeometryInstance3D", true, false):
		(noeud as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# Coop : 2 = un faux, 1 = le vrai pendant son tour.
func etat_special() -> int:
	if faux:
		return 2
	return 1 if ombre != null else 0


func recevoir_etat_special(code: int) -> void:
	if code == 2 and not faux:
		faux = true
		_retirer_les_ombres()
	_montrer_l_ombre(code == 1)
