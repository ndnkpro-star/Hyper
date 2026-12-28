# projection_ennemi.gd
# Un ennemi PROJETÉ (étape 406, demande du 19/12/2026), pareil pour TOUS les ennemis : il s'envole
# loin du coup, en ligne droite sur « distance » m, sonné jusqu'à ce qu'il se relève (statut
# Projeté). Les murs l'arrêtent (c'est la physique de l'ennemi qui le déplace : son recul,
# Ennemi.repousser). Le dessin de sa chute (tours en l'air, impact, fissure du sol, rebond...)
# est dans ChuteProjetee (étape 457).
# Qui projette : un coup dont l'attaque a « projection » > 0 (la Boule de feu : ReactionCoup
# appelle projeter() après le coup), et la Ruée d'orage (l'ennemi traîné est lancé à la fin).
# Un ennemi vaincu est toujours projeté (son corps vole, sans physique, jusqu'au 1er mur).
# Boss et mini-boss (étape 440, demande du 22/12/2026) : seulement pendant qu'ils sont ÉTOURDIS
# (voir etourdi_restant) ; ils volent alors aussi loin que les autres. Debout, ils ne bougent pas.
# Les morceaux de boss (anneaux du Serpent, statues, miroirs) ne sont jamais projetés.
# Un nœud « ProjectionEnnemi » est ajouté à l'ennemi la 1re fois (puis réutilisé).
# Étape 520 : un ennemi ÉTOURDI tombe à terre sans être projeté (faire_tomber(), appelé par
# Statuts). est_a_terre() / dans_les_airs() : pour le Coup de grâce de l'épée, qui frappe à terre.
# Étape 430 : il retient QUI l'a projeté, QUAND, et si c'était un coup du combo du héros : la
# Poursuite lunaire (spéciale du Taijutsu) cherche ainsi le dernier ennemi projeté par le héros
# (dernier_projete()), et l'arrête net (arreter()).
# Étape 441 : deux objets du héros réagissent ici : les Quilles de Borée (l'ennemi projeté blesse
# et projette ceux qu'il touche : _heurter_les_voisins) et l'Essence de poursuite (la 1re
# projection d'un ennemi étourdi : ObjetEssencePoursuite.quand_projete).
# Étape 559 : soulever() le met EN L'AIR (1 m de plus par coup) ; en retouchant le sol, il est à
# terre (_retomber_a_terre). Les coups passent par TechniqueEnLAir.soulever, qui pose le statut.
class_name ProjectionEnnemi
extends Node

const NOM_NOEUD: String = "ProjectionEnnemi"
const STATUT_PROJETE: Statut = preload("res://donnees/statuts/projete.tres")
## Hauteur (m) du saut : tant par mètre de vol, entre un minimum et un maximum (étape 457 : il
## monte plus haut ; avant : 0,3 par mètre, de 0,5 à 1,6 m).
const HAUTEUR_PAR_METRE: float = 0.42
const HAUTEUR_MIN: float = 0.9
const HAUTEUR_MAX: float = 2.4
## Un corps vaincu s'arrête à cette distance (m) d'un mur.
const MARGE_MUR: float = 0.5
## Il s'écrase contre un mur s'il le heurte de face, au moins à cette vitesse (m/s).
const VITESSE_CHOC_MUR: float = 2.5
const FACE_AU_MUR: float = -0.45
## Les statuts d'un vrai étourdissement. (Pas « Projeté » ni « En l'air » : sinon une projection
## en permettrait une autre, sans fin.)
## Un boss projeté (il est donc étourdi, brisé ou à terre) part plus loin (étape 577).
const FACTEUR_DISTANCE_BOSS: float = 2.0
const TAG_ETOURDI: StringName = &"etourdi"
const TAGS_SONNE: Array[StringName] = [&"sonne", &"groggy"]
## Hauteur (m) du rayon qui cherche les murs devant un corps vaincu.
const HAUTEUR_RAYON: float = 0.6
## Relevé depuis moins de ce temps (s), le Coup de grâce le recouche encore (étape 547).
const TEMPS_JUSTE_DEBOUT: float = 0.35
## Quilles de Borée : il touche un voisin quand leurs corps sont à moins de cette distance (m).
const MARGE_CONTACT: float = 0.35

