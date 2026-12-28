# veuve_minuit.gd
# LA VEUVE DE MINUIT, le boss de l'Horlogerie (étapes 506 à 508, choisie par la personne le
# 23/12/2026) : une araignée-montre de 10 m, avec 12 pattes en aiguilles, une par heure. Tout son
# combat tient dans le CADRAN QU'ELLE A SUR LE DOS (demande de la personne) :
# 1. L'AIGUILLE POINTE TOUJOURS VERS TOI : c'est là que la patte de cette heure va frapper.
# 2. TES COUPS AVANCENT L'HEURE. Fermé, le cadran la protège (« Bloqué »), mais chaque coup fait
#    tourner l'aiguille (DEGATS_PAR_HEURE dégâts = 1 heure) : la patte change, et un coup qui
#    s'annonçait sur toi passe à côté.
# 3. LE QUART ROUGE (de 9 h à minuit) : une attaque CHARGÉE ou SPÉCIALE fait sauter le cadran.
#    Dans le rouge, tout ce qu'il gardait explose, × 2, et elle s'effondre ; avant, elle est juste
#    Groggy. Trop tard, à MINUIT : ses 12 pattes frappent le sol ensemble (une onde).
# 4. DESSOUS, LE SABLIER DE RUBIS : cadran ouvert, tous les coups font FACTEUR_SABLIER fois plus de
#    dégâts. Quand il se referme, une chargée (ou une spéciale) le rouvre : le CONTRE PARFAIT.
# 5. LA GRANDE AIGUILLE quitte son dos et fait le tour de la salle : l'abri est SOUS le cadran levé.
# 6. LA COLÈRE : l'aiguille avance toute seule ; elle remonte au plafond, son ombre est un cadran
#    qui te suit, et à minuit elle tombe.
# Comment c'est fait : « l'avant » de ce nœud (-Z) est la direction de l'aiguille, pas sa tête.
# Quand l'heure avance, le nœud tourne et le corps reste en place ; puis elle pivote pour te viser.
# Ce fichier = les règles. Ce qu'on voit : CorpsVeuve (le corps, le cadran du dos), PattesVeuve
# (les 12 pattes, qui marchent toutes seules), CadranVeuve (le cadran de lumière au sol),
# GrandeAiguille et PatteAuSol (deux de ses attaques).
class_name VeuveMinuit
extends Boss

enum Couvercle { FERME, OUVERT, DEPLOYE, REFERME }
enum Plafond { NON, MONTE, SUIT, VISE, TOMBE, POSEE }

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const FOUDRE: Element = preload("res://donnees/elements/foudre.tres")
const SCENE_EXPLOSION: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const SCENE_CHUTE: PackedScene = preload("res://acteurs/effets/sorts/impact_chute.tscn")

## La banque : tant de dégâts bloqués = 1 heure ; un seul coup n'avance pas plus que ça ; un éclair
## avance d'au moins une heure.
const DEGATS_PAR_HEURE: float = 100.0
const HEURES_PAR_COUP: float = 2.0
const HEURES_PAR_ECLAIR: float = 1.0
const HEURE_ROUGE: float = 9.0
const MINUIT: float = 12.0
const ANGLE_D_UNE_HEURE: float = TAU / 12.0
## L'aiguille du dos rattrape l'heure à cette vitesse (heures par seconde).
const VITESSE_AIGUILLE: float = 9.0
## Le cadran sauté dans le rouge : les dégâts en banque lui reviennent, × ce nombre.
const FACTEUR_EXPLOSION: float = 2.0
const FACTEUR_SABLIER: float = 1.5
## Temps (s) sonnée, puis temps (s) cadran ouvert (depuis qu'il a sauté, le temps sonné compris).
const DUREE_GROGGY: float = 1.5
const CADRAN_OUVERT: float = 6.0
const DUREE_A_TERRE: float = 4.0
const CADRAN_OUVERT_ROUGE: float = 10.0
const DUREE_GROGGY_CONTRE: float = 3.0
const CADRAN_OUVERT_CONTRE: float = 6.0
## Colère : l'aiguille avance toute seule (heures par seconde).
const HEURES_PAR_SECONDE: float = 1.0
## Sous cette part de ses points de vie, la vapeur s'échappe de partout (ça ne change rien).
const SEUIL_VAPEUR: float = 0.2
## Le rayon (m) de ce qui arrête le héros, sous elle ; et la marge en plus pour les coups du héros
## (Attaque.rayon_de) : son corps est bien plus large que celui d'un ennemi normal.
const RAYON_CORPS: float = 1.9
const RAYON_TOUCHABLE: float = 1.8
## Elle ne se serre pas contre les murs (m).
const MARGE_DU_MUR: float = 2.6
## Elle cesse d'avancer à cette distance (m) de sa cible.
const DISTANCE_ARRET: float = 3.4
## Elle ne vise plus pendant la fin de l'élan (s) : seul un coup du héros dévie encore la patte.
const VISEE_FIGEE: float = 0.3
## Jusqu'à quelle distance (m) elle tente chaque attaque.
const PORTEE_PATTE: float = 6.6
const PORTEE_RONDE: float = 6.8
const ROUAGES_MIN: float = 4.0
const ROUAGES_MAX: float = 15.0
## La patte se plante là où est le héros, entre ces deux distances (m).
const PATTE_MIN: float = 3.3
const PATTE_MAX: float = 6.2
## La ronde des heures : les 12 cercles, à cette distance d'elle (m), de ce rayon (m).
const RAYON_DE_LA_RONDE: float = 4.7
const RAYON_D_UNE_PATTE: float = 1.35
## La Grande aiguille : son cadran se lève à ce moment (s) de l'élan ; la longueur (m) de l'abri.
const MOMENT_DEPLOYE: float = 0.8
const LONGUEUR_ABRI: float = 5.4
const RAYON_DU_CENTRE: float = 1.9
const DUREE_MAX_VERS_LE_CENTRE: float = 6.0
const HATE_VERS_LE_CENTRE: float = 1.6
## Le plafond : elle saute, son ombre suit le héros, s'arrête (à 9 h : le quart rouge), elle tombe.
const HAUTEUR_PLAFOND: float = 11.0
const DUREE_SAUT: float = 0.4
const DUREE_SUIVI: float = 2.4
const DUREE_VISEE: float = 0.8
const DUREE_CHUTE: float = 0.22
const VITESSE_OMBRE: float = 7.5
## Au plus un « Bloqué » toutes les tant de secondes.
const PAUSE_MESSAGE: float = 0.35
## Hauteur (m) de ses annonces (« Dans le rouge ! », « DÉRÉGLÉE ! »...).
const HAUTEUR_ANNONCES: float = 4.4
## Une annonce ne s'écrit pas plus loin (m) du héros que ça : à côté de lui, puis vers le haut de
## l'écran (téléphone debout, téléphone couché). Sinon, elle sortirait de l'écran.
const ANNONCE_DE_COTE: float = 1.6
const ANNONCE_AU_NORD_DEBOUT: float = 2.8
const ANNONCE_AU_NORD_COUCHE: float = 1.0
const COULEUR_ACIER := Color(0.78, 0.84, 0.92)
const COULEUR_OR := Color(1.0, 0.8, 0.3)
const COULEUR_ROUGE := Color(1.0, 0.32, 0.22)
const COULEUR_CONTRE := Color(0.55, 0.88, 1.0)

