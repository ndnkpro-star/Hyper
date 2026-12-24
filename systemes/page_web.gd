# page_web.gd
# Ce que le jeu dit à la page du navigateur (étape 543), seulement sur la version web. La page
# (outils/web/gardien.html) s'en sert si le téléphone coupe l'image du jeu : elle écrit OÙ on en
# était, et garde les dernières coupures pour qu'on trouve ce qui prend trop de mémoire.
class_name PageWeb
extends RefCounted

const AU_HUB: String = "Hub"


# Où en est le jeu (« Le Glacier, salle 3 · Combat »). La page le garde jusqu'au prochain.
static func noter(etat: String) -> void:
	if OS.has_feature("web"):
		# JSON.stringify : le texte devient une phrase que JavaScript sait lire (avec ses « " »).
		JavaScriptBridge.eval("window.hyper_etat = %s;" % JSON.stringify(etat))


# Les dernières coupures (la plus récente à la fin) : { date, sorte, etat, version, minutes }.
static func coupures() -> Array:
	if not OS.has_feature("web"):
		return []
	var texte: Variant = JavaScriptBridge.eval(
		"window.hyper_coupures ? window.hyper_coupures() : '[]'"
	)
	var liste: Variant = JSON.parse_string(str(texte))
	return liste if liste is Array else []


# « 2 coupures de l'image. La dernière : 24/12/2026 14:18, Le Glacier, salle 3 (12 min). »
static func texte_des_coupures() -> String:
	var liste := coupures()
	if liste.is_empty() or not liste.back() is Dictionary:
		return ""
	var derniere: Dictionary = liste.back()
	return "Image coupée par le téléphone : %d fois. La dernière : %s, %s (%d min de jeu)." % [
		liste.size(), derniere.get("date", "?"), derniere.get("etat", "?"),
		int(derniere.get("minutes", 0)),
	]
