# theatre_coup.gd
# Le petit théâtre du maître d'armes (étape 588) : le héros joue un coup en 3D, en boucle, sur un
# squelette qui réagit comme dans le jeu (il tombe, il vole, il est attiré...).
# C'est une DÉMONSTRATION : aucune règle du jeu ici, pas de vrai héros ni de vrai ennemi. Les deux
# modèles sont posés dans un monde à part (SubViewport avec own_world_3d) ; ScenesDesCoups dit ce
# qui se passe, et quand. Le héros part de x = 0 et regarde vers +X ; la caméra est du côté +Z et
# suit les deux.
# Les effets de lumière sont ceux du jeu (acteurs/effets/sorts/). Pas en coop : là-bas, tout effet
# posé est recopié chez les autres joueurs.
class_name TheatreCoup
extends Control

## Ce qui peut arriver à la cible (voir "cible" dans ScenesDesCoups).
const REACTIONS: Array[String] = [
	"souleve", "vole", "revient", "attire", "tombe", "cloue", "emporte", "plonge", "marche", "recule",
	"frappe",
]
const FICHE_HEROS: DescriptionModele = preload("res://donnees/modeles/chevalier.tres")
const FICHE_CIBLE: DescriptionModele = preload("res://donnees/modeles/squelette.tres")
const DOSSIER_EFFETS: String = "res://acteurs/effets/sorts/%s.tscn"
const DOSSIER_OBJETS: String = "res://acteurs/projectiles/%s.tscn"

## L'image est dessinée plus grande que sa place : elle reste nette sur un téléphone.
const FINESSE: float = 2.0
const ANGLE_CAMERA: float = 30.0
const PENCHE_CAMERA: float = 0.27
## Ce que la caméra laisse de libre à gauche et à droite des deux personnages (m).
const MARGE_COTES: float = 1.5
## La taille d'un personnage, casque compris, avec un peu d'air (m).
const TAILLE: float = 2.6
## La caméra voit venir les sauts et les courses du héros (s).
const AVANCE_CAMERA: float = 0.22
## Le temps (s) avant le coup, puis après la dernière chose qui se passe ; et le fondu entre deux.
const PAUSE_AVANT: float = 0.6
const PAUSE_APRES: float = 1.5
const FONDU: float = 0.16
## Couché, un corps est au-dessus du sol de l'épaisseur de son dos.
const HAUTEUR_COUCHE: float = 0.2
const COUCHE: float = -PI * 0.5
const HAUTEUR_MAIN: float = 1.05
const PIVOT_TOUR: float = 0.75
const VITESSE_TIR: float = 10.0
const FOND := Color(0.035, 0.045, 0.07)
const SOL := Color(0.12, 0.14, 0.19)


# Un projectile du coup : il part, il vole, il touche.
class Tir extends RefCounted:
	var noeud: Node3D = null
	var debut: float = 0.0
	var duree: float = 0.3
	var fin: float = 0.3
	var depart: Vector3 = Vector3.ZERO
	var ecart: float = 0.0
	var tourne: float = 0.0


var attaque: Attaque = null
var arme: Arme = null
var fiche: Dictionary = {}
var temps: float = 0.0
var fin: float = 1.0
# Ce qui doit se passer : [quand, quoi faire], du premier au dernier.
var moments: Array = []
var prochain: int = 0
var tirs: Array[Tir] = []
# Le héros se retourne (-1), et d'où il part (il change quand il se téléporte).
var sens: float = 1.0
var base_heros: float = 0.0
# Ses pieds, au-dessus du sol (m).
var hauteur_heros: float = 0.0
var animation_cible: Tween = null
var en_fondu: bool = false

var image := TextureRect.new()
var vue: SubViewport = null
var scene := Node3D.new()
var camera := Camera3D.new()
var place_heros := Node3D.new()
var place_cible := Node3D.new()
var ombres: Array[MeshInstance3D] = []
var heros: ModeleAnime = null
var cible: ModeleAnime = null
var chaine: LameHarpon = null
# Où regarde la caméra : le milieu (x), et le haut de ce qu'elle doit montrer (y).
var centre: Vector2 = Vector2.ZERO
var demi_largeur: float = 2.0


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_PASS
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(image)
	resized.connect(_adapter)


# Le fond, sous l'image (on le voit pendant le fondu entre deux fois).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FOND)


func montrer(le_coup: Attaque, l_arme: Arme) -> void:
	attaque = le_coup
	arme = l_arme
	fiche = ScenesDesCoups.de(attaque)
	_construire_la_scene()
	_adapter()
	var lumiere := Options.luminosite
	image.self_modulate = Color(lumiere, lumiere, lumiere)
	_recommencer()