@export_group("Attaques de la Veuve")
@export var attaque_patte: Attaque
@export var attaque_ronde: Attaque
@export var attaque_rouages: Attaque
## La zone montrée au sol pendant qu'elle prépare ses rouages (tout l'éventail).
@export var zone_des_rouages: Attaque
@export var attaque_aiguille: Attaque
@export var attaque_minuit: Attaque
@export var attaque_plafond: Attaque
## Son cadran se referme (le moment du contre parfait : la durée de sa préparation).
@export var attaque_fermeture: Attaque
@export_group("Rythme de la Veuve")
## Temps (s) entre deux attaques, au hasard entre x et y ; × « hate_colere » une fois énervée.
@export var pause_entre_attaques: Vector2 = Vector2(0.9, 1.6)
@export var hate_colere: float = 0.6
@export var recharge_ronde: float = 7.0
@export var recharge_rouages: float = 5.0
@export var recharge_aiguille: float = 24.0
@export var recharge_plafond: float = 13.0

var couvercle: Couvercle = Couvercle.FERME
## L'heure en banque (0 à 12), et l'aiguille telle qu'on la voit (elle la rattrape).
var heures: float = 0.0
var aiguille_vue: float = 0.0
## Où regarde sa tête (radians), maintenant et au pas de physique d'avant (pour un dessin fluide).
var cap: float = 0.0
var cap_avant: float = 0.0
## Cadran ouvert : le temps (s) qu'il reste, et le temps au départ (pour le cadran au sol).
var temps_ouvert: float = 0.0
var duree_ouvert: float = CADRAN_OUVERT
var temps_a_terre: float = 0.0
## Le plafond : où elle en est, depuis quand (s), et sa hauteur (m).
var plafond: Plafond = Plafond.NON
var temps_plafond: float = 0.0
var hauteur: float = 0.0
var temps_avant_action: float = 1.2
var temps_avant_ronde: float = 4.0
var temps_avant_rouages: float = 0.0
var temps_avant_aiguille: float = 14.0
var temps_avant_plafond: float = 3.0
var temps_avant_message: float = 0.0
var derniere_attaque: Attaque = null
# Elle va au milieu de la salle pour sa Grande aiguille.
var va_au_centre: bool = false
var temps_vers_le_centre: float = 0.0
# Sa colère attend qu'elle ait fini ce qu'elle fait.
var colere_en_attente: bool = false
var fume: bool = false
# La ronde : ses 12 cercles, les pattes qui y tombent, et où elles en sont (0, levée, plantée).
var cercles: Array[PatteAuSol] = []
var pattes_de_la_ronde: Array[int] = []
var pas_de_la_ronde: Array[int] = []
# Ceux qui sont sous elle : elle ne les arrête plus tant qu'ils ne sont pas sortis.
var dessous: Array[PhysicsBody3D] = []

var habit: CorpsVeuve = null
var cadran: CadranVeuve = null
var aiguille: GrandeAiguille = null
# Où s'écrivent ses grandes annonces (une nouvelle prend la place de la dernière), et « Bloqué ».
var repere_annonces: Marker3D = null
var repere_blocages: Marker3D = null
var annonce_en_cours: ChiffreDegats = null


func _ready() -> void:
	set_meta(Attaque.META_RAYON, RAYON_TOUCHABLE)
	super()
	limites_salle = Salle.limites_du_sol(self, MARGE_DU_MUR)
	limites_cherchees = true
	cap = rotation.y
	cap_avant = cap
	habit = CorpsVeuve.new()
	habit.veuve = self
	add_child(habit)
	cadran = CadranVeuve.new()
	cadran.veuve = self
	add_child(cadran)
	repere_annonces = Marker3D.new()
	repere_annonces.position.y = HAUTEUR_ANNONCES
	add_child(repere_annonces)
	repere_blocages = Marker3D.new()
	add_child(repere_blocages)


