# porte_dalle.gd
# Le PORTE-DALLE (Ruines, étape 297) : une boule de poils noire aux yeux jaunes, cachée derrière
# une grande dalle de pierre (modèle fait dans l'atelier 3D). C'est un ennemi « PROTÉGÉ » :
# - Tant qu'il tient sa dalle, elle le protège DE TOUS LES CÔTÉS : les coups ne lui font rien
#   (« Bloqué »), sauf une attaque CHARGÉE ou SPÉCIALE du joueur, qui la CASSE (et fait ses
#   dégâts). Il est alors GROGGY 1,5 s : il titube, sans rien faire (ce n'est pas un
#   étourdissement : ce qui vise les étourdis ne compte pas). Il se bat ensuite sans dalle et en
#   reprend une « delai_nouvelle_dalle » s plus tard (10 s).
# - Les dégâts des malus déjà posés (une brûlure...) passent quand même.
# - REMPART : s'il y a des archers dans la salle, il plante sa dalle devant lui : un mur de 8 s
#   (RempartDalle) ; les archers viennent se cacher derrière, et lui aussi. Casser ce mur (attaque
#   chargée ou spéciale) ou le renverser (un coup de vent) lui fait perdre sa dalle.
# Coop : l'état de sa dalle part avec l'état des ennemis (etat_special) ; une dalle cassée sur un
# téléphone passe au serveur par les statuts (Groggy, ou « Sans dalle » pour le mur).
class_name PorteDalle
extends Ennemi

## Où est sa dalle : dans ses mains, plantée (le Rempart), ou il n'en a plus.
enum Dalle { EN_MAIN, PLANTEE, SANS }

const STATUT_GROGGY: Statut = preload("res://donnees/statuts/groggy.tres")
# « Sans dalle » : un statut très court qui ne sert qu'à dire « il a perdu sa dalle » (au
# serveur, en coop : les statuts posés sur un miroir lui sont envoyés).
const STATUT_DALLE_PERDUE: Statut = preload("res://donnees/statuts/dalle_perdue.tres")
const ANIM_GROGGY: String = "Groggy"
const OS_DALLE: String = "dalle"
const COULEUR_PIERRE := Color(0.72, 0.68, 0.6)
const SCENE_POUSSIERE: PackedScene = preload("res://acteurs/effets/sorts/fumee_substitution.tscn")
# Le mur est planté à cette distance devant lui (là où l'animation pose la dalle).
const DISTANCE_REMPART: float = 0.75
# Derrière le mur : lui à DERRIERE_LE_MUR m, les archers un peu plus loin.
const DERRIERE_LE_MUR: float = 1.0
const DERRIERE_ARCHERS: float = 1.7
# Les archers à moins de cette distance (m) viennent se cacher derrière le Rempart.
const PORTEE_ARCHERS: float = 16.0
# « Bloqué » n'est écrit qu'une fois par INTERVALLE_BLOQUE s ; un coup bloqué le fait reculer
# un peu (cette part du recul du coup).
const INTERVALLE_BLOQUE: float = 0.35
const PART_RECUL_BLOQUE: float = 0.3
# Sur un téléphone : après une dalle cassée sur place, l'état du serveur est ignoré ce temps-là
# (le serveur ne le sait pas encore : la dalle ne doit pas réapparaître un instant).
const ATTENTE_SERVEUR: float = 0.8

## Le Rempart (portée = la place du mur, montrée au sol pendant qu'il le prépare).
@export var attaque_rempart: Attaque
## Temps (s) pendant lequel le mur du Rempart reste debout.
@export var duree_rempart: float = 8.0
## Temps (s) entre deux Remparts (compté après la fin du mur).
@export var recharge_rempart: float = 12.0
## Il plante son Rempart si le héros est entre ces deux distances (m).
@export var distance_min_rempart: float = 3.5
@export var distance_max_rempart: float = 14.0
## Temps (s) avant de reprendre une dalle, une fois la sienne perdue.
@export var delai_nouvelle_dalle: float = 10.0

var dalle: Dalle = Dalle.EN_MAIN
## Le mur de son Rempart, s'il est debout.
var mur: RempartDalle = null
var temps_sans_dalle: float = 0.0
var temps_avant_rempart: float = 4.0
var temps_avant_bloque: float = 0.0
var temps_sans_serveur: float = 0.0
var groggy_joue: bool = false
# La dalle tenue (l'objet accroché à l'os « dalle » du modèle) : cachée s'il ne la tient pas.
var attache_dalle: Node3D = null


func _ready() -> void:
	super()
	statuts.statut_applique.connect(_quand_statut_applique)
	if modele_anime != null:
		for trouve in modele_anime.find_children("*", "BoneAttachment3D", true, false):
			if (trouve as BoneAttachment3D).bone_name == OS_DALLE:
				attache_dalle = trouve as Node3D
	_montrer_la_dalle()


