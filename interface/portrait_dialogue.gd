# portrait_dialogue.gd
# Le personnage qui parle, en 3D et animé, à côté de son texte (étape 492, demande du 23/12/2026).
# Son modèle (la même fiche que dans le jeu) est posé dans un petit monde à part (SubViewport avec
# own_world_3d), filmé par sa propre caméra, des cuisses à la tête. Il respire (animation de repos)
# et s'anime un peu pendant qu'il « parle » : plus le texte est long, plus il parle longtemps.
# Un personnage sans modèle 3D (le Parieur) montre une copie de ses formes simples.
# Rien n'est dessiné tant que la boîte de dialogue est fermée.
class_name PortraitDialogue
extends Control

## Étape 494 : plus grand, sans cadre ; il dépasse de la boîte, au-dessus et à gauche, et le bas de
## son image se fond dans le verre (portrait_dialogue.gdshader).
## La taille de son image, sur un écran étroit puis large ; et la place qu'il garde dans la boîte
## (le texte commence après), avec sa plus petite hauteur. Son image s'arrête au bord du texte :
## tout ce qui dépasse sort de la boîte, à gauche.
const TAILLE_ETROITE := Vector2(256.0, 330.0)
const TAILLE_LARGE := Vector2(300.0, 380.0)
const PLACE_ETROITE := Vector2(164.0, 150.0)
const PLACE_LARGE := Vector2(214.0, 170.0)
const DEBORDEMENT_A_DROITE: float = 10.0
## Sa tête (ou son chapeau) ne prend pas plus que cette part de la largeur de l'image.
const PART_TETE_MAX: float = 0.74
## L'image 3D est dessinée plus grande que sa place : elle reste nette sur un téléphone.
const FINESSE: float = 1.8
const FONDU: Shader = preload("res://interface/portrait_dialogue.gdshader")
## Il est tourné un peu vers le texte (radians).
const VERS_LE_TEXTE: float = 0.32
const ANGLE_CAMERA: float = 24.0
## La vitesse à laquelle il parle (lettres par seconde), et la durée la plus longue (secondes).
const LETTRES_PAR_SECONDE: float = 32.0
const PAROLE_MAX: float = 3.0
## Son entrée : il se redresse en un petit rebond (secondes).
const DUREE_ENTREE: float = 0.35

var vue: SubViewport = null
var image := TextureRect.new()
var camera := Camera3D.new()
## Le point au sol autour duquel il s'étire quand il parle.
var pivot := Node3D.new()
var anime: ModeleAnime = null
# Ce qui est montré en ce moment (une fiche, ou la première des formes simples).
var montre: Object = null
var temps: float = 0.0
var duree_parole: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	# Son image part du bas de sa place, et monte plus haut qu'elle.
	image.anchor_top = 1.0
	image.anchor_bottom = 1.0
	var matiere := ShaderMaterial.new()
	matiere.shader = FONDU
	image.material = matiere
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(image)


func _process(delta: float) -> void:
	if not visible or vue == null:
		return
	temps += delta
	if anime != null:
		anime.mettre_a_jour(delta, 0.0)
	pivot.scale = _forme_du_moment()


# Montre ce personnage (sa fiche, sinon ses formes simples), qui dit ce texte.
# Sans l'une ni les autres, le portrait reste caché.
func montrer(fiche: DescriptionModele, formes: Array[Node3D], texte: String) -> void:
	var voulu: Object = fiche
	if voulu == null and not formes.is_empty():
		voulu = formes[0]
	visible = voulu != null
	if voulu == null:
		return
	var etroit := Ecran.est_etroit()
	custom_minimum_size = PLACE_ETROITE if etroit else PLACE_LARGE
	var taille := TAILLE_ETROITE if etroit else TAILLE_LARGE
	image.offset_right = custom_minimum_size.x + DEBORDEMENT_A_DROITE
	image.offset_left = image.offset_right - taille.x
	image.offset_top = -taille.y
	image.offset_bottom = 0.0
	if vue == null:
		_construire_la_scene()
	vue.size = Vector2i(taille * FINESSE)
	if voulu != montre:
		_poser_le_personnage(fiche, formes)
		montre = voulu
		temps = 0.0
	else:
		# Il parlait déjà : pas de nouvelle entrée, seulement une nouvelle phrase.
		temps = DUREE_ENTREE
	duree_parole = minf(texte.length() / LETTRES_PAR_SECONDE, PAROLE_MAX)
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# La luminosité choisie dans les options vaut aussi pour lui.
	var lumiere := Options.luminosite
	image.self_modulate = Color(lumiere, lumiere, lumiere)


# La boîte se ferme (ou montre une longue liste) : plus rien n'est dessiné.
func arreter() -> void:
	visible = false
	if vue != null:
		vue.render_target_update_mode = SubViewport.UPDATE_DISABLED


# --- Sa forme ---------------------------------------------------------------------------

# Il se redresse à l'entrée (petit rebond), puis s'étire et se tasse en parlant.
func _forme_du_moment() -> Vector3:
	var haut := 1.0
	if temps < DUREE_ENTREE:
		var part := temps / DUREE_ENTREE
		haut = 1.0 - 0.22 * (1.0 - part) * cos(part * TAU)
	elif temps < DUREE_ENTREE + duree_parole:
		var part := (temps - DUREE_ENTREE) / duree_parole
		haut = 1.0 + 0.022 * sin(temps * 13.0) * (0.6 + 0.4 * sin(temps * 4.7)) * sqrt(1.0 - part)
	# Il garde son volume : plus grand, il est plus mince.
	var large := 1.0 / sqrt(haut)
	return Vector3(large, haut, large)


