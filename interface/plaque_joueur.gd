class_name PlaqueJoueur
extends Control
## En haut à gauche de l'écran : le niveau du joueur dans un médaillon (entouré d'un
## anneau qui se remplit avec l'expérience), sa barre de vie, son or et son Essence.
## Étape 594 : sous la barre de vie, la barre d'énergie (BarreEndurance, un nœud à part).
## Tout est dessiné dans _draw(). Étape 494 (style « Verre ») : un disque de verre fumé dont le
## bord d'or se remplit avec l'expérience, une barre fine, et ses points écrits au-dessus.
## Les changements sont animés : la vie perdue laisse une traînée claire qui descend
## un peu après, un soin fait briller la barre en vert, la barre bat quand il reste peu
## de vie, le médaillon brille à chaque niveau, et l'or et l'Essence « sautent ».
## Étape 490 : la barre de vie TREMBLE quand on est touché, et bat comme un cœur sous 25 %.
## Étape 491 : pendant le combat, l'or et l'Essence n'apparaissent que quand ils changent ; ils
## restent affichés au hub, dans les menus et près d'un personnage (ou d'un coffre).
## Le HUD l'appelle avec brancher(joueur).

## Le disque du niveau : son centre, son rayon, et l'épaisseur de l'anneau d'expérience.
const CENTRE_MEDAILLON: Vector2 = Vector2(38.0, 38.0)
const RAYON_MEDAILLON: float = 32.0
const EPAISSEUR_ANNEAU: float = 4.0
## La barre de vie, à droite du disque ; ses points sont écrits au-dessus.
const CADRE_VIE: Rect2 = Rect2(82.0, 36.0, 230.0, 13.0)
const ECART_POINTS: float = 8.0
const TAILLE_POINTS: int = 20
## La ligne de l'or et de l'Essence : où elle commence, et le bas des lettres.
const DEBUT_RESSOURCES: float = 82.0
const LIGNE_RESSOURCES: float = 86.0
const TAILLE_RESSOURCES: int = 20
const ECART_RESSOURCES: float = 26.0
## Un changement les montre pendant ce temps (s) ; ils apparaissent et s'effacent à cette vitesse
## (par seconde) ; et on regarde s'il y a quelqu'un tout près toutes les « ECART_REGARD » s.
const DUREE_RESSOURCES: float = 3.0
const VITESSE_APPARITION: float = 7.0
const VITESSE_EFFACEMENT: float = 2.5
const ECART_REGARD: float = 0.25

const COULEUR_VIE_BASSE: Color = Color(1.0, 0.42, 0.34)
const COULEUR_TRAINEE: Color = Color(1.0, 0.89, 0.7, 0.85)
## Elle tremble quand on perd au moins cette part de la vie : durée (s), et force (pixels) pour un
## petit coup, puis pour un coup qui enlève PART_COUP_FORT de la vie.
const PART_COUP_MIN: float = 0.01
const PART_COUP_FORT: float = 0.2
const DUREE_SECOUSSE: float = 0.4
const SECOUSSE_MIN: float = 3.0
const SECOUSSE_MAX: float = 9.0
## La traînée de la vie perdue attend un peu, puis descend à cette vitesse (part par seconde).
const ATTENTE_TRAINEE: float = 0.35
const VITESSE_TRAINEE: float = 0.7

var joueur: Joueur = null
var barre_endurance: BarreEndurance = null

var _vie: float = 1.0
var _vie_max: float = 1.0
## Les parts de vie dessinées (0 → 1) : la barre et la traînée claire derrière.
var _part_vie: float = 1.0
var _part_trainee: float = 1.0
var _attente_trainee: float = 0.0
## Le soin : la part gagnée en vert, le « +43 » et les petites croix (atelier 3D).
var _soin := SoinDeBarre.new()
var _niveau: int = 1
var _avancement: float = 0.0
var _avancement_dessine: float = 0.0
# L'expérience mise de côté pendant le combat (part du niveau en cours), telle qu'on la dessine.
var _reserve_dessinee: float = 0.0
var _eclat_niveau: float = 0.0
var _or: int = 0
var _essence: int = 0
var _saut_or: float = 0.0
var _saut_essence: float = 0.0
## La secousse de la barre de vie (1 → 0) et sa force (pixels).
var _secousse: float = 0.0
var _force_secousse: float = 0.0
## Combien on voit l'or et l'Essence (0 → 1), et le temps (s) qu'il leur reste à être montrés.
var _vue_or: float = 1.0
var _vue_essence: float = 1.0
var _reste_or: float = DUREE_RESSOURCES
var _reste_essence: float = DUREE_RESSOURCES
var _toujours_montrer: bool = false
var _avant_regard: float = 0.0
## Le temps qui passe (en temps réel), pour les battements et les animations.
var _temps: float = 0.0
var _dernier_instant: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(320.0, 100.0)
	Progression.essence_changee.connect(_quand_essence_change)
	_essence = Progression.essence()
	_dernier_instant = Time.get_ticks_msec() / 1000.0


