# planetaire.gd
# Le PLANÉTAIRE, le magicien de l'Horlogerie (étape 481) : une toupie qui flotte, un soleil en
# couronne et deux planètes autour de lui (modèle de l'atelier 3D). Il remplace l'Arbalétrier et
# garde sa façon de se battre (AutomateTireur : il garde ses distances, et n'est qu'affaibli quand
# son ressort est vide). Sa magie :
# - l'ÉTOILE FILANTE : elle suit le héros, puis explose (voir etoile_filante.gd) ;
# - son BOUCLIER magique : seule une attaque chargée ou spéciale passe, et le casse (voir
#   bouclier_magique.gd). Cassé, il revient « delai_nouveau_bouclier » s plus tard. Son ressort
#   se vide : le bouclier s'éteint, et revient quand il est remonté ;
# - il en DONNE un : il canalise « duree_canalisation » s (2 s) sur un de ses alliés, qui reçoit
#   le statut « Bouclier » (demande du 23/12/2026). Un allié qui en a déjà un ne peut pas en
#   recevoir un autre : il choisit quelqu'un d'autre. Pour l'en empêcher : casser son bouclier (il
#   est Groggy), ou le frapper quand il n'en a pas.
class_name Planetaire
extends AutomateTireur

const ANIM_BOUCLIER: String = "Bouclier"
const ANIM_GROGGY: String = "Groggy"
const TAG_GROGGY: StringName = &"groggy"
# Son propre bouclier n'a pas de fin : on ajoute ce temps (s) à celui du statut.
const SANS_FIN: float = 9999.0
# Rien à protéger : il regarde de nouveau autour de lui au bout de ce temps (s).
const ATTENTE_SANS_ALLIE: float = 0.5

@export_group("Bouclier")
## Temps (s) avant de se refaire un bouclier, quand le héros a cassé le sien.
@export var delai_nouveau_bouclier: float = 10.0
## Donner un bouclier à un allié : la canalisation (s)...
@export var duree_canalisation: float = 2.0
## ... le temps (s) avant de recommencer, et s'il a été interrompu...
@export var recharge_canalisation: float = 7.0
@export var recharge_interrompue: float = 3.0
## ... et jusqu'où (m).
@export var portee_canalisation: float = 12.0
@export_group("")

var temps_sans_bouclier: float = 0.0
var temps_avant_canalisation: float = 3.0
## L'allié qu'il protège en ce moment, si « canalise ».
var protege: Ennemi = null
var canalise: bool = false
var temps_de_canalisation: float = 0.0
var cercles: Array[CercleCanalisation] = []
var groggy_joue: bool = false


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_canalisation = maxf(temps_avant_canalisation - delta, 0.0)
	temps_sans_bouclier = maxf(temps_sans_bouclier - delta, 0.0)
	super(delta)
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	_verifier_son_bouclier()
	if canalise and (etat != Etat.POURSUITE or ressort.est_vide() or not _a_proteger(protege)):
		_arreter_de_canaliser(recharge_interrompue)


# Son bouclier suit son ressort : éteint quand il est vide, rallumé quand il est remonté.
func _verifier_son_bouclier() -> void:
	var en_a_un := BouclierMagique.protege(self)
	if ressort.est_vide():
		if en_a_un:
			BouclierMagique.enlever(self)
		return
	if en_a_un or temps_sans_bouclier > 0.0 or etat != Etat.POURSUITE or canalise:
		return
	BouclierMagique.donner(self, SANS_FIN)
	if modele_anime != null:
		modele_anime.jouer_action(ANIM_BOUCLIER)


func recevoir_coup(coup: Coup) -> void:
	var en_avait_un := BouclierMagique.protege(self)
	super(coup)
	if etat == Etat.MORT or temps_apparition > 0.0:
		return
	var en_a_un := BouclierMagique.protege(self)
	if en_avait_un and not en_a_un:
		temps_sans_bouclier = delai_nouveau_bouclier
	# Un coup qui l'atteint (son bouclier ne l'a pas arrêté) coupe sa canalisation.
	if canalise and not en_a_un:
		ChiffreDegats.afficher_texte(self, "Interrompu !", BouclierMagique.COULEUR)
		_arreter_de_canaliser(recharge_interrompue)


