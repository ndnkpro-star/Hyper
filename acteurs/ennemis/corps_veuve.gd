# corps_veuve.gd
# LE CORPS DE LA VEUVE DE MINUIT (étape 506) : une montre à gousset géante, une tête aux huit yeux
# de rubis, et 12 pattes (PattesVeuve). Ce fichier est l'IMAGE du boss ; ses règles sont dans
# VeuveMinuit. Il ne décide de rien : il lit l'état du boss et le montre.
# - LE CADRAN DE SON DOS : l'aiguille (qui pointe vers le héros), la couronne qui se remplit d'or,
#   le quart rouge. Son couvercle s'ouvre par l'arrière et découvre le sablier de rubis.
# - Elle bouge toute seule : elle respire, se penche vers son coup, s'affale, saute au plafond.
# - Son ENTRÉE : une simple horloge au mur ; elle sonne minuit, ses pattes sortent, elle bondit.
# - Elle devient transparente quand elle cache le héros (elle fait 10 m de large).
# Les formes viennent du fichier de l'atelier 3D s'il existe (FICHIER, commande n° 2 de
# docs/MODELES_ENNEMIS.md) ; sinon, d'une version provisoire faite en code (FormesVeuve).
# Dans toutes ces formes, l'avant (sa tête, midi) est vers +Z.
class_name CorpsVeuve
extends Node3D

const FICHIER: String = "res://modeles/creatures/veuve_minuit.glb"
const TEXTURE: String = "res://modeles/creatures/veuve_minuit_texture.png"
const NOMBRE_DE_PATTES: int = 12
## Le boîtier : son rayon (m), la place de son milieu, et de combien il penche vers la tête (rad).
const RAYON_BOITIER: float = 2.45
const PLACE_BOITIER := Vector3(0.0, 2.75, -0.45)
const PENTE_BOITIER: float = deg_to_rad(28.0)
const PLACE_TETE := Vector3(0.0, 1.75, 2.15)
## La charnière du couvercle, à l'arrière, dans le repère du boîtier.
const CHARNIERE := Vector3(0.0, 0.4, -2.1)
const PLACE_SABLIER := Vector3(0.0, 0.8, 0.0)
## La hauteur du milieu de son corps (m), pour la caméra et les étincelles.
const HAUTEUR_MILIEU: float = 2.3
## Le couvercle : ouvert, ou déployé derrière elle comme un auvent (rad).
const OUVERTURE: float = deg_to_rad(150.0)
const OUVERTURE_ABRI: float = deg_to_rad(194.0)
## La couronne du cadran (m), et la hauteur du dessin au-dessus du boîtier.
const COURONNE := Vector2(1.44, 1.84)
const HAUTEUR_CADRAN: float = 0.74
## Elle cache le héros s'il est dans cette bande derrière elle (m, vu depuis la caméra).
const CACHE_AU_NORD: float = 5.2
const CACHE_AU_SUD: float = 1.1
const CACHE_DE_COTE: float = 2.6
const OPACITE_CACHE: float = 0.38
const DUREE_MORT: float = 1.5
## Son entrée (s) : l'horloge sonne, les pattes sortent, elle bondit, elle se pose.
const DEBUT_MINUIT: float = 1.45
const DEBUT_BOND: float = 2.15
const FIN_BOND: float = 2.85
const HAUTEUR_AU_MUR: float = 3.0
## Au-dessus de cette hauteur (m), on ne la voit plus : seulement son ombre au sol (CadranVeuve).
const HAUTEUR_INVISIBLE: float = 7.5
## La colère : ses yeux et son sablier brillent bien plus fort ; elle se cabre ce temps (s).
const RUBIS_EN_COLERE := Color(1.5, 3.0, 1.5)
const DUREE_CABREE: float = 1.6

var veuve: VeuveMinuit = null

