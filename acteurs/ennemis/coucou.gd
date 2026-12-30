# coucou.gd
# Le COUCOU de l'Horlogerie (étape 463) : une horloge posée contre un mur, qui ne bouge pas.
# - Son aiguille fait un tour en « periode » secondes. Fermée, l'horloge est derrière un BOUCLIER
#   MAGIQUE (étape 627, demande du 30/12/2026 : le même que celui du Planétaire) : les coups sont
#   bloqués ; une attaque CHARGÉE ou SPÉCIALE le brise, et l'oiseau tombe dehors, Groggy.
# - À midi, le bouclier s'éteint et la petite porte s'ouvre : l'oiseau jaillit au bout de son
#   ressort et tire des salves de rouages sur le héros. C'est le moment de le frapper.
# - Tous les Coucous de la salle sont à la même heure : ils sortent ensemble.
# - Étourdi pendant qu'il est dehors, il ne peut plus rentrer tant que l'étourdissement dure.
class_name Coucou
extends Ennemi

const GROUPE: StringName = &"coucous"
const COULEUR_COUCOU := Color(0.55, 0.85, 1.0)
# Son bouclier dure tant qu'il est caché (s en plus de la durée du statut).
const SANS_FIN: float = 9999.0
# D'où partent les rouages : le bec de l'oiseau sorti, à cette distance (m) devant l'horloge (plus
# près si le héros est collé à elle), à hauteur du héros.
const DISTANCE_BEC: float = 1.5
const HAUTEUR_BEC: float = 1.0
const MARGE_BEC: float = 0.4
# L'horloge se pose contre le mur le plus proche, à cette distance (m) de sa surface.
const ECART_MUR: float = 0.42
const PORTEE_MUR: float = 16.0
# Deux horloges gardent cette distance entre elles (m).
const ECART_COUCOUS: float = 2.4
# L'annonce : l'horloge tremble pendant ce temps (s) avant midi.
const DUREE_ANNONCE: float = 0.8
# Dehors, l'oiseau crie en boucle (animation « Dehors ») après sa sortie (« Sortie », 0,3 s) : son
# bec s'ouvre à 0,15 et 0,80 s de la boucle, pile pour les salves de 0,45, 1,10 et 1,75 s.
const DUREE_SORTIE: float = 0.3
const ECART_CRI_MAX: float = 0.12
const RETARD_MAX: float = 0.2

## Temps (s) entre deux sorties, et temps passé dehors.
@export var periode: float = 6.5
@export var duree_dehors: float = 2.6
## Moments des salves (s) après la sortie, et nombre de rouages par salve.
@export var moments_des_salves: PackedFloat32Array = PackedFloat32Array([0.45, 1.1, 1.75])
@export var rouages_par_salve: int = 3
@export var ecart_des_rouages: float = 18.0

## L'heure de l'horloge (s) : 0 = l'oiseau vient de sortir.
var heure: float = 0.0
var dehors: bool = false
var salves_tirees: int = 0
var pose_contre_le_mur: bool = false
var annonce: bool = false
## L'aiguille de son cadran : un objet à part de son modèle, que l'heure fait tourner.
var aiguille: Node3D = null


func _ready() -> void:
	super()
	# À l'heure des autres ; la première horloge commence juste après une sortie.
	heure = duree_dehors
	var autre := get_tree().get_first_node_in_group(GROUPE) as Coucou
	if autre != null:
		heure = autre.heure
	add_to_group(GROUPE)
	if modele_anime != null:
		aiguille = modele_anime.find_child("aiguille", true, false) as Node3D


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		heure = fmod(heure + delta, periode)
		_animer()
		return
	if not pose_contre_le_mur:
		pose_contre_le_mur = true
		_se_poser_contre_un_mur()
	super(delta)
	if etat == Etat.MORT:
		return
	heure += delta
	if heure >= periode:
		heure = 0.0
		salves_tirees = 0
	var voulu := heure < duree_dehors
	# Étourdi dehors, il ne peut pas rentrer.
	if dehors and statuts.est_immobilise():
		voulu = true
	if voulu != dehors and temps_apparition <= 0.0:
		_ouvrir_ou_fermer(voulu)
		if dehors:
			ChiffreDegats.afficher_texte(self, "Coucou !", COULEUR_COUCOU)
	_suivre_le_bouclier()
	_animer()


# Caché : derrière son bouclier. Dehors : plus de bouclier.
func _suivre_le_bouclier() -> void:
	if temps_apparition > 0.0:
		return
	if dehors:
		BouclierMagique.enlever(self)
	elif not BouclierMagique.protege(self):
		BouclierMagique.donner(self, SANS_FIN)


# L'oiseau jaillit, ou rentre.
func _ouvrir_ou_fermer(ouvert: bool) -> void:
	dehors = ouvert
	annonce = false
	if modele_anime == null:
		return
	modele_anime.changer_de_posture("Dehors" if ouvert else "")
	modele_anime.jouer_action("Sortie" if ouvert else "Rentree")


