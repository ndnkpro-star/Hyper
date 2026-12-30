# endurance.gd
# L'ÉNERGIE du héros (étape 594, demande du 28/12/2026) : une barre de 300, sous sa barre de vie.
# - Une roulade coûte 50 d'énergie (Roulade.cout) ; chaque coup de l'arme, la MOITIÉ de ses dégâts
#   (Attaque.energie() ; étape 608 pour les spéciales, étape 609 pour les autres coups), au moment
#   où il frappe. Un SORT ne coûte rien (étape 608) : il part même en léthargie.
#   Ce qui ne fait pas de dégâts (Potion, Marque de rappel...) ne coûte rien non plus.
# - Le Coup de grâce qui achève un ennemi ne coûte rien (étape 610) ; la Poursuite lunaire non
#   plus, et elle rend 80 d'énergie en plus (étape 612).
# - Une esquive parfaite rend l'énergie de la roulade (étape 617).
# - Une action est permise tant qu'il reste de l'énergie, même s'il en manque un peu.
# - À 0, le héros tombe en LÉTHARGIE : plus rien de ce qui coûte de l'énergie n'est possible tant
#   que la barre n'est pas PLEINE. Elle se remplit alors plus vite : la léthargie dure toujours
#   « duree_lethargie » s (4 ; 8 avant l'étape 609), même avec une barre plus grande.
# - L'énergie revient toute seule, un court instant après la dernière dépense.
# Dessin : BarreEndurance (interface), dans la plaque du héros, et les boutons du tactile.
class_name Endurance
extends Node

const COULEUR: Color = Color(0.4, 0.86, 0.68)
const COULEUR_LETHARGIE: Color = Color(0.66, 0.6, 0.86)
# Le voile du héros pendant la léthargie, et le temps (s) entre deux rappels « Léthargie ».
const VOILE: Color = Color(0.36, 0.32, 0.56, 0.42)
const ECART_RAPPELS: float = 1.0
# « Énergie rendue » (Coup de grâce) : ce temps (s) après le coup, un peu plus gros que les autres.
const ATTENTE_DU_TEXTE: float = 0.55
const TAILLE_DU_TEXTE: int = 64
## La part de ses dégâts que coûte un coup du combo ou l'attaque chargée (étape 609)...
const PART_COUP: float = 0.5
## ... et une attaque spéciale (étape 608).
const PART_SPECIALE: float = 0.5

## L'énergie quand la barre est pleine (la Pile de Volta l'augmente, étape 611).
@export var maximum: float = 300.0
## Ce qui revient par seconde...
@export var retour_par_seconde: float = 40.0
## ... à partir de ce temps (s) après la dernière dépense.
@export var attente_du_retour: float = 0.6
## Une léthargie dure ce temps (s), de la barre vide à la barre pleine.
@export var duree_lethargie: float = 4.0

var energie: float = 300.0
var lethargie: bool = false
var temps_avant_retour: float = 0.0
# Combien de fois on a refusé une action (la barre clignote à chaque fois).
var refus: int = 0
var temps_avant_rappel: float = 0.0
# La spéciale en cours : a-t-elle achevé un ennemi, et ce qu'elle a déjà pris dans la barre.
var speciale_offerte: bool = false
var prix_de_la_speciale: float = 0.0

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
	energie = minf(energie + _retour() * delta, maximum)
	if lethargie and energie >= maximum:
		lethargie = false
		ChiffreDegats.afficher_texte(joueur, "Énergie pleine", COULEUR)


# L'énergie qui revient par seconde. En léthargie : juste ce qu'il faut pour que la barre soit
# pleine au bout de « duree_lethargie » s.
func _retour() -> float:
	if not lethargie:
		return retour_par_seconde
	return maximum / maxf(duree_lethargie - attente_du_retour, 0.1)


## Peut-on faire une action qui coûte « cout » d'énergie ? (Ce qui ne coûte rien : toujours.)
func permet(cout: float) -> bool:
	return cout <= 0.0 or not lethargie


## Ce que coûte un coup de l'arme : la moitié de ses dégâts.
static func cout_du_coup(attaque: Attaque, speciale: bool) -> float:
	return attaque.energie() * (PART_SPECIALE if speciale else PART_COUP)


