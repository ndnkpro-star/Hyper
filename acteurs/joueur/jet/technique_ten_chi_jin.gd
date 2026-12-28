# technique_ten_chi_jin.gd
# TEN-CHI-JIN (« ciel, terre, homme » en japonais ; étape 582, coup de l'arme de jet, demande du
# 28/12/2026) : le héros regarde comment se trouve l'ennemi, et choisit l'arme qu'il faut.
# - En l'air (CIEL) : un kunai explosif qui monte sur lui (40 dégâts, projette) : voir KunaiCiel.
# - À terre (TERRE) : il glisse jusqu'à lui et le tranche d'un immense coup de sabre horizontal
#   (90 dégâts, tout autour devant lui). L'image s'assombrit, un fil de lumière la traverse, tout
#   se fige... puis le coup tombe : voir SabreGeant et CoupeEcran.
# - Debout (HOMME, ou sans ennemi) : un shuriken de deux mètres roule vers lui, l'agrippe et
#   l'emporte en l'air (30 dégâts, puis 10 toutes les 0,5 s) : voir ShurikenRoue.
class_name TechniqueTenChiJin
extends TechniqueCoup

enum Forme { HOMME, CIEL, TERRE }

@export_group("Choix")
## Il vise l'ennemi qu'il vient de projeter (s), puis devant lui (degrés), puis tout près (m).
@export var memoire: float = 1.6
@export var angle_visee: float = 110.0
@export var rayon_proche: float = 4.5
## L'énergie de l'attaque de l'HOMME : la roue (30), puis ses 4 entailles de 10 (les deux autres
## coûtent leurs dégâts).
@export var energie_homme: float = 70.0

@export_group("Ciel : le kunai")
@export var scene_kunai: PackedScene
@export var degats_ciel: float = 40.0
@export var projection_ciel: float = 5.0
@export var rayon_ciel: float = 2.2
@export var vitesse_ciel: float = 27.0

@export_group("Terre : le sabre")
@export var degats_terre: float = 90.0
## Longueur (m) de la lame, et l'arc devant lui (degrés) où elle tranche.
@export var longueur_sabre: float = 5.2
@export var angle_sabre: float = 220.0
## Il glisse jusqu'à cette distance (m) de l'ennemi, au plus de tant de mètres.
@export var distance_ideale: float = 2.4
@export var glissade_max: float = 6.0
## La lame passe en ce temps (s) ; le coup tombe un souffle après (s).
@export var duree_balayage: float = 0.08
@export var suspens: float = 0.03
@export var scene_trace: PackedScene
@export var scene_entaille: PackedScene
@export var couleur_sabre: Color = Color(0.72, 0.88, 1.0)

var forme: Forme = Forme.HOMME
var cible: Ennemi = null
var sabre: SabreGeant = null
var temps: float = -1.0
var trace_posee: bool = false
var tranche: bool = false
var avant_silhouette: float = 0.0
var le_lancer := {"compte": false}


func lance_les_tirs() -> bool:
	return true


func commencer() -> void:
	cible = _choisir_la_cible()
	forme = _forme_pour(cible)
	attaque.cout_energie = _energie()
	if cible != null:
		tourner_vers(cible.global_position)
	match forme:
		Forme.CIEL:
			_animer(["Jet_Ciel"], Attaque.Geste.LANCER)
		Forme.HOMME:
			_animer(["Jet_Roue"], Attaque.Geste.LANCER)
		Forme.TERRE:
			_animer(["Jet_Sabre", "Epee_Onde_Tranchante"], Attaque.Geste.BALAYAGE)
			_montrer_le_kunai(false)
			joueur.peut_tourner = false
			sabre = SabreGeant.creer(self, longueur_sabre * combat._echelle_zone(), couleur_sabre)


# L'énergie que coûte ce lancer : les dégâts de l'attaque choisie (étape 605).
func _energie() -> float:
	match forme:
		Forme.CIEL:
			return degats_ciel
		Forme.TERRE:
			return degats_terre
	return energie_homme


