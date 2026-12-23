# acrobate.gd
# LES ACROBATES du Cirque des cauchemars (étape 467) : deux petits qui n'en font plus qu'un grand.
# - Ils arrivent toujours par deux. Seuls, ils sont rapides mais fragiles.
# - Dès que l'un des deux est bien blessé (ou après un moment), ils courent l'un vers l'autre : le
#   premier porte l'autre sur ses ÉPAULES. À deux, ils encaissent mieux, frappent tout autour d'eux,
#   rien ne les interrompt, et celui du haut (hors d'atteinte) lance des balles.
# - Une attaque chargée, une spéciale, une projection ou un étourdissement les SÉPARE : ils tombent,
#   sonnés. Ils devront attendre avant de recommencer.
class_name Acrobate
extends Ennemi

const GROUPE: StringName = &"acrobates"
const STATUT_SONNE: Statut = preload("res://donnees/statuts/sonne.tres")
const COULEUR_DUO := Color(1.0, 0.8, 0.35)
const COULEUR_CHUTE := Color(0.75, 0.9, 1.0)
const HAUTEUR_EPAULES: float = 1.02
const DUREE_SAUT: float = 0.35
const DISTANCE_SAUT: float = 1.4
const DUREE_SONNE: float = 1.2
# Celui du haut lance sa balle ce temps (s) après le début de son geste (« Jette »).
const MOMENT_DE_LA_BALLE: float = 0.1

## Vrai : un second acrobate arrive avec lui, avec ce modèle (le gilet bleu).
@export var avec_partenaire: bool = true
@export var modele_du_partenaire: DescriptionModele
## Ses attaques : seul, puis à deux (tout autour de lui).
@export var attaque_duo: Attaque
@export var distance_attaque_duo: float = 2.2
## Les balles lancées par celui du haut, et le temps (s) entre deux.
@export var attaque_balle: Attaque
@export var intervalle_balles: float = 1.9
## Ils se cherchent dès que l'un des deux a moins que cette part de sa vie, ou après ce temps (s).
@export var part_de_vie_duo: float = 0.7
@export var temps_avant_duo: float = 8.0
## À deux, celui du bas reçoit cette part des dégâts.
@export var part_des_degats_duo: float = 0.55
## Temps (s) avant de pouvoir recommencer après une chute.
@export var recharge_duo: float = 7.0

var partenaire: Acrobate = null
## Vrai : il est sur les épaules de son partenaire. / Vrai : il porte son partenaire.
var en_haut: bool = false
var porte: bool = false
var temps_seul: float = 0.0
var temps_avant_de_remonter: float = 0.0
var temps_du_saut: float = 0.0
var depart_du_saut: Vector3 = Vector3.ZERO
var temps_avant_balle: float = 0.0
var attaque_seule: Attaque = null
var distance_seule: float = 0.0
var geste_de_balle: bool = false
var groggy_montre: bool = false


func _ready() -> void:
	super()
	add_to_group(GROUPE)
	attaque_seule = attaque
	distance_seule = distance_attaque


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	if avec_partenaire:
		avec_partenaire = false
		_appeler_le_partenaire()
	if en_haut:
		_rester_sur_les_epaules(delta)
		return
	super(delta)
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	temps_seul += delta
	temps_avant_de_remonter = maxf(temps_avant_de_remonter - delta, 0.0)
	# Étourdi, projeté, ou l'autre n'est plus là-haut : le duo s'écroule.
	if porte and (statuts.est_immobilise() or not _partenaire_la() or not partenaire.en_haut):
		_se_separer()


# --- À deux ------------------------------------------------------------------------------------

