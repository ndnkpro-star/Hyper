# soin_allies.gd
# Petits outils pour SOIGNER les alliés du joueur (étape 402), utilisés par The Lover (le Lien
# d'amour) et The Loved (sa zone de soin). Les « alliés » : le héros lui-même et tout ce qui
# est dans le groupe des alliés (Ennemi.GROUPE_ALLIES : Buddy, Âme sœur, The Lover, The Loved).
# Ce n'est pas un nœud : juste des fonctions « static ».
class_name SoinAllies
extends RefCounted

const COULEUR_SOIN: Color = Color(1.0, 0.55, 0.75)


# Le héros et ses alliés encore debout (ceux qu'on peut toucher).
static func allies_de(joueur: Joueur) -> Array[Node3D]:
	var liste: Array[Node3D] = []
	if not is_instance_valid(joueur):
		return liste
	if not joueur.est_mort:
		liste.append(joueur)
	for noeud in joueur.get_tree().get_nodes_in_group(Ennemi.GROUPE_ALLIES):
		var allie := noeud as Node3D
		if allie == null or allie == joueur or not allie.has_method("peut_etre_touche"):
			continue
		if allie.call("peut_etre_touche"):
			liste.append(allie)
	return liste


# La part de ses PV qui lui reste (1 = pleine vie).
static func part_de_vie(allie: Node3D) -> float:
	if allie is Joueur:
		var pv := (allie as Joueur).points_de_vie
		return pv.actuels / maxf(pv.maximum, 1.0)
	if "vie" in allie and "vie_max" in allie:
		return float(allie.get("vie")) / maxf(float(allie.get("vie_max")), 1.0)
	return 1.0


# Soigne un allié ; écrit « +10 » au-dessus de lui. Rend les PV vraiment rendus.
static func soigner(allie: Node3D, montant: float) -> float:
	if not is_instance_valid(allie) or montant <= 0.0:
		return 0.0
	var avant := _vie_de(allie)
	if allie is Joueur:
		(allie as Joueur).soigner(montant)
	elif allie.has_method("soigner"):
		allie.call("soigner", montant)
	var rendu := maxf(_vie_de(allie) - avant, 0.0)
	# (Buddy écrit déjà ses soins lui-même.)
	if rendu >= 1.0 and not (allie is Buddy):
		ChiffreDegats.afficher_texte(allie, "+%d" % roundi(rendu), COULEUR_SOIN)
	return rendu


# L'allié qui a la plus petite part de ses PV (sans « sauf ») ; null s'il n'y en a pas.
static func le_plus_blesse(joueur: Joueur, sauf: Node3D = null) -> Node3D:
	var meilleur: Node3D = null
	var plus_petite := INF
	for allie in allies_de(joueur):
		if allie == sauf:
			continue
		var part := part_de_vie(allie)
		if part < plus_petite:
			plus_petite = part
			meilleur = allie
	return meilleur


static func _vie_de(allie: Node3D) -> float:
	if allie is Joueur:
		return (allie as Joueur).points_de_vie.actuels
	if "vie" in allie:
		return float(allie.get("vie"))
	return 0.0
