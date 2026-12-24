# pion_gladiateur.gd
# Le PION GLADIATEUR (l'Échiquier, étape 511) : un glaive, et un GRAND BOUCLIER.
# - Tant qu'il l'a, les coups ne lui font rien (« Bloqué ») : seule une attaque CHARGÉE ou SPÉCIALE
#   passe et le BRISE (il est alors Groggy, le bouclier à terre). Il en reprend un
#   « delai_nouveau_bouclier » s plus tard. Sonné, ou en portant la litière de César, il n'est
#   pas protégé.
# - Avec son bouclier, il SAUTE DEVANT UN ALLIÉ visé par un tir du héros et le prend à sa place
#   (l'Augure d'abord), même quand il attend son tour.
# - L'Augure et l'Impératrice peuvent le relever une fois (voir pion_tombe.gd).
class_name PionGladiateur
extends PieceEchecs

const BOUCLIER: String = "bouclier"
const GLAIVE: String = "glaive"
const ANIM_GARDE: String = "Garde_repos"
const ANIM_MARCHE: String = "Marche"
const ANIM_PORTE: String = "Porte"
const ANIM_PORTE_REPOS: String = "Porte_repos"
const ANIM_RELEVE: String = "Releve"
const COULEUR_BOUCLIER := Color(0.86, 0.8, 0.68)
# « Bloqué » n'est écrit qu'une fois par INTERVALLE_BLOQUE s ; il recule d'une part du coup.
const INTERVALLE_BLOQUE: float = 0.35
const PART_RECUL_BLOQUE: float = 0.3
# Le saut : il guette les tirs toutes les ... s, jusqu'à cette distance (m) de l'allié visé.
const INTERVALLE_GUET: float = 0.08
const VUE_DES_TIRS: float = 11.0
# Un tir « vise » un allié s'il passe à moins de ... m de lui.
const LARGEUR_DU_TIR: float = 0.45
# Il se place à cette distance (m) devant l'allié.
const DEVANT_L_ALLIE: float = 1.2
const DUREE_SAUT: float = 0.34
const DUREE_SAUT_MIN: float = 0.12

@export_group("Bouclier")
## Temps (s) avant de reprendre un bouclier.
@export var delai_nouveau_bouclier: float = 12.0
@export_group("Saut devant un allié")
## Temps (s) entre deux sauts, et longueur (m) d'un saut.
@export var recharge_saut: float = 4.0
@export var portee_saut: float = 4.8

var a_son_bouclier: bool = true
## Arraché, il reste par terre à côté de lui tant qu'il est sonné (son animation l'y pose).
var bouclier_a_terre: bool = false
var temps_sans_bouclier: float = 0.0
var temps_avant_bloque: float = 0.0
var temps_avant_saut: float = 1.0
var temps_avant_guet: float = 0.0
## Le saut en cours : le temps (s) qu'il reste, sa vitesse, et le tir qu'il va arrêter.
var temps_de_saut: float = 0.0
var vitesse_saut: Vector3 = Vector3.ZERO
var sens_du_tir: Vector3 = Vector3.FORWARD
## César, s'il porte sa litière (null : il a les mains libres).
var porte_pour: PieceEchecs = null


func _avant_le_modele() -> void:
	sonne = AnimationSonne.new("Brise", 0.8, "Brise_boucle", 1.5)
	if releve and modele != null:
		# Il se relève au lieu de grandir (une copie de sa fiche : elle est partagée).
		modele = modele.duplicate() as DescriptionModele
		modele.anim_apparition = ANIM_RELEVE


func _ready() -> void:
	super()
	_montrer_son_equipement()


func _physics_process(delta: float) -> void:
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	if miroir:
		super(delta)
		return
	if porte_pour != null:
		_porter_la_litiere(delta)
		return
	temps_avant_saut = maxf(temps_avant_saut - delta, 0.0)
	if bouclier_a_terre and not statuts.est_immobilise():
		_faire_disparaitre_le_bouclier()
	if not a_son_bouclier and etat == Etat.POURSUITE and temps_apparition <= 0.0:
		temps_sans_bouclier -= delta
		if temps_sans_bouclier <= 0.0:
			_reprendre_un_bouclier()
	if etat != Etat.POURSUITE:
		temps_de_saut = 0.0
	super(delta)


# --- Le bouclier ----------------------------------------------------------------------------