func _process(delta: float) -> void:
	if vue == null or not is_visible_in_tree():
		return
	temps += delta
	while prochain < moments.size() and temps >= float(moments[prochain][0]):
		var action: Callable = moments[prochain][1]
		prochain += 1
		action.call()
	_placer_le_heros(delta)
	if cible != null:
		cible.mettre_a_jour(delta, 0.0)
	_avancer_les_tirs(delta)
	_tendre_la_chaine()
	_poser_les_ombres()
	_filmer(delta)
	if temps >= fin and not en_fondu:
		_enchainer()


# --- Le déroulé --------------------------------------------------------------------------

# Remet tout le monde à sa place, et prépare la liste de ce qui va se passer.
func _recommencer() -> void:
	en_fondu = false
	if animation_cible != null:
		animation_cible.kill()
	for tir in tirs:
		if is_instance_valid(tir.noeud):
			tir.noeud.queue_free()
	tirs.clear()
	moments.clear()
	prochain = 0
	sens = 1.0
	base_heros = 0.0
	var ecart := float(fiche["ecart"])
	place_heros.position = Vector3.ZERO
	place_cible.position = Vector3(ecart, 0.0, 0.0)
	place_cible.rotation = Vector3.ZERO
	place_cible.visible = not bool(fiche.get("sans_cible", false))
	if heros != null:
		heros.arreter_action()
		heros.voiler(Color.TRANSPARENT)
	if cible != null:
		cible.arreter_action()
		cible.voiler(Color.TRANSPARENT)
	var avant := float(fiche.get("avant", 0.0))
	temps = -PAUSE_AVANT - avant
	_mettre_la_cible_en_place(-avant)
	_prevoir_le_heros()
	_prevoir_la_cible(_prevoir_les_tirs(ecart))
	_prevoir_les_effets()
	moments.sort_custom(func(a: Array, b: Array) -> bool:
		if is_equal_approx(float(a[0]), float(b[0])):
			return int(a[2]) < int(b[2])
		return float(a[0]) < float(b[0]))
	var derniere := attaque.duree_preparation + attaque.duree_active + attaque.duree_recuperation
	for moment: Array in moments:
		derniere = maxf(derniere, float(moment[0]))
	fin = derniere + PAUSE_APRES
	_filmer(1000.0)


# Un court fondu, puis tout recommence.
func _enchainer() -> void:
	en_fondu = true
	var fondu := create_tween().set_ignore_time_scale(true)
	fondu.tween_property(image, "modulate:a", 0.0, FONDU)
	fondu.tween_callback(_recommencer)
	fondu.tween_property(image, "modulate:a", 1.0, FONDU)


# (Le rang garde l'ordre de deux choses prévues au même instant.)
func _prevoir(quand: float, action: Callable) -> void:
	moments.append([quand, action, moments.size()])


# Un coup qui demande un ennemi à terre, en l'air ou déjà projeté : il l'est avant que ça commence.
func _mettre_la_cible_en_place(quand: float) -> void:
	if attaque.demande & 1 != 0:
		place_cible.rotation.z = COUCHE
		place_cible.position.y = HAUTEUR_COUCHE
	elif attaque.demande & 2 != 0:
		_prevoir(quand, _faire_reagir.bind("emporte", 1.2))
	elif attaque.demande & 4 != 0:
		_prevoir(quand, _faire_reagir.bind("vole", 2.4))


func _prevoir_le_heros() -> void:
	var animations: Array = fiche.get("anime", [])
	for etape: Array in animations:
		_prevoir(float(etape[0]), _animer.bind(str(etape[1]), float(etape[2])))
	if fiche.has("boucle"):
		var tour: Array = fiche["boucle"]
		_prevoir(float(tour[0]), func() -> void:
			if heros != null and heros.a_l_animation(str(tour[1])):
				heros.jouer_en_boucle(str(tour[1]), float(tour[2]), float(tour[3])))
	if animations.is_empty() and not fiche.has("boucle"):
		_prevoir(0.0, func() -> void:
			if heros != null:
				heros.jouer_attaque(attaque))
	if fiche.has("finale") and attaque.attaque_finale != null:
		_prevoir(float(fiche["finale"]), func() -> void:
			if heros != null:
				heros.jouer_attaque(attaque.attaque_finale))
	if fiche.has("retourne_a"):
		_prevoir(float(fiche["retourne_a"]), _se_retourner.bind(-1.0))
	if fiche.has("ombre"):
		var ombre: Array = fiche["ombre"]
		_prevoir(float(ombre[0]), _voiler_le_heros.bind(Joueur.COULEUR_OMBRE))
		_prevoir(float(ombre[1]), _voiler_le_heros.bind(Color.TRANSPARENT))
	for saut: Array in fiche.get("saute_a", []):
		_prevoir(float(saut[0]), _sauter_a.bind(float(saut[1]), float(saut[2])))


