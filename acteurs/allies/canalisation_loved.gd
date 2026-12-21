# canalisation_loved.gd
# La CANALISATION de The Loved 2 (étape 428, demande du 21/12/2026). Chaque fois que The Loved
# a encaissé « degats_pour_canalisation » dégâts (200), il canalise 3 s sur le héros. Rien ne
# l'interrompt (ni les coups, ni sa provocation, ni le changement de salle) : seule sa mort
# l'arrête. Pendant ce temps, il reste sur place, tourné vers le héros ; un rayon rose va de lui
# au héros, et un cercle magique est posé sous chacun des deux (CercleCanalisation).
# À la fin : la recharge du sort du héros est réduite de « part_recharge_rendue » (100 % = le sort
# est prêt tout de suite). Les dégâts encaissés PENDANT la canalisation ne comptent pas.
# Réglages : la carte (AmeliorationTheLoved). The Loved garde cet objet (TheLoved.canalisation).
class_name CanalisationLoved
extends RefCounted

const COULEUR: Color = Color(1.0, 0.62, 0.84)
const COULEUR_COEUR: Color = Color(1.0, 0.95, 0.75)
# Hauteur (m) du départ du rayon sur The Loved (avec son modèle de 2,5 m, ou ses formes simples)
# et de son arrivée sur le héros.
const DEPART_MODELE: float = 1.6
const DEPART: float = 0.9
const ARRIVEE: float = 0.9
const EPAISSEUR: float = 0.1

var loved: TheLoved
var degats_encaisses: float = 0.0
# Secondes depuis le début de la canalisation (-1 = pas de canalisation).
var temps: float = -1.0
var duree: float = 3.0
var rayon: MeshInstance3D
var coeur: MeshInstance3D
var cercle_lanceur: CercleCanalisation = null
var cercle_heros: CercleCanalisation = null


func _init(son_loved: TheLoved) -> void:
	loved = son_loved
	rayon = _ajouter_un_trait(EPAISSEUR, COULEUR, 8)
	coeur = _ajouter_un_trait(EPAISSEUR * 0.35, COULEUR_COEUR, 6)


func en_cours() -> bool:
	return temps >= 0.0


# Appelée à chaque dégât qu'il reçoit (déjà réduit par sa provocation).
func encaisser(degats: float, r: AmeliorationTheLoved) -> void:
	if r.degats_pour_canalisation <= 0.0 or en_cours() or loved.est_mort:
		return
	degats_encaisses += degats
	if degats_encaisses >= r.degats_pour_canalisation:
		_commencer(r)


# À chaque pas de physique : vrai tant qu'il canalise.
func avancer(delta: float, r: AmeliorationTheLoved) -> bool:
	if not en_cours():
		return false
	temps += delta
	if temps >= duree:
		_finir(r)
		return false
	_placer_le_rayon()
	return true


# Tout s'arrête (sa mort, son renvoi) : le rayon et les cercles disparaissent, sans effet.
func arreter() -> void:
	temps = -1.0
	rayon.visible = false
	coeur.visible = false
	CercleCanalisation.enlever(cercle_lanceur)
	CercleCanalisation.enlever(cercle_heros)
	cercle_lanceur = null
	cercle_heros = null


func _commencer(r: AmeliorationTheLoved) -> void:
	degats_encaisses = 0.0
	temps = 0.0
	duree = r.duree_canalisation
	var diametre := CercleCanalisation.DIAMETRE_HEROS
	if loved.modele_anime != null:
		diametre = CercleCanalisation.DIAMETRE_BOSS
	cercle_lanceur = CercleCanalisation.poser(loved, COULEUR, diametre, loved)
	cercle_heros = CercleCanalisation.poser(loved.joueur, COULEUR,
		CercleCanalisation.DIAMETRE_CIBLE, loved)
	ChiffreDegats.afficher_texte(loved, "Canalisation !", COULEUR)
	if loved.modele_anime != null:
		# Les mains vers le héros, pendant toute la canalisation.
		loved.modele_anime.jouer_action(loved.modele_anime.description.anim_sort, duree)
	_placer_le_rayon()


func _finir(r: AmeliorationTheLoved) -> void:
	arreter()
	var joueur := loved.joueur
	if not is_instance_valid(joueur) or joueur.est_mort:
		return
	var lanceur := joueur.lanceur_sort
	if lanceur == null or lanceur.sort == null:
		return
	if lanceur.charges >= lanceur.charges_max():
		ChiffreDegats.afficher_texte(joueur, "Sort déjà prêt", COULEUR)
		return
	lanceur.raccourcir_recharge(r.part_recharge_rendue)
	ChiffreDegats.afficher_texte(joueur, "Sort rechargé !", COULEUR)
	EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, joueur.get_parent(), joueur.global_position,
		1.0, COULEUR)


# Le rayon : deux cylindres étirés entre sa poitrine et celle du héros, qui palpitent.
func _placer_le_rayon() -> void:
	var joueur := loved.joueur
	if not is_instance_valid(joueur):
		return
	var hauteur := DEPART_MODELE if loved.modele_anime != null else DEPART
	var depart := loved.global_position + Vector3.UP * hauteur
	var arrivee := joueur.global_position + Vector3.UP * ARRIVEE
	var ecart := arrivee - depart
	var longueur := ecart.length()
	rayon.visible = longueur > 0.05
	coeur.visible = rayon.visible
	if not rayon.visible:
		return
	var axe_y := ecart / longueur
	var autre := Vector3.RIGHT
	if absf(axe_y.y) < 0.95:
		autre = Vector3.UP
	var axe_x := axe_y.cross(autre).normalized()
	var axe_z := axe_x.cross(axe_y)
	# Il palpite de plus en plus vite, jusqu'à la fin de la canalisation.
	var avancee := clampf(temps / maxf(duree, 0.01), 0.0, 1.0)
	var epaisseur := 1.0 + 0.4 * sin(temps * lerpf(8.0, 20.0, avancee))
	var place := Transform3D(Basis(axe_x * epaisseur, axe_y * longueur, axe_z * epaisseur),
		depart + ecart * 0.5)
	rayon.global_transform = place
	coeur.global_transform = place


# Un cylindre de 1 m, caché, posé en « top_level » sous The Loved (recopié en coop par les reflets).
func _ajouter_un_trait(rayon_trait: float, couleur: Color, cotes: int) -> MeshInstance3D:
	var forme := CylinderMesh.new()
	forme.top_radius = rayon_trait
	forme.bottom_radius = rayon_trait
	forme.height = 1.0
	forme.radial_segments = cotes
	forme.rings = 1
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = Color(couleur, 0.8)
	GardeMateriaux.garder(materiau)
	var trait_rayon := MeshInstance3D.new()
	trait_rayon.mesh = forme
	trait_rayon.material_override = materiau
	trait_rayon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trait_rayon.top_level = true
	trait_rayon.visible = false
	loved.add_child(trait_rayon)
	return trait_rayon
