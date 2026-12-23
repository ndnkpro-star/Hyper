# banquier_temps.gd
# LE BANQUIER DU TEMPS, le boss de l'Horlogerie (étapes 502 à 504, combat inventé et validé avec la
# personne le 23/12/2026) : un automate de 5,5 m, dont le ventre est un coffre-fort et le bouclier
# la porte ronde de ce coffre.
# LE BOUCLIER-BANQUE : tant qu'il tient sa porte, les coups normaux sont « Bloqués »... et mis en
# banque : ils font avancer l'aiguille du cadran (DEGATS_PAR_HEURE dégâts = 1 heure). Seule une
# attaque CHARGÉE ou SPÉCIALE brise la porte :
# - avant 9 h : il est Groggy un court instant ;
# - dans le ROUGE (de 9 h à midi) : tout ce qu'il a en banque explose sur lui, × 2, et il tombe ;
# - à MIDI, trop tard : il rend tout d'un coup (une onde), et l'aiguille repart de zéro.
# LE CONTRE PARFAIT : une chargée (ou une spéciale) pendant qu'il reprend sa porte la lui arrache.
# LE POINT FAIBLE : sans sa porte, les coups dans le coffre ouvert (son ventre, donc de face) font
# FACTEUR_COFFRE fois plus de dégâts.
# Ce fichier = les règles. Ce qu'on voit : CorpsBanquier (son corps, provisoire : l'atelier 3D fait
# le vrai), CadranBanquier (le cadran de lumière au sol), PorteBanquier (la porte quand il ne la
# tient pas), GrandeAiguille et PieceGeante (deux de ses attaques).
class_name BanquierTemps
extends Boss

enum Porte { EN_MAIN, PLANTEE, AU_SOL, REPRISE }

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
const FOUDRE: Element = preload("res://donnees/elements/foudre.tres")
const SCENE_EXPLOSION: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")

## La banque : tant de dégâts bloqués = 1 heure ; un seul coup n'avance pas plus que ça ; un éclair
## avance d'au moins une heure.
const DEGATS_PAR_HEURE: float = 100.0
const HEURES_PAR_COUP: float = 2.0
const HEURES_PAR_ECLAIR: float = 1.0
const HEURE_ROUGE: float = 9.0
const MIDI: float = 12.0
## Brisé dans le rouge : les dégâts en banque lui reviennent, multipliés par ce nombre.
const FACTEUR_EXPLOSION: float = 2.0
## Les coups dans le coffre ouvert.
const FACTEUR_COFFRE: float = 1.5
## Temps (s) sonné, puis temps (s) sans porte (compté depuis le bris, le temps sonné compris).
const DUREE_GROGGY: float = 1.5
const SANS_PORTE: float = 6.0
const DUREE_A_TERRE: float = 4.0
const SANS_PORTE_ROUGE: float = 10.0
const DUREE_GROGGY_CONTRE: float = 3.0
const SANS_PORTE_CONTRE: float = 6.0
## Colère : l'aiguille avance toute seule (heures par seconde).
const HEURES_PAR_SECONDE: float = 1.0
## Sous cette part de ses points de vie, son corps se fissure (ça se voit, ça ne change rien).
const SEUIL_FISSURES: float = 0.2
## La Grande aiguille : il plante sa porte à ce moment (s) de l'élan, à cette distance (m).
const MOMENT_PLANTEE: float = 0.8
const DISTANCE_PLANTEE: float = 3.0
## Il se place près du centre de la salle avant de la lancer (m), en moins de ce temps (s).
const RAYON_DU_CENTRE: float = 1.9
const DUREE_MAX_VERS_LE_CENTRE: float = 6.0
const HATE_VERS_LE_CENTRE: float = 1.6
## Il cesse d'avancer à cette distance (m) de sa cible : un géant ne pousse pas le héros.
const DISTANCE_ARRET: float = 2.6
## Il ne se tourne plus vers sa cible pendant la fin de l'élan (s) : on peut passer derrière lui.
const VISEE_FIGEE: float = 0.25
## Jusqu'à quelle distance (m) il tente chaque attaque.
const PORTEE_COUP_DE_PORTE: float = 4.2
const PORTEE_CANNE: float = 5.2
const PIECES_MIN: float = 3.5
const PIECES_MAX: float = 15.0
## La pluie : combien de pièces, et l'écart (m) entre deux cercles.
const NOMBRE_PIECES_GEANTES: int = 6
const ECART_PIECES: float = 2.9
const RETARD_ENTRE_PIECES: float = 0.12
## Jamais plus loin que ça (m) au sud de sa cible : elles tomberaient devant la caméra.
const PIECES_AU_SUD: float = 5.0
## Au plus un « Bloqué » toutes les tant de secondes.
const PAUSE_MESSAGE: float = 0.35
## Hauteur (m) de ses annonces (« Dans le rouge ! », « JACKPOT ! »...).
const HAUTEUR_ANNONCES: float = 3.9
const COULEUR_ACIER := Color(0.78, 0.84, 0.92)
const COULEUR_OR := Color(1.0, 0.8, 0.3)
const COULEUR_ROUGE := Color(1.0, 0.32, 0.22)
const COULEUR_CONTRE := Color(0.55, 0.88, 1.0)

