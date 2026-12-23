# corps_banquier.gd
# Le CORPS PROVISOIRE du Banquier du temps (étape 502), en formes simples faites en code, animé
# comme une marionnette. Le vrai modèle est commandé à l'atelier 3D (docs/MODELES_ENNEMIS.md,
# commande n° 2) : les parties portent ici les mêmes noms que dans la commande (porte, aiguille,
# quart_rouge, vitre cassée, chapeau, rouage_tete, coffre, fissures, vapeur), pour que le
# remplacement soit facile.
# - Il ne décide de rien : il lit l'état du boss (BanquierTemps) et le montre.
# - Son corps devient TRANSPARENT quand le héros est caché derrière lui (il fait 5,5 m).
# - La forme de la porte (creer_une_porte) sert aussi à la porte tombée ou plantée (PorteBanquier).
# Les formes sont fabriquées une seule fois et gardées. Il regarde vers -Z, l'origine à ses pieds.
class_name CorpsBanquier
extends Node3D

const COSTUME := Color(0.2, 0.24, 0.37)
const COSTUME_CLAIR := Color(0.29, 0.34, 0.5)
const CUIVRE := Color(0.76, 0.44, 0.27)
const LAITON := Color(0.9, 0.68, 0.3)
const ACIER := Color(0.6, 0.65, 0.72)
const SOMBRE := Color(0.13, 0.13, 0.18)
const IVOIRE := Color(0.95, 0.9, 0.78)
const OR_DU_COFFRE := Color(1.0, 0.76, 0.24)
const ROUGE_DU_COFFRE := Color(1.0, 0.27, 0.16)
const ROUGE_ETEINT := Color(0.62, 0.16, 0.14)
## La porte : son rayon et son épaisseur (m), les mêmes que dans la commande.
const RAYON_PORTE: float = 1.4
const EPAISSEUR_PORTE: float = 0.5
## Où il la tient (devant son ventre), et de combien elle est penchée en arrière (pour qu'on voie le
## cadran d'en haut).
const TENUE := Vector3(0.0, 2.1, -1.65)
const PENCHEE: float = deg_to_rad(65.0)
## Le milieu du coffre, dans son ventre.
const COFFRE := Vector3(0.0, 2.1, -1.08)
const EPAULE := Vector3(1.32, 3.25, 0.0)
## Il devient transparent si le héros est à moins de ça derrière lui (m), et presque aligné.
const CACHE_DERRIERE: float = 4.6
const CACHE_DE_COTE: float = 1.7
const OPACITE_CACHE: float = 0.4
## Vitesse à laquelle il passe d'une pose à l'autre.
const SOUPLESSE: float = 14.0

# Les formes déjà fabriquées, par nom.
static var _formes: Dictionary = {}

var banquier: BanquierTemps = null

var porte := Node3D.new()
var chapeau: MeshInstance3D = null
var rouage_tete: MeshInstance3D = null
var fissures: MeshInstance3D = null
var bras_porte: MeshInstance3D = null
var bras_canne: MeshInstance3D = null
var vapeur: CPUParticles3D = null
var pieces: CPUParticles3D = null
# Les formes qui prennent le matériau du boss (sa couleur d'alerte, le flash, la transparence).
var solides: Array[MeshInstance3D] = []
var materiau_transparent: StandardMaterial3D = null
var materiau_coffre := StandardMaterial3D.new()
var transparent: bool = false
var temps: float = 0.0
# Le coup qui vient de sonner sur sa porte (1 → 0).
var choc: float = 0.0


func _ready() -> void:
	materiau_coffre.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau_coffre.vertex_color_use_as_albedo = true
	materiau_coffre.albedo_color = OR_DU_COFFRE
	banquier.corps.mesh = _forme(&"tronc")
	solides.append(banquier.corps)
	bras_canne = _ajouter(self, &"bras_canne", EPAULE)
	bras_porte = _ajouter(self, &"bras_porte", Vector3(-EPAULE.x, EPAULE.y, EPAULE.z))
	rouage_tete = _ajouter(self, &"rouage_tete", Vector3(0.0, 4.72, -0.05))
	chapeau = _ajouter(self, &"chapeau", Vector3(0.0, 4.6, -0.05))
	var coffre := MeshInstance3D.new()
	coffre.mesh = _forme(&"coffre")
	coffre.material_override = materiau_coffre
	coffre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(coffre)
	fissures = MeshInstance3D.new()
	fissures.mesh = _forme(&"fissures")
	fissures.material_override = materiau_coffre
	fissures.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fissures.visible = false
	add_child(fissures)
	add_child(porte)
	solides.append_array(creer_une_porte(porte, banquier.materiau))
	porte.transform = _place_tenue()
	vapeur = _particules(26, 1.5, Color(0.95, 0.95, 1.0, 0.45), 0.34)
	pieces = _particules(30, 0.9, Color(1.0, 0.8, 0.28, 1.0), 0.2)
	pieces.one_shot = true
	pieces.explosiveness = 0.95
	materiau_transparent = copie_transparente(banquier.materiau)