# Le Porte-dalle le plus proche de ce nœud (à moins de « distance » m), ou null.
static func le_plus_proche(noeud: Node3D, distance: float) -> PorteDalle:
	var meilleur: PorteDalle = null
	var meilleure_distance := distance
	for autre in noeud.get_tree().get_nodes_in_group(&"ennemis"):
		var porteur := autre as PorteDalle
		if porteur == null:
			continue
		var ecart := porteur.global_position.distance_to(noeud.global_position)
		if ecart <= meilleure_distance:
			meilleur = porteur
			meilleure_distance = ecart
	return meilleur


func _physics_process(delta: float) -> void:
	temps_avant_bloque = maxf(temps_avant_bloque - delta, 0.0)
	if miroir:
		temps_sans_serveur = maxf(temps_sans_serveur - delta, 0.0)
		super(delta)
		return
	temps_avant_rempart = maxf(temps_avant_rempart - delta, 0.0)
	if dalle == Dalle.SANS and etat != Etat.MORT:
		temps_sans_dalle -= delta
		if temps_sans_dalle <= 0.0:
			_reprendre_une_dalle()
	elif dalle == Dalle.PLANTEE and not is_instance_valid(mur):
		# Son mur a disparu sans le prévenir : il retrouve sa dalle.
		_changer_de_dalle(Dalle.EN_MAIN)
	super(delta)


# Sa dalle le protège de tous les côtés : seule une attaque chargée ou spéciale passe (et la casse).
func recevoir_coup(coup: Coup) -> void:
	var protege := dalle == Dalle.EN_MAIN and etat != Etat.MORT and temps_apparition <= 0.0
	if protege:
		if coup.partie == Arme.Partie.CHARGEE or coup.partie == Arme.Partie.SPECIALE:
			_casser_la_dalle()
		else:
			_bloquer(coup)
			return
	super(coup)


# Un coup bloqué par la dalle : aucun dégât, aucun statut, il recule à peine.
func _bloquer(coup: Coup) -> void:
	var sens := Vector3(coup.direction.x, 0.0, coup.direction.z).normalized()
	recul = sens * coup.recul * PART_RECUL_BLOQUE * (1.0 - resistance_recul)
	if temps_avant_bloque <= 0.0:
		temps_avant_bloque = INTERVALLE_BLOQUE
		ChiffreDegats.afficher_texte(self, "Bloqué", COULEUR_PIERRE)
	if modele_anime != null and etat == Etat.POURSUITE:
		modele_anime.jouer_action(modele.anim_touche, 0.4, false)


# Sa dalle vole en éclats : il est Groggy (et ce statut lui retire sa dalle, voir plus bas).
func _casser_la_dalle() -> void:
	var devant := global_position + direction_regard() * 0.5 + Vector3.UP * 0.9
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), devant, 1.4, COULEUR_PIERRE)
	ChiffreDegats.afficher_texte(self, "Dalle brisée !", COULEUR_PIERRE)
	Ressenti.quand_explosion()
	statuts.appliquer(STATUT_GROGGY, null)


# Son mur a été cassé ou renversé (appelé par le mur, ou par sa copie sur un téléphone).
func perdre_sa_dalle_au_mur() -> void:
	statuts.appliquer(STATUT_DALLE_PERDUE, null)


# Son mur a fini son temps (ou n'a pas pu se dresser) : il reprend sa dalle en main.
func rempart_fini(un_mur: RempartDalle) -> void:
	if un_mur != mur:
		return
	mur = null
	if dalle == Dalle.PLANTEE:
		_changer_de_dalle(Dalle.EN_MAIN)


# Groggy ou « Sans dalle » : il n'a plus de dalle (sur le serveur aussi : ces statuts y sont
# envoyés quand ils sont posés sur un miroir).
func _quand_statut_applique(statut: Statut) -> void:
	if statut.tag != STATUT_GROGGY.tag and statut.tag != STATUT_DALLE_PERDUE.tag:
		return
	if miroir:
		temps_sans_serveur = ATTENTE_SERVEUR
	if is_instance_valid(mur):
		mur.casser(false)
	mur = null
	if dalle != Dalle.SANS:
		temps_sans_dalle = delai_nouvelle_dalle
	_changer_de_dalle(Dalle.SANS)


# Une nouvelle dalle (10 s après avoir perdu la sienne) : il la tire du sol, dans un nuage.
func _reprendre_une_dalle() -> void:
	_changer_de_dalle(Dalle.EN_MAIN)
	_poussiere_de_nouvelle_dalle()
	temps_avant_rempart = maxf(temps_avant_rempart, 2.0)


func _poussiere_de_nouvelle_dalle() -> void:
	EffetPonctuel.creer(SCENE_POUSSIERE, get_parent(), global_position + Vector3.UP * 0.5, 1.2,
		COULEUR_PIERRE)
	ChiffreDegats.afficher_texte(self, "Nouvelle dalle", COULEUR_PIERRE)


func _changer_de_dalle(nouvelle: Dalle) -> void:
	dalle = nouvelle
	_montrer_la_dalle()


