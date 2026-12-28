# the_lover.gd
# THE LOVER (carte de l'élément Ébullition, étape 402) : un petit ange qui vole, allié du héros,
# appelé par le lancer du sort (AppelCompagnon). Il ne frappe pas au corps à corps : il cherche
# d'abord un ABRI (l'ennemi le plus proche à au moins 5 m ; au bout de 4 s, il agit quand même),
# puis :
# - si le héros ou lui-même est blessé : il canalise le LIEN D'AMOUR (2 s), puis un lien rose le
#   relie 6 s à l'allié qui a la plus petite part de ses PV : cet allié et lui regagnent 10 PV
#   chaque seconde, et l'allié fait +20 % de dégâts (statut « Lien d'amour ») ;
# - si le héros et lui ont tous leurs PV : il canalise la FLÈCHE DU CATACLYSME (3 s), puis tire
#   une flèche-cœur de 3 m (FlecheCataclysme) sur l'ennemi qui a le plus de PV.
# Après chaque lien ou flèche, il se repose 1 s. Tous ses réglages sont dans sa carte
# (AmeliorationTheLover).
# Étape 416 : pendant une canalisation, un cercle magique tourne sous lui et sous sa cible
# (l'allié qui va être lié, ou l'ennemi visé par la flèche) : CercleCanalisation.
# Étape 424 : son modèle de l'atelier 3D (the_lover.glb : ange blanc, ailes qui battent, arc doré)
# et ses animations : Vol (repos), Deplacement, Tir (calé sur la flèche), Lien, Lien_tenu, Touche,
# Mort.
class_name TheLover
extends CompagnonAmour

enum Etat { ABRI, CANALISE_LIEN, LIEN, CANALISE_FLECHE, REPOS }

const COULEUR_CORPS: Color = Color(1.0, 0.62, 0.78)
const COULEUR_PEAU: Color = Color(1.0, 0.86, 0.76)
const COULEUR_OR: Color = Color(1.0, 0.85, 0.35)
const COULEUR_AILES: Color = Color(1.0, 0.97, 1.0)
const COULEUR_COEUR: Color = Color(1.0, 0.25, 0.45)
const COULEUR_LIEN: Color = Color(1.0, 0.5, 0.75, 0.8)
const INTERVALLE_ABRI: float = 0.5
const RAYONS_ABRI: Array[float] = [3.0, 6.0]
const DIRECTIONS_ABRI: int = 10
const HAUTEUR_POITRINE: float = 0.9
const PLEINE_VIE: float = 0.999
# La petite scène du héros commence ce temps (s) avant que la flèche parte (étape 541).
const AVANCE_SCENE: float = 0.1
# Avec son modèle : il vole (l'auréole monte vers 2 m) : sa barre de vie est au-dessus.
const HAUTEUR_BARRE_MODELE: float = 2.2
# Ses animations (modèle de l'atelier 3D, étape 424) et le moment où elles agissent : la flèche
# part à 3,0 s de « Tir » (3,5 s en tout), la main se tend vers l'allié à 2,0 s de « Lien ».
const ANIM_TIR: String = "Tir"
const ANIM_LIEN: String = "Lien"
const ANIM_LIEN_TENU: String = "Lien_tenu"
const MOMENT_TIR: float = 3.0
const MOMENT_LIEN: float = 2.0
# Au lâcher, la pointe de la flèche du modèle : 1,25 m de haut, 0,59 m devant lui, 0,23 m sur
# sa droite (mesuré par l'atelier) : la flèche du jeu part de là.
const DEPART_FLECHE_MODELE: Vector3 = Vector3(0.23, 1.25, -0.59)

