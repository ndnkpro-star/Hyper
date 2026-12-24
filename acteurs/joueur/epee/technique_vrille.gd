# technique_vrille.gd
# Saut en vrille (étapes 432 et 529, épée) : le héros bondit de 5 m en tournoyant. Les dégâts et le
# bond viennent des réglages du coup (2 frappes, Attaque.nombre_frappes et avancee) ; ici :
# - à chaque frappe, la lame dessine un grand cercle de lumière autour du héros ;
# - la DERNIÈRE frappe PROJETTE les ennemis (demande du 24/12/2026). La 1re, non : elle les
#   enverrait trop loin pour la 2e.
# Étape 547 : projection de 6 m (4 avant), et tout le coup va 1,5 fois plus vite.
class_name TechniqueVrille
extends TechniqueEpee

## Distance (m) où la dernière frappe envoie les ennemis.
@export var distance_projection: float = 6.0

var tours: int = 0


func frapper() -> void:
	_tourner()


func _physics_process(_delta: float) -> void:
	if tours == 1 and combat.technique == self and combat.frappe_en_cours >= 1:
		_tourner()


func _tourner() -> void:
	tours += 1
	tracer_devant()


# (Différé, comme pour ReactionCoup : le coup est d'abord fini, avec son recul.)
func quand_coup_porte(ennemi: Ennemi, coup: Coup) -> void:
	if coup.partie != partie or combat.frappe_en_cours < attaque.nombre_frappes - 1:
		return
	_projeter.call_deferred(ennemi, _au_sol(ennemi.global_position - joueur.global_position))


func _projeter(cible: Variant, sens: Vector3) -> void:
	if not is_instance_valid(cible) or not is_instance_valid(joueur):
		return
	ProjectionEnnemi.projeter(cible as Ennemi, sens, distance_projection, joueur,
		partie == Arme.Partie.COMBO)
