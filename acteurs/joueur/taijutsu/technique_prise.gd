# technique_prise.gd
# Prise de lutte (étape 421, 2e spéciale du Taijutsu) : le héros ATTRAPE l'ennemi le plus proche
# devant lui (il est tiré contre lui et ne peut plus agir), puis le LANCE sur un autre ennemi
# (le plus proche, de préférence devant ; sinon droit devant). À l'arrivée, le lancé et tous les
# ennemis autour prennent le coup de la spéciale et sont sonnés (ChuteLutte).
# Sur un boss (ou mini-boss) : pas de prise, mais un coup très fort (× « facteur_boss »).
# Personne à attraper : la spéciale est rendue tout de suite.
class_name TechniquePrise
extends TechniqueCoup

## Où chercher l'ennemi à attraper : devant (m, cône en degrés), sinon tout autour (m).
@export var portee_prise: float = 2.6
@export var angle_prise: float = 120.0
@export var portee_autour: float = 2.0
## Le temps (s) où l'ennemi est tiré contre le héros avant d'être lancé.
@export var duree_prise: float = 0.25
## Où chercher l'ennemi sur qui le lancer (m) ; personne : lancé droit devant, à cette distance.
@export var portee_lancer: float = 8.0
@export var distance_sans_cible: float = 5.0
## Le choc à l'arrivée : rayon (m) et statut (Sonné).
@export var rayon_chute: float = 2.2
@export var statut_chute: Statut
## L'effet à l'arrivée (une scène EffetPonctuel), sa taille et sa couleur.
@export var scene_chute: PackedScene
@export var couleur: Color = Color(1.0, 0.75, 0.4)
## Contre un boss : dégâts de la spéciale × ce nombre.
@export var facteur_boss: float = 3.0
## Le statut qui retient l'ennemi attrapé (Projeté : il ne bouge plus).
@export var statut_prise: Statut
## Les animations (faites par l'atelier 3D) de la prise et du lancer.
@export var animation_lancer: String = "Taijutsu_Prise_Lancer"

var prise: Ennemi = null
var temps: float = 0.0
var duree: float = 0.25


func frapper() -> void:
	var cible := ennemi_devant(portee_prise, angle_prise)
	if cible == null:
		cible = ennemi_le_plus_proche(joueur.global_position, portee_autour)
	if cible == null:
		# Rien à attraper : la spéciale n'est pas perdue.
		combat.recharge_speciale = 0.0
		ChiffreDegats.afficher_texte(joueur, "Personne à saisir", couleur)
		finir_la_frappe()
		return
	tourner_vers(cible.global_position)
	if not ProjectionEnnemi.peut_projeter(cible):
		# Un boss ne se soulève pas : un coup très fort à la place.
		frapper_ennemi(cible, attaque, joueur.global_position, attaque.degats * facteur_boss)
		_poser_effet(cible.global_position)
		finir_la_frappe()
		return
	prise = cible
	if statut_prise != null:
		prise.statuts.appliquer(statut_prise, null)
	temps = 0.0
	duree = duree_prise / maxf(joueur.facteur_vitesse_attaque, 0.1)


func _physics_process(delta: float) -> void:
	if prise == null:
		return
	if not is_instance_valid(prise) or prise.etat == Ennemi.Etat.MORT:
		prise = null
		finir_la_frappe()
		return
	temps += delta
	# L'ennemi est tiré contre le héros (juste devant lui).
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var place := joueur.global_position + devant * 0.9
	var vers := _au_sol(place - prise.global_position)
	prise.recul = (vers / maxf(duree - temps, 0.05)).limit_length(14.0)
	if temps >= duree:
		_lancer()


func _lancer() -> void:
	var lance := prise
	prise = null
	lance.recul = Vector3.ZERO
	var depart := lance.global_position
	var arrivee := depart + _au_sol(joueur.direction_regard()).normalized() * distance_sans_cible
	var cible := _ennemi_ou_lancer(lance)
	if cible != null:
		arrivee = cible.global_position
	tourner_vers(arrivee)
	jouer_animation(animation_lancer, Attaque.Geste.LANCER, 0.35)
	var sens := _au_sol(arrivee - depart)
	var distance := maxf(sens.length(), 1.5)
	ProjectionEnnemi.projeter(lance, sens, distance, joueur)
	ChuteLutte.suivre(lance, self, distance)
	finir_la_frappe()


# Sur qui lancer l'ennemi attrapé : le plus proche devant le héros, sinon le plus proche autour.
func _ennemi_ou_lancer(lance: Ennemi) -> Ennemi:
	var cible := ennemi_devant(portee_lancer, 120.0, [lance])
	if cible == null:
		cible = ennemi_le_plus_proche(joueur.global_position, portee_lancer, [lance])
	return cible


func _poser_effet(lieu: Vector3) -> void:
	if scene_chute != null:
		EffetPonctuel.creer(scene_chute, lieu_des_effets(), lieu + Vector3.UP * 0.3, rayon_chute, couleur)


func terminer() -> void:
	# Coupé pendant la prise (roulade...) : l'ennemi est relâché.
	if is_instance_valid(prise):
		prise.recul = Vector3.ZERO
	prise = null
