# verifier_coups.gd
# Le menu du maître d'armes (étapes 585 à 588), vérifié à chaque construction du jeu : lignes
# « VERIF coups » et « VERIF sets » du journal.
# - les étiquettes de chaque coup disent bien ce que font ses réglages ;
# - chaque fiche de ScenesDesCoups est celle d'un coup qui existe, et ses scènes existent ;
# - un set enregistré, puis porté, redonne exactement le même équipement.
class_name VerifierCoups
extends RefCounted

const ARMES: CatalogueArmes = preload("res://donnees/armes/catalogue.tres")
const SORTS: CatalogueSorts = preload("res://donnees/sorts/catalogue.tres")


static func tout() -> void:
	var problemes: Array[String] = []
	var noms: Array[String] = []
	for arme in ARMES.armes:
		for coup in arme.coups:
			noms.append(coup.attaque.nom)
			_verifier_les_etiquettes(coup.attaque, false, problemes)
		for speciale in arme.speciales_possibles():
			noms.append(speciale.attaque.nom)
			_verifier_les_etiquettes(speciale.attaque, true, problemes)
		if arme.attaque_chargee != null:
			noms.append(arme.attaque_chargee.nom)
			_verifier_les_etiquettes(arme.attaque_chargee, true, problemes)
	for nom: String in ScenesDesCoups.FICHES:
		if not nom in noms:
			problemes.append("fiche sans coup : " + nom)
		_verifier_la_fiche(nom, ScenesDesCoups.FICHES[nom] as Dictionary, problemes)
	printerr("VERIF coups : ", noms.size(), " coups, problèmes : ", problemes)
	_essayer_les_sets()


# « forte » : une attaque chargée ou une spéciale brise toujours les protections.
static func _verifier_les_etiquettes(
		attaque: Attaque, forte: bool, problemes: Array[String]) -> void:
	var voulus := 0
	if attaque.projection > 0.0:
		voulus |= Attaque.EFFET_PROJETTE
	if attaque.scene_projectile != null:
		voulus |= Attaque.EFFET_DE_LOIN
	if attaque.brise_boucliers or (forte and attaque.degats > 0.0):
		voulus |= Attaque.EFFET_BRISE
	if attaque.effets & voulus != voulus:
		problemes.append("étiquettes de « %s »" % attaque.nom)


static func _verifier_la_fiche(nom: String, fiche: Dictionary, problemes: Array[String]) -> void:
	var scenes: Array[String] = []
	for liste: String in ["traces", "effets"]:
		for etape: Array in fiche.get(liste, []):
			scenes.append(TheatreCoup.DOSSIER_EFFETS % str(etape[1]))
	if fiche.has("pose"):
		scenes.append(TheatreCoup.DOSSIER_OBJETS % str((fiche["pose"] as Array)[1]))
	for scene in scenes:
		if not ResourceLoader.exists(scene):
			problemes.append("%s : pas de %s" % [nom, scene.get_file()])
	for etape: Array in fiche.get("cible", []):
		if not str(etape[1]) in TheatreCoup.REACTIONS:
			problemes.append("%s : réaction %s" % [nom, etape[1]])


# Enregistre l'équipement du moment, le change, porte le set, compare ; puis remet tout en place.
static func _essayer_les_sets() -> void:
	var avant := Progression.donnees.encode_to_text()
	var arme := Progression.arme_choisie(ARMES)
	var sort := Progression.sort_de_depart(SORTS)
	var combo: Array[Attaque] = [arme.coups[1].attaque, arme.coups[0].attaque]
	Progression.definir_combo(arme, combo)
	var voulu := Progression.combo_choisi(arme)
	SetsEnregistres.enregistrer(1, arme, sort)
	var porte_avant := SetsEnregistres.est_porte(1, ARMES, SORTS)
	var autre: Array[Attaque] = [arme.coups[0].attaque]
	Progression.definir_combo(arme, autre)
	var encore_porte := SetsEnregistres.est_porte(1, ARMES, SORTS)
	var portee := SetsEnregistres.porter(1, ARMES, SORTS)
	var rendu := portee == arme and Progression.combo_choisi(arme) == voulu
	SetsEnregistres.vider(1)
	var vide := SetsEnregistres.lire(1).is_empty()
	Progression.donnees.clear()
	Progression.donnees.parse(avant)
	Progression.sauvegarder()
	printerr("VERIF sets : enregistré ", porte_avant, ", changé ", not encore_porte, ", rendu ",
		rendu, ", vidé ", vide)