## Protégé : il tient son bouclier, et il n'est pas sonné.
func est_protege() -> bool:
	return a_son_bouclier and porte_pour == null and etat != Etat.MORT \
		and temps_apparition <= 0.0 and not statuts.est_immobilise()


func recevoir_coup(coup: Coup) -> void:
	if est_protege():
		if coup.est_fort():
			_briser_le_bouclier()
		else:
			_bloquer(coup)
			return
	super(coup)


func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not est_protege():
		super(element, source, nombre_cumuls)


func _bloquer(coup: Coup) -> void:
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	recul = sens * coup.recul * PART_RECUL_BLOQUE
	if temps_avant_bloque <= 0.0:
		temps_avant_bloque = INTERVALLE_BLOQUE
		ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_BOUCLIER)
	if modele_anime != null and etat == Etat.POURSUITE and temps_de_saut <= 0.0:
		modele_anime.jouer_action("Bloque", 0.3)


func _briser_le_bouclier() -> void:
	a_son_bouclier = false
	bouclier_a_terre = true
	temps_sans_bouclier = delai_nouveau_bouclier
	temps_de_saut = 0.0
	_montrer_son_equipement()
	var devant := global_position + direction_regard() * 0.6 + Vector3.UP * 1.0
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), devant, 1.2, COULEUR_BOUCLIER)
	ChiffreDegats.afficher_texte(self, "Bouclier brisé !", COULEUR_BOUCLIER)
	Ressenti.quand_explosion()
	_sonner(STATUT_GROGGY.duree)


# Il n'est plus sonné : le bouclier brisé, par terre derrière lui, part en poussière.
func _faire_disparaitre_le_bouclier() -> void:
	bouclier_a_terre = false
	_montrer_son_equipement()
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(),
		global_position - direction_regard() * 0.9 + Vector3.UP * 0.2, 0.8, COULEUR_BOUCLIER)


func _reprendre_un_bouclier() -> void:
	a_son_bouclier = true
	bouclier_a_terre = false
	_montrer_son_equipement()
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 0.9, 0.9,
		COULEUR_BOUCLIER)


# Ce qu'il a dans les mains ; à l'arrêt, il se cache derrière son bouclier.
func _montrer_son_equipement() -> void:
	_montrer_l_objet(BOUCLIER, (a_son_bouclier or bouclier_a_terre) and porte_pour == null)
	_montrer_l_objet(GLAIVE, porte_pour == null)
	if modele_anime == null:
		return
	if porte_pour != null:
		modele_anime.changer_de_posture(ANIM_PORTE_REPOS, ANIM_PORTE)
	elif a_son_bouclier:
		modele_anime.changer_de_posture(ANIM_GARDE, ANIM_MARCHE)
	else:
		modele_anime.changer_de_posture()


# --- Sauter devant un allié ------------------------------------------------------------------

func _poursuivre(delta: float) -> Vector3:
	if temps_de_saut > 0.0:
		temps_de_saut -= delta
		_tourner_vers_le_sens(-sens_du_tir, delta * 2.5)
		return vitesse_saut
	temps_avant_guet -= delta
	if temps_avant_guet <= 0.0 and temps_avant_saut <= 0.0 and est_protege():
		temps_avant_guet = INTERVALLE_GUET
		if _sauter_devant_un_allie():
			return vitesse_saut
	return super(delta)


# Un tir du héros va toucher un allié : il saute sur sa route.
func _sauter_devant_un_allie() -> bool:
	var meilleure_note := INF
	var but := Vector3.ZERO
	var delai := 0.0
	for noeud in get_tree().get_nodes_in_group(Projectile.GROUPE):
		var tir := noeud as Projectile
		if tir == null or tir.a_touche or tir.attaque == null or tir.groupe_cibles != &"ennemis":
			continue
		var sens := Vector3(tir.direction.x, 0.0, tir.direction.z)
		# (Un tir qui tombe du ciel ne s'arrête pas avec un bouclier.)
		if sens.length() < 0.5:
			continue
		sens = sens.normalized()
		for candidat in get_tree().get_nodes_in_group(&"ennemis"):
			var allie := candidat as Ennemi
			if allie == null or allie == self or not _a_besoin_de_lui(allie):
				continue
			var temps := _temps_avant_impact(tir, sens, allie)
			var place := allie.global_position - sens * DEVANT_L_ALLIE
			var chemin_du_saut := place - global_position
			chemin_du_saut.y = 0.0
			if temps < DUREE_SAUT_MIN or chemin_du_saut.length() > portee_saut:
				continue
			# L'Augure passe avant les autres ; sinon, l'allié le plus près de lui.
			var note := chemin_du_saut.length() - (10.0 if allie is Augure else 0.0)
			if note < meilleure_note:
				meilleure_note = note
				but = chemin_du_saut
				delai = temps
				sens_du_tir = sens
	if meilleure_note == INF:
		return false
	temps_de_saut = clampf(delai * 0.8, DUREE_SAUT_MIN, DUREE_SAUT)
	vitesse_saut = but / temps_de_saut
	temps_avant_saut = recharge_saut
	if modele_anime != null:
		modele_anime.jouer_action("Saute_devant", temps_de_saut * 1.4)
	ChiffreDegats.afficher_texte(self, "Derrière moi !", COULEUR_BOUCLIER)
	return true


