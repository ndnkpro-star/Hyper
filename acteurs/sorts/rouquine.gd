# rouquine.gd
# Le sort ROUQUINE (feu, étape 288) : une petite fée de feu aux cheveux roux vole près de l'épaule
# du héros pendant « duree » secondes. Toutes les « intervalle_tirs » secondes, elle lance une
# petite boule de feu sur l'ennemi le plus proche (l'attaque du sort : 8 dégâts + Brûlure).
# C'est une INVOCATION : l'Os du compagnon la renforce (dégâts et rythme × 1,2).
# Si le héros est touché (signal Joueur.coup_recu), la fée disparaît. La recharge du sort ne
# démarre qu'à sa disparition (retient_la_recharge).
# Niveau 2 : toutes les « intervalle_champ » secondes, un CHAMP ÉLECTRIQUE autour d'elle
# (attaque_champ : dégâts, charges de foudre en plus et Sonné).
# Niveau 3 : toutes les « intervalle_colonnes » secondes, une COLONNE DE FEU jaillit sous chaque
# ennemi proche du héros (attaque_colonne).
# RELANCE (étape 294) : relancer le sort pendant que la fée est là (s'il reste une utilisation)
# soigne le héros de 10 % de ses PV max, donne 8 s de plus à la fée, 15 % de vitesse d'attaque
# en plus, et un NIVEAU DE FÉE (4 au plus) : ses pouvoirs sont dans PouvoirsRouquine (éclairs,
# gouttes, Métamorphose).
# Dès le niveau de fée 2, de petites SPHÈRES ROUGES tournent autour d'elle (étape 571), et le temps
# qu'il lui reste s'affiche dans un carré, avec les bonus du héros (PresencesInvocations).
class_name Rouquine
extends EffetSort

const SCENE_ECLAT: PackedScene = preload("res://acteurs/effets/sorts/lancer_sort.tscn")
const SCENE_FEU: PackedScene = preload("res://acteurs/effets/sorts/impact_feu.tscn")
# Effets de l'atelier 3D (étape 438, idées 11b et 11c) : la couronne de flammes de la relance
# (autour de la fée : ModeleEffet, recopié en coop par les reflets), son éclat en braises quand
# elle part, et la colonne de feu du niveau 3 (celle de l'Embrasement, haute de 4,5 m).
const FICHIER_COURONNE: String = "res://modeles/effets/sorts/couronne_rouquine.glb"
const SCENE_ECLAT_FEE: PackedScene = preload("res://acteurs/effets/sorts/eclat_rouquine.tscn")
const SCENE_COLONNE: PackedScene = preload(
	"res://acteurs/effets/sorts/colonne_embrasement.tscn")
