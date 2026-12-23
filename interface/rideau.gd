# rideau.gd
# Le « rideau » : un écran posé par-dessus tout le jeu (étape 211).
# - Entre deux salles, il se ferme le temps de construire la salle suivante, puis se rouvre : on ne
#   voit plus le petit arrêt pendant la construction. Depuis l'étape 493, c'est un pan de verre
#   sombre qui traverse l'écran (PanDeVerre), à la place du fondu au noir.
# - À l'entrée d'un monde, il reste fermé avec « Chargement… » pendant le préchauffage
#   (voir GardeMateriaux.prechauffer) : les shaders se fabriquent à l'abri des regards.
#   Depuis l'étape 459, une image du jeu en pleine action remplit alors l'écran
#   (ImagesChargement), et « Chargement… » est écrit tout en bas.
# Tout est construit en code ; il est caché tant qu'on ne s'en sert pas.
class_name Rideau
extends CanvasLayer

# Au-dessus de toute l'interface du jeu.
const COUCHE: int = 90

var fond := ColorRect.new()
var image := ImagesChargement.new()
var texte := Label.new()
var verre := PanDeVerre.new()
var fondu: Tween = null


func _init() -> void:
	layer = COUCHE
	visible = false
	# Le fondu continue même quand le jeu est en pause.
	process_mode = Node.PROCESS_MODE_ALWAYS
	fond.color = Color.BLACK
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Le rideau fermé arrête les clics (on ne clique pas « à travers »).
	fond.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fond)
	fond.add_child(image)
	texte.text = "Chargement…"
	texte.theme_type_variation = &"SousTitre"
	texte.set_anchors_preset(Control.PRESET_FULL_RECT)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte.visible = false
	fond.add_child(texte)
	add_child(verre)


# Ferme le rideau tout de suite (écran noir), avec ou sans le texte « Chargement… ».
func fermer_tout_de_suite(avec_texte: bool) -> void:
	_arreter_fondu()
	verre.visible = false
	fond.visible = true
	texte.visible = avec_texte
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte.offset_bottom = 0.0
	if not avec_texte:
		image.oublier()
	elif image.montrer():
		texte.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		texte.offset_bottom = -36.0
	fond.modulate.a = 1.0
	visible = true


# Ferme le rideau en « duree » secondes (le pan de verre entre et couvre l'écran).
# « await rideau.fermer(...) » attend que tout soit couvert.
func fermer(duree: float) -> void:
	_arreter_fondu()
	fond.visible = false
	verre.avancee = 0.0
	verre.visible = true
	visible = true
	fondu = _nouveau_fondu(verre, "avancee", 1.0, duree)
	# Un minuteur plutôt que la fin du fondu : il se termine toujours, même si le fondu
	# est arrêté entre-temps (sinon, celui qui attend resterait bloqué).
	await get_tree().create_timer(duree, true, false, true).timeout


# Attend que l'image ait été montrée assez longtemps pour être vue (rien à attendre sans image).
func laisser_voir_l_image() -> void:
	var reste := image.reste_a_voir()
	if reste > 0.0:
		await get_tree().create_timer(reste, true, false, true).timeout


# Rouvre le rideau en « duree » secondes (le pan de verre s'en va, ou l'image s'efface), puis
# le cache.
func ouvrir(duree: float) -> void:
	_arreter_fondu()
	if verre.visible:
		verre.avancee = 1.0
		fondu = _nouveau_fondu(verre, "avancee", 2.0, duree)
	else:
		fondu = _nouveau_fondu(fond, "modulate:a", 0.0, duree)
	fondu.tween_callback(_cacher)


func _nouveau_fondu(objet: Control, reglage: String, valeur: float, duree: float) -> Tween:
	var tween := create_tween()
	# En temps réel : le ralenti du jeu (Ressenti) ne ralentit pas le rideau.
	tween.set_ignore_time_scale(true)
	tween.tween_property(objet, reglage, valeur, maxf(duree, 0.01))
	return tween


func _arreter_fondu() -> void:
	if fondu != null and fondu.is_valid():
		fondu.kill()
	fondu = null


func _cacher() -> void:
	visible = false
	verre.visible = false
	fond.visible = true
	texte.visible = false
	image.oublier()
