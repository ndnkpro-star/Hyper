# deux_mains.gd
# LES DEUX MAINS (étape 526), 1er boss de l'Échiquier : deux mains géantes, une blanche et une
# noire, jouent aux échecs avec la salle. Personne au bout : juste les mains.
# Ce nœud-ci est le CHEF : on ne le voit pas, on ne peut pas le toucher. Il se tient au centre et :
# - fait naître les deux mains (MainGeante) et porte LEUR vie : chaque coup reçu par une main est
#   retiré à la barre du boss (encaisser) ;
# - leur fait respecter les tours (TourDeJeu ; dans la salle d'essai, il pose le sien) ;
# - règle leur entrée, leur colère, et LE PLATEAU : une fois en colère, elles vont ensemble au fond
#   de la salle, soulèvent le bord, et tout glisse vers le bas de l'écran (PlateauIncline) pendant
#   que des pièces géantes dévalent (PieceGlissante). Un gros coup sur une des mains le fait
#   retomber.
class_name DeuxMains
extends Boss

enum Plateau { REPOS, ATTENTE, MONTEE, PENCHE }

## Où attend la main dont ce n'est pas le tour : à cette distance (m) du centre, de son côté.
const ECART_REPOS: float = 6.5
## Pendant l'entrée, puis pendant la colère.
const ECART_ENTREE: float = 3.5
const ECART_COLERE: float = 2.3
const DUREE_RASSEMBLEMENT: float = 1.1
## Le temps (s) entre deux plateaux, et avant le premier une fois en colère.
const RECHARGE_PLATEAU: float = 24.0
const AVANT_PREMIER_PLATEAU: float = 3.5
## Une pièce dévale toutes les ... secondes ; une sur deux vise le héros.
const INTERVALLE_PIECES: float = 0.95
const PIECES_QUI_DEVALENT: Array[StringName] = [
	FormesEchecs.TOUR, FormesEchecs.PION, FormesEchecs.FOU, FormesEchecs.DAME,
]

@export var scene_main: PackedScene
@export var attaque_piece_glissante: Attaque

var mains: Array[MainGeante] = []
var entree_finie: bool = false
# La colère : le temps du rassemblement, puis l'attente de la fin de la cinématique.
var temps_avant_rugir: float = -1.0
var temps_avant_reprise: float = -1.0
# Le plateau.
var plateau_etat: Plateau = Plateau.REPOS
var plateau: PlateauIncline = null
var temps_avant_plateau: float = 0.0
var temps_avant_piece: float = 0.0
var pieces_lancees: int = 0


func _ready() -> void:
	super()
	corps.visible = false
	visuel_arc.cacher()
	collision.set_deferred("disabled", true)
	# (La salle le pose juste après son add_child ; les mains naissent ensuite.)
	_faire_naitre_les_mains.call_deferred()


func _faire_naitre_les_mains() -> void:
	if not is_inside_tree() or scene_main == null or miroir:
		return
	var sol := Salle.limites_du_sol(self, 0.0)
	if sol.has_area():
		global_position = Vector3(sol.get_center().x, 0.0, sol.get_center().y)
		reset_physics_interpolation()
	for camp_main: int in [Camp.BLANC, Camp.NOIR]:
		var main := scene_main.instantiate() as MainGeante
		main.camp = camp_main
		main.chef = self
		main.multiplicateur_degats = multiplicateur_degats
		main.multiplicateur_vie_invocations = multiplicateur_vie_invocations
		main.add_to_group(&"invocations")
		get_parent().add_child(main)
		main.global_position = global_position + Vector3(main.cote() * 9.0, 0.0, -2.0)
		main.reset_physics_interpolation()
		main.temps_apparition = maxf(temps_apparition, 0.1)
		main.points_de_vie.relais = encaisser.bind(main)
		main.obeir(MainGeante.Ordre.ENTREE,
			global_position + Vector3(main.cote() * ECART_ENTREE, 0.0, -0.6),
			MainGeante.HAUTEUR_REPOS, main.cote() * PI / 2.0,
			"Pointe" if camp_main == Camp.BLANC else "Pouce_bas_boucle")
		mains.append(main)
	# Les mains sont là : ce sont elles qu'on vise. Lui n'est plus qu'une barre de vie.
	add_to_group(BarreBoss.GROUPE)
	remove_from_group(&"ennemis")
	if TourDeJeu.de(self) == null:
		add_child(TourDeJeu.new())


