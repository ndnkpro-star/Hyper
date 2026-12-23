# imitateur.gd
# L'IMITATEUR du Cirque des cauchemars (étape 466) : un mime au grand miroir.
# - Chaque sort que le héros lance se reflète dans son miroir, qui en prend la couleur. Un instant
#   plus tard, il s'arrête (un cercle s'allume sous lui) et lance le même genre de sort :
#     Feu    : trois boules de feu.          Eau    : trois jets d'eau.
#     Vent   : une bourrasque qui projette.  Foudre : des éclairs annoncés au sol.
#     Neutre : il se soigne et accélère.
# - Un coup l'interrompt : il oublie le sort.
# - Sans sort à copier, ce n'est qu'un mime qui donne des gifles.
# L'astuce : lui montrer un petit sort avant le grand, ou le frapper pendant qu'il imite.
class_name Imitateur
extends Ennemi

const STATUT_CELERITE: Statut = preload("res://donnees/statuts/celerite.tres")
const SCENE_SOUFFLE: PackedScene = preload("res://acteurs/effets/sorts/souffle_vent.tscn")
const COULEUR_VIDE := Color(0.66, 0.8, 0.95)
const COULEUR_SOIN := Color(0.5, 1.0, 0.55)
# Son miroir vibre pendant la canalisation (« Copie »), puis il le pousse en avant (« Renvoi ») : le
# sort part ce temps (s) après le début de ce geste.
const ANIM_COPIE: String = "Copie"
const ANIM_RENVOI: String = "Renvoi"
const MOMENT_DU_RENVOI: float = 0.24
const PORTEE_IMITATION: float = 13.0
# Les éclairs : un sur le héros, et un de chaque côté, à cette distance (m).
const ECART_ECLAIRS: float = 2.4

## Temps (s) entre le sort du héros et l'imitation.
@export var delai_imitation: float = 1.1
@export var attaque_feu: Attaque
@export var attaque_eau: Attaque
@export var attaque_vent: Attaque
@export var attaque_foudre: Attaque
## Neutre : l'attaque ne sert que de canalisation ; il se rend cette part de sa vie.
@export var attaque_neutre: Attaque
@export var part_de_soin: float = 0.2
@export var nombre_tirs: int = 3
@export var ecart_tirs: float = 16.0
@export var rayon_eclair: float = 1.5
@export var delai_eclair: float = 0.8

## Le sort qu'il a vu et va recopier (null = aucun).
var sort_vu: Sort = null
var temps_avant_imitation: float = 0.0
var ecoute: bool = false
var cercle: CercleCanalisation = null
var glace: StandardMaterial3D = null
var renvoi_joue: bool = false


func _ready() -> void:
	super()
	if modele_anime == null:
		return
	# Le verre du miroir est un objet à part de son modèle : il prend la couleur du sort.
	var verre := modele_anime.find_child("verre", true, false) as MeshInstance3D
	if verre == null:
		return
	glace = StandardMaterial3D.new()
	glace.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glace.albedo_color = COULEUR_VIDE
	verre.material_override = glace


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	if not ecoute:
		_ecouter_les_heros()
	temps_avant_imitation = maxf(temps_avant_imitation - delta, 0.0)
	super(delta)
	# Un coup, un étourdissement... : l'imitation est perdue.
	if cercle != null and etat != Etat.PREPARATION and etat != Etat.ACTIVE:
		_eteindre_le_cercle()
		if etat == Etat.ETOURDI:
			ChiffreDegats.afficher_texte(self, "Interrompu !", COULEUR_VIDE)
			_oublier()


# Il regarde les sorts de chaque héros de la salle.
func _ecouter_les_heros() -> void:
	ecoute = true
	for noeud in get_tree().get_nodes_in_group(GROUPE_CIBLES):
		var heros := noeud as Joueur
		if heros != null and not heros.lanceur_sort.sort_lance.is_connected(_quand_sort_lance):
			heros.lanceur_sort.sort_lance.connect(_quand_sort_lance)


func _quand_sort_lance(sort: Sort) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0 or sort == null:
		return
	# (Il est déjà en train d'imiter : il finit d'abord.)
	if cercle != null:
		return
	sort_vu = sort
	temps_avant_imitation = delai_imitation
	if glace != null:
		glace.albedo_color = _couleur_du_sort()
	ChiffreDegats.afficher_texte(self, "%s ?" % sort.nom_avec_icone(), _couleur_du_sort())