func _process(delta: float) -> void:
	temps += delta
	choc = maxf(choc - delta * 5.0, 0.0)
	rouage_tete.rotation.y += delta * (4.0 if banquier.en_colere else 1.5)
	_se_tenir(minf(delta * SOUPLESSE, 1.0))
	porte.visible = banquier.porte == BanquierTemps.Porte.EN_MAIN
	regler_le_cadran(porte, banquier.heures, temps, banquier.en_colere)
	var cache := banquier.etat != Ennemi.Etat.MORT \
		and cache_le_heros(banquier, CACHE_DERRIERE, CACHE_DE_COTE)
	if cache != transparent:
		transparent = cache
		for forme in solides:
			forme.material_override = materiau_transparent if cache else banquier.materiau
	if cache:
		materiau_transparent.albedo_color = Color(banquier.materiau.albedo_color, OPACITE_CACHE)


# --- Ce que le boss demande ---------------------------------------------------------------

## Un coup vient de sonner sur sa porte (ou elle claque dans sa main).
func sonner() -> void:
	choc = 1.0


## La place de la porte dans le monde, quand il la tient.
func place_de_la_porte() -> Transform3D:
	return global_transform.orthonormalized() * _place_tenue()


## Le milieu de son coffre, dans le monde.
func place_du_coffre() -> Vector3:
	return global_transform * COFFRE


## La colère : le chapeau tombe derrière lui, le verre du cadran casse, le coffre rougit.
func se_mettre_en_colere() -> void:
	materiau_coffre.albedo_color = ROUGE_DU_COFFRE
	(porte.get_node(^"vitre_cassee") as Node3D).visible = true
	# (Tout le jeu est en pause pendant sa cinématique : le chapeau, lui, tombe quand même.)
	var chute := chapeau.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	chute.tween_property(chapeau, "position", Vector3(0.6, 6.0, 0.4), 0.28) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	chute.parallel().tween_property(chapeau, "rotation", Vector3(1.6, 0.4, -1.2), 0.75)
	chute.tween_property(chapeau, "position", Vector3(1.9, 0.35, 1.7), 0.5) \
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	chute.tween_interval(1.2)
	chute.tween_property(chapeau, "scale", Vector3.ONE * 0.01, 0.4)
	chute.tween_callback(chapeau.hide)


## Presque vaincu : des fentes de lumière sur tout le corps, et la vapeur qui s'échappe.
func se_fissurer() -> void:
	fissures.visible = true
	vapeur.emitting = true


## Les pièces d'or qui sautent du coffre (la banque qui explose).
func faire_jaillir_l_or() -> void:
	pieces.restart()


# --- Ses poses ----------------------------------------------------------------------------

func _place_tenue() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, -PENCHEE), TENUE)