var dessin := Node3D.new()
var boitier := Node3D.new()
var charniere := Node3D.new()
var couvercle := Node3D.new()
var pattes := PattesVeuve.new()
var tete: MeshInstance3D = null
var yeux: MeshInstance3D = null
var aiguille: MeshInstance3D = null
var mecanisme: MeshInstance3D = null
var sablier: MeshInstance3D = null
var cadran := MeshInstance3D.new()
var matiere_cadran := ShaderMaterial.new()
var vapeur: CPUParticles3D = null
var rouages: CPUParticles3D = null
# Les formes qui prennent le matériau du boss (sa couleur d'alerte, la transparence).
var solides: Array[MeshInstance3D] = []
var forme_couvercle: MeshInstance3D = null
var materiau_transparent: StandardMaterial3D = null
var materiau_rubis := StandardMaterial3D.new()
var transparent: bool = false
var auvent: bool = false
var temps: float = 0.0
var temps_mort: float = 0.0
var temps_cabree: float = 0.0
# Un coup vient de sonner sur son cadran (1 → 0).
var choc: float = 0.0
# Ce qu'on voit, et qui rejoint doucement ce qu'il faut : l'abaissement, l'inclinaison, l'ouverture.
var abaissement: float = 0.0
var inclinaison: Vector3 = Vector3.ZERO
var ouverture: float = 0.0
var elevation: float = 0.0
# De combien (m) son corps s'avance, du côté de sa tête.
var avance: float = 0.0
var place := Transform3D.IDENTITY
# L'entrée : le temps écoulé, sa place au mur, et ce qui est déjà arrivé.
var temps_entree: float = 0.0
var place_au_mur := Transform3D.IDENTITY
var au_mur: bool = false
var a_sonne: bool = false


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# (Elle bouge aussi pendant sa scène de colère, quand le reste du jeu est figé.)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Le corps simple de tous les ennemis ne se voit pas : il sert à ReactionCoup (l'écrasement et
	# le tremblement, qu'on recopie) et aux étincelles (le milieu de sa boîte).
	veuve.corps.mesh = FormesVeuve.repere(HAUTEUR_MILIEU)
	veuve.corps.visible = false
	materiau_rubis.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_rubis.vertex_color_use_as_albedo = true
	materiau_rubis.vertex_color_is_srgb = true
	# (Les couleurs du modèle de l'atelier sont dans une image ; celles des formes provisoires, sur
	# les formes elles-mêmes.)
	if ResourceLoader.exists(TEXTURE):
		veuve.materiau.albedo_texture = load(TEXTURE) as Texture2D
		materiau_rubis.albedo_texture = veuve.materiau.albedo_texture
	materiau_transparent = _copie_transparente(veuve.materiau)
	add_child(dessin)
	boitier.transform = Transform3D(Basis(Vector3.RIGHT, PENTE_BOITIER), PLACE_BOITIER)
	dessin.add_child(boitier)
	_ajouter(boitier, &"corps", veuve.materiau)
	mecanisme = _ajouter(boitier, &"mecanisme", veuve.materiau)
	sablier = _ajouter(boitier, &"sablier", materiau_rubis)
	charniere.position = CHARNIERE
	boitier.add_child(charniere)
	couvercle.position = -CHARNIERE
	charniere.add_child(couvercle)
	forme_couvercle = _ajouter(couvercle, &"couvercle", veuve.materiau)
	aiguille = _ajouter(couvercle, &"aiguille", veuve.materiau)
	solides.erase(aiguille)
	tete = _ajouter(dessin, &"tete", veuve.materiau)
	tete.position = PLACE_TETE
	yeux = _ajouter(tete, &"yeux", materiau_rubis)
	_poser_le_cadran()
	pattes.materiau = veuve.materiau
	pattes.formes = {&"cuisse": _forme(&"cuisse"), &"patte": _forme(&"patte")}
	add_child(pattes)
	vapeur = _particules(28, 1.5, Color(0.95, 0.95, 1.0, 0.45), 0.34)
	rouages = _particules(32, 1.0, Color(1.0, 0.78, 0.3, 1.0), 0.2)
	rouages.one_shot = true
	rouages.explosiveness = 0.95
	# (Le boss est posé à sa place juste après son arrivée dans la salle : on attend ce moment.)
	_preparer_l_entree.call_deferred()


