# imperatrice.gd
# L'IMPÉRATRICE, la Reine noire et mini-boss de l'Échiquier (étape 513). Elle flotte, huit lances de
# lumière derrière elle.
# - LES LANCES : elles partent dans les huit directions, comme une reine d'échecs. Sans elles, elle
#   est SANS DÉFENSE 3 s : c'est le moment de la frapper. Puis elles se reforment.
# - LE POUCE BAISSÉ : trois colonnes de lumière, l'une après l'autre, sous le héros.
# - SA GRÂCE : elle relève un pion noir tombé (2 s de canalisation, un gros coup l'interrompt).
# - EN COLÈRE (à la moitié de sa vie) : une 2e volée de lances, entre les premières.
class_name Imperatrice
extends Boss

const SANS_DEFENSE: Statut = preload("res://donnees/statuts/sans_defense.tres")
const PETITES_CHOSES: String = "res://modeles/effets/petites_echiquier.glb"
const MATIERE: Material = preload("res://acteurs/projectiles/matiere_lumiere.tres")
const NOMBRE_DE_LANCES: int = 8
## Les lances tournent en rayons autour de ce point : le milieu de son cercle d'or.
const CENTRE_COURONNE := Vector3(0.0, 2.12, 0.68)
const RAYON_COURONNE: float = 1.25
const TAILLE_LANCE: float = 0.62
const TOURS_COURONNE: float = 0.06

@export_group("Distances")
@export var distance_min: float = 4.5
@export var distance_max: float = 9.0
@export_group("Lances")
@export var attaque_lances: Attaque
@export var recharge_lances: float = 7.0
## Le temps (s) sans défense après les lances, et avant la 2e volée (en colère).
@export var duree_sans_defense: float = 3.0
@export var ecart_deux_volees: float = 0.45
@export_group("Pouce baissé")
@export var attaque_pouce: Attaque
@export var recharge_pouce: float = 6.0
@export var nombre_colonnes: int = 3
@export var intervalle_colonnes: float = 0.55
@export var rayon_colonne: float = 1.7
@export var delai_colonne: float = 0.95
@export_group("Grâce")
@export var attaque_grace: Attaque
@export var recharge_grace: float = 13.0
@export_group("")

## Son camp : les noirs (voir Camp).
var camp: int = Camp.NOIR
var temps_avant_lances: float = 3.0
var temps_avant_pouce: float = 1.5
var temps_avant_grace: float = 6.0
var temps_avant_volee: float = 0.0
var colonnes_restantes: int = 0
var temps_avant_colonne: float = 0.0
var relevement := Relevement.new()
var sonne := AnimationSonne.new("Epuisee", 0.5, "Epuisee_boucle", 2.0)
## Les lances derrière elle (une seule forme, dessinée huit fois), et combien sont là.
var couronne: MultiMeshInstance3D = null
var lances: float = float(NOMBRE_DE_LANCES)
var angle_couronne: float = 0.0


func _ready() -> void:
	super()
	_creer_la_couronne()


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_lances = maxf(temps_avant_lances - delta, 0.0)
	temps_avant_pouce = maxf(temps_avant_pouce - delta, 0.0)
	temps_avant_grace = maxf(temps_avant_grace - delta, 0.0)
	super(delta)
	if etat == Etat.MORT:
		return
	_suivre_les_volees(delta)
	_suivre_les_colonnes(delta)


func _process(delta: float) -> void:
	_tourner_la_couronne(delta)


# --- Se déplacer et choisir -----------------------------------------------------------------------

# Elle garde ses distances, et glisse en ligne droite dans l'une des huit directions.
func _poursuivre(delta: float) -> Vector3:
	if cible == null:
		return Vector3.ZERO
	_tourner_vers_cible(delta)
	if Camp.attend(self) or temps_avant_volee > 0.0:
		return Vector3.ZERO
	var distance := global_position.distance_to(cible.global_position)
	var choix := _choisir_attaque(distance)
	if choix != null:
		attaque_en_cours = choix
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	if distance < distance_min:
		return _direction_de_fuite(cible.global_position) * vitesse
	if distance > distance_max or not _voit_la_cible():
		return direction_vers(cible.global_position, delta) * vitesse
	return Vector3.ZERO


func _choisir_attaque(distance: float) -> Attaque:
	if attaque_grace != null and temps_avant_grace <= 0.0:
		var tombe := PionTombe.le_plus_proche(self, camp, Relevement.PORTEE)
		if tombe != null:
			relevement.commencer(self, tombe, LumiereAuSol.COULEUR)
			return attaque_grace
	if distance > distance_max + 4.0:
		return null
	if temps_avant_lances <= 0.0 and lances >= NOMBRE_DE_LANCES:
		return attaque_lances
	if temps_avant_pouce <= 0.0:
		return attaque_pouce
	return null


func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_grace:
		temps_avant_grace = recharge_grace
		relevement.finir()
	elif attaque_en_cours == attaque_pouce:
		temps_avant_pouce = recharge_pouce
		colonnes_restantes = nombre_colonnes
		temps_avant_colonne = 0.0
	else:
		temps_avant_lances = recharge_lances
		_lancer_les_lances(0.0)
		lances = 0.0
		temps_avant_volee = ecart_deux_volees if en_colere else 0.01