func _exit_tree() -> void:
	# Elle disparaît (vaincue, ou on quitte la salle) : les sols de l'Horlogerie repartent.
	SolMouvant.tout_arreter(false)


# Son entrée à elle (CorpsVeuve) : une horloge au mur, qui sonne minuit et bondit. Pas de corps qui
# grandit ; le cercle au sol montre où elle va atterrir.
func _commencer_apparition() -> void:
	temps_apparition = duree_apparition
	add_child(CercleApparition.creer(couleur_entree, duree_apparition))


# Ses points de vie sont ceux de sa scène (13 000), quel que soit le monde.
func renforcer_vie(_facteur: float) -> void:
	pass


## Pendant son entrée, la caméra la suit du mur jusqu'au sol.
func point_a_filmer() -> Vector3:
	return habit.milieu() if habit != null else super()


## L'horloge du mur sonne minuit (appelée par CorpsVeuve, « ou » : le milieu du cadran).
func sonner_a_l_entree(ou: Vector3) -> void:
	repere_annonces.global_position = ou + Vector3.UP * 2.0
	_annoncer("DONG !", COULEUR_ROUGE, 72)
	Ressenti.secouer(0.6)
	EffetPonctuel.creer(SCENE_CHUTE, get_parent(), ou, 2.2, ImpactChute.couleur_du_sol(self))


## Elle a bondi du mur : elle se pose à sa place.
func se_poser_a_l_entree() -> void:
	Ressenti.quand_explosion()
	EffetPonctuel.creer(SCENE_CHUTE, get_parent(), global_position, 3.2,
		ImpactChute.couleur_du_sol(self))


func _physics_process(delta: float) -> void:
	cap_avant = cap
	if miroir or etat == Etat.MORT or temps_apparition > 0.0:
		super(delta)
		cap = rotation.y + aiguille_vue * ANGLE_D_UNE_HEURE
		return
	_compter_les_temps(delta)
	if colere_en_attente and etat == Etat.POURSUITE:
		_s_enerver()
	if en_colere and est_protege() and plafond == Plafond.NON and cible != null:
		_faire_avancer(HEURES_PAR_SECONDE * delta)
	if attaque_en_cours == attaque_aiguille and etat == Etat.PREPARATION \
			and couvercle == Couvercle.FERME and temps_dans_etat >= MOMENT_DEPLOYE:
		_deployer_le_cadran()
	_tourner_l_aiguille(delta)
	if plafond != Plafond.NON:
		_suivre_le_plafond(delta)
	var place := global_position
	super(delta)
	if is_instance_valid(aiguille):
		# Pendant la Grande aiguille, elle est vissée au sol : l'abri est contre elle.
		global_position = Vector3(place.x, global_position.y, place.z)
	if attaque_en_cours == attaque_ronde:
		_animer_la_ronde()
	elif attaque_en_cours == attaque_patte and etat == Etat.PREPARATION:
		habit.menacer(patte_de_l_heure(), _ou_frappe_la_patte(), _elan())
	cap = rotation.y + aiguille_vue * ANGLE_D_UNE_HEURE
	_laisser_passer_ceux_du_dessous()


func _compter_les_temps(delta: float) -> void:
	temps_avant_action = maxf(temps_avant_action - delta, 0.0)
	temps_avant_ronde = maxf(temps_avant_ronde - delta, 0.0)
	temps_avant_rouages = maxf(temps_avant_rouages - delta, 0.0)
	temps_avant_aiguille = maxf(temps_avant_aiguille - delta, 0.0)
	temps_avant_plafond = maxf(temps_avant_plafond - delta, 0.0)
	temps_avant_message = maxf(temps_avant_message - delta, 0.0)
	temps_a_terre = maxf(temps_a_terre - delta, 0.0)
	if couvercle == Couvercle.OUVERT:
		temps_ouvert = maxf(temps_ouvert - delta, 0.0)


# Où en est l'élan de l'attaque qu'elle prépare (0 à 1).
func _elan() -> float:
	return clampf(temps_dans_etat / maxf(attaque_en_cours.duree_preparation, 0.01), 0.0, 1.0)


# --- L'aiguille de son dos ----------------------------------------------------------------

## La patte de l'heure que montre l'aiguille (0 à 11, dans le sens d'une montre depuis sa tête).
func patte_de_l_heure() -> int:
	return posmod(floori(aiguille_vue + 0.001), CorpsVeuve.NOMBRE_DE_PATTES)


# L'aiguille rattrape l'heure. Ce nœud regarde où elle pointe : il tourne avec elle, et son corps,
# lui, ne bouge pas (voir « cap »).
func _tourner_l_aiguille(delta: float) -> void:
	var dans_la_ronde := attaque_en_cours == attaque_ronde
	if etat == Etat.ACTIVE and dans_la_ronde:
		# La ronde des heures : l'aiguille fait un tour complet, patte après patte.
		_pousser_l_aiguille(MINUIT * delta / maxf(attaque_ronde.duree_active, 0.01))
		return
	if etat == Etat.PREPARATION and dans_la_ronde:
		return
	if etat == Etat.ACTIVE and attaque_en_cours == attaque_patte:
		return
	_pousser_l_aiguille(move_toward(aiguille_vue, heures, VITESSE_AIGUILLE * delta) - aiguille_vue)


func _pousser_l_aiguille(combien: float) -> void:
	aiguille_vue += combien
	rotation.y -= combien * ANGLE_D_UNE_HEURE


