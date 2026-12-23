# diable_en_boite.gd
# Le DIABLE EN BOÎTE du Cirque des cauchemars (étape 483) : une boîte à surprise pleine de dents.
# C'est un ennemi « PROTÉGÉ », comme le Porte-dalle :
# - FERMÉ, il avance par petits bonds, et les coups ricochent (« Bloqué »), sauf une attaque
#   CHARGÉE ou SPÉCIALE : elle fait ses dégâts, brise la boîte, et il pend dehors, Groggy.
# - Tout près du héros, il SURGIT : un ou deux coups de tête, puis il rentre dans sa boîte.
#   Ouvert, il encaisse comme les autres : c'est le moment de le frapper.
# - Sa boîte brisée, il se bat ouvert un bon moment avant de pouvoir se refermer.
class_name DiableEnBoite
extends Ennemi

## Où en est sa boîte.
enum Boite { FERMEE, OUVERTURE, OUVERTE, FERMETURE, BRISEE }

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const COULEUR_BOITE := Color(0.95, 0.7, 0.22)
# Les animations de la boîte (modèle de l'atelier 3D) : durée (s), et l'instant où le couvercle ne
# protège plus (il jaillit), ou protège de nouveau (il claque).
const DUREE_OUVERTURE: float = 0.6
const MOMENT_JAILLIT: float = 0.26
const DUREE_FERMETURE: float = 0.6
const MOMENT_CLAQUE: float = 0.4
const DUREE_BRISE: float = 0.6
# « Bloqué » n'est écrit qu'une fois par INTERVALLE_BLOQUE s ; un coup bloqué le pousse à peine.
const INTERVALLE_BLOQUE: float = 0.35
const PART_RECUL_BLOQUE: float = 0.3

## Il surgit quand le héros est à moins de cette distance (m), et reste fermé au moins ce temps (s).
@export var distance_surprise: float = 2.0
@export var duree_fermee_min: float = 1.4
## Le plus de coups de tête d'affilée, et le temps (s) au bout duquel il se referme quand même.
@export var coups_max: int = 2
@export var patience_ouverte: float = 3.2
## Sa vitesse quand il est ouvert (part de sa vitesse).
@export var allure_ouverte: float = 0.7
## Temps (s) avant de pouvoir se refermer, une fois sa boîte brisée.
@export var delai_nouvelle_boite: float = 10.0

var boite: Boite = Boite.OUVERTE
var temps_de_boite: float = 0.0
var coups_restants: int = 0
var temps_sans_boite: float = 0.0
var temps_avant_bloque: float = 0.0
var brise_a_jouer: bool = false


func _ready() -> void:
	# Sa fiche à LUI : fermé, il ne réagit pas de la même façon.
	if modele != null:
		modele = modele.duplicate() as DescriptionModele
	super()


func _physics_process(delta: float) -> void:
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	super(delta)
	if miroir or etat == Etat.MORT or temps_apparition > 0.0:
		return
	_faire_vivre_la_boite(delta)


## Protégé : son couvercle est fermé.
func est_protege() -> bool:
	if etat == Etat.MORT or temps_apparition > 0.0:
		return false
	match boite:
		Boite.FERMEE:
			return true
		Boite.OUVERTURE:
			return temps_de_boite < MOMENT_JAILLIT
		Boite.FERMETURE:
			return temps_de_boite >= MOMENT_CLAQUE
	return false


# La boîte s'ouvre, se ferme, ou reste brisée tant qu'il est Groggy.
func _faire_vivre_la_boite(delta: float) -> void:
	temps_de_boite += delta
	temps_sans_boite = maxf(temps_sans_boite - delta, 0.0)
	match boite:
		Boite.OUVERTURE:
			if temps_de_boite >= DUREE_OUVERTURE or etat == Etat.ETOURDI:
				_changer_de_boite(Boite.OUVERTE)
		Boite.FERMETURE:
			if temps_de_boite >= DUREE_FERMETURE:
				_changer_de_boite(Boite.FERMEE)
			elif etat == Etat.ETOURDI and not est_protege():
				_changer_de_boite(Boite.OUVERTE)
		Boite.BRISEE:
			if not statuts.a_le_statut(STATUT_GROGGY.tag):
				_changer_de_boite(Boite.OUVERTE)
		Boite.OUVERTE:
			var fini := coups_restants <= 0 or temps_de_boite >= patience_ouverte
			if etat == Etat.POURSUITE and temps_sans_boite <= 0.0 and fini:
				_changer_de_boite(Boite.FERMETURE)