func _process(delta: float) -> void:
	if get_tree().paused and not ColereBoss.en_cours:
		return
	temps += delta
	choc = maxf(choc - delta * 5.0, 0.0)
	temps_cabree = maxf(temps_cabree - delta, 0.0)
	var boss := veuve.get_global_transform_interpolated()
	var fraction := Engine.get_physics_interpolation_fraction()
	var cap := lerp_angle(veuve.cap_avant, veuve.cap, fraction)
	# (Les formes regardent vers +Z, le jeu vers -Z : un demi-tour.)
	var a_plat := Transform3D(Basis(Vector3.UP, cap + PI), boss.origin)
	var taille := 1.0
	if veuve.etat == Ennemi.Etat.MORT:
		temps_mort += delta
		place = _place_vaincue(a_plat)
		taille = clampf(veuve.corps.scale.y, 0.01, 1.0)
	elif au_mur:
		_entrer(delta, a_plat)
	else:
		_se_tenir(delta)
		place = _place_debout(a_plat, boss.basis)
	if taille < 1.0:
		# Elle rétrécit vers le milieu de son corps.
		var petite := place.basis * Basis.from_scale(Vector3.ONE * taille)
		dessin.global_transform = Transform3D(petite,
			milieu() - petite * Vector3(0.0, HAUTEUR_MILIEU, 0.0))
	else:
		dessin.global_transform = Transform3D(
			place.basis * Basis.from_scale(veuve.corps.scale), place.origin)
	dessin.visible = veuve.hauteur < HAUTEUR_INVISIBLE
	pattes.cachees = not dessin.visible
	pattes.suivre(delta, place, a_plat, veuve.velocity, taille)
	_montrer_le_cadran()
	_montrer_le_rubis()
	_devenir_transparente()


# --- Ce que le boss demande ---------------------------------------------------------------

## Un coup vient de sonner sur son cadran (ou il claque).
func sonner() -> void:
	choc = 1.0


## Le milieu de son corps, dans le monde.
func milieu() -> Vector3:
	return place * Vector3(0.0, HAUTEUR_MILIEU, 0.0)


## Le sablier de rubis, dans le monde.
func place_du_sablier() -> Vector3:
	return place * (boitier.transform * PLACE_SABLIER)


func menacer(patte: int, point: Vector3, elan: float) -> void:
	pattes.menacer(patte, point, elan)


func planter(patte: int, point: Vector3) -> void:
	pattes.planter(patte, point)


func lever_toutes_les_pattes() -> void:
	pattes.posture = PattesVeuve.Posture.LEVEES


func planter_toutes_les_pattes() -> void:
	pattes.planter_toutes(PattesVeuve.RAYON_PIEDS + 0.5)


func reposer_les_pattes() -> void:
	if pattes.posture == PattesVeuve.Posture.LEVEES:
		pattes.posture = PattesVeuve.Posture.AU_SOL
	pattes.reposer()


## Le flash blanc quand elle est touchée (null = rien).
func voiler(voile: Material) -> void:
	if tete.material_overlay == voile:
		return
	for forme in solides:
		forme.material_overlay = voile
	for lot in pattes.instances:
		lot.material_overlay = voile


func faire_jaillir_les_rouages() -> void:
	rouages.restart()


## La colère : elle se cabre (toutes les pattes de devant en l'air), ses yeux flambent.
func se_mettre_en_colere() -> void:
	materiau_rubis.albedo_color = RUBIS_EN_COLERE
	choc = 1.0
	temps_cabree = DUREE_CABREE


## Presque vaincue : la vapeur s'échappe de partout.
func fumer() -> void:
	vapeur.emitting = true


# --- Ses poses ----------------------------------------------------------------------------

func _place_debout(a_plat: Transform3D, repere_boss: Basis) -> Transform3D:
	var penchee := Basis.from_euler(inclinaison)
	var secousse := repere_boss * veuve.corps.position
	var haut := veuve.hauteur + elevation - abaissement
	return Transform3D(a_plat.basis * penchee,
		a_plat.origin + Vector3.UP * haut + a_plat.basis.z * avance + secousse)