# 12 h et 0 h, c'est la même place : l'aiguille revient à l'heure par le chemin le plus court.
func _prendre_le_plus_court() -> void:
	while aiguille_vue - heures > MINUIT / 2.0:
		aiguille_vue -= MINUIT
	while aiguille_vue - heures < -MINUIT / 2.0:
		aiguille_vue += MINUIT


func _remettre_a_zero() -> void:
	heures = 0.0
	_prendre_le_plus_court()


# --- Le cadran fermé : son bouclier -------------------------------------------------------

## Son cadran est fermé : seule une attaque chargée ou spéciale lui fait quelque chose.
func est_protege() -> bool:
	return couvercle == Couvercle.FERME and etat != Etat.MORT and temps_apparition <= 0.0


## L'aiguille est dans le rouge : c'est le moment de faire sauter le cadran.
func dans_le_rouge() -> bool:
	return heures >= HEURE_ROUGE


## Au plafond : on ne voit que son ombre, rien ne l'atteint.
func est_au_plafond() -> bool:
	return plafond != Plafond.NON and plafond != Plafond.POSEE


func peut_etre_touche() -> bool:
	return super() and not est_au_plafond()


func recevoir_coup(coup: Coup) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0 or est_au_plafond():
		return
	var fort := coup.est_fort()
	if est_protege():
		if not fort:
			_mettre_en_banque(coup)
			return
		_faire_sauter_le_cadran(coup)
	elif couvercle == Couvercle.REFERME and fort:
		_contrer(coup)
	super(coup)


# Ni brûlure, ni givre... à travers le cadran.
func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not est_protege() and not est_au_plafond():
		super(element, source, nombre_cumuls)


# Un coup bloqué ne lui fait rien, mais il avance l'heure. (Seulement les coups et les sorts du
# héros : ceux de ses alliés sont bloqués sans rien ajouter, pour que l'heure ne lui échappe pas.)
func _mettre_en_banque(coup: Coup) -> void:
	dernier_attaquant = coup.source
	SolMouvant.quand_coup_recu(global_position, coup)
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	ReactionCoup.etinceler(get_parent(), habit.milieu() - sens * CorpsVeuve.RAYON_BOITIER, sens,
		coup.elements, COULEUR_ACIER)
	habit.sonner()
	if coup.source is Joueur and coup.degats > 0.0:
		var gain := minf(coup.degats / DEGATS_PAR_HEURE, HEURES_PAR_COUP)
		if coup.partie < 0 and FOUDRE in coup.elements:
			gain = maxf(gain, HEURES_PAR_ECLAIR)
		_faire_avancer(gain)
	if temps_avant_message <= 0.0:
		temps_avant_message = PAUSE_MESSAGE
		# (Du côté du coup, devant ses pattes : sur le cadran, on ne pourrait pas le lire.)
		repere_blocages.global_position = global_position - sens * (CorpsVeuve.RAYON_BOITIER + 1.2)
		ChiffreDegats.afficher_bloque(repere_blocages, COULEUR_ACIER,
			"Bloqué · %d h" % floori(heures))


func _faire_avancer(combien: float) -> void:
	var avant := heures
	heures = minf(heures + combien, MINUIT)
	if avant < HEURE_ROUGE and heures >= HEURE_ROUGE:
		_annoncer("Dans le rouge !", COULEUR_ROUGE)
	if avant < MINUIT and heures >= MINUIT and etat != Etat.ETOURDI:
		# Minuit : elle laisse tomber ce qu'elle faisait, et ses 12 pattes frappent.
		_annoncer("MINUIT !", COULEUR_ROUGE, 68)
		_commencer(attaque_minuit)


func _annoncer(texte: String, couleur_texte: Color, taille: int = 56) -> void:
	if is_instance_valid(annonce_en_cours):
		annonce_en_cours.queue_free()
	if temps_apparition <= 0.0:
		repere_annonces.global_position = _place_des_annonces()
	annonce_en_cours = ChiffreDegats.afficher_texte(repere_annonces, texte, couleur_texte, taille)


# Au-dessus d'elle, mais jamais hors de l'écran (la caméra suit le héros).
func _place_des_annonces() -> Vector3:
	var ou := global_position + Vector3.UP * HAUTEUR_ANNONCES
	if cible != null:
		var ici := cible.global_position
		var au_nord := ANNONCE_AU_NORD_DEBOUT if Ecran.portrait else ANNONCE_AU_NORD_COUCHE
		ou.x = clampf(ou.x, ici.x - ANNONCE_DE_COTE, ici.x + ANNONCE_DE_COTE)
		ou.z = clampf(ou.z, ici.z - au_nord, ici.z + au_nord)
	return ou


# Une chargée ou une spéciale sur le cadran fermé : il s'ouvre d'un coup. Le coup passe ensuite.
func _faire_sauter_le_cadran(coup: Coup) -> void:
	var en_banque := heures * DEGATS_PAR_HEURE
	var rouge := dans_le_rouge()
	_remettre_a_zero()
	dernier_attaquant = coup.source
	_ouvrir_le_cadran(CADRAN_OUVERT_ROUGE if rouge else CADRAN_OUVERT)
	Ressenti.quand_explosion()
	if not rouge:
		_annoncer("Trop tôt !", COULEUR_ACIER)
		_assommer(DUREE_GROGGY)
		return
	temps_a_terre = DUREE_A_TERRE
	_faire_exploser_la_banque(en_banque * FACTEUR_EXPLOSION, coup.source)
	_assommer(DUREE_A_TERRE)


