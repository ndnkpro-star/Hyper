# invocation_ame_soeur.gd
# Le sort neutre ÂME SŒUR (étape 289) : il invoque Âme sœur (AmeSoeur), une magicienne alliée
# qui reste jusqu'à sa mort (elle suit le héros de salle en salle). Tant qu'elle est là :
# - le bouton du sort ÉCHANGE les places du héros et d'Âme sœur (une fois toutes les
#   « recharge_echange » secondes) : une petite explosion (l'attaque du sort, 50 dégâts) éclate
#   là où était le héros ;
# - la recharge du sort (30 s) attend : elle ne démarre qu'à la mort d'Âme sœur.
# Ce nœud reste donc lui aussi d'une salle à l'autre (il quitte le groupe « pieges »).
# Ses réglages (combo, coups débloqués, bouclier, météorite, sanctuaires) sont lus par Âme sœur.
class_name InvocationAmeSoeur
extends EffetSort

const COULEUR: Color = Color(0.85, 0.6, 1.0)
const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")

## Son combo à distance (4 coups neutres).
@export var combo: Array[Attaque] = []
## Combien de coups du combo elle utilise (2, 3 puis 4 selon le niveau du sort).
@export var coups_debloques: int = 2
## Rayon (m) de l'explosion de l'échange.
@export var rayon_explosion: float = 2.5
## Temps (s) entre deux échanges.
@export var recharge_echange: float = 10.0
## Niveau 2 : le statut du Bouclier (vide = pas de bouclier) et sa recharge (s).
@export var statut_bouclier: Statut
@export var recharge_bouclier: float = 20.0
## Niveau 3 : l'attaque de la Météorite (vide = pas de météorite) et sa recharge (s).
@export var attaque_meteorite: Attaque
@export var recharge_meteorite: float = 15.0
## Niveau 3 (étape 293) : les 2 Sanctuaires (SanctuaireAme) : leur rayon (m), leur durée (s ;
## 0 = pas de sanctuaires) et le temps (s) entre deux poses.
@export var rayon_sanctuaires: float = 2.5
@export var duree_sanctuaires: float = 0.0
@export var recharge_sanctuaires: float = 20.0

var ame: AmeSoeur = null
var avant_echange: float = 0.0


func commencer() -> void:
	# Elle reste jusqu'à sa mort, même après un changement de salle.
	remove_from_group(&"pieges")
	ame = AmeSoeur.invoquer(joueur, self)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), joueur.global_position, 1.2, COULEUR)
	ChiffreDegats.afficher_texte(joueur, "Âme sœur !", COULEUR)


func _physics_process(delta: float) -> void:
	avant_echange = maxf(avant_echange - delta, 0.0)
	if not is_instance_valid(ame) or ame.est_morte:
		queue_free()
		return
	# Le joueur a changé de sort (un trésor) : Âme sœur s'en va, la nouvelle recharge peut partir.
	if not _sort_toujours_equipe():
		ame.renvoyer()
		queue_free()
	elif lanceur.sort != sort:
		_prendre_le_nouveau_niveau()


# Le sort vient de monter de niveau (aux niveaux 10 et 20 du héros) : Âme sœur, déjà là, gagne
# tout de suite ses nouveaux coups et sorts (les réglages de la scène du nouveau niveau).
func _prendre_le_nouveau_niveau() -> void:
	sort = lanceur.sort
	if sort.scene_effet == null:
		return
	var noeud := sort.scene_effet.instantiate()
	var modele := noeud as InvocationAmeSoeur
	if modele == null:
		noeud.free()
		return
	combo = modele.combo
	coups_debloques = modele.coups_debloques
	rayon_explosion = modele.rayon_explosion
	recharge_echange = modele.recharge_echange
	statut_bouclier = modele.statut_bouclier
	recharge_bouclier = modele.recharge_bouclier
	attaque_meteorite = modele.attaque_meteorite
	recharge_meteorite = modele.recharge_meteorite
	rayon_sanctuaires = modele.rayon_sanctuaires
	duree_sanctuaires = modele.duree_sanctuaires
	recharge_sanctuaires = modele.recharge_sanctuaires
	modele.free()
	ChiffreDegats.afficher_texte(ame, "Âme sœur niv. %d !" % sort.niveau, COULEUR)


func _sort_toujours_equipe() -> bool:
	return is_instance_valid(lanceur) and lanceur.sort != null and lanceur.sort.nom == sort.nom


# Tant qu'Âme sœur est là, le bouton du sort sert à l'échange.
func prend_le_bouton() -> bool:
	return is_instance_valid(ame) and not ame.est_morte and _sort_toujours_equipe()


func retient_la_recharge() -> bool:
	return is_instance_valid(ame) and not ame.est_morte


func bouton_sort() -> void:
	if joueur.est_mort or not joueur.peut_agir():
		return
	if avant_echange > 0.0:
		ChiffreDegats.afficher_texte(joueur, "Échange dans %d s" % ceili(avant_echange), COULEUR)
		return
	avant_echange = recharge_echange
	_echanger()


# L'attente avant le prochain échange, montrée sur le bouton du sort (étape 291).
func attente_du_bouton() -> Vector2:
	return Vector2(avant_echange, recharge_echange)


# Le héros et Âme sœur échangent leurs places ; une explosion éclate là où était le héros.
func _echanger() -> void:
	var place_heros := joueur.global_position
	var place_ame := ame.global_position
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), place_heros + Vector3.UP * 0.8, 1.0, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), place_ame + Vector3.UP * 0.8, 1.0, COULEUR)
	joueur.global_position = place_ame
	joueur.velocity = Vector3.ZERO
	joueur.reset_physics_interpolation()
	ame.global_position = place_heros
	ame.velocity = Vector3.ZERO
	ame.reset_physics_interpolation()
	TraitLumineux.tracer(
		lieu_des_effets(), place_heros + Vector3.UP, place_ame + Vector3.UP, COULEUR
	)
	_exploser(place_heros)


func _exploser(centre: Vector3) -> void:
	var attaque := sort.attaque
	if attaque == null:
		return
	for ennemi in ennemis_autour(centre, rayon_explosion):
		frapper_ennemi(ennemi, attaque, centre)
	DisqueExplosion.afficher(lieu_des_effets(), centre, rayon_explosion, COULEUR)
	Ressenti.quand_explosion()