## La colonne de l'atelier : 1 m de haut et 0,8 m de large dans son fichier.
const LARGEUR_COLONNE_ATELIER: float = 1.4
const COULEUR: Color = Color(1.0, 0.5, 0.15)
const COULEUR_CORPS: Color = Color(1.0, 0.85, 0.55)
const COULEUR_CHEVEUX: Color = Color(1.0, 0.32, 0.08)
const COULEUR_AILES: Color = Color(1.0, 0.78, 0.4, 0.5)
const COULEUR_CHAMP: Color = Color(0.7, 0.6, 1.0)
const COULEUR_COLONNE: Color = Color(1.0, 0.4, 0.1, 0.7)
const COULEUR_COEUR_COLONNE: Color = Color(1.0, 0.85, 0.4, 0.85)
## Place de la fée par rapport aux pieds du héros (à droite de son épaule, vue de la caméra).
const DECALAGE: Vector3 = Vector3(0.75, 1.75, 0.3)
## Plus c'est grand, plus vite elle rattrape sa place.
const SOUPLESSE: float = 6.0
## Portée (m) de ses tirs.
const PORTEE_TIRS: float = 11.0
## Taille de ses boules de feu (× la boule de feu ordinaire ; 0,45 avant l'étape 291).
const TAILLE_BOULES: float = 0.3
## Taille (× la normale) des particules de leur traînée (étape 291 : des tirs plus fins).
const TAILLE_TRAINEE: float = 0.4
## Taille (m) de l'éclat de feu à l'impact (2,5 pour une vraie boule de feu).
const TAILLE_IMPACT: float = 0.8
## Hauteur (m) visée au-dessus des pieds de l'ennemi.
const HAUTEUR_CIBLE: float = 0.9
## Temps (s) avant son premier tir.
const PREMIER_TIR: float = 0.4
## Colonne de feu : hauteur (m), rayon (m), durée (s) de son dessin.
const HAUTEUR_COLONNE: float = 4.5
const RAYON_COLONNE: float = 0.7
const DUREE_COLONNE: float = 0.8
## Durée (s) du dessin d'un champ électrique (l'anneau qui s'ouvre).
const DUREE_CHAMP: float = 0.45
## Petits éclairs dessinés autour d'elle à chaque champ.
const ECLAIRS_CHAMP: int = 7
## Relance : secondes en plus, part des PV max rendus, vitesse d'attaque en plus, niveau max.
const DUREE_EN_PLUS: float = 8.0
const PART_SOIN: float = 0.1
const VITESSE_EN_PLUS: float = 0.15
const NIVEAU_MAX: int = 4
## La fée grandit un peu à chaque niveau (× 1 + ce nombre par niveau au-dessus du 1er).
const GRANDIR_PAR_NIVEAU: float = 0.12
## Les petites sphères rouges (dès le niveau de fée 2) : nombre, couleur, rayon (m), distance (m) à
## la fée, tours par seconde, et de combien (m) elles montent et descendent en tournant.
const SPHERES: int = 5
const COULEUR_SPHERES: Color = Color(1.0, 0.1, 0.08)
const RAYON_SPHERES: float = 0.075
const DISTANCE_SPHERES: float = 0.52
const TOURS_SPHERES: float = 0.55
const VAGUE_SPHERES: float = 0.12
## Marge (s) pour qu'un champ prévu pile à la fin parte quand même (calculs arrondis).
const TOLERANCE: float = 0.02

## Temps (s) pendant lequel la fée reste.
@export var duree: float = 8.0
## Temps (s) entre deux boules de feu.
@export var intervalle_tirs: float = 1.0
## Niveau 2 : temps (s) entre deux champs électriques (0 = pas de champ).
@export var intervalle_champ: float = 0.0
## Rayon (m) du champ électrique, autour de la fée.
@export var rayon_champ: float = 4.0
## Les coups du champ électrique (dégâts, foudre, cumuls en plus, Sonné).
@export var attaque_champ: Attaque
## Niveau 3 : temps (s) entre deux salves de colonnes de feu (0 = pas de colonnes).
@export var intervalle_colonnes: float = 0.0
## Les colonnes jaillissent sous les ennemis à moins de ce rayon (m) du héros.
@export var rayon_colonnes: float = 6.0
## Les coups des colonnes de feu.
@export var attaque_colonne: Attaque

var temps: float = 0.0
var avant_tir: float = PREMIER_TIR
# Temps (s) avant le prochain champ électrique, et avant les prochaines colonnes de feu.
var avant_champ: float = 0.0
var avant_colonnes: float = 0.0
# Force des invocations (Os du compagnon : 1,2) : × les dégâts et le rythme des tirs.
var renfort: float = 1.0
# Niveau de fée (1 à 4) : +1 à chaque relance du sort pendant qu'elle est là.
var niveau_fee: int = 1
# Vitesse d'attaque de la fée : +15 % à chaque relance.
var vitesse: float = 1.0
# Ses pouvoirs des niveaux 2, 3 et 4 (éclairs, gouttes, Métamorphose).
var pouvoirs: PouvoirsRouquine = null
# Vrai quand la fée est partie (fin du temps ou héros touché) : l'effet ne reste que le temps
# de finir ses dessins (colonnes, champ), et la recharge du sort démarre.
var fee_partie: bool = false
# Les dessins de la fée (sous « fee ») : corps, cheveux, ailes, halo.
var fee: Node3D = null
var ailes: Array[Node3D] = []
var halo: MeshInstance3D = null
# Les dessins qui durent un peu (anneaux des champs, colonnes) : [dessin, âge, durée, sorte].
var dessins: Array = []
var couronne: ModeleEffet = null
var spheres: Array[MeshInstance3D] = []
# Le temps (s) qu'il lui restait à son arrivée, puis à sa dernière relance (le carré « plein »).
var temps_plein: float = 0.0