# Fermé, il s'approche ; tout près, il surgit. Il ne bouge pas pendant que la boîte s'ouvre ou se
# ferme.
func _poursuivre(delta: float) -> Vector3:
	if boite == Boite.OUVERTURE or boite == Boite.FERMETURE:
		_tourner_vers_cible(delta)
		return Vector3.ZERO
	if boite == Boite.FERMEE and temps_de_boite >= duree_fermee_min and _cible_tout_pres():
		_surgir()
		return Vector3.ZERO
	var vitesse_voulue := super(delta)
	if boite == Boite.FERMEE:
		# Déjà contre le héros : il attend son heure.
		return Vector3.ZERO if _cible_tout_pres() else vitesse_voulue
	return vitesse_voulue * allure_ouverte


func _cible_tout_pres() -> bool:
	if cible == null:
		return false
	var ecart := cible.global_position - global_position
	return Vector2(ecart.x, ecart.z).length() <= distance_surprise


# « Bouh ! »
func _surgir() -> void:
	coups_restants = randi_range(1, maxi(coups_max, 1))
	_changer_de_boite(Boite.OUVERTURE)
	ChiffreDegats.afficher_texte(self, "Bouh !", COULEUR_BOITE)


# Il ne donne ses coups de tête qu'ouvert.
func _choisir_attaque(distance: float) -> Attaque:
	if boite != Boite.OUVERTE or (coups_restants <= 0 and temps_sans_boite <= 0.0):
		return null
	return super(distance)


func _debut_attaque_active() -> void:
	coups_restants -= 1


# --- La protection ----------------------------------------------------------------------------

func recevoir_coup(coup: Coup) -> void:
	if est_protege():
		if coup.partie != Arme.Partie.CHARGEE and coup.partie != Arme.Partie.SPECIALE:
			_bloquer(coup)
			return
		_briser_la_boite()
	super(coup)


# Une zone au sol (une traînée de feu...) ne pose rien non plus sur sa boîte fermée.
func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not est_protege():
		super(element, source, nombre_cumuls)


# Le coup ricoche : aucun dégât, aucun statut, la boîte vibre.
func _bloquer(coup: Coup) -> void:
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	recul = sens * coup.recul * PART_RECUL_BLOQUE * (1.0 - resistance_recul)
	if temps_avant_bloque > 0.0:
		return
	temps_avant_bloque = INTERVALLE_BLOQUE
	ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_BOITE)
	if modele_anime != null:
		modele_anime.jouer_action("Bloque", -1.0, false)


# Le couvercle vole : il est projeté dehors, puis pend au bout de son ressort (Groggy).
func _briser_la_boite() -> void:
	temps_sans_boite = delai_nouvelle_boite
	brise_a_jouer = true
	_changer_de_boite(Boite.BRISEE)
	ChiffreDegats.afficher_texte(self, "Boîte brisée !", COULEUR_BOITE)
	Ressenti.quand_explosion()
	statuts.appliquer(STATUT_GROGGY, null, null, 1, DUREE_BRISE)


# --- Le dessin --------------------------------------------------------------------------------

func _changer_de_boite(nouvelle: Boite) -> void:
	boite = nouvelle
	temps_de_boite = 0.0
	if modele_anime == null:
		return
	var fermee := nouvelle == Boite.FERMEE or nouvelle == Boite.FERMETURE
	modele.anim_touche = "Bloque" if fermee else "Touche"
	if fermee:
		modele_anime.changer_de_posture("Ferme_boucle", "Ferme_marche")
	else:
		modele_anime.changer_de_posture("Groggy" if nouvelle == Boite.BRISEE else "")
	if nouvelle == Boite.OUVERTURE:
		modele_anime.jouer_action("Ouvre")
	elif nouvelle == Boite.FERMETURE:
		modele_anime.jouer_action("Ferme")


# Sa boîte se brise : ce geste-là, au lieu du simple « touché ».
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	if brise_a_jouer and etat == Etat.ETOURDI:
		brise_a_jouer = false
		modele_anime.jouer_action("Brise")


# Coop : où en est sa boîte.
func etat_special() -> int:
	return int(boite)


func recevoir_etat_special(code: int) -> void:
	var voulue := clampi(code, 0, Boite.size() - 1) as Boite
	if voulue != boite:
		_changer_de_boite(voulue)