func _choisir_la_cible() -> Ennemi:
	var projete := ProjectionEnnemi.dernier_projete(joueur, memoire)
	if projete != null and _forme_pour(projete) != Forme.HOMME:
		var loin := _au_sol(projete.global_position - joueur.global_position).length()
		if loin <= attaque.portee_projectile:
			return projete
	var devant := ennemi_devant(attaque.portee_projectile, angle_visee)
	if devant != null:
		return devant
	return ennemi_le_plus_proche(joueur.global_position, rayon_proche)


static func _forme_pour(ennemi: Ennemi) -> Forme:
	if ennemi == null:
		return Forme.HOMME
	if ProjectionEnnemi.est_a_terre(ennemi):
		return Forme.TERRE
	if ProjectionEnnemi.dans_les_airs(ennemi) or ProjectionEnnemi.hauteur_de(ennemi) > 0.3:
		return Forme.CIEL
	return Forme.HOMME


# L'attaque de cette forme, avec les éléments et les bonus que porte le coup.
func _attaque_de(degats: float) -> Attaque:
	var copie := attaque.copier()
	copie.degats = degats * attaque.degats / 30.0
	return copie


func frapper() -> void:
	match forme:
		Forme.CIEL:
			_lancer_le_kunai()
		Forme.HOMME:
			_lancer_la_roue()
		Forme.TERRE:
			joueur.elan = Vector3.ZERO
			temps = 0.0


func _physics_process(delta: float) -> void:
	if combat == null or combat.technique != self or forme != Forme.TERRE:
		return
	if temps < 0.0:
		_glisser_vers_la_cible(delta)
		return
	temps += delta * combat.vitesse_du_coup()
	if not is_instance_valid(sabre):
		return
	sabre.degainer(1.0)
	sabre.balayer(pow(clampf(temps / duree_balayage, 0.0, 1.0), 1.5))
	if not trace_posee and temps >= duree_balayage * 0.35:
		trace_posee = true
		_montrer_la_coupe()
	if not tranche and temps >= duree_balayage + suspens:
		tranche = true
		_trancher()
		sabre.s_effacer(0.28)


# --- Ciel et homme : les tirs -------------------------------------------------------------------

func _lancer_le_kunai() -> void:
	var ciel := _attaque_de(degats_ciel)
	ciel.projection = projection_ciel
	ciel.rayon_explosion = rayon_ciel
	ciel.vitesse_projectile = vitesse_ciel
	ciel.perforant = false
	var kunai := scene_kunai.instantiate() as KunaiCiel
	kunai.cible = cible
	if is_instance_valid(cible):
		kunai.visee = cible.global_position + Vector3.UP
	else:
		kunai.visee = joueur.global_position + joueur.direction_regard() * 6.0 + Vector3.UP * 2.0
	_lancer(kunai, ciel, CombatJoueur.HAUTEUR_TIR)


func _lancer_la_roue() -> void:
	var roue := attaque.scene_projectile.instantiate() as ShurikenRoue
	_lancer(roue, attaque, 1.0)
	EffetPonctuel.creer(ChuteProjetee.SCENE_IMPACT, lieu_des_effets(),
		Vector3(roue.global_position.x, 0.0, roue.global_position.z), 0.7,
		ImpactChute.couleur_du_sol(joueur))
	Ressenti.secouer(0.2)


func _lancer(tir: Projectile, son_attaque: Attaque, hauteur: float) -> void:
	_montrer_le_kunai(false)
	combat._preparer_projectile(tir, son_attaque, le_lancer)
	var devant := _au_sol(joueur.direction_regard()).normalized()
	if is_instance_valid(cible):
		tourner_vers(cible.global_position)
		devant = _au_sol(joueur.direction_regard()).normalized()
	tir.direction = devant
	joueur.get_parent().add_child(tir)
	tir.global_position = joueur.global_position + devant * CombatJoueur.DISTANCE_TIR \
		+ Vector3.UP * hauteur
	tir.reset_physics_interpolation()


# --- Terre : le sabre ---------------------------------------------------------------------------