## Écoute la vie, l'expérience et l'or de ce joueur.
func brancher(nouveau_joueur: Joueur) -> void:
	joueur = nouveau_joueur
	if barre_endurance == null:
		barre_endurance = BarreEndurance.creer(self, joueur.endurance, CADRE_VIE)
	barre_endurance.endurance = joueur.endurance
	var points_de_vie := joueur.points_de_vie
	points_de_vie.points_changes.connect(_quand_vie_change)
	_vie = points_de_vie.actuels
	_vie_max = maxf(points_de_vie.maximum, 1.0)
	_part_vie = _vie / _vie_max
	_part_trainee = _part_vie
	var experience := joueur.experience
	experience.experience_changee.connect(_quand_experience_change)
	experience.niveau_gagne.connect(_quand_niveau_gagne)
	_niveau = experience.niveau
	_avancement = experience.actuelle / maxf(experience.necessaire(), 1.0)
	_avancement_dessine = _avancement
	joueur.or_change.connect(_quand_or_change)
	_or = joueur.or_possede
	queue_redraw()


# Les animations avancent en temps réel : le jeu peut être ralenti (Ressenti) ou en pause.
func _process(_delta: float) -> void:
	var maintenant := Time.get_ticks_msec() / 1000.0
	var dt := clampf(maintenant - _dernier_instant, 0.0, 0.1)
	_dernier_instant = maintenant
	_temps += dt
	var cible := clampf(_vie / _vie_max, 0.0, 1.0)
	# La barre rejoint vite la vraie valeur ; la traînée attend, puis descend doucement.
	# (Après un soin, elle attend un peu : la part gagnée se voit d'abord en vert.)
	_part_vie = _soin.suivre(_part_vie, cible, dt)
	if _attente_trainee > 0.0:
		_attente_trainee -= dt
	else:
		_part_trainee = move_toward(_part_trainee, _part_vie, dt * VITESSE_TRAINEE)
	_part_trainee = maxf(_part_trainee, _part_vie)
	_avancement_dessine = lerpf(_avancement_dessine, _avancement, minf(dt * 8.0, 1.0))
	_suivre_la_reserve(dt)
	_eclat_niveau = maxf(_eclat_niveau - dt * 1.2, 0.0)
	_saut_or = maxf(_saut_or - dt * 4.0, 0.0)
	_saut_essence = maxf(_saut_essence - dt * 4.0, 0.0)
	_secousse = maxf(_secousse - dt / DUREE_SECOUSSE, 0.0)
	_montrer_ou_cacher_les_ressources(dt)
	queue_redraw()


# L'or et l'Essence : là quand ils viennent de changer, ou quand on en a besoin.
func _montrer_ou_cacher_les_ressources(dt: float) -> void:
	_avant_regard -= dt
	if _avant_regard <= 0.0:
		_avant_regard = ECART_REGARD
		_toujours_montrer = _on_en_a_besoin()
	_reste_or = maxf(_reste_or - dt, 0.0)
	_reste_essence = maxf(_reste_essence - dt, 0.0)
	_vue_or = _suivre_la_vue(_vue_or, _toujours_montrer or _reste_or > 0.0, dt)
	_vue_essence = _suivre_la_vue(_vue_essence, _toujours_montrer or _reste_essence > 0.0, dt)


# L'expérience du combat en cours, donnée à la fin de la salle (étape 517) : un arc pâle, au bout de
# l'arc doré, montre déjà où elle mènera.
func _suivre_la_reserve(dt: float) -> void:
	var part := 0.0
	if is_instance_valid(joueur):
		var experience := joueur.experience
		part = experience.reserve / maxf(experience.necessaire(), 1.0)
	_reserve_dessinee = lerpf(_reserve_dessinee, part, minf(dt * 8.0, 1.0))


func _suivre_la_vue(vue: float, montrer: bool, dt: float) -> float:
	if montrer:
		return minf(vue + dt * VITESSE_APPARITION, 1.0)
	return maxf(vue - dt * VITESSE_EFFACEMENT, 0.0)