func commencer() -> void:
	renfort = ObjetRenfortInvocations.facteur(joueur)
	temps_plein = duree
	avant_champ = intervalle_champ
	avant_colonnes = intervalle_colonnes
	pouvoirs = PouvoirsRouquine.new()
	global_position = _place_voulue()
	_dessiner()
	joueur.coup_recu.connect(_quand_le_heros_est_touche)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), global_position, 0.8, COULEUR)


# La recharge du sort attend que la fée soit partie.
func retient_la_recharge() -> bool:
	return not fee_partie


# Tant que la fée est là et qu'il reste une utilisation du sort, le bouton du sort la RELANCE.
func prend_le_bouton() -> bool:
	return not fee_partie and lanceur != null and lanceur.charges > 0 \
		and lanceur.a_assez_d_energie()


func bouton_sort() -> void:
	if fee_partie or lanceur == null or lanceur.charges <= 0:
		return
	if joueur.est_mort or joueur.statuts.est_immobilise() or joueur.projection != null:
		return
	lanceur.depenser_une_utilisation()
	_relancer()


# Le temps (s) pendant lequel la fée va encore rester (0 : partie). Affiché par StatutsHeros.
func temps_restant() -> float:
	return 0.0 if fee_partie else maxf(duree - temps, 0.0)


# RELANCE : soin, temps en plus, vitesse en plus et un niveau de fée.
func _relancer() -> void:
	duree += DUREE_EN_PLUS
	temps_plein = temps_restant()
	vitesse += VITESSE_EN_PLUS
	var rendu := joueur.soigner(joueur.points_de_vie.maximum * PART_SOIN)
	if rendu > 0.0:
		ChiffreDegats.afficher_texte(joueur, "+%d PV" % roundi(rendu), LanceurSort.COULEUR_SOIN)
	var texte := "+%d s" % roundi(DUREE_EN_PLUS)
	if niveau_fee < NIVEAU_MAX:
		niveau_fee += 1
		texte = "Rouquine niv. %d !" % niveau_fee
	ChiffreDegats.afficher_texte(self, texte, COULEUR)
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), global_position, 1.0, COULEUR)
	for sphere in spheres:
		sphere.visible = niveau_fee >= 2
	if is_instance_valid(fee):
		fee.scale = Vector3.ONE * (1.0 + GRANDIR_PAR_NIVEAU * (niveau_fee - 1))
		# La couronne de flammes fait deux tours autour d'elle.
		if couronne == null:
			couronne = ModeleEffet.creer(fee, FICHIER_COURONNE)
		if couronne != null:
			couronne.jouer("Couronne")


# Le rythme de ses attaques : Os du compagnon × la vitesse gagnée par les relances.
func _rythme() -> float:
	return renfort * vitesse


func _physics_process(delta: float) -> void:
	_animer_les_dessins(delta)
	if fee_partie:
		if dessins.is_empty():
			queue_free()
		return
	if not is_instance_valid(joueur) or joueur.est_mort:
		_partir()
		return
	temps += delta
	_suivre_le_heros(delta)
	var pas := delta * _rythme()
	avant_tir -= pas
	if avant_tir <= 0.0:
		avant_tir += intervalle_tirs
		_tirer()
	# Les champs et les colonnes, jusqu'à la fin comprise (ex. au niveau 3 : à 8 s et à 16 s).
	if intervalle_champ > 0.0:
		avant_champ -= pas
		if avant_champ <= TOLERANCE:
			avant_champ += intervalle_champ
			_champ_electrique()
	if intervalle_colonnes > 0.0:
		avant_colonnes -= pas
		if avant_colonnes <= TOLERANCE:
			avant_colonnes += intervalle_colonnes
			_colonnes_de_feu()
	pouvoirs.mettre_a_jour(self, pas)
	if temps >= duree:
		_partir()