# Pendant la préparation, il glisse jusqu'à l'ennemi, qui ne se relève pas.
func _glisser_vers_la_cible(delta: float) -> void:
	var reste := attaque.duree_preparation - combat.temps_dans_etat
	joueur.elan = Vector3.ZERO
	if is_instance_valid(sabre):
		# La lame commence à sortir : un éclat, à sa hanche.
		sabre.degainer(0.16 * combat._progression(attaque.duree_preparation))
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return
	ProjectionEnnemi.tenir_a_terre(cible, maxf(reste, 0.0) + duree_balayage + suspens + 0.2)
	tourner_vers(cible.global_position)
	var loin := _au_sol(cible.global_position - joueur.global_position).length()
	var a_faire := loin - distance_ideale - ChocsPhysiques.rayon(cible)
	if a_faire <= 0.05 or reste <= 0.0:
		return
	var vitesse := minf(a_faire, glissade_max) / maxf(reste, 0.05) * combat.vitesse_du_coup()
	joueur.elan = joueur.direction_regard() * minf(vitesse, 26.0)
	avant_silhouette -= delta
	if avant_silhouette <= 0.0:
		avant_silhouette = 0.045
		SilhouetteRemanente.laisser(joueur.modele_anime, Color(couleur_sabre, 0.35), 0.22)


# La lame passe : la trace, le fil sur l'écran, et le temps suspendu.
func _montrer_la_coupe() -> void:
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var gauche := Vector3.UP.cross(devant)
	TraceLame.poser(scene_trace, lieu_des_effets(),
		joueur.global_position + Vector3.UP * SabreGeant.HAUTEUR,
		Basis(devant, gauche, Vector3.UP), longueur_sabre * combat._echelle_zone(), couleur_sabre)
	CoupeEcran.jouer(joueur, _milieu() + Vector3.UP * 0.6, couleur_sabre)
	Ressenti.ralenti(0.14, 0.17)


func _milieu() -> Vector3:
	if is_instance_valid(cible):
		return cible.global_position
	return joueur.global_position + _au_sol(joueur.direction_regard()).normalized() * distance_ideale


# Le coup tombe : tous ceux que la lame a traversés.
func _trancher() -> void:
	var terre := _attaque_de(degats_terre)
	terre.recul = 3.0
	var portee := longueur_sabre * combat._echelle_zone()
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var cosinus := cos(deg_to_rad(angle_sabre / 2.0))
	for ennemi in ennemis_autour(joueur.global_position, portee):
		var vers := _au_sol(ennemi.global_position - joueur.global_position)
		if vers.length() > 1.2 and vers.normalized().dot(devant) < cosinus:
			continue
		frapper_ennemi(ennemi, terre, joueur.global_position)
	Ressenti.secouer(0.9)
	joueur.elastique.rebondir(1.2)
	# Le sol est entaillé en travers, sous la lame.
	var droite := devant.cross(Vector3.UP)
	var lieu := _milieu()
	EntailleSol.poser(scene_entaille, lieu_des_effets(),
		Vector3(lieu.x, 0.0, lieu.z) - droite * longueur_sabre * 0.55, droite,
		longueur_sabre * 1.1, Color(0.75, 0.88, 1.0))


# --- Son geste ----------------------------------------------------------------------------------

# La première de ces animations que son modèle connaît (sinon son geste) ; elle porte quand le coup
# part.
func _animer(noms: Array, geste: Attaque.Geste) -> void:
	var modele := joueur.modele_anime
	if modele == null:
		return
	var choisie := modele.description.animation_du_geste(geste)
	for nom: String in noms:
		if modele.a_l_animation(nom):
			choisie = nom
			break
	var fiche := modele.description
	var part := float(fiche.moments_du_coup.get(choisie, fiche.moment_du_coup))
	var moment := attaque.duree_preparation + 0.03
	modele.jouer_action(choisie, moment / maxf(part, 0.05) / combat.vitesse_du_coup())


func _montrer_le_kunai(oui: bool) -> void:
	var modele := joueur.modele_anime if is_instance_valid(joueur) else null
	if modele != null and combat.arme != null:
		modele.montrer_objets(combat.arme.identifiant if oui else "")


func terminer() -> void:
	_montrer_le_kunai(true)
	if forme == Forme.TERRE and is_instance_valid(joueur) and temps < 0.0:
		joueur.elan = Vector3.ZERO
