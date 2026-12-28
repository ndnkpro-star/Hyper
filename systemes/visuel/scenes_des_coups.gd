# scenes_des_coups.gd
# Comment montrer chaque coup dans le petit théâtre du maître d'armes (étape 588, voir TheatreCoup).
# Un coup sans fiche ici est joué d'après ses réglages (dégâts, portée, projectile...). Une fiche
# dit ce que le coup a de spécial : un bond, une course, un tour, des coups à des moments précis.
# Tous les temps sont en secondes depuis le début du coup, les distances en mètres. Le héros part
# de 0 et regarde vers la cible. Dans une fiche :
# - "ecart" : la distance de la cible au départ ; "sans_cible" : il n'y a personne ;
# - "avant" : ce qu'on attend avant le coup (une charge, un ennemi déjà en vol) ;
# - "heros" : ses déplacements [début, fin, avance, monte, bosse] (« bosse » = un saut) ;
# - "tours" / "vrilles" : [début, fin, nombre de tours] (- = vers l'arrière) ;
# - "anime" : ses animations, à la place de celle du coup [quand, nom, durée] ;
# - "boucle" : une animation qui tourne [quand, nom, durée d'un tour, durée] ;
# - "coups" : les moments où la cible est touchée ;
# - "cible" : ce qui lui arrive [quand, quoi, combien] (voir TheatreCoup.REACTIONS) ; sinon, ce que
#   disent les étiquettes du coup, à la dernière touche. Pour un coup qui lance quelque chose, ces
#   temps-là partent du moment où le premier tir touche ;
# - "tir" : comment partent ses projectiles (vitesse, eventail, intervalle entre deux, colle = il
#   reste planté tant de secondes, tourne = il tourne sur place, revient, escadron) ;
# - "pose" : un objet posé [quand, scène, "heros", "cible" ou "depart", durée] ;
# - "explosion" : son rayon, à la dernière touche (à chaque tir s'il y en a) ;
# - "chaine" : [quand elle part, quand elle est revenue] ; "ombre" : [début, fin] ;
# - "retourne_a" : le héros se retourne ; "finale" : quand part l'attaque finale ;
# - "traces" : la lumière de la lame [quand, scène, taille, hauteur, inclinaison, roulis] ;
# - "effets" : [quand, scène, taille, "heros" ou "cible"] ;
# - "saute_a" : il disparaît et réapparaît [quand, distance de la cible, sens (-1 = retourné)].
class_name ScenesDesCoups
extends RefCounted

