# oiseau_lumiere.gd
# Un OISEAU de lumière de l'Augure (l'Échiquier, étape 512). Il suit le héros en virant peu à peu,
# en battant des ailes, et s'éteint au bout de quelques secondes. Un mur ou un pion l'arrêtent.
class_name OiseauLumiere
extends EtoileFilante

## Battements d'ailes par seconde, et leur ampleur (degrés).
@export var battements: float = 4.5
@export var ampleur: float = 42.0

var phase: float = 0.0

@onready var aile_gauche: Node3D = $Forme/AileGauche
@onready var aile_droite: Node3D = $Forme/AileDroite


func _ready() -> void:
	super()
	phase = randf() * TAU


func _physics_process(delta: float) -> void:
	super(delta)
	phase += TAU * battements * delta
	var angle := deg_to_rad(ampleur) * sin(phase) + 0.15
	aile_gauche.rotation.z = angle
	aile_droite.rotation.z = -angle