# Tout ce que le cadran gardait explose sur elle.
func _faire_exploser_la_banque(montant: float, attaquant: Node3D) -> void:
	EffetPonctuel.creer(SCENE_EXPLOSION, get_parent(), habit.place_du_sablier(), 3.6, COULEUR_OR)
	DisqueExplosion.afficher(get_parent(), global_position, 5.0, COULEUR_OR)
	habit.faire_jaillir_les_rouages()
	Ressenti.secouer(0.7)
	Ressenti.ralenti(0.35, 0.45)
	_annoncer("DÉRÉGLÉE !", COULEUR_OR, 72)
	ChiffreDegats.afficher(self, montant, COULEUR_OR, true)
	if attaquant is Joueur:
		Statistiques.noter_degats_infliges(montant)
	points_de_vie.subir_degats(montant)


# LE CONTRE PARFAIT : frappée pendant que son cadran se referme, il se rouvre.
func _contrer(coup: Coup) -> void:
	dernier_attaquant = coup.source
	_ouvrir_le_cadran(CADRAN_OUVERT_CONTRE)
	EffetPonctuel.creer(SCENE_ECLAT, get_parent(), habit.place_du_sablier(), 3.4, COULEUR_CONTRE)
	_annoncer("CONTRE PARFAIT !", COULEUR_CONTRE, 68)
	Ressenti.secouer(0.55)
	Ressenti.ralenti(0.3, 0.4)
	_assommer(DUREE_GROGGY_CONTRE)


# Groggy pendant « duree » secondes (elle ne fait plus rien, le cadran ouvert).
func _assommer(duree: float) -> void:
	if etat != Etat.MORT:
		statuts.appliquer(STATUT_GROGGY, null, null, 1, duree - STATUT_GROGGY.duree)


# BREAK (étape 573) : ses 12 pattes la lâchent, et son cadran reste ouvert tant qu'elle est à terre.
func tomber_brise(duree: float) -> void:
	temps_a_terre = duree
	_assommer(duree)
	_changer_etat(Etat.ETOURDI)
	_ouvrir_le_cadran(duree + 0.5)


# Son cadran reste ouvert aussi longtemps qu'elle est sonnée.
func prolonger_l_etourdissement(secondes: float) -> void:
	super(secondes)
	if temps_a_terre > 0.0:
		temps_a_terre += secondes
		temps_ouvert += secondes


func _ouvrir_le_cadran(duree: float) -> void:
	couvercle = Couvercle.OUVERT
	temps_ouvert = duree
	duree_ouvert = duree
	habit.sonner()


# Interrompue pendant qu'il se refermait (par autre chose qu'une chargée) : elle réessaiera.
func _rater_la_fermeture() -> void:
	_ouvrir_le_cadran(1.0)


func _refermer_le_cadran() -> void:
	couvercle = Couvercle.FERME
	habit.sonner()
	Ressenti.secouer(0.25)


# --- Ses décisions ------------------------------------------------------------------------

func _poursuivre(delta: float) -> Vector3:
	if cible == null:
		return Vector3.ZERO
	if va_au_centre:
		return _aller_au_centre(delta)
	var voulue := super(delta)
	var ecart := cible.global_position - global_position
	return voulue if Vector2(ecart.x, ecart.z).length() > DISTANCE_ARRET else Vector3.ZERO


func _choisir_attaque(distance: float) -> Attaque:
	# Son cadran d'abord ; et si minuit a sonné pendant qu'elle était sonnée, elle frappe maintenant.
	if couvercle != Couvercle.FERME and temps_ouvert <= 0.0:
		return attaque_fermeture
	if est_protege() and heures >= MINUIT:
		return attaque_minuit
	if temps_avant_action > 0.0:
		return null
	if couvercle == Couvercle.FERME and temps_avant_aiguille <= 0.0:
		temps_avant_aiguille = recharge_aiguille
		va_au_centre = true
		temps_vers_le_centre = 0.0
		return null
	var choix := _une_attaque(distance)
	if choix != null:
		derniere_attaque = choix
		if choix == attaque_ronde:
			temps_avant_ronde = recharge_ronde
		elif choix == attaque_rouages:
			temps_avant_rouages = recharge_rouages
		elif choix == attaque_plafond:
			temps_avant_plafond = recharge_plafond
	return choix


# Une attaque au hasard parmi celles qui l'atteignent. La patte peut revenir deux fois de suite
# (c'est son attaque de base), jamais les autres.
func _une_attaque(distance: float) -> Attaque:
	var possibles: Array[Attaque] = []
	if distance <= PORTEE_PATTE:
		possibles.append(attaque_patte)
	if distance <= PORTEE_RONDE and temps_avant_ronde <= 0.0:
		possibles.append(attaque_ronde)
	if distance >= ROUAGES_MIN and distance <= ROUAGES_MAX and temps_avant_rouages <= 0.0:
		possibles.append(attaque_rouages)
	if en_colere and temps_avant_plafond <= 0.0 and couvercle == Couvercle.FERME:
		possibles.append(attaque_plafond)
	if possibles.size() > 1 and derniere_attaque != attaque_patte:
		possibles.erase(derniere_attaque)
	return null if possibles.is_empty() else possibles.pick_random() as Attaque