# La marionnette. « elan » : où en est la préparation de l'attaque (0 → 1) ; « coup » : 1 au moment
# où elle part, puis il revient à 0 pendant la récupération. « poids » : la part du chemin vers la
# pose voulue, à cette image.
func _se_tenir(poids: float) -> void:
	var attaque := banquier.attaque_en_cours
	var elan := 0.0
	var coup := 0.0
	if attaque != null and banquier.etat == Ennemi.Etat.PREPARATION:
		elan = clampf(banquier.temps_dans_etat / maxf(attaque.duree_preparation, 0.01), 0.0, 1.0)
	elif attaque != null and banquier.etat == Ennemi.Etat.ACTIVE:
		elan = 1.0
		coup = 1.0
	elif attaque != null and banquier.etat == Ennemi.Etat.RECUPERATION:
		var reste := banquier.temps_dans_etat / maxf(attaque.duree_recuperation, 0.01)
		coup = 1.0 - smoothstep(0.3, 1.0, reste)
		elan = coup
	var tenue := _place_tenue()
	# Au repos : il se balance d'un pied sur l'autre, au rythme d'une horloge.
	var marche := Vector2(banquier.velocity.x, banquier.velocity.z).length() > 0.3
	var balancement := sin(temps * (4.5 if marche else 2.6)) * (0.055 if marche else 0.02)
	var penche := Vector3(0.0, 0.0, balancement)
	var bras_droit := Vector3(sin(temps * 2.6) * 0.05, 0.0, 0.0)
	var bras_gauche := Vector3.ZERO
	var hauteur := 0.0
	if banquier.temps_a_terre > 0.0:
		# Assis par terre, le coffre ouvert vers le haut.
		hauteur = -1.25
		penche = Vector3(0.3, 0.0, sin(temps * 2.2) * 0.04)
		bras_droit = Vector3(0.7, 0.0, 0.9)
		bras_gauche = Vector3(0.7, 0.0, -0.9)
	elif banquier.etat == Ennemi.Etat.ETOURDI:
		penche = Vector3(sin(temps * 5.0) * 0.05, 0.0, sin(temps * 3.7) * 0.13)
	elif elan > 0.0:
		if attaque == banquier.attaque_porte:
			# Il ramène la porte contre lui, puis la projette devant.
			tenue.origin += Vector3(0.0, 0.3, 0.45) * elan * (1.0 - coup)
			tenue.origin += Vector3(0.0, -0.5, -2.2) * coup
			penche.x = 0.12 * elan * (1.0 - coup) - 0.22 * coup
			bras_gauche.x = 0.3 * elan - 0.9 * coup
		elif attaque == banquier.attaque_canne:
			# La canne loin derrière son épaule, puis un grand demi-cercle.
			penche.y = lerpf(-0.7 * elan, 0.9, coup)
			bras_droit = Vector3(0.75, lerpf(-1.3 * elan, 1.5, coup), 0.0)
		elif attaque == banquier.attaque_pieces:
			bras_droit = Vector3(lerpf(-2.6 * elan, 1.1, coup), 0.0, 0.0)
		elif attaque == banquier.attaque_rend_tout:
			# La porte levée au-dessus de la tête, puis abattue à plat.
			tenue = tenue.interpolate_with(
				Transform3D(Basis.IDENTITY, Vector3(0.0, 5.4, -0.6)), smoothstep(0.0, 0.8, elan))
			tenue.origin += Vector3(randf_range(-0.05, 0.05), 0.0, randf_range(-0.05, 0.05)) * elan
			if coup > 0.0:
				tenue = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.35, -2.4))
			bras_gauche.x = lerpf(-2.4 * elan, 0.6, coup)
			bras_droit.x = lerpf(-2.4 * elan, 0.6, coup)
		elif attaque == banquier.attaque_aiguille:
			# La canne levée très haut, puis plantée : elle tremble pendant que l'aiguille tourne.
			bras_droit.x = lerpf(-2.7 * elan, 0.25 + randf_range(-0.03, 0.03), coup)
			penche.x = 0.1 * elan * (1.0 - coup)
		elif attaque == banquier.attaque_pluie:
			bras_droit.x = lerpf(0.9 * elan, -2.6, coup)
			bras_gauche.x = bras_droit.x
		elif attaque == banquier.attaque_reprise:
			bras_gauche.x = -1.3 * elan
	# Un coup vient de sonner sur la porte.
	tenue.origin += Vector3(sin(temps * 70.0) * 0.06, 0.0, 0.16) * choc
	porte.transform = porte.transform.interpolate_with(tenue, poids)
	# (Le tronc, c'est « Corps » : on penche et on abaisse le tout. Ses déplacements à plat et sa
	# taille restent à ReactionCoup, qui le fait reculer et s'écraser sous les coups.)
	var tronc := banquier.corps
	tronc.rotation = tronc.rotation.lerp(penche, poids)
	tronc.position.y = lerpf(tronc.position.y, hauteur, poids * 0.6)
	bras_canne.rotation = bras_canne.rotation.lerp(bras_droit, poids)
	bras_porte.rotation = bras_porte.rotation.lerp(bras_gauche, poids)


# --- La transparence ----------------------------------------------------------------------