# Prépare les projectiles. Renvoie les moments où ils touchent.
func _prevoir_les_tirs(ecart: float) -> Array:
	if attaque.scene_projectile == null:
		return []
	var reglages: Dictionary = fiche.get("tir", {})
	var nombre := maxi(attaque.nombre_projectiles, 1)
	var touches: Array = []
	for i in nombre:
		var tir := Tir.new()
		var rang := i - (nombre - 1) / 2.0
		tir.depart = Vector3(0.6, HAUTEUR_MAIN, 0.0)
		tir.ecart = rang * float(reglages.get("eventail", 0.45))
		if bool(reglages.get("escadron", false)):
			# (Trois à gauche, trois à droite, qui se croisent sur la cible.)
			var cote := 1.0 if i % 2 == 0 else -1.0
			tir.depart = Vector3(0.1 - 0.35 * (i >> 1), 0.8 + 0.45 * (i >> 1), cote * 1.5)
			tir.ecart = 0.0
		tir.debut = attaque.duree_preparation + i * float(reglages.get("intervalle", 0.0))
		var vitesse := float(reglages.get("vitesse", VITESSE_TIR))
		tir.duree = (ecart - tir.depart.x) / vitesse
		tir.fin = tir.debut + tir.duree
		var touche := tir.fin
		if reglages.has("colle"):
			touche += float(reglages["colle"])
			tir.fin = touche
		if reglages.has("tourne"):
			tir.fin += float(reglages["tourne"])
		var forme := _sortir_la_forme(attaque.scene_projectile)
		if forme != null:
			tir.noeud = forme
			tir.tourne = deg_to_rad(float(forme.get_meta(&"tour", 0.0)))
			forme.visible = bool(reglages.get("escadron", false))
			forme.position = tir.depart
			scene.add_child(forme)
		tirs.append(tir)
		touches.append(touche)
	return touches


# Les touches, puis ce qu'elles font à la cible.
func _prevoir_la_cible(touches_des_tirs: Array) -> void:
	var touches: Array = fiche.get("coups", [])
	var decalage := 0.0
	if not touches_des_tirs.is_empty() and not fiche.has("coups"):
		touches = touches_des_tirs
		decalage = float(touches[0])
	for touche: float in touches:
		_prevoir(touche, _toucher)
	if fiche.has("explosion") and not touches.is_empty():
		var a_chaque_tir := decalage > 0.0
		for touche: float in (touches if a_chaque_tir else [touches[-1]]):
			_prevoir(touche, _exploser)
	if fiche.has("cible"):
		for etape: Array in fiche["cible"]:
			_prevoir(float(etape[0]) + decalage,
				_faire_reagir.bind(str(etape[1]), float(etape[2])))
	elif not touches.is_empty():
		_prevoir(float(touches[-1]), _reagir_selon_les_etiquettes)


func _prevoir_les_effets() -> void:
	for trace: Array in fiche.get("traces", []):
		_prevoir(float(trace[0]), _tracer.bind(trace))
	for effet: Array in fiche.get("effets", []):
		_prevoir(float(effet[0]), func() -> void:
			var lieu := place_heros if str(effet[3]) == "heros" else place_cible
			_poser_effet(str(effet[1]), float(effet[2]), lieu.position))
	if fiche.has("pose"):
		_prevoir(float((fiche["pose"] as Array)[0]), _poser_un_objet.bind(fiche["pose"]))


# --- Le héros ----------------------------------------------------------------------------

func _animer(nom: String, duree: float) -> void:
	if heros != null and heros.a_l_animation(nom):
		heros.jouer_action(nom, duree)
	elif heros != null:
		heros.jouer_attaque(attaque)


func _voiler_le_heros(couleur: Color) -> void:
	if heros != null:
		heros.voiler(couleur)


func _se_retourner(nouveau_sens: float) -> void:
	sens = nouveau_sens