# Là où la fée veut être : à côté de l'épaule du héros, avec un petit balancement.
func _place_voulue() -> Vector3:
	var balancement := Vector3(cos(temps * 1.7) * 0.15, sin(temps * 2.6) * 0.12, 0.0)
	return joueur.global_position + DECALAGE + balancement


func _suivre_le_heros(delta: float) -> void:
	var voulu := _place_voulue()
	global_position = global_position.lerp(voulu, clampf(SOUPLESSE * delta, 0.0, 1.0))


# Le héros est touché : la fée disparaît (dans une petite gerbe d'étincelles).
func _quand_le_heros_est_touche(_coup: Coup) -> void:
	_partir()


func _partir() -> void:
	if fee_partie:
		return
	fee_partie = true
	if is_instance_valid(joueur) and joueur.coup_recu.is_connected(_quand_le_heros_est_touche):
		joueur.coup_recu.disconnect(_quand_le_heros_est_touche)
	if is_instance_valid(fee):
		fee.visible = false
	# Elle éclate en braises (ou, sans le fichier, une petite gerbe d'étincelles).
	var eclat := EffetAtelier.poser(SCENE_ECLAT_FEE, lieu_des_effets(), global_position)
	if eclat != null and eclat.modele != null:
		return
	if eclat != null:
		eclat.queue_free()
	EffetPonctuel.creer(SCENE_ECLAT, lieu_des_effets(), global_position, 0.8, COULEUR)


func _exit_tree() -> void:
	if is_instance_valid(joueur) and joueur.coup_recu.is_connected(_quand_le_heros_est_touche):
		joueur.coup_recu.disconnect(_quand_le_heros_est_touche)
	super()


# L'ennemi qu'on peut toucher le plus proche de la fée (à moins de PORTEE_TIRS m), ou null.
func _cible_la_plus_proche() -> Ennemi:
	var meilleur: Ennemi = null
	var meilleure_distance := PORTEE_TIRS
	for ennemi in ennemis_autour(global_position, PORTEE_TIRS):
		var distance := global_position.distance_to(ennemi.global_position)
		if distance < meilleure_distance:
			meilleure_distance = distance
			meilleur = ennemi
	return meilleur


# Une petite boule de feu (l'attaque du sort) vers l'ennemi le plus proche.
func _tirer() -> void:
	var attaque := sort.attaque
	if attaque == null or attaque.scene_projectile == null:
		return
	var cible := _cible_la_plus_proche()
	if cible == null:
		# Personne à portée : elle tirera dès qu'un ennemi approche.
		avant_tir = minf(avant_tir, 0.1)
		return
	var vers := cible.global_position + Vector3.UP * HAUTEUR_CIBLE - global_position
	var projectile := attaque.scene_projectile.instantiate() as Projectile
	projectile.attaque = attaque
	projectile.source = joueur
	projectile.direction = vers.normalized()
	projectile.groupe_cibles = &"ennemis"
	projectile.par_sort = true
	projectile.multiplicateur_degats = multiplicateur * renfort
	projectile.portee_imposee = vers.length() + 1.5
	projectile.scale = Vector3.ONE * TAILLE_BOULES
	projectile.taille_impact = TAILLE_IMPACT
	# La traînée ne suit pas la taille du tir : on affine ses particules à la main.
	var trainee := projectile.get_node_or_null("Trainee") as CPUParticles3D
	if trainee != null:
		trainee.scale_amount_min *= TAILLE_TRAINEE
		trainee.scale_amount_max *= TAILLE_TRAINEE
		trainee.emission_sphere_radius *= TAILLE_BOULES
	lieu_des_effets().add_child(projectile)
	projectile.global_position = global_position
	projectile.reset_physics_interpolation()
	# Elle se tourne vers sa cible.
	if is_instance_valid(fee) and Vector2(vers.x, vers.z).length() > 0.1:
		fee.rotation.y = atan2(-vers.x, -vers.z)


