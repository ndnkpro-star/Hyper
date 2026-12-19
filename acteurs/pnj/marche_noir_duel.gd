# marche_noir_duel.gd
# Le Marché noir dans la salle de son DUEL (étape 407, demande du 19/12/2026). Après 7 salles
# parfaites dans la partie, sa salle est la seule porte proposée (partie._proposer_duel).
# Il attend au milieu de la salle. Quand le héros lui parle : trois boîtes de dialogue
# (« … », « … », « !!! »), puis il se change en BOSS (MarcheNoirBoss, 6000 PV) à sa place.
# Les portes de la salle n'apparaissent que quand il est vaincu : la partie pose alors son
# butin, comme celui de M le Maudit (partie.finir_le_duel).
class_name MarcheNoirDuel
extends StaticBody3D

const TITRE: String = "Marché noir"
const REPLIQUES: Array[String] = ["…", "…", "!!!"]
const COULEUR_ANNONCE := Color(0.75, 0.45, 1.0)
const TAILLE_ANNONCE: int = 40

## La boîte de dialogue (interface/boite_dialogue.tscn).
@export var scene_dialogue: PackedScene
## Son modèle 3D (le même que le marchand du marché noir).
@export var modele: DescriptionModele
## Le boss qu'il devient (acteurs/ennemis/marche_noir_boss.tscn).
@export var scene_boss: PackedScene

var dialogue: BoiteDialogue = null
var anime: ModeleAnime = null
var replique: int = 0
var combat_commence: bool = false
var boss: Ennemi = null

@onready var interaction: Interactif = $Interaction


func _ready() -> void:
	interaction.interagi.connect(_parler)
	var support := $Modele as Node3D
	anime = ModeleAnime.creer(support, modele)
	if anime != null:
		for enfant in support.get_children():
			if enfant != anime:
				(enfant as Node3D).visible = false


func _process(delta: float) -> void:
	if anime != null and visible:
		anime.mettre_a_jour(delta, 0.0)


func _parler() -> void:
	if combat_commence or scene_dialogue == null:
		return
	if dialogue == null:
		dialogue = scene_dialogue.instantiate() as BoiteDialogue
		add_child(dialogue)
	replique = 0
	_montrer_la_replique()


# Une des trois répliques ; la dernière lance le combat.
func _montrer_la_replique() -> void:
	var derniere := replique >= REPLIQUES.size() - 1
	var choix := "En garde !" if derniere else "…"
	dialogue.montrer(TITRE, REPLIQUES[replique], PackedStringArray([choix]), _quand_replique_lue)


func _quand_replique_lue(_choix: int) -> void:
	replique += 1
	if replique < REPLIQUES.size():
		_montrer_la_replique()
		return
	# call_deferred : une fois la boîte fermée (le jeu reprend juste après).
	_commencer_le_combat.call_deferred()


# Il disparaît et le boss apparaît à sa place, tourné vers le héros.
func _commencer_le_combat() -> void:
	if combat_commence or scene_boss == null:
		return
	combat_commence = true
	interaction.actif = false
	visible = false
	($Collision as CollisionShape3D).set_deferred("disabled", true)
	boss = scene_boss.instantiate() as Ennemi
	# Ses coups suivent la difficulté de la salle, et son expérience le monde ; ses PV, eux,
	# restent ceux de sa fiche (6000).
	var salle := get_parent() as Salle
	if salle != null:
		boss.multiplicateur_degats = salle.multiplicateur_degats
		boss.experience_donnee *= salle.multiplicateur_experience
	get_parent().add_child(boss)
	boss.global_position = global_position
	var joueur := get_tree().get_first_node_in_group(Ennemi.GROUPE_CIBLES) as Node3D
	if joueur != null:
		var vers := joueur.global_position - global_position
		if Vector2(vers.x, vers.z).length() > 0.01:
			boss.rotation.y = atan2(-vers.x, -vers.z)
	boss.reset_physics_interpolation()
	boss.points_de_vie.mort.connect(_quand_boss_vaincu)
	var hud := get_tree().get_first_node_in_group(&"hud") as Hud
	if hud != null:
		hud.annoncer("Le Marché noir attaque !", COULEUR_ANNONCE, TAILLE_ANNONCE)


# Vaincu : la partie pose son butin et fait apparaître les portes.
func _quand_boss_vaincu() -> void:
	var lieu := boss.global_position if is_instance_valid(boss) else global_position
	var partie := get_tree().get_first_node_in_group(&"partie")
	if partie != null and partie.has_method(&"finir_le_duel"):
		partie.call(&"finir_le_duel", lieu)