func _montrer_la_dalle() -> void:
	if attache_dalle != null:
		attache_dalle.visible = dalle == Dalle.EN_MAIN


# Il plante son Rempart s'il tient sa dalle, que des archers sont là et que le héros est à
# bonne distance ; sinon, son coup de dalle (ou de poing) quand le héros est tout près.
func _choisir_attaque(distance: float) -> Attaque:
	if _peut_planter(distance):
		return attaque_rempart
	return super(distance)


func _peut_planter(distance: float) -> bool:
	if attaque_rempart == null or dalle != Dalle.EN_MAIN or temps_avant_rempart > 0.0:
		return false
	if distance < distance_min_rempart or distance > distance_max_rempart:
		return false
	if not _voit_la_cible():
		return false
	if _archers_proches().is_empty():
		# Pas d'archer : on regardera de nouveau dans un instant (pas à chaque image).
		temps_avant_rempart = 1.0
		return false
	return true


func _archers_proches() -> Array[Archer]:
	var archers: Array[Archer] = []
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		var archer := noeud as Archer
		if archer == null or archer.etat == Etat.MORT:
			continue
		if archer.global_position.distance_to(global_position) <= PORTEE_ARCHERS:
			archers.append(archer)
	return archers


# Son mur est planté : il reste caché derrière (du côté opposé au héros), tourné vers lui ;
# si le héros vient tout près, il frappe.
func _poursuivre(delta: float) -> Vector3:
	if dalle != Dalle.PLANTEE or not is_instance_valid(mur) or cible == null:
		return super(delta)
	_tourner_vers_cible(delta)
	var vers_cible := cible.global_position - global_position
	vers_cible.y = 0.0
	var choix := _choisir_attaque(vers_cible.length())
	if choix != null:
		attaque_en_cours = choix
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	var place := mur.point_derriere(cible.global_position, DERRIERE_LE_MUR)
	var vers_place := place - global_position
	vers_place.y = 0.0
	if vers_place.length() <= DISTANCE_POINT_ATTEINT:
		return Vector3.ZERO
	return direction_vers(place, delta) * vitesse


# Au moment où le coup part : le Rempart plante le mur (il ne frappe personne).
func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_rempart:
		_planter_le_rempart()


func _toucher_les_cibles() -> void:
	if attaque_en_cours == attaque_rempart:
		return
	super()


func _planter_le_rempart() -> void:
	var lieu := global_position + direction_regard() * DISTANCE_REMPART
	var nouveau := RempartDalle.new()
	nouveau.source = self
	nouveau.porteur = self
	nouveau.duree_mur = duree_rempart
	nouveau.angle = rotation.y
	nouveau.top_level = true
	nouveau.position = Vector3(lieu.x, global_position.y, lieu.z)
	get_parent().add_child(nouveau)
	mur = nouveau
	_changer_de_dalle(Dalle.PLANTEE)
	temps_avant_rempart = duree_rempart + recharge_rempart
	_appeler_les_archers()


# Les archers proches courent se cacher derrière le mur (côte à côte), puis tirent de là.
func _appeler_les_archers() -> void:
	if cible == null or not is_instance_valid(mur):
		return
	var rang := 0
	for archer in _archers_proches():
		# Un à gauche, un à droite, puis plus loin sur les côtés.
		var cote := (1.0 if rang % 2 == 0 else -1.0) * (0.55 + 0.5 * floorf(rang / 2.0))
		archer.abri = mur.point_derriere(cible.global_position, DERRIERE_ARCHERS, cote)
		archer.temps_a_l_abri = maxf(archer.duree_abri, 2.5)
		rang += 1


# Il meurt : son mur (s'il est debout) tombe à plat.
func _mourir() -> void:
	if is_instance_valid(mur):
		mur.renverser(false)
	mur = null
	super()


# Groggy : il titube (son animation à lui, au lieu du simple « touché »).
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	var groggy := statuts.a_le_statut(STATUT_GROGGY.tag)
	if groggy and not groggy_joue:
		modele_anime.jouer_action(ANIM_GROGGY, STATUT_GROGGY.duree)
	groggy_joue = groggy


# Coop : l'état de sa dalle (0 en main, 1 plantée, 2 sans).
func etat_special() -> int:
	return int(dalle)


func recevoir_etat_special(code: int) -> void:
	var voulue := clampi(code, 0, 2) as Dalle
	if temps_sans_serveur > 0.0 or voulue == dalle:
		return
	var avant := dalle
	_changer_de_dalle(voulue)
	# Son mur n'est plus debout : la copie du mur (à côté de lui) se casse ou disparaît.
	if avant == Dalle.PLANTEE:
		for noeud in get_tree().get_nodes_in_group(RempartDalle.GROUPE):
			var copie := noeud as RempartDalle
			if copie != null and copie.global_position.distance_to(global_position) < 3.0:
				if voulue == Dalle.SANS:
					copie.casser(false)
				else:
					copie.retirer()
	if avant == Dalle.SANS and voulue == Dalle.EN_MAIN:
		_poussiere_de_nouvelle_dalle()