# Vrai au hub et dans la salle d'essai, quand un menu met le jeu en pause (boutique, montée de
# niveau, menu Pause...), et près d'un personnage ou d'un coffre.
func _on_en_a_besoin() -> bool:
	if not Jeu.en_partie or get_tree().paused:
		return true
	for noeud in get_tree().get_nodes_in_group(&"interactifs"):
		if noeud.has_method("peut_interagir") and noeud.call("peut_interagir"):
			return true
	return false


func _quand_vie_change(actuels: float, maximum: float) -> void:
	if actuels < _vie:
		# Vie perdue : la traînée claire reste un instant à l'ancienne valeur.
		_attente_trainee = ATTENTE_TRAINEE
		_secouer((_vie - actuels) / maxf(maximum, 1.0))
	elif actuels > _vie:
		var part := clampf(actuels / maxf(maximum, 1.0), 0.0, 1.0)
		_soin.noter(_part_vie, part, actuels - _vie, maximum)
	_vie = actuels
	_vie_max = maxf(maximum, 1.0)


# Plus le coup est fort, plus la barre tremble (une brûlure qui dure ne la fait pas trembler).
func _secouer(part_perdue: float) -> void:
	if part_perdue < PART_COUP_MIN:
		return
	var force := lerpf(SECOUSSE_MIN, SECOUSSE_MAX, clampf(part_perdue / PART_COUP_FORT, 0.0, 1.0))
	_force_secousse = maxf(force, _force_secousse * _secousse)
	_secousse = 1.0


func _quand_experience_change(actuelle: float, necessaire: float, niveau: int) -> void:
	if niveau != _niveau:
		# Nouveau niveau : l'anneau repart de zéro.
		_avancement_dessine = 0.0
	_niveau = niveau
	_avancement = clampf(actuelle / maxf(necessaire, 1.0), 0.0, 1.0)


func _quand_niveau_gagne(_nouveau_niveau: int) -> void:
	_eclat_niveau = 1.0


func _quand_or_change(total: int) -> void:
	if total > _or:
		_saut_or = 1.0
	if total != _or:
		_reste_or = DUREE_RESSOURCES
	_or = total


func _quand_essence_change(total: int) -> void:
	if total > _essence:
		_saut_essence = 1.0
	if total != _essence:
		_reste_essence = DUREE_RESSOURCES
	_essence = total


func _draw() -> void:
	_dessiner_vie()
	_dessiner_medaillon()
	var x := DEBUT_RESSOURCES
	if _vue_or > 0.0:
		# (L'Essence prend sa place, en glissant, quand l'or s'efface.)
		var fin := _dessiner_ressource(x, "🪙", str(_or), StyleVerre.DORE, _saut_or, _vue_or)
		x += (fin + ECART_RESSOURCES - x) * _vue_or
	if _vue_essence > 0.0:
		_dessiner_ressource(
			x, "💎", str(_essence), StyleVerre.ESSENCE, _saut_essence, _vue_essence
		)


# La barre de vie : un creux dans le verre, la traînée claire, la vie rouge (un reflet en haut), la
# lueur verte d'un soin, et au-dessus le nombre de points.
func _dessiner_vie() -> void:
	var vie_basse := _part_vie < EffetTouche.PART_VIE_BASSE and _vie > 0.0
	# Vie basse : la barre bat, avec les bords de l'écran.
	var battement := EffetTouche.battement_du_coeur() if vie_basse else 0.0
	_placer_la_barre(battement)
	StyleVerre.dessiner_creux(self, CADRE_VIE, StyleVerre.LISERE.lerp(COULEUR_VIE_BASSE, battement))
	if _part_trainee > _part_vie:
		StyleVerre.remplir_barre(self, CADRE_VIE, _part_trainee, COULEUR_TRAINEE)
	_soin.dessiner_la_part(self, CADRE_VIE, _part_vie, clampf(_vie / _vie_max, 0.0, 1.0))
	if _part_vie > 0.001:
		var couleur := StyleVerre.VIE.lerp(COULEUR_VIE_BASSE, battement * 0.6)
		StyleVerre.remplir_barre(self, CADRE_VIE, _part_vie, couleur)
	var texte := "%d / %d" % [roundi(_vie), roundi(_vie_max)]
	var teinte := Color.WHITE.lerp(COULEUR_VIE_BASSE, battement)
	var police := get_theme_font("font", &"Titre")
	var ici := CADRE_VIE.position - Vector2(-2.0, ECART_POINTS)
	StyleVerre.ecrire(self, police, ici, texte, -1.0, TAILLE_POINTS, teinte)
	# (Le « +43 » d'un soin, juste après ses points de vie.)
	ici.x += police.get_string_size(
		texte, HORIZONTAL_ALIGNMENT_LEFT, -1, TAILLE_POINTS).x + 14.0
	_soin.dessiner_le_reste(
		self, CADRE_VIE, clampf(_vie / _vie_max, 0.0, 1.0), police, ici, TAILLE_POINTS)
	draw_set_transform(Vector2.ZERO)


