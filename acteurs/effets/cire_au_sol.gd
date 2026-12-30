# cire_au_sol.gd
# La cire de la Dame aux Cierges (Crypte, étape 252), posée au sol (une FrappeAuSol qui dure) :
# - PLUIE DE CIRE (enflammee = faux) : une goutte de cire tombe sur le cercle annoncé, blesse ce
#   qui est dessous, puis laisse une FLAQUE qui colle aux pieds (statut Cire collante : le héros
#   est ralenti tant qu'il marche dedans) ;
# - FLAMMES DE CIRE (enflammee = vrai) : la traînée de feu de sa Danse des flammes ; marcher
#   dedans pose des Brûlures (étape 615 : un vrai feu, FeuAuSol).
# La roulade passe au-dessus. Synergie : l'EAU les éteint (eteindre(), appelé par la Dame quand
# elle est mouillée). Elles sont dans le groupe GROUPE (pour les retrouver toutes).
# Coop : chaque téléphone a sa copie (même classe), qui pose les statuts sur son héros.
class_name CireAuSol
extends FrappeAuSol

const GROUPE: StringName = &"cire_dame"
const COULEUR_CIRE := Color(0.96, 0.9, 0.72)
# Une flaque colle aux pieds toutes les INTERVALLE_CIRE s ; une flamme brûle toutes les
# INTERVALLE_FLAMME s (une Brûlure de plus à chaque fois).
const INTERVALLE_CIRE: float = 0.25
const INTERVALLE_FLAMME: float = 0.5
const HAUTEUR_CHUTE: float = 7.0
# Elle s'efface pendant ce temps (s), à la fin.
const FONDU: float = 0.6
const SCENE_ECLABOUSSURE: PackedScene = preload("res://acteurs/effets/sorts/impact_eau.tscn")
const SCENE_VAPEUR: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")

static var _forme_goutte: SphereMesh = null
# Les formes des flaques, partagées par toutes celles de même rayon (étape 268).
static var _formes_flaques: Dictionary = {}

## Vrai : une traînée de flammes (Brûlures) ; faux : une flaque de cire (Cire collante).
var enflammee: bool = false
## Temps (s) pendant lequel la flaque (ou la flamme) reste au sol après la frappe.
var duree_flaque: float = 6.0
## Le statut de la flaque de cire (Cire collante).
var statut_flaque: Statut = null
## L'élément du feu (son statut, la Brûlure, est posé par les flammes).
var element_feu: Element = null

var eteinte: bool = false
var temps_avant_effet: float = 0.0
var goutte: MeshInstance3D = null
var flaque: MeshInstance3D = null
var materiau_flaque := StandardMaterial3D.new()
var feu: FeuAuSol = null


func _ready() -> void:
	add_to_group(GROUPE)
	secousse = false
	duree_effacement = duree_flaque
	scene_impact = null if enflammee else SCENE_ECLABOUSSURE
	super()
	if not enflammee:
		_creer_la_flaque()
		_creer_la_goutte()


func _teinte_impact() -> Color:
	return COULEUR_CIRE


func reglages_coop() -> Dictionary:
	return {
		"enflammee": enflammee,
		"duree": duree_flaque,
		"statut": statut_flaque.resource_path if statut_flaque != null else "",
		"feu": element_feu.resource_path if element_feu != null else "",
	}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	enflammee = bool(reglages.get("enflammee", false))
	duree_flaque = float(reglages.get("duree", duree_flaque))
	var chemin_statut := str(reglages.get("statut", ""))
	if not chemin_statut.is_empty():
		statut_flaque = load(chemin_statut) as Statut
	var chemin_feu := str(reglages.get("feu", ""))
	if not chemin_feu.is_empty():
		element_feu = load(chemin_feu) as Element


# L'eau l'éteint : un nuage de vapeur, et elle disparaît vite.
func eteindre() -> void:
	if eteinte:
		return
	eteinte = true
	EffetPonctuel.creer(SCENE_VAPEUR, get_parent(), global_position, rayon, Color(0.85, 0.92, 1.0))
	if not a_frappe:
		queue_free()
		return
	# Il ne lui reste que le temps de s'effacer.
	duree_effacement = maxf(temps - attente - delai, 0.0) + FONDU


