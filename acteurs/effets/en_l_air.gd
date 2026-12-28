# en_l_air.gd
# Le statut « En l'air » (étape 419, Taijutsu : l'Uppercut céleste, puis le Poing éclair, le Dragon
# levant, la Bicyclette..., et la Toupie céleste) : l'ennemi n'agit plus et prend plus de dégâts.
# Étape 559 (demande du 25/12/2026) : il MONTE vraiment, de 1 m par coup, puis retombe et finit à
# terre. C'est ChuteProjetee qui fait ce mouvement (TechniqueEnLAir.soulever).
# Ce nœud est posé sur l'ennemi tant que le statut dure (Statut.scene_pendant) : il dessine
# l'OMBRE au sol, juste sous lui. Vu d'en haut, c'est elle qui montre à quelle hauteur il est : plus
# il monte, plus elle est petite et pâle.
class_name EnLAir
extends Node3D

const TAG: StringName = &"en_l_air"
## L'ombre : son diamètre (m) et son opacité au ras du sol, et la hauteur (m) où elle est la plus
## petite.
const DIAMETRE: float = 1.5
const OPACITE: float = 0.5
const HAUTEUR_LOIN: float = 5.0
## Hauteur (m) du dessin au-dessus du sol (les dalles des Ruines dépassent de 5 cm).
const HAUTEUR_SOL: float = 0.07

static var _plaque: PlaneMesh = null

var porteur: Ennemi = null
var ombre: MeshInstance3D = null
var matiere: StandardMaterial3D = null


# Ce statut vient d'être posé sur cet ennemi, mais il est encore au sol (posé par un coéquipier, ou
# pendant un essai) : il monte. Appelé par Statuts. « reste » : le temps (s) que dure le statut
# (presque rien : il vient de retomber, et le serveur de la coop ne l'a pas encore su).
static func soulever_si_besoin(ennemi: Ennemi, reste: float) -> void:
	if ennemi == null or ennemi.etat == Ennemi.Etat.MORT or reste < 0.5:
		return
	# Derrière un bouclier, il garde les pieds au sol (étape 592).
	if ProtectionEnnemi.est_protege(ennemi):
		ennemi.statuts.retirer(TAG)
		return
	if ProjectionEnnemi.hauteur_de(ennemi) > 0.0 or ProjectionEnnemi.dans_les_airs(ennemi):
		return
	ProjectionEnnemi.soulever(ennemi, TechniqueEnLAir.HAUTEUR_PAR_COUP, reste)


func _ready() -> void:
	porteur = get_parent() as Ennemi
	if _plaque == null:
		_plaque = PlaneMesh.new()
		_plaque.size = Vector2.ONE
	ombre = MeshInstance3D.new()
	ombre.mesh = _plaque
	ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	matiere = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(0.0, 0.0, 0.05, 0.0), false, false)
	ombre.material_override = matiere
	ombre.position.y = HAUTEUR_SOL
	add_child(ombre)


func _process(_delta: float) -> void:
	var haut := ProjectionEnnemi.hauteur_de(porteur)
	var loin := clampf(haut / HAUTEUR_LOIN, 0.0, 1.0)
	var taille := DIAMETRE * lerpf(1.0, 0.6, loin)
	ombre.scale = Vector3(taille, 1.0, taille)
	# (Invisible tant qu'il n'a pas décollé.)
	matiere.albedo_color.a = OPACITE * lerpf(1.0, 0.65, loin) * clampf(haut / 0.3, 0.0, 1.0)
