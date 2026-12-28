# forme_corbeau.gd
# Le DESSIN d'un corbeau tranchant (étape 582, coup « Meurtre de corbeaux » de l'arme de jet) : le
# modèle de l'atelier 3D, « la faucille » (28/12/2026).
# Sur place, il bat lentement des ailes (« Sur_place ») ; quand il file sur sa cible, ailes
# rabattues et presque immobiles (« Vol »), il laisse derrière lui une fine traînée violette
# (TraineeCorbeau).
# C'est le nœud « Forme » de sa scène : en coop, les autres téléphones le recopient avec ce
# script. (Là-bas, personne ne dit « file » : il le comprend à sa vitesse.)
class_name FormeCorbeau
extends Node3D

const FICHIER: String = "res://modeles/effets/sorts/corbeau_tranchant.glb"
## Plus vite que cela (m/s), il est en vol.
const VITESSE_DE_VOL: float = 9.0
## D'où part la traînée : le bout de la queue (m, l'avant est vers -Z).
const QUEUE := Vector3(0.0, 0.02, 0.42)

# Vrai quand il file sur sa cible.
var file: bool = false:
	set(valeur):
		if valeur and not file:
			file = true
			_filer()

var modele: ModeleEffet = null
var avant: Vector3 = Vector3.INF


func _ready() -> void:
	modele = ModeleEffet.creer(self, FICHIER)
	if modele == null:
		return
	# (Le modèle regarde vers +Z, un projectile vers -Z.)
	modele.rotation.y = PI
	if file:
		_filer()
		return
	modele.jouer("Sur_place", 0.0, true)
	# Chacun son rythme : ils ne battent pas des ailes tous ensemble.
	modele.lecteur.seek(
		float(get_instance_id() % 97) / 97.0 * modele.lecteur.current_animation_length, true
	)


func _process(delta: float) -> void:
	if file or delta <= 0.0:
		return
	var ici := global_position
	if avant != Vector3.INF and ici.distance_to(avant) > VITESSE_DE_VOL * delta:
		file = true
	avant = ici


func _filer() -> void:
	if modele == null:
		return
	modele.jouer("Vol", 0.0, true, 0.05)
	TraineeCorbeau.creer(self, QUEUE)