# Il réapparaît à cette distance de la cible (derrière elle), tourné de ce côté.
func _sauter_a(distance: float, nouveau_sens: float) -> void:
	var arrivee := place_cible.position.x + distance if place_cible.visible else distance
	base_heros = arrivee - _avancee(temps)
	sens = nouveau_sens


# Le chemin fait par le héros jusqu'à cet instant (sans les téléportations).
func _avancee(instant: float) -> float:
	var total := 0.0
	for etape: Array in fiche["heros"]:
		total += float(etape[2]) * _part(etape, instant)
	return total


# Et à quelle hauteur sont ses pieds.
func _hauteur(instant: float) -> float:
	var total := 0.0
	for etape: Array in fiche["heros"]:
		var part := _part(etape, instant)
		total += float(etape[3]) * part + float(etape[4]) * 4.0 * part * (1.0 - part)
	return maxf(total, 0.0)


func _part(etape: Array, instant: float) -> float:
	var debut := float(etape[0])
	return clampf((instant - debut) / maxf(float(etape[1]) - debut, 0.01), 0.0, 1.0)


func _placer_le_heros(delta: float) -> void:
	var avant := place_heros.position.x
	place_heros.position.x = base_heros + _avancee(temps)
	place_heros.rotation.y = -PI * 0.5 * sens
	hauteur_heros = _hauteur(temps)
	if heros == null:
		return
	var tour := _tours_faits("tours")
	var vrille := _tours_faits("vrilles")
	heros.pivoter_en_avant(tour, PIVOT_TOUR if tour != 0.0 else 0.0, hauteur_heros, true, vrille)
	var vitesse := absf(place_heros.position.x - avant) / maxf(delta, 0.001)
	heros.mettre_a_jour(delta, minf(vitesse, 8.0) if hauteur_heros < 0.05 else 0.0)


# L'angle fait par ses tours en ce moment (0 avant et après : il est droit).
func _tours_faits(nom: String) -> float:
	for etape: Array in fiche.get(nom, []):
		var part := _part(etape, temps)
		if part > 0.0 and part < 1.0:
			return TAU * float(etape[2]) * part
	return 0.0


# --- La cible ----------------------------------------------------------------------------

func _toucher() -> void:
	if cible == null:
		return
	if place_cible.rotation.z > COUCHE * 0.5:
		cible.jouer_action(FICHE_CIBLE.anim_touche, 0.4)
	cible.voiler(Color(1.0, 1.0, 1.0, 0.75))
	var eclat := cible.create_tween().set_ignore_time_scale(true)
	eclat.tween_interval(0.07)
	eclat.tween_callback(cible.voiler.bind(Color.TRANSPARENT))
	# (Même couchée, elle sursaute.)
	cible.position.y = 0.0
	var sursaut := cible.create_tween().set_ignore_time_scale(true)
	sursaut.tween_property(cible, "position:y", 0.07, 0.04)
	sursaut.tween_property(cible, "position:y", 0.0, 0.1)


func _reagir_selon_les_etiquettes() -> void:
	if attaque.a_l_effet(Attaque.EFFET_PROJETTE):
		_faire_reagir("vole", 3.2)
	elif attaque.a_l_effet(Attaque.EFFET_EN_L_AIR):
		_faire_reagir("souleve", 1.0)
	elif attaque.a_l_effet(Attaque.EFFET_ATTIRE):
		_faire_reagir("attire", 1.3)
	elif attaque.a_l_effet(Attaque.EFFET_A_TERRE):
		_faire_reagir("tombe", 0.0)
	else:
		_faire_reagir("recule", 0.25)