## Une copie transparente de ce matériau, à préparer d'avance (changer la transparence d'un
## matériau en plein jeu ferait une saccade). Sert aussi à la porte plantée.
static func copie_transparente(origine: StandardMaterial3D) -> StandardMaterial3D:
	var copie := origine.duplicate() as StandardMaterial3D
	copie.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	copie.next_pass = null
	copie.albedo_color.a = OPACITE_CACHE
	GardeMateriaux.garder(copie)
	return copie


## La caméra regarde depuis le sud (les z positifs) et d'en haut : ce grand objet cache le héros
## s'il est juste au nord, à moins de « profondeur » m, presque aligné (« largeur »).
static func cache_le_heros(objet: Node3D, profondeur: float, largeur: float) -> bool:
	var heros := objet.get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Node3D
	if heros == null:
		return false
	var ecart := heros.global_position - objet.global_position
	return ecart.z < -0.4 and ecart.z > -profondeur and absf(ecart.x) < largeur


# --- Les formes ---------------------------------------------------------------------------

func _ajouter(parent: Node3D, nom: StringName, place: Vector3) -> MeshInstance3D:
	var forme := MeshInstance3D.new()
	forme.name = String(nom)
	forme.mesh = _forme(nom)
	forme.material_override = banquier.materiau
	forme.position = place
	parent.add_child(forme)
	solides.append(forme)
	return forme


## Construit une porte de coffre dans « parent » (face vers le haut, midi vers +Z) : le disque et
## son cadran, le quart rouge, l'aiguille, le verre cassé. Renvoie les formes du matériau « solide
## ».
static func creer_une_porte(parent: Node3D, solide: Material) -> Array[MeshInstance3D]:
	var liste: Array[MeshInstance3D] = []
	for nom: StringName in [&"porte", &"aiguille"]:
		var forme := MeshInstance3D.new()
		forme.name = String(nom)
		forme.mesh = _forme(nom)
		forme.material_override = solide
		parent.add_child(forme)
		liste.append(forme)
	for nom: StringName in [&"quart_rouge", &"vitre_cassee"]:
		var forme := MeshInstance3D.new()
		forme.name = String(nom)
		forme.mesh = _forme(nom)
		var materiau := StandardMaterial3D.new()
		materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materiau.albedo_color = ROUGE_ETEINT if nom == &"quart_rouge" else Color.WHITE
		forme.material_override = materiau
		forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(forme)
	parent.get_node(^"vitre_cassee").set("visible", false)
	return liste


## Règle le cadran d'une porte : l'aiguille à l'heure, le quart rouge qui bat quand elle y est.
static func regler_le_cadran(une_porte: Node3D, heure: float, instant: float, casse: bool) -> void:
	# 1 heure = 30° (la porte regarde vers +Y, midi vers +Z : on tourne à l'envers autour de Y).
	(une_porte.get_node(^"aiguille") as Node3D).rotation.y = -TAU * heure / 12.0
	(une_porte.get_node(^"vitre_cassee") as Node3D).visible = casse
	var quart := une_porte.get_node(^"quart_rouge") as MeshInstance3D
	var teinte := ROUGE_ETEINT
	if heure >= BanquierTemps.HEURE_ROUGE:
		teinte = ROUGE_ETEINT.lerp(Color(1.0, 0.3, 0.2), 0.6 + 0.4 * sin(instant * 14.0))
	(quart.material_override as StandardMaterial3D).albedo_color = teinte


static func _forme(nom: StringName) -> ArrayMesh:
	if not _formes.has(nom):
		var formes := FormesDecor.new()
		match nom:
			&"tronc":
				_dessiner_le_tronc(formes)
			&"bras_canne":
				_dessiner_le_bras_droit(formes)
			&"bras_porte":
				_dessiner_le_bras_gauche(formes)
			&"rouage_tete":
				_dessiner_un_rouage(formes, 0.5, 0.2, LAITON, Transform3D.IDENTITY)
			&"chapeau":
				_dessiner_le_chapeau(formes)
			&"coffre":
				_dessiner_le_coffre(formes)
			&"fissures":
				_dessiner_les_fissures(formes)
			&"porte":
				_dessiner_la_porte(formes)
			&"aiguille":
				_dessiner_l_aiguille(formes)
			&"quart_rouge":
				_dessiner_le_quart_rouge(formes)
			&"vitre_cassee":
				_dessiner_le_verre_casse(formes)
		_formes[nom] = formes.fermer(null)
	return _formes[nom] as ArrayMesh