# Elle marche vers le milieu de la salle ; arrivée, elle lance sa Grande aiguille. (Trop long : elle
# y renonce pour cette fois.)
func _aller_au_centre(delta: float) -> Vector3:
	temps_vers_le_centre += delta
	var centre := global_position
	if limites_salle.has_area():
		var milieu := limites_salle.get_center()
		centre = Vector3(milieu.x, global_position.y, milieu.y)
	if global_position.distance_to(centre) <= RAYON_DU_CENTRE:
		va_au_centre = false
		_annoncer("Grande aiguille !", COULEUR_OR, 60)
		_commencer(attaque_aiguille)
		return Vector3.ZERO
	if temps_vers_le_centre > DUREE_MAX_VERS_LE_CENTRE:
		va_au_centre = false
		return Vector3.ZERO
	return direction_vers(centre, delta) * vitesse * HATE_VERS_LE_CENTRE


# Commence cette attaque tout de suite (en quittant proprement celle qu'elle faisait).
func _commencer(nouvelle: Attaque) -> void:
	va_au_centre = false
	if etat == Etat.PREPARATION or etat == Etat.ACTIVE:
		_changer_etat(Etat.RECUPERATION)
	attaque_en_cours = nouvelle
	derniere_attaque = nouvelle
	_changer_etat(Etat.PREPARATION)


func _changer_etat(nouvel_etat: Etat) -> void:
	var en_plein_geste := etat == Etat.PREPARATION or etat == Etat.ACTIVE
	if en_plein_geste and nouvel_etat != Etat.ACTIVE and nouvel_etat != Etat.PREPARATION:
		_quitter_l_attaque()
	super(nouvel_etat)
	# (Une patte plantée le reste jusqu'à la fin de l'attaque : c'est le moment d'en profiter.)
	if nouvel_etat != Etat.ACTIVE and nouvel_etat != Etat.RECUPERATION:
		habit.reposer_les_pattes()
	match nouvel_etat:
		Etat.PREPARATION:
			if attaque_en_cours == attaque_fermeture:
				_commencer_a_refermer()
			elif attaque_en_cours == attaque_ronde:
				_tracer_la_ronde()
			elif attaque_en_cours == attaque_minuit:
				habit.lever_toutes_les_pattes()
		Etat.POURSUITE:
			temps_avant_action = randf_range(pause_entre_attaques.x, pause_entre_attaques.y)
			if en_colere:
				temps_avant_action *= hate_colere
		Etat.ETOURDI, Etat.MORT:
			va_au_centre = false


# L'attaque est finie, ou coupée : tout ce qu'elle a commencé est rendu.
func _quitter_l_attaque() -> void:
	if attaque_en_cours == attaque_aiguille:
		_finir_l_aiguille()
	elif attaque_en_cours == attaque_fermeture and couvercle == Couvercle.REFERME:
		_rater_la_fermeture()
	elif attaque_en_cours == attaque_ronde:
		_prendre_le_plus_court()
		_effacer_la_ronde()
	elif attaque_en_cours == attaque_plafond:
		plafond = Plafond.NON
		hauteur = 0.0
		collision.set_deferred("disabled", false)


func _tourner_vers_cible(delta: float) -> void:
	if etat == Etat.PREPARATION:
		if attaque_en_cours == attaque_aiguille:
			_presenter_le_dos(delta)
			return
		if attaque_en_cours == attaque_ronde or attaque_en_cours == attaque_minuit:
			return
		if temps_dans_etat > attaque_en_cours.duree_preparation - VISEE_FIGEE:
			return
	super(delta)


# Avant la Grande aiguille, elle tourne le dos à sa cible : l'abri s'ouvrira de son côté.
func _presenter_le_dos(delta: float) -> void:
	if cible == null or couvercle == Couvercle.DEPLOYE:
		return
	var vers := cible.global_position - global_position
	var voulu := atan2(vers.x, vers.z) - aiguille_vue * ANGLE_D_UNE_HEURE
	rotation.y = lerp_angle(rotation.y, voulu, clampf(vitesse_rotation * 1.6 * delta, 0.0, 1.0))


# --- Ses attaques -------------------------------------------------------------------------

func _debut_attaque_active() -> void:
	match attaque_en_cours:
		attaque_patte:
			_planter_la_patte()
		attaque_ronde:
			pass
		attaque_rouages:
			_lancer_les_rouages()
		attaque_aiguille:
			if is_instance_valid(aiguille):
				aiguille.partir()
		attaque_minuit:
			_sonner_minuit()
		attaque_plafond:
			_sauter_au_plafond()
		attaque_fermeture:
			_refermer_le_cadran()


# Seules la patte de l'heure et la chute du plafond touchent directement ; le reste, non.
func _toucher_les_cibles() -> void:
	if attaque_en_cours == attaque_patte \
			or (attaque_en_cours == attaque_plafond and plafond == Plafond.POSEE):
		super()


# --- La patte de l'heure

# Le point du sol où elle va se planter : sur la ligne de l'aiguille, à la distance de sa cible.
func _ou_frappe_la_patte() -> Vector3:
	var distance := PATTE_MAX
	if cible != null:
		distance = clampf(global_position.distance_to(cible.global_position), PATTE_MIN, PATTE_MAX)
	return global_position + direction_regard() * distance


func _planter_la_patte() -> void:
	var point := _ou_frappe_la_patte()
	habit.planter(patte_de_l_heure(), point)
	EffetPonctuel.creer(SCENE_CHUTE, get_parent(), point, 1.4, ImpactChute.couleur_du_sol(self))
	Ressenti.secouer(0.35)


# --- La ronde des heures