# La barre tremble (touché) et gonfle un peu à chaque battement (vie basse), depuis son milieu.
func _placer_la_barre(battement: float) -> void:
	var ecart := Vector2.ZERO
	if _secousse > 0.0:
		var force := _force_secousse * _secousse * _secousse
		ecart = Vector2(sin(_temps * 83.0), cos(_temps * 67.0) * 0.7) * force
	var echelle := Vector2(1.0 + 0.02 * battement, 1.0 + 0.16 * battement)
	var milieu := CADRE_VIE.get_center()
	draw_set_transform(milieu * (Vector2.ONE - echelle) + ecart, 0.0, echelle)


# Le disque du niveau : du verre fumé, un bord d'or qui se remplit avec l'expérience, le numéro
# du niveau, et un éclat qui grandit et s'efface à chaque nouveau niveau.
func _dessiner_medaillon() -> void:
	var centre := CENTRE_MEDAILLON
	if _eclat_niveau > 0.0:
		var grandi := RAYON_MEDAILLON + (1.0 - _eclat_niveau) * 24.0
		draw_circle(centre, grandi, Color(StyleVerre.DORE, _eclat_niveau * 0.35), true, -1.0, true)
	StyleVerre.dessiner_disque(self, centre, RAYON_MEDAILLON, Color(StyleVerre.LISERE, 0.28),
		EPAISSEUR_ANNEAU, Color(StyleVerre.DISQUE, 0.86))
	if _avancement_dessine > 0.005:
		var debut := -PI / 2.0
		var fin := debut + TAU * _avancement_dessine
		var nombre_points := maxi(4, roundi(48 * _avancement_dessine))
		draw_arc(centre, RAYON_MEDAILLON - EPAISSEUR_ANNEAU / 2.0, debut, fin, nombre_points,
			StyleVerre.DORE.lerp(Color.WHITE, _eclat_niveau * 0.6), EPAISSEUR_ANNEAU, true)
	var arc := minf(_reserve_dessinee, 1.0 - _avancement_dessine)
	if arc > 0.005:
		var depart := -PI / 2.0 + TAU * _avancement_dessine
		draw_arc(centre, RAYON_MEDAILLON - EPAISSEUR_ANNEAU / 2.0, depart, depart + TAU * arc,
			maxi(4, roundi(48 * arc)), Color(Experience.COULEUR, 0.55), EPAISSEUR_ANNEAU, true)
	var police := get_theme_font("font", &"Titre")
	var taille := 26 if _niveau < 100 else 20
	var grossi := 1.0 + _eclat_niveau * 0.35
	draw_set_transform(centre, 0.0, Vector2(grossi, grossi))
	draw_string(police, Vector2(-RAYON_MEDAILLON, taille * 0.34), str(_niveau),
		HORIZONTAL_ALIGNMENT_CENTER, RAYON_MEDAILLON * 2.0, taille, Color.WHITE)
	draw_set_transform(Vector2.ZERO)


# Une ressource (or, Essence) : son emoji puis son nombre, qui « saute » quand il augmente.
# « vue » : 1 = bien visible, 0 = effacée.
# Renvoie la position x juste après le nombre.
func _dessiner_ressource(x: float, emoji: String, nombre: String, couleur: Color,
		saut: float, vue: float) -> float:
	var police := get_theme_font("font", &"Button")
	var taille := TAILLE_RESSOURCES
	# L'emoji en couleurs (sans contour : il a déjà son dessin).
	draw_string(police, Vector2(x, LIGNE_RESSOURCES), emoji, HORIZONTAL_ALIGNMENT_LEFT, -1, taille,
		Color(1.0, 1.0, 1.0, vue))
	x += police.get_string_size(emoji, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x + 5.0
	var largeur := police.get_string_size(nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
	var grossi := 1.0 + saut * 0.3
	# Le nombre grossit depuis son milieu.
	var milieu := Vector2(x + largeur / 2.0, LIGNE_RESSOURCES - taille * 0.35)
	draw_set_transform(milieu, 0.0, Vector2(grossi, grossi))
	var base := Vector2(-largeur / 2.0, taille * 0.35)
	StyleVerre.ecrire(self, police, base, nombre, -1.0, taille,
		Color(couleur.lerp(Color.WHITE, saut * 0.5), vue))
	draw_set_transform(Vector2.ZERO)
	return x + largeur
