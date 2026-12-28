# technique_grace.gd
# COUP DE GRÂCE (étape 520, la spéciale de l'épée, demande du 24/12/2026) : quand un ennemi est À
# TERRE (projeté, ou étourdi : voir ProjectionEnnemi.est_a_terre), le héros saute sur lui, où qu'il
# soit dans la salle, et lui plante l'épée dans le ventre (100 dégâts).
# - Le saut se fait pendant la préparation du coup : le héros est placé par la technique (il passe
#   au-dessus des murs et des ennemis) et rien ne peut le toucher.
# - Étape 591 (demande du 28/12/2026) : un ennemi encore en l'air (projeté, soulevé, ou qui
#   bascule) ne compte PAS : il faut attendre qu'il ait touché le sol (avant, le coup partait
#   pendant son vol).
# - Pendant le saut, l'ennemi visé ne se relève pas.
# - Personne à terre : rien ne se passe, la spéciale est rendue.
# Étape 529 (« plus rapide et dynamique ») : il décolle d'un coup dans la poussière, fait un salto
# en montant, se suspend un court instant, puis PLONGE lame la première ; des silhouettes dorées
# restent derrière lui, et l'impact ouvre un anneau de lumière.
# Étape 540 : si sa cible n'est pas encore couchée quand il arrive au-dessus (un ennemi tout juste
# relevé qui retombe), son animation (atelier 3D) attend avec lui, l'épée retournée.
# Étape 547 : une fois lancé, il aboutit TOUJOURS. L'ennemi se relevait (ou vient de se relever) :
# il retombe à la renverse sous le héros (avant, il finissait de se relever et le héros restait figé
# en l'air plus d'une seconde). L'ennemi disparaît pendant le saut : un autre à terre prend sa
# place ; personne d'autre : la spéciale est rendue. Et un LISERÉ bleu suit la lame qui plonge.
class_name TechniqueGrace
extends TechniqueEpee

## Hauteur (m) du saut : tant, plus un peu par mètre à parcourir, jusqu'au maximum.
@export var hauteur_saut: float = 1.7
@export var hauteur_par_metre: float = 0.14
@export var hauteur_max: float = 3.4
## Il attend en haut du saut, au plus ce temps (s), que l'ennemi soit couché.
@export var attente_max: float = 1.4
## L'ennemi reste cloué au sol après le coup (s).
@export var duree_cloue: float = 0.35
## Le salto finit à cette part du saut ; au-dessus de sa cible à celle-ci.
@export var fin_du_salto: float = 0.48
@export var arrivee_au_dessus: float = 0.78
## Une silhouette dorée derrière lui tous les tant de secondes.
@export var intervalle_silhouettes: float = 0.045
## Le liseré du plongeon (une scène TraceLame), sa taille (m), et la part du saut où il part.
@export var scene_plongeon: PackedScene
@export var taille_plongeon: float = 2.7
@export var part_plongeon: float = 0.6
## L'effet au sol sous l'ennemi (une scène EffetPonctuel) et sa taille (m).
@export var scene_impact: PackedScene
@export var taille_impact: float = 2.2

var cible: Ennemi = null
var depart: Vector3 = Vector3.ZERO
# La part du saut où ce trajet a commencé (0, ou plus s'il a changé de cible en route).
var part_depart: float = 0.0
var plongeon_trace: bool = false
var hauteur: float = 0.0
var sommet: float = 1.7
var attente: float = 0.0
var suspendu: bool = false
var tour: float = 0.0
var avant_silhouette: float = 0.0
var frappe: bool = false
# La vitesse de l'animation du coup, gardée pendant qu'elle est figée (0 = elle avance).
var vitesse_du_geste: float = 0.0
# Ce que la technique change, à rendre à la fin.
var protege: bool = false
var sans_collision: Ennemi = null


func commencer() -> void:
	cible = _ennemi_a_achever()
	if cible == null:
		ChiffreDegats.afficher_texte(joueur, _pourquoi_personne(), couleur())
		# Coupé avant de frapper : CombatJoueur.interrompre() rend la spéciale.
		combat.interrompre.call_deferred()
		return
	depart = joueur.global_position
	var chemin := _au_sol(cible.global_position - depart).length()
	sommet = minf(hauteur_saut + chemin * hauteur_par_metre, hauteur_max)
	joueur.peut_tourner = false
	joueur.invulnerable = true
	protege = true
	_viser(cible)
	EffetPonctuel.creer(scene_impact, lieu_des_effets(), depart, 0.9,
		ImpactChute.couleur_du_sol(joueur))