# Ce que son corps doit faire en ce moment (tout y va en douceur).
func _se_tenir(delta: float) -> void:
	var bas := 0.05 * sin(temps * 2.2)
	var penche := Vector3.ZERO
	var ouvert := 0.0
	var devant := 0.0
	var attaque := veuve.attaque_en_cours
	var elan := 0.0
	var parti := veuve.etat == Ennemi.Etat.ACTIVE
	if veuve.etat == Ennemi.Etat.PREPARATION:
		elan = clampf(veuve.temps_dans_etat / maxf(attaque.duree_preparation, 0.01), 0.0, 1.0)
	elif Vector2(veuve.velocity.x, veuve.velocity.z).length() > 0.4:
		bas += 0.07 * sin(temps * 8.0)
	match veuve.couvercle:
		VeuveMinuit.Couvercle.OUVERT:
			ouvert = OUVERTURE
			bas += 0.3
		VeuveMinuit.Couvercle.DEPLOYE:
			# Elle se cale : le couvercle, à plat derrière elle, fait un auvent au-dessus de l'abri.
			ouvert = OUVERTURE_ABRI
			bas = 0.4
			devant = 0.8
		VeuveMinuit.Couvercle.REFERME:
			ouvert = OUVERTURE * (1.0 - elan * elan)
			bas += 0.3
	if veuve.temps_a_terre > 0.0:
		bas = 0.85 + 0.03 * sin(temps * 3.0)
		penche.z = 0.1
	elif veuve.etat == Ennemi.Etat.ETOURDI:
		bas = 0.7
		penche = Vector3(sin(temps * 4.6) * 0.06, 0.0, sin(temps * 3.4) * 0.1)
	elif attaque != null and (elan > 0.0 or parti):
		# Elle se penche loin de l'endroit visé, puis elle se jette dessus.
		var vers := -TAU * veuve.aiguille_vue / 12.0
		var cote := Vector3(sin(vers), 0.0, cos(vers))
		var axe := Vector3.UP.cross(cote)
		if attaque == veuve.attaque_patte or attaque == veuve.attaque_ronde:
			penche = axe * (0.17 if parti else -0.13 * elan)
			bas += 0.2 * elan
		elif attaque == veuve.attaque_rouages:
			penche = axe * (0.22 * elan if not parti else -0.12)
			bas += 0.25 * elan
		elif attaque == veuve.attaque_minuit:
			bas = 0.85 * smoothstep(0.0, 0.5, elan) if not parti else -0.15
		elif attaque == veuve.attaque_plafond:
			bas = 0.85 * elan if veuve.plafond == VeuveMinuit.Plafond.NON else 0.0
	if veuve.plafond == VeuveMinuit.Plafond.POSEE:
		bas = 0.7
	if veuve.couvercle == VeuveMinuit.Couvercle.DEPLOYE:
		penche = Vector3(-0.25, 0.0, 0.0)
	if temps_cabree > 0.0:
		bas = -0.5
		penche = Vector3(-0.38, 0.0, 0.05 * sin(temps * 40.0))
		for i: int in [0, 1, 10, 11]:
			pattes.menacer(i, place * (PattesVeuve.sens_de(i) * 6.0), 1.0)
	if veuve.est_au_plafond():
		pattes.posture = PattesVeuve.Posture.EN_L_AIR
	elif pattes.posture == PattesVeuve.Posture.EN_L_AIR:
		pattes.posture = PattesVeuve.Posture.AU_SOL
	var poids := 1.0 - exp(-(22.0 if parti else 9.0) * delta)
	abaissement = lerpf(abaissement, bas, poids)
	inclinaison = inclinaison.lerp(penche, poids)
	avance = lerpf(avance, devant, poids)
	ouverture = lerpf(ouverture, ouvert, 1.0 - exp(-14.0 * delta))
	elevation = lerpf(elevation, pattes.obstacle_dessous * 0.7, 1.0 - exp(-7.0 * delta))


# Vaincue : elle bascule sur le dos, et ses pattes se replient.
func _place_vaincue(a_plat: Transform3D) -> Transform3D:
	pattes.posture = PattesVeuve.Posture.RECROQUEVILLEES
	var part := smoothstep(0.0, 0.55, temps_mort)
	var base := a_plat.basis * Basis(Vector3.BACK, PI * part)
	var haut := lerpf(HAUTEUR_MILIEU, 1.15, part) + sin(PI * part) * 1.5
	return Transform3D(base, a_plat.origin + Vector3.UP * haut
		- base * Vector3(0.0, HAUTEUR_MILIEU, 0.0))


