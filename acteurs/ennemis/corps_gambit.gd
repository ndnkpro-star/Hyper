# corps_gambit.gd
# LE CORPS DE GAMBIT (étape 527) : une boîte d'échecs qui s'ouvre comme une gueule. Ce fichier est
# l'IMAGE du boss ; ses règles sont dans Gambit. Il ne décide de rien : il lit l'état du boss et le
# montre. Le modèle de l'atelier 3D (FICHIER) n'a aucune animation : c'est ici qu'elle respire,
# s'écrase avant de bondir, s'étire en l'air, claque des dents, tire la langue, bâille...
# - Fermée, ses yeux, sa langue et le Roi avalé sont cachés (ils traverseraient le couvercle) ;
#   de temps en temps elle s'entrouvre et ses yeux brillent dans la fente.
# - Son ENTRÉE : une simple boîte tombe du ciel. Un silence. Puis elle s'ouvre, et elle a des yeux.
# - Sa FIN : elle s'ouvre tout à plat, et le Roi blanc en saute, libre.
# - Elle devient transparente quand elle cache le héros.
# Dans ces formes l'avant (la gueule) est vers +Z, et l'origine est à la charnière.
class_name CorpsGambit
extends Node3D

const FICHIER: String = "res://modeles/creatures/gambit.glb"
const TEXTURE: String = "res://modeles/creatures/gambit_texture.png"
## La charnière, quand la boîte est debout sur ses pattes (m).
const CHARNIERE := Vector3(0.0, 2.1, -2.05)
const PLACE_ROI := Vector3(0.0, -0.44, 1.35)
const PLACE_LANGUE := Vector3(0.0, -0.28, 2.35)
const PLACES_PATTES: Array[Vector3] = [Vector3(3.1, -1.1, 3.3), Vector3(-3.1, -1.1, 3.3),
	Vector3(3.1, -1.1, 0.5), Vector3(-3.1, -1.1, 0.5)]
const ANGLES_PATTES: Array[float] = [20.0, -20.0, 35.0, -35.0]
## La langue : le nombre d'os, la longueur d'un os (m).
const OS_LANGUE: int = 10
const LONGUEUR_OS: float = 0.8
## Grande ouverte, et à plat comme un livre (rad).
const OUVERTURE: float = deg_to_rad(105.0)
const A_PLAT: float = deg_to_rad(180.0)
## En dessous, ce qu'elle a dans la gueule est caché.
const FENTE: float = deg_to_rad(2.0)
const GUEULE_VISIBLE: float = deg_to_rad(32.0)
const HAUTEUR_MILIEU: float = 2.0
## Son entrée (s) : elle touche le sol, puis elle ouvre la gueule.
const DUREE_CHUTE: float = 1.2
const DEBUT_REVEIL: float = 2.1
const HAUTEUR_DU_CIEL: float = 26.0
const DUREE_MORT: float = 2.3
## Elle cache le héros s'il est dans cette bande derrière elle (m, vu depuis la caméra).
const CACHE_AU_NORD: float = 5.4
const CACHE_AU_SUD: float = 1.6
const CACHE_DE_COTE: float = 4.3
const OPACITE_CACHE: float = 0.4
const YEUX := Color(1.0, 0.78, 0.25)
const YEUX_EN_COLERE := Color(1.0, 0.2, 0.1)

var gambit: Gambit = null