@export_group("Attaques du Banquier")
@export var attaque_porte: Attaque
@export var attaque_canne: Attaque
@export var attaque_pieces: Attaque
## La zone montrée au sol pendant qu'il prépare ses pièces (tout l'éventail).
@export var zone_des_pieces: Attaque
@export var attaque_aiguille: Attaque
@export var attaque_rend_tout: Attaque
@export var attaque_pluie: Attaque
## Il reprend sa porte (le moment du contre parfait : la durée de sa préparation).
@export var attaque_reprise: Attaque
@export_group("Rythme du Banquier")
## Temps (s) entre deux attaques, au hasard entre x et y ; × « hate_colere » une fois énervé.
@export var pause_entre_attaques: Vector2 = Vector2(0.9, 1.6)
@export var hate_colere: float = 0.6
@export var recharge_pieces: float = 5.0
@export var recharge_aiguille: float = 24.0
@export var recharge_pluie: float = 10.0

var porte: Porte = Porte.EN_MAIN
## Où en est l'aiguille du cadran (0 à 12).
var heures: float = 0.0
## Sans sa porte : le temps (s) qu'il reste, et le temps au départ (pour le cadran au sol).
var temps_sans_porte: float = 0.0
var duree_sans_porte: float = SANS_PORTE
var temps_a_terre: float = 0.0
var temps_avant_action: float = 1.2
var temps_avant_pieces: float = 0.0
var temps_avant_aiguille: float = 14.0
var temps_avant_pluie: float = 3.0
var temps_avant_message: float = 0.0
var derniere_attaque: Attaque = null
# Il va au milieu de la salle pour sa Grande aiguille.
var va_au_centre: bool = false
var temps_vers_le_centre: float = 0.0
# Sa colère attend qu'il ait fini ce qu'il fait.
var colere_en_attente: bool = false
var fissure: bool = false
# Le sol de la salle, sans ses bords (vu de dessus).
var limites_du_sol := Rect2()

var habit: CorpsBanquier = null
var cadran: CadranBanquier = null
var porte_posee: PorteBanquier = null
var aiguille: GrandeAiguille = null
# Où s'écrivent ses grandes annonces : au-dessus de sa tête (les chiffres, eux, sont sur sa porte).
var repere_annonces: Marker3D = null
# La dernière annonce écrite : une nouvelle prend sa place (« JACKPOT ! », par exemple).
var annonce_en_cours: ChiffreDegats = null