func _appeler_le_partenaire() -> void:
	var autre := (load(scene_file_path) as PackedScene).instantiate() as Acrobate
	autre.avec_partenaire = false
	if modele_du_partenaire != null:
		autre.modele = modele_du_partenaire
	autre.multiplicateur_degats = multiplicateur_degats
	autre.experience_donnee = experience_donnee
	autre.or_donne = or_donne
	if has_meta(Elite.META):
		autre.set_meta(Elite.META, get_meta(Elite.META))
	(autre.get_node("PointsDeVie") as PointsDeVie).maximum = points_de_vie.maximum
	get_parent().add_child(autre)
	var place := _au_sol_le_plus_proche(global_position + Vector3(1.3, 0.0, 0.4))
	autre.global_position = Vector3(place.x, global_position.y, place.z)
	partenaire = autre
	autre.partenaire = self


func _partenaire_la() -> bool:
	return is_instance_valid(partenaire) and partenaire.etat != Etat.MORT


# Son partenaire a été vaincu : il en cherche un autre, seul lui aussi.
func _trouver_un_partenaire() -> bool:
	if _partenaire_la():
		return true
	for noeud in get_tree().get_nodes_in_group(GROUPE):
		var autre := noeud as Acrobate
		if autre == null or autre == self or autre.etat == Etat.MORT or autre._partenaire_la():
			continue
		partenaire = autre
		autre.partenaire = self
		return true
	return false


func _est_pret_pour_le_duo() -> bool:
	return not en_haut and not porte and temps_avant_de_remonter <= 0.0 \
		and temps_apparition <= 0.0 and etat != Etat.MORT


func _veut_le_duo() -> bool:
	if not _est_pret_pour_le_duo() or not _trouver_un_partenaire():
		return false
	if not partenaire._est_pret_pour_le_duo():
		return false
	return temps_seul >= temps_avant_duo or _est_blesse() or partenaire._est_blesse()


func _est_blesse() -> bool:
	return points_de_vie.actuels < points_de_vie.maximum * part_de_vie_duo


# Ils courent l'un vers l'autre ; celui qui n'est pas le porteur saute.
func _poursuivre(delta: float) -> Vector3:
	if not _veut_le_duo():
		return super(delta)
	var place := partenaire.global_position
	var vers := place - global_position
	vers.y = 0.0
	if vers.length() > DISTANCE_SAUT:
		rotation.y = lerp_angle(rotation.y, atan2(-vers.x, -vers.z), minf(12.0 * delta, 1.0))
		return direction_vers(place, delta) * vitesse * 1.3
	if get_instance_id() > partenaire.get_instance_id() and partenaire.etat == Etat.POURSUITE:
		_sauter_sur(partenaire)
	return Vector3.ZERO


func _sauter_sur(porteur: Acrobate) -> void:
	en_haut = true
	temps_du_saut = 0.0
	depart_du_saut = global_position
	temps_avant_balle = intervalle_balles
	recul = Vector3.ZERO
	visuel_arc.cacher()
	collision.set_deferred("disabled", true)
	if modele_anime != null:
		modele_anime.changer_de_posture("En_haut")
		modele_anime.jouer_action("Saute_sur")
	porteur._porter()


func _porter() -> void:
	porte = true
	attaque = attaque_duo
	distance_attaque = distance_attaque_duo
	interrompu_par_les_coups = false
	if modele_anime != null:
		modele_anime.changer_de_posture("Porteur", "Porteur_marche")
	ChiffreDegats.afficher_texte(self, "Hop !", COULEUR_DUO)


# Là-haut : il suit son porteur, regarde le héros et lui lance des balles.
func _rester_sur_les_epaules(delta: float) -> void:
	if etat == Etat.MORT:
		return
	if not _partenaire_la() or not partenaire.porte:
		_tomber()
		return
	temps_flash = maxf(temps_flash - delta, 0.0)
	temps_du_saut += delta
	var part := clampf(temps_du_saut / DUREE_SAUT, 0.0, 1.0)
	var but := partenaire.global_position + Vector3.UP * HAUTEUR_EPAULES
	global_position = depart_du_saut.lerp(but, part) + Vector3.UP * sin(part * PI) * 0.7
	velocity = Vector3.ZERO
	cible = partenaire.cible
	_tourner_vers_cible(delta)
	temps_avant_balle -= delta
	if temps_avant_balle <= MOMENT_DE_LA_BALLE and not geste_de_balle and modele_anime != null:
		geste_de_balle = true
		modele_anime.jouer_action("Jette", -1.0, false)
	if temps_avant_balle <= 0.0 and part >= 1.0 and cible != null:
		temps_avant_balle = intervalle_balles
		geste_de_balle = false
		_lancer_une_balle()
	_mettre_a_jour_visuel()