var etat: Etat = Etat.ABRI
var temps_etat: float = 0.0
# Temps passé à chercher un abri alors qu'il a quelque chose à faire.
var temps_sans_abri: float = 0.0
var avant_abri: float = 0.0
var point_abri: Vector3
var a_un_point_abri: bool = false
var cible_lien: Node3D = null
var soins_faits: int = 0
var temps_total: float = 0.0
var rayon_lien: MeshInstance3D
var boule: MeshInstance3D
var materiau_boule: StandardMaterial3D
var ailes: Array[MeshInstance3D] = []
# La petite scène de cette flèche a déjà été demandée.
var scene_demandee: bool = false
# Les cercles magiques de la canalisation : sous lui, et sous sa cible (étape 416).
var cercle_lanceur: CercleCanalisation = null
var cercle_cible: CercleCanalisation = null
var cible_du_cercle: Node3D = null


func _agir(delta: float) -> Vector3:
	var r := reglages as AmeliorationTheLover
	temps_etat += delta
	temps_total += delta
	match etat:
		Etat.CANALISE_LIEN:
			if _cible_valide(cible_lien):
				_tourner_vers(cible_lien.global_position - global_position, delta)
			if temps_etat >= r.canalisation_lien:
				_former_le_lien(r)
			return Vector3.ZERO
		Etat.LIEN:
			_entretenir_le_lien(r)
			return _bouger_a_l_abri(delta, r)
		Etat.CANALISE_FLECHE:
			var cible := _ennemi_le_plus_solide()
			if cible != null:
				_tourner_vers(cible.global_position - global_position, delta)
			_marquer_la_cible(cible, COULEUR_OR)
			# Son arc est tendu : le héros a sa petite scène, puis la flèche part.
			if not scene_demandee and cible != null \
					and temps_etat >= r.canalisation_fleche - AVANCE_SCENE:
				scene_demandee = true
				CinematiqueCombinaison.declencher(joueur, r.scene_fleche)
			if temps_etat >= r.canalisation_fleche \
					and not CinematiqueCombinaison.se_prepare(r.scene_fleche):
				_tirer_la_fleche(r)
				_changer_etat(Etat.REPOS)
			return Vector3.ZERO
		Etat.REPOS:
			if temps_etat >= r.repos:
				_changer_etat(Etat.ABRI)
			return _bouger_a_l_abri(delta, r)
	return _chercher_abri(delta, r)


# --- L'abri ----------------------------------------------------------------------------------

# Il va à l'abri ; s'il a quelque chose à faire et qu'il y est (ou qu'il a assez attendu), il agit.
func _chercher_abri(delta: float, r: AmeliorationTheLover) -> Vector3:
	var vitesse := _bouger_a_l_abri(delta, r)
	var action := _choisir_action()
	if action == Etat.ABRI:
		temps_sans_abri = 0.0
		return vitesse
	temps_sans_abri += delta
	if _est_a_l_abri(r) or temps_sans_abri >= r.attente_abri_max:
		_commencer(action)
		return Vector3.ZERO
	return vitesse


func _est_a_l_abri(r: AmeliorationTheLover) -> bool:
	var menace := _ennemi_le_plus_proche()
	return menace == null \
		or menace.global_position.distance_to(global_position) >= r.distance_securite


# Sans ennemi, il suit le héros ; sinon il va au point le plus sûr près du héros.
func _bouger_a_l_abri(delta: float, r: AmeliorationTheLover) -> Vector3:
	var menace := _ennemi_le_plus_proche()
	if menace == null:
		a_un_point_abri = false
		return _suivre_le_joueur(delta)
	avant_abri -= delta
	if avant_abri <= 0.0 or not a_un_point_abri:
		avant_abri = INTERVALLE_ABRI
		point_abri = _point_le_plus_sur(r)
		a_un_point_abri = true
	var vers_abri := point_abri - global_position
	vers_abri.y = 0.0
	if vers_abri.length() < DISTANCE_POINT_ATTEINT:
		_tourner_vers(menace.global_position - global_position, delta)
		return Vector3.ZERO
	_tourner_vers(vers_abri, delta)
	return _direction_vers(point_abri, delta) * VITESSE * ObjetRenfortInvocations.facteur(joueur)