# Une des REACTIONS. « combien » : des mètres (vers la droite, vers le haut, ou l'écart avec le
# héros).
func _faire_reagir(quoi: String, combien: float) -> void:
	if animation_cible != null:
		animation_cible.kill()
	animation_cible = create_tween().set_ignore_time_scale(true)
	var lieu := place_cible.position
	match quoi:
		"souleve":
			_figer_la_cible()
			_deplacer("position:y", lieu.y + combien, 0.18, Tween.EASE_OUT)
			animation_cible.parallel().tween_property(place_cible, "rotation:z", COUCHE * 0.6, 0.3)
			animation_cible.tween_interval(0.3)
			_retomber(0.26)
		"vole":
			_figer_la_cible()
			_deplacer("position:x", lieu.x + combien, 0.55, Tween.EASE_OUT)
			animation_cible.parallel().tween_property(place_cible, "rotation:z", COUCHE, 0.3)
			animation_cible.parallel().tween_property(place_cible, "position:y",
				maxf(lieu.y, 0.9), 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			animation_cible.parallel().tween_property(place_cible, "position:y", HAUTEUR_COUCHE,
				0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.24)
			animation_cible.tween_callback(_soulever_la_poussiere)
		"revient", "attire":
			var but := lieu.x - combien
			if quoi == "attire":
				but = place_heros.position.x + combien
			_deplacer("position:x", but, 0.3, Tween.EASE_IN_OUT)
			if place_cible.rotation.z < COUCHE * 0.5 or quoi == "revient":
				animation_cible.parallel().tween_property(place_cible, "position:y", HAUTEUR_COUCHE, 0.3)
				animation_cible.parallel().tween_property(place_cible, "rotation:z", COUCHE, 0.2)
		"tombe":
			_figer_la_cible()
			_retomber(0.22)
		"cloue":
			place_cible.rotation.z = COUCHE
			_deplacer("position:y", HAUTEUR_COUCHE + 0.3, 0.08, Tween.EASE_OUT)
			_deplacer("position:y", HAUTEUR_COUCHE, 0.12, Tween.EASE_IN)
		"emporte":
			_figer_la_cible()
			_deplacer("position:y", lieu.y + combien, 0.36, Tween.EASE_OUT)
			animation_cible.tween_interval(3.0)
		"plonge":
			_deplacer("position:y", combien, 0.4, Tween.EASE_IN)
			animation_cible.parallel().tween_property(place_cible, "rotation:z", COUCHE, 0.4)
		"marche":
			if cible != null:
				cible.jouer_en_boucle(FICHE_CIBLE.anim_marche, 0.8, 0.95)
			animation_cible.tween_property(place_cible, "position:x", lieu.x + combien, 0.95)
		"recule":
			_deplacer("position:x", lieu.x + combien, 0.16, Tween.EASE_OUT)
		"frappe":
			if cible != null:
				cible.jouer_action(FICHE_CIBLE.anim_taille, 0.85)


func _deplacer(quoi: String, but: float, duree: float, allure: Tween.EaseType) -> void:
	animation_cible.tween_property(place_cible, quoi, but, duree) \
		.set_ease(allure).set_trans(Tween.TRANS_QUAD)


# Elle finit couchée au sol.
func _retomber(duree: float) -> void:
	_deplacer("position:y", HAUTEUR_COUCHE, duree, Tween.EASE_IN)
	animation_cible.parallel().tween_property(place_cible, "rotation:z", COUCHE, duree)
	animation_cible.tween_callback(_soulever_la_poussiere)


# En l'air ou à terre, elle garde la pose du coup reçu.
func _figer_la_cible() -> void:
	if cible != null:
		cible.figer(FICHE_CIBLE.anim_touche, 0.35, 6.0)


func _soulever_la_poussiere() -> void:
	_poser_effet("impact_chute", 0.9, place_cible.position)


# --- Les objets et les effets ------------------------------------------------------------

# La forme d'un projectile ou d'un objet posé, sans rien de ce qui le fait agir.
func _sortir_la_forme(modele: PackedScene) -> Node3D:
	if modele == null:
		return null
	var entier := modele.instantiate()
	var forme := entier.get_node_or_null("Forme") as Node3D
	var porteur: Node3D = null
	if forme != null:
		entier.remove_child(forme)
		forme.owner = null
		porteur = Node3D.new()
		porteur.add_child(forme)
		# (Un projectile avance vers -Z : ici, vers la droite.)
		porteur.rotation.y = -PI * 0.5
		var tour: Variant = entier.get(&"rotation_forme")
		porteur.set_meta(&"tour", float(tour) if tour != null else 0.0)
		# La grue de papier vole dépliée, sans son talisman.
		var grue := forme.get_node_or_null("Grue") as Node3D
		if grue != null:
			grue.visible = true
			(forme.get_node("Talisman") as Node3D).visible = false
	entier.free()
	return porteur


func _avancer_les_tirs(delta: float) -> void:
	var reglages: Dictionary = fiche.get("tir", {})
	for tir in tirs:
		if not is_instance_valid(tir.noeud):
			continue
		var forme := tir.noeud.get_child(0) as Node3D
		if tir.tourne != 0.0:
			forme.rotate_y(tir.tourne * delta)
		if temps < tir.debut:
			continue
		tir.noeud.visible = true
		if forme is FormeCorbeau:
			(forme as FormeCorbeau).file = true
		var but := place_cible.position + Vector3(0.0, 0.95 if _debout() else 0.35, 0.0)
		var part := (temps - tir.debut) / tir.duree
		if temps <= tir.fin:
			if reglages.has("colle"):
				# (Planté sur elle, du côté de la caméra : on le voit brûler.)
				but += Vector3(-0.3, 0.05, 0.34)
			tir.noeud.position = tir.depart.lerp(but, minf(part, 1.0))
			tir.noeud.position.z += sin(PI * minf(part, 1.0)) * tir.ecart
			continue
		var retour := (temps - tir.fin) / tir.duree
		if bool(reglages.get("revient", false)) and retour < 1.0:
			tir.noeud.position = but.lerp(place_heros.position + Vector3.UP * HAUTEUR_MAIN, retour)
			continue
		tir.noeud.queue_free()


func _debout() -> bool:
	return place_cible.rotation.z > COUCHE * 0.5


# « pose » : [quand, scène, où, durée].
func _poser_un_objet(pose: Array) -> void:
	var objet := _sortir_la_forme(load(DOSSIER_OBJETS % str(pose[1])) as PackedScene)
	if objet == null:
		return
	match str(pose[2]):
		"cible":
			place_cible.add_child(objet)
			objet.position = Vector3(-0.2, 1.1, 0.0)
		"heros":
			scene.add_child(objet)
			objet.position = Vector3(place_heros.position.x, 0.05, 0.0)
		_:
			scene.add_child(objet)
			objet.position = Vector3(0.0, 0.05, 0.0)
	var attente := objet.create_tween().set_ignore_time_scale(true)
	attente.tween_interval(float(pose[3]))
	attente.tween_callback(objet.queue_free)


func _exploser() -> void:
	var lieu := place_cible.position
	if fiche.has("pose") and str((fiche["pose"] as Array)[2]) == "depart":
		lieu = Vector3.ZERO
	_poser_effet("impact_feu", float(fiche["explosion"]) * 0.7, lieu + Vector3.UP * 0.4)


func _poser_effet(nom: String, taille: float, lieu: Vector3) -> void:
	if Reseau.en_coop():
		return
	var modele := load(DOSSIER_EFFETS % nom) as PackedScene
	var teinte := Color.TRANSPARENT
	if nom == "impact_chute":
		teinte = ImpactChute.COULEUR_SANS_DECOR
	elif nom in ["lancer_sort", "impact_etoile"]:
		teinte = attaque.couleur_affichee()
	if nom == "impact_etoile":
		# (À la hauteur du coup, comme en jeu : au ras du sol, le sol le couperait.)
		lieu += Vector3.UP * (0.95 if _debout() else 0.6)
	var effet := EffetPonctuel.creer(modele, scene, Vector3(lieu.x, maxf(lieu.y, 0.0), lieu.z),
		taille, teinte)
	var fumee := effet.get_node_or_null("Fumee") as Node3D if effet != null else null
	if nom == "impact_etoile" and fumee != null:
		# (Sa fumée sombre, vue de côté sur ce fond de nuit, ferait un trou noir.)
		fumee.visible = false
	if effet is EffetAtelier:
		# (Les effets de l'atelier 3D regardent vers +Z.)
		effet.rotation.y = PI * 0.5 * sens
	elif effet is EntailleSol:
		effet.rotation.y = -PI * 0.5 * sens


# « trace » : [quand, scène, taille, hauteur, inclinaison, roulis].
func _tracer(trace: Array) -> void:
	if Reseau.en_coop():
		return
	var taille := float(trace[2])
	var devant := Vector3(sens, 0.0, 0.0)
	var haut := Vector3.UP.rotated(Vector3.RIGHT, -deg_to_rad(float(trace[4])))
	var base := Basis(devant, haut, devant.cross(haut))
	var milieu := place_heros.position + Vector3.UP * (float(trace[3]) + hauteur_heros * 0.5)
	var roulis := float(trace[5])
	if roulis != 0.0:
		# Une branche du X : le milieu de l'arc (son haut) passe au croisement, devant lui.
		base = Basis.IDENTITY.rotated(Vector3.BACK, deg_to_rad(roulis))
		if roulis < 0.0:
			base = Basis(-base.x, base.y, -base.z)
		milieu += devant * 1.2 - base.y * taille * 1.42
	TraceLame.poser(load(DOSSIER_EFFETS % str(trace[1])) as PackedScene, scene, milieu, base, taille,
		attaque.couleur_affichee())


# Le Harpon de lame : l'épée part de sa main au bout de sa chaîne, attrape la cible et la ramène.
func _tendre_la_chaine() -> void:
	if not fiche.has("chaine"):
		return
	var instants: Array = fiche["chaine"]
	var depart := float(instants[0])
	var lancee := temps > depart and temps < float(instants[1])
	if lancee != (chaine != null):
		if lancee:
			chaine = LameHarpon.new()
			scene.add_child(chaine)
		else:
			chaine.queue_free()
			chaine = null
		if heros != null:
			# (L'épée n'est plus dans sa main pendant qu'elle vole.)
			heros.montrer_objets("" if lancee else arme.identifiant)
	if chaine == null:
		return
	var main := _main_du_heros()
	var touche := float((fiche["coups"] as Array)[0])
	var part := clampf((temps - depart) / maxf(touche - depart, 0.01), 0.0, 1.0)
	var but := place_cible.position + Vector3(-0.6, 0.9 if _debout() else 0.5, 0.0)
	var pointe := main.lerp(but, part)
	chaine.placer(main, pointe, Vector3.RIGHT, (pointe.x - main.x) * 5.0)


# Où est sa main droite en ce moment (l'os de son squelette).
func _main_du_heros() -> Vector3:
	if heros != null and heros.instance_modele != null:
		for trouve in heros.instance_modele.find_children("*", "Skeleton3D", true, false):
			var squelette := trouve as Skeleton3D
			var os_main := squelette.find_bone(heros.description.os_main_droite)
			if os_main >= 0:
				return squelette.global_transform * squelette.get_bone_global_pose(os_main).origin
	return place_heros.position + Vector3(0.4, HAUTEUR_MAIN, 0.0)


# --- Le décor et la caméra ----------------------------------------------------------------

func _construire_la_scene() -> void:
	vue = SubViewport.new()
	vue.own_world_3d = true
	vue.msaa_3d = Viewport.MSAA_DISABLED
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vue)
	image.texture = vue.get_texture()
	var environnement := Environment.new()
	environnement.background_mode = Environment.BG_COLOR
	environnement.background_color = FOND
	environnement.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environnement.ambient_light_color = Color(0.72, 0.74, 0.92)
	environnement.ambient_light_energy = 0.7
	var monde := WorldEnvironment.new()
	monde.environment = environnement
	vue.add_child(monde)
	var soleil := DirectionalLight3D.new()
	soleil.rotation = Vector3(deg_to_rad(-42.0), deg_to_rad(28.0), 0.0)
	soleil.light_color = Color(1.0, 0.95, 0.86)
	soleil.light_energy = 1.05
	soleil.shadow_enabled = false
	vue.add_child(soleil)
	camera.fov = ANGLE_CAMERA
	vue.add_child(camera)
	vue.add_child(scene)
	_construire_le_sol()
	_construire_le_fond()
	scene.add_child(place_heros)
	scene.add_child(place_cible)
	heros = ModeleAnime.creer(place_heros, Tenue.modele_choisi(FICHE_HEROS))
	if heros != null:
		heros.montrer_objets(arme.identifiant)
	# La cible regarde le héros (vers la gauche).
	var tournee := Node3D.new()
	tournee.rotation.y = PI * 0.5
	place_cible.add_child(tournee)
	cible = ModeleAnime.creer(tournee, FICHE_CIBLE)
	for i in 2:
		var ombre := MeshInstance3D.new()
		var plaque := PlaneMesh.new()
		plaque.size = Vector2(1.5, 1.5)
		ombre.mesh = plaque
		var noir := _matiere(Color(0.0, 0.0, 0.0, 0.6))
		noir.albedo_texture = MateriauxEffets.image_ronde()
		ombre.material_override = noir
		scene.add_child(ombre)
		ombres.append(ombre)