## La spéciale peut-elle partir ? Sinon (léthargie), on le rappelle au joueur. (Une utilisation
## gratuite ne coûte rien : elle part même en léthargie.)
func permet_la_speciale(attaque: Attaque) -> bool:
	if SpecialeOfferte.nombre(joueur) > 0 or permet(cout_du_coup(attaque, true)):
		return true
	refuser()
	return false


## Un coup de l'arme vient de frapper (étape 605) : on paie son prix. Un coup coupé avant de
## frapper n'a donc rien coûté ; une spéciale gratuite, ou rendue (personne à toucher), non plus.
## (On paie juste APRÈS la frappe : on sait déjà si le Coup de grâce a achevé sa cible.)
func payer_le_coup(combat: CombatJoueur) -> void:
	var speciale := combat.partie_en_cours == Arme.Partie.SPECIALE
	if combat.attaque_en_cours == null \
			or (speciale and (combat.speciale_gratuite or combat.speciale_rendue)):
		return
	if speciale and speciale_offerte:
		# (Une énergie gagnée en plus est déjà annoncée.)
		if combat.attaque_en_cours.energie_gagnee_si_victoire <= 0.0:
			_annoncer("Énergie rendue")
		return
	var avant := energie
	depenser(cout_du_coup(combat.attaque_en_cours, speciale))
	if speciale:
		prix_de_la_speciale = avant - energie


## Une nouvelle spéciale part : elle n'a encore rien achevé, ni rien coûté.
func commencer_la_speciale() -> void:
	speciale_offerte = false
	prix_de_la_speciale = 0.0


## Le héros vient de vaincre un ennemi. Une spéciale réglée ainsi (« Energie Rendue Si Victoire » :
## le Coup de grâce, la Poursuite lunaire) qui l'a achevé ne coûte rien, et donne peut-être de
## l'énergie en plus (« Energie Gagnee Si Victoire »).
func quand_ennemi_vaincu(ennemi: Node3D) -> void:
	var attaque := joueur.combat.arme.attaque_speciale
	if speciale_offerte or attaque == null or not attaque.energie_rendue_si_victoire \
			or not ObjetSoinSpeciale.acheve_par_la_speciale(ennemi):
		return
	speciale_offerte = true
	var gagnee := attaque.energie_gagnee_si_victoire
	if prix_de_la_speciale + gagnee <= 0.0:
		return
	# Coop : la mort de l'ennemi arrive par le réseau, un peu après le coup. Il est déjà payé : on
	# rend ce qu'il a pris (et la léthargie qu'il a pu causer s'arrête).
	energie = minf(energie + prix_de_la_speciale + gagnee, maximum)
	if prix_de_la_speciale > 0.0 or energie >= maximum:
		lethargie = false
	_annoncer("+%d d'énergie" % roundi(gagnee) if gagnee > 0.0 else "Énergie rendue")


# (Un peu après le coup : le gros chiffre de ses dégâts passe d'abord, il cacherait le texte.)
func _annoncer(texte: String) -> void:
	get_tree().create_timer(ATTENTE_DU_TEXTE, false).timeout.connect(func() -> void:
		ChiffreDegats.afficher_texte(joueur, texte, COULEUR, TAILLE_DU_TEXTE))


## Une barre plus grande jusqu'à la fin de la partie (la Pile de Volta) : la place en plus arrive
## pleine.
func agrandir(en_plus: float) -> void:
	maximum += en_plus
	energie = minf(energie + en_plus, maximum)


## Rend l'énergie d'une action (l'esquive parfaite) : la léthargie qu'elle a pu causer s'arrête.
func rendre(quantite: float) -> void:
	if quantite <= 0.0:
		return
	energie = minf(energie + quantite, maximum)
	temps_avant_retour = 0.0
	lethargie = false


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
	# (Un court instant après : une esquive parfaite peut encore rendre l'énergie de la roulade.)
	get_tree().create_timer(EsquiveParfaite.FENETRE, false).timeout.connect(func() -> void:
		if lethargie:
			ChiffreDegats.afficher_texte(joueur, "Léthargie !", COULEUR_LETHARGIE))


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
	var secondes := (maximum - energie) / maxf(_retour(), 0.01)
	return Vector2(1.0 - part(), secondes + maxf(temps_avant_retour, 0.0))
