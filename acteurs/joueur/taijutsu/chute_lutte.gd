# chute_lutte.gd
# L'ennemi LANCÉ par la Prise de lutte (étape 421) : ce nœud le suit pendant son vol.
# - Il retombe (fin du vol) ou heurte un mur : le choc frappe tous les ennemis autour de lui
#   (lui compris) avec le coup de la spéciale, et les sonne.
# - Étape 429 (demande du 21/12/2026) : il heurte un AUTRE ENNEMI en vol : CHOC, dégâts × 2 pour
#   tous ceux qui sont autour (les deux compris), et les DEUX continuent de voler : ils
#   s'échangent leur élan (ChocsPhysiques : masses, impulsion). Le heurté reçoit à son tour ce
#   nœud : s'il en heurte un troisième, nouveau choc... (comme au billard). Chaque ennemi n'est
#   frappé qu'une fois par lancer ; un corps déjà pris dans un choc retombe ensuite sans frapper.
# Les réglages (attaque, rayon, statut, effet) sont copiés de la technique : elle disparaît avant
# la fin du vol.
class_name ChuteLutte
extends Node

const NOM_NOEUD: String = "ChuteLutte"
## Le vol ne peut pas s'arrêter (sur un choc) avant ce nombre de secondes.
const TEMPS_MIN: float = 0.08
## Dégâts de la spéciale × ce nombre quand le lancé heurte un autre ennemi.
const FACTEUR_CHOC: float = 2.0
## En dessous de cette vitesse (m/s) après un choc, un corps ne vole plus : il glisse et s'arrête.
const VITESSE_MIN: float = 2.0
const TAILLE_EFFET_CHOC: float = 1.4

var ennemi: Ennemi = null
var joueur: Joueur = null
var attaque: Attaque = null
var partie: int = 0
var multiplicateur: float = 1.0
var rayon: float = 2.2
var statut: Statut = null
var scene_effet: PackedScene = null
var couleur: Color = Color.WHITE
var temps: float = 0.0
var duree: float = 0.5
# Tout le lancer partage ce dictionnaire : les ennemis déjà frappés (identifiant -> vrai).
var frappes: Dictionary = {}
# Ce corps a déjà été pris dans un choc : il retombe sans frapper.
var a_choque: bool = false
# Ceux qu'il a déjà heurtés (pas deux fois le même : ils volent côte à côte).
var heurtes: Array[Ennemi] = []


static func suivre(lance: Ennemi, technique: TechniquePrise, distance: float) -> void:
	var noeud := _poser(lance, distance)
	noeud.joueur = technique.joueur
	noeud.attaque = technique.attaque
	noeud.partie = technique.partie
	if technique.combat != null:
		noeud.multiplicateur = technique.combat.multiplicateur_degats
	noeud.rayon = technique.rayon_chute
	noeud.statut = technique.statut_chute
	noeud.scene_effet = technique.scene_chute
	noeud.couleur = technique.couleur


# Un nouveau nœud sur « corps » (le précédent, s'il y en a un, s'en va), pour un vol de
# « distance » m.
static func _poser(corps: Ennemi, distance: float) -> ChuteLutte:
	var noeud := ChuteLutte.new()
	noeud.name = NOM_NOEUD
	noeud.ennemi = corps
	noeud._regler_la_duree(distance)
	var ancien := corps.get_node_or_null(NOM_NOEUD)
	if ancien != null:
		ancien.name = NOM_NOEUD + "_fini"
		ancien.queue_free()
	corps.add_child(noeud)
	return noeud


# Le temps du vol (comme ProjectionEnnemi : la vitesse qui parcourt « distance » m).
func _regler_la_duree(distance: float) -> void:
	temps = 0.0
	var vitesse := sqrt(2.0 * Ennemi.FREINAGE_RECUL * distance)
	duree = maxf(vitesse / Ennemi.FREINAGE_RECUL, 0.3)


# (Ce nœud est un enfant de l'ennemi : il passe juste après son move_and_slide.)
func _physics_process(delta: float) -> void:
	if not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		queue_free()
		return
	temps += delta
	if temps >= TEMPS_MIN:
		var autre := _ennemi_heurte()
		if autre != null:
			_entrechoquer(autre)
			return
		if _heurte_un_mur():
			_atterrir()
			return
	if temps >= duree:
		_atterrir()


func _ennemi_heurte() -> Ennemi:
	for index in ennemi.get_slide_collision_count():
		var autre := ennemi.get_slide_collision(index).get_collider() as Ennemi
		if autre == null or autre == ennemi or autre in heurtes:
			continue
		if autre.etat != Ennemi.Etat.MORT and autre.peut_etre_touche():
			return autre
	return null


