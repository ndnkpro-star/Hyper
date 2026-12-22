# projection_ennemi.gd
# Un ennemi PROJETÉ (étape 406, demande du 19/12/2026), pareil pour TOUS les ennemis : il s'envole
# loin du coup, en ligne droite sur « distance » m, sonné le temps du vol (statut Projeté), en
# faisant un saut en l'air (dessin seulement). Les murs l'arrêtent (c'est la physique de
# l'ennemi qui le déplace : son recul, Ennemi.repousser).
# Qui projette : un coup dont l'attaque a « projection » > 0 (la Boule de feu : ReactionCoup
# appelle projeter() après le coup), et la Ruée d'orage (l'ennemi traîné est lancé à la fin).
# Un ennemi vaincu est toujours projeté (son corps vole, sans physique, jusqu'au 1er mur).
# Boss et mini-boss (étape 440, demande du 22/12/2026) : seulement pendant qu'ils sont ÉTOURDIS
# (voir etourdi_restant) ; ils volent alors aussi loin que les autres. Debout, ils ne bougent pas.
# Les morceaux de boss (anneaux du Serpent, statues, miroirs) ne sont jamais projetés.
# Un nœud « ProjectionEnnemi » est ajouté à l'ennemi la 1re fois (puis réutilisé).
# Étape 430 : il retient QUI l'a projeté, QUAND, et si c'était un coup du combo du héros : la
# Poursuite lunaire (spéciale du Taijutsu) cherche ainsi le dernier ennemi projeté par le héros
# (dernier_projete()), et l'arrête net (arreter()).
# Étape 441 : deux objets du héros réagissent ici : les Quilles de Borée (l'ennemi projeté blesse
# et projette ceux qu'il touche : _heurter_les_voisins) et l'Essence de poursuite (la 1re
# projection d'un ennemi étourdi : ObjetEssencePoursuite.quand_projete).
class_name ProjectionEnnemi
extends Node

const NOM_NOEUD: String = "ProjectionEnnemi"
const STATUT_PROJETE: Statut = preload("res://donnees/statuts/projete.tres")
## Hauteur (m) du saut : tant par mètre de vol, entre un minimum et un maximum.
const HAUTEUR_PAR_METRE: float = 0.3
const HAUTEUR_MIN: float = 0.5
const HAUTEUR_MAX: float = 1.6
## Un corps vaincu s'arrête à cette distance (m) d'un mur.
const MARGE_MUR: float = 0.5
## Les statuts d'un vrai étourdissement. (Pas « Projeté » ni « En l'air » : sinon une projection
## en permettrait une autre, sans fin.)
const TAG_ETOURDI: StringName = &"etourdi"
const TAGS_SONNE: Array[StringName] = [&"sonne", &"groggy"]
## Hauteur (m) du rayon qui cherche les murs devant un corps vaincu.
const HAUTEUR_RAYON: float = 0.6
## Quilles de Borée : il touche un voisin quand leurs corps sont à moins de cette distance (m).
const MARGE_CONTACT: float = 0.35

var ennemi: Ennemi = null
var temps: float = 0.0
var duree: float = 0.5
var hauteur: float = 1.0
# La hauteur posée sur son dessin à l'image d'avant (retirée ensuite).
var hauteur_posee: float = 0.0
# Un ennemi vaincu : son corps vole de « depart » à « arrivee » (sans physique).
var vaincu: bool = false
var depart: Vector3 = Vector3.ZERO
var arrivee: Vector3 = Vector3.ZERO
# Qui l'a projeté, quand (Time.get_ticks_msec), et si c'était un coup du combo (étape 430).
var lanceur: Node3D = null
var moment: int = 0
var par_un_combo: bool = false
# Quilles de Borée : l'objet du héros (null : il ne l'a pas), le héros, le sens du vol, et les
# ennemis déjà touchés par cette réaction en chaîne.
var quilles: ObjetProjectionEnChaine = null
var heros: Joueur = null
var sens_du_vol: Vector3 = Vector3.ZERO
var deja_heurtes: Array = []


# Peut-on projeter cet ennemi ? Vaincu : oui (sauf un morceau de boss) ; un boss vivant :
# seulement étourdi.
static func peut_projeter(cible: Ennemi) -> bool:
	if not is_instance_valid(cible):
		return false
	if cible is AnneauSerpent or cible is StatueEcho or cible is MiroirGivre:
		return false
	if cible.etat == Ennemi.Etat.MORT:
		return true
	if cible is Boss and (cible as Boss).temps_etourdi() <= 0.0:
		return false
	return cible.peut_etre_touche()


