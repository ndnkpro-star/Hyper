# bouclier_magique.gd
# Le BOUCLIER MAGIQUE de l'Horlogerie (étape 481) : trois anneaux de lumière qui tournent autour
# d'un ennemi (modèle de l'atelier 3D). C'est l'effet du statut « Bouclier »
# (donnees/statuts/bouclier.tres), posé par le Planétaire sur lui-même et sur ses alliés.
# - Tant qu'il est là, les coups ne font RIEN à son porteur (« Bloqué »)...
# - ... sauf une attaque CHARGÉE ou SPÉCIALE du héros : elle CASSE le bouclier, le porteur est
#   Groggy 1,5 s, et elle fait ses dégâts (la même règle que la dalle du Porte-dalle).
# - Les malus déjà posés (une brûlure...) continuent de faire leurs dégâts.
# - Un porteur a UN bouclier au plus : donner() refuse d'en mettre un deuxième.
# bloque() est appelé au début d'Ennemi.recevoir_coup() : le bouclier marche sur tout ennemi.
class_name BouclierMagique
extends Node3D

const TAG: StringName = &"bouclier"
# (Chargé la première fois qu'il sert, et pas avec preload : ce statut contient la scène de ce
# script, Godot tournerait en rond.)
const CHEMIN_STATUT: String = "res://donnees/statuts/bouclier.tres"
const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const FICHIER: String = "res://modeles/creatures/bouclier_magique.glb"
const COULEUR := Color(0.45, 0.95, 1.0)
# Le bouclier est fait pour un ennemi de cette hauteur (m) : plus grand, il s'agrandit.
const HAUTEUR_DU_MODELE: float = 1.75
const TAILLE_MIN: float = 0.85
const TAILLE_MAX: float = 1.6
const DUREE_BRISE: float = 0.6
# Il commence à s'éteindre quand il reste ce temps (s) au statut.
const FIN: float = 0.1
# « Bloqué » n'est écrit qu'une fois par INTERVALLE_BLOQUE s ; un coup bloqué fait reculer un peu.
const INTERVALLE_BLOQUE: float = 0.35
const PART_RECUL_BLOQUE: float = 0.3

static var _statut: Statut = null

var porteur: Ennemi = null
var modele: ModeleEffet = null
var temps_avant_bloque: float = 0.0
var brise: bool = false


# Cet ennemi a-t-il un bouclier en ce moment ?
static func protege(ennemi: Ennemi) -> bool:
	return ennemi.statuts != null and ennemi.statuts.a_le_statut(TAG)


# Donne un bouclier à cet ennemi (« duree_en_plus » s de plus que la durée du statut). Faux s'il en
# a déjà un : il ne peut pas en recevoir un autre.
static func donner(ennemi: Ennemi, duree_en_plus: float = 0.0) -> bool:
	if protege(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		return false
	if _statut == null:
		_statut = load(CHEMIN_STATUT) as Statut
	ennemi.statuts.appliquer(_statut, null, null, 1, duree_en_plus)
	return true


# Un coup sur cet ennemi. Vrai = son bouclier l'arrête (il ne doit pas le recevoir).
static func bloque(ennemi: Ennemi, coup: Coup) -> bool:
	if not protege(ennemi):
		return false
	if coup.partie == Arme.Partie.CHARGEE or coup.partie == Arme.Partie.SPECIALE:
		ChiffreDegats.afficher_texte(ennemi, "Bouclier brisé !", COULEUR)
		Ressenti.quand_explosion()
		enlever(ennemi)
		ennemi.statuts.appliquer(STATUT_GROGGY, null)
		return false
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	ennemi.recul = sens * coup.recul * PART_RECUL_BLOQUE * (1.0 - ennemi.resistance_recul)
	var bouclier := _de(ennemi)
	if bouclier != null:
		bouclier._montrer_le_coup()
	return true


# Le bouclier de cet ennemi s'en va : ses anneaux volent en éclats.
static func enlever(ennemi: Ennemi) -> void:
	var bouclier := _de(ennemi)
	if bouclier != null:
		# (Le statut ne doit pas emporter le dessin : il finit son animation tout seul.)
		(ennemi.statuts.actifs[TAG] as Statuts.StatutActif).effet = null
	ennemi.statuts.retirer(TAG)
	if bouclier != null:
		bouclier._se_briser()


static func _de(ennemi: Ennemi) -> BouclierMagique:
	var actif := ennemi.statuts.actifs.get(TAG) as Statuts.StatutActif
	if actif == null or not is_instance_valid(actif.effet):
		return null
	return actif.effet as BouclierMagique


func _ready() -> void:
	porteur = get_parent() as Ennemi
	modele = ModeleEffet.creer(self, FICHIER)
	if porteur != null:
		scale = Vector3.ONE * _taille_du_porteur()
	if modele != null and modele.lecteur != null:
		modele.lecteur.animation_finished.connect(_quand_animation_finie)
		modele.jouer("Apparait")


func _physics_process(delta: float) -> void:
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	if brise or porteur == null:
		return
	# Son temps est fini : il s'éteint en éclats, sans Groggy.
	var actif := porteur.statuts.actifs.get(TAG) as Statuts.StatutActif
	if actif != null and actif.temps_restant <= FIN:
		BouclierMagique.enlever(porteur)


# D'après la hauteur de sa collision.
func _taille_du_porteur() -> float:
	var collision := porteur.get_node_or_null("Collision") as CollisionShape3D
	if collision == null or collision.shape == null:
		return 1.0
	var hauteur := HAUTEUR_DU_MODELE
	if collision.shape is CapsuleShape3D:
		hauteur = (collision.shape as CapsuleShape3D).height
	elif collision.shape is CylinderShape3D:
		hauteur = (collision.shape as CylinderShape3D).height
	elif collision.shape is BoxShape3D:
		hauteur = (collision.shape as BoxShape3D).size.y
	return clampf(hauteur / HAUTEUR_DU_MODELE, TAILLE_MIN, TAILLE_MAX)


# Un coup bloqué : les anneaux se serrent puis claquent, et « Bloqué » s'écrit.
func _montrer_le_coup() -> void:
	if temps_avant_bloque > 0.0 or brise:
		return
	temps_avant_bloque = INTERVALLE_BLOQUE
	ChiffreDegats.afficher_texte(porteur, "Bloqué", COULEUR)
	if modele != null:
		modele.jouer("Bloque")
	if porteur.modele_anime != null and porteur.etat == Ennemi.Etat.POURSUITE:
		# (Seulement si son modèle a cette animation, et sans couper son geste en cours.)
		porteur.modele_anime.jouer_action("Bloque", -1.0, false)


func _se_briser() -> void:
	brise = true
	if modele != null:
		modele.jouer("Brise")
	get_tree().create_timer(DUREE_BRISE).timeout.connect(queue_free)


func _quand_animation_finie(_nom: StringName) -> void:
	if not brise:
		modele.jouer("Tourne", 0.0, true)