# Une base dont l'axe Y (celui des cônes et des disques) regarde devant lui, penché vers le haut.
static func _vers_l_avant(place: Vector3, vers_le_haut: float) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(90.0 - vers_le_haut)), place)


static func _dessiner_le_tronc(f: FormesDecor) -> void:
	for cote: float in [-1.0, 1.0]:
		var pied := Transform3D(Basis.IDENTITY, Vector3(0.62 * cote, 0.0, -0.12))
		f.boite(pied, Vector3(0.8, 0.34, 1.25), SOMBRE, 0.85)
		f.cone(Vector3(0.6 * cote, 0.3, 0.0), 0.42, 0.5, 0.95, 8, COSTUME)
		# L'épaule et son rivet.
		f.boule(Vector3(1.28 * cote, 3.3, 0.0), Vector3(0.52, 0.46, 0.52), CUIVRE, 0.0, true)
		# Les favoris de métal et la moustache.
		f.boite(Transform3D(Basis(Vector3.BACK, 0.25 * cote), Vector3(0.5 * cote, 3.72, -0.3)),
			Vector3(0.2, 0.62, 0.34), LAITON, 0.7)
		f.tube(PackedVector3Array([Vector3(0.05 * cote, 3.93, -0.72), Vector3(0.3 * cote, 3.84, -0.74),
			Vector3(0.55 * cote, 4.0, -0.62)]), PackedFloat32Array([0.09, 0.11, 0.02]), 6, LAITON)
		# Les revers de sa veste.
		f.boite(Transform3D(Basis(Vector3.BACK, 0.45 * cote), Vector3(0.52 * cote, 2.75, -0.82)),
			Vector3(0.24, 0.95, 0.22), COSTUME_CLAIR, 0.8)
	# Le ventre, le torse, le col, la tête.
	f.boule(Vector3(0.0, 2.1, 0.0), Vector3(1.42, 1.3, 1.12), COSTUME, 0.0, true)
	f.boule(Vector3(0.0, 3.15, 0.02), Vector3(1.18, 0.72, 0.86), COSTUME, 0.0, true)
	f.cone(Vector3(0.0, 3.5, 0.0), 0.62, 0.5, 0.24, 10, IVOIRE)
	f.boule(Vector3(0.0, 4.15, -0.05), Vector3(0.64, 0.62, 0.64), CUIVRE, 0.0, true)
	# Le monocle (à droite) : un anneau, et sa chaînette.
	var anneau := PackedVector3Array()
	var epaisseurs := PackedFloat32Array()
	for i in 11:
		var angle := TAU * i / 10.0
		anneau.append(Vector3(0.27 + cos(angle) * 0.2, 4.24 + sin(angle) * 0.2, -0.66))
		epaisseurs.append(0.045)
	f.tube(anneau, epaisseurs, 5, LAITON)
	# Le cercle du coffre, dans son ventre, avec ses gros boulons.
	var coffre := _vers_l_avant(COFFRE + Vector3(0.0, -0.05, 0.12), 20.0)
	f.cone(Vector3.ZERO, 1.2, 1.16, 0.12, 20, LAITON, coffre)
	for i in 8:
		var angle := TAU * i / 8.0
		f.boule(Vector3(cos(angle) * 1.12, 0.14, sin(angle) * 1.12), Vector3.ONE * 0.1, ACIER, 0.0,
			false, coffre)


static func _dessiner_le_bras_droit(f: FormesDecor) -> void:
	var main := Vector3(0.5, -1.35, -0.45)
	f.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.38, -0.7, 0.05), main]),
		PackedFloat32Array([0.3, 0.27, 0.22]), 8, COSTUME_CLAIR)
	f.boule(main, Vector3.ONE * 0.3, CUIVRE, 0.0, true)
	# La canne : elle touche le sol, son pommeau est un engrenage.
	f.tube(PackedVector3Array([main + Vector3(0.0, 0.55, 0.0), main + Vector3(0.0, -1.85, -0.1)]),
		PackedFloat32Array([0.1, 0.07]), 7, SOMBRE)
	var pommeau := Transform3D(Basis(Vector3.RIGHT, PI / 2.0), main + Vector3(0.0, 0.72, -0.1))
	_dessiner_un_rouage(f, 0.34, 0.18, LAITON, pommeau)