var dessin := Node3D.new()
var boite: Node3D = null
var haut: MeshInstance3D = null
var yeux: MeshInstance3D = null
var roi: MeshInstance3D = null
var pattes: Array[MeshInstance3D] = []
var langue: Node3D = null
var squelette: Skeleton3D = null
var ombre := MeshInstance3D.new()
var matiere_ombre: StandardMaterial3D = null
var solides: Array[MeshInstance3D] = []
var materiau_yeux := StandardMaterial3D.new()
var materiau_transparent: StandardMaterial3D = null
var transparent: bool = false
var temps: float = 0.0
var temps_entree: float = 0.0
var temps_mort: float = 0.0
var est_tombee_du_ciel: bool = false
var s_est_ouverte: bool = false
# Ce qu'on voit, et qui rejoint doucement ce qu'il faut : l'angle de la gueule, l'abaissement (m),
# le tangage (rad : + = elle pique du nez), l'avancée (m), l'écrasement (+ = aplatie).
var ouverture: float = 0.0
var abaissement: float = 0.0
var tangage: float = 0.0
var avance: float = 0.0
var ecrasement: float = 0.0
var vitesse_ecrasement: float = 0.0
# La langue : sa longueur (0 à 1) et de combien elle pend (rad par os).
var etendue: float = 0.0
var pendante: float = 0.0
# Des secousses qui s'éteignent (1 → 0) : la boîte entière, et le Roi.
var secousse: float = 0.0
var secousse_roi: float = 0.0


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# (Elle bouge aussi pendant sa scène de colère, quand le reste du jeu est figé.)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Le corps simple de tous les ennemis ne se voit pas : il sert à ReactionCoup (l'écrasement et
	# le tremblement, qu'on recopie) et aux étincelles (le milieu de sa boîte).
	gambit.corps.mesh = FormesVeuve.repere(HAUTEUR_MILIEU)
	gambit.corps.visible = false
	gambit.materiau.albedo_texture = load(TEXTURE) as Texture2D
	materiau_yeux.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_yeux.albedo_color = YEUX
	materiau_transparent = gambit.materiau.duplicate() as StandardMaterial3D
	materiau_transparent.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	materiau_transparent.next_pass = null
	materiau_transparent.albedo_color.a = OPACITE_CACHE
	GardeMateriaux.garder(materiau_transparent)
	add_child(dessin)
	_monter_la_boite()
	_poser_l_ombre()


func _process(delta: float) -> void:
	if get_tree().paused and not ColereBoss.en_cours:
		return
	temps += delta
	secousse = maxf(secousse - delta * 3.0, 0.0)
	secousse_roi = maxf(secousse_roi - delta * 2.5, 0.0)
	var boss := gambit.get_global_transform_interpolated()
	var a_plat := Transform3D(boss.basis.orthonormalized() * Basis(Vector3.UP, PI), boss.origin)
	var taille := Vector3.ONE
	var hauteur := gambit.hauteur
	if gambit.etat == Ennemi.Etat.MORT:
		temps_mort += delta
		_mourir_en_scene(delta)
		taille = Vector3.ONE * clampf(gambit.corps.scale.y, 0.01, 1.0)
	elif gambit.temps_apparition > 0.0:
		temps_entree += delta
		hauteur = _entrer(delta)
	else:
		_se_tenir(delta)
		taille = gambit.corps.scale
	# Le ressort de son corps : elle s'aplatit, puis reprend sa forme en rebondissant un peu.
	vitesse_ecrasement += (-ecrasement * 210.0 - vitesse_ecrasement * 15.0) * delta
	ecrasement = clampf(ecrasement + vitesse_ecrasement * delta, -0.35, 0.45)
	taille *= Vector3(1.0 + ecrasement * 0.45, 1.0 - ecrasement, 1.0 + ecrasement * 0.45)
	var tremble := Vector3(sin(temps * 71.0), 0.0, cos(temps * 63.0)) * 0.07 * secousse
	var decalage := gambit.corps.position + tremble + Vector3(0.0, hauteur, 0.0)
	dessin.global_transform = Transform3D(a_plat.basis * Basis.from_scale(taille),
		a_plat.origin + decalage + a_plat.basis.z * avance)
	_montrer_la_boite()
	_montrer_l_ombre(boss.origin, hauteur)
	_devenir_transparente()


# --- Ce que le boss demande ---------------------------------------------------------------

func quand_elle_s_ouvre() -> void:
	vitesse_ecrasement -= 2.2


func quand_elle_se_ferme() -> void:
	vitesse_ecrasement += 2.6
	secousse = 0.6


## Un choc sur le bois (1 = elle retombe de tout son poids).
func sonner(force: float) -> void:
	secousse = maxf(secousse, force)
	vitesse_ecrasement += 7.0 * force


func secouer_le_roi() -> void:
	secousse_roi = 1.0


## Le milieu de la boîte, dans le monde.
func milieu() -> Vector3:
	return dessin.global_transform * Vector3(0.0, HAUTEUR_MILIEU, 0.0)


func place_de_la_bouche() -> Vector3:
	return dessin.global_transform * Vector3(0.0, 2.2, 1.4)


## Le point que la caméra regarde (il ne tombe pas du ciel avec elle).
func point_a_filmer() -> Vector3:
	return gambit.global_position + Vector3.UP * HAUTEUR_MILIEU


func bout_de_la_langue() -> Vector3:
	if squelette == null:
		return place_de_la_bouche()
	var bout := squelette.get_bone_global_pose(squelette.get_bone_count() - 1)
	return squelette.global_transform * (bout * Vector3(0.0, 0.0, LONGUEUR_OS * 0.5))


