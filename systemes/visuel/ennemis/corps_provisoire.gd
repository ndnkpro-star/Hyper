# corps_provisoire.gd
# Le corps PROVISOIRE d'un ennemi des mondes à part (étape 462), en attendant son modèle de
# l'atelier 3D : une forme faite en code (CorpsHorlogerie, CorpsCirque), animée comme une
# marionnette. C'est un nœud à poser dans la scène de l'ennemi, avec le nom de son corps.
# - Il marche en se dandinant, lève son bras armé quand il prépare son coup, l'abat quand il
#   frappe, se penche en arrière quand il est étourdi, et s'affaisse quand « affaissement » vaut 1
#   (un automate dont le ressort est vide).
# - Dès que l'ennemi a un vrai modèle 3D animé (Ennemi.modele), ce nœud ne sert plus à rien : il
#   s'endort, et la forme provisoire reste cachée avec « Corps ».
# Il ne change rien au jeu, sauf la forme de « Corps » : ses pieds sont à l'origine de l'ennemi.
class_name CorpsProvisoire
extends Node

# Angles (radians) du bras armé : au repos, levé, abattu. Un angle positif lève le bras devant.
const BRAS_LEVE: float = 2.3
const BRAS_ABATTU: float = 0.75
# Le corps se tord pour donner de l'élan au coup.
const ELAN: float = 0.45
const PENCHE_ETOURDI: float = 0.3
const PENCHE_AFFAISSE: float = -0.34
# Le dandinement de la marche : pas par mètre, angle et hauteur.
const PAS_PAR_METRE: float = 2.6
const ANGLE_MARCHE: float = 0.075
const HAUTEUR_MARCHE: float = 0.07

# Les formes déjà fabriquées, partagées par tous les ennemis du même nom.
static var _formes: Dictionary = {}

## Le nom de son corps (voir CorpsHorlogerie.creer et CorpsCirque.creer).
@export var nom: StringName = &""

## 1 = il s'affaisse, tête basse (ressort vide) ; 0 = il se tient droit.
var affaissement: float = 0.0
## Vrai : son bras travaille (le Remonteur qui tourne sa clé).
var travaille: bool = false
## Hauteur (m) de ses pieds au-dessus du sol (l'Échassier, tout en haut de ses échasses).
var hauteur: float = 0.0
var ennemi: Ennemi = null
var corps: MeshInstance3D = null
var bras: MeshInstance3D = null
var phase: float = 0.0


func _ready() -> void:
	ennemi = get_parent() as Ennemi
	if ennemi == null:
		return
	# (Le nœud est lu ici sans attendre Ennemi._ready : un enfant est prêt avant son parent.)
	corps = ennemi.get_node("Corps") as MeshInstance3D
	corps.mesh = _forme(nom, false)
	corps.position = Vector3.ZERO
	# Les yeux de la capsule de base ne servent plus.
	var yeux := corps.get_node_or_null("Yeux") as Node3D
	if yeux != null:
		yeux.visible = false
	# La couleur vient de chaque morceau de la forme ; « Ennemi.couleur » (blanche) la multiplie.
	ennemi.materiau.vertex_color_use_as_albedo = true
	ennemi.materiau.vertex_color_is_srgb = true
	var forme_bras := _forme(nom, true)
	if forme_bras != null:
		bras = ajouter(forme_bras, _place_du_bras())
	phase = randf() * TAU


## Ajoute un morceau mobile au corps (il a la même matière que lui : il s'allume, il clignote).
func ajouter(forme: Mesh, place: Vector3) -> MeshInstance3D:
	var morceau := MeshInstance3D.new()
	morceau.mesh = forme
	morceau.position = place
	morceau.material_override = ennemi.materiau
	corps.add_child(morceau)
	return morceau


func _process(delta: float) -> void:
	if ennemi == null or ennemi.modele_anime != null or ennemi.etat == Ennemi.Etat.MORT:
		set_process(false)
		return
	var allure := Vector2(ennemi.velocity.x, ennemi.velocity.z).length()
	phase += allure * PAS_PAR_METRE * delta
	var marche := clampf(allure / 2.0, 0.0, 1.0) * (1.0 - affaissement)
	var penche := PENCHE_AFFAISSE * affaissement
	if ennemi.etat == Ennemi.Etat.ETOURDI:
		penche = PENCHE_ETOURDI
	# Le poids du lissage : le corps rejoint sa pose sans à-coup, quel que soit le nombre d'images.
	var poids := 1.0 - exp(-12.0 * delta)
	corps.position.y = (hauteur * ennemi.echelle_corps.y
		+ absf(sin(phase)) * HAUTEUR_MARCHE * marche)
	corps.rotation.z = sin(phase) * ANGLE_MARCHE * marche
	corps.rotation.x = lerpf(corps.rotation.x, penche, poids)
	corps.rotation.y = lerpf(corps.rotation.y, _torsion(), poids)
	if bras == null:
		return
	if travaille:
		bras.rotation.z += 7.0 * delta
		return
	bras.rotation.z = 0.0
	# Il abat son bras bien plus vite qu'il ne le lève.
	var rapide := 1.0 - exp(-28.0 * delta)
	var voulu := _angle_du_bras()
	bras.rotation.x = lerpf(bras.rotation.x, voulu, rapide if voulu < BRAS_LEVE else poids)


func _angle_du_bras() -> float:
	match ennemi.etat:
		Ennemi.Etat.PREPARATION:
			return BRAS_LEVE
		Ennemi.Etat.ACTIVE, Ennemi.Etat.RECUPERATION:
			return BRAS_ABATTU
	return 0.12 * sin(phase)


func _torsion() -> float:
	# (Sans bras armé — un tireur —, il garde son arme droit devant lui.)
	if bras == null:
		return 0.0
	match ennemi.etat:
		Ennemi.Etat.PREPARATION:
			return -ELAN
		Ennemi.Etat.ACTIVE:
			return ELAN
	return 0.0


# L'épaule de son bras armé.
func _place_du_bras() -> Vector3:
	var place := CorpsHorlogerie.place_du_bras(nom)
	return place if place != Vector3.ZERO else CorpsCirque.place_du_bras(nom)


# La forme de ce corps (ou de son bras), fabriquée une seule fois. null : il n'a pas de bras armé.
static func _forme(son_nom: StringName, le_bras: bool) -> ArrayMesh:
	var cle := "%s/%s" % [son_nom, "bras" if le_bras else "corps"]
	if not _formes.has(cle):
		var f := CorpsHorlogerie.creer_bras(son_nom) if le_bras else CorpsHorlogerie.creer(son_nom)
		if f == null:
			f = CorpsCirque.creer_bras(son_nom) if le_bras else CorpsCirque.creer(son_nom)
		_formes[cle] = f.fermer(FormesDecor.materiau_toon(true)) if f != null else null
	return _formes[cle] as ArrayMesh
