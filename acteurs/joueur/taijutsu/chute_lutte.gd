# chute_lutte.gd
# L'ennemi LANCÉ par la Prise de lutte (étape 421) : ce nœud le suit pendant son vol. Quand il
# heurte un mur ou un autre ennemi, ou qu'il retombe (fin du vol), le choc frappe tous les
# ennemis autour de lui (lui compris) avec le coup de la spéciale, et les sonne.
# Les réglages (attaque, rayon, statut, effet) sont copiés de la technique : elle disparaît avant
# la fin du vol.
class_name ChuteLutte
extends Node

const NOM_NOEUD: String = "ChuteLutte"
## Le vol ne peut pas s'arrêter (sur un choc) avant ce nombre de secondes.
const TEMPS_MIN: float = 0.08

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


static func suivre(lance: Ennemi, technique: TechniquePrise, distance: float) -> void:
	var noeud := ChuteLutte.new()
	noeud.name = NOM_NOEUD
	noeud.ennemi = lance
	noeud.joueur = technique.joueur
	noeud.attaque = technique.attaque
	noeud.partie = technique.partie
	if technique.combat != null:
		noeud.multiplicateur = technique.combat.multiplicateur_degats
	noeud.rayon = technique.rayon_chute
	noeud.statut = technique.statut_chute
	noeud.scene_effet = technique.scene_chute
	noeud.couleur = technique.couleur
	# Le temps du vol (comme ProjectionEnnemi : la vitesse qui parcourt « distance » m).
	var vitesse := sqrt(2.0 * Ennemi.FREINAGE_RECUL * distance)
	noeud.duree = maxf(vitesse / Ennemi.FREINAGE_RECUL, 0.3)
	var ancien := lance.get_node_or_null(NOM_NOEUD)
	if ancien != null:
		ancien.name = NOM_NOEUD + "_fini"
		ancien.queue_free()
	lance.add_child(noeud)


# (Ce nœud est un enfant de l'ennemi : il passe juste après son move_and_slide.)
func _physics_process(delta: float) -> void:
	if not is_instance_valid(ennemi):
		queue_free()
		return
	temps += delta
	if temps >= duree or (temps >= TEMPS_MIN and _heurte_quelque_chose()):
		_s_ecraser()


func _heurte_quelque_chose() -> bool:
	for index in ennemi.get_slide_collision_count():
		var collision := ennemi.get_slide_collision(index)
		var heurte := collision.get_collider()
		if heurte is Joueur:
			continue
		if heurte is Ennemi or absf(collision.get_normal().y) < 0.5:
			return true
	return false


func _s_ecraser() -> void:
	var centre := ennemi.global_position
	if scene_effet != null:
		var lieu := centre + Vector3.UP * 0.3
		EffetPonctuel.creer(scene_effet, ennemi.get_parent(), lieu, rayon, couleur)
	if is_instance_valid(joueur) and attaque != null:
		for noeud in ennemi.get_tree().get_nodes_in_group(TechniqueCoup.GROUPE_CIBLES):
			var autre := noeud as Ennemi
			if autre == null or autre.etat == Ennemi.Etat.MORT:
				continue
			if autre != ennemi and not autre.peut_etre_touche():
				continue
			var ecart := autre.global_position - centre
			if Vector2(ecart.x, ecart.z).length() > rayon + Attaque.RAYON_CIBLE:
				continue
			if statut != null:
				autre.statuts.appliquer(statut, joueur)
			var coup := attaque.creer_coup(joueur, Vector3(ecart.x, 0.0, ecart.z))
			coup.degats *= multiplicateur
			joueur.preparer_coup(coup, partie, 0)
			autre.recevoir_coup(coup)
	Ressenti.quand_explosion()
	queue_free()
