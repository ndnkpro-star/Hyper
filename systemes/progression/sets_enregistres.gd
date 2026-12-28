# sets_enregistres.gd
# Les SETS du maître d'armes (étape 587, demande du 28/12/2026) : un équipement complet gardé de
# côté, qu'on remet d'un seul toucher. Un set = l'arme, les coups de son combo, sa spéciale et le
# sort de départ.
# Ils sont dans la sauvegarde du joueur (Progression, section « sets », une ligne par numéro), au
# plus NOMBRE : elle ne grossit pas sans fin. On y note l'identifiant de l'arme et les chemins des
# fichiers (comme pour le combo) : ne pas déplacer ces fichiers.
# Un coup, une spéciale ou un sort qui n'existe plus est simplement remplacé par celui de base.
class_name SetsEnregistres
extends RefCounted

const SECTION: String = "sets"
const NOMBRE: int = 6


## Le contenu d'un set (numéro à partir de 1) ; vide s'il n'y a rien à cette place.
static func lire(numero: int) -> Dictionary:
	var contenu: Variant = Progression.donnees.get_value(SECTION, str(numero), {})
	if not contenu is Dictionary:
		return {}
	var trouve := contenu as Dictionary
	return trouve if trouve.has("arme") else {}


## Garde à cette place l'équipement porté en ce moment.
static func enregistrer(numero: int, arme: Arme, sort: Sort) -> void:
	if numero < 1 or numero > NOMBRE or arme == null:
		return
	Progression.donnees.set_value(SECTION, str(numero), _equipement(arme, sort))
	Progression.sauvegarder()


static func vider(numero: int) -> void:
	if Progression.donnees.has_section_key(SECTION, str(numero)):
		Progression.donnees.erase_section_key(SECTION, str(numero))
		Progression.sauvegarder()


## Porte ce set : son arme, son combo, sa spéciale et son sort deviennent ceux du joueur.
## Renvoie l'arme portée, ou null si ce n'est pas possible (place vide, arme verrouillée).
static func porter(numero: int, armes: CatalogueArmes, sorts: CatalogueSorts) -> Arme:
	var contenu := lire(numero)
	var arme := arme_de(contenu, armes)
	if arme == null or not Progression.est_debloque_contenu(arme):
		return null
	Progression.definir_arme_choisie(arme)
	Progression.definir_combo(arme, combo_de(contenu, arme))
	arme.choisir_speciale(speciale_de(contenu, arme))
	var sort := sort_de(contenu, sorts)
	if sort != null and Progression.est_debloque_contenu(sort):
		Progression.definir_sort_de_depart(sort)
	return arme


## Vrai si ce set est exactement ce que porte le joueur.
static func est_porte(numero: int, armes: CatalogueArmes, sorts: CatalogueSorts) -> bool:
	var contenu := lire(numero)
	if contenu.is_empty():
		return false
	var portee := Progression.arme_choisie(armes)
	return contenu == _equipement(portee, Progression.sort_de_depart(sorts))


static func arme_de(contenu: Dictionary, armes: CatalogueArmes) -> Arme:
	for arme in armes.armes:
		if arme.identifiant == str(contenu.get("arme", "")):
			return arme
	return null


## Les coups du set qui existent encore et sont débloqués ; aucun : le combo d'origine de l'arme.
static func combo_de(contenu: Dictionary, arme: Arme) -> Array[Attaque]:
	var combo: Array[Attaque] = []
	var debloques := Progression.coups_debloques(arme)
	for chemin: String in contenu.get("combo", PackedStringArray()):
		for attaque in debloques:
			if attaque.resource_path == chemin and not attaque in combo:
				combo.append(attaque)
	if combo.is_empty():
		combo.append_array(arme.combo)
	return combo


static func speciale_de(contenu: Dictionary, arme: Arme) -> SpecialeArme:
	var chemin := str(contenu.get("speciale", ""))
	for speciale in arme.speciales_possibles():
		if speciale.resource_path == chemin:
			return speciale
	return arme.speciale_de_base()


static func sort_de(contenu: Dictionary, sorts: CatalogueSorts) -> Sort:
	for sort in sorts.sorts:
		if sort.resource_path == str(contenu.get("sort", "")):
			return sort
	return null


# L'équipement du joueur avec cette arme et ce sort, tel qu'il est noté dans la sauvegarde.
static func _equipement(arme: Arme, sort: Sort) -> Dictionary:
	var combo := PackedStringArray()
	for attaque in Progression.combo_choisi(arme):
		combo.append(attaque.resource_path)
	return {
		"arme": arme.identifiant,
		"combo": combo,
		"speciale": arme.speciale_choisie().resource_path,
		"sort": sort.resource_path if sort != null else "",
	}
