# modele_effet.gd
# Le modèle d'un effet visuel fait dans l'atelier 3D (étape 434, commande docs/EFFETS_SORTS.md) :
# un fichier .glb de petites formes animées une à une (sans squelette), toutes minuscules
# (« invisibles ») hors animation, sauf ses objets FIXES (une trace au sol, la tige du
# Paratonnerre...), visibles tout le temps.
# - ModeleEffet.creer(parent, fichier) le pose (null si le fichier n'est pas là : le jeu garde
#   alors son ancien effet) ; jouer(animation, duree, en_boucle) le joue ; faire_fondre(objets)
#   efface peu à peu des objets fixes (opacité) ; arreter() coupe tout.
# - Une forme minuscule est quand même dessinée par le téléphone (et un effet en a jusqu'à 120) : à
#   chaque image, celles qui sont « invisibles » en ce moment sont cachées (étape 468).
# - Ses formes passent en style toon SANS contour (des braises qui rétrécissent deviendraient des
#   points noirs), et ne font pas d'ombre (sauf si on le demande).
# - Coop : dans un effet de sort (EffetSort), il est recopié chez les coéquipiers par les reflets
#   (RefletsReseau : son fichier, puis son animation du moment).
class_name ModeleEffet
extends Node3D

# En dessous de cette échelle, une forme ne se voit pas : on la cache (aucun dessin).
const ECHELLE_INVISIBLE: float = 0.01

# Les copies « toon » des matériaux des fichiers, partagées par tous les effets (clé : le
# matériau du fichier et la force de sa lueur), et leurs copies transparentes (traces qui fondent).
static var _copies: Dictionary = {}
static var _copies_fondues: Dictionary = {}
static var _copies_teintees: Dictionary = {}

# Le fichier (chemin res://...), le modèle tiré du fichier et son lecteur d'animations.
var fichier: String = ""
var instance: Node3D = null
var lecteur: AnimationPlayer = null
# Ses formes (sauf celles que « cacher » a retirées) ; « tri_fait » : l'animation est finie, plus
# rien ne bouge.
var formes: Array[MeshInstance3D] = []
var tri_fait: bool = false


# Pose le modèle de ce fichier dans « parent » (à l'origine du parent). « force_lueur » : × la
# lueur des formes ; « ombres » : faux = elles ne font pas d'ombre (effets lumineux).
static func creer(
	parent: Node, chemin: String, force_lueur: float = 1.0, ombres: bool = false
) -> ModeleEffet:
	if parent == null or chemin.is_empty() or not ResourceLoader.exists(chemin):
		return null
	var scene := load(chemin) as PackedScene
	if scene == null:
		return null
	var modele := ModeleEffet.new()
	modele.name = "ModeleEffet"
	modele.fichier = chemin
	modele.instance = scene.instantiate() as Node3D
	if modele.instance == null:
		modele.free()
		return null
	modele.add_child(modele.instance)
	modele._preparer_materiaux(force_lueur, ombres)
	for noeud in modele.instance.find_children("*", "AnimationPlayer", true, false):
		modele.lecteur = noeud as AnimationPlayer
		break
	parent.add_child(modele)
	return modele


func a_l_animation(nom: String) -> bool:
	return lecteur != null and lecteur.has_animation(nom)


# Joue une animation du fichier. « duree » (s) : sa durée voulue (0 = celle du fichier) ;
# « en_boucle » : elle recommence sans fin (jusqu'à arreter()). Rend sa durée réelle (0 si
# l'animation n'existe pas).
# « fondu » (s) : passer en douceur de la pose du moment à cette animation (0 = tout de suite).
func jouer(
	nom: String, duree: float = 0.0, en_boucle: bool = false, fondu: float = 0.0
) -> float:
	if not a_l_animation(nom):
		return 0.0
	var anim := lecteur.get_animation(nom)
	if en_boucle:
		anim.loop_mode = Animation.LOOP_LINEAR
	var longueur := maxf(anim.length, 0.01)
	lecteur.speed_scale = longueur / duree if duree > 0.0 else 1.0
	if fondu <= 0.0:
		lecteur.stop()
	lecteur.play(nom, fondu if fondu > 0.0 else -1.0)
	return longueur / lecteur.speed_scale


# Joue « debut » une fois, puis « boucle » sans fin (jusqu'à la prochaine animation).
func enchainer(debut: String, boucle: String) -> void:
	jouer(debut)
	if a_l_animation(boucle):
		lecteur.get_animation(boucle).loop_mode = Animation.LOOP_LINEAR
		lecteur.queue(boucle)


# Pose le modèle À CÔTÉ de ce porteur (dans la même salle, à ses pieds) au lieu de dans son effet :
# quand l'effet est retiré d'un coup (un statut qui finit), le modèle a encore le temps de
# s'éteindre (finir()). C'est à l'effet de le replacer à chaque image.
static func creer_a_cote(porteur: Node3D, chemin: String) -> ModeleEffet:
	if porteur == null or not porteur.is_inside_tree():
		return null
	var modele := creer(porteur.get_parent(), chemin)
	if modele == null:
		return null
	modele.top_level = true
	modele.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	modele.global_position = porteur.global_position
	return modele


# Joue sa dernière animation, puis disparaît tout seul.
func finir(nom: String = "Fin") -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	var attente := jouer(nom)
	if attente <= 0.0:
		queue_free()
		return
	var fin := create_tween()
	fin.tween_interval(attente)
	fin.tween_callback(queue_free)