# Parmi des points autour du héros (à 3 et 6 m), celui qui est le plus loin des ennemis.
func _point_le_plus_sur(r: AmeliorationTheLover) -> Vector3:
	var meilleur := global_position
	var meilleure_marge := _marge(global_position)
	if meilleure_marge >= r.distance_securite + 1.0:
		return meilleur
	for rayon in RAYONS_ABRI:
		for i in DIRECTIONS_ABRI:
			var angle := TAU * float(i) / float(DIRECTIONS_ABRI)
			var point := _au_sol(joueur.global_position + Vector3(cos(angle), 0.0, sin(angle)) * rayon)
			var marge := _marge(point)
			if marge > meilleure_marge + 0.5:
				meilleur = point
				meilleure_marge = marge
	return meilleur


# La distance entre « point » et l'ennemi le plus proche de lui.
func _marge(point: Vector3) -> float:
	var plus_petite := INF
	for ennemi in _ennemis_autour(point, 30.0):
		plus_petite = minf(plus_petite, ennemi.global_position.distance_to(point))
	return plus_petite


# --- Choisir et commencer une action ---------------------------------------------------------

# Que faire maintenant ? ABRI = rien (tout le monde va bien et il n'y a pas d'ennemi).
func _choisir_action() -> Etat:
	var heros_plein := SoinAllies.part_de_vie(joueur) >= PLEINE_VIE
	if not heros_plein or not est_en_pleine_forme():
		return Etat.CANALISE_LIEN
	if _ennemi_le_plus_solide() != null:
		return Etat.CANALISE_FLECHE
	var plus_blesse := SoinAllies.le_plus_blesse(joueur, self)
	if plus_blesse != null and SoinAllies.part_de_vie(plus_blesse) < PLEINE_VIE:
		return Etat.CANALISE_LIEN
	return Etat.ABRI


func _commencer(action: Etat) -> void:
	_changer_etat(action)
	var r := reglages as AmeliorationTheLover
	if action == Etat.CANALISE_LIEN:
		cible_lien = SoinAllies.le_plus_blesse(joueur, self)
		_montrer_la_canalisation(COULEUR_LIEN, r.canalisation_lien)
		ChiffreDegats.afficher_texte(self, "Lien d'amour…", _couleur())
		_marquer_la_cible(cible_lien, COULEUR_LIEN)
		_jouer_cale(ANIM_LIEN, MOMENT_LIEN, r.canalisation_lien)
	else:
		scene_demandee = false
		_montrer_la_canalisation(COULEUR_OR, r.canalisation_fleche)
		ChiffreDegats.afficher_texte(self, "Flèche du cataclysme…", COULEUR_OR)
		_marquer_la_cible(_ennemi_le_plus_solide(), COULEUR_OR)
		_jouer_cale(ANIM_TIR, MOMENT_TIR, r.canalisation_fleche)


# Joue une animation de son modèle, accélérée ou ralentie pour que son « moment » (la flèche
# lâchée, la main tendue) tombe à la fin de la canalisation, même si son réglage change.
func _jouer_cale(nom: String, moment: float, canalisation: float) -> void:
	if modele_anime == null or not modele_anime.a_l_animation(nom):
		return
	var longueur := modele_anime.lecteur.get_animation(nom).length
	modele_anime.jouer_action(nom, longueur * canalisation / moment)


func _changer_etat(nouvel_etat: Etat) -> void:
	etat = nouvel_etat
	temps_etat = 0.0
	temps_sans_abri = 0.0
	if etat != Etat.CANALISE_LIEN and etat != Etat.CANALISE_FLECHE:
		boule.visible = false
		CercleCanalisation.enlever(cercle_lanceur)
		CercleCanalisation.enlever(cercle_cible)
		cercle_lanceur = null
		cercle_cible = null
		cible_du_cercle = null