# Les 12 cercles, dans l'ordre d'une montre, à partir de l'aiguille : ils sont montrés tous
# ensemble, puis se remplissent l'un après l'autre.
func _tracer_la_ronde() -> void:
	cercles.clear()
	pattes_de_la_ronde.clear()
	pas_de_la_ronde.clear()
	var deja: Array[Node3D] = []
	var ecart := attaque_ronde.duree_active / MINUIT
	for i in CorpsVeuve.NOMBRE_DE_PATTES:
		var sens := direction_regard().rotated(Vector3.UP, -ANGLE_D_UNE_HEURE * i)
		var cercle := PatteAuSol.new()
		cercle.attaque = attaque_ronde
		cercle.source = self
		cercle.rayon = RAYON_D_UNE_PATTE
		cercle.delai = attaque_ronde.duree_preparation
		cercle.attente = ecart * i
		cercle.deja = deja
		cercle.position = position + sens * RAYON_DE_LA_RONDE
		get_parent().add_child(cercle)
		cercles.append(cercle)
		pattes_de_la_ronde.append(posmod(patte_de_l_heure() + i, CorpsVeuve.NOMBRE_DE_PATTES))
		pas_de_la_ronde.append(0)


# Chaque patte se lève un peu avant son tour, et tombe avec son cercle.
func _animer_la_ronde() -> void:
	if cercles.is_empty() or (etat != Etat.PREPARATION and etat != Etat.ACTIVE):
		return
	for i in cercles.size():
		var cercle := cercles[i]
		if not is_instance_valid(cercle) or pas_de_la_ronde[i] >= 2:
			continue
		var reste := cercle.attente + cercle.delai - cercle.temps
		if reste <= 0.07:
			pas_de_la_ronde[i] = 2
			habit.planter(pattes_de_la_ronde[i], cercle.global_position)
		elif reste <= 0.5:
			pas_de_la_ronde[i] = 1
			habit.menacer(pattes_de_la_ronde[i], cercle.global_position, 1.0 - reste / 0.5)


func _effacer_la_ronde() -> void:
	for cercle in cercles:
		if is_instance_valid(cercle) and not cercle.a_frappe:
			cercle.queue_free()
	cercles.clear()


# --- Minuit : les 12 pattes ensemble

func _sonner_minuit() -> void:
	# L'onde (posée par la classe Boss, comme toute « scène posée »). L'heure repart de zéro.
	var onde := attaque_minuit.scene_posee.instantiate() as Node3D
	onde.set("attaque", attaque_minuit)
	onde.set("source", self)
	get_parent().add_child(onde)
	onde.global_position = global_position
	_remettre_a_zero()
	habit.planter_toutes_les_pattes()
	Ressenti.secouer(0.7)
	DisqueExplosion.afficher(get_parent(), global_position, 3.4, COULEUR_ROUGE)


# --- Les rouages : son cadran les crache là où pointe l'aiguille

func _lancer_les_rouages() -> void:
	for sens in attaque_rouages.directions_projectiles(direction_regard()):
		var rouage := attaque_rouages.scene_projectile.instantiate() as Projectile
		rouage.attaque = attaque_rouages
		rouage.source = self
		rouage.direction = sens
		rouage.groupe_cibles = GROUPE_CIBLES
		get_parent().add_child(rouage)
		rouage.global_position = global_position + Vector3(0.0, 1.2, 0.0) + sens * 2.3
		rouage.reset_physics_interpolation()


# --- La Grande aiguille

# Son cadran se lève et reste ouvert derrière elle, comme un auvent ; l'aiguille s'en va. Tout le
# mécanisme de la salle se bloque : on peut rester à l'abri sans être emporté.
func _deployer_le_cadran() -> void:
	couvercle = Couvercle.DEPLOYE
	temps_ouvert = 0.0
	Ressenti.quand_explosion()
	SolMouvant.tout_arreter(true)
	aiguille = GrandeAiguille.new()
	aiguille.attaque = attaque_aiguille
	aiguille.source = self
	aiguille.longueur_abri = LONGUEUR_ABRI
	aiguille.duree_tour = attaque_aiguille.duree_active
	aiguille.zone = Salle.limites_du_sol(self, 0.0)
	aiguille.position = position
	# L'abri est dans son dos : à l'opposé de sa tête.
	aiguille.rotation.y = rotation.y + aiguille_vue * ANGLE_D_UNE_HEURE + PI
	get_parent().add_child(aiguille)


# (Aussi si on l'étourdit pendant qu'elle tourne : elle s'arrête.) Puis son cadran se refermera.
func _finir_l_aiguille() -> void:
	if is_instance_valid(aiguille):
		aiguille.finir()
	aiguille = null
	SolMouvant.tout_arreter(false)


# --- Le cadran se referme

func _commencer_a_refermer() -> void:
	couvercle = Couvercle.REFERME
	EffetPonctuel.creer(SCENE_ECLAT, get_parent(), habit.place_du_sablier(), 2.8, COULEUR_CONTRE)


# --- Le plafond (en colère)

func _sauter_au_plafond() -> void:
	plafond = Plafond.MONTE
	temps_plafond = 0.0
	collision.set_deferred("disabled", true)
	Ressenti.secouer(0.4)
	EffetPonctuel.creer(SCENE_CHUTE, get_parent(), global_position, 2.0,
		ImpactChute.couleur_du_sol(self))


## Où en est le cadran de son ombre (0 à 12 : à minuit, elle tombe).
func heure_du_plafond() -> float:
	match plafond:
		Plafond.SUIT:
			return HEURE_ROUGE * temps_plafond / DUREE_SUIVI
		Plafond.VISE:
			return lerpf(HEURE_ROUGE, MINUIT, temps_plafond / (DUREE_VISEE + DUREE_CHUTE))
		Plafond.TOMBE:
			return lerpf(HEURE_ROUGE, MINUIT, (DUREE_VISEE + temps_plafond) \
				/ (DUREE_VISEE + DUREE_CHUTE))
	return 0.0