## Le flash blanc quand elle est touchée (null = rien).
func voiler(voile: Material) -> void:
	if solides.is_empty() or solides[0].material_overlay == voile:
		return
	for forme in solides:
		forme.material_overlay = voile


func se_mettre_en_colere() -> void:
	materiau_yeux.albedo_color = YEUX_EN_COLERE
	secousse = 1.0
	vitesse_ecrasement -= 6.0


# --- Ses poses ----------------------------------------------------------------------------

# Ce que son corps doit faire en ce moment (tout y va en douceur, sauf ce qui claque).
func _se_tenir(delta: float) -> void:
	var angle := 0.0
	var bas := 0.05 * sin(temps * 2.4)
	var penche := 0.0
	var devant := 0.0
	var longueur := 0.0
	var pend := 0.0
	var vif := 9.0
	if gambit.ouverte:
		# La gueule ouverte, la langue qui pend : elle halète.
		angle = OUVERTURE + 0.07 * sin(temps * 5.0)
		longueur = 0.32 + 0.03 * sin(temps * 5.0)
		pend = 0.42
	else:
		# Fermée, elle s'entrouvre de temps en temps : ses yeux brillent dans la fente.
		angle = maxf(sin(temps * 1.9) - 0.35, 0.0) * 0.16
	var elan := 0.0
	var parti := gambit.etat == Ennemi.Etat.ACTIVE
	if gambit.etat == Ennemi.Etat.PREPARATION:
		elan = clampf(gambit.temps_dans_etat
			/ maxf(gambit.attaque_en_cours.duree_preparation, 0.01), 0.001, 1.0)
	if gambit.est_tombee():
		# Sonnée : affalée, la langue par terre.
		angle = OUVERTURE * 1.2 + 0.05 * sin(temps * 3.0)
		bas = 0.8
		penche = 0.05 * sin(temps * 3.7)
		longueur = 0.5
		pend = 0.3
	else:
		match gambit.geste:
			Gambit.Geste.BOND:
				angle = 0.0
				# Elle se ramasse en tremblant, bondit le nez en l'air, et retombe le nez en avant.
				if elan > 0.0:
					bas = 0.75 * smoothstep(0.0, 0.75, elan)
					secousse = maxf(secousse, 0.5 * elan)
				elif parti:
					var part := gambit.temps_dans_etat / maxf(gambit.attaque_bond.duree_active, 0.01)
					bas = -0.15
					penche = lerpf(-0.42, 0.3, clampf(part, 0.0, 1.0))
					vif = 20.0
			Gambit.Geste.LANGUE:
				if elan > 0.0:
					penche = -0.2 * elan
					bas = 0.35 * elan
					longueur = lerpf(0.32, 0.12, elan)
					pend = lerpf(0.42, -0.1, elan)
				elif parti or (gambit.bouche_pleine and gambit.temps_dans_etat < 0.12):
					longueur = _part_de_langue(gambit.longueur_langue)
					pend = 0.02
					penche = 0.13
					vif = 34.0
				elif is_instance_valid(gambit.pion_attrape):
					longueur = 0.2
					pend = 0.02
					vif = 7.0
				else:
					# Ratée : la langue traîne par terre devant elle.
					longueur = 0.72
					pend = 0.12
					penche = 0.08
					vif = 5.0
			Gambit.Geste.MORSURE:
				if elan > 0.0:
					angle = OUVERTURE * 1.08
					penche = -0.24 * elan
					devant = -0.5 * elan
					longueur = 0.1
				else:
					angle = 0.0
					penche = 0.16 if parti else 0.0
					devant = 1.3 if parti else 0.0
					vif = 30.0 if parti else 7.0
			Gambit.Geste.CRACHAT:
				longueur = 0.06
				pend = 0.0
				if elan > 0.0:
					# Elle prend son élan, les joues pleines...
					angle = lerpf(OUVERTURE, 0.12, smoothstep(0.0, 0.5, elan))
					penche = -0.3 * elan
					secousse = maxf(secousse, 0.4 * elan)
				else:
					angle = OUVERTURE * 1.05
					penche = 0.22 if parti else 0.0
					vif = 26.0
			Gambit.Geste.LIVRE:
				if elan > 0.0:
					angle = lerpf(OUVERTURE, A_PLAT, smoothstep(0.35, 1.0, elan))
				else:
					angle = A_PLAT
				bas = 0.95 * (elan if elan > 0.0 else 1.0)
				longueur = 0.3
				pend = 0.25
	if ColereBoss.en_cours:
		angle = OUVERTURE * 1.18 + 0.06 * sin(temps * 38.0)
		penche = -0.3
		bas = -0.2
		longueur = 0.55
		pend = 0.05 + 0.1 * sin(temps * 9.0)
		vif = 12.0
	_aller_vers(delta, vif, angle, bas, penche, devant)
	etendue = lerpf(etendue, longueur, 1.0 - exp(-vif * 1.2 * delta))
	pendante = lerpf(pendante, pend, 1.0 - exp(-vif * delta))


