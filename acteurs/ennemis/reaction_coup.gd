# reaction_coup.gd
# Comment un ennemi ACCUSE un coup (étape 401, demande du 18/12/2026), pareil pour TOUS les
# ennemis (Ennemi.recevoir_coup appelle ReactionCoup.reagir) :
# 1. un FLASH BLANC très court (Ennemi.temps_flash : le voile blanc posé par
#    Ennemi._mettre_a_jour_visuel ; il existait déjà, il est juste plus bref) ;
# 2. des ÉTINCELLES qui jaillissent du côté d'où vient le coup, de la COULEUR de l'élément du
#    coup (plusieurs éléments : des étincelles de chaque couleur ; sans élément : blanc doré) ;
# 3. un RECUL du corps : un modèle 3D se penche loin du coup (il pivote sur ses pieds), une
#    forme simple glisse un peu en arrière ; puis il revient, comme un ressort ;
# 4. un TREMBLEMENT très bref ;
# 5. un corps ÉLASTIQUE (étape 486, demande du 23/12/2026) : il s'écrase sous l'impact (plus bas et
#    plus large), rebondit un peu trop haut, puis reprend sa forme.
# Le recul « physique » (l'ennemi est poussé : Ennemi.recul) existait déjà : ceci est visuel.
# Étape 406 : un coup qui projette (Attaque.projection) lance aussi ProjectionEnnemi.
# Un nœud « ReactionCoup » est ajouté à l'ennemi au 1er coup reçu (puis réutilisé) : il anime le
# corps, puis s'endort (set_process(false)) jusqu'au coup suivant.
# Pour ne gêner aucune autre animation : sur un modèle 3D, on ne touche qu'à l'instance du
# fichier (ModeleAnime.instance_modele, libre chez les ennemis) ; sur une forme simple, on
# décale « Corps » (x et z) et on change sa taille, le tout retiré à la fin.
class_name ReactionCoup
extends Node

const NOM_NOEUD: String = "ReactionCoup"
## Durée (s) du flash blanc.
const DUREE_FLASH: float = 0.1
## Durée (s) du recul du corps (aller, puis retour en ressort).
const DUREE_RECUL: float = 0.32
## Part de DUREE_RECUL pour partir en arrière (le reste : le retour).
const PART_ALLER: float = 0.2
## Angle (radians, ≈ 17°) dont un modèle 3D se penche en arrière.
const ANGLE_RECUL: float = 0.3
## Distance (m) dont une forme simple glisse en arrière.
const GLISSADE_RECUL: float = 0.18
## Durée (s) et force (m) du tremblement.
const DUREE_TREMBLEMENT: float = 0.16
const FORCE_TREMBLEMENT: float = 0.05
## L'écrasement : la part de sa hauteur qu'il perd au plus fort, et celle de largeur qu'il gagne.
const ECRASEMENT: float = 0.3
const ELARGISSEMENT: float = 0.2
## Temps (s) pour s'écraser, puis pour reprendre sa forme en rebondissant.
const DUREE_ECRASEMENT: float = 0.05
const DUREE_REBOND: float = 0.34
## Couleur des étincelles d'un coup sans élément.
const COULEUR_SANS_ELEMENT: Color = Color(1.0, 0.93, 0.75)
## Nombre d'émetteurs d'étincelles réutilisés à tour de rôle (beaucoup de coups = pas lent).
const EMETTEURS_MAX: int = 12
## Distance (m) devant le corps, côté coup, où naissent les étincelles.
const AVANCE_ETINCELLES: float = 0.35

# Les émetteurs d'étincelles (partagés par tous les ennemis) et le prochain à servir.
static var _emetteurs: Array[CPUParticles3D] = []
static var _prochain: int = 0
static var _forme_etincelle: BoxMesh = null
# Les couleurs des étincelles déjà préparées, par liste d'éléments.
static var _degrades: Dictionary = {}

var ennemi: Ennemi = null
# Temps (s) depuis le dernier coup reçu.
var temps: float = 0.0
# Force de la réaction (1 = normale ; moins pour un gros ennemi qui résiste au recul).
var force: float = 1.0
# Direction du coup (au sol, du frappeur vers l'ennemi).
var sens: Vector3 = Vector3.FORWARD
# Forme simple : décalage posé sur « Corps » à l'image précédente (retiré ensuite).
var decalage_pose: Vector3 = Vector3.ZERO
# Forme simple : sa taille avant le coup, et celle qu'on lui a donnée à l'image précédente (zéro =
# on n'y touche pas).
var taille_avant: Vector3 = Vector3.ZERO
var taille_posee: Vector3 = Vector3.ZERO


