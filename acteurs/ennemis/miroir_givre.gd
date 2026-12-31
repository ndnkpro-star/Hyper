# miroir_givre.gd
# Un Miroir de givre, posé par la Valseuse de givre (Glacier, étape 253). Son modèle (atelier
# 3D, étape 644, « l'éclat hanté ») : un éclat de glace géant, une danseuse prisonnière de son
# reflet ; sans lui, une plaque de glace dans un cadre de givre.
# Il ne bouge pas et n'attaque pas : la Valseuse lance ses ÉCLATS vers ses miroirs, qui les
# RENVOIENT vers le héros (EclatGivre) : ils arrivent de côté.
# Il se brise en 3 COUPS, quelle que soit leur force (comme la Statue d'écho) ; les malus ne lui
# font rien. Briser un miroir fait perdre l'équilibre à la Valseuse : elle est SONNÉE.
class_name MiroirGivre
extends Ennemi

const COULEUR := Color(0.75, 0.93, 1.0)
## Le modèle de l'atelier 3D a deux états cassés : « Fissure_1 », puis la boucle
## « Repos_fissure_1 », et pareil pour la 2 ; « Renvoi » (et « Renvoi_fissure_1 »...) quand un
## éclat rebondit.
const FISSURES: int = 2

## La Valseuse qui l'a posé (cherchée dans la salle s'il n'est pas donné : un miroir en coop).
var maitre: Node3D = null

var materiau_glace: StandardMaterial3D = null
# Les coups déjà reçus (0, 1 ou 2) : l'état montré par le modèle.
var fissures: int = 0


func _ready() -> void:
	super()
	# Rien ne le pousse : ni les coups, ni le héros qui marche contre lui.
	resistance_recul = 1.0
	if modele_anime != null:
		if not modele_anime.action.is_empty():
			_jouer_sans_fondu(modele_anime.action)
		points_de_vie.points_changes.connect(_montrer_les_fissures)
		return
	var glace := get_node_or_null(^"Corps/Glace") as MeshInstance3D
	if glace != null:
		# Un matériau à lui : il s'illumine quand un éclat rebondit dessus.
		materiau_glace = (glace.mesh.surface_get_material(0) as StandardMaterial3D).duplicate()
		glace.material_override = materiau_glace


func _physics_process(delta: float) -> void:
	# Coop : un miroir de réseau ne pense pas.
	if miroir:
		super(delta)
		return
	poussee_joueur = Vector3.ZERO
	recul = Vector3.ZERO
	super(delta)


# Chaque coup ne lui retire qu'UN point (3 coups pour le briser).
func _multiplicateur_degats_recus(coup: Coup) -> float:
	if coup.degats <= 0.0:
		return 1.0
	return 1.0 / coup.degats


# La glace ne brûle pas : les dégâts des malus ne lui font rien.
func subir_degats_statut(_montant: float, _statut: Statut, _source: Node3D) -> void:
	pass


# Un éclat rebondit dessus : la glace s'illumine un instant.
func reflechir() -> void:
	if modele_anime != null:
		if not modele_anime.action.begins_with("Fissure"):
			_jouer_sans_fondu("Renvoi" if fissures == 0 else "Renvoi_fissure_%d" % fissures)
		return
	if materiau_glace == null:
		return
	materiau_glace.emission_energy_multiplier = 2.5
	var retour := create_tween()
	retour.tween_property(materiau_glace, "emission_energy_multiplier", 0.6, 0.35)


# Un coup de plus : la glace se fend, et le reste. (Aussi chez un coéquipier : sa vie est
# recopiée du serveur.)
func _montrer_les_fissures(actuels: float, maximum: float) -> void:
	var coups := mini(roundi(maximum - actuels), FISSURES)
	if coups <= fissures or actuels <= 0.0:
		return
	fissures = coups
	modele_anime.changer_de_posture("Repos_fissure_%d" % coups)
	_jouer_sans_fondu("Fissure_%d" % coups)


# Sans fondu avec l'animation d'avant : sinon un morceau caché traverserait le sol pour venir à
# sa place.
func _jouer_sans_fondu(nom: String) -> void:
	modele_anime.jouer_action(nom)
	if modele_anime.lecteur.has_animation(nom):
		modele_anime.lecteur.play(nom, 0.0)
		modele_anime.lecteur.advance(0.0)


# Brisé : la Valseuse perd l'équilibre (seulement là où elle pense : seule, ou sur le serveur).
func _mourir() -> void:
	super()
	if modele_anime != null:
		_jouer_sans_fondu(modele_anime.description.anim_mort)
	if miroir:
		return
	var valseuse := _trouver_maitre()
	if valseuse != null:
		valseuse.call("miroir_brise", self)


func _trouver_maitre() -> Node3D:
	if is_instance_valid(maitre):
		return maitre
	for noeud in get_tree().get_nodes_in_group(&"ennemis"):
		if noeud.has_method("miroir_brise"):
			return noeud as Node3D
	return null
