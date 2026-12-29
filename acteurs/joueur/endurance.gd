# endurance.gd
# L'ÉNERGIE du héros (étape 594, demande du 28/12/2026) : une barre de 300, sous sa barre de vie.
# - Une roulade coûte 50 d'énergie (Roulade.cout) ; chaque coup de l'arme, ses dégâts (étape 605,
#   Attaque.energie()), au moment où il frappe. Une SPÉCIALE ne coûte que la moitié des siens et un
#   SORT ne coûte rien (étape 608, demande du 29/12/2026) : il part même en léthargie.
#   Ce qui ne fait pas de dégâts (Potion, Marque de rappel...) ne coûte rien non plus.
# - Une action est permise tant qu'il reste de l'énergie, même s'il en manque un peu.
# - À 0, le héros tombe en LÉTHARGIE : plus rien de ce qui coûte de l'énergie n'est possible tant
#   que la barre n'est pas PLEINE.
# - L'énergie revient toute seule, un court instant après la dernière dépense.
# Dessin : BarreEndurance (interface), dans la plaque du héros, et les boutons du tactile.
class_name Endurance
extends Node

const COULEUR: Color = Color(0.4, 0.86, 0.68)
const COULEUR_LETHARGIE: Color = Color(0.66, 0.6, 0.86)
# Le voile du héros pendant la léthargie, et le temps (s) entre deux rappels « Léthargie ».
const VOILE: Color = Color(0.36, 0.32, 0.56, 0.42)
const ECART_RAPPELS: float = 1.0
## La part de ses dégâts qu'une attaque spéciale coûte (étape 608 ; les autres coups : 1).
const PART_SPECIALE: float = 0.5

## L'énergie quand la barre est pleine.
@export var maximum: float = 300.0
## Ce qui revient par seconde...
@export var retour_par_seconde: float = 40.0
## ... à partir de ce temps (s) après la dernière dépense.
@export var attente_du_retour: float = 0.6

var energie: float = 300.0
var lethargie: bool = false
var temps_avant_retour: float = 0.0
# Combien de fois on a refusé une action (la barre clignote à chaque fois).
var refus: int = 0
var temps_avant_rappel: float = 0.0

@onready var joueur: Joueur = get_parent() as Joueur


func _ready() -> void:
	energie = maximum


func _physics_process(delta: float) -> void:
	temps_avant_rappel = maxf(temps_avant_rappel - delta, 0.0)
	if energie >= maximum:
		return
	if temps_avant_retour > 0.0:
		temps_avant_retour -= delta
		return
	energie = minf(energie + retour_par_seconde * delta, maximum)
	if lethargie and energie >= maximum:
		lethargie = false
		ChiffreDegats.afficher_texte(joueur, "Énergie pleine", COULEUR)


## Peut-on faire une action qui coûte « cout » d'énergie ? (Ce qui ne coûte rien : toujours.)
func permet(cout: float) -> bool:
	return cout <= 0.0 or not lethargie


## Ce que coûte un coup de l'arme : ses dégâts, ou la moitié si c'est la spéciale.
static func cout_du_coup(attaque: Attaque, speciale: bool) -> float:
	return attaque.energie() * (PART_SPECIALE if speciale else 1.0)


## La spéciale peut-elle partir ? Sinon (léthargie), on le rappelle au joueur. (Une utilisation
## gratuite ne coûte rien : elle part même en léthargie.)
func permet_la_speciale(attaque: Attaque) -> bool:
	if SpecialeOfferte.nombre(joueur) > 0 or permet(cout_du_coup(attaque, true)):
		return true
	refuser()
	return false


## Un coup de l'arme vient de frapper (étape 605) : on paie son prix. Un coup coupé avant de
## frapper n'a donc rien coûté ; une spéciale gratuite, ou rendue (personne à toucher), non plus.
func payer_le_coup(combat: CombatJoueur) -> void:
	var speciale := combat.partie_en_cours == Arme.Partie.SPECIALE
	if combat.attaque_en_cours == null \
			or (speciale and (combat.speciale_gratuite or combat.speciale_rendue)):
		return
	depenser(cout_du_coup(combat.attaque_en_cours, speciale))


## Une barre pleine, tout de suite (essais et photos).
func remplir() -> void:
	energie = maximum
	lethargie = false


## Dépense de l'énergie. S'il n'en reste plus : léthargie.
func depenser(cout: float) -> void:
	if cout <= 0.0:
		return
	energie = maxf(energie - cout, 0.0)
	temps_avant_retour = attente_du_retour
	if energie > 0.0 or lethargie:
		return
	lethargie = true
	temps_avant_rappel = ECART_RAPPELS
	ChiffreDegats.afficher_texte(joueur, "Léthargie !", COULEUR_LETHARGIE)


## Le joueur vient d'essayer une action trop fatigante : on le lui rappelle.
func refuser() -> void:
	refus += 1
	if temps_avant_rappel > 0.0:
		return
	temps_avant_rappel = ECART_RAPPELS
	ChiffreDegats.afficher_texte(joueur, "Léthargie", COULEUR_LETHARGIE)


## La part remplie de la barre (0 à 1).
func part() -> float:
	return clampf(energie / maxf(maximum, 1.0), 0.0, 1.0)


## La fin de la léthargie, pour les boutons : x = la part qui manque, y = les secondes à attendre
## (Vector2.ZERO hors léthargie).
func attente() -> Vector2:
	if not lethargie:
		return Vector2.ZERO
	var secondes := (maximum - energie) / maxf(retour_par_seconde, 0.01)
	return Vector2(1.0 - part(), secondes + maxf(temps_avant_retour, 0.0))