# Change la vitesse de l'animation en cours (1 = normale), ex. un grésillement plus vif.
func changer_vitesse(vitesse: float) -> void:
	if lecteur != null:
		lecteur.speed_scale = maxf(vitesse, 0.01)


# Coupe l'animation et cache tout (un sort coupé : rien ne doit rester figé en l'air).
func arreter() -> void:
	if lecteur != null and lecteur.is_playing():
		lecteur.stop()
	visible = false


# Cache des objets du fichier (ex. une trace qu'on ne veut pas).
func cacher(noms: PackedStringArray) -> void:
	for nom in noms:
		var objet := instance.find_child(nom, true, false) as Node3D
		if objet != null:
			objet.visible = false
			if objet is MeshInstance3D:
				formes.erase(objet)


# Change les couleurs de l'effet (étape 630) sans toucher au fichier : les couleurs franches
# prennent « franche », les plus pâles prennent « pale », le blanc reste blanc.
func teinter(pale: Color, franche: Color) -> void:
	for forme in formes:
		if forme.mesh == null:
			continue
		for i in forme.mesh.get_surface_count():
			var materiau := forme.get_active_material(i) as BaseMaterial3D
			if materiau != null and materiau.emission.s > 0.05:
				var voulue := franche if materiau.emission.s > 0.9 else pale
				forme.set_surface_override_material(i, _copie_teintee(materiau, voulue))


# Cache les formes minuscules du moment, remontre celles qui ont grandi. Quand l'animation est
# finie, un dernier tri suffit (il ne reste que les objets fixes).
func _process(_delta: float) -> void:
	var en_cours := lecteur != null and lecteur.is_playing()
	if not en_cours and tri_fait:
		return
	tri_fait = not en_cours
	for forme in formes:
		var echelle := forme.scale.abs()
		var se_voit := maxf(echelle.x, maxf(echelle.y, echelle.z)) > ECHELLE_INVISIBLE
		if forme.visible != se_voit:
			forme.visible = se_voit


# Fait fondre des objets fixes : ils restent entiers « attente » s, puis s'effacent en « duree » s.
func faire_fondre(noms: PackedStringArray, attente: float, duree: float) -> void:
	for nom in noms:
		var objet := instance.find_child(nom, true, false)
		if objet == null:
			continue
		var formes: Array[Node] = objet.find_children("*", "MeshInstance3D", true, false)
		if objet is MeshInstance3D:
			formes.append(objet)
		for trouve in formes:
			var forme := trouve as MeshInstance3D
			if forme.mesh == null:
				continue
			for i in forme.mesh.get_surface_count():
				var source := forme.get_active_material(i) as BaseMaterial3D
				if source == null:
					continue
				var materiau := _copie_fondue(source)
				forme.set_surface_override_material(i, materiau)
				var fonte := create_tween()
				fonte.tween_interval(maxf(attente, 0.0))
				fonte.tween_property(materiau, "albedo_color:a", 0.0, maxf(duree, 0.05)) \
					.set_ease(Tween.EASE_IN)


# Reflet de la coop : suit l'animation que joue l'effet chez son joueur.
func suivre_a_distance(nom: String, position_animation: float, vitesse: float) -> void:
	if not a_l_animation(nom):
		return
	lecteur.speed_scale = vitesse
	if lecteur.current_animation != nom:
		lecteur.play(nom)
	if absf(lecteur.current_animation_position - position_animation) > 0.25:
		lecteur.seek(position_animation, true)


# Chaque matériau du fichier est remplacé par sa copie « toon » (partagée par tous les effets).
func _preparer_materiaux(force_lueur: float, ombres: bool) -> void:
	for trouve in instance.find_children("*", "MeshInstance3D", true, false):
		var forme := trouve as MeshInstance3D
		formes.append(forme)
		if not ombres:
			forme.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if forme.mesh == null:
			continue
		for i in forme.mesh.get_surface_count():
			var materiau := forme.get_active_material(i) as BaseMaterial3D
			if materiau != null:
				forme.set_surface_override_material(i, _copie_toon(materiau, force_lueur))


static func _copie_toon(materiau: BaseMaterial3D, force_lueur: float) -> BaseMaterial3D:
	var cle := "%d|%.2f" % [materiau.get_instance_id(), force_lueur]
	if not _copies.has(cle):
		var copie := materiau.duplicate() as BaseMaterial3D
		StyleToon.rendre_toon(copie)
		copie.emission_energy_multiplier *= force_lueur
		GardeMateriaux.garder(copie)
		_copies[cle] = copie
	return _copies[cle] as BaseMaterial3D


static func _copie_teintee(materiau: BaseMaterial3D, couleur: Color) -> BaseMaterial3D:
	var cle := "%d|%s" % [materiau.get_instance_id(), couleur.to_html()]
	if not _copies_teintees.has(cle):
		var copie := materiau.duplicate() as BaseMaterial3D
		copie.emission = couleur
		_copies_teintees[cle] = copie
	return _copies_teintees[cle] as BaseMaterial3D


# Une copie transparente, à cet effet seulement (son opacité est animée) ; la version
# transparente du matériau est préparée une fois (même programme de dessin pour toutes).
static func _copie_fondue(materiau: BaseMaterial3D) -> BaseMaterial3D:
	if not _copies_fondues.has(materiau):
		var copie := materiau.duplicate() as BaseMaterial3D
		copie.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		GardeMateriaux.garder(copie)
		_copies_fondues[materiau] = copie
	return (_copies_fondues[materiau] as BaseMaterial3D).duplicate() as BaseMaterial3D