## Le temps (s) qu'il reste à cet ennemi à être étourdi (0 = il ne l'est pas) : le statut Étourdi,
## ou bien Sonné / Groggy quand ce n'est pas le héros qui l'a posé (un boss qui se cogne contre un
## mur, la Dame éteinte par l'eau, le Porte-dalle sans sa dalle...). Le petit « Sonné » d'une
## collision, lui, ne compte pas.
static func etourdi_restant(cible: Ennemi) -> float:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return 0.0
	var reste := 0.0
	var etourdi := cible.statuts.actifs.get(TAG_ETOURDI) as Statuts.StatutActif
	if etourdi != null:
		reste = etourdi.temps_restant
	for tag in TAGS_SONNE:
		var sonne := cible.statuts.actifs.get(tag) as Statuts.StatutActif
		if sonne == null or (is_instance_valid(sonne.source) and sonne.source is Joueur):
			continue
		reste = maxf(reste, sonne.temps_restant)
	return reste


# Projette « cible » dans le sens « sens » (au sol), sur « distance » m. « par_combo » : c'est un
# coup du combo du héros qui l'a projeté (ReactionCoup le dit). « tenu » : le héros le tenait déjà
# (Prise de lutte, Ruée d'orage) : il part même si son étourdissement vient de finir. « heurtes » :
# les ennemis déjà pris dans la même réaction en chaîne (Quilles de Borée).
static func projeter(cible: Ennemi, sens: Vector3, distance: float, source: Node3D = null,
		par_combo: bool = false, tenu: bool = false, heurtes: Array = []) -> void:
	if distance <= 0.0 or not is_instance_valid(cible):
		return
	if not peut_projeter(cible) and not (tenu and cible.peut_etre_touche()):
		return
	var direction := Vector3(sens.x, 0.0, sens.z)
	if direction.length() < 0.01:
		direction = -cible.direction_regard()
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud == null:
		noeud = ProjectionEnnemi.new()
		noeud.name = NOM_NOEUD
		noeud.ennemi = cible
		cible.add_child(noeud)
	noeud.lanceur = source
	noeud.moment = Time.get_ticks_msec()
	noeud.par_un_combo = par_combo
	noeud.heros = _heros_derriere(source)
	noeud.quilles = ObjetProjectionEnChaine.de(noeud.heros)
	noeud.deja_heurtes = heurtes if not heurtes.is_empty() else [cible]
	ObjetEssencePoursuite.quand_projete(noeud.heros, cible)
	noeud._commencer(direction.normalized(), distance, source)


# Le héros à qui on doit cette projection : lui-même, ou celui d'un allié (Âme sœur, Buddy...).
static func _heros_derriere(source: Node3D) -> Joueur:
	if not is_instance_valid(source):
		return null
	if source is Joueur:
		return source as Joueur
	return source.get(&"joueur") as Joueur


## Le dernier ennemi (encore debout) projeté par « joueur » depuis moins de « memoire » secondes,
## en préférant ceux qu'un coup de son COMBO a projetés ; null s'il n'y en a pas.
static func dernier_projete(joueur: Node3D, memoire: float) -> Ennemi:
	var meilleur: ProjectionEnnemi = null
	var maintenant := Time.get_ticks_msec()
	for objet in joueur.get_tree().get_nodes_in_group(TechniqueCoup.GROUPE_CIBLES):
		var ennemi := objet as Ennemi
		if ennemi == null or ennemi.etat == Ennemi.Etat.MORT or not ennemi.peut_etre_touche():
			continue
		var noeud := ennemi.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
		if noeud == null or noeud.lanceur != joueur or noeud.moment == 0:
			continue
		if maintenant - noeud.moment > memoire * 1000.0:
			continue
		if meilleur == null or noeud._passe_avant(meilleur):
			meilleur = noeud
	return meilleur.ennemi if meilleur != null else null


## Arrête net le vol de « cible » (s'il vole) : plus d'élan, il retombe sur place.
static func arreter(cible: Ennemi) -> void:
	if not is_instance_valid(cible):
		return
	cible.recul = Vector3.ZERO
	# Coop : le vrai ennemi (sur le serveur) s'arrête aussi.
	if cible.miroir:
		Reseau.envoyer_recul(cible, Vector3.ZERO)
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud != null and not noeud.vaincu:
		noeud.temps = noeud.duree
		noeud._poser_hauteur(0.0)
		noeud.set_physics_process(false)


# Ce vol-ci passe-t-il avant « autre » ? Un coup du combo d'abord, puis le plus récent.
func _passe_avant(autre: ProjectionEnnemi) -> bool:
	if par_un_combo != autre.par_un_combo:
		return par_un_combo
	return moment > autre.moment