func _ready() -> void:
	# Ses pièces ont chacune leur couleur (peinte sur la forme) : ce matériau les laisse voir.
	materiau.vertex_color_use_as_albedo = true
	materiau.vertex_color_is_srgb = true
	super()
	habit = CorpsBanquier.new()
	habit.banquier = self
	corps.add_child(habit)
	cadran = CadranBanquier.new()
	cadran.banquier = self
	add_child(cadran)
	repere_annonces = Marker3D.new()
	repere_annonces.position.y = HAUTEUR_ANNONCES
	add_child(repere_annonces)
	limites_du_sol = Salle.limites_du_sol(self, 1.6)


func _exit_tree() -> void:
	# Il disparaît (vaincu, ou on quitte la salle) : les sols de l'Horlogerie repartent.
	SolMouvant.tout_arreter(false)


# Ses points de vie sont ceux de la commande (10 000), quel que soit le monde.
func renforcer_vie(_facteur: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if miroir or etat == Etat.MORT or temps_apparition > 0.0:
		super(delta)
		return
	temps_avant_action = maxf(temps_avant_action - delta, 0.0)
	temps_avant_pieces = maxf(temps_avant_pieces - delta, 0.0)
	temps_avant_aiguille = maxf(temps_avant_aiguille - delta, 0.0)
	temps_avant_pluie = maxf(temps_avant_pluie - delta, 0.0)
	temps_avant_message = maxf(temps_avant_message - delta, 0.0)
	temps_a_terre = maxf(temps_a_terre - delta, 0.0)
	if porte == Porte.AU_SOL:
		temps_sans_porte = maxf(temps_sans_porte - delta, 0.0)
	if colere_en_attente and etat == Etat.POURSUITE:
		_s_enerver()
	if en_colere and est_protege() and cible != null:
		_faire_avancer(HEURES_PAR_SECONDE * delta)
	if attaque_en_cours == attaque_aiguille and etat == Etat.PREPARATION \
			and porte == Porte.EN_MAIN and temps_dans_etat >= MOMENT_PLANTEE:
		_planter_la_porte()
	var place := global_position
	super(delta)
	# Pendant la Grande aiguille, il est vissé au sol : l'abri est entre la porte et lui.
	if is_instance_valid(aiguille) and porte == Porte.PLANTEE:
		global_position = Vector3(place.x, global_position.y, place.z)


# --- La porte du coffre : son bouclier ----------------------------------------------------

## Il tient sa porte devant lui : seule une attaque chargée ou spéciale lui fait quelque chose.
func est_protege() -> bool:
	return porte == Porte.EN_MAIN and etat != Etat.MORT and temps_apparition <= 0.0


## L'aiguille est dans le rouge : c'est le moment de briser la porte.
func dans_le_rouge() -> bool:
	return heures >= HEURE_ROUGE


func recevoir_coup(coup: Coup) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	var fort := coup.partie == Arme.Partie.CHARGEE or coup.partie == Arme.Partie.SPECIALE
	if est_protege():
		if not fort:
			_mettre_en_banque(coup)
			return
		_briser_la_porte(coup)
	elif porte == Porte.REPRISE and fort:
		_contrer(coup)
	super(coup)


# Ni brûlure, ni givre... à travers la porte.
func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if not est_protege():
		super(element, source, nombre_cumuls)


# Un coup bloqué ne lui fait rien, mais il avance l'aiguille. (Seulement les coups et les sorts du
# héros : ceux de ses alliés sont bloqués sans rien ajouter, pour que l'heure ne lui échappe pas.)
func _mettre_en_banque(coup: Coup) -> void:
	dernier_attaquant = coup.source
	SolMouvant.quand_coup_recu(global_position, coup)
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	ReactionCoup.etinceler(get_parent(), habit.place_de_la_porte().origin - sens * 0.4, sens,
		coup.elements, COULEUR_ACIER)
	habit.sonner()
	if temps_avant_message <= 0.0:
		temps_avant_message = PAUSE_MESSAGE
		ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_ACIER)
	if not coup.source is Joueur or coup.degats <= 0.0:
		return
	var gain := minf(coup.degats / DEGATS_PAR_HEURE, HEURES_PAR_COUP)
	if coup.partie < 0 and FOUDRE in coup.elements:
		gain = maxf(gain, HEURES_PAR_ECLAIR)
	_faire_avancer(gain)


