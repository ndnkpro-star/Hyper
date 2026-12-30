# textes_armes.gd
# Les phrases du menu du maître d'armes : ce que fait un coup, une spéciale ou un sort, en chiffres.
# (Dans un script à part depuis l'étape 586 : le menu et ses fenêtres s'en servent tous.)
# Tout est « static » : TextesArmes.decrire(attaque).
class_name TextesArmes
extends RefCounted

## Ce qu'un coup demande pour partir (voir Attaque.demande), dans l'ordre de ses cases à cocher.
const DEMANDES: Array[String] = ["à terre", "en l'air", "projeté"]


## Ex. « 12 dégâts · portée 2,6 m · arc 35° · 6 d'énergie », « 11 dégâts · ligne de 4 m... », ou
## pour un lancer : « 3 × 6 dégâts · tir 13 m · 9 d'énergie ».
static func decrire(attaque: Attaque, speciale: bool = false) -> String:
	return "%s · %s" % [_decrire_le_coup(attaque), energie(attaque, speciale)]


## Ce que coûte un coup (étape 605) : « 39 d'énergie », « 20 à 45 d'énergie », « sans énergie »,
## « 80 d'énergie, rendue s'il achève » (le Coup de grâce, étape 610).
static func energie(attaque: Attaque, speciale: bool = false) -> String:
	if attaque.cout_energie_entre != Vector2.ZERO:
		var part := Endurance.PART_SPECIALE if speciale else Endurance.PART_COUP
		var entre := attaque.cout_energie_entre * part
		return "%d à %d d'énergie" % [roundi(entre.x), roundi(entre.y)]
	var cout := roundi(Endurance.cout_du_coup(attaque, speciale))
	var texte := "%d d'énergie" % cout if cout > 0 else "sans énergie"
	if attaque.energie_rendue_si_victoire:
		texte += ", rendue s'il achève"
	if attaque.energie_gagnee_si_victoire > 0.0:
		texte += " (+ %d)" % roundi(attaque.energie_gagnee_si_victoire)
	# La Rafale paie à chaque fois que ses poings repartent.
	return texte + " par salve" if attaque.repetee_tant_que_tenue else texte


static func _decrire_le_coup(attaque: Attaque) -> String:
	var degats := "%s dégâts" % nombre(attaque.degats)
	if attaque.scene_projectile != null:
		if attaque.nombre_projectiles > 1:
			degats = "%d × %s" % [attaque.nombre_projectiles, degats]
		var texte := "%s · tir %s m" % [degats, nombre(attaque.portee_projectile)]
		if attaque.perforant:
			texte += " · traverse"
		return texte + _explosion(attaque)
	# Un objet posé au sol (le piège).
	if attaque.scene_posee != null:
		return degats + " · posé au sol" + _explosion(attaque)
	# Une ruée qui plante un objet dans chaque ennemi frôlé (Danse des ombres).
	if attaque.traverse_tout:
		return "%s · ruée %s m" % [degats, nombre(attaque.roulade_sans_cible)] + _explosion(attaque)
	# Un coup qui ne frappe que par sa technique (Pied volant, Harpon de lame...).
	if attaque.portee <= 0.0 and attaque.scene_technique != null:
		return degats
	# Plusieurs frappes (X, de l'épée) : « 2 × 9,5 dégâts ».
	if attaque.nombre_frappes > 1:
		degats = "%d × %s" % [attaque.nombre_frappes, degats]
	var portee := nombre(attaque.portee)
	if attaque.largeur_rectangle > 0.0:
		return "%s · ligne de %s m" % [degats, portee]
	if attaque.angle >= 360.0:
		return "%s · tout autour, %s m" % [degats, portee]
	return "%s · portée %s m · arc %d°" % [degats, portee, roundi(attaque.angle)]


static func _explosion(attaque: Attaque) -> String:
	if attaque.rayon_explosion <= 0.0:
		return ""
	return " · explosion %s m" % nombre(attaque.rayon_explosion)


## Ex. « Demande un ennemi à terre. » (Coup de grâce) ; vide s'il part à tout moment.
static func demande(attaque: Attaque) -> String:
	for i in DEMANDES.size():
		if attaque.demande & (1 << i) != 0:
			return "Demande un ennemi %s." % DEMANDES[i]
	return ""


## Ex. « 20 dégâts · explosion de 2,5 m · Feu · recharge 4 s ».
static func decrire_sort(sort: Sort) -> String:
	var attaque := sort.attaque
	var morceaux := PackedStringArray()
	if attaque == null:
		# Sort d'amélioration : on décrit son statut.
		var statut := sort.statut_lanceur
		if statut != null:
			if statut.facteur_vitesse != 1.0:
				morceaux.append("déplacement %s" % pourcentage(statut.facteur_vitesse))
			if statut.facteur_vitesse_attaque != 1.0:
				morceaux.append("attaque %s" % pourcentage(statut.facteur_vitesse_attaque))
			morceaux.append("pendant %s s" % nombre(statut.duree))
		morceaux.append("recharge %s s" % nombre(sort.recharge))
		return " · ".join(morceaux)
	if attaque.degats > 0.0:
		morceaux.append("%d dégâts" % roundi(attaque.degats))
	if sort.scene_effet != null:
		# Sort à effet (étape 282) : sa description dit le reste.
		pass
	elif attaque.scene_projectile != null and attaque.rayon_explosion > 0.0:
		morceaux.append("explosion de %s m" % nombre(attaque.rayon_explosion))
	elif attaque.scene_projectile != null:
		morceaux.append("projectile")
	else:
		morceaux.append("portée %s m, arc %d°" % [nombre(attaque.portee), roundi(attaque.angle)])
	for element in attaque.elements:
		morceaux.append(element.nom)
	if attaque.annule_projectiles:
		morceaux.append("dissipe les projectiles")
	if sort.utilisations > 1:
		morceaux.append("%d utilisations" % sort.utilisations)
	morceaux.append("recharge %s s" % nombre(sort.recharge))
	return " · ".join(morceaux)


## 1.3 -> « +30 % » ; 0.5 -> « -50 % ».
static func pourcentage(facteur: float) -> String:
	var ecart := roundi((facteur - 1.0) * 100.0)
	return ("+%d %%" if ecart >= 0 else "%d %%") % ecart


## 2.5 -> « 2,5 » ; 4.0 -> « 4 ».
static func nombre(valeur: float) -> String:
	if is_equal_approx(valeur, roundf(valeur)):
		return str(roundi(valeur))
	return ("%.1f" % valeur).replace(".", ",")