# Le temps (s) avant que ce tir n'arrive devant cet allié (-1 : il ne le vise pas).
func _temps_avant_impact(tir: Projectile, sens: Vector3, allie: Ennemi) -> float:
	var vers := allie.global_position - tir.global_position
	vers.y = 0.0
	var devant := vers.dot(sens)
	if devant < DEVANT_L_ALLIE or devant > VUE_DES_TIRS:
		return -1.0
	if (vers - sens * devant).length() > LARGEUR_DU_TIR + Attaque.rayon_de(allie):
		return -1.0
	return (devant - DEVANT_L_ALLIE) / maxf(tir.attaque.vitesse_projectile, 1.0)


func _a_besoin_de_lui(allie: Ennemi) -> bool:
	if allie.etat == Etat.MORT or allie.temps_apparition > 0.0 or not allie.peut_etre_touche():
		return false
	return not (allie is PionGladiateur and (allie as PionGladiateur).est_protege())


# --- Porter la litière de César ----------------------------------------------------------------

## Il prend un brancard (appelé par César, à son arrivée).
func prendre_la_litiere(cesar: PieceEchecs) -> void:
	porte_pour = cesar
	add_collision_exception_with(cesar)
	_montrer_son_equipement()


## Il lâche la litière : il se bat de nouveau, et reprendra un bouclier dans un instant.
func lacher_la_litiere() -> void:
	if is_instance_valid(porte_pour):
		remove_collision_exception_with(porte_pour)
	porte_pour = null
	a_son_bouclier = false
	bouclier_a_terre = false
	temps_sans_bouclier = 3.0
	velocity = Vector3.ZERO
	recul = Vector3.ZERO
	var sol := _au_sol_le_plus_proche(global_position)
	global_position = Vector3(sol.x, global_position.y, sol.z)
	_montrer_son_equipement()


# Il suit César, un brancard sur l'épaule : c'est César qui décide où ils vont. Un gros coup (ou un
# étourdissement) le fait lâcher.
func _porter_la_litiere(delta: float) -> void:
	if etat == Etat.MORT:
		return
	if not is_instance_valid(porte_pour) or porte_pour.etat == Etat.MORT:
		lacher_la_litiere()
		return
	temps_apparition = maxf(temps_apparition - delta, 0.0)
	temps_flash = maxf(temps_flash - delta, 0.0)
	temps_dans_etat += delta
	recul = Vector3.ZERO
	poussee_joueur = Vector3.ZERO
	velocity = porte_pour.velocity
	global_position = porte_pour.place_du_porteur(self)
	rotation.y = porte_pour.rotation.y
	if etat == Etat.ETOURDI or statuts.est_immobilise():
		var cesar := porte_pour
		lacher_la_litiere()
		cesar.perdre_un_porteur(self)
	_mettre_a_jour_visuel()


func _mourir() -> void:
	var cesar := porte_pour
	porte_pour = null
	if not releve:
		PionTombe.poser(self)
	bouclier_a_terre = false
	_montrer_son_equipement()
	super()
	if is_instance_valid(cesar):
		cesar.perdre_un_porteur(self)


# Sous la litière, il marche au pas de César : leurs deux animations durent autant, on les cale.
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	if not is_instance_valid(porte_pour) or porte_pour.modele_anime == null:
		return
	var pas := porte_pour.modele_anime.lecteur
	var le_sien := modele_anime.lecteur
	if pas == null or le_sien == null or pas.current_animation != ANIM_MARCHE \
			or le_sien.current_animation != ANIM_PORTE:
		return
	modele_anime.suivre_a_distance(ANIM_PORTE, pas.current_animation_position, pas.speed_scale)
