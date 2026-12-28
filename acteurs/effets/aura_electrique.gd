# aura_electrique.gd
# L'aura de la Surcharge (étape 191) : tant que le statut dure, de petits éclairs crépitent
# autour du joueur, des étincelles en jaillissent (les particules de la scène, nœud
# « Etincelles ») et une lueur pulse à ses pieds.
# Posée sur le joueur par le composant Statuts (voir Statut.scene_pendant) ; elle disparaît
# avec le statut.
# Étape 435 (effets de l'atelier 3D, idées 2a et 2b) : un éclair tombe sur le héros quand l'aura
# apparaît (« scene_eclair »), une gerbe d'étincelles jaillit à chaque pas (« scene_pas ») et il
# laisse des silhouettes violettes en courant (SilhouetteRemanente). L'éclair et les étincelles ne
# sont posés que pour NOTRE héros (Joueur) : la coop les recopie chez les autres ; les silhouettes
# sont faites par chaque appareil (aussi sur la copie d'un coéquipier, Coequipier).
# Étape 597 : la Surcharge porte des BRACELETS DE FOUDRE de l'atelier 3D (« modele_aura ») à la
# place des éclairs et de la lueur faits en code, et ses silhouettes sont des néons (« neon »).
# L'aura du Plasma garde les siens.
class_name AuraElectrique
extends Node3D

# Épaisseur (m) du halo coloré et du cœur presque blanc d'un éclair.
const EPAISSEUR_HALO: float = 0.11
const EPAISSEUR_COEUR: float = 0.035
# Hauteur (m) de la lueur au-dessus des pieds.
const HAUTEUR_LUEUR: float = 0.07

## Couleur des éclairs et de la lueur.
@export var couleur: Color = Color(0.8, 0.7, 1.0)
## Nombre d'éclairs autour du corps.
@export var nombre_eclairs: int = 3
## Nombre de morceaux du zigzag d'un éclair.
@export var morceaux: int = 4
## Temps (s) entre deux changements des éclairs (au hasard entre les deux).
@export var intervalle_min: float = 0.05
@export var intervalle_max: float = 0.12
## Chance qu'un éclair soit visible à chaque changement (le crépitement).
@export_range(0.0, 1.0) var chance_visible: float = 0.6
## Les éclairs naissent autour du corps : distance (m) à son axe, et hauteurs (m).
@export var rayon_corps: float = 0.45
@export var hauteur_min: float = 0.25
@export var hauteur_max: float = 1.7
## Écart de côté (m) des coudes du zigzag, au plus.
@export var ecart_zigzag: float = 0.12
## Rayon (m) de la lueur au sol.
@export var rayon_lueur: float = 1.0

@export_group("Effets de l'atelier")
## Les anneaux de foudre autour du corps, à la place des éclairs et de la lueur (vide = en code).
@export_file("*.glb") var modele_aura: String = ""
## Ses silhouettes : un corps violet sombre au liseré qui brille (faux : une couleur unie).
@export var neon: bool = false
## L'éclair qui tombe sur le héros quand l'aura apparaît (vide = aucun).
@export var scene_eclair: PackedScene = null
## La petite gerbe d'étincelles laissée à chaque pas (vide = aucune).
@export var scene_pas: PackedScene = null
## Distance (m) parcourue entre deux pas.
@export var distance_pas: float = 0.9
## Couleur des silhouettes laissées en courant (« a » = opacité au départ ; 0 = aucune).
@export var couleur_silhouettes: Color = Color(0.8, 0.7, 1.0, 0.0)
## Temps (s) entre deux silhouettes, tant que le héros court.
@export var intervalle_silhouettes: float = 0.1

# Chaque éclair : un nœud avec ses morceaux (halo et cœur pour chaque morceau du zigzag).
var _eclairs: Array[Node3D] = []
var _avant_changement: float = 0.0
var _temps: float = 0.0
var _lueur: MeshInstance3D = null
var _bracelets: ModeleEffet = null
# Le porteur (le héros, ou la copie d'un coéquipier), là où il était à l'image d'avant, ce qu'il
# a parcouru depuis le dernier pas, le pied du prochain pas et l'attente avant une silhouette.
var _porteur: Node3D = null
var _dernier_point: Vector3 = Vector3.ZERO
var _parcouru: float = 0.0
var _pied_gauche: bool = true
var _avant_silhouette: float = 0.0


