# echassier.gd
# L'ÉCHASSIER du Cirque des cauchemars (étape 466) : un clown perché sur des échasses de 1,70 m.
# - Là-haut, il est presque hors d'atteinte : les coups ne touchent que ses échasses (ils ne lui
#   font qu'une petite part de leurs dégâts, et rien ne l'interrompt).
# - Trois coups dans les jambes, et il tombe : Groggy plusieurs secondes, sans défense, et il reçoit
#   plus de dégâts. Puis il remonte sur ses échasses.
# - Il attaque en écrasant le héros sous son pied : un cercle au sol annonce où.
class_name Echassier
extends Ennemi

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const COULEUR_CHUTE := Color(1.0, 0.82, 0.4)
const COULEUR_PAS := Color(0.95, 0.25, 0.25)
# Deux coups comptent s'ils sont séparés d'au moins ce temps (s).
const ECART_COUPS: float = 0.2
# Hauteur (m) de sa barre de vie quand il est par terre.
const HAUTEUR_BARRE_AU_SOL: float = 2.2

@export var coups_pour_tomber: int = 3
## Temps (s) passé par terre.
@export var duree_au_sol: float = 4.0
## La part des dégâts qu'il reçoit, perché puis par terre.
@export var part_perche: float = 0.2
@export var part_au_sol: float = 1.5
## Le rayon (m) de son pas écrasant.
@export var rayon_du_pas: float = 1.6

var coups_dans_les_jambes: int = 0
var temps_avant_coup: float = 0.0
## 1 = tout en haut, 0 = par terre (pour le dessin).
var perche: float = 1.0
var frappe: FrappeAuSol = null
var hauteur_barre: float = 0.0
## Vrai : son dessin est par terre (sa chute a commencé, il n'est pas encore remonté).
var dessine_au_sol: bool = false


func _ready() -> void:
	# Sa fiche à LUI : par terre, il ne réagit pas et ne meurt pas de la même façon.
	if modele != null:
		modele = modele.duplicate() as DescriptionModele
	super()
	hauteur_barre = statuts.hauteur_textes - BarreVieEnnemi.ECART_SOUS_LES_STATUTS


func _physics_process(delta: float) -> void:
	super(delta)
	if etat == Etat.MORT:
		return
	_animer(delta)
	if miroir:
		return
	temps_avant_coup = maxf(temps_avant_coup - delta, 0.0)
	# Sonné en plein élan : son pas n'écrase personne.
	if etat == Etat.ETOURDI:
		_retenir_le_pas()


## Est-il tombé de ses échasses ?
func est_au_sol() -> bool:
	return statuts.a_le_statut(STATUT_GROGGY.tag)


# Quand il prépare son coup, le cercle apparaît là où se trouve sa cible.
func _poursuivre(delta: float) -> Vector3:
	var vitesse_voulue := super(delta)
	if etat == Etat.PREPARATION and cible != null:
		frappe = FrappeAuSol.new()
		frappe.attaque = attaque
		frappe.source = self
		frappe.rayon = rayon_du_pas
		frappe.delai = attaque.duree_preparation
		frappe.couleur = COULEUR_PAS
		frappe.scene_impact = null
		var place := cible.global_position
		place.y = global_position.y
		get_parent().add_child(frappe)
		frappe.global_position = place
	return vitesse_voulue


# C'est le cercle au sol qui touche.
func _toucher_les_cibles() -> void:
	pass


func _retenir_le_pas() -> void:
	if is_instance_valid(frappe) and not frappe.a_frappe:
		frappe.queue_free()
	frappe = null


func _multiplicateur_degats_recus(coup: Coup) -> float:
	return super(coup) * (part_au_sol if est_au_sol() else part_perche)


func recevoir_coup(coup: Coup) -> void:
	var debout := not est_au_sol()
	super(coup)
	if not debout and etat != Etat.MORT and modele_anime != null:
		modele_anime.jouer_action(modele.anim_touche, -1.0, false)
	if not debout or etat == Etat.MORT or temps_apparition > 0.0 or temps_avant_coup > 0.0:
		return
	temps_avant_coup = ECART_COUPS
	coups_dans_les_jambes += 1
	if coups_dans_les_jambes >= coups_pour_tomber:
		_tomber()
	else:
		ChiffreDegats.afficher_texte(
			self, "%d / %d" % [coups_dans_les_jambes, coups_pour_tomber], COULEUR_CHUTE)


func _tomber() -> void:
	coups_dans_les_jambes = 0
	_retenir_le_pas()
	ChiffreDegats.afficher_texte(self, "Patatras !", COULEUR_CHUTE)
	statuts.appliquer(STATUT_GROGGY, null, null, 1, duree_au_sol - STATUT_GROGGY.duree)


# --- Le dessin -------------------------------------------------------------------------------

# Sa barre de vie descend et remonte avec lui.
func _animer(delta: float) -> void:
	var voulu := 0.0 if est_au_sol() else 1.0
	perche = move_toward(perche, voulu, delta * (3.2 if voulu < perche else 1.6))
	var barre := get_node_or_null("BarreVie") as Node3D
	if barre != null:
		barre.position.y = lerpf(HAUTEUR_BARRE_AU_SOL, hauteur_barre, perche)
	if modele_anime != null and est_au_sol() != dessine_au_sol:
		_montrer_au_sol(not dessine_au_sol)


# « Patatras ! » : la chute, puis assis par terre, la tête qui tourne. À la fin, il se redresse.
func _montrer_au_sol(tombe: bool) -> void:
	dessine_au_sol = tombe
	modele.anim_touche = "Touche_a_terre" if tombe else "Touche"
	modele.anim_mort = "Mort_a_terre" if tombe else "Mort"
	modele_anime.changer_de_posture("A_terre" if tombe else "")
	modele_anime.jouer_action("Chute" if tombe else "Remontee")
	# (Son étourdissement commence en même temps : il ne doit pas couper la chute.)
	etat_anime = etat