func _physics_process(delta: float) -> void:
	super(delta)
	if miroir or etat == Etat.MORT or mains.is_empty():
		return
	# (On a vidé la salle d'essai : sans mains, il n'est plus rien.)
	if not is_instance_valid(mains[0]) or not is_instance_valid(mains[1]):
		queue_free()
		return
	if temps_apparition > 0.0:
		for main in mains:
			main.temps_apparition = temps_apparition + 0.05
		return
	if not entree_finie:
		entree_finie = true
		_reprendre()
	if temps_avant_rugir > 0.0 or temps_avant_reprise > 0.0:
		_suivre_la_colere(delta)
	elif en_colere:
		_suivre_le_plateau(delta)


func _exit_tree() -> void:
	if etat == Etat.MORT:
		return
	for main in mains:
		if is_instance_valid(main):
			main.queue_free()


func _reprendre() -> void:
	for main in mains:
		main.temps_apparition = 0.0
		main.reprendre()


# Il ne fait rien lui-même.
func _poursuivre(_delta: float) -> Vector3:
	return Vector3.ZERO


func _tourner_vers_cible(_delta: float) -> void:
	pass


func recevoir_coup(_coup: Coup) -> void:
	pass


# --- Ce que les mains lui demandent -------------------------------------------------------

## Un coup reçu par une main : c'est la vie du boss qui baisse.
func encaisser(montant: float, force_break: float, main: MainGeante) -> void:
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	if is_instance_valid(main.dernier_attaquant):
		dernier_attaquant = main.dernier_attaquant
	points_de_vie.subir_degats(montant, force_break)


## Est-ce à elle de jouer ?
func peut_jouer(main: MainGeante) -> bool:
	if plateau_etat != Plateau.REPOS or temps_avant_rugir > 0.0 or Camp.attend(main):
		return false
	var tour := TourDeJeu.de(self)
	return tour == null or tour.camp == main.camp


## Là où elle attend son tour.
func place_de_repos(main: MainGeante) -> Vector3:
	return global_position + Vector3(main.cote() * ECART_REPOS, 0.0, -1.0)


# --- Le BREAK (étape 573) -----------------------------------------------------------------

# Pas pendant leur entrée, ni pendant qu'elles se rassemblent pour s'énerver.
func peut_etre_brise() -> bool:
	return etat != Etat.MORT and entree_finie and not mains.is_empty() \
		and temps_avant_rugir <= 0.0 and temps_avant_reprise <= 0.0


# Les deux mains tombent sur le dos en même temps (et lâchent le plateau, si elles le tenaient).
func tomber_brise(duree: float) -> void:
	for main in mains:
		if is_instance_valid(main):
			main.tomber_brisee(duree)


func prolonger_l_etourdissement(secondes: float) -> void:
	for main in mains:
		if is_instance_valid(main):
			main.statuts.prolonger(STATUT_BREAK.tag, secondes)


# --- La colère ----------------------------------------------------------------------------

# Elles s'arrêtent et se rejoignent au centre, poings serrés ; la cinématique commence ensuite.
func _s_enerver() -> void:
	en_colere = true
	temps_avant_rugir = DUREE_RASSEMBLEMENT
	for main in mains:
		main.statuts.vider()
		main.obeir(MainGeante.Ordre.RASSEMBLEMENT,
			global_position + Vector3(main.cote() * ECART_COLERE, 0.0, 0.0),
			MainGeante.HAUTEUR_REPOS, 0.0, "Poing")