func _ready() -> void:
	_porteur = get_parent() as Node3D
	_bracelets = ModeleEffet.creer_a_cote(_porteur, modele_aura)
	if _bracelets != null:
		_bracelets.enchainer("Naissance", "Tourne")
	else:
		_creer_les_eclairs()
	if _porteur != null:
		_dernier_point = _porteur.global_position
		if _porteur is Joueur:
			_poser_effet.call_deferred(scene_eclair, _porteur.global_position)


# Le statut est fini : les bracelets s'éteignent.
func _exit_tree() -> void:
	if is_instance_valid(_bracelets):
		_bracelets.finir()
	_bracelets = null


# Les éclairs et la lueur faits en code (l'aura du Plasma).
func _creer_les_eclairs() -> void:
	var boite := BoxMesh.new()
	boite.size = Vector3.ONE
	# Le halo (couleur de l'aura, qui s'ajoute à la lumière) et le cœur presque blanc.
	var halo := MateriauxEffets.materiau_lumineux(null, Color(couleur, 0.55), true, false)
	var coeur := MateriauxEffets.materiau_lumineux(
		null, couleur.lerp(Color.WHITE, 0.75), false, false
	)
	for i in nombre_eclairs:
		var eclair := Node3D.new()
		add_child(eclair)
		for j in morceaux:
			_ajouter_morceau(eclair, boite, halo)
			_ajouter_morceau(eclair, boite, coeur)
		_eclairs.append(eclair)
	# La lueur au sol, sous les pieds.
	_lueur = MeshInstance3D.new()
	var plaque := PlaneMesh.new()
	plaque.size = Vector2.ONE * 2.0 * rayon_lueur
	_lueur.mesh = plaque
	_lueur.material_override = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(couleur, 0.35), true, false
	)
	_lueur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lueur.position.y = HAUTEUR_LUEUR
	add_child(_lueur)
	_changer_les_eclairs()


func _process(delta: float) -> void:
	_temps += delta
	_suivre_les_pas(delta)
	if is_instance_valid(_bracelets):
		# À ses pieds, sans tourner avec lui.
		_bracelets.global_position = _porteur.get_global_transform_interpolated().origin
		_bracelets.visible = _porteur.is_visible_in_tree()
	if _lueur == null:
		return
	_avant_changement -= delta
	if _avant_changement <= 0.0:
		_changer_les_eclairs()
	# La lueur bat comme un cœur électrique (vite, irrégulier).
	var battement := 0.5 + 0.3 * sin(_temps * 11.0) + 0.2 * sin(_temps * 27.0 + 1.3)
	var materiau := _lueur.material_override as StandardMaterial3D
	materiau.albedo_color.a = 0.2 + 0.25 * battement


# De nouveaux zigzags, à de nouveaux endroits autour du corps ; certains éclairs s'éteignent.
func _changer_les_eclairs() -> void:
	_avant_changement = randf_range(intervalle_min, intervalle_max)
	for eclair in _eclairs:
		eclair.visible = randf() < chance_visible
		if eclair.visible:
			_dessiner_zigzag(eclair)


