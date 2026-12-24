# bourrasque_onde.gd
# Le dessin de l'Onde tranchante de l'épée (étape 539, atelier 3D : « la bourrasque ») : un grand
# ruban de vent en croissant, à la couleur du DERNIER élément porté par le coup (blanc bleuté sans
# élément), et par-dessus, de petits effets pour CHAQUE élément porté (vagues, flammes, éclairs,
# feuilles). C'est le nœud « Forme » de la scène du projectile, tourné d'un demi-tour (l'onde
# avance vers +Z dans ses fichiers). Un dessin seulement : le projectile fait les dégâts.
# Trois animations dans chaque fichier : Naissance, Vol (en boucle), et Fin, jouée SUR PLACE quand
# le projectile disparaît (Projectile._disparaitre() appelle finir()).
# Coop : ProjectileDistant en fait une copie, avec la liste des éléments reçue (reglages_coop).
class_name BourrasqueOnde
extends Node3D

const DOSSIER: String = "res://modeles/effets/onde_tranchante/"
## Les éléments qui ont leurs fichiers (nom du fichier de l'élément, dans donnees/elements/).
const ELEMENTS: Array[String] = ["eau", "feu", "foudre", "vent"]
const DUREE_NAISSANCE: float = 0.133
const DUREE_FIN: float = 0.3

# Les fichiers déjà lus restent en mémoire : ce coup part très souvent.
static var _fichiers: Dictionary = {}

# Les éléments portés, du premier au dernier (le dernier donne sa couleur à la bourrasque).
var elements: PackedStringArray = PackedStringArray()
var modeles: Array[ModeleEffet] = []
var temps: float = 0.0
var en_vol: bool = false
var finie: bool = false


func _ready() -> void:
	var projectile := get_parent() as Projectile
	if projectile != null:
		elements = BourrasqueOnde.elements_de(projectile)
	_poser("onde" if elements.is_empty() else "onde_" + elements[-1])
	for nom in elements:
		_poser("petits_" + nom)
	for modele in modeles:
		modele.jouer("Naissance")


# Les éléments de ce tir qui ont un dessin. Un élément retiré de l'arme (le feu avec le Blaster) ne
# se montre pas : l'onde ne le porte plus.
static func elements_de(projectile: Projectile) -> PackedStringArray:
	var noms := PackedStringArray()
	if projectile.attaque == null:
		return noms
	var joueur := projectile.source as Joueur if is_instance_valid(projectile.source) else null
	for element in projectile.attaque.elements:
		var nom := element.resource_path.get_file().get_basename()
		var retire := joueur != null and element in joueur.elements_retires_de_l_arme
		if nom in ELEMENTS and not nom in noms and not retire:
			noms.append(nom)
	return noms


# Coop : ce qu'il faut envoyer aux coéquipiers pour qu'ils voient la même onde (vide = un tir qui
# n'est pas une bourrasque), et sa copie chez eux.
static func reglages_coop(projectile: Projectile) -> PackedStringArray:
	return elements_de(projectile) if projectile.forme is BourrasqueOnde else PackedStringArray()


func recevoir_coop(noms: PackedStringArray) -> void:
	for nom in noms:
		if nom in ELEMENTS and not nom in elements:
			elements.append(nom)


func _poser(nom: String) -> void:
	var chemin := DOSSIER + nom + ".glb"
	if not _fichiers.has(chemin) and ResourceLoader.exists(chemin):
		_fichiers[chemin] = load(chemin)
	var modele := ModeleEffet.creer(self, chemin)
	if modele != null:
		modeles.append(modele)


func _process(delta: float) -> void:
	temps += delta
	if not en_vol and not finie and temps >= DUREE_NAISSANCE:
		en_vol = true
		for modele in modeles:
			modele.jouer("Vol", 0.0, true)


# Le projectile s'en va : l'onde est confiée à la salle, se défait sur place, puis disparaît.
func finir() -> void:
	var porteur := get_parent()
	if finie or porteur == null or porteur.get_parent() == null:
		return
	finie = true
	reparent(porteur.get_parent())
	reset_physics_interpolation()
	for modele in modeles:
		modele.jouer("Fin", DUREE_FIN)
	get_tree().create_timer(DUREE_FIN, false).timeout.connect(queue_free)