var ennemi: Ennemi = null
var temps: float = 0.0
var duree: float = 0.5
# Le dessin de sa chute (étape 457).
var chute: ChuteProjetee = null
# Un ennemi vaincu : son corps vole tout seul (sans physique) depuis « depart », à « vitesse »
# m/s au départ (elle diminue), sur « longueur » m au plus ; « contre_un_mur » : c'est un mur
# qui l'arrête là.
var vaincu: bool = false
var depart: Vector3 = Vector3.ZERO
var vitesse: float = 0.0
var longueur: float = 0.0
var contre_un_mur: bool = false
# Qui l'a projeté, quand (Time.get_ticks_msec), et si c'était un coup du combo (étape 430).
var lanceur: Node3D = null
var moment: int = 0
var par_un_combo: bool = false
# Quand il s'est relevé pour la dernière fois (Time.get_ticks_msec ; 0 = jamais tombé).
var releve_a: int = 0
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
	if cible is AnneauSerpent or cible is StatueEcho or cible is MiroirGivre or cible is Coucou:
		return false
	# Une image de l'Illusionniste ; une des Deux Mains, ou Gambit (même vaincues, elles restent là).
	if (cible is Illusionniste and (cible as Illusionniste).faux) or cible is MainGeante \
			or cible is Gambit:
		return false
	# L'Échassier, tant qu'il est sur ses échasses.
	if cible is Echassier and not (cible as Echassier).est_au_sol():
		return cible.etat == Ennemi.Etat.MORT
	# L'Échiquier : César tant qu'on le porte, le Destrier en plein saut, le Pion derrière son
	# bouclier ou sous un brancard.
	if _piece_intouchable(cible):
		return cible.etat == Ennemi.Etat.MORT
	# Un ennemi au bouclier magique ; le Garde de cuivre, tant que son ressort est remonté ; le
	# Diable, tant que sa boîte est fermée ; la Veuve de minuit, tant que son cadran est fermé.
	if BouclierMagique.protege(cible) \
			or (cible is Automate and (cible as Automate).est_protege()) \
			or (cible is DiableEnBoite and (cible as DiableEnBoite).est_protege()) \
			or (cible is VeuveMinuit and (cible as VeuveMinuit).est_protege()):
		return false
	if cible.etat == Ennemi.Etat.MORT:
		return true
	if cible is Boss and (cible as Boss).temps_etourdi() <= 0.0:
		return false
	return cible.peut_etre_touche()


# Une pièce de l'Échiquier qu'on ne peut pas projeter en ce moment.
static func _piece_intouchable(cible: Ennemi) -> bool:
	if cible is Cesar:
		return not (cible as Cesar).a_pied
	if cible is Destrier:
		return (cible as Destrier).en_vol
	if cible is PionGladiateur:
		var pion := cible as PionGladiateur
		return pion.est_protege() or pion.porte_pour != null
	return false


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
# (Ruée d'orage) : il part même si son étourdissement vient de finir. « heurtes » :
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
	var noeud := _noeud_de(cible)
	noeud.lanceur = source
	noeud.moment = Time.get_ticks_msec()
	noeud.par_un_combo = par_combo
	noeud.heros = _heros_derriere(source)
	noeud.quilles = ObjetProjectionEnChaine.de(noeud.heros)
	noeud.deja_heurtes = heurtes if not heurtes.is_empty() else [cible]
	ObjetEssencePoursuite.quand_projete(noeud.heros, cible)
	var portee := distance
	if cible is Boss and cible.etat != Ennemi.Etat.MORT:
		portee *= FACTEUR_DISTANCE_BOSS
	noeud._commencer(direction.normalized(), portee, source)


# Le nœud de cet ennemi (ajouté la 1re fois).
static func _noeud_de(cible: Ennemi) -> ProjectionEnnemi:
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud == null:
		noeud = ProjectionEnnemi.new()
		noeud.name = NOM_NOEUD
		noeud.ennemi = cible
		cible.add_child(noeud)
	return noeud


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