func _faire_avancer(combien: float) -> void:
	var avant := heures
	heures = minf(heures + combien, MIDI)
	if avant < HEURE_ROUGE and heures >= HEURE_ROUGE:
		_annoncer("Dans le rouge !", COULEUR_ROUGE)
	if avant < MIDI and heures >= MIDI and etat != Etat.ETOURDI:
		# Midi : il laisse tomber ce qu'il faisait, et rend tout.
		_commencer(attaque_rend_tout)


func _annoncer(texte: String, couleur: Color, taille: int = 56) -> void:
	if is_instance_valid(annonce_en_cours):
		annonce_en_cours.queue_free()
	annonce_en_cours = ChiffreDegats.afficher_texte(repere_annonces, texte, couleur, taille)


# Une chargée ou une spéciale sur la porte : elle lui échappe. Le coup passe ensuite (Boss).
func _briser_la_porte(coup: Coup) -> void:
	var en_banque := heures * DEGATS_PAR_HEURE
	var rouge := dans_le_rouge()
	heures = 0.0
	dernier_attaquant = coup.source
	_lacher_la_porte(SANS_PORTE_ROUGE if rouge else SANS_PORTE)
	Ressenti.quand_explosion()
	if not rouge:
		_annoncer("Trop tôt !", COULEUR_ACIER)
		_assommer(DUREE_GROGGY)
		return
	temps_a_terre = DUREE_A_TERRE
	_faire_exploser_la_banque(en_banque * FACTEUR_EXPLOSION, coup.source)
	_assommer(DUREE_A_TERRE)


# Tout ce qu'il gardait explose dans son ventre.
func _faire_exploser_la_banque(montant: float, attaquant: Node3D) -> void:
	var ventre := habit.place_du_coffre()
	EffetPonctuel.creer(SCENE_EXPLOSION, get_parent(), ventre, 3.6, COULEUR_OR)
	DisqueExplosion.afficher(get_parent(), global_position, 4.0, COULEUR_OR)
	habit.faire_jaillir_l_or()
	Ressenti.secouer(0.7)
	Ressenti.ralenti(0.35, 0.45)
	_annoncer("JACKPOT !", COULEUR_OR, 72)
	ChiffreDegats.afficher(self, montant, COULEUR_OR, true)
	if attaquant is Joueur:
		Statistiques.noter_degats_infliges(montant)
	points_de_vie.subir_degats(montant)


# LE CONTRE PARFAIT : frappé pendant qu'il reprend sa porte, il la reperd.
func _contrer(coup: Coup) -> void:
	dernier_attaquant = coup.source
	porte = Porte.AU_SOL
	_compter_sans_porte(SANS_PORTE_CONTRE)
	if is_instance_valid(porte_posee):
		porte_posee.tomber(_ou_tombe_la_porte())
	EffetPonctuel.creer(SCENE_ECLAT, get_parent(), global_position + Vector3.UP * 2.4, 3.0,
		COULEUR_CONTRE)
	_annoncer("CONTRE PARFAIT !", COULEUR_CONTRE, 68)
	Ressenti.secouer(0.55)
	Ressenti.ralenti(0.3, 0.4)
	_assommer(DUREE_GROGGY_CONTRE)


# Groggy pendant « duree » secondes (il ne fait plus rien, le coffre ouvert).
func _assommer(duree: float) -> void:
	if etat != Etat.MORT:
		statuts.appliquer(STATUT_GROGGY, null, null, 1, duree - STATUT_GROGGY.duree)