func _suivre_le_plafond(delta: float) -> void:
	if plafond == Plafond.POSEE:
		return
	# Tant qu'elle n'est pas retombée, son attaque ne finit pas.
	temps_dans_etat = 0.0
	temps_plafond += delta
	match plafond:
		Plafond.MONTE:
			var t := temps_plafond / DUREE_SAUT
			hauteur = HAUTEUR_PLAFOND * t * t
			_passer_a(Plafond.SUIT, DUREE_SAUT)
		Plafond.SUIT:
			if cible != null:
				var vers := cible.global_position - global_position
				vers.y = 0.0
				# (Elle ralentit en arrivant sur lui : l'ombre ne tremble pas.)
				var allure := minf(VITESSE_OMBRE, vers.length() * 4.0)
				global_position += vers.normalized() * allure * delta
			_passer_a(Plafond.VISE, DUREE_SUIVI)
		Plafond.VISE:
			_passer_a(Plafond.TOMBE, DUREE_VISEE)
		Plafond.TOMBE:
			var t := minf(temps_plafond / DUREE_CHUTE, 1.0)
			hauteur = HAUTEUR_PLAFOND * (1.0 - t * t)
			if temps_plafond >= DUREE_CHUTE:
				_retomber()


func _passer_a(suite: Plafond, apres: float) -> void:
	if temps_plafond >= apres:
		plafond = suite
		temps_plafond = 0.0


func _retomber() -> void:
	plafond = Plafond.POSEE
	hauteur = 0.0
	cibles_touchees.clear()
	collision.set_deferred("disabled", false)
	habit.planter_toutes_les_pattes()
	Ressenti.quand_explosion()
	Ressenti.secouer(0.8)
	EffetPonctuel.creer(SCENE_CHUTE, get_parent(), global_position, 3.6,
		ImpactChute.couleur_du_sol(self))
	DisqueExplosion.afficher(get_parent(), global_position, attaque_plafond.portee, COULEUR_ROUGE)


# Elle marche au-dessus de tout, et peut tomber sur quelqu'un : celui qui est sous elle peut
# toujours sortir (sinon les deux corps, au même endroit, se repousseraient à travers les murs).
func _laisser_passer_ceux_du_dessous() -> void:
	for groupe: StringName in [GROUPE_CIBLES, GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps_dessous := noeud as PhysicsBody3D
			if corps_dessous == null or corps_dessous in dessous:
				continue
			if _distance_a_plat(corps_dessous) < RAYON_CORPS:
				corps_dessous.add_collision_exception_with(self)
				dessous.append(corps_dessous)
	for i in range(dessous.size() - 1, -1, -1):
		var qui: Variant = dessous[i]
		if not is_instance_valid(qui):
			dessous.remove_at(i)
		elif _distance_a_plat(qui as Node3D) > RAYON_CORPS + 0.55:
			(qui as PhysicsBody3D).remove_collision_exception_with(self)
			dessous.remove_at(i)


func _distance_a_plat(noeud: Node3D) -> float:
	var ecart := noeud.global_position - global_position
	return Vector2(ecart.x, ecart.z).length()


# --- Ses phases ---------------------------------------------------------------------------

func _quand_points_changent(actuels: float, maximum: float) -> void:
	super(actuels, maximum)
	if not fume and actuels > 0.0 and actuels <= maximum * SEUIL_VAPEUR:
		fume = true
		habit.fumer()


# Elle finit d'abord ce qu'elle fait (ou se relève), puis elle explose de rage.
func _s_enerver() -> void:
	if etat != Etat.POURSUITE:
		colere_en_attente = true
		return
	colere_en_attente = false
	super()
	va_au_centre = false
	attaque_patte = _accelerer(attaque_patte)
	attaque_ronde = _accelerer(attaque_ronde)
	attaque_rouages = _accelerer(attaque_rouages)
	temps_avant_plafond = 2.0


func couleur_de_colere() -> Color:
	return COULEUR_ROUGE


# Elle se cabre, ses yeux flambent, l'aiguille de son dos rougit.
func montrer_la_colere() -> void:
	super()
	habit.se_mettre_en_colere()


# Vaincue : comme une araignée, elle se recroqueville sur le dos, puis rétrécit.
func _mourir() -> void:
	super()
	hauteur = 0.0
	for qui: Variant in dessous:
		if is_instance_valid(qui):
			(qui as PhysicsBody3D).remove_collision_exception_with(self)
	dessous.clear()
	if disparition != null:
		disparition.kill()
	disparition = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	disparition.tween_interval(CorpsVeuve.DUREE_MORT)
	disparition.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.35)
	disparition.tween_callback(queue_free)


# Son cadran est ouvert : c'est le sablier de rubis qui prend.
func _multiplicateur_degats_recus(coup: Coup) -> float:
	var facteur := super(coup)
	return facteur if couvercle == Couvercle.FERME else facteur * FACTEUR_SABLIER


# --- Ce qu'on voit au sol -----------------------------------------------------------------

func _mettre_a_jour_visuel() -> void:
	super()
	habit.voiler(corps.material_overlay)
	if attaque_en_cours == null:
		return
	if attaque_en_cours == attaque_rouages:
		visuel_arc.cacher()
		if etat == Etat.PREPARATION and zone_des_rouages != null:
			visuel_arc.montrer(zone_des_rouages, 0.08 + 0.17 * _elan())
	elif attaque_en_cours != attaque_patte and attaque_en_cours != attaque_minuit:
		visuel_arc.cacher()
