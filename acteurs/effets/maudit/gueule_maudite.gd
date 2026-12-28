# gueule_maudite.gd
# LE FESTIN de M le Maudit (étape 583) : un trou noir s'ouvre au sol sous le héros, puis une gueule
# en jaillit et claque. Elles le poursuivent, l'une après l'autre ; la dernière est GÉANTE.
# (Si la géante attrape M lui-même, il est mordu et reste groggy : voir Maudit.mordu().)
class_name GueuleMaudite
extends FrappeAuSol

const NOIR := Color(0.05, 0.0, 0.09, 0.72)
## Les couleurs de la gueule : dehors, dedans, dents.
const PEAU := Color(0.2, 0.07, 0.3)
const GORGE := Color(0.62, 0.05, 0.2)
const DENTS := Color(0.95, 0.88, 0.76)

var geante: bool = false
var machoires: Machoires = null


func _init() -> void:
	couleur = Color(0.85, 0.12, 0.38)
	scene_impact = null


func _ready() -> void:
	super()
	materiau_disque.albedo_color = NOIR


func reglages_coop() -> Dictionary:
	return {"geante": geante}


func appliquer_reglages_coop(reglages: Dictionary) -> void:
	geante = bool(reglages.get("geante", false))


# La gueule sort juste à temps pour claquer au moment où la frappe tombe.
func _pendant_l_annonce(ecoule: float) -> void:
	var montee := Machoires.DUREE_MONTEE + Machoires.DUREE_CLAQUE
	if machoires != null or ecoule < delai - montee:
		return
	machoires = Machoires.new()
	machoires.taille = rayon * 0.88
	machoires.couleur = PEAU
	machoires.couleur_dedans = GORGE
	machoires.couleur_dents = DENTS
	machoires.top_level = true
	machoires.position = global_position
	get_parent().add_child(machoires)


func _frapper() -> void:
	super()
	EffetPonctuel.creer(FrappePiece.SCENE_CHUTE, get_parent(), global_position, rayon * 1.1,
		ImpactChute.couleur_du_sol(self))
	if not geante:
		return
	Ressenti.secouer(0.8)
	var maudit := source if is_instance_valid(source) else null
	if maudit is Maudit and _distance_a_plat(maudit.global_position) <= rayon + MARGE_CORPS:
		(maudit as Maudit).mordu()