# Le cercle magique sous la cible de la canalisation (il change de place si la cible change).
func _marquer_la_cible(cible: Node3D, couleur: Color) -> void:
	if cible == cible_du_cercle and is_instance_valid(cercle_cible):
		return
	CercleCanalisation.enlever(cercle_cible)
	cible_du_cercle = cible
	cercle_cible = null
	if cible != null and cible != self:
		cercle_cible = CercleCanalisation.poser(cible, Color(couleur, 1.0),
			CercleCanalisation.DIAMETRE_CIBLE, self)


# --- Le Lien d'amour -------------------------------------------------------------------------

func _former_le_lien(r: AmeliorationTheLover) -> void:
	if not _cible_valide(cible_lien):
		cible_lien = SoinAllies.le_plus_blesse(joueur, self)
	if cible_lien == null:
		_changer_etat(Etat.REPOS)
		return
	var ses_statuts := cible_lien.get("statuts") as Statuts
	if ses_statuts != null and r.statut_lien != null:
		ses_statuts.appliquer(r.statut_lien, self, null, 1, r.duree_lien - r.statut_lien.duree)
	soins_faits = 0
	_changer_etat(Etat.LIEN)
	rayon_lien.visible = true
	_placer_le_rayon()
	# Il garde la main tendue vers l'allié lié pendant tout le lien.
	if modele_anime != null and modele_anime.a_l_animation(ANIM_LIEN_TENU):
		var tour := modele_anime.lecteur.get_animation(ANIM_LIEN_TENU).length
		modele_anime.jouer_en_boucle(ANIM_LIEN_TENU, tour, r.duree_lien)


# Un soin chaque seconde (à l'allié lié et à lui), jusqu'à la fin du lien.
func _entretenir_le_lien(r: AmeliorationTheLover) -> void:
	if not _cible_valide(cible_lien):
		_finir_le_lien()
		return
	var soins_voulus := mini(floori(temps_etat), ceili(r.duree_lien))
	while soins_faits < soins_voulus:
		soins_faits += 1
		SoinAllies.soigner(cible_lien, r.soin_par_seconde)
		SoinAllies.soigner(self, r.soin_par_seconde)
	_placer_le_rayon()
	if temps_etat >= r.duree_lien:
		_finir_le_lien()


func _finir_le_lien() -> void:
	var r := reglages as AmeliorationTheLover
	if _cible_valide(cible_lien) and r.statut_lien != null:
		var ses_statuts := cible_lien.get("statuts") as Statuts
		if ses_statuts != null:
			ses_statuts.retirer(r.statut_lien.tag)
	cible_lien = null
	rayon_lien.visible = false
	if modele_anime != null and modele_anime.action == ANIM_LIEN_TENU:
		modele_anime.arreter_action()
	if not est_mort:
		_changer_etat(Etat.REPOS)


# Le lien rose : un cylindre étiré entre sa poitrine et celle de l'allié lié, qui palpite.
func _placer_le_rayon() -> void:
	var depart := global_position + Vector3.UP * HAUTEUR_POITRINE
	var arrivee := cible_lien.global_position + Vector3.UP * HAUTEUR_POITRINE
	var ecart := arrivee - depart
	var longueur := ecart.length()
	if longueur < 0.05:
		rayon_lien.visible = false
		return
	rayon_lien.visible = true
	var axe_y := ecart / longueur
	var autre := Vector3.UP if absf(axe_y.y) < 0.95 else Vector3.RIGHT
	var axe_x := axe_y.cross(autre).normalized()
	var axe_z := axe_x.cross(axe_y)
	var epaisseur := 1.0 + 0.35 * sin(temps_total * 9.0)
	rayon_lien.global_transform = Transform3D(
		Basis(axe_x * epaisseur, axe_y * longueur, axe_z * epaisseur), depart + ecart * 0.5)