# NIVEAU 2 : un champ électrique tout autour de la fée (au sol, sous elle).
func _champ_electrique() -> void:
	if attaque_champ == null:
		return
	var centre := Vector3(global_position.x, joueur.global_position.y, global_position.z)
	for ennemi in ennemis_autour(centre, rayon_champ):
		frapper_ennemi(ennemi, attaque_champ, centre, attaque_champ.degats * renfort)
	var lieu := lieu_des_effets()
	DisqueExplosion.afficher(lieu, centre, rayon_champ, COULEUR_CHAMP)
	for i in ECLAIRS_CHAMP:
		var angle := TAU * i / float(ECLAIRS_CHAMP) + randf() * 0.5
		var bout := centre + Vector3(cos(angle), 0.0, sin(angle)) * rayon_champ * randf_range(0.6, 1.0)
		TraitLumineux.petit_eclair(lieu, global_position, bout + Vector3.UP * 0.2, COULEUR_CHAMP)
	_ajouter_anneau(centre)


# NIVEAU 3 : une colonne de feu sous chaque ennemi proche du héros.
func _colonnes_de_feu() -> void:
	if attaque_colonne == null:
		return
	var touches := ennemis_autour(joueur.global_position, rayon_colonnes)
	for ennemi in touches:
		var pied := ennemi.global_position
		frapper_ennemi(ennemi, attaque_colonne, pied, attaque_colonne.degats * renfort)
		_ajouter_colonne(pied)
		EffetPonctuel.creer(SCENE_FEU, lieu_des_effets(), pied, 1.2)
	if not touches.is_empty():
		Ressenti.quand_explosion()


# Les dessins de la fée : un petit corps lumineux, une chevelure rousse (deux boules derrière la
# tête), deux paires d'ailes transparentes qui battent, et un halo de chaleur.
func _dessiner() -> void:
	fee = Node3D.new()
	add_child(fee)
	var halo_forme := SphereMesh.new()
	halo_forme.radius = 0.32
	halo_forme.height = 0.64
	halo = ajouter_forme(halo_forme, Color(COULEUR, 0.22), fee)
	ajouter_forme(_boule(0.09), COULEUR_CORPS, fee).position = Vector3(0.0, -0.08, 0.0)
	ajouter_forme(_boule(0.08), COULEUR_CORPS, fee).position = Vector3(0.0, 0.08, 0.0)
	var cheveux := ajouter_forme(_boule(0.1), COULEUR_CHEVEUX, fee)
	cheveux.position = Vector3(0.0, 0.12, 0.05)
	var meche := ajouter_forme(_boule(0.07), COULEUR_CHEVEUX, fee)
	meche.position = Vector3(0.0, 0.02, 0.12)
	for cote: float in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.05 * cote, 0.0, 0.04)
		fee.add_child(pivot)
		var aile_haute := ajouter_forme(_boule(0.16), COULEUR_AILES, pivot)
		aile_haute.scale = Vector3(1.0, 0.75, 0.12)
		aile_haute.position = Vector3(0.14 * cote, 0.08, 0.0)
		var aile_basse := ajouter_forme(_boule(0.1), COULEUR_AILES, pivot)
		aile_basse.scale = Vector3(1.0, 0.75, 0.12)
		aile_basse.position = Vector3(0.1 * cote, -0.1, 0.0)
		pivot.set_meta(&"cote", cote)
		ailes.append(pivot)
	# Les sphères rouges sont là dès le début, cachées : les coéquipiers en ligne les ont aussi.
	var forme_sphere := _boule(RAYON_SPHERES)
	for i in SPHERES:
		var sphere := ajouter_forme(forme_sphere, COULEUR_SPHERES, fee)
		sphere.visible = false
		spheres.append(sphere)


# Elles tournent autour de la fée en ondulant (chacune à son tour).
func _faire_tourner_les_spheres() -> void:
	if niveau_fee < 2:
		return
	for i in spheres.size():
		var angle := TAU * (temps * TOURS_SPHERES + i / float(spheres.size()))
		spheres[i].position = Vector3(
			cos(angle) * DISTANCE_SPHERES,
			sin(angle * 2.0 + temps * 2.0) * VAGUE_SPHERES,
			sin(angle) * DISTANCE_SPHERES
		)