func _suivre_la_colere(delta: float) -> void:
	if temps_avant_rugir > 0.0:
		temps_avant_rugir -= delta
		if temps_avant_rugir <= 0.0:
			temps_avant_reprise = 0.4
			super._s_enerver()
		return
	# (Le jeu est figé pendant la cinématique : ce compte à rebours-là ne passe qu'après.)
	temps_avant_reprise -= delta
	if temps_avant_reprise <= 0.0:
		temps_avant_plateau = AVANT_PREMIER_PLATEAU
		_reprendre()


func montrer_la_colere() -> void:
	super()
	for main in mains:
		if is_instance_valid(main):
			main.briller(couleur_de_colere())


# --- Le plateau qui penche ----------------------------------------------------------------

func _suivre_le_plateau(delta: float) -> void:
	match plateau_etat:
		Plateau.REPOS:
			temps_avant_plateau -= delta
			if temps_avant_plateau <= 0.0:
				plateau_etat = Plateau.ATTENTE
		Plateau.ATTENTE:
			# Chacune finit d'abord ce qu'elle faisait.
			if mains.all(func(main: MainGeante) -> bool: return main.est_libre()):
				plateau_etat = Plateau.MONTEE
				_aller_au_bord()
		Plateau.MONTEE:
			if _une_a_lache():
				_finir_le_plateau()
			elif mains.all(func(main: MainGeante) -> bool: return main.souleve()):
				_pencher()
		Plateau.PENCHE:
			if _une_a_lache():
				_finir_le_plateau()
				return
			temps_avant_piece -= delta
			if temps_avant_piece <= 0.0:
				temps_avant_piece = INTERVALLE_PIECES
				_faire_devaler_une_piece()


func _une_a_lache() -> bool:
	return mains.any(func(main: MainGeante) -> bool:
		return main.geste != MainGeante.Geste.SOULEVE or main.etat == Etat.RECUPERATION)


func _sol() -> Rect2:
	var sol := Salle.limites_du_sol(self, 0.0)
	return sol if sol.has_area() else Rect2(
		global_position.x - 12.0, global_position.z - 12.0, 24.0, 24.0)


func _aller_au_bord() -> void:
	var sol := _sol()
	for main in mains:
		main.soulever(Vector3(
			sol.get_center().x + main.cote() * 5.0, 0.0, sol.position.y + 3.2))


func _pencher() -> void:
	plateau_etat = Plateau.PENCHE
	plateau = PlateauIncline.pencher(get_parent() as Node3D)
	temps_avant_piece = 0.7
	pieces_lancees = 0
	Ressenti.secouer(0.8)
	var hud := get_tree().get_first_node_in_group(&"hud") as Hud
	if hud != null:
		hud.annoncer("Le plateau penche !")


# Une pièce part du fond, dans le couloir du héros une fois sur deux.
func _faire_devaler_une_piece() -> void:
	var sol := _sol().grow(-2.0)
	var x := randf_range(sol.position.x, sol.end.x)
	var heros := get_tree().get_first_node_in_group(GROUPE_CIBLES) as Node3D
	if heros != null and pieces_lancees % 2 == 0:
		x = clampf(heros.global_position.x, sol.position.x, sol.end.x)
	pieces_lancees += 1
	PieceGlissante.lancer(get_parent(), mains[0], attaque_piece_glissante,
		PIECES_QUI_DEVALENT.pick_random(), randi_range(Camp.BLANC, Camp.NOIR),
		Vector3(x, 0.0, sol.position.y - 0.5), sol.size.y + 2.0)


# Le temps est passé, ou une main a lâché : l'autre lâche aussi, le damier retombe à plat.
func _finir_le_plateau() -> void:
	plateau_etat = Plateau.REPOS
	temps_avant_plateau = RECHARGE_PLATEAU
	if is_instance_valid(plateau):
		plateau.redresser()
	plateau = null
	for main in mains:
		main.lacher_le_plateau()


func _mourir() -> void:
	if is_instance_valid(plateau):
		plateau.redresser()
	super()
	# (Même dans la salle d'essai : elles meurent avec lui.)
	for main in mains:
		if is_instance_valid(main):
			main.s_effondrer()