func _cible_valide(cible: Node3D) -> bool:
	if not is_instance_valid(cible) or not cible.is_inside_tree():
		return false
	if cible is Joueur:
		return not (cible as Joueur).est_mort
	return not cible.has_method("peut_etre_touche") or bool(cible.call("peut_etre_touche"))


# --- La Flèche du cataclysme -----------------------------------------------------------------

# L'ennemi qui a le plus de PV (null s'il n'y en a pas).
func _ennemi_le_plus_solide() -> Ennemi:
	var meilleur: Ennemi = null
	var plus_de_vie := -1.0
	for ennemi in _ennemis_autour(global_position, 40.0):
		var vie_ennemi := ennemi.points_de_vie.actuels
		if vie_ennemi > plus_de_vie:
			plus_de_vie = vie_ennemi
			meilleur = ennemi
	return meilleur


func _tirer_la_fleche(r: AmeliorationTheLover) -> void:
	var cible := _ennemi_le_plus_solide()
	if cible == null or r.attaque_fleche == null:
		return
	var depart := global_position + Vector3.UP * HAUTEUR_POITRINE
	if modele_anime != null:
		# La flèche part de la pointe de celle de son arc (lui-même regarde vers -Z).
		depart = global_transform * DEPART_FLECHE_MODELE
	# Étape 404 : ses dégâts valent 2 × les PV max du héros (le multiplicateur ramène les
	# dégâts écrits dans l'attaque à ce montant).
	var multiplicateur := _force()
	if r.part_vie_heros_fleche > 0.0 and r.attaque_fleche.degats > 0.0:
		var voulus := joueur.points_de_vie.maximum * r.part_vie_heros_fleche
		multiplicateur *= voulus / r.attaque_fleche.degats
	FlecheCataclysme.tirer(self, cible, r.attaque_fleche, depart, r.longueur_fleche, multiplicateur)
	_faire_payer_le_heros(r)


# Le prix de la flèche (étape 581) : le héros perd la moitié de ses PV. Ce n'est pas un coup reçu
# (ni bouclier, ni « salle parfaite » perdue), et il ne peut pas en mourir.
func _faire_payer_le_heros(r: AmeliorationTheLover) -> void:
	var prix := joueur.points_de_vie.actuels * r.part_vie_perdue
	if prix <= 0.0 or joueur.est_mort:
		return
	joueur.points_de_vie.subir_degats(prix)
	ChiffreDegats.afficher_texte(joueur, "-%d PV" % roundi(prix), COULEUR_COEUR)
	TraitLumineux.tracer(joueur.get_parent(), joueur.global_position + Vector3.UP * HAUTEUR_POITRINE,
		global_position + Vector3.UP * HAUTEUR_POITRINE, COULEUR_COEUR)


# --- Dessin ----------------------------------------------------------------------------------

func _mettre_a_jour_visuel(delta: float) -> void:
	super(delta)
	# Formes simples : il flotte et bat des ailes (son modèle le fait dans ses animations).
	if modele_anime == null:
		pivot.position.y = 0.12 + 0.06 * sin(temps_total * 3.0)
		for i in ailes.size():
			var cote := -1.0 if i == 0 else 1.0
			ailes[i].rotation.y = cote * (0.5 + 0.3 * sin(temps_total * 10.0))
	if boule.visible:
		var r := reglages as AmeliorationTheLover
		var duree := r.canalisation_lien if etat == Etat.CANALISE_LIEN else r.canalisation_fleche
		var avancee := clampf(temps_etat / maxf(duree, 0.01), 0.0, 1.0)
		boule.scale = Vector3.ONE * lerpf(0.3, 1.6, avancee)


func _montrer_la_canalisation(couleur: Color, _duree: float) -> void:
	materiau_boule.albedo_color = Color(couleur, 1.0)
	boule.visible = true
	boule.scale = Vector3.ONE * 0.3
	CercleCanalisation.enlever(cercle_lanceur)
	cercle_lanceur = CercleCanalisation.poser(self, Color(couleur, 1.0), 1.8)


