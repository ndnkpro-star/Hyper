# technique_poing_canon.gd
# Poing-canon (étape 582, Taijutsu, demande du 28/12/2026) : le coup se CHARGE une demi-seconde
# avant de partir (« Duree Preparation » de l'attaque). Pour qu'on voie bien l'attente, une boule
# d'énergie grossit dans son poing et des anneaux de lumière s'y engouffrent ; tout disparaît quand
# le coup part. Un dessin seulement : le projectile est lancé par le combat, comme avant.
class_name TechniquePoingCanon
extends TechniqueCoup

## La taille (m) de la boule quand elle est prête.
@export var taille_boule: float = 1.05
## Les anneaux qui s'engouffrent dans le poing : d'où ils partent (m), et combien par charge.
@export var taille_anneau: float = 2.2
@export var nombre_anneaux: int = 3

var boule: MeshInstance3D = null
var anneau: MeshInstance3D = null


func commencer() -> void:
	var couleur := attaque.couleur_affichee()
	boule = _dessin(MateriauxEffets.image_ronde(), couleur.lerp(Color.WHITE, 0.35))
	anneau = _dessin(MateriauxEffets.image_anneau(), couleur)


func _dessin(image: Texture2D, couleur: Color) -> MeshInstance3D:
	var dessin := MeshInstance3D.new()
	var carre := QuadMesh.new()
	carre.size = Vector2.ONE
	dessin.mesh = carre
	dessin.material_override = MateriauxEffets.materiau_lumineux(image, couleur, true, true)
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dessin.top_level = true
	dessin.visible = false
	add_child(dessin)
	return dessin


func _process(_delta: float) -> void:
	if combat == null or combat.technique != self or boule == null:
		return
	var part := combat._progression(attaque.duree_preparation)
	var charge := combat.etat == CombatJoueur.Etat.PREPARATION
	boule.visible = charge
	anneau.visible = charge
	if not charge:
		return
	var devant := _au_sol(joueur.direction_regard()).normalized()
	var main := joueur.global_position + devant * 0.3 + Vector3.UP * 1.05
	if joueur.modele_anime != null:
		main = joueur.modele_anime.place_de_la_main(main)
	boule.global_position = main
	anneau.global_position = main
	# Elle grossit, et palpite de plus en plus fort.
	boule.scale = Vector3.ONE * taille_boule * (0.25 + 0.75 * part) \
		* (1.0 + 0.14 * part * sin(part * 46.0))
	var tour := fposmod(part * nombre_anneaux, 1.0)
	anneau.scale = Vector3.ONE * lerpf(taille_anneau, 0.2, tour * tour)
	var matiere := anneau.material_override as StandardMaterial3D
	matiere.albedo_color.a = sin(tour * PI) * 0.9


func frapper() -> void:
	joueur.elastique.rebondir(0.9)
	Ressenti.secouer(0.22)