# Une scène ronde et sombre, et une piste graduée d'un trait d'or par mètre : on voit les distances.
func _construire_le_sol() -> void:
	var sol := MeshInstance3D.new()
	var disque := CylinderMesh.new()
	disque.top_radius = 13.0
	disque.bottom_radius = 13.0
	disque.height = 0.2
	sol.mesh = disque
	var matiere := StandardMaterial3D.new()
	matiere.albedo_color = SOL
	matiere.roughness = 1.0
	matiere.metallic_specular = 0.0
	sol.material_override = matiere
	sol.position = Vector3(2.0, -0.1, 0.0)
	scene.add_child(sol)
	var barre := BoxMesh.new()
	barre.size = Vector3(1.0, 0.012, 1.0)
	var traits_d_or := MultiMesh.new()
	traits_d_or.transform_format = MultiMesh.TRANSFORM_3D
	traits_d_or.mesh = barre
	traits_d_or.instance_count = 23
	for i in 21:
		traits_d_or.set_instance_transform(i, Transform3D(
			Basis.from_scale(Vector3(0.03, 1.0, 0.5)), Vector3(i - 8.0, 0.008, 1.35)))
	for i in 2:
		traits_d_or.set_instance_transform(21 + i, Transform3D(
			Basis.from_scale(Vector3(20.0, 1.0, 0.04)), Vector3(2.0, 0.008, 1.6 - 3.2 * i)))
	var piste := MultiMeshInstance3D.new()
	piste.multimesh = traits_d_or
	piste.material_override = _matiere(Color(StyleVerre.DORE, 0.42))
	scene.add_child(piste)


