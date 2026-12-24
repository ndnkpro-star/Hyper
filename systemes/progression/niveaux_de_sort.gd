# niveaux_de_sort.gd
# Les niveaux de sort (2 et 3) que le joueur a DÉJÀ EUS pendant une partie (étape 533, demande du
# 24/12/2026). Le maître d'armes montre leurs effets quand on reste appuyé sur un sort ; un niveau
# jamais obtenu reste un secret (« ??? »).
# Gardés dans la sauvegarde de Progression (section « sorts »), par le chemin de leur fichier :
# ne pas déplacer les fichiers de donnees/sorts/.
class_name NiveauxDeSort
extends RefCounted

const SECTION: String = "sorts"
const CLE: String = "niveaux_obtenus"


# Le joueur a ce sort, dans cette version : on note tous ses niveaux jusqu'à celui-ci. Seulement
# pendant une vraie partie (la salle d'essai ne dévoile rien).
static func noter(sort_de_base: Sort, version: Sort) -> void:
	if not Jeu.en_partie or sort_de_base == null or version == null:
		return
	var obtenus := _obtenus()
	var avant := obtenus.size()
	var etape := sort_de_base
	while etape != null and etape.niveau <= version.niveau:
		if etape.niveau > 1 and not etape.resource_path in obtenus:
			obtenus.append(etape.resource_path)
		etape = etape.niveau_suivant
	if obtenus.size() > avant:
		Progression.donnees.set_value(SECTION, CLE, obtenus)
		Progression.sauvegarder()


static func deja_eu(version: Sort) -> bool:
	return version != null and version.resource_path in _obtenus()


static func _obtenus() -> PackedStringArray:
	return Progression.donnees.get_value(SECTION, CLE, PackedStringArray())
