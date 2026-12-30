# lettres.gd
# LES IMAGES DES LETTRES (étape 634). Pour écrire, Godot dessine chaque lettre (et chaque emoji) une
# fois, dans de petites images qu'il garde : une série par police ET par taille d'écriture, dans la
# mémoire du jeu et dans celle de la puce graphique. Il ne les rend jamais. Chaque grand menu ouvert
# en ajoutait donc 5 à 13 Mo jusqu'à la fermeture du jeu : 83 Mo au hub au lancement, 114 Mo après
# avoir ouvert tous les menus.
# On les rend toutes en changeant de lieu, derrière l'écran « Chargement… ». Les lettres dont on a
# encore besoin sont redessinées toutes seules (« changed » le demande à tous les textes).
class_name Lettres
extends RefCounted

const EMOJIS: String = "res://interface/polices/emoji.ttf"
const POLICES: Array[String] = [
	"res://interface/polices/texte.ttf",
	"res://interface/polices/texte_gras.ttf",
	"res://interface/polices/titres.ttf",
	EMOJIS,
]


static func rendre() -> void:
	for police in _les_polices():
		for numero in police.get_cache_count():
			police.clear_size_cache(numero)
	# (Les emojis passent par les autres polices : inutile de prévenir deux fois.)
	for police in _les_polices():
		if police.resource_path != EMOJIS:
			police.emit_changed()


# Nos quatre polices, et celle de Godot (un texte sans thème).
static func _les_polices() -> Array[FontFile]:
	var polices: Array[FontFile] = []
	for chemin in POLICES:
		var police := load(chemin) as FontFile
		if police != null:
			polices.append(police)
	if ThemeDB.fallback_font is FontFile and not ThemeDB.fallback_font in polices:
		polices.append(ThemeDB.fallback_font as FontFile)
	return polices


# Ce que gardent les polices en ce moment (Mo, mémoire du jeu + puce graphique), et le détail des
# plus grosses séries : pour les essais (essai_memoire.gd).
static func decrire() -> String:
	var total := 0.0
	var series: Array[Array] = []
	var par_police: Dictionary[String, float] = {}
	var vues: Array[RID] = []
	for police in _les_polices():
		for rid: RID in police.get_rids():
			# (Une police cite aussi ses polices de secours : chacune ne compte qu'une fois.)
			if rid in vues:
				continue
			vues.append(rid)
			var serveur := TextServerManager.get_primary_interface()
			for serie: Dictionary in serveur.font_get_size_cache_info(rid):
				var poids := float(serie["textures_size"]) / 1048576.0
				total += poids
				var nom := serveur.font_get_name(rid)
				par_police[nom] = float(par_police.get(nom, 0.0)) + poids
				series.append([poids, "%s %s : %.1f Mo, %d lettres" % [nom, serie["size_px"], poids,
					serie["glyphs"]]])
	series.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var lignes := PackedStringArray()
	for nom in par_police:
		lignes.append("%s = %.1f Mo" % [nom, par_police[nom]])
	for serie in series.slice(0, 8):
		lignes.append(serie[1])
	return "%.1f Mo en %d séries ; %s" % [total, series.size(), " | ".join(lignes)]