# Appelée par Ennemi.recevoir_coup à chaque coup reçu.
static func reagir(cible: Ennemi, coup: Coup) -> void:
	cible.temps_flash = DUREE_FLASH
	BarreBreak.quand_coup_recu(cible)
	ObjetSoinSpeciale.noter(cible, coup)
	# Son modèle accuse le coup (animation du fichier), s'il n'est pas en train d'attaquer.
	if cible.modele_anime != null and cible.modele != null and cible.etat == Ennemi.Etat.POURSUITE:
		cible.modele_anime.jouer_action(cible.modele.anim_touche, 0.4, false)
	var direction := _sens_du_coup(cible, coup)
	# La foudre inverse le tapis roulant sous lui (Horlogerie, étape 461).
	SolMouvant.quand_coup_recu(cible.global_position, coup)
	if coup.degats > 0.0:
		_etinceler(cible, direction, coup.elements)
	var noeud := cible.get_node_or_null(NOM_NOEUD) as ReactionCoup
	if noeud == null:
		noeud = ReactionCoup.new()
		noeud.name = NOM_NOEUD
		noeud.ennemi = cible
		cible.add_child(noeud)
	noeud.commencer(direction, _force_contre(cible, coup))
	# Un coup qui PROJETTE (la Boule de feu, étape 406) : après le coup (dégâts et recul posés,
	# l'ennemi peut-être vaincu), il s'envole (ProjectionEnnemi).
	if coup.projection > 0.0:
		var par_combo := coup.partie == Arme.Partie.COMBO and coup.source is Joueur
		noeud._projeter_apres_le_coup.call_deferred(direction, coup.projection, coup.source,
			par_combo)


# (Différé : le coup est fini.) La source a pu disparaître entre-temps : Variant.
func _projeter_apres_le_coup(direction: Vector3, distance: float, source: Variant,
		par_combo: bool) -> void:
	var lanceur: Node3D = source as Node3D if is_instance_valid(source) else null
	ProjectionEnnemi.projeter(ennemi, direction, distance, lanceur, par_combo)


# D'où vient le coup : sa direction, sinon du frappeur vers l'ennemi.
static func _sens_du_coup(cible: Ennemi, coup: Coup) -> Vector3:
	var direction := Vector3(coup.direction.x, 0.0, coup.direction.z)
	if direction.length() < 0.01 and is_instance_valid(coup.source):
		direction = cible.global_position - coup.source.global_position
		direction.y = 0.0
	if direction.length() < 0.01:
		return -cible.direction_regard()
	return direction.normalized()


# Un ennemi qui résiste au recul (boss, golem...) bouge moins ; un coup qui pousse ou qui
# interrompt le fait bouger plus.
static func _force_contre(cible: Ennemi, coup: Coup) -> float:
	var valeur := 1.0 - 0.7 * cible.resistance_recul
	if not cible.interrompu_par_les_coups:
		valeur *= 0.5
	if coup.recul > 0.0 or coup.interrompt:
		valeur *= 1.3
	return clampf(valeur, 0.25, 1.3)


func commencer(direction: Vector3, nouvelle_force: float) -> void:
	sens = direction
	force = nouvelle_force
	temps = 0.0
	_rendre_la_taille()
	if ennemi.corps != null and ennemi.modele_anime == null:
		taille_avant = ennemi.corps.scale
	set_process(true)


func _process(delta: float) -> void:
	if not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		_finir()
		return
	temps += delta
	if temps >= maxf(DUREE_RECUL, DUREE_ECRASEMENT + DUREE_REBOND):
		_finir()
		return
	var tremble := _tremblement() * FORCE_TREMBLEMENT * force
	var modele := ennemi.modele_anime
	if modele != null and modele.instance_modele != null and modele.visible:
		_pencher_le_modele(modele, tremble)
	else:
		_decaler_le_corps(sens * GLISSADE_RECUL * force * _recul() + tremble)
		_ecraser_le_corps()


# 0 → 1 (il part en arrière) puis retour à 0 avec un petit rebond vers l'avant (un ressort).
func _recul() -> float:
	var t := temps / DUREE_RECUL
	if t >= 1.0:
		return 0.0
	if t < PART_ALLER:
		return sin(t / PART_ALLER * PI * 0.5)
	var r := (t - PART_ALLER) / (1.0 - PART_ALLER)
	return (1.0 - r) * (1.0 - r) * cos(r * PI * 1.5)


