# modele_parieur.gd
# Le modèle 3D du Parieur (atelier 3D, étape 639) : assis sur son dé d'or géant, sept grandes
# cartes en éventail dans le dos.
# Comme les personnages du hub (modele_pnj.gd), il regarde la caméra et se tourne vers le héros.
# En plus : il soulève son chapeau quand le héros approche, et sa roue de cartes se rouvre quand il
# revient après un combat. Pendant le dialogue, c'est parieur.gd qui choisit ses gestes.
class_name ModeleParieur
extends ModelePnj

## Le héros doit s'éloigner de plus que cela (m) avant qu'il le salue de nouveau.
const DISTANCE_AU_REVOIR: float = 9.0

var a_salue: bool = false


func _notification(quoi: int) -> void:
	# Il revient après un combat (parieur.gd l'avait caché).
	if quoi == NOTIFICATION_VISIBILITY_CHANGED and anime != null and is_visible_in_tree():
		faire("Apparition")


func _process(delta: float) -> void:
	super(delta)
	if not is_instance_valid(heros):
		return
	var distance := global_position.distance_to(heros.global_position)
	if distance > DISTANCE_AU_REVOIR:
		a_salue = false
	elif distance < DISTANCE_REGARD and not a_salue and anime.action.is_empty():
		a_salue = true
		faire("Salut")


## Un de ses gestes (Salut, Perd, Rire, Carte_pierre...).
func faire(geste: String) -> void:
	if anime != null:
		anime.jouer_action(geste)
