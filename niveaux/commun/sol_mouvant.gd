# sol_mouvant.gd
# Un morceau de sol qui TRANSPORTE ce qui est dessus (étape 461, règle de l'Horlogerie) : base du
# tapis roulant (TapisRoulant) et de la grande roue (GrandeRoue). Rien de solide : c'est un dessin
# à plat, et un calcul (« suis-je dessus ? à quelle vitesse va-t-il ici ? »).
# Tout passe par deux fonctions, à appeler une fois par pas de physique :
# - SolMouvant.transporter(corps, delta) : le héros, les ennemis, les alliés (les pieds au sol) ;
# - SolMouvant.vitesse_sous(point) : les tirs, déviés en passant au-dessus.
# Sans sol mouvant dans la salle (tous les autres mondes), elles ne font rien.
# La FOUDRE inverse son sens : un ennemi ou le héros touché par la foudre dessus, un éclair du
# Paratonnerre (SolMouvant.foudroyer).
# Le Banquier du temps (étape 503) les ARRÊTE tous pendant sa Grande aiguille (tout_arreter).
class_name SolMouvant
extends Node3D

## Hauteur (m) du dessin : au-dessus des dalles, sous tous les cercles des attaques.
const HAUTEUR: float = 0.01
## Temps (s) avant de pouvoir être inversé de nouveau.
const PAUSE_INVERSION: float = 2.5
## Il ralentit puis repart dans l'autre sens : part de vitesse gagnée par seconde.
const FREINAGE: float = 3.0
const COULEUR_FOUDRE: Color = Color(0.7, 0.75, 1.0)
const FICHIER_FOUDRE: String = "elements/foudre.tres"

# Les sols mouvants de la salle en cours.
static var _actifs: Array[Node3D] = []

var vitesse: float = 2.2
# 1 ou -1 (et entre les deux pendant qu'il change de sens).
var sens: float = 1.0
var sens_voulu: float = 1.0
var avant_inversion: float = 0.0
# Vrai : le mécanisme est bloqué, il ralentit jusqu'à s'arrêter (il repart ensuite dans son sens).
var arrete: bool = false
# Il s'allume quand la foudre le frappe, puis s'éteint (1 à 0).
var eclat: float = 0.0
var matiere: ShaderMaterial = null


# Déplace ce corps avec le sol sur lequel il marche. Un mouvement à part : sa propre vitesse
# (velocity) n'y est pas mêlée, donc ses animations de marche ne changent pas.
static func transporter(corps: CharacterBody3D, delta: float) -> void:
	if _actifs.is_empty() or not corps.is_on_floor():
		return
	# Ce qui ne marche jamais (le Coucou contre son mur) est fixé au sol : il ne glisse pas.
	if corps is Ennemi and (corps as Ennemi).vitesse <= 0.0:
		return
	var portee := vitesse_sous(corps.global_position)
	if portee != Vector3.ZERO:
		corps.move_and_collide(portee * delta)


# La vitesse du sol à cet endroit (zéro s'il ne bouge pas).
static func vitesse_sous(point: Vector3) -> Vector3:
	var total := Vector3.ZERO
	for noeud in _actifs:
		var sol := noeud as SolMouvant
		if sol.contient(point):
			total += sol.vitesse_au_point(point)
	return total


# La foudre frappe ici : le sol mouvant touché change de sens.
static func foudroyer(point: Vector3) -> void:
	for noeud in _actifs:
		var sol := noeud as SolMouvant
		if sol.contient(point):
			sol.inverser()


# Un coup vient de toucher quelqu'un ici : s'il porte la foudre, le sol sous lui s'inverse.
static func quand_coup_recu(point: Vector3, coup: Coup) -> void:
	if _actifs.is_empty():
		return
	for element in coup.elements:
		if element != null and element.resource_path.ends_with(FICHIER_FOUDRE):
			foudroyer(point)
			return


# Bloque (vrai) ou relance (faux) tous les sols mouvants de la salle.
static func tout_arreter(oui: bool) -> void:
	for noeud in _actifs:
		(noeud as SolMouvant).arrete = oui


func _enter_tree() -> void:
	_actifs.append(self)


func _exit_tree() -> void:
	_actifs.erase(self)


func _physics_process(delta: float) -> void:
	avant_inversion = maxf(avant_inversion - delta, 0.0)
	sens = move_toward(sens, 0.0 if arrete else sens_voulu, FREINAGE * delta)


func _process(delta: float) -> void:
	_faire_avancer_le_dessin(delta)
	if eclat > 0.0:
		eclat = maxf(eclat - delta * 1.6, 0.0)
		matiere.set_shader_parameter(&"eclat", eclat)


func sens_de_depart(valeur: float) -> void:
	sens = valeur
	sens_voulu = valeur


func inverser() -> void:
	if avant_inversion > 0.0:
		return
	avant_inversion = PAUSE_INVERSION
	sens_voulu = -sens_voulu
	eclat = 1.0
	_gresiller()


# --- Crochets (remplacés par le tapis et par la roue) ------------------------------------------

func contient(_point: Vector3) -> bool:
	return false


func vitesse_au_point(_point: Vector3) -> Vector3:
	return Vector3.ZERO


# Où le décor ne doit rien poser : (x, z, rayon), dans la salle.
func places() -> Array[Vector3]:
	return []


func _faire_avancer_le_dessin(_delta: float) -> void:
	pass


# De petits éclairs courent dessus.
func _gresiller() -> void:
	pass


# --- Outils ----------------------------------------------------------------------------------

# Le dessin à plat, avec son shader (un matériau par sol : chacun avance à son rythme).
func _dessiner(forme: Mesh, shader: Shader) -> void:
	matiere = ShaderMaterial.new()
	matiere.shader = shader
	var dessin := MeshInstance3D.new()
	dessin.name = "Dessin"
	dessin.mesh = forme
	dessin.material_override = matiere
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dessin)


func _petit_eclair(depart: Vector3, arrivee: Vector3) -> void:
	TraitLumineux.petit_eclair(get_parent(), to_global(depart), to_global(arrivee), COULEUR_FOUDRE)