# La goutte tombe du plafond et touche le sol au moment de la frappe.
func _pendant_l_annonce(ecoule: float) -> void:
	if goutte == null:
		return
	var avancement := clampf(ecoule / maxf(delai, 0.01), 0.0, 1.0)
	goutte.position.y = HAUTEUR_CHUTE * (1.0 - avancement * avancement)


func _frapper() -> void:
	super()
	if goutte != null:
		goutte.visible = false
	if flaque != null:
		flaque.visible = true
	if enflammee:
		feu = FeuAuSol.new()
		feu.hostile = true
		feu.position.y = 0.025
		feu.ajouter_un_rond(Vector2.ZERO, rayon)
		add_child(feu)


# Après la frappe : la flaque (ou la flamme) reste, puis s'efface à la fin.
func _pendant_l_effacement(fin: float) -> void:
	disque.visible = false
	remplissage.visible = false
	var depuis := fin * duree_effacement
	var reste := duree_effacement - depuis
	var apparition := clampf(depuis / 0.2, 0.0, 1.0)
	if flaque != null and flaque.scale.x < 1.0:
		flaque.scale = Vector3(lerpf(0.4, 1.0, apparition), 1.0, lerpf(0.4, 1.0, apparition))
	# Étape 268 : la transparence n'est retouchée que pendant le fondu de la fin (avant, elle
	# ne change pas : inutile de toucher au matériau à chaque image).
	if reste < FONDU:
		if feu != null and not feu.eteint:
			feu.s_eteindre(FONDU)
		materiau_flaque.albedo_color.a = 0.8 * clampf(reste / FONDU, 0.0, 1.0)
	temps_avant_effet -= get_physics_process_delta_time()
	if temps_avant_effet <= 0.0 and not eteinte and reste > FONDU:
		temps_avant_effet = INTERVALLE_FLAMME if enflammee else INTERVALLE_CIRE
		_coller_ou_bruler()


# Le joueur et ses alliés qui marchent dedans : ralentis (cire) ou brûlés (flammes).
func _coller_ou_bruler() -> void:
	var statut := statut_flaque
	if enflammee:
		statut = element_feu.statut if element_feu != null else null
	if statut == null:
		return
	var lanceur: Ennemi = source if is_instance_valid(source) else null
	for groupe: StringName in [Ennemi.GROUPE_CIBLES, Ennemi.GROUPE_ALLIES]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var cible := noeud as Node3D
			if not _peut_toucher(cible, 0.0):
				continue
			var statuts := cible.get("statuts") as Statuts
			if statuts != null:
				statuts.appliquer(statut, lanceur, element_feu if enflammee else null)


# La flaque (cire pâle), cachée jusqu'à la frappe.
func _creer_la_flaque() -> void:
	materiau_flaque.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_flaque.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau_flaque.albedo_texture = MateriauxEffets.image_ronde()
	materiau_flaque.albedo_color = Color(COULEUR_CIRE, 0.8)
	var cle := snappedf(rayon, 0.01)
	var forme := _formes_flaques.get(cle) as PlaneMesh
	if forme == null:
		forme = PlaneMesh.new()
		# (L'image ronde s'efface vers le bord : le plan est un peu plus grand que le cercle.)
		forme.size = Vector2(cle * 2.4, cle * 2.4)
		_formes_flaques[cle] = forme
	flaque = MeshInstance3D.new()
	flaque.mesh = forme
	flaque.material_override = materiau_flaque
	flaque.position.y = 0.07
	# Elle grandit à la frappe (de 40 % à sa taille : _pendant_l_effacement).
	flaque.scale = Vector3(0.4, 1.0, 0.4)
	flaque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flaque.visible = false
	add_child(flaque)


# La goutte de cire qui tombe (une forme partagée par toutes les gouttes).
func _creer_la_goutte() -> void:
	if _forme_goutte == null:
		_forme_goutte = SphereMesh.new()
		_forme_goutte.radius = 0.3
		_forme_goutte.height = 0.75
		_forme_goutte.radial_segments = 10
		_forme_goutte.rings = 5
		var materiau := StandardMaterial3D.new()
		materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materiau.albedo_color = COULEUR_CIRE
		_forme_goutte.material = materiau
	goutte = MeshInstance3D.new()
	goutte.mesh = _forme_goutte
	goutte.position.y = HAUTEUR_CHUTE
	goutte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(goutte)