const FICHES: Dictionary = {
	# --- Épée ---
	"Coup bondissant": {
		"ecart": 4.6, "heros": [[0.04, 0.34, 3.4, 0.0, 1.15]], "coups": [0.36],
		"traces": [[0.3, "trace_bond", 2.0, 0.75, 0.0, 0.0]],
		"effets": [[0.37, "impact_chute", 1.1, "cible"]],
	},
	"Fend-terre": {
		"ecart": 4.2, "heros": [[0.07, 0.5, 2.7, 0.0, 1.9]], "coups": [0.55],
		"traces": [[0.49, "trace_bond", 2.5, 0.8, 0.0, 0.0]],
		"effets": [[0.55, "entaille_sol", 4.0, "heros"]],
	},
	"Assaut aérien": {
		"ecart": 3.4, "heros": [[0.06, 0.22, 2.2, 0.0, 0.0], [0.36, 0.72, 0.4, 0.0, 0.55]],
		"coups": [0.23, 0.39, 0.62], "cible": [[0.39, "souleve", 0.6], [0.62, "vole", 3.0]],
		"traces": [
			[0.19, "trace_assaut", 2.7, 1.3, 62.0, 0.0], [0.36, "trace_pied", 1.5, 0.9, 0.0, 0.0],
			[0.58, "trace_assaut", 2.7, 1.3, 20.0, 0.0],
		],
	},
	"X": {
		"ecart": 2.0, "coups": [0.15, 0.29],
		"traces": [
			[0.12, "trace_croix", 1.7, 1.0, 0.0, 45.0], [0.26, "trace_croix", 1.7, 1.0, 0.0, -45.0],
		],
	},
	"Demi-lune": {
		"ecart": 2.0, "coups": [0.2], "traces": [[0.12, "trace_lune", 2.3, 0.9, 40.0, 0.0]],
	},
	"Harpon de lame": {
		"ecart": 5.0, "coups": [0.36], "cible": [[0.4, "attire", 1.3]], "chaine": [0.2, 0.62],
	},
	"Saut en vrille": {
		"ecart": 4.7, "heros": [[0.05, 0.46, 3.5, 0.0, 0.8]], "coups": [0.25, 0.44],
		"traces": [
			[0.2, "trace_vrille", 2.1, 1.0, 82.0, 0.0], [0.36, "trace_vrille", 2.1, 1.0, 82.0, 0.0],
		],
	},
	"Traversée": {
		"ecart": 2.2, "heros": [[0.02, 0.3, 3.5, 0.0, 0.0]], "tours": [[0.02, 0.3, 1.0]],
		"retourne_a": 0.3, "coups": [0.36],
		"traces": [[0.31, "trace_revers", 2.3, 0.95, 78.0, 0.0]],
	},
	"Tourbillon": {
		"ecart": 1.9, "avant": 0.55, "anime": [
			[-0.5, "Epee_Tourbillon_Charge", 0.5], [0.0, "Epee_Tourbillon", 0.5],
		],
		"coups": [0.2], "traces": [
			[0.08, "trace_vrille", 2.4, 0.9, 82.0, 0.0], [0.24, "trace_vrille", 2.4, 0.9, 82.0, 0.0],
		],
	},
	"Coup de grâce": {
		"ecart": 2.4, "avant": 0.4, "heros": [[0.03, 0.36, 1.9, 0.0, 1.8]], "coups": [0.36],
		"cible": [[0.36, "cloue", 0.0]],
		"traces": [
			[0.24, "trace_plongeon", 2.7, 1.0, 0.0, 0.0], [0.35, "trace_grace", 3.2, 0.1, 0.0, 0.0],
		],
		"effets": [[0.36, "impact_chute", 2.0, "cible"]],
	},
	"Potion": {"sans_cible": true, "effets": [[0.25, "lancer_sort", 2.0, "heros"]]},
	# --- Arme de jet ---
	"Grues de papier": {"ecart": 5.0, "tir": {"vitesse": 6.5, "eventail": 1.3, "intervalle": 0.14}},
	"Toupie céleste": {
		"ecart": 4.6, "tir": {"tourne": 0.9, "revient": true}, "cible": [[0.0, "souleve", 1.0]],
	},
	"Shuriken explosif": {
		"ecart": 4.2, "tir": {"intervalle": 0.75}, "explosion": 2.2,
		"cible": [[0.0, "vole", 1.8], [0.75, "revient", 2.4]],
	},
	"Parchemin explosif": {
		"ecart": 3.2, "heros": [[0.08, 0.5, -2.4, 0.0, 0.7]], "tours": [[0.08, 0.5, -1.0]],
		"tir": {"colle": 1.0}, "explosion": 1.5, "cible": [[0.0, "vole", 2.6]],
	},
	"Meurtre de corbeaux": {
		"ecart": 5.0, "tir": {"escadron": true, "intervalle": 0.06, "vitesse": 15.0},
	},
	"Ten-Chi-Jin": {"ecart": 5.0, "tir": {"vitesse": 9.0}, "cible": [[0.0, "souleve", 1.8]]},
	"Danse des ombres": {
		"ecart": 2.8, "ombre": [0.05, 0.34], "heros": [[0.06, 0.32, 5.2, 0.0, 0.0]],
		"retourne_a": 0.34, "pose": [0.2, "kunai_ombre", "cible", 1.0], "coups": [1.2],
		"explosion": 1.2,
	},
	"Kunai explosif": {"ecart": 5.0, "explosion": 2.5},
	"Piège à kunai": {
		"ecart": 4.6, "heros": [[0.3, 0.75, -2.6, 0.0, 0.35]],
		"pose": [0.15, "piege_kunai", "depart", 1.45],
		"cible": [[0.55, "marche", -4.2], [1.6, "recule", 1.0]], "coups": [1.6], "explosion": 2.2,
	},
	"Substitution": {
		"ecart": 1.7, "cible": [[0.45, "frappe", 0.0], [1.75, "recule", 0.8]],
		"saute_a": [[0.78, 1.4, -1]], "pose": [0.8, "buche_substitution", "depart", 0.95],
		"effets": [[0.78, "fumee_substitution", 1.0, "heros"]], "coups": [1.75], "explosion": 2.0,
	},
	# --- Taijutsu ---
	"Balayage lunaire": {
		"ecart": 1.6, "coups": [0.2], "traces": [[0.1, "trace_vrille", 1.8, 0.4, 84.0, 0.0]],
	},
	"Retourné acrobatique": {
		"ecart": 1.9, "tours": [[0.22, 0.36, -1.0]], "heros": [[0.22, 0.36, 0.3, 0.0, 0.7]],
		"coups": [0.3], "traces": [[0.25, "trace_pied", 1.7, 1.0, 0.0, 0.0]],
	},
	"Poing-canon": {"ecart": 5.0, "explosion": 3.0},
	"Uppercut céleste": {
		"ecart": 1.5, "coups": [0.18], "traces": [[0.13, "trace_poing", 1.2, 1.0, 20.0, 0.0]],
	},
	"Pied volant": {
		"ecart": 5.0, "coups": [0.42],
		"heros": [[0.1, 0.43, 3.8, 0.0, 0.7], [0.43, 0.68, -1.4, 0.0, 0.45]],
		"effets": [[0.42, "impact_etoile", 0.6, "cible"]],
	},
	"Rush": {
		"ecart": 5.6, "heros": [[0.06, 0.46, 4.0, 0.0, 0.0], [0.46, 0.64, 0.5, 0.0, 0.35]],
		"boucle": [0.0, "Taijutsu_Rush_Course", 0.3, 0.44],
		"anime": [[0.44, "Taijutsu_Rush_Coup", 0.67]],
		"coups": [0.64], "traces": [[0.56, "trace_rush", 1.9, 1.0, 0.0, 0.0]],
		"effets": [[0.64, "impact_etoile", 1.4, "cible"]],
	},
	"Charge du tigre": {
		"ecart": 6.0, "heros": [[0.06, 0.4, 3.2, 0.0, 0.0], [0.4, 0.7, 1.6, 0.0, 0.0]],
		"boucle": [0.0, "Taijutsu_Rush_Course", 0.3, 0.38],
		"anime": [[0.4, "Taijutsu_Charge_Tigre", 0.67]], "coups": [0.71],
		"effets": [[0.7, "tigre_rugit", 1.0, "heros"], [0.4, "impact_chute", 0.5, "heros"]],
	},
	"Poing éclair": {
		"ecart": 2.2, "heros": [[0.05, 0.2, 0.8, 0.0, 0.0]], "coups": [0.19],
		"traces": [[0.14, "trace_poing", 1.15, 0.95, 25.0, 0.0]],
		"effets": [[0.19, "eclat_poing", 1.0, "cible"]],
	},
	"Dragon levant": {
		"ecart": 1.6, "heros": [[0.1, 0.72, 0.5, 0.0, 1.9]], "coups": [0.24],
		"cible": [[0.24, "souleve", 1.8]], "effets": [[0.1, "dragon_montant", 1.0, "heros"]],
	},
	"Bicyclette": {
		"ecart": 4.4, "boucle": [0.06, "Taijutsu_Bicyclette", 0.3, 0.9],
		"heros": [[0.08, 0.32, 3.1, 0.95, 0.0], [0.92, 1.1, 0.0, -0.95, 0.0]],
		"coups": [0.35, 0.44, 0.53, 0.62, 0.71, 0.8], "cible": [[0.35, "souleve", 1.0]],
	},
	"Rafale": {
		"ecart": 1.5, "boucle": [0.0, "Taijutsu_Rafale", 0.24, 1.35], "finale": 1.38,
		"coups": [0.14, 0.26, 0.38, 0.5, 0.62, 0.74, 0.86, 0.98, 1.1, 1.22, 1.56],
		"cible": [[1.56, "vole", 3.2]],
	},
	"Foo fighter": {
		"ecart": 1.3, "anime": [[0.1, "Taijutsu_Foo_Fighter", 3.0]],
		"cible": [[0.38, "tombe", 0.0], [2.96, "cloue", 0.0]],
		"coups": [0.6, 0.74, 0.88, 1.02, 1.16, 1.3, 1.44, 1.58, 1.88, 2.24, 2.96],
		"effets": [
			[1.88, "impact_chute", 1.0, "cible"], [2.24, "impact_chute", 1.5, "cible"],
			[2.96, "impact_chute", 2.6, "cible"], [2.96, "impact_etoile", 1.6, "cible"],
		],
	},
	"Poursuite lunaire": {
		"ecart": 1.8, "avant": 0.55, "coups": [0.3], "cible": [[0.3, "revient", 1.6]],
		"saute_a": [[0.08, 1.2, -1]], "effets": [
			[0.06, "fumee_substitution", 1.0, "heros"], [0.1, "lancer_sort", 1.4, "heros"],
		],
		"traces": [[0.2, "trace_vrille", 1.8, 0.4, 84.0, 0.0]],
	},
	"Marque de rappel": {
		"sans_cible": true, "heros": [[0.4, 1.1, 3.4, 0.0, 0.0]], "saute_a": [[1.5, 0.0, 1]],
		"effets": [
			[0.12, "lancer_sort", 1.6, "heros"], [1.48, "fumee_substitution", 1.0, "heros"],
			[1.52, "lancer_sort", 1.6, "heros"],
		],
	},
	"Lotus": {
		"ecart": 1.6, "avant": 0.4, "saute_a": [[0.12, 0.35, -1]], "coups": [1.02],
		"anime": [[0.12, "Taijutsu_Lotus_Prise", 0.4], [1.02, "Taijutsu_Lotus_Fin", 0.5]],
		"heros": [
			[0.12, 0.13, 0.0, 1.0, 0.0], [0.16, 0.52, 0.0, 2.2, 0.0], [0.62, 1.02, 0.0, -3.2, 0.0],
			[1.04, 1.38, 1.6, 0.0, 1.0],
		],
		"vrilles": [[0.62, 1.02, 3.0]],
		"cible": [[0.16, "emporte", 2.2], [0.62, "plonge", 0.4], [1.02, "cloue", 0.0]],
		"effets": [
			[0.1, "fumee_substitution", 1.0, "heros"], [1.02, "impact_lotus", 0.8, "cible"],
			[1.02, "impact_chute", 2.0, "cible"],
		],
	},
}


## La fiche complète d'un coup : la sienne, complétée d'après ses réglages.
static func de(attaque: Attaque) -> Dictionary:
	var fiche: Dictionary = (FICHES.get(attaque.nom, {}) as Dictionary).duplicate()
	var tire := attaque.scene_projectile != null
	if not fiche.has("ecart"):
		fiche["ecart"] = 4.5 if tire else maxf(attaque.portee * 0.75, 1.4)
	if not fiche.has("heros"):
		var fin := attaque.duree_preparation + attaque.duree_active
		fiche["heros"] = [[0.0, fin, attaque.avancee, 0.0, 0.0]]
	if not fiche.has("coups") and not tire and not bool(fiche.get("sans_cible", false)):
		fiche["coups"] = _coups_d_apres(attaque)
	return fiche


# Les frappes se partagent la phase active, à parts égales.
static func _coups_d_apres(attaque: Attaque) -> Array:
	var moments: Array = []
	for i in maxi(attaque.nombre_frappes, 1):
		var part := (i + 0.5) / maxi(attaque.nombre_frappes, 1)
		moments.append(attaque.duree_preparation + attaque.duree_active * part)
	return moments