# Sans cible, la recharge ne part pas.
func retient_la_recharge() -> bool:
	return cible == null


# L'ennemi à terre le plus proche ; sinon, le plus proche de ceux qui viennent tout juste de se
# relever (il retombera sous le héros). Jamais un ennemi encore en l'air.
func _ennemi_a_achever() -> Ennemi:
	var debout: Ennemi = null
	for ennemi in ennemis_autour(joueur.global_position, 1000.0):
		if ProjectionEnnemi.est_a_terre(ennemi):
			return ennemi
		if debout == null and ProjectionEnnemi.juste_debout(ennemi):
			debout = ennemi
	return debout


# Ce qu'on dit au joueur : un ennemi va retomber (c'est juste trop tôt), ou personne n'est à terre.
func _pourquoi_personne() -> String:
	for ennemi in ennemis_autour(joueur.global_position, 1000.0):
		if ProjectionEnnemi.dans_les_airs(ennemi):
			return "Pas encore à terre"
	return "Personne à terre"


# C'est lui, sa cible : il reste (ou retombe) à terre jusqu'au coup, et ne le gêne plus.
func _viser(ennemi: Ennemi) -> void:
	_rendre_la_collision()
	cible = ennemi
	ProjectionEnnemi.recoucher(cible)
	_tenir_la_cible()
	joueur.add_collision_exception_with(cible)
	cible.add_collision_exception_with(joueur)
	sans_collision = cible
	tourner_vers(cible.global_position)


# Il ne se relèvera pas avant d'être frappé.
func _tenir_la_cible() -> void:
	var reste := attaque.duree_preparation - combat.temps_dans_etat
	ProjectionEnnemi.tenir_a_terre(
		cible, ProjectionEnnemi.temps_avant_le_sol(cible) + maxf(reste, 0.0) + duree_cloue)


# Vaincu (ou parti) avant le coup : un autre ennemi à terre prend sa place.
func _changer_de_cible(part: float) -> void:
	var autre := _ennemi_a_achever()
	if autre == null:
		cible = null
		return
	depart = joueur.global_position
	part_depart = part
	_viser(autre)


func _physics_process(delta: float) -> void:
	if not protege or combat.technique != self:
		return
	if combat.etat != CombatJoueur.Etat.PREPARATION:
		return
	var duree := attaque.duree_preparation
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		_changer_de_cible(combat._progression(duree))
	# En haut du saut, il attend que l'ennemi soit couché (relevé de justesse, il retombe).
	var plongeon := duree * 0.5 / combat.vitesse_du_coup()
	if cible != null and attente < attente_max and combat.temps_dans_etat > duree * 0.5 \
			and not plongeon_trace and ProjectionEnnemi.temps_avant_le_sol(cible) > plongeon:
		attente += delta
		suspendu = true
		combat.temps_dans_etat = duree * 0.5
		_figer_le_geste(delta)
	elif suspendu:
		suspendu = false
		_reprendre_le_geste()
		_tenir_la_cible()
	var part := combat._progression(duree)
	hauteur = sommet * _courbe_du_saut(part)
	tour = TAU * smoothstep(0.0, fin_du_salto, part)
	_laisser_une_silhouette(delta)
	if cible == null:
		return
	var arrivee := _place_sur(cible)
	var au_dessus := maxf(arrivee_au_dessus, minf(part_depart + 0.2, 1.0))
	var place := depart.lerp(arrivee, smoothstep(part_depart, au_dessus, part))
	joueur.invulnerable = true
	joueur.elan = Vector3.ZERO
	joueur.velocity = Vector3.ZERO
	joueur.global_position = Vector3(place.x, depart.y, place.z)
	tourner_vers(cible.global_position)
	if not plongeon_trace and part >= part_plongeon:
		plongeon_trace = true
		_tracer_le_plongeon(arrivee)