# Ses attaques touchent par ce qu'elles posent, jamais au corps à corps.
func _toucher_les_cibles() -> void:
	pass


# --- Les huit lances ------------------------------------------------------------------------------

# « decalage » (degrés) : 0 = les huit directions ; 22,5 = entre les premières.
func _lancer_les_lances(decalage: float) -> void:
	for i in NOMBRE_DE_LANCES:
		var angle := deg_to_rad(decalage + 360.0 * i / NOMBRE_DE_LANCES)
		var lance := attaque_lances.scene_projectile.instantiate() as Projectile
		lance.attaque = attaque_lances
		lance.source = self
		lance.direction = direction_regard().rotated(Vector3.UP, angle)
		lance.position = (get_parent() as Node3D).to_local(
			global_position + Vector3.UP * 1.1 + lance.direction * 0.9)
		get_parent().add_child(lance)
		lance.reset_physics_interpolation()


# La 2e volée si elle est en colère, puis elle est sans défense ; les lances se reforment ensuite.
func _suivre_les_volees(delta: float) -> void:
	if temps_avant_volee > 0.0:
		temps_avant_volee -= delta
		if temps_avant_volee <= 0.0:
			temps_avant_volee = 0.0
			if en_colere:
				_lancer_les_lances(180.0 / NOMBRE_DE_LANCES)
			statuts.appliquer(SANS_DEFENSE, null, null, 1,
				duree_sans_defense - SANS_DEFENSE.duree)
	elif lances < NOMBRE_DE_LANCES and not statuts.a_le_statut(SANS_DEFENSE.tag):
		lances = minf(lances + delta * NOMBRE_DE_LANCES, NOMBRE_DE_LANCES)


func _creer_la_couronne() -> void:
	couronne = MultiMeshInstance3D.new()
	couronne.multimesh = MultiMesh.new()
	couronne.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	couronne.multimesh.mesh = FormeAtelier.lire(PETITES_CHOSES, "lance_de_lumiere")
	couronne.multimesh.instance_count = NOMBRE_DE_LANCES
	couronne.material_override = MATIERE
	couronne.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	couronne.position = CENTRE_COURONNE
	# (Leur boîte est donnée une fois pour toutes : elle ne change pas en tournant.)
	couronne.custom_aabb = AABB(Vector3(-2.2, -2.2, -0.5), Vector3(4.4, 4.4, 1.0))
	add_child(couronne)
	_tourner_la_couronne(0.0)


# Huit rayons autour de son dos, la pointe vers l'extérieur.
func _tourner_la_couronne(delta: float) -> void:
	var nombre := int(lances) if etat != Etat.MORT and temps_apparition <= 0.0 else 0
	couronne.multimesh.visible_instance_count = nombre
	if nombre == 0:
		return
	angle_couronne = fposmod(angle_couronne + TAU * TOURS_COURONNE * delta, TAU)
	for i in nombre:
		var tour := Basis(Vector3.BACK, angle_couronne + TAU * i / NOMBRE_DE_LANCES)
		var dehors := tour * Vector3.UP
		# La lance s'étend vers +Z : on la couche vers l'extérieur.
		var sens := (tour * Basis(Vector3.RIGHT, -PI / 2.0)).scaled(Vector3.ONE * TAILLE_LANCE)
		couronne.multimesh.set_instance_transform(i, Transform3D(sens, dehors * RAYON_COURONNE))


# --- Le pouce baissé ------------------------------------------------------------------------------

func _suivre_les_colonnes(delta: float) -> void:
	if colonnes_restantes <= 0:
		return
	temps_avant_colonne -= delta
	if temps_avant_colonne > 0.0 or not is_instance_valid(cible):
		return
	temps_avant_colonne = intervalle_colonnes
	colonnes_restantes -= 1
	var colonne := LumiereAuSol.new()
	colonne.attaque = attaque_pouce
	colonne.source = self
	colonne.rayon = rayon_colonne
	colonne.delai = delai_colonne
	colonne.position = (get_parent() as Node3D).to_local(
		Vector3(cible.global_position.x, global_position.y, cible.global_position.z))
	get_parent().add_child(colonne)


# --- États et animations --------------------------------------------------------------------------

# Un boss n'est pas interrompu ; mais pendant sa grâce, un gros coup l'arrête.
func _est_interrompu_par(coup: Coup) -> bool:
	return coup.interrompt and etat == Etat.PREPARATION and attaque_en_cours == attaque_grace



# Interrompue pendant sa grâce : ses cercles s'effacent.
func _changer_etat(nouvel_etat: Etat) -> void:
	if etat == Etat.PREPARATION and nouvel_etat != Etat.ACTIVE \
			and attaque_en_cours == attaque_grace:
		temps_avant_grace = recharge_grace * 0.5
		relevement.arreter()
	super(nouvel_etat)


func _animer_modele(teinte: Color) -> void:
	super(teinte)
	sonne.suivre(statuts, modele_anime, get_physics_process_delta_time())