# Sa forme en ce moment (1 = normale) : plus bas et plus large sous l'impact (force 1), puis il
# dépasse sa taille, et se calme : une boule de caoutchouc.
func _forme_ecrasee() -> Vector3:
	var part := 0.0
	if temps < DUREE_ECRASEMENT:
		part = sin(temps / DUREE_ECRASEMENT * PI * 0.5)
	else:
		var r := minf((temps - DUREE_ECRASEMENT) / DUREE_REBOND, 1.0)
		part = (1.0 - r) * (1.0 - r) * cos(r * PI * 2.5)
	part *= minf(force, 1.0)
	return Vector3(1.0 + ELARGISSEMENT * part, 1.0 - ECRASEMENT * part, 1.0 + ELARGISSEMENT * part)


# Un tremblement rapide qui s'éteint (au sol, en mètres pour une force de 1).
func _tremblement() -> Vector3:
	if temps >= DUREE_TREMBLEMENT:
		return Vector3.ZERO
	var reste := 1.0 - temps / DUREE_TREMBLEMENT
	var cote := Vector3(-sens.z, 0.0, sens.x)
	return (cote * sin(temps * 95.0) + sens * 0.5 * cos(temps * 70.0)) * reste


# Modèle 3D : il se penche loin du coup, en pivotant sur ses pieds, et tremble.
func _pencher_le_modele(modele: ModeleAnime, tremble: Vector3) -> void:
	# Les directions du monde, dans le repère du modèle (qui a sa taille et peut être retourné).
	var vers_le_modele := modele.global_transform.basis.inverse()
	var local := vers_le_modele * sens
	local.y = 0.0
	if local.length() < 0.001:
		return
	# Tourner autour de l'axe « haut × sens » penche le haut du corps vers « sens ».
	var axe := Vector3.UP.cross(local.normalized()).normalized()
	var penche := Basis(axe, ANGLE_RECUL * force * _recul())
	# Écrasé dans son propre repère (les pieds ne bougent pas), puis penché.
	penche *= Basis.from_scale(_forme_ecrasee())
	modele.instance_modele.transform = Transform3D(penche, vers_le_modele * tremble)


# Forme simple : « Corps » est décalé (x et z seulement) ; on retire le décalage d'avant.
func _decaler_le_corps(decalage_monde: Vector3) -> void:
	var corps := ennemi.corps
	if corps == null:
		return
	var local := ennemi.global_transform.basis.inverse() * decalage_monde
	local.y = 0.0
	corps.position += local - decalage_pose
	decalage_pose = local


# Forme simple : « Corps » s'écrase. Si une autre animation change sa taille en même temps (le boss
# qui bondit, l'anneau qui rentre sous terre...), on lui laisse la main.
func _ecraser_le_corps() -> void:
	var corps := ennemi.corps
	if corps == null or taille_avant == Vector3.ZERO:
		return
	if taille_posee != Vector3.ZERO and not corps.scale.is_equal_approx(taille_posee):
		taille_avant = Vector3.ZERO
		taille_posee = Vector3.ZERO
		return
	taille_posee = taille_avant * _forme_ecrasee()
	corps.scale = taille_posee


# Rend sa taille à une forme simple (si personne d'autre ne l'a changée entre-temps).
func _rendre_la_taille() -> void:
	var corps := ennemi.corps
	if corps != null and taille_posee != Vector3.ZERO \
			and corps.scale.is_equal_approx(taille_posee):
		corps.scale = taille_avant
	taille_avant = Vector3.ZERO
	taille_posee = Vector3.ZERO


func _finir() -> void:
	set_process(false)
	if not is_instance_valid(ennemi):
		return
	var modele := ennemi.modele_anime
	if modele != null and modele.instance_modele != null:
		modele.instance_modele.transform = Transform3D.IDENTITY
	if ennemi.corps != null:
		ennemi.corps.position -= decalage_pose
	decalage_pose = Vector3.ZERO
	_rendre_la_taille()


# --- Les étincelles --------------------------------------------------------------------

# Une gerbe d'étincelles, du côté d'où vient le coup, à mi-hauteur du corps.
static func _etinceler(cible: Ennemi, direction: Vector3, elements: Array[Element]) -> void:
	var lieu := cible.get_parent()
	if lieu == null or cible.corps == null:
		return
	var milieu := cible.corps.global_transform * cible.corps.get_aabb().get_center()
	# (Un ennemi en l'air : là où est son corps.)
	var plus_haut := 3.0 + ProjectionEnnemi.hauteur_de(cible)
	var hauteur := clampf(milieu.y - cible.global_position.y, 0.4, plus_haut)
	etinceler(lieu, cible.global_position + Vector3.UP * hauteur - direction * AVANCE_ETINCELLES,
		direction, elements)