## Un ennemi étourdi tombe à terre, et y reste tant qu'il est étourdi (étape 520). Ceux qu'on ne
## peut pas projeter restent debout, comme la Veuve de minuit (12 pattes !), le Serpent, et le
## Marché noir en dehors d'un BREAK (étape 573). « sens » : vers où il bascule (en arrière si on
## ne dit rien).
static func faire_tomber(cible: Ennemi, sens: Vector3 = Vector3.ZERO) -> void:
	if not peut_tomber(cible):
		return
	var noeud := _noeud_de(cible)
	var vers := Vector3(sens.x, 0.0, sens.z)
	if vers.length() < 0.01:
		vers = -cible.direction_regard()
		vers.y = 0.0
	if noeud.chute == null:
		noeud.chute = ChuteProjetee.new(cible)
	noeud.chute.tomber(vers.normalized())
	noeud.set_physics_process(true)


static func peut_tomber(cible: Ennemi) -> bool:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return false
	if cible is VeuveMinuit or cible is SerpentBraises:
		return false
	if cible is MarcheNoirBoss and (cible as MarcheNoirBoss).etourdi_force <= 0.0:
		return false
	return peut_projeter(cible)


# Est-il à terre ? (Un boss étourdi qui ne se couche pas compte aussi : il est à sa merci.)
static func est_a_terre(cible: Ennemi) -> bool:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return false
	if not cible.peut_etre_touche():
		return false
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud != null and noeud.chute != null and noeud.chute.est_a_terre():
		return true
	if cible is MainGeante:
		return (cible as MainGeante).est_tombee()
	return cible is Boss and not peut_tomber(cible) and (cible as Boss).temps_etourdi() > 0.0


## Vole-t-il en ce moment (il va retomber à terre) ?
static func dans_les_airs(cible: Ennemi) -> bool:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return false
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud == null or noeud.chute == null:
		return false
	return noeud.chute.phase in [ChuteProjetee.Phase.VOL, ChuteProjetee.Phase.MUR,
		ChuteProjetee.Phase.BASCULE, ChuteProjetee.Phase.SOULEVE]


## Vient-il tout juste de se relever ? (Le joueur a appuyé un rien trop tard : étape 547.)
static func juste_debout(cible: Ennemi) -> bool:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return false
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud == null or noeud.releve_a == 0 or not cible.peut_etre_touche():
		return false
	var pas := Engine.get_physics_frames() - noeud.releve_a
	return pas <= TEMPS_JUSTE_DEBOUT * Engine.physics_ticks_per_second


## Il se relève, ou vient de le faire : il retombe à la renverse (étape 547).
static func recoucher(cible: Ennemi) -> void:
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud == null or noeud.chute == null or noeud.vaincu:
		return
	if noeud.chute.phase == ChuteProjetee.Phase.RELEVE or juste_debout(cible):
		noeud.chute.recoucher()
		noeud.set_physics_process(true)


## Le temps (s) avant que cet ennemi, en l'air ou qui bascule, touche le sol (0 = il y est).
static func temps_avant_le_sol(cible: Ennemi) -> float:
	if not is_instance_valid(cible):
		return 0.0
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	return noeud.chute.temps_avant_le_sol() if noeud != null and noeud.chute != null else 0.0


## Le héros garde cet ennemi à terre pendant « secondes » (il n'agit pas).
static func tenir_a_terre(cible: Ennemi, secondes: float) -> void:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud != null and noeud.chute != null:
		noeud.chute.tenu = maxf(noeud.chute.tenu, secondes)
	var en_plus := secondes + ChuteProjetee.DUREE_RELEVE * 0.5 - STATUT_PROJETE.duree
	cible.statuts.appliquer(STATUT_PROJETE, null, null, 1, en_plus)


## Le héros porte cet ennemi dans les airs (le Lotus, étape 555) : à rappeler à chaque pas, voir
## ChuteProjetee.porter. L'ennemi reste sur place : seul son dessin monte.
static func porter(cible: Ennemi, vers: Vector3, levee: float, angle: float,
		vrille: float) -> void:
	if not is_instance_valid(cible) or cible.etat == Ennemi.Etat.MORT:
		return
	var noeud := _noeud_de(cible)
	if noeud.chute == null:
		noeud.chute = ChuteProjetee.new(cible)
	cible.recul = Vector3.ZERO
	noeud.chute.porter(vers, levee, angle, vrille)
	noeud.set_physics_process(true)