# Il ne bouge pas et ne se tourne pas ; quand il est dehors, il tire ses salves à l'heure dite.
func _poursuivre(_delta: float) -> Vector3:
	if not dehors or cible == null or heure >= duree_dehors:
		return Vector3.ZERO
	if salves_tirees < moments_des_salves.size() and heure >= moments_des_salves[salves_tirees]:
		# (Une salve en retard, ex. il était étourdi à ce moment-là, est perdue.)
		if heure - moments_des_salves[salves_tirees] < RETARD_MAX:
			_tirer_une_salve()
		salves_tirees += 1
	return Vector3.ZERO


func _choisir_attaque(_distance: float) -> Attaque:
	return null


func _tirer_une_salve() -> void:
	if attaque == null or attaque.scene_projectile == null:
		return
	var a_plat := cible.global_position - global_position
	a_plat.y = 0.0
	var devant := clampf(a_plat.length() - MARGE_BEC, 0.5, DISTANCE_BEC)
	# Les tirs volent à plat, à hauteur du héros.
	var depart := global_position + direction_regard() * devant + Vector3.UP * HAUTEUR_BEC
	var vers := cible.global_position - depart
	vers.y = 0.0
	if vers.length() < 0.1:
		vers = direction_regard()
	for i in rouages_par_salve:
		var angle := deg_to_rad(ecart_des_rouages) * (i - (rouages_par_salve - 1) * 0.5)
		var rouage := attaque.scene_projectile.instantiate() as Projectile
		rouage.attaque = attaque
		rouage.source = self
		rouage.direction = vers.normalized().rotated(Vector3.UP, angle)
		rouage.position = (get_parent() as Node3D).to_local(depart)
		get_parent().add_child(rouage)


# Caché, c'est son bouclier qui prend les coups (BouclierMagique.bloque, appelé par Ennemi). Brisé
# par un coup fort, il ne protège plus l'oiseau, qui tombe dehors : il ne tirera pas cette fois-ci,
# et ne rentre qu'une fois remis du Groggy.
func recevoir_coup(coup: Coup) -> void:
	var protege := BouclierMagique.protege(self)
	super(coup)
	if etat == Etat.MORT or miroir or not protege or BouclierMagique.protege(self):
		return
	heure = 0.0
	salves_tirees = moments_des_salves.size()
	if not dehors:
		_ouvrir_ou_fermer(true)


func appliquer_element(element: Element, source: Node3D, nombre_cumuls: int = 1) -> void:
	if dehors:
		super(element, source, nombre_cumuls)


# Coop : dedans ou dehors.
func etat_special() -> int:
	return 1 if dehors else 0


func recevoir_etat_special(code: int) -> void:
	if code == 1 and not dehors:
		heure = 0.0
	if dehors != (code == 1):
		_ouvrir_ou_fermer(code == 1)


# L'aiguille avance ; juste avant midi, l'horloge tremble ; dehors, l'oiseau crie à l'heure.
func _animer() -> void:
	if modele_anime == null:
		return
	if aiguille != null:
		aiguille.rotation.z = -TAU * heure / periode
	if dehors:
		_caler_les_cris()
	elif not annonce and periode - heure < DUREE_ANNONCE:
		annonce = true
		modele_anime.jouer_action("Annonce", DUREE_ANNONCE)


# Les cris de l'oiseau tombent sur les salves, même après un coup reçu.
func _caler_les_cris() -> void:
	var lecteur := modele_anime.lecteur
	if lecteur == null or lecteur.current_animation != "Dehors":
		return
	var tour := lecteur.current_animation_length
	var voulu := fposmod(heure - DUREE_SORTIE, tour)
	var ecart := absf(lecteur.current_animation_position - voulu)
	if minf(ecart, tour - ecart) > ECART_CRI_MAX:
		lecteur.seek(voulu, true)


# --- Sa place, contre un mur ---------------------------------------------------------------

# Le mur le plus proche, au nord, à l'ouest ou à l'est (pas au sud : on ne verrait que son dos).
func _se_poser_contre_un_mur() -> void:
	var espace := get_world_3d().direct_space_state
	var depart := global_position + Vector3.UP
	var meilleur := PORTEE_MUR
	var place := Vector3.INF
	var dos := Vector3.FORWARD
	for direction: Vector3 in [Vector3.FORWARD, Vector3.LEFT, Vector3.RIGHT]:
		var requete := PhysicsRayQueryParameters3D.create(
			depart, depart + direction * PORTEE_MUR, 1, [get_rid()])
		var touche := espace.intersect_ray(requete)
		if touche.is_empty() or not touche["collider"] is StaticBody3D:
			continue
		var normale: Vector3 = touche["normal"]
		var distance := depart.distance_to(touche["position"])
		if absf(normale.y) > 0.3 or distance >= meilleur:
			continue
		if _trop_pres_d_un_autre(touche["position"]):
			continue
		meilleur = distance
		place = touche["position"]
		dos = -Vector3(normale.x, 0.0, normale.z).normalized()
	if place == Vector3.INF:
		return
	var sol := global_position.y
	global_position = place - dos * ECART_MUR
	global_position.y = sol
	# Dos au mur : elle regarde (vers -Z) vers la salle.
	rotation.y = atan2(dos.x, dos.z)


func _trop_pres_d_un_autre(point: Vector3) -> bool:
	for noeud in get_tree().get_nodes_in_group(GROUPE):
		var autre := noeud as Coucou
		if autre != self and autre.pose_contre_le_mur \
				and autre.global_position.distance_to(point) < ECART_COUCOUS:
			return true
	return false