func _lacher_la_porte(duree: float) -> void:
	porte = Porte.AU_SOL
	_compter_sans_porte(duree)
	_poser_une_porte()
	porte_posee.global_transform = habit.place_de_la_porte()
	porte_posee.tomber(_ou_tombe_la_porte())


func _compter_sans_porte(duree: float) -> void:
	temps_sans_porte = duree
	duree_sans_porte = duree


func _poser_une_porte() -> void:
	if is_instance_valid(porte_posee):
		porte_posee.queue_free()
	porte_posee = PorteBanquier.new()
	porte_posee.source = self
	get_parent().add_child(porte_posee)


# Elle tombe sur le côté (à gauche ou à droite de lui), dans la salle.
func _ou_tombe_la_porte() -> Vector3:
	var cote := global_basis.x * (3.2 if randf() < 0.5 else -3.2)
	return _dans_la_salle(global_position + cote + direction_regard() * randf_range(-0.6, 1.2))


func _dans_la_salle(point: Vector3) -> Vector3:
	if limites_du_sol.has_area():
		point.x = clampf(point.x, limites_du_sol.position.x, limites_du_sol.end.x)
		point.z = clampf(point.z, limites_du_sol.position.y, limites_du_sol.end.y)
	return Vector3(point.x, global_position.y, point.z)


# --- Il reprend sa porte ------------------------------------------------------------------

# Il tend le bras, un éclair de lumière : la porte revient vers sa main.
func _appeler_la_porte() -> void:
	porte = Porte.REPRISE
	if not is_instance_valid(porte_posee):
		_poser_une_porte()
		porte_posee.global_position = _ou_tombe_la_porte()
	porte_posee.revenir(attaque_reprise.duree_preparation)
	EffetPonctuel.creer(SCENE_ECLAT, get_parent(), habit.place_de_la_porte().origin, 2.6,
		COULEUR_CONTRE)


# Interrompu (étourdi par autre chose qu'une chargée) : elle retombe, il réessaiera.
func _rater_la_reprise() -> void:
	porte = Porte.AU_SOL
	_compter_sans_porte(1.0)
	if is_instance_valid(porte_posee):
		porte_posee.tomber(_ou_tombe_la_porte())


func _tenir_la_porte() -> void:
	porte = Porte.EN_MAIN
	if is_instance_valid(porte_posee):
		porte_posee.queue_free()
	porte_posee = null
	habit.sonner()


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
	# Sa porte d'abord ; et si midi a sonné pendant qu'il était étourdi, il rend tout maintenant.
	if porte != Porte.EN_MAIN and temps_sans_porte <= 0.0:
		return attaque_reprise
	if est_protege() and heures >= MIDI:
		return attaque_rend_tout
	if temps_avant_action > 0.0:
		return null
	if porte == Porte.EN_MAIN and temps_avant_aiguille <= 0.0:
		temps_avant_aiguille = recharge_aiguille
		va_au_centre = true
		temps_vers_le_centre = 0.0
		return null
	var choix := _une_attaque(distance)
	if choix != null:
		derniere_attaque = choix
		if choix == attaque_pieces:
			temps_avant_pieces = recharge_pieces
		elif choix == attaque_pluie:
			temps_avant_pluie = recharge_pluie
	return choix


# Une attaque au hasard parmi celles qui l'atteignent, jamais deux fois la même s'il a le choix.
func _une_attaque(distance: float) -> Attaque:
	var possibles: Array[Attaque] = []
	if porte == Porte.EN_MAIN and distance <= PORTEE_COUP_DE_PORTE:
		possibles.append(attaque_porte)
	if distance <= PORTEE_CANNE:
		possibles.append(attaque_canne)
	if distance >= PIECES_MIN and distance <= PIECES_MAX and temps_avant_pieces <= 0.0:
		possibles.append(attaque_pieces)
	if en_colere and temps_avant_pluie <= 0.0:
		possibles.append(attaque_pluie)
	if possibles.size() > 1:
		possibles.erase(derniere_attaque)
	return null if possibles.is_empty() else possibles.pick_random() as Attaque