func _commencer(direction: Vector3, distance: float, source: Node3D) -> void:
	temps = 0.0
	hauteur = clampf(distance * HAUTEUR_PAR_METRE, HAUTEUR_MIN, HAUTEUR_MAX)
	sens_du_vol = direction
	vaincu = ennemi.etat == Ennemi.Etat.MORT
	# La vitesse qui fait parcourir « distance » m avant que le freinage du recul l'arrête
	# (distance = vitesse² / (2 × freinage)), et le temps que ça prend.
	var vitesse := sqrt(2.0 * Ennemi.FREINAGE_RECUL * distance)
	duree = maxf(vitesse / Ennemi.FREINAGE_RECUL, 0.3)
	if vaincu:
		depart = ennemi.global_position
		arrivee = _point_d_arrivee(direction, distance)
	else:
		# Un boss résiste aux reculs (repousser() les réduit) : étourdi, il vole quand même.
		var elan := vitesse
		if ennemi is Boss:
			elan /= maxf(1.0 - ennemi.resistance_recul, 0.05)
		ennemi.repousser(direction * elan, source)
		# Sonné pendant le vol (il n'attaque pas, ne marche pas).
		var en_plus := duree + 0.15 - STATUT_PROJETE.duree
		ennemi.statuts.appliquer(STATUT_PROJETE, null, null, 1, en_plus)
	set_physics_process(true)


# Un corps vaincu : jusqu'où il vole (un peu avant le 1er mur sur son chemin).
func _point_d_arrivee(direction: Vector3, distance: float) -> Vector3:
	var haut := Vector3.UP * HAUTEUR_RAYON
	var espace := ennemi.get_world_3d().direct_space_state
	var requete := PhysicsRayQueryParameters3D.create(
		depart + haut, depart + direction * distance + haut)
	var exclus: Array[RID] = [ennemi.get_rid()]
	var jusqu_ou := distance
	# On ne garde que les murs et obstacles (pas les ennemis, ni le héros, ni le sol).
	for i in 8:
		requete.exclude = exclus
		var choc := espace.intersect_ray(requete)
		if choc.is_empty():
			break
		var corps := choc["collider"] as Node3D
		if corps != null and Projectile.est_un_obstacle(corps):
			var point: Vector3 = choc["position"]
			jusqu_ou = maxf(depart.distance_to(Vector3(point.x, depart.y, point.z)) - MARGE_MUR, 0.0)
			break
		exclus.append(choc["rid"])
	return depart + direction * jusqu_ou


func _physics_process(delta: float) -> void:
	if not is_instance_valid(ennemi):
		queue_free()
		return
	temps += delta
	var t := clampf(temps / duree, 0.0, 1.0)
	if vaincu:
		# (1 - (1 - t)²) : il part vite et ralentit.
		ennemi.global_position = depart.lerp(arrivee, 1.0 - (1.0 - t) * (1.0 - t))
	if quilles != null and is_instance_valid(heros):
		_heurter_les_voisins()
	# Le saut : une parabole (0 au départ, « hauteur » au milieu, 0 à l'arrivée).
	_poser_hauteur(4.0 * hauteur * t * (1.0 - t))
	if t >= 1.0:
		_poser_hauteur(0.0)
		set_physics_process(false)


# Quilles de Borée : les ennemis qu'il touche en volant (devant lui) sont blessés et projetés.
func _heurter_les_voisins() -> void:
	var rayon := ChocsPhysiques.rayon(ennemi) + MARGE_CONTACT
	for objet in get_tree().get_nodes_in_group(TechniqueCoup.GROUPE_CIBLES):
		var autre := objet as Ennemi
		if autre == null or autre in deja_heurtes or not autre.peut_etre_touche():
			continue
		var vers := autre.global_position - ennemi.global_position
		vers.y = 0.0
		if vers.length() > rayon + ChocsPhysiques.rayon(autre) or vers.dot(sens_du_vol) < 0.0:
			continue
		quilles.heurter(heros, autre, sens_du_vol + vers.normalized(), deja_heurtes)
		if not is_instance_valid(ennemi) or not is_inside_tree():
			return


# Le dessin de l'ennemi (son modèle 3D, sinon son corps) est levé de « valeur » m.
func _poser_hauteur(valeur: float) -> void:
	var dessin: Node3D = ennemi.modele_anime
	if dessin == null:
		dessin = ennemi.corps
	if dessin == null:
		return
	dessin.position.y += valeur - hauteur_posee
	hauteur_posee = valeur


func _exit_tree() -> void:
	if is_instance_valid(ennemi):
		_poser_hauteur(0.0)
