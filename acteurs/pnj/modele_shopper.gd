# modele_shopper.gd
# Le modèle 3D du Shopper (atelier 3D, étape 640) : il ouvre grand son manteau, et la doublure est
# couverte de marchandises.
# Comme les personnages du hub (modele_pnj.gd), il regarde la caméra et se tourne vers le héros.
# En plus : il jaillit de son manteau quand il apparaît ; il le referme et l'ouvre d'un coup quand
# le héros approche ; et quand sa boutique se ferme, il s'incline si on lui a acheté quelque chose
# (sinon : tant pis, il sourit quand même).
class_name ModeleShopper
extends ModelePnj

## Le héros doit s'éloigner de plus que cela (m) avant qu'il le salue de nouveau.
const DISTANCE_AU_REVOIR: float = 9.0

var a_salue: bool = false
# Le client dont la boutique est ouverte (null : personne), son or, et s'il a acheté quelque chose.
var hud_du_client: Hud = null
var client: Joueur = null
var or_vu: int = 0
var a_achete: bool = false


func _ready() -> void:
	super()
	# (Sans fondu avec le repos : on le découvre ramassé dans son manteau.)
	if anime != null:
		anime.lecteur.stop()
	faire("Apparition")


# (En solo, le jeu est en pause pendant la boutique : cette fonction reprend quand elle se ferme.)
func _process(delta: float) -> void:
	super(delta)
	_surveiller_la_boutique()
	if not is_instance_valid(heros):
		return
	var distance := global_position.distance_to(heros.global_position)
	if distance > DISTANCE_AU_REVOIR:
		a_salue = false
	elif distance < DISTANCE_REGARD and not a_salue:
		# (Il apparaît juste devant le héros : c'est déjà un salut.)
		a_salue = true
		if anime.action.is_empty():
			faire("Salut")


## La boutique vient de s'ouvrir pour ce joueur (appelé par shopper.gd).
func servir(hud: Hud, joueur: Joueur) -> void:
	hud_du_client = hud
	client = joueur
	or_vu = joueur.or_possede
	a_achete = false


func _surveiller_la_boutique() -> void:
	if hud_du_client == null:
		return
	if not is_instance_valid(hud_du_client) or not is_instance_valid(client):
		hud_du_client = null
		return
	if client.or_possede < or_vu:
		a_achete = true
	or_vu = client.or_possede
	if not hud_du_client.choix_en_cours:
		hud_du_client = null
		faire("Merci" if a_achete else "Tant_pis")


## Un de ses gestes (Salut, Merci, Tant_pis, Apparition).
func faire(geste: String) -> void:
	if anime != null:
		anime.jouer_action(geste)