# Il marche vers le milieu de la salle ; arrivé, il lance sa Grande aiguille. (Coincé en route : il
# y renonce pour cette fois.)
func _aller_au_centre(delta: float) -> Vector3:
	temps_vers_le_centre += delta
	var centre := global_position
	if limites_du_sol.has_area():
		var milieu := limites_du_sol.get_center()
		centre = Vector3(milieu.x, global_position.y, milieu.y)
	if global_position.distance_to(centre) <= RAYON_DU_CENTRE:
		va_au_centre = false
		_annoncer("Grande aiguille !", COULEUR_OR, 60)
		_commencer(attaque_aiguille)
		return Vector3.ZERO
	if temps_vers_le_centre > DUREE_MAX_VERS_LE_CENTRE:
		va_au_centre = false
		return Vector3.ZERO
	var vers := direction_vers(centre, delta)
	if vers.length() > 0.01:
		var angle := atan2(-vers.x, -vers.z)
		rotation.y = lerp_angle(rotation.y, angle, clampf(vitesse_rotation * delta, 0.0, 1.0))
	return vers * vitesse * HATE_VERS_LE_CENTRE


# Commence cette attaque tout de suite (en quittant proprement celle qu'il faisait).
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
		if attaque_en_cours == attaque_aiguille:
			_finir_l_aiguille()
		elif attaque_en_cours == attaque_reprise and porte == Porte.REPRISE:
			_rater_la_reprise()
	super(nouvel_etat)
	match nouvel_etat:
		Etat.PREPARATION:
			if attaque_en_cours == attaque_reprise:
				_appeler_la_porte()
		Etat.POURSUITE:
			temps_avant_action = randf_range(pause_entre_attaques.x, pause_entre_attaques.y)
			if en_colere:
				temps_avant_action *= hate_colere
		Etat.ETOURDI, Etat.MORT:
			va_au_centre = false


func _tourner_vers_cible(delta: float) -> void:
	if etat == Etat.PREPARATION:
		if attaque_en_cours == attaque_aiguille and porte == Porte.PLANTEE:
			return
		if temps_dans_etat > attaque_en_cours.duree_preparation - VISEE_FIGEE:
			return
	super(delta)


# --- Ses attaques -------------------------------------------------------------------------

func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_reprise:
		_tenir_la_porte()
	elif attaque_en_cours == attaque_aiguille:
		if is_instance_valid(aiguille):
			aiguille.partir()
	elif attaque_en_cours == attaque_pluie:
		_faire_pleuvoir()
	else:
		super()
	if attaque_en_cours == attaque_rend_tout:
		# (L'onde vient de partir, posée par la classe Boss.) L'aiguille repart de zéro.
		heures = 0.0
		Ressenti.secouer(0.6)
		DisqueExplosion.afficher(get_parent(), global_position, 3.0, COULEUR_OR)


# Le coup de porte et la canne touchent au corps à corps ; le reste, non.
func _toucher_les_cibles() -> void:
	if attaque_en_cours == attaque_porte or attaque_en_cours == attaque_canne:
		super()


# Il plante sa porte debout devant lui : entre elle et lui, l'abri. Tout le mécanisme de la salle
# se bloque (les tapis et les roues s'arrêtent) : on peut rester à l'abri sans être emporté.
func _planter_la_porte() -> void:
	porte = Porte.PLANTEE
	temps_sans_porte = 0.0
	_poser_une_porte()
	porte_posee.planter(global_position + direction_regard() * DISTANCE_PLANTEE, rotation.y)
	Ressenti.quand_explosion()
	SolMouvant.tout_arreter(true)
	aiguille = GrandeAiguille.new()
	aiguille.attaque = attaque_aiguille
	aiguille.source = self
	aiguille.distance_porte = DISTANCE_PLANTEE
	aiguille.duree_tour = attaque_aiguille.duree_active
	aiguille.zone = limites_du_sol.grow(1.6) if limites_du_sol.has_area() else Rect2()
	aiguille.position = position
	aiguille.rotation.y = rotation.y
	get_parent().add_child(aiguille)