## Un coup du héros met cet ennemi en l'air, « de_combien » m plus haut que là où il est (voir
## ChuteProjetee.soulever). L'ennemi reste sur place : seul son dessin monte. Renvoie son temps en
## l'air (s).
static func soulever(cible: Ennemi, de_combien: float, duree: float) -> float:
	var noeud := _noeud_de(cible)
	if noeud.chute == null:
		noeud.chute = ChuteProjetee.new(cible)
	if noeud.chute.phase == ChuteProjetee.Phase.VOL:
		# Rattrapé en plein vol : il ne file plus.
		cible.recul = Vector3.ZERO
		if cible.miroir:
			Reseau.envoyer_recul(cible, Vector3.ZERO)
	noeud.temps = noeud.duree
	noeud.set_physics_process(true)
	return noeud.chute.soulever(de_combien, duree)


## À quelle hauteur (m) est son corps en ce moment (0 = au sol) ?
static func hauteur_de(cible: Ennemi) -> float:
	if not is_instance_valid(cible):
		return 0.0
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	return noeud.chute.hauteur_du_corps() if noeud != null and noeud.chute != null else 0.0


## Lâché en plein vol, il retombe.
static func lacher(cible: Variant) -> void:
	if not is_instance_valid(cible):
		return
	var noeud := (cible as Ennemi).get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud != null and noeud.chute != null:
		noeud.chute.lacher()


## Plaqué au sol, même en plein vol.
static func plaquer(cible: Ennemi) -> void:
	if not is_instance_valid(cible):
		return
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ProjectionEnnemi
	if noeud != null and noeud.chute != null and not noeud.vaincu:
		cible.recul = Vector3.ZERO
		noeud.chute.plaquer()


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
		noeud.chute.remettre_debout()
		noeud.set_physics_process(false)


# Ce vol-ci passe-t-il avant « autre » ? Un coup du combo d'abord, puis le plus récent.
func _passe_avant(autre: ProjectionEnnemi) -> bool:
	if par_un_combo != autre.par_un_combo:
		return par_un_combo
	return moment > autre.moment


func _commencer(direction: Vector3, distance: float, source: Node3D) -> void:
	temps = 0.0
	sens_du_vol = direction
	# Il file : il n'est plus seulement « En l'air ».
	ennemi.statuts.retirer(EnLAir.TAG)
	vaincu = ennemi.etat == Ennemi.Etat.MORT
	# La vitesse qui fait parcourir « distance » m avant que le freinage du recul l'arrête
	# (distance = vitesse² / (2 × freinage)), et le temps que ça prend.
	vitesse = sqrt(2.0 * Ennemi.FREINAGE_RECUL * distance)
	duree = maxf(vitesse / Ennemi.FREINAGE_RECUL, 0.3)
	if chute == null:
		chute = ChuteProjetee.new(ennemi)
	var hauteur := clampf(distance * HAUTEUR_PAR_METRE, HAUTEUR_MIN, HAUTEUR_MAX)
	chute.commencer(direction, distance, duree, hauteur, vaincu)
	if vaincu:
		_lancer_le_corps()
	else:
		# Un boss résiste aux reculs (repousser() les réduit) : étourdi, il vole quand même.
		var elan := vitesse
		if ennemi is Boss:
			elan /= maxf(1.0 - ennemi.resistance_recul, 0.05)
		# (Projeté par un allié : c'est le héros qui l'a déplacé, pour ses objets.)
		ennemi.repousser(direction * elan, heros if heros != null else source)
		# Sonné pendant le vol et tant qu'il est au sol (il n'attaque pas, ne marche pas).
		var sonne := chute.duree_vol + ChuteProjetee.SONNE_APRES_VOL
		ennemi.statuts.appliquer(STATUT_PROJETE, null, null, 1, sonne - STATUT_PROJETE.duree)
	set_physics_process(true)


# Un corps vaincu vole tout seul, sans physique : jusqu'où ? Il ne disparaît qu'après sa chute.
func _lancer_le_corps() -> void:
	temps = 0.0
	depart = ennemi.global_position
	_chercher_le_mur(vitesse * vitesse / (2.0 * Ennemi.FREINAGE_RECUL))
	if ennemi.disparition != null and ennemi.disparition.is_valid():
		ennemi.disparition.pause()