func _construire_corps() -> void:
	var robe := CapsuleMesh.new()
	robe.radius = 0.24
	robe.height = 0.85
	_ajouter_forme(robe, COULEUR_CORPS, Vector3(0.0, 0.55, 0.0))
	var tete := SphereMesh.new()
	tete.radius = 0.19
	tete.height = 0.38
	_ajouter_forme(tete, COULEUR_PEAU, Vector3(0.0, 1.17, 0.0))
	var aureole := TorusMesh.new()
	aureole.inner_radius = 0.12
	aureole.outer_radius = 0.16
	_ajouter_forme(aureole, COULEUR_OR, Vector3(0.0, 1.45, 0.0), true)
	var coeur := SphereMesh.new()
	coeur.radius = 0.07
	coeur.height = 0.14
	_ajouter_forme(coeur, COULEUR_COEUR, Vector3(0.0, 0.8, -0.23), true)
	for cote: float in [-1.0, 1.0]:
		var aile := SphereMesh.new()
		aile.radius = 0.25
		aile.height = 0.5
		var forme := _ajouter_forme(aile, COULEUR_AILES, Vector3(0.2 * cote, 0.9, 0.22))
		forme.scale = Vector3(0.9, 1.0, 0.3)
		ailes.append(forme)


func _construire_effets() -> void:
	# La boule qui grossit pendant une canalisation (le cercle magique au sol : CercleCanalisation).
	var forme_boule := SphereMesh.new()
	forme_boule.radius = 0.12
	forme_boule.height = 0.24
	boule = _ajouter_forme(forme_boule, COULEUR_LIEN, Vector3(0.0, 0.95, -0.4), true)
	materiau_boule = boule.material_override as StandardMaterial3D
	boule.visible = false
	_construire_le_lien()


func _hauteur_barre() -> float:
	return HAUTEUR_BARRE_MODELE if modele_anime != null else HAUTEUR_BARRE


# Le lien rose (caché tant qu'il n'y a pas de lien) : un cylindre posé en « top_level ».
func _construire_le_lien() -> void:
	var forme := CylinderMesh.new()
	forme.top_radius = 0.07
	forme.bottom_radius = 0.07
	forme.height = 1.0
	forme.radial_segments = 8
	forme.rings = 1
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = COULEUR_LIEN
	rayon_lien = MeshInstance3D.new()
	rayon_lien.mesh = forme
	rayon_lien.material_override = materiau
	rayon_lien.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rayon_lien.top_level = true
	rayon_lien.visible = false
	add_child(rayon_lien)
	# Un cœur blanc au milieu du lien, plus fin.
	var forme_coeur := CylinderMesh.new()
	forme_coeur.top_radius = 0.025
	forme_coeur.bottom_radius = 0.025
	forme_coeur.height = 1.0
	forme_coeur.radial_segments = 6
	forme_coeur.rings = 1
	var materiau_coeur := StandardMaterial3D.new()
	materiau_coeur.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_coeur.albedo_color = Color(1.0, 0.95, 0.97)
	var interieur := MeshInstance3D.new()
	interieur.mesh = forme_coeur
	interieur.material_override = materiau_coeur
	interieur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rayon_lien.add_child(interieur)


func _quand_la_salle_change() -> void:
	if etat == Etat.LIEN:
		_finir_le_lien()
	_changer_etat(Etat.ABRI)
	a_un_point_abri = false
	if modele_anime != null:
		modele_anime.arreter_action()


func _avant_de_partir() -> void:
	if etat == Etat.LIEN:
		_finir_le_lien()
	boule.visible = false
	CercleCanalisation.enlever(cercle_lanceur)
	CercleCanalisation.enlever(cercle_cible)
