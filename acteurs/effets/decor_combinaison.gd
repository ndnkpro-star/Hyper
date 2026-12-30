# decor_combinaison.gd
# LE DÉCOR D'UNE SCÈNE DE COMBINAISON (étape 630, demande du 30/12/2026 : « j'ai l'impression que
# c'est toujours la même animation »). Chaque combinaison a déjà son geste ; elle a maintenant aussi
# ses effets autour du héros : la tornade de feu qui se lève, l'eau qui jaillit en cercle, les
# éclairs qui tombent... La liste est dans sa fiche (SceneCombinaison.pieces).
# Posé par CinematiqueCombinaison au début du geste, il disparaît avec elle. Il reste droit (il ne
# tourne pas avec le héros) et ne fait que du dessin.
class_name DecorCombinaison
extends Node3D

const COUP: float = 0.933

# Ce qui est encore à poser : [moment (s), la pièce, sa place].
var a_poser: Array[Array] = []
var poses: Array[ModeleEffet] = []
var jusqu_au_coup: Array[ModeleEffet] = []
var temps: float = 0.0


## Prépare le décor de cette fiche autour de « lieu » (le héros).
static func monter(scene: Node3D, fiche: SceneCombinaison, lieu: Vector3) -> DecorCombinaison:
	var decor := DecorCombinaison.new()
	decor.top_level = true
	decor.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	scene.add_child(decor)
	decor.global_transform = Transform3D(Basis.IDENTITY, lieu)
	for piece in fiche.pieces:
		for i in piece.nombre:
			var angle := _angle(piece, i)
			var ou := piece.place + Vector3(cos(angle), 0.0, sin(angle)) * piece.rayon
			decor.a_poser.append([piece.moment + i * piece.ecart, piece, ou])
	return decor


# En cercle, en partant du fond ; avec une « ouverture », en arc de la gauche à la droite, vide du
# côté de la caméra (z positif).
static func _angle(piece: PieceDeScene, i: int) -> float:
	if piece.ouverture <= 0.0 or piece.nombre < 2:
		return -PI / 2.0 + TAU * i / float(piece.nombre)
	var arc := TAU - deg_to_rad(piece.ouverture)
	return -PI / 2.0 - arc / 2.0 + arc * i / float(piece.nombre - 1)


# (Au temps réel : le jeu est en pause, et un ralenti a pu rester derrière lui.)
func _process(delta: float) -> void:
	temps += delta / maxf(Engine.time_scale, 0.01)
	var reste: Array[Array] = []
	for prevu in a_poser:
		if temps >= float(prevu[0]):
			_poser(prevu[1] as PieceDeScene, prevu[2] as Vector3)
		else:
			reste.append(prevu)
	a_poser = reste
	if temps >= COUP and not jusqu_au_coup.is_empty():
		for modele in jusqu_au_coup:
			modele.queue_free()
			poses.erase(modele)
		jusqu_au_coup.clear()


func _poser(piece: PieceDeScene, ou: Vector3) -> void:
	var modele := ModeleEffet.creer(self, piece.fichier)
	if modele == null:
		return
	modele.position = ou
	modele.scale = Vector3.ONE * piece.taille
	if not piece.objets_caches.is_empty():
		modele.cacher(piece.objets_caches)
	if piece.teinte.a > 0.0:
		modele.teinter(piece.teinte, piece.teinte_franche)
	if piece.animation_en_boucle.is_empty():
		modele.jouer(piece.animation, piece.duree)
	else:
		modele.enchainer(piece.animation, piece.animation_en_boucle)
	poses.append(modele)
	if piece.jusqu_au_coup:
		jusqu_au_coup.append(modele)


## Tout rentre sous terre en « duree » secondes (le retour).
func replier(duree: float) -> void:
	a_poser.clear()
	for modele in poses:
		var animation := modele.create_tween().set_ignore_time_scale(true)
		animation.tween_property(modele, "scale", Vector3.ONE * 0.01, duree) \
			.set_ease(Tween.EASE_IN)