func _boule(rayon: float) -> SphereMesh:
	var forme := SphereMesh.new()
	forme.radius = rayon
	forme.height = rayon * 2.0
	forme.radial_segments = 12
	forme.rings = 6
	return forme


# L'anneau violet du champ électrique, qui s'ouvre jusqu'à son rayon.
func _ajouter_anneau(centre: Vector3) -> void:
	var forme := TorusMesh.new()
	forme.inner_radius = rayon_champ - 0.2
	forme.outer_radius = rayon_champ
	forme.rings = 40
	forme.ring_segments = 6
	var anneau := ajouter_forme(forme, Color(COULEUR_CHAMP, 0.8))
	anneau.top_level = true
	anneau.global_position = centre + Vector3.UP * 0.15
	dessins.append([anneau, 0.0, DUREE_CHAMP, &"anneau"])


# Une colonne de feu qui jaillit puis s'efface : celle de l'atelier, ou sinon un grand cylindre
# orange et son cœur jaune.
func _ajouter_colonne(pied: Vector3) -> void:
	var flammes := EffetAtelier.poser(SCENE_COLONNE, lieu_des_effets(), pied)
	if flammes != null and flammes.modele != null:
		flammes.basis = Basis.from_scale(
			Vector3(LARGEUR_COLONNE_ATELIER, HAUTEUR_COLONNE, LARGEUR_COLONNE_ATELIER))
		return
	if flammes != null:
		flammes.queue_free()
	var colonne := Node3D.new()
	colonne.top_level = true
	add_child(colonne)
	colonne.global_position = Vector3(pied.x, pied.y, pied.z)
	var forme := CylinderMesh.new()
	forme.top_radius = RAYON_COLONNE * 0.7
	forme.bottom_radius = RAYON_COLONNE
	forme.height = HAUTEUR_COLONNE
	ajouter_forme(forme, COULEUR_COLONNE, colonne).position = Vector3.UP * HAUTEUR_COLONNE * 0.5
	var coeur := CylinderMesh.new()
	coeur.top_radius = RAYON_COLONNE * 0.3
	coeur.bottom_radius = RAYON_COLONNE * 0.45
	coeur.height = HAUTEUR_COLONNE * 1.05
	ajouter_forme(coeur, COULEUR_COEUR_COLONNE, colonne).position = Vector3.UP * HAUTEUR_COLONNE * 0.52
	colonne.scale = Vector3(1.0, 0.1, 1.0)
	dessins.append([colonne, 0.0, DUREE_COLONNE, &"colonne"])


func _animer_les_dessins(delta: float) -> void:
	if is_instance_valid(fee) and fee.visible:
		var battement := sin(temps * 28.0) * 0.6
		for pivot in ailes:
			pivot.rotation.y = battement * float(pivot.get_meta(&"cote"))
		if is_instance_valid(halo):
			var pouls := 1.0 + 0.12 * sin(temps * 7.0)
			halo.scale = Vector3.ONE * pouls
		_faire_tourner_les_spheres()
	var restants: Array = []
	for dessin in dessins:
		var noeud := dessin[0] as Node3D
		if not is_instance_valid(noeud):
			continue
		dessin[1] = float(dessin[1]) + delta
		var avancee := clampf(float(dessin[1]) / float(dessin[2]), 0.0, 1.0)
		if avancee >= 1.0:
			noeud.queue_free()
			continue
		if dessin[3] == &"anneau":
			var taille := lerpf(0.3, 1.0, sqrt(avancee))
			noeud.scale = Vector3(taille, 1.0, taille)
		else:
			# La colonne jaillit vite, reste un instant, puis s'amincit en disparaissant.
			var hauteur := clampf(avancee / 0.2, 0.1, 1.0)
			var largeur := 1.0 if avancee < 0.5 else lerpf(1.0, 0.05, (avancee - 0.5) / 0.5)
			noeud.scale = Vector3(largeur, hauteur, largeur)
		restants.append(dessin)
	dessins = restants