# La gerbe elle-même, à ce point (aussi pour le héros touché : EffetTouche, étape 484).
static func etinceler(lieu: Node, point: Vector3, direction: Vector3, elements: Array[Element],
		couleur_sans_element: Color = COULEUR_SANS_ELEMENT) -> void:
	if lieu == null:
		return
	var emetteur := _emetteur_dans(lieu)
	emetteur.global_position = point
	# Elles repartent vers le frappeur, un peu vers le haut.
	emetteur.direction = Vector3(-direction.x, 0.6, -direction.z).normalized()
	emetteur.color_initial_ramp = _degrade_de(elements, couleur_sans_element)
	emetteur.restart()


# Le prochain émetteur, dans ce lieu (un nouveau si l'ancien a disparu avec sa salle).
static func _emetteur_dans(lieu: Node) -> CPUParticles3D:
	_prochain = (_prochain + 1) % EMETTEURS_MAX
	while _emetteurs.size() < EMETTEURS_MAX:
		_emetteurs.append(null)
	var emetteur: CPUParticles3D = _emetteurs[_prochain]
	if is_instance_valid(emetteur) and emetteur.get_parent() == lieu:
		return emetteur
	if is_instance_valid(emetteur):
		emetteur.queue_free()
	emetteur = _nouvel_emetteur()
	lieu.add_child(emetteur)
	_emetteurs[_prochain] = emetteur
	return emetteur


static func _nouvel_emetteur() -> CPUParticles3D:
	var emetteur := CPUParticles3D.new()
	# (Placé et réglé AVANT d'entrer dans l'arbre : sinon il émet tout de suite.)
	emetteur.emitting = false
	emetteur.one_shot = true
	emetteur.top_level = true
	emetteur.local_coords = false
	emetteur.amount = 10
	emetteur.lifetime = 0.35
	emetteur.explosiveness = 1.0
	emetteur.mesh = _forme()
	emetteur.spread = 55.0
	emetteur.initial_velocity_min = 3.0
	emetteur.initial_velocity_max = 6.5
	emetteur.gravity = Vector3(0.0, -12.0, 0.0)
	emetteur.damping_min = 2.0
	emetteur.damping_max = 4.0
	# Chaque étincelle s'allonge dans le sens où elle file.
	emetteur.particle_flag_align_y = true
	emetteur.scale_amount_min = 0.7
	emetteur.scale_amount_max = 1.3
	var retrecir := Curve.new()
	retrecir.add_point(Vector2(0.0, 1.0))
	retrecir.add_point(Vector2(1.0, 0.0))
	emetteur.scale_amount_curve = retrecir
	emetteur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return emetteur


# Une étincelle : un petit bâtonnet lumineux, qui prend la couleur de la particule.
static func _forme() -> BoxMesh:
	if _forme_etincelle == null:
		_forme_etincelle = BoxMesh.new()
		_forme_etincelle.size = Vector3(0.035, 0.2, 0.035)
		var materiau := StandardMaterial3D.new()
		materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materiau.vertex_color_use_as_albedo = true
		materiau.albedo_color = Color.WHITE
		_forme_etincelle.material = materiau
		GardeMateriaux.garder(materiau)
	return _forme_etincelle


# Les couleurs tirées au hasard pour chaque étincelle : une part par élément du coup.
static func _degrade_de(elements: Array[Element], couleur_sans_element: Color) -> Gradient:
	var couleurs: Array[Color] = []
	for element in elements:
		if element != null and not couleurs.has(element.couleur):
			couleurs.append(element.couleur)
	if couleurs.is_empty():
		couleurs.append(couleur_sans_element)
	var cle := str(couleurs)
	if _degrades.has(cle):
		return _degrades[cle] as Gradient
	var degrade := Gradient.new()
	degrade.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var parts := PackedFloat32Array()
	var teintes := PackedColorArray()
	for i in couleurs.size():
		parts.append(float(i) / couleurs.size())
		# Un peu plus claires que l'élément : elles brillent.
		teintes.append(couleurs[i].lerp(Color.WHITE, 0.25))
	degrade.offsets = parts
	degrade.colors = teintes
	_degrades[cle] = degrade
	return degrade