func _aller_vers(delta: float, vif: float, angle: float, bas: float, penche: float,
		devant: float) -> void:
	var poids := 1.0 - exp(-vif * delta)
	# La gueule claque plus vite qu'elle ne s'ouvre.
	var poids_gueule := 1.0 - exp(-(vif * 1.9 if angle < ouverture else vif * 1.2) * delta)
	ouverture = lerpf(ouverture, angle, poids_gueule)
	abaissement = lerpf(abaissement, bas, poids)
	tangage = lerpf(tangage, penche, poids)
	avance = lerpf(avance, devant, poids)


# La part de sa langue (0 à 1) pour atteindre cette distance (m), depuis le milieu du boss.
func _part_de_langue(distance: float) -> float:
	var racine := CHARNIERE.z + PLACE_LANGUE.z
	return clampf((distance - racine) / (OS_LANGUE * LONGUEUR_OS), 0.1, 1.05)


# --- Son entrée, sa fin -------------------------------------------------------------------

# Elle tombe du ciel, fermée : une simple boîte de jeu. Un silence. Puis elle ouvre la gueule.
func _entrer(delta: float) -> float:
	if not est_tombee_du_ciel:
		var part := clampf(temps_entree / DUREE_CHUTE, 0.0, 1.0)
		if part >= 1.0:
			est_tombee_du_ciel = true
			sonner(1.0)
			gambit.se_poser_a_l_entree()
		return HAUTEUR_DU_CIEL * (1.0 - part * part)
	if temps_entree < DEBUT_REVEIL or gambit.temps_apparition < 0.35:
		_aller_vers(delta, 10.0, 0.0, 0.0, 0.0, 0.0)
		etendue = 0.0
		return 0.0
	if not s_est_ouverte:
		s_est_ouverte = true
		secousse = 0.5
	var reveil := smoothstep(DEBUT_REVEIL, DEBUT_REVEIL + 1.0, temps_entree)
	_aller_vers(delta, 6.0, OUVERTURE * 1.1 * reveil, -0.1 * reveil, -0.14 * reveil, 0.0)
	# Elle se lèche les babines.
	etendue = lerpf(etendue, 0.42 * reveil, 1.0 - exp(-4.0 * delta))
	pendante = 0.3 + 0.1 * sin(temps * 6.0)
	return 0.0


# Vaincue : elle s'ouvre à plat, et le Roi saute dehors.
func _mourir_en_scene(delta: float) -> void:
	_aller_vers(delta, 8.0, A_PLAT, 0.95, 0.0, 0.0)
	etendue = lerpf(etendue, 0.5, 1.0 - exp(-4.0 * delta))
	pendante = lerpf(pendante, 0.22, 1.0 - exp(-4.0 * delta))
	var saut := clampf((temps_mort - 0.55) / 0.75, 0.0, 1.0)
	if saut <= 0.0 or roi == null:
		return
	# (La boîte a baissé : il faut remonter d'autant pour finir debout sur le sol, devant elle.)
	var sol := Vector3(1.9, abaissement - CHARNIERE.y, 6.2)
	roi.position = PLACE_ROI.lerp(sol, saut) + Vector3.UP * sin(PI * saut) * 3.4
	roi.rotation = Vector3(TAU * smoothstep(0.0, 1.0, saut), 0.0, 0.0)


# --- Montrer ------------------------------------------------------------------------------

func _montrer_la_boite() -> void:
	if boite == null:
		return
	boite.position = CHARNIERE - Vector3.UP * abaissement
	boite.rotation.x = tangage
	haut.rotation.x = -ouverture
	yeux.rotation.x = -ouverture
	yeux.visible = ouverture > FENTE
	var visible_dedans := ouverture > GUEULE_VISIBLE
	langue.visible = visible_dedans and etendue > 0.05
	roi.visible = visible_dedans
	if gambit.etat != Ennemi.Etat.MORT:
		roi.position = PLACE_ROI
		roi.rotation = Vector3(sin(temps * 47.0), 0.0, cos(temps * 41.0)) * 0.16 * secousse_roi
		roi.rotation.z += 0.05 * sin(temps * 2.1)
	# Les pieds restent au sol quand elle se baisse ; en l'air, ils pendent.
	for i in pattes.size():
		var leve := clampf(gambit.hauteur, 0.0, 0.25)
		pattes[i].position = PLACES_PATTES[i] + Vector3.UP * (maxf(abaissement, 0.0) - leve)
		pattes[i].rotation.x = -tangage + (0.5 if i < 2 else -0.5) * leve * 2.0
	if langue.visible and squelette != null:
		_plier_la_langue()