# --- Son entrée : l'horloge du mur --------------------------------------------------------

# Le mur du fond de la salle, en face d'elle ; sans salle autour, elle tombe d'en haut.
func _preparer_l_entree() -> void:
	if veuve.temps_apparition < FIN_BOND:
		return
	au_mur = true
	pattes.deploiement = 0.0
	pattes.posture = PattesVeuve.Posture.AU_MUR
	tete.visible = false
	var ici := veuve.global_position
	var salle := Salle.limites_du_sol(veuve, 0.0)
	var centre := ici + Vector3(0.0, HAUTEUR_AU_MUR + 5.5, -2.0)
	if salle.has_area():
		centre = Vector3(ici.x, ici.y + HAUTEUR_AU_MUR, salle.position.y - 0.1)
	# Le cadran face à la caméra, à peine penché vers le haut ; midi (sa tête) en haut.
	var dehors := Vector3(0.0, sin(0.3), cos(0.3))
	var midi := Vector3(0.0, cos(0.3), -sin(0.3))
	var montre := Transform3D(Basis(dehors.cross(midi), dehors, midi), centre)
	place_au_mur = montre * boitier.transform.affine_inverse()
	place = place_au_mur


func _entrer(delta: float, a_plat: Transform3D) -> void:
	temps_entree += delta
	var t := temps_entree
	place = place_au_mur
	if t < DEBUT_MINUIT:
		# Une horloge toute simple, qui avance cran par cran.
		return
	if not a_sonne:
		a_sonne = true
		choc = 1.0
		tete.visible = true
		veuve.sonner_a_l_entree(milieu())
	var sortie := clampf((t - DEBUT_MINUIT) / 0.28, 0.0, 1.0)
	pattes.deploiement = sortie * (2.0 - sortie)
	tete.scale = Vector3.ONE * lerpf(0.05, 1.0, pattes.deploiement)
	if t < DEBUT_BOND:
		# Elle tire sur le mur, elle tremble...
		var tire := smoothstep(DEBUT_MINUIT + 0.3, DEBUT_BOND, t)
		place.origin += Vector3(randf_range(-0.05, 0.05), randf_range(-0.05, 0.05), 0.5) * tire
		return
	pattes.posture = PattesVeuve.Posture.EN_L_AIR
	var part := clampf((t - DEBUT_BOND) / (FIN_BOND - DEBUT_BOND), 0.0, 1.0)
	var arrivee := Transform3D(a_plat.basis, a_plat.origin)
	place = place_au_mur.interpolate_with(arrivee, smoothstep(0.0, 1.0, part))
	place.origin.y += sin(PI * part) * 4.5
	if part >= 1.0:
		au_mur = false
		abaissement = 0.6
		planter_toutes_les_pattes()
		get_tree().create_timer(0.5).timeout.connect(pattes.reposer)
		veuve.se_poser_a_l_entree()


# --- Le cadran de son dos, le rubis, la transparence --------------------------------------

func _poser_le_cadran() -> void:
	var plan := PlaneMesh.new()
	plan.size = Vector2.ONE * (COURONNE.y + 0.15) * 2.0
	cadran.mesh = plan
	matiere_cadran.shader = CadranVeuve.SHADER
	matiere_cadran.set_shader_parameter(&"rayon_dedans", COURONNE.x)
	matiere_cadran.set_shader_parameter(&"rayon_dehors", COURONNE.y)
	matiere_cadran.set_shader_parameter(&"opacite_fond", 0.92)
	cadran.material_override = matiere_cadran
	cadran.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (Le dessin a midi vers -Z ; ici, sa tête est vers +Z.)
	cadran.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, HAUTEUR_CADRAN, 0.0))
	couvercle.add_child(cadran)


func _montrer_le_cadran() -> void:
	var heure := veuve.aiguille_vue
	var rempli := veuve.heures
	if au_mur:
		# L'horloge du mur : les dernières secondes avant minuit, cran par cran.
		heure = minf(8.0 + floorf(temps_entree / DEBUT_MINUIT * 4.0 + 0.001), 12.0)
		rempli = heure
	aiguille.rotation.y = -TAU * heure / 12.0
	aiguille.visible = not is_instance_valid(veuve.aiguille)
	matiere_cadran.set_shader_parameter(&"heures", minf(rempli, 12.0))
	var tremble := choc * choc * sin(temps * 75.0)
	charniere.rotation.x = -maxf(ouverture + 0.05 * tremble, 0.0)
	var ouvert := ouverture > 0.04
	mecanisme.visible = ouvert
	sablier.visible = ouvert


