# chocs_physiques.gd
# Une petite PHYSIQUE DES CHOCS entre ennemis projetés (étape 429, demande du 21/12/2026 :
# « Crée une logique de physique dans le jeu pour régir cela »). Deux corps qui se heurtent
# s'échangent leur élan, comme deux boules de billard un peu molles :
# - chacun a une MASSE (masse()) : le volume de son corps (Ennemi.echelle_corps), × 1,5 pour une
#   élite, plus lourd s'il résiste aux reculs (resistance_recul) ; un boss ne bouge pas (masse
#   « infinie ») : le projeté rebondit dessus, sauf s'il est étourdi (étape 440) ;
# - au choc, seule compte la vitesse le long de la ligne qui relie leurs centres : celui qui
#   arrive pousse l'autre (une « impulsion », d'autant plus forte que le choc est rapide) ; la
#   vitesse de côté ne change pas (il continue de glisser de côté) ;
# - RESTITUTION : 0 = ils repartent collés ensemble, 1 = rebond parfait. 0,3 : ils repartent
#   presque ensemble, le heurté un peu devant celui qui l'a heurté.
# Rien d'autre (frottement, rotation) : le freinage du recul (Ennemi.FREINAGE_RECUL) les arrête.
# Utilisée par la Prise de lutte (ChuteLutte) ; tout static : rien à poser dans la scène.
class_name ChocsPhysiques
extends RefCounted

const RESTITUTION: float = 0.3
const FACTEUR_ELITE: float = 1.5
const MASSE_MIN: float = 0.3
const MASSE_MAX: float = 6.0
## La masse d'un corps qui ne bouge pas (boss, mini-boss...).
const MASSE_IMMOBILE: float = 1000000.0


## La masse d'un ennemi (1 = un ennemi de taille normale).
static func masse(ennemi: Ennemi) -> float:
	if not ProjectionEnnemi.peut_projeter(ennemi):
		return MASSE_IMMOBILE
	var taille := ennemi.echelle_corps
	var volume := absf(taille.x * taille.y * taille.z)
	if Elite.est_elite(ennemi):
		volume *= FACTEUR_ELITE
	var resistance := clampf(ennemi.resistance_recul, 0.0, 0.8)
	return clampf(volume / (1.0 - resistance), MASSE_MIN, MASSE_MAX)


## Les vitesses de A et de B juste après leur choc (au sol : la hauteur ne compte pas), dans
## un tableau [vitesse de A, vitesse de B]. Vide s'ils ne se rapprochent pas (pas de choc).
static func apres_le_choc(position_a: Vector3, vitesse_a: Vector3, masse_a: float,
		position_b: Vector3, vitesse_b: Vector3, masse_b: float,
		restitution: float = RESTITUTION) -> Array[Vector3]:
	var ligne := Vector3(position_b.x - position_a.x, 0.0, position_b.z - position_a.z)
	if ligne.length() < 0.01:
		ligne = Vector3(vitesse_a.x, 0.0, vitesse_a.z)
	if ligne.length() < 0.01:
		return []
	var normale := ligne.normalized()
	# La vitesse à laquelle ils se rapprochent, le long de la ligne de leurs centres.
	var rapprochement := (vitesse_a - vitesse_b).dot(normale)
	if rapprochement <= 0.0:
		return []
	# L'impulsion : ce que A donne à B (et perd), partagé selon leurs masses.
	var impulsion := (1.0 + restitution) * rapprochement / (1.0 / masse_a + 1.0 / masse_b)
	var nouvelle_a := vitesse_a - normale * (impulsion / masse_a)
	var nouvelle_b := vitesse_b + normale * (impulsion / masse_b)
	return [Vector3(nouvelle_a.x, 0.0, nouvelle_a.z), Vector3(nouvelle_b.x, 0.0, nouvelle_b.z)]


## La distance (m) que parcourt un corps lancé à « vitesse » m/s avant que le freinage du recul
## l'arrête (distance = vitesse² / (2 × freinage)).
static func distance_de_vol(vitesse: float) -> float:
	return vitesse * vitesse / (2.0 * Ennemi.FREINAGE_RECUL)


## Le rayon d'un ennemi au sol, lu dans sa forme de collision (nœud « Collision ») :
## un boss est plus large. 0,5 m si on ne trouve rien.
static func rayon(corps: Node3D) -> float:
	var collision := corps.get_node_or_null("Collision") as CollisionShape3D
	if collision == null or collision.shape == null:
		return 0.5
	var echelle := collision.global_transform.basis.get_scale().x
	var forme := collision.shape
	if forme is CapsuleShape3D:
		return (forme as CapsuleShape3D).radius * echelle
	if forme is SphereShape3D:
		return (forme as SphereShape3D).radius * echelle
	if forme is CylinderShape3D:
		return (forme as CylinderShape3D).radius * echelle
	if forme is BoxShape3D:
		var taille := (forme as BoxShape3D).size
		return maxf(taille.x, taille.z) / 2.0 * echelle
	return 0.5