# Droite jusqu'au bord de la gueule, puis elle retombe un peu plus à chaque os.
func _plier_la_langue() -> void:
	langue.scale = Vector3(1.0, 1.0, maxf(etendue, 0.05))
	for i in squelette.get_bone_count():
		var angle := 0.0
		if i >= 1:
			angle = pendante * (1.0 if i > 1 else 0.4) + 0.05 * sin(temps * 7.0 - i * 0.7) * pendante
		squelette.set_bone_pose_rotation(i, Quaternion(Vector3.RIGHT, minf(angle, 0.6)))


func _montrer_l_ombre(sol: Vector3, hauteur: float) -> void:
	ombre.global_position = sol + Vector3.UP * 0.07
	ombre.visible = hauteur > 0.05 and gambit.etat != Ennemi.Etat.MORT
	var pres := 1.0 - clampf(hauteur / HAUTEUR_DU_CIEL, 0.0, 1.0)
	ombre.scale = Vector3.ONE * lerpf(0.5, 1.0, pres)
	matiere_ombre.albedo_color.a = 0.65 * pres


func _devenir_transparente() -> void:
	var cache := gambit.etat != Ennemi.Etat.MORT and est_tombee_du_ciel \
		and gambit.temps_apparition <= 0.0 and _cache_le_heros()
	if cache != transparent:
		transparent = cache
		for forme in solides:
			forme.material_override = materiau_transparent if cache else gambit.materiau
	if cache:
		materiau_transparent.albedo_color = Color(gambit.materiau.albedo_color, OPACITE_CACHE)


# La caméra regarde depuis le sud (les z positifs) et d'en haut.
func _cache_le_heros() -> bool:
	var heros := get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Node3D
	if heros == null or gambit.geste == Gambit.Geste.LIVRE:
		return false
	var ecart := heros.global_position - gambit.global_position
	return ecart.z > -CACHE_AU_NORD and ecart.z < CACHE_AU_SUD and absf(ecart.x) < CACHE_DE_COTE


# --- Les formes ---------------------------------------------------------------------------

# Le fichier de l'atelier est posé tel quel : ses morceaux ont déjà la charnière pour origine.
func _monter_la_boite() -> void:
	boite = (load(FICHIER) as PackedScene).instantiate() as Node3D
	dessin.add_child(boite)
	haut = _morceau("haut")
	yeux = _morceau("yeux")
	roi = _morceau("roi_avale")
	langue = boite.get_node("Squelette_langue") as Node3D
	langue.position = PLACE_LANGUE
	var squelettes := boite.find_children("*", "Skeleton3D", true, false)
	squelette = squelettes[0] as Skeleton3D if not squelettes.is_empty() else null
	solides = [_morceau("bas"), haut, roi]
	var patte := _morceau("patte")
	for i in PLACES_PATTES.size():
		var copie := patte if i == 0 else patte.duplicate() as MeshInstance3D
		if i > 0:
			boite.add_child(copie)
		copie.rotation.y = deg_to_rad(ANGLES_PATTES[i])
		pattes.append(copie)
		solides.append(copie)
	for noeud in langue.find_children("*", "MeshInstance3D", true, false):
		solides.append(noeud as MeshInstance3D)
	for forme in solides:
		forme.material_override = gambit.materiau
	yeux.material_override = materiau_yeux
	yeux.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	roi.visible = false
	langue.visible = false


func _morceau(nom: String) -> MeshInstance3D:
	return boite.get_node(nom) as MeshInstance3D


# Son ombre : on voit où elle va retomber.
func _poser_l_ombre() -> void:
	var forme := PlaneMesh.new()
	forme.size = Vector2(9.4, 6.4)
	matiere_ombre = MateriauxEffets.materiau_lumineux(MateriauxEffets.image_ronde(),
		Color(0.02, 0.02, 0.05, 0.6), false, false)
	matiere_ombre.render_priority = -13
	ombre.mesh = forme
	ombre.material_override = matiere_ombre
	ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ombre)