func _lancer_une_balle() -> void:
	if attaque_balle == null or attaque_balle.scene_projectile == null:
		return
	var depart := partenaire.global_position + Vector3.UP * 1.1
	var vers := cible.global_position - depart
	vers.y = 0.0
	if vers.length() < 0.1:
		return
	var balle := attaque_balle.scene_projectile.instantiate() as Projectile
	balle.attaque = attaque_balle
	balle.source = self
	balle.direction = vers.normalized()
	get_parent().add_child(balle)
	balle.global_position = depart + balle.direction * 0.7


# --- La séparation ------------------------------------------------------------------------------

func recevoir_coup(coup: Coup) -> void:
	# Là-haut, il est hors d'atteinte : c'est son porteur qui prend les coups.
	if en_haut:
		return
	var gros_coup := coup.projection > 0.0 or coup.partie == Arme.Partie.CHARGEE \
		or coup.partie == Arme.Partie.SPECIALE
	super(coup)
	if porte and gros_coup and etat != Etat.MORT:
		_se_separer()


func _multiplicateur_degats_recus(coup: Coup) -> float:
	return super(coup) * (part_des_degats_duo if porte else 1.0)


func peut_etre_touche() -> bool:
	return not en_haut and super()


# Le porteur lâche tout : l'autre tombe de son côté (voir _rester_sur_les_epaules).
func _se_separer() -> void:
	porte = false
	attaque = attaque_seule
	distance_attaque = distance_seule
	interrompu_par_les_coups = true
	temps_seul = 0.0
	temps_avant_de_remonter = recharge_duo
	ChiffreDegats.afficher_texte(self, "Séparés !", COULEUR_CHUTE)
	statuts.appliquer(STATUT_SONNE, null, null, 1, DUREE_SONNE - STATUT_SONNE.duree)


# Celui du haut retombe à côté, sonné (la gravité fait le reste).
func _tomber() -> void:
	en_haut = false
	recul = Vector3.ZERO
	temps_seul = 0.0
	temps_avant_de_remonter = recharge_duo
	collision.set_deferred("disabled", false)
	var place := _au_sol_le_plus_proche(
		global_position + global_transform.basis.x * (1.0 if randf() < 0.5 else -1.0))
	global_position = Vector3(place.x, global_position.y, place.z)
	statuts.appliquer(STATUT_SONNE, null, null, 1, DUREE_SONNE - STATUT_SONNE.duree)


# À deux, leur culbute se joue sur les DEUX en même temps. Séparés : assis par terre, la tête qui
# tourne, tant qu'ils sont sonnés.
func _animer_modele(teinte: Color) -> void:
	var commence := etat == Etat.PREPARATION and etat_anime != Etat.PREPARATION
	super(teinte)
	if commence and attaque_en_cours == attaque_duo:
		var duree := 1.0 / maxf(_rythme_attaque(), 0.1)
		modele_anime.jouer_action("Double_culbute", duree)
		if _partenaire_la() and partenaire.modele_anime != null:
			partenaire.modele_anime.jouer_action("Culbute_en_haut", duree)
	var groggy := statuts.a_le_statut(STATUT_SONNE.tag) and etat == Etat.ETOURDI
	if groggy != groggy_montre:
		groggy_montre = groggy
		modele_anime.changer_de_posture("Groggy" if groggy else "")
		if groggy:
			modele_anime.arreter_action()


# Coop : 1 = il porte son partenaire, 2 = il est là-haut.
func etat_special() -> int:
	if en_haut:
		return 2
	return 1 if porte else 0


func recevoir_etat_special(code: int) -> void:
	porte = code == 1
	en_haut = code == 2