static func _dessiner_le_bras_gauche(f: FormesDecor) -> void:
	var main := Vector3(0.62, -0.95, -1.15)
	f.tube(PackedVector3Array([Vector3.ZERO, Vector3(-0.22, -0.75, -0.4), main]),
		PackedFloat32Array([0.3, 0.27, 0.22]), 8, COSTUME_CLAIR)
	f.boule(main, Vector3.ONE * 0.3, CUIVRE, 0.0, true)


static func _dessiner_un_rouage(
	f: FormesDecor, rayon: float, epais: float, teinte: Color, place: Transform3D
) -> void:
	f.cone(Vector3.ZERO, rayon * 0.8, rayon * 0.8, epais, 14, teinte, place)
	for i in 8:
		var angle := TAU * i / 8.0
		var dent := Transform3D(Basis(Vector3.UP, -angle),
			Vector3(cos(angle), 0.0, sin(angle)) * rayon * 0.88)
		f.boite(place * dent, Vector3(rayon * 0.34, epais, rayon * 0.3), teinte)
	f.cone(Vector3(0.0, epais, 0.0), rayon * 0.3, rayon * 0.24, 0.06, 10, CUIVRE, place)


static func _dessiner_le_chapeau(f: FormesDecor) -> void:
	f.cone(Vector3.ZERO, 0.92, 0.9, 0.09, 18, SOMBRE)
	f.cone(Vector3(0.0, 0.08, 0.0), 0.56, 0.62, 0.82, 16, SOMBRE)
	f.cone(Vector3(0.0, 0.1, 0.0), 0.6, 0.605, 0.17, 16, ROUGE_ETEINT)


# L'or qui brille : un disque, et des bosses de pièces empilées.
static func _dessiner_le_coffre(f: FormesDecor) -> void:
	var place := _vers_l_avant(COFFRE, 20.0)
	f.cone(Vector3.ZERO, 1.05, 1.05, 0.08, 20, Color(0.74, 0.6, 0.46), place)
	for lieu: Vector2 in [Vector2(-0.45, -0.35), Vector2(0.4, -0.45), Vector2(0.0, 0.1),
			Vector2(-0.5, 0.4), Vector2(0.5, 0.35)]:
		f.boule(Vector3(lieu.x, 0.08, lieu.y), Vector3(0.36, 0.14, 0.32), Color.WHITE, 0.0, false,
			place)


# Des éclairs de lumière, à peine au-dessus de la surface de son corps.
static func _dessiner_les_fissures(f: FormesDecor) -> void:
	var lignes: Array[PackedVector3Array] = [
		PackedVector3Array([Vector3(-1.1, 2.6, -0.62), Vector3(-1.32, 2.2, -0.42),
			Vector3(-1.24, 1.8, -0.55), Vector3(-1.18, 1.4, -0.3)]),
		PackedVector3Array([Vector3(1.12, 2.75, -0.55), Vector3(1.38, 2.3, -0.3),
			Vector3(1.3, 1.9, -0.45)]),
		PackedVector3Array([Vector3(-0.5, 3.75, 0.62), Vector3(-0.1, 3.2, 0.92),
			Vector3(-0.35, 2.6, 1.08), Vector3(0.1, 2.0, 1.16), Vector3(-0.2, 1.4, 1.0)]),
		PackedVector3Array([Vector3(0.6, 3.5, 0.6), Vector3(0.75, 2.9, 0.86),
			Vector3(0.5, 2.3, 1.08)]),
		PackedVector3Array([Vector3(-0.3, 4.72, -0.3), Vector3(-0.52, 4.4, -0.4),
			Vector3(-0.4, 4.1, -0.62)]),
	]
	for ligne in lignes:
		var largeurs := PackedFloat32Array()
		for i in ligne.size():
			largeurs.append(0.05 if i < ligne.size() - 1 else 0.01)
		f.tube(ligne, largeurs, 4, Color.WHITE)