func _oublier() -> void:
	sort_vu = null
	if glace != null:
		glace.albedo_color = COULEUR_VIDE


func _couleur_du_sort() -> Color:
	return sort_vu.couleur if sort_vu != null else COULEUR_VIDE


func _choisir_attaque(distance: float) -> Attaque:
	if sort_vu != null:
		if temps_avant_imitation <= 0.0 and distance <= PORTEE_IMITATION and _voit_la_cible():
			return _imitation_de(sort_vu)
	return super(distance)


# L'imitation d'un sort dépend de son élément.
func _imitation_de(sort: Sort) -> Attaque:
	var element := sort.element_du_sort()
	match element.nom if element != null else "":
		"Feu":
			return attaque_feu
		"Eau":
			return attaque_eau
		"Vent":
			return attaque_vent
		"Foudre":
			return attaque_foudre
	return attaque_neutre


func _poursuivre(delta: float) -> Vector3:
	var vitesse_voulue := super(delta)
	if etat == Etat.PREPARATION and attaque_en_cours != attaque and cercle == null:
		cercle = CercleCanalisation.poser(
			self, _couleur_du_sort(), CercleCanalisation.DIAMETRE_CIBLE)
	return vitesse_voulue


func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque or attaque_en_cours == null:
		return
	if attaque_en_cours == attaque_feu or attaque_en_cours == attaque_eau:
		_tirer_en_eventail()
	elif attaque_en_cours == attaque_vent:
		SouffleVent.afficher(
			SCENE_SOUFFLE, get_parent(), global_position, direction_regard(), attaque_vent)
	elif attaque_en_cours == attaque_foudre:
		_faire_tomber_la_foudre()
	else:
		var rendu := points_de_vie.maximum * part_de_soin
		points_de_vie.soigner(rendu)
		ChiffreDegats.afficher_texte(self, "+%d" % roundi(rendu), COULEUR_SOIN)
		statuts.appliquer(STATUT_CELERITE, null)
	_oublier()


# Seules la gifle et la bourrasque touchent directement.
func _toucher_les_cibles() -> void:
	if attaque_en_cours == attaque or attaque_en_cours == attaque_vent:
		super()


func _tirer_en_eventail() -> void:
	for i in nombre_tirs:
		var angle := deg_to_rad(ecart_tirs) * (i - (nombre_tirs - 1) * 0.5)
		var tir := attaque_en_cours.scene_projectile.instantiate() as Projectile
		tir.attaque = attaque_en_cours
		tir.source = self
		tir.direction = direction_regard().rotated(Vector3.UP, angle)
		get_parent().add_child(tir)
		tir.global_position = global_position + Vector3.UP * 1.1 + tir.direction * 0.7


func _faire_tomber_la_foudre() -> void:
	if cible == null:
		return
	var cote := direction_regard().cross(Vector3.UP).normalized()
	for i in 3:
		var eclair := EclairImite.new()
		eclair.attaque = attaque_foudre
		eclair.source = self
		eclair.rayon = rayon_eclair
		eclair.delai = delai_eclair
		eclair.attente = 0.22 * i
		var place := cible.global_position + cote * ECART_ECLAIRS * float([0, 1, -1][i])
		place.y = global_position.y
		get_parent().add_child(eclair)
		eclair.global_position = place


# Une imitation a ses propres gestes, au lieu de la gifle : le miroir vibre, puis est poussé en
# avant pile quand le sort part.
func _animer_modele(teinte: Color) -> void:
	var commence := etat == Etat.PREPARATION and etat_anime != Etat.PREPARATION
	super(teinte)
	if etat != Etat.PREPARATION or attaque_en_cours == attaque:
		return
	var reste := attaque_en_cours.duree_preparation - temps_dans_etat
	if commence:
		renvoi_joue = false
		modele_anime.jouer_en_boucle(ANIM_COPIE, 1.0, attaque_en_cours.duree_preparation)
	if not renvoi_joue and reste <= MOMENT_DU_RENVOI:
		renvoi_joue = true
		modele_anime.jouer_action(ANIM_RENVOI)


func _eteindre_le_cercle() -> void:
	CercleCanalisation.enlever(cercle)
	cercle = null


func _mourir() -> void:
	_eteindre_le_cercle()
	super()