# Un éclair entre deux points au hasard autour du corps, qui le contourne un peu.
func _dessiner_zigzag(eclair: Node3D) -> void:
	var angle := randf() * TAU
	var hauteur := randf_range(hauteur_min, hauteur_max)
	var depart := _autour_du_corps(angle, hauteur)
	var arrivee := _autour_du_corps(
		angle + randf_range(-1.0, 1.0),
		clampf(hauteur + randf_range(-0.5, 0.5), hauteur_min, hauteur_max)
	)
	var points: Array[Vector3] = [depart]
	for i in range(1, morceaux):
		var sur_la_ligne := depart.lerp(arrivee, float(i) / morceaux)
		points.append(sur_la_ligne + Vector3(
			randf_range(-ecart_zigzag, ecart_zigzag),
			randf_range(-ecart_zigzag, ecart_zigzag),
			randf_range(-ecart_zigzag, ecart_zigzag)
		))
	points.append(arrivee)
	# Les morceaux de l'éclair vont par deux : le halo, puis le cœur.
	for i in morceaux:
		var halo := eclair.get_child(i * 2) as Node3D
		var coeur := eclair.get_child(i * 2 + 1) as Node3D
		_placer_morceau(halo, points[i], points[i + 1], EPAISSEUR_HALO)
		_placer_morceau(coeur, points[i], points[i + 1], EPAISSEUR_COEUR)


# Un point à la surface du corps (un cylindre autour du joueur), un peu au hasard.
func _autour_du_corps(angle: float, hauteur: float) -> Vector3:
	var distance := rayon_corps * randf_range(0.8, 1.2)
	return Vector3(cos(angle) * distance, hauteur, sin(angle) * distance)


func _ajouter_morceau(eclair: Node3D, boite: BoxMesh, materiau: StandardMaterial3D) -> void:
	var morceau := MeshInstance3D.new()
	morceau.mesh = boite
	morceau.material_override = materiau
	morceau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclair.add_child(morceau)


# Un morceau (une boîte de 1 m) étiré entre deux points, tourné de l'un vers l'autre.
func _placer_morceau(morceau: Node3D, depart: Vector3, arrivee: Vector3, epaisseur: float) -> void:
	var longueur := depart.distance_to(arrivee)
	if longueur < 0.01:
		morceau.visible = false
		return
	morceau.visible = true
	# Pour un morceau presque vertical, « le haut » de référence ne peut pas être UP.
	var haut := Vector3.UP
	if absf((arrivee - depart).normalized().dot(Vector3.UP)) > 0.95:
		haut = Vector3.RIGHT
	var base := Basis.looking_at(arrivee - depart, haut)
	morceau.transform = Transform3D(
		base * Basis.from_scale(Vector3(epaisseur, epaisseur, longueur)), (depart + arrivee) / 2.0
	)


# Les pas du porteur : une gerbe d'étincelles tous les « distance_pas » m (notre héros seulement),
# et une silhouette toutes les « intervalle_silhouettes » s tant qu'il court.
func _suivre_les_pas(delta: float) -> void:
	if _porteur == null or not is_instance_valid(_porteur):
		return
	var ici := _porteur.global_position
	var pas := Vector2(ici.x - _dernier_point.x, ici.z - _dernier_point.z).length()
	_dernier_point = ici
	_avant_silhouette -= delta
	# Un grand saut (téléportation, changement de salle) n'est pas un pas.
	if pas > 2.0 or delta <= 0.0 or pas / delta < 1.5:
		return
	_parcouru += pas
	if _parcouru >= distance_pas:
		_parcouru = 0.0
		_pied_gauche = not _pied_gauche
		if _porteur is Joueur:
			var cote := _porteur.global_basis.x.normalized() * (0.12 if _pied_gauche else -0.12)
			_poser_effet(scene_pas, ici + cote)
	if couleur_silhouettes.a > 0.0 and _avant_silhouette <= 0.0:
		_avant_silhouette = intervalle_silhouettes
		if neon:
			SilhouetteNeon.laisser_neon(_modele_du_porteur())
		else:
			SilhouetteRemanente.laisser(_modele_du_porteur(), couleur_silhouettes)


func _poser_effet(scene: PackedScene, lieu: Vector3) -> void:
	if scene != null and is_instance_valid(_porteur):
		EffetAtelier.poser(scene, _porteur.get_parent(), lieu)


func _modele_du_porteur() -> ModeleAnime:
	if _porteur is Joueur:
		return (_porteur as Joueur).modele_anime
	if _porteur is Coequipier:
		return (_porteur as Coequipier).anime
	return null