# Jusqu'où il peut voler : « distance » m, ou un peu avant le 1er mur sur son chemin.
func _chercher_le_mur(distance: float) -> void:
	var haut := Vector3.UP * HAUTEUR_RAYON
	var espace := ennemi.get_world_3d().direct_space_state
	var requete := PhysicsRayQueryParameters3D.create(
		depart + haut, depart + sens_du_vol * distance + haut)
	var exclus: Array[RID] = [ennemi.get_rid()]
	longueur = distance
	contre_un_mur = false
	# On ne garde que les murs et obstacles (pas les ennemis, ni le héros, ni le sol).
	for i in 8:
		requete.exclude = exclus
		var choc := espace.intersect_ray(requete)
		if choc.is_empty():
			return
		var corps := choc["collider"] as Node3D
		if corps != null and Projectile.est_un_obstacle(corps):
			var point: Vector3 = choc["position"]
			longueur = maxf(depart.distance_to(Vector3(point.x, depart.y, point.z)) - MARGE_MUR, 0.0)
			contre_un_mur = true
			return
		exclus.append(choc["rid"])


func _physics_process(delta: float) -> void:
	if not is_instance_valid(ennemi):
		queue_free()
		return
	temps += delta
	if not vaincu and ennemi.etat == Ennemi.Etat.MORT:
		# Vaincu en plein vol : son corps continue sur son élan.
		vaincu = true
		vitesse = ennemi.recul.length()
		_lancer_le_corps()
	if vaincu:
		_deplacer_le_corps()
	elif _s_ecrase_contre_un_mur():
		chute.heurter_un_mur()
	if quilles != null and is_instance_valid(heros) and temps <= duree:
		_heurter_les_voisins()
		if not is_instance_valid(ennemi) or not is_inside_tree():
			return
	var en_l_air := chute.phase == ChuteProjetee.Phase.SOULEVE
	if chute.avancer(delta) and temps >= duree:
		_finir()
	elif en_l_air and chute.phase == ChuteProjetee.Phase.REBOND:
		_retomber_a_terre()


# Mis en l'air, il vient de s'écraser au sol : il n'est plus « En l'air » mais à terre, sonné
# jusqu'à ce qu'il se relève.
func _retomber_a_terre() -> void:
	if vaincu or ennemi.etat == Ennemi.Etat.MORT:
		return
	ennemi.statuts.retirer(EnLAir.TAG)
	ennemi.statuts.appliquer(
		STATUT_PROJETE, null, null, 1, ChuteProjetee.SONNE_APRES_VOL - STATUT_PROJETE.duree)


# Il part vite et ralentit (le même freinage que le recul d'un ennemi vivant).
func _deplacer_le_corps() -> void:
	var t := minf(temps, vitesse / Ennemi.FREINAGE_RECUL)
	var parcouru := vitesse * t - Ennemi.FREINAGE_RECUL * t * t / 2.0
	if parcouru >= longueur:
		parcouru = longueur
		if contre_un_mur:
			contre_un_mur = false
			chute.heurter_un_mur()
	ennemi.global_position = depart + sens_du_vol * parcouru


# Vivant : vient-il de heurter un mur de face, encore lancé ? (Pas le sol, ni un personnage.)
func _s_ecrase_contre_un_mur() -> bool:
	if chute.phase != ChuteProjetee.Phase.VOL or ennemi.recul.length() < VITESSE_CHOC_MUR:
		return false
	for index in ennemi.get_slide_collision_count():
		var contact := ennemi.get_slide_collision(index)
		if contact.get_collider() is CharacterBody3D:
			continue
		var normale := contact.get_normal()
		if absf(normale.y) < 0.5 and normale.dot(sens_du_vol) < FACE_AU_MUR:
			return true
	return false


# La chute est finie. Vaincu : son corps peut maintenant disparaître.
func _finir() -> void:
	set_physics_process(false)
	releve_a = Engine.get_physics_frames()
	if vaincu and ennemi.disparition != null and ennemi.disparition.is_valid():
		ennemi.disparition.play()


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