func _heurte_un_mur() -> bool:
	for index in ennemi.get_slide_collision_count():
		var collision := ennemi.get_slide_collision(index)
		var heurte := collision.get_collider()
		if heurte is Joueur or heurte is Ennemi:
			continue
		if absf(collision.get_normal().y) < 0.5:
			return true
	return false


# Fin du vol : le choc à l'arrivée (sauf pour un corps déjà pris dans un choc en vol).
func _atterrir() -> void:
	if not a_choque:
		_frapper_autour(ennemi.global_position, 1.0)
	queue_free()


# Il heurte « autre » en plein vol : choc (dégâts × 2 autour), puis les deux s'envolent.
func _entrechoquer(autre: Ennemi) -> void:
	heurtes.append(autre)
	var vitesses := ChocsPhysiques.apres_le_choc(
		ennemi.global_position, ennemi.recul, ChocsPhysiques.masse(ennemi),
		autre.global_position, autre.recul, ChocsPhysiques.masse(autre))
	if vitesses.is_empty():
		# Ils ne se rapprochaient pas (simple frôlement) : pas de choc.
		return
	a_choque = true
	var milieu := (ennemi.global_position + autre.global_position) * 0.5
	_frapper_autour(milieu, FACTEUR_CHOC)
	ChiffreDegats.afficher_texte(autre, "Choc ×2 !", couleur)
	# Le heurté part à son tour (s'il est encore là et qu'il peut voler) et peut en heurter un autre.
	if is_instance_valid(autre) and ProjectionEnnemi.peut_projeter(autre):
		_lancer(autre, vitesses[1], true)
	# Lui continue, plus lentement (ou s'arrête là s'il n'a presque plus d'élan, ou s'il est vaincu).
	if not is_instance_valid(ennemi):
		queue_free()
		return
	var vole_encore := ennemi.etat != Ennemi.Etat.MORT and vitesses[0].length() >= VITESSE_MIN
	_lancer(ennemi, vitesses[0], false)
	if not vole_encore:
		queue_free()


# Relance « corps » à « vitesse » (m/s, au sol) : un nouveau saut de ProjectionEnnemi ; le
# heurté reçoit son propre nœud (« nouveau »), qui partage le lancer.
func _lancer(corps: Ennemi, vitesse: Vector3, nouveau: bool) -> void:
	var distance := ChocsPhysiques.distance_de_vol(vitesse.length())
	if corps.etat == Ennemi.Etat.MORT:
		# Vaincu par le choc : son corps vole quand même (ProjectionEnnemi), sans plus frapper.
		ProjectionEnnemi.projeter(corps, vitesse, distance, joueur)
		return
	if vitesse.length() < VITESSE_MIN:
		corps.repousser(vitesse, joueur)
		return
	ProjectionEnnemi.projeter(corps, vitesse, distance, joueur)
	if not nouveau:
		_regler_la_duree(distance)
		return
	var suite := _poser(corps, distance)
	suite.joueur = joueur
	suite.attaque = attaque
	suite.partie = partie
	suite.multiplicateur = multiplicateur
	suite.rayon = rayon
	suite.statut = statut
	suite.scene_effet = scene_effet
	suite.couleur = couleur
	suite.frappes = frappes
	suite.a_choque = true
	suite.heurtes.append(ennemi)


# Le coup de la spéciale (× « facteur ») sur tous les ennemis à moins de « rayon » m de
# « centre » qui n'ont pas encore été frappés par ce lancer, et ils sont sonnés.
func _frapper_autour(centre: Vector3, facteur: float) -> void:
	if scene_effet != null:
		var taille := rayon if facteur <= 1.0 else rayon * TAILLE_EFFET_CHOC
		EffetPonctuel.creer(scene_effet, ennemi.get_parent(), centre + Vector3.UP * 0.3, taille,
			couleur)
	if is_instance_valid(joueur) and attaque != null:
		for noeud in ennemi.get_tree().get_nodes_in_group(TechniqueCoup.GROUPE_CIBLES):
			var autre := noeud as Ennemi
			if autre == null or autre.etat == Ennemi.Etat.MORT:
				continue
			if frappes.has(autre.get_instance_id()):
				continue
			if autre != ennemi and not autre.peut_etre_touche():
				continue
			var ecart := autre.global_position - centre
			if Vector2(ecart.x, ecart.z).length() > rayon + Attaque.RAYON_CIBLE:
				continue
			frappes[autre.get_instance_id()] = true
			if statut != null:
				autre.statuts.appliquer(statut, joueur)
			var coup := attaque.creer_coup(joueur, Vector3(ecart.x, 0.0, ecart.z))
			coup.degats *= multiplicateur * facteur
			# (Pas de recul : c'est la physique du choc qui les fait voler.)
			coup.recul = 0.0
			joueur.preparer_coup(coup, partie, 0)
			autre.recevoir_coup(coup)
	Ressenti.quand_explosion()
