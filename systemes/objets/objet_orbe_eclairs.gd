# objet_orbe_eclairs.gd
# Objet de FOUDRE (étape 300, demande du 18/12/2026) : tous les « eclairs_par_orbe » (10)
# éclairs lancés par le joueur, une ORBE D'EAU naît à côté du dernier ennemi frappé (la même
# orbe que celle de l'élément Eau : soin ou dégâts au contact, nourrit Kirin et le Typhon).
# Un « éclair » : Eclair.frapper (Mjölnir, le nuage de Kirin qui se charge, la Ruée d'orage
# niveaux 2 et 3), les éclairs de la Rouquine (niveau 2) et ceux du Paratonnerre. Tout nouvel
# éclair du joueur doit appeler ObjetOrbeEclairs.noter_eclair(joueur, ennemi).
# Fichier : donnees/objets/pluie_d_orage.tres.
class_name ObjetOrbeEclairs
extends Objet

## Éclairs à lancer pour faire naître une orbe d'eau.
@export var eclairs_par_orbe: int = 10
## L'élément dont l'orbe est créée (donnees/elements/eau.tres : sa « scene_orbe »).
@export var element_orbe: Element


# Appelé après chaque éclair du joueur qui frappe un ennemi.
static func noter_eclair(joueur: Joueur, cible: Ennemi) -> void:
	if not is_instance_valid(joueur) or not is_instance_valid(cible):
		return
	for objet in joueur.objets:
		var celui_ci := objet as ObjetOrbeEclairs
		if celui_ci != null:
			celui_ci._compter(joueur, cible)


func _compter(joueur: Joueur, cible: Ennemi) -> void:
	if element_orbe == null or element_orbe.scene_orbe == null or eclairs_par_orbe <= 0:
		return
	# Le compte est noté sur le joueur (pas sur la ressource, partagée d'une partie à l'autre).
	var cle := StringName("eclairs_" + resource_path.get_file().get_basename())
	var eclairs: int = int(joueur.get_meta(cle, 0)) + 1
	if eclairs < eclairs_par_orbe:
		joueur.set_meta(cle, eclairs)
		return
	joueur.set_meta(cle, 0)
	if cible.get_parent() != null:
		joueur.creer_orbe(element_orbe.scene_orbe, cible)