static func _dessiner_la_porte(f: FormesDecor) -> void:
	var demi := EPAISSEUR_PORTE / 2.0
	f.cone(Vector3(0.0, -demi, 0.0), RAYON_PORTE * 0.94, RAYON_PORTE, EPAISSEUR_PORTE * 0.6, 24,
		ACIER)
	f.cone(Vector3(0.0, demi - 0.2, 0.0), RAYON_PORTE, RAYON_PORTE * 0.95, 0.2, 24, LAITON)
	f.cone(Vector3(0.0, demi, 0.0), 1.2, 1.2, 0.03, 24, IVOIRE)
	# Les 12 repères, plus gros à 12, 3, 6 et 9 h ; les gros verrous sur le bord.
	for heure in 12:
		var angle := TAU * heure / 12.0
		var sens := Vector3(-sin(angle), 0.0, cos(angle))
		var gros := heure % 3 == 0
		var place := Transform3D(Basis(Vector3.UP, -angle), sens * 1.03 + Vector3.UP * (demi + 0.05))
		f.boite(place, Vector3(0.17 if gros else 0.09, 0.04, 0.28 if gros else 0.18), SOMBRE)
		if gros:
			f.boite(Transform3D(Basis(Vector3.UP, -angle), sens * (RAYON_PORTE + 0.02)
				+ Vector3.UP * -0.12), Vector3(0.3, 0.24, 0.26), SOMBRE)


# Posée sur midi (+Z) : une grosse flèche noire.
static func _dessiner_l_aiguille(f: FormesDecor) -> void:
	var haut := EPAISSEUR_PORTE / 2.0 + 0.1
	f.boite(Transform3D(Basis.IDENTITY, Vector3(0.0, haut, 0.3)), Vector3(0.16, 0.06, 0.9), SOMBRE)
	var pointe := PackedVector2Array([Vector2(-0.27, 0.0), Vector2(0.0, 0.42), Vector2(0.27, 0.0)])
	f.profil(pointe, 0.06, Transform3D(Basis(Vector3.RIGHT, PI / 2.0),
		Vector3(0.0, haut + 0.03, 0.68)), SOMBRE)
	f.cone(Vector3(0.0, haut - 0.03, 0.0), 0.2, 0.17, 0.14, 12, LAITON)


# De 9 h à midi : une part de disque juste au-dessus de l'ivoire.
static func _dessiner_le_quart_rouge(f: FormesDecor) -> void:
	var haut := Vector3.UP * (EPAISSEUR_PORTE / 2.0 + 0.045)
	for i in 6:
		var a := TAU * (0.75 + 0.25 * i / 6.0)
		var b := TAU * (0.75 + 0.25 * (i + 1) / 6.0)
		f.triangle(haut, haut + Vector3(-sin(a), 0.0, cos(a)) * 1.17,
			haut + Vector3(-sin(b), 0.0, cos(b)) * 1.17, Vector3.UP, Color.WHITE)


static func _dessiner_le_verre_casse(f: FormesDecor) -> void:
	var haut := EPAISSEUR_PORTE / 2.0 + 0.24
	var depart := Vector3(0.3, haut, 0.35)
	for angle: float in [0.3, 1.2, 2.3, 3.1, 4.2, 5.3]:
		var sens := Vector3(sin(angle), 0.0, cos(angle))
		var cote := Vector3(sens.z, 0.0, -sens.x)
		var milieu := depart + sens * 0.42 + cote * 0.1
		f.triangle(depart - cote * 0.035, depart + cote * 0.035, milieu, Vector3.UP, Color.WHITE)
		f.triangle(milieu - cote * 0.03, milieu + cote * 0.03, depart + sens * 0.85, Vector3.UP,
			Color.WHITE)


# --- La vapeur et l'or --------------------------------------------------------------------

func _particules(nombre: int, vie: float, teinte: Color, taille: float) -> CPUParticles3D:
	var emetteur := CPUParticles3D.new()
	emetteur.emitting = false
	emetteur.amount = nombre
	emetteur.lifetime = vie
	emetteur.local_coords = false
	var forme := SphereMesh.new()
	forme.radius = taille
	forme.height = taille * 2.0
	forme.radial_segments = 6
	forme.rings = 3
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = teinte
	if teinte.a < 1.0:
		materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	forme.material = materiau
	emetteur.mesh = forme
	emetteur.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	emetteur.emission_sphere_radius = 0.9
	emetteur.spread = 40.0
	var opaque := teinte.a >= 1.0
	emetteur.direction = Vector3(0.0, 1.0, -0.6) if opaque else Vector3.UP
	emetteur.gravity = Vector3(0.0, -14.0, 0.0) if opaque else Vector3(0.0, 1.5, 0.0)
	emetteur.initial_velocity_min = 5.0 if opaque else 0.8
	emetteur.initial_velocity_max = 9.0 if opaque else 1.8
	emetteur.scale_amount_min = 0.5
	emetteur.position = COFFRE if opaque else Vector3(0.0, 3.6, 0.0)
	add_child(emetteur)
	return emetteur