# Derrière eux, une grande lueur bleutée cerclée d'or, comme un projecteur sur un rideau de nuit.
func _construire_le_fond() -> void:
	for i in 2:
		var lueur := MeshInstance3D.new()
		var plaque := QuadMesh.new()
		plaque.size = Vector2(17.0, 11.0) if i == 0 else Vector2(8.6, 8.6)
		lueur.mesh = plaque
		var matiere := _matiere(Color(0.3, 0.38, 0.6, 0.5) if i == 0 else Color(StyleVerre.DORE, 0.3))
		matiere.albedo_texture = (
			MateriauxEffets.image_ronde() if i == 0 else MateriauxEffets.image_anneau())
		lueur.material_override = matiere
		lueur.position = Vector3(2.0, 2.4, -7.0 + 0.1 * i)
		scene.add_child(lueur)


func _matiere(couleur: Color) -> StandardMaterial3D:
	var matiere := StandardMaterial3D.new()
	matiere.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	matiere.albedo_color = couleur
	if couleur.a < 1.0:
		matiere.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return matiere


func _poser_les_ombres() -> void:
	ombres[0].position = Vector3(place_heros.position.x, 0.02, 0.0)
	ombres[1].visible = place_cible.visible
	# (Couchée, son corps est devant ses pieds.)
	var couchee := clampf(place_cible.rotation.z / COUCHE, 0.0, 1.0)
	ombres[1].position = Vector3(place_cible.position.x + 0.7 * couchee, 0.02, 0.0)
	ombres[1].scale.x = 1.0 + 0.5 * couchee