func _poursuivre(delta: float) -> Vector3:
	if canalise:
		return _canaliser(delta)
	if temps_avant_canalisation <= 0.0 and not ressort.est_vide():
		var allie := _allie_a_proteger()
		if allie != null:
			_commencer_a_canaliser(allie)
			return Vector3.ZERO
		temps_avant_canalisation = ATTENTE_SANS_ALLIE
	return super(delta)


# --- Le bouclier donné à un allié ----------------------------------------------------------

func _commencer_a_canaliser(allie: Ennemi) -> void:
	canalise = true
	protege = allie
	temps_de_canalisation = 0.0
	cercles = [
		CercleCanalisation.poser(self, BouclierMagique.COULEUR, CercleCanalisation.DIAMETRE_CIBLE),
		CercleCanalisation.poser(allie, BouclierMagique.COULEUR,
			CercleCanalisation.DIAMETRE_CIBLE, self),
	]
	if modele_anime != null:
		# Il serre son étoile entre ses gants ; ils s'ouvrent quand le bouclier apparaît.
		modele_anime.jouer_action(ANIM_BOUCLIER, duree_canalisation)


func _canaliser(delta: float) -> Vector3:
	if not _a_proteger(protege):
		return Vector3.ZERO  # (coupé dans _physics_process)
	var vers := protege.global_position - global_position
	if Vector2(vers.x, vers.z).length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-vers.x, -vers.z),
			clampf(vitesse_rotation * delta, 0.0, 1.0))
	temps_de_canalisation += delta
	if temps_de_canalisation >= duree_canalisation:
		BouclierMagique.donner(protege)
		_arreter_de_canaliser(recharge_canalisation)
	return Vector3.ZERO


func _arreter_de_canaliser(recharge: float) -> void:
	canalise = false
	protege = null
	temps_avant_canalisation = recharge
	if modele_anime != null and temps_de_canalisation < duree_canalisation \
			and modele_anime.action == ANIM_BOUCLIER:
		modele_anime.arreter_action()
	for cercle: Variant in cercles:
		CercleCanalisation.enlever(cercle)
	cercles.clear()


# L'allié à protéger : le plus proche du héros (celui qui se bat), parmi ceux qui n'ont rien.
func _allie_a_proteger() -> Ennemi:
	if cible == null:
		return null
	var choisi: Ennemi = null
	var meilleure := INF
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		if noeud == self or not _a_proteger(noeud):
			continue
		var allie := noeud as Ennemi
		if allie.global_position.distance_to(global_position) > portee_canalisation:
			continue
		var distance := allie.global_position.distance_to(cible.global_position)
		if distance < meilleure:
			meilleure = distance
			choisi = allie
	return choisi


# Peut-il recevoir un bouclier ? Pas s'il en a déjà un, ni s'il est déjà protégé autrement (Garde
# de cuivre remonté, Coucou dans son mur), ni un boss. (Variant : l'allié a pu quitter le jeu.)
func _a_proteger(qui: Variant) -> bool:
	if not is_instance_valid(qui) or not qui is Ennemi or qui is Boss or qui is Coucou:
		return false
	var allie := qui as Ennemi
	if allie.etat == Etat.MORT or allie.temps_apparition > 0.0:
		return false
	if allie is Automate and (allie as Automate).est_protege():
		return false
	return not BouclierMagique.protege(allie)


func _mourir() -> void:
	if canalise:
		_arreter_de_canaliser(0.0)
	super()


# Groggy : la tête lui tourne (son animation à lui, au lieu du simple « touché »).
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	var groggy := statuts.a_le_statut(TAG_GROGGY)
	if groggy and not groggy_joue:
		modele_anime.jouer_action(ANIM_GROGGY, 1.5)
	groggy_joue = groggy
