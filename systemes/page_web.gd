# page_web.gd
# Ce que le jeu dit à la page du navigateur (étape 543), seulement sur la version web. La page
# (outils/web/gardien.html) s'en sert si le téléphone coupe l'image du jeu : elle écrit OÙ on en
# était, et garde les dernières coupures pour qu'on trouve ce qui prend trop de mémoire.
class_name PageWeb
extends RefCounted

const AU_HUB: String = "Hub"
# Un iPhone dessine 9 points là où le jeu en compte 1 (3 dans chaque sens) : à cette taille, c'est
# très fin, mais l'écran entier prend plus de la moitié de la mémoire des images. Ce petit bout de
# JavaScript répond à Godot, quand il demande la finesse de l'écran, un nombre qui ne dépasse pas
# « hyper_nettete » (0 = la vraie finesse). Godot le redemande sans arrêt : le changement se voit
# tout de suite, sans recharger la page.
const LIMITEUR: String = """
window.hyper_nettete = %d;
if (!window.hyper_nettete_posee) {
	window.hyper_nettete_posee = true;
	try {
		var vraie = Object.getOwnPropertyDescriptor(window, "devicePixelRatio")
			|| Object.getOwnPropertyDescriptor(Object.getPrototypeOf(window), "devicePixelRatio");
		Object.defineProperty(window, "devicePixelRatio", { configurable: true, get: function () {
			var finesse = vraie.get.call(window) || 1;
			return window.hyper_nettete > 0 ? Math.min(finesse, window.hyper_nettete) : finesse;
		} });
	} catch (erreur) { console.log("Finesse de l'écran non réglable : " + erreur); }
}
"""


# Où en est le jeu (« Le Glacier, salle 3 · Combat »). La page le garde jusqu'au prochain.
static func noter(etat: String) -> void:
	if OS.has_feature("web"):
		# JSON.stringify : le texte devient une phrase que JavaScript sait lire (avec ses « " »).
		JavaScriptBridge.eval("window.hyper_etat = %s;" % JSON.stringify(etat))
		# (Les sortes de matériaux gardées : chacune coûte environ 8 programmes, étape 556.)
		noter_evenement("LIEU %s (%d sortes)" % [etat, GardeMateriaux.gardes.size()])
		# La place dont le jeu s'est vraiment servi jusqu'ici, sur celle qu'il a réservée (étape 631 :
		# notre moteur le dit ; celui de Godot répond 0).
		JavaScriptBridge.eval("window.hyper_place = %d;" % (
			OS.get_static_memory_peak_usage() / 1048576))


# La boîte noire (étape 550) : ce qui vient de se passer. La page garde les dernières secondes.
static func noter_evenement(texte: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.hyper_noter && window.hyper_noter(%s);" % JSON.stringify(texte))


# La finesse de l'écran à ne pas dépasser (étape 544) : 2 points par côté, ou 0 = sans limite.
# Toujours un nombre entier : sinon la taille de l'image ne tomberait pas juste.
static func limiter_la_nettete(maximum: int) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval(LIMITEUR % maximum)
		JavaScriptBridge.eval("window.hyper_qualite = %d;" % Options.qualite)


# Les dernières coupures (la plus récente à la fin) : { date, sorte, etat, version, minutes }.
static func coupures() -> Array:
	if not OS.has_feature("web"):
		return []
	var texte: Variant = JavaScriptBridge.eval(
		"window.hyper_coupures ? window.hyper_coupures() : '[]'"
	)
	var liste: Variant = JSON.parse_string(str(texte))
	return liste if liste is Array else []


# Le rapport de la dernière coupure, à copier et à envoyer (vide s'il n'y en a pas).
static func dernier_rapport() -> String:
	var liste := coupures()
	liste.reverse()
	for coupure: Variant in liste:
		if coupure is Dictionary and not str((coupure as Dictionary).get("rapport", "")).is_empty():
			return str((coupure as Dictionary)["rapport"])
	return ""


# « L'image s'est coupée 2 fois, le jeu s'est relancé tout seul 1 fois. La dernière : 24/12/2026
# 14:18, Le Glacier, salle 3 (12 min de jeu). » (Étape 625 : les deux ne sont plus mélangées.)
static func texte_des_coupures() -> String:
	var liste := coupures()
	if liste.is_empty() or not liste.back() is Dictionary:
		return ""
	var derniere: Dictionary = liste.back()
	var relances := 0
	for coupure: Variant in liste:
		if coupure is Dictionary and str((coupure as Dictionary).get("sorte", "")) == "arret":
			relances += 1
	var phrases := PackedStringArray()
	if liste.size() > relances:
		phrases.append("image coupée par le téléphone : %d fois" % (liste.size() - relances))
	if relances > 0:
		phrases.append("jeu relancé tout seul (page fermée par le téléphone) : %d fois" % relances)
	var texte := " ; ".join(phrases)
	return "%s. La dernière fois : %s, %s (%d min de jeu)." % [
		texte.left(1).to_upper() + texte.substr(1), derniere.get("date", "?"),
		derniere.get("etat", "?"), int(derniere.get("minutes", 0)),
	]