# (Aussi si on l'étourdit pendant qu'elle tourne : elle s'arrête.) Il reprendra ensuite sa porte.
func _finir_l_aiguille() -> void:
	if is_instance_valid(aiguille):
		aiguille.finir()
	aiguille = null
	SolMouvant.tout_arreter(false)


# Une pièce géante sur sa cible, les autres autour, sans que deux cercles se touchent.
func _faire_pleuvoir() -> void:
	var visee := cible.global_position if cible != null else global_position
	var points: Array[Vector3] = [_dans_la_salle(visee)]
	for essai in 60:
		if points.size() >= NOMBRE_PIECES_GEANTES:
			break
		var ecart := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(3.0, 8.0)
		ecart.z = minf(ecart.z, PIECES_AU_SUD)
		var point := _dans_la_salle(visee + ecart)
		var libre := true
		for autre in points:
			libre = libre and autre.distance_to(point) >= ECART_PIECES
		if libre:
			points.append(point)
	for i in points.size():
		var piece := PieceGeante.new()
		piece.attaque = attaque_pluie
		piece.source = self
		piece.attente = RETARD_ENTRE_PIECES * i
		piece.position = points[i]
		get_parent().add_child(piece)
		piece.global_position = points[i]


# --- Ses phases ---------------------------------------------------------------------------

func _quand_points_changent(actuels: float, maximum: float) -> void:
	super(actuels, maximum)
	if not fissure and actuels > 0.0 and actuels <= maximum * SEUIL_FISSURES:
		fissure = true
		habit.se_fissurer()


# Il finit d'abord ce qu'il fait (ou se relève), puis il explose de rage.
func _s_enerver() -> void:
	if etat != Etat.POURSUITE:
		colere_en_attente = true
		return
	colere_en_attente = false
	super()
	va_au_centre = false
	attaque_porte = _accelerer(attaque_porte)
	attaque_canne = _accelerer(attaque_canne)
	attaque_pieces = _accelerer(attaque_pieces)
	temps_avant_pluie = 2.0


func couleur_de_colere() -> Color:
	return COULEUR_ROUGE


# Le chapeau tombe, le verre du cadran casse, le coffre rougit.
func montrer_la_colere() -> void:
	super()
	habit.se_mettre_en_colere()


# Sans sa porte, frappé de face : c'est le coffre qui prend.
func _multiplicateur_degats_recus(coup: Coup) -> float:
	var facteur := super(coup)
	return facteur * FACTEUR_COFFRE if _touche_le_coffre(coup) else facteur


func _touche_le_coffre(coup: Coup) -> bool:
	if porte == Porte.EN_MAIN or not is_instance_valid(coup.source):
		return false
	var vers := coup.source.global_position - global_position
	vers.y = 0.0
	return vers.length() < 0.1 or vers.normalized().dot(direction_regard()) > 0.1


# --- Ce qu'on voit au sol -----------------------------------------------------------------

func _mettre_a_jour_visuel() -> void:
	super()
	if attaque_en_cours == null:
		return
	if attaque_en_cours == attaque_aiguille or attaque_en_cours == attaque_reprise \
			or attaque_en_cours == attaque_pluie:
		visuel_arc.cacher()
	elif attaque_en_cours == attaque_pieces:
		visuel_arc.cacher()
		if etat == Etat.PREPARATION and zone_des_pieces != null:
			var avancee := temps_dans_etat / maxf(attaque_pieces.duree_preparation, 0.01)
			visuel_arc.montrer(zone_des_pieces, 0.08 + 0.17 * clampf(avancee, 0.0, 1.0))