# --- La petite scène --------------------------------------------------------------------

func _construire_la_scene() -> void:
	vue = SubViewport.new()
	vue.own_world_3d = true
	vue.transparent_bg = true
	vue.msaa_3d = Viewport.MSAA_DISABLED
	add_child(vue)
	var environnement := Environment.new()
	environnement.background_mode = Environment.BG_CLEAR_COLOR
	environnement.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environnement.ambient_light_color = Color(0.72, 0.74, 0.92)
	environnement.ambient_light_energy = 0.75
	var monde := WorldEnvironment.new()
	monde.environment = environnement
	vue.add_child(monde)
	# La lumière principale vient du côté du texte, un peu de dessus.
	var soleil := DirectionalLight3D.new()
	soleil.rotation = Vector3(deg_to_rad(-32.0), deg_to_rad(38.0), 0.0)
	soleil.light_color = Color(1.0, 0.95, 0.86)
	soleil.light_energy = 1.05
	soleil.shadow_enabled = false
	vue.add_child(soleil)
	camera.fov = ANGLE_CAMERA
	vue.add_child(camera)
	vue.add_child(pivot)
	image.texture = vue.get_texture()


func _poser_le_personnage(fiche: DescriptionModele, formes: Array[Node3D]) -> void:
	for ancien in pivot.get_children():
		pivot.remove_child(ancien)
		ancien.queue_free()
	anime = null
	pivot.scale = Vector3.ONE
	# (Un personnage regarde vers -Z, et la caméra est du côté +Z.)
	pivot.rotation.y = PI + VERS_LE_TEXTE
	if fiche != null:
		anime = ModeleAnime.creer(pivot, fiche)
	if anime != null:
		# (Sans arme en main : une tenue garde son épée et son kunai cachés.)
		if not fiche.objets_des_armes.is_empty():
			anime.montrer_objets("")
		var cou := _hauteur_du_cou(fiche)
		var largeur := maxf(_largeur_de_la_tete(fiche, cou), fiche.largeur_portrait)
		_cadrer(cou, _hauteur_du_crane(fiche), largeur, fiche.hauteur_de_vol)
		return
	for forme in formes:
		if forme != null:
			var copie := forme.duplicate() as Node3D
			copie.visible = true
			pivot.add_child(copie)
	_cadrer(1.15, 2.25, 0.0)


# La caméra cadre le personnage des cuisses jusqu'au-dessus de la tête (ou du chapeau). Si la tête
# est trop large (une grande capuche), elle recule : on voit alors un peu plus bas. « vol » : la
# hauteur à laquelle il flotte.
func _cadrer(cou: float, crane: float, largeur_tete: float, vol: float = 0.0) -> void:
	var bas := cou * 0.36
	var haut := crane + (crane - bas) * 0.05
	var proportion := float(vue.size.x) / vue.size.y
	bas = minf(bas, haut - largeur_tete / (PART_TETE_MAX * proportion))
	var distance := (haut - bas) * 0.5 / tan(deg_to_rad(ANGLE_CAMERA) * 0.5)
	camera.position = Vector3(0.0, (haut + bas) * 0.5 + vol, distance)


# La hauteur du bas de la tête (l'os de la tête, au repos).
func _hauteur_du_cou(fiche: DescriptionModele) -> float:
	var squelettes := anime.find_children("*", "Skeleton3D", true, false)
	if not squelettes.is_empty():
		var squelette := squelettes[0] as Skeleton3D
		var os := squelette.find_bone(fiche.os_tete)
		if os >= 0:
			return squelette.get_bone_global_rest(os).origin.y * fiche.echelle
	return 1.0


# La largeur de la tête : la plus large des formes qui sont toutes au-dessus du cou (les cheveux, le
# casque, la capuche, le chapeau). 0 si le personnage est fait d'une seule forme.
func _largeur_de_la_tete(fiche: DescriptionModele, cou: float) -> float:
	var largeur := 0.0
	for noeud in anime.find_children("*", "MeshInstance3D", true, false):
		var forme := noeud as MeshInstance3D
		if forme.mesh == null or not forme.visible or forme.skin == null:
			continue
		var boite := forme.mesh.get_aabb()
		if boite.position.y * fiche.echelle > cou * 0.8:
			largeur = maxf(largeur, boite.size.x * fiche.echelle)
	return largeur


# La hauteur du dessus de la tête : la plus haute des formes de son corps (accrochées à la peau)
# ou de sa tête (un chapeau). Ce qu'il tient en main ne compte pas.
func _hauteur_du_crane(fiche: DescriptionModele) -> float:
	var cou := _hauteur_du_cou(fiche)
	var crane := cou * 1.4
	for noeud in anime.find_children("*", "MeshInstance3D", true, false):
		var forme := noeud as MeshInstance3D
		if forme.mesh == null or not forme.visible:
			continue
		var boite := forme.mesh.get_aabb()
		if forme.skin != null:
			crane = maxf(crane, boite.end.y * fiche.echelle)
			continue
		var attache := forme.get_parent() as BoneAttachment3D
		if attache != null and attache.bone_name == fiche.os_tete:
			crane = maxf(crane, cou + (forme.position.y + boite.end.y) * fiche.echelle)
	return minf(crane, cou * 2.4)