# La caméra garde les deux dans l'image, du sol jusqu'au plus haut des deux. Elle recule vite (rien
# n'est coupé) et se rapproche doucement.
func _filmer(delta: float) -> void:
	var a := place_heros.position.x
	var bientot := base_heros + _avancee(temps + AVANCE_CAMERA)
	var gauche := minf(a, bientot)
	var droite := maxf(a, bientot)
	if place_cible.visible:
		# (Couchée, sa tête est loin de ses pieds.)
		var b := place_cible.position.x
		gauche = minf(gauche, b)
		droite = maxf(droite, b + 1.4 * clampf(place_cible.rotation.z / COUCHE, 0.0, 1.0))
	var haut := maxf(place_cible.position.y, hauteur_heros)
	haut = maxf(haut, _hauteur(temps + AVANCE_CAMERA)) + TAILLE
	var large := (droite - gauche) * 0.5 + MARGE_COTES
	var vite := 1.0 - exp(-20.0 * delta)
	var doucement := 1.0 - exp(-4.0 * delta)
	centre.x = lerpf(centre.x, (gauche + droite) * 0.5, vite)
	centre.y = lerpf(centre.y, haut, vite if haut > centre.y else doucement)
	demi_largeur = lerpf(demi_largeur, large, vite if large > demi_largeur else doucement)
	var demi_angle := tan(deg_to_rad(ANGLE_CAMERA) * 0.5)
	var proportion := size.x / maxf(size.y, 1.0)
	var demi_hauteur := (centre.y + 0.35) * 0.5
	var visible_en_haut := maxf(demi_hauteur, demi_largeur / proportion)
	var distance := visible_en_haut / demi_angle
	# (S'il reste de la place en hauteur, elle va un peu plus au-dessus d'eux qu'en dessous.)
	var regarde := Vector3(
		centre.x, demi_hauteur - 0.4 + (visible_en_haut - demi_hauteur) * 0.3, 0.0)
	camera.position = regarde + Vector3(0.0, sin(PENCHE_CAMERA), cos(PENCHE_CAMERA)) * distance
	camera.rotation = Vector3(-PENCHE_CAMERA, 0.0, 0.0)


func _adapter() -> void:
	if vue != null and size.x > 1.0:
		vue.size = Vector2i(size * FINESSE)
