# rouages_tic_tac.gd
# De grands engrenages qui dépassent derrière le mur du fond de l'Horlogerie (étape 460) : ils
# avancent d'une dent à chaque seconde, avec un petit rebond, comme l'aiguille d'une horloge. Deux
# voisins tournent en sens contraires. Pur décor ; ils partagent tous la même forme.
class_name RouagesTicTac
extends Node3D

const DENTS: int = 12
## Une dent toutes les « PAUSE » secondes ; le mouvement dure « DUREE ».
const PAUSE: float = 1.0
const DUREE: float = 0.22

static var _forme: ArrayMesh = null

var roues: Array[MeshInstance3D] = []
var temps: float = 0.0


## Ajoute une roue (son milieu, son rayon). Elle est debout, face à la caméra.
func ajouter(lieu: Vector3, rayon: float) -> void:
	var roue := FormesDecor.montrer(self, _la_forme())
	roue.position = lieu
	roue.scale = Vector3(rayon, rayon, 1.0)
	roues.append(roue)


# Un engrenage de 1 m de rayon, fabriqué une seule fois.
static func _la_forme() -> ArrayMesh:
	if _forme == null:
		var f := FormesDecor.new()
		DessinsRouages.engrenage(f, Transform3D.IDENTITY, 1.0, DENTS, 0.35, DessinsRouages.CUIVRE)
		_forme = f.fermer(FormesDecor.materiau_toon(true))
	return _forme


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	temps += delta
	var dans_la_dent := fmod(temps, PAUSE)
	# Le reste du temps, rien ne bouge : rien à recalculer.
	if dans_la_dent > DUREE + delta:
		return
	var avance := clampf(dans_la_dent / DUREE, 0.0, 1.0)
	# Dépasse un peu la dent, puis revient en place.
	avance += sin(avance * PI) * 0.25
	var angle := TAU / DENTS * (floorf(temps / PAUSE) + avance)
	for i in roues.size():
		roues[i].rotation.z = angle if i % 2 == 0 else -angle
