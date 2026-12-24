# objet_chute_goutte.gd
# Objet d'EAU (étape 548, demande du 24/12/2026) : la « Jarre des Danaïdes ». Chaque goutte d'eau
# lancée par le héros la remplit ; après « Gouttes Pour Une Chute » gouttes (20), la suivante est
# une GROSSE goutte : l'ennemi qu'elle touche tombe à terre.
# - Un boss (ou une des Deux Mains) compte les gouttes qu'il REÇOIT : la 20e le met à terre, étourdi
#   « Duree Boss » secondes. Ceux qui ne se couchent jamais (la Veuve de minuit, le Serpent, le
#   Marché noir, Gambit) restent debout, mais étourdis.
# - Après chaque chute, « Recharge » secondes (20) avant la suivante. Les gouttes lancées pendant ce
#   temps comptent quand même.
# Les gouttes : ProjectileChercheur (éclatement du Mouillé, Source vive, Fiole d'averse, Anneau des
# marées, Torrent, Rouquine...), qui appelle quand_lancee() et quand_touche().
# Fichier : donnees/objets/jarre_des_danaides.tres.
class_name ObjetChuteGoutte
extends Objet

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
# Les comptes : ceux du héros sont notés sur lui, ceux d'un boss sur ce boss.
const META_LANCEES: StringName = &"jarre_gouttes_lancees"
const META_RECUES: StringName = &"jarre_gouttes_recues"
const META_PRETE_A: StringName = &"jarre_prete_a"
const COULEUR_TEXTE: Color = Color(0.45, 0.8, 1.0)
const TEXTE_CHUTE: String = "À terre !"
const TEXTE_ETOURDI: String = "Étourdi !"

## Le nombre de gouttes avant une chute.
@export var gouttes_pour_une_chute: int = 20
## Temps (s) entre deux chutes (pour chaque boss, le sien).
@export var recharge: float = 20.0
## Temps (s) passé à terre par un ennemi, et par un boss.
@export var duree_a_terre: float = 1.2
@export var duree_boss: float = 2.0
## La grosse goutte : tant de fois plus grande, et de cette couleur.
@export var taille_grosse_goutte: float = 2.2
@export var couleur_grosse_goutte: Color = Color(0.85, 0.97, 1.0)


# Cet objet, si ce héros l'a (sinon null).
static func de(source: Variant) -> ObjetChuteGoutte:
	if not is_instance_valid(source) or not source is Joueur:
		return null
	for objet in (source as Joueur).objets:
		if objet is ObjetChuteGoutte:
			return objet as ObjetChuteGoutte
	return null


# Une goutte part (appelé une seule fois par goutte). La jarre est pleine ? C'est la grosse.
static func quand_lancee(goutte: ProjectileChercheur) -> void:
	var objet := ObjetChuteGoutte.de(goutte.source)
	if objet == null:
		return
	var joueur := goutte.source as Joueur
	var lancees := int(joueur.get_meta(META_LANCEES, 0))
	var pour_un_boss := is_instance_valid(goutte.cible) \
		and ObjetChuteGoutte._boss_de(goutte.cible) != null
	if lancees >= objet.gouttes_pour_une_chute and objet._est_prete(joueur) and not pour_un_boss:
		goutte.fait_tomber = true
		joueur.set_meta(META_LANCEES, 0)
		objet._noter_la_chute(joueur)
		goutte.grossir(objet.taille_grosse_goutte, objet.couleur_grosse_goutte)
		return
	joueur.set_meta(META_LANCEES, mini(lancees + 1, objet.gouttes_pour_une_chute))


# Une goutte vient de toucher « corps » (ou de disparaître sans rien toucher : null).
static func quand_touche(goutte: ProjectileChercheur, corps: Node3D) -> void:
	var objet := ObjetChuteGoutte.de(goutte.source)
	if objet == null:
		return
	var joueur := goutte.source as Joueur
	var boss := ObjetChuteGoutte._boss_de(corps) if is_instance_valid(corps) else null
	if boss != null:
		objet._remplir_un_boss(boss)
	if not goutte.fait_tomber:
		return
	goutte.fait_tomber = false
	var ennemi := corps as Ennemi if is_instance_valid(corps) else null
	if boss == null and ennemi != null:
		if ProjectionEnnemi.peut_tomber(ennemi):
			objet._mettre_a_terre(ennemi, goutte.direction, objet.duree_a_terre)
			ChiffreDegats.afficher_texte(ennemi, TEXTE_CHUTE, COULEUR_TEXTE)
			return
	# Elle n'a fait tomber personne (perdue en route, ennemi protégé ou déjà vaincu) : la jarre
	# reste pleine, la prochaine goutte essaiera à son tour.
	joueur.set_meta(META_LANCEES, objet.gouttes_pour_une_chute)
	joueur.set_meta(META_PRETE_A, 0)


# Une goutte de plus reçue par ce boss ; à la 20e, il tombe.
func _remplir_un_boss(boss: Ennemi) -> void:
	if boss.etat == Ennemi.Etat.MORT or not boss.peut_etre_touche():
		return
	var recues := mini(int(boss.get_meta(META_RECUES, 0)) + 1, gouttes_pour_une_chute)
	boss.set_meta(META_RECUES, recues)
	if recues < gouttes_pour_une_chute or not _est_prete(boss) or _est_protege(boss):
		return
	boss.set_meta(META_RECUES, 0)
	_noter_la_chute(boss)
	# Groggy, et pas Étourdi : un boss résiste 10 s à un 2e étourdissement, pas à la jarre pleine.
	boss.statuts.appliquer(STATUT_GROGGY, null, null, 1, duree_boss - STATUT_GROGGY.duree)
	var se_couche := ProjectionEnnemi.peut_tomber(boss)
	if se_couche:
		_mettre_a_terre(boss, Vector3.ZERO, duree_boss)
	ChiffreDegats.afficher_texte(boss, TEXTE_CHUTE if se_couche else TEXTE_ETOURDI, COULEUR_TEXTE)
	Ressenti.quand_explosion()


func _mettre_a_terre(ennemi: Ennemi, sens: Vector3, duree: float) -> void:
	ProjectionEnnemi.faire_tomber(ennemi, sens)
	ProjectionEnnemi.tenir_a_terre(ennemi, duree)


func _est_prete(porteur: Node) -> bool:
	return Time.get_ticks_msec() >= int(porteur.get_meta(META_PRETE_A, 0))


func _noter_la_chute(porteur: Node) -> void:
	porteur.set_meta(META_PRETE_A, Time.get_ticks_msec() + roundi(recharge * 1000.0))


# Le boss touché quand on touche ce corps : lui-même, la tête du Serpent pour un de ses anneaux,
# une des Deux Mains ; null pour un ennemi ordinaire.
static func _boss_de(corps: Node3D) -> Ennemi:
	if corps is AnneauSerpent:
		var tete := (corps as AnneauSerpent).tete
		return tete if is_instance_valid(tete) else null
	if corps is Boss or corps is MainGeante:
		return corps as Ennemi
	return null


# Un boss derrière son bouclier (la Veuve de minuit au cadran fermé, Gambit fermé, une main qui
# tient une pièce) : la jarre attend qu'il s'ouvre.
static func _est_protege(boss: Ennemi) -> bool:
	if BouclierMagique.protege(boss):
		return true
	return boss.has_method(&"est_protege") and bool(boss.call(&"est_protege"))
