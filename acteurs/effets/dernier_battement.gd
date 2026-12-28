# dernier_battement.gd
# Le DERNIER BATTEMENT de The Loved (étape 581, demande du 28/12/2026) : quand il meurt, son cœur
# gonfle au-dessus de son corps, puis EXPLOSE : tous les ennemis à moins de « rayon » m (6) prennent
# 3 fois les PV max du héros (feu + eau) et sont projetés.
# La petite scène de l'élément Ébullition (CinematiqueCombinaison) se joue d'abord : le cœur attend
# qu'elle soit finie pour éclater, pour qu'on voie bien l'explosion.
# Son dessin (étape 597) est le grand cœur de l'atelier 3D : il gonfle, éclate à 0,5 s, et son onde
# va jusqu'au bord de la zone. Fichier absent : une boule de lumière qui bat et un disque au sol,
# faits en code, puis les impacts de feu et d'eau du jeu.
class_name DernierBattement
extends Node3D

const COULEUR: Color = Color(1.0, 0.5, 0.68)
const COULEUR_COEUR: Color = Color(1.0, 0.93, 0.88)
const SCENE_FEU: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
const SCENE_EAU: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
## Il tombe d'abord (s), puis son cœur gonfle (s).
const DUREE_CHUTE: float = 0.45
const DUREE_GONFLEMENT: float = 0.5
## Le grand cœur de l'atelier : son animation, et le rayon (m) de son onde dans le fichier.
const FICHIER: String = "res://modeles/effets/sorts/grand_coeur.glb"
const ANIMATION: String = "Explose"
const RAYON_FICHIER: float = 4.0
const HAUTEUR: float = 1.1
## La taille (m) de la boule : au début, puis juste avant d'éclater.
const TAILLE_DEBUT: float = 0.25
const TAILLE_FIN: float = 1.5

var joueur: Joueur
var attaque: Attaque
var degats: float = 0.0
var fiche: SceneCombinaison
# Son corps (il disparaît dans l'explosion). Variant : il peut déjà ne plus être là.
var corps: Variant = null
var temps_chute: float = 0.0
var temps_gonflement: float = 0.0
# Le grand cœur, et le temps (s) qu'il lui reste une fois éclaté (-1 : pas encore éclaté).
var grand_coeur: ModeleEffet = null
var temps_reste: float = -1.0
var boule: MeshInstance3D
var coeur: MeshInstance3D
var zone: MeshInstance3D


# Pose le cœur de « loved », qui vient de mourir, et demande la petite scène.
static func poser(loved: TheLoved, r: AmeliorationTheLoved) -> void:
	if r.attaque_mort == null or not is_instance_valid(loved.joueur):
		return
	var battement := DernierBattement.new()
	battement.joueur = loved.joueur
	battement.attaque = r.attaque_mort
	battement.degats = loved.joueur.points_de_vie.maximum * r.part_vie_heros_mort \
		* ObjetRenfortInvocations.facteur(loved.joueur)
	battement.fiche = r.scene_mort
	battement.corps = loved
	battement.top_level = true
	battement.position = loved.global_position
	loved.joueur.get_parent().add_child(battement)
	CinematiqueCombinaison.declencher(loved.joueur, r.scene_mort)


func _ready() -> void:
	# Effacé au changement de salle (comme les pièges).
	add_to_group(&"pieges")
	grand_coeur = ModeleEffet.creer(self, FICHIER)
	if grand_coeur != null:
		grand_coeur.scale = Vector3.ONE * attaque.rayon_explosion / RAYON_FICHIER
		return
	boule = _ajouter(SphereMesh.new(), Color(COULEUR, 0.55), Vector3.UP * HAUTEUR)
	coeur = _ajouter(SphereMesh.new(), COULEUR_COEUR, Vector3.UP * HAUTEUR)
	var disque := CylinderMesh.new()
	disque.top_radius = attaque.rayon_explosion
	disque.bottom_radius = attaque.rayon_explosion
	disque.height = 0.04
	disque.rings = 1
	zone = _ajouter(disque, Color(COULEUR, 0.22), Vector3.UP * 0.07)
	boule.visible = false
	coeur.visible = false
	zone.visible = false


func _physics_process(delta: float) -> void:
	if temps_reste >= 0.0:
		temps_reste -= delta
		if temps_reste < 0.0:
			queue_free()
		return
	temps_chute += delta
	if temps_chute < DUREE_CHUTE or CinematiqueCombinaison.se_prepare(fiche):
		return
	if grand_coeur != null and is_zero_approx(temps_gonflement):
		grand_coeur.jouer(ANIMATION)
	temps_gonflement += delta
	var avancee := clampf(temps_gonflement / DUREE_GONFLEMENT, 0.0, 1.0)
	if grand_coeur == null:
		_gonfler(avancee)
	if avancee >= 1.0:
		_eclater()


# Le cœur fait en code.
func _gonfler(avancee: float) -> void:
	boule.visible = true
	coeur.visible = true
	zone.visible = true
	# Le cœur bat de plus en plus vite pendant qu'il gonfle.
	var battement := 1.0 + 0.14 * sin(temps_gonflement * lerpf(14.0, 40.0, avancee))
	var taille := lerpf(TAILLE_DEBUT, TAILLE_FIN, avancee * avancee) * battement
	boule.scale = Vector3.ONE * taille
	coeur.scale = Vector3.ONE * taille * 0.55
	zone.scale = Vector3(avancee, 1.0, avancee)


func _eclater() -> void:
	var lieu := get_parent()
	var centre := global_position
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var ennemi := noeud as Ennemi
		if ennemi == null or not ennemi.peut_etre_touche():
			continue
		var ecart := ennemi.global_position - centre
		ecart.y = 0.0
		if ecart.length() > attaque.rayon_explosion + Attaque.rayon_de(ennemi):
			continue
		var sens := ecart.normalized() if ecart.length() > 0.05 else Vector3.FORWARD
		var coup := attaque.creer_coup(joueur, sens)
		coup.degats = degats
		ennemi.recevoir_coup(coup)
	Ressenti.quand_explosion()
	Ressenti.secouer(0.5)
	if is_instance_valid(corps):
		(corps as Node).queue_free()
	if grand_coeur != null and grand_coeur.a_l_animation(ANIMATION):
		# L'onde finit sa course avant de disparaître.
		temps_reste = grand_coeur.lecteur.get_animation(ANIMATION).length - DUREE_GONFLEMENT
		return
	DisqueExplosion.afficher(lieu, centre, attaque.rayon_explosion, COULEUR)
	EffetPonctuel.creer(SCENE_FEU, lieu, centre + Vector3.UP * 0.8, attaque.rayon_explosion, COULEUR)
	EffetPonctuel.creer(SCENE_EAU, lieu, centre + Vector3.UP * 0.5, attaque.rayon_explosion * 0.7)
	queue_free()


func _ajouter(forme: PrimitiveMesh, couleur: Color, place: Vector3) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = couleur
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.material_override = materiau
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	noeud.position = place
	add_child(noeud)
	return noeud