# Le liseré : un grand croissant bleu qui suit la lame, de derrière sa tête jusqu'au sol, là où il
# va retomber.
func _tracer_le_plongeon(arrivee: Vector3) -> void:
	if scene_plongeon == null:
		return
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var haut := _haut_de_la_trace(devant)
	TraceLame.poser(scene_plongeon, lieu_des_effets(), arrivee + Vector3.UP * hauteur_trace,
		Basis(devant, haut, devant.cross(haut)), taille_plongeon * combat._echelle_zone(), couleur())


# Son animation s'arrête sur l'image du moment (« delta » : ce temps d'attente ne compte pas dans
# la durée du geste).
func _figer_le_geste(delta: float) -> void:
	var modele := joueur.modele_anime
	if modele == null or modele.lecteur == null or modele.action != attaque.animation:
		return
	if vitesse_du_geste <= 0.0:
		vitesse_du_geste = modele.lecteur.speed_scale
		modele.lecteur.speed_scale = 0.0
	modele.temps_action += delta


func _reprendre_le_geste() -> void:
	if vitesse_du_geste <= 0.0:
		return
	var modele := joueur.modele_anime
	# (Si un autre geste a commencé entre-temps, il a déjà sa propre vitesse.)
	if modele != null and modele.lecteur != null and modele.action == attaque.animation:
		modele.lecteur.speed_scale = vitesse_du_geste
	vitesse_du_geste = 0.0


# Il monte très vite, ralentit en haut, puis plonge de plus en plus vite (0 = au sol, 1 = en haut).
func _courbe_du_saut(part: float) -> float:
	if part < 0.5:
		return 1.0 - pow(1.0 - part * 2.0, 2.4)
	return 1.0 - pow(part * 2.0 - 1.0, 2.6)


func _laisser_une_silhouette(delta: float) -> void:
	avant_silhouette -= delta
	if avant_silhouette > 0.0:
		return
	avant_silhouette = intervalle_silhouettes
	SilhouetteRemanente.laisser(joueur.modele_anime, Color(couleur(), 0.45), 0.3)


# Juste à côté de l'ennemi couché, du côté d'où vient le héros.
func _place_sur(ennemi: Ennemi) -> Vector3:
	var vers := _au_sol(depart - ennemi.global_position)
	if vers.length() < 0.1:
		vers = _au_sol(ennemi.direction_regard())
	var ecart := ChocsPhysiques.rayon(ennemi) + 0.3
	return au_sol(ennemi.global_position + vers.normalized() * ecart)


# L'épée se plante.
func frapper() -> void:
	frappe = true
	hauteur = 0.0
	tour = 0.0
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		# Plus personne à achever : la spéciale n'est pas perdue.
		combat._rendre_la_speciale()
		return
	joueur.reset_physics_interpolation()
	ProjectionEnnemi.plaquer(cible)
	ProjectionEnnemi.tenir_a_terre(cible, duree_cloue)
	var lieu := cible.global_position
	frapper_ennemi(cible, attaque, joueur.global_position)
	EffetPonctuel.creer(scene_impact, lieu_des_effets(), lieu, taille_impact,
		ImpactChute.couleur_du_sol(joueur))
	# L'anneau de lumière et ses étincelles.
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, lieu_des_effets(), lieu, 2.4, couleur())
	_tracer_la_lame(lieu)
	joueur.elastique.rebondir(1.3)
	Ressenti.secouer(0.55)
	Ressenti.ralenti(0.25, 0.1)


# Un grand trait de lumière vertical, face à l'écran, là où l'épée s'enfonce.
func _tracer_la_lame(lieu: Vector3) -> void:
	var camera := get_viewport().get_camera_3d()
	if scene_trace == null or camera == null:
		return
	var base := camera.global_basis.orthonormalized()
	TraceLame.poser(scene_trace, lieu_des_effets(), lieu + base.z * 0.4, base, taille_trace, couleur())


func terminer() -> void:
	hauteur = 0.0
	tour = 0.0
	if not is_instance_valid(joueur):
		return
	_reprendre_le_geste()
	if protege:
		rendre_vulnerable()
		protege = false
		joueur.reset_physics_interpolation()
	_rendre_la_collision()


# Le héros et sa cible se cognent de nouveau.
func _rendre_la_collision() -> void:
	if is_instance_valid(sans_collision):
		joueur.remove_collision_exception_with(sans_collision)
		sans_collision.remove_collision_exception_with(joueur)
	sans_collision = null


func hauteur_du_heros() -> float:
	return hauteur


func tour_du_heros() -> float:
	return tour