func _montrer_le_rubis() -> void:
	var bat := 0.86 + 0.14 * sin(temps * (9.0 if veuve.en_colere else 5.0))
	sablier.scale = Vector3.ONE * (0.96 + 0.1 * bat)


func _devenir_transparente() -> void:
	var cache := veuve.etat != Ennemi.Etat.MORT and not au_mur and _cache_le_heros()
	if cache != transparent:
		transparent = cache
		for forme in solides:
			forme.material_override = materiau_transparent if cache else veuve.materiau
	# L'auvent de la Grande aiguille laisse toujours voir qui est dessous.
	var leve := veuve.couvercle == VeuveMinuit.Couvercle.DEPLOYE
	if leve != auvent or leve:
		auvent = leve
		forme_couvercle.material_override = materiau_transparent if leve or cache \
			else veuve.materiau
	if cache or leve:
		materiau_transparent.albedo_color = Color(veuve.materiau.albedo_color, OPACITE_CACHE)


# La caméra regarde depuis le sud (les z positifs) et d'en haut.
func _cache_le_heros() -> bool:
	if veuve.est_au_plafond():
		return true
	var heros := get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Node3D
	if heros == null:
		return false
	var ecart := heros.global_position - veuve.global_position
	return ecart.z > -CACHE_AU_NORD and ecart.z < CACHE_AU_SUD and absf(ecart.x) < CACHE_DE_COTE


# Une copie transparente, préparée d'avance (changer la transparence d'un matériau en plein jeu
# ferait une saccade).
func _copie_transparente(origine: StandardMaterial3D) -> StandardMaterial3D:
	var copie := origine.duplicate() as StandardMaterial3D
	copie.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	copie.next_pass = null
	copie.albedo_color.a = OPACITE_CACHE
	GardeMateriaux.garder(copie)
	return copie


# --- Les formes ---------------------------------------------------------------------------

func _forme(nom: StringName) -> Mesh:
	var forme := FormeAtelier.lire(FICHIER, String(nom))
	return forme if forme != null else FormesVeuve.lire(nom)


func _ajouter(parent: Node3D, nom: StringName, matiere: Material) -> MeshInstance3D:
	var forme := MeshInstance3D.new()
	forme.name = String(nom)
	forme.mesh = _forme(nom)
	forme.material_override = matiere
	parent.add_child(forme)
	if matiere == veuve.materiau:
		solides.append(forme)
	else:
		forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return forme


func _particules(nombre: int, vie: float, teinte: Color, rayon: float) -> CPUParticles3D:
	var emetteur := CPUParticles3D.new()
	emetteur.emitting = false
	emetteur.amount = nombre
	emetteur.lifetime = vie
	emetteur.local_coords = false
	var opaque := teinte.a >= 1.0
	if opaque:
		emetteur.mesh = FormesVeuve.petit_rouage(rayon)
	else:
		var bouffee := SphereMesh.new()
		bouffee.radius = rayon
		bouffee.height = rayon * 2.0
		bouffee.radial_segments = 6
		bouffee.rings = 3
		emetteur.mesh = bouffee
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.albedo_color = teinte
	if not opaque:
		matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	emetteur.material_override = matiere
	emetteur.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	emetteur.emission_sphere_radius = 1.2
	emetteur.spread = 50.0
	emetteur.direction = Vector3.UP
	emetteur.gravity = Vector3(0.0, -14.0, 0.0) if opaque else Vector3(0.0, 1.5, 0.0)
	emetteur.initial_velocity_min = 5.0 if opaque else 0.8
	emetteur.initial_velocity_max = 10.0 if opaque else 1.8
	emetteur.angle_max = 180.0
	emetteur.scale_amount_min = 0.5
	emetteur.position = PLACE_BOITIER + Vector3.UP * 0.6
	dessin.add_child(emetteur)
	return emetteur
