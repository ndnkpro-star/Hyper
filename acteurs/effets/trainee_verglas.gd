# trainee_verglas.gd
# La TRAÎNÉE DE VERGLAS du Phoque-bélier (Glacier, étape 298) : quand il glisse sur le ventre, il
# laisse derrière lui des plaques de glace (une tous les quelques mètres) qui durent 4 s. Le héros
# qui marche dessus GLISSE (statut Verglas), comme sur les plaques de la Valseuse de givre.
# C'est une PlaqueVerglas sans annonce, sans dégâts et sans effet d'impact (il en pose beaucoup :
# les effets ponctuels sont limités en nombre, EffetPonctuel.NOMBRE_MAX).
# Coop : chaque téléphone a sa copie (même classe), qui pose le Verglas sur SON héros.
class_name TraineeVerglas
extends PlaqueVerglas


func _ready() -> void:
	scene_impact = null
	super()
	# Pas de disque d'annonce : la glace prend tout de suite.
	disque.visible = false
	remplissage.visible = false
