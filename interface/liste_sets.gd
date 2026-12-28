# liste_sets.gd
# La page « Mes sets » du maître d'armes (étape 587, demande du 28/12/2026) : une carte par place
# (SetsEnregistres.NOMBRE). Toucher un set le porte ; toucher une place vide y garde l'équipement
# du moment. Sous un set : « Remplacer » et « Vider », qui demandent « sûr ? » (BoutonSur).
class_name ListeSets
extends VBoxContainer

## On a touché quelque chose : le menu fait le travail, puis appelle remplir().
signal porter_demande(numero: int)
signal garder_demande(numero: int)
signal vider_demande(numero: int)

const HAUTEUR_BOUTON: float = 40.0

var armes: CatalogueArmes = null
var sorts: CatalogueSorts = null
# Les cartes, dans l'ordre des places.
var cartes: Array[CarteChoix] = []


func _init(les_armes: CatalogueArmes, les_sorts: CatalogueSorts) -> void:
	armes = les_armes
	sorts = les_sorts
	add_theme_constant_override("separation", 10)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


## (Re)fait toutes les cartes. « a_feter » : la place qu'on vient de remplir (0 = aucune).
func remplir(a_feter: int = 0) -> void:
	for ancienne in get_children():
		remove_child(ancienne)
		ancienne.queue_free()
	cartes.clear()
	for numero in range(1, SetsEnregistres.NOMBRE + 1):
		var carte := _creer_la_carte(numero)
		cartes.append(carte)
		add_child(carte)
		if numero == a_feter:
			carte.celebrer.call_deferred()


func _creer_la_carte(numero: int) -> CarteChoix:
	var carte := CarteChoix.new()
	carte.rendre_compacte()
	var contenu := SetsEnregistres.lire(numero)
	var arme := SetsEnregistres.arme_de(contenu, armes)
	if arme == null:
		carte.remplir("SET %d" % numero, "", "Vide", "Touche pour y garder ton équipement.",
			StyleVerre.TEXTE_DOUX)
		carte.pressed.connect(func() -> void: garder_demande.emit(numero))
		return carte
	var porte := SetsEnregistres.est_porte(numero, armes, sorts)
	var sort := SetsEnregistres.sort_de(contenu, sorts)
	var coups := PackedStringArray()
	for attaque in SetsEnregistres.combo_de(contenu, arme):
		coups.append(attaque.nom)
	var couleur := sort.couleur if sort != null else StyleVerre.TEXTE_DOUX
	carte.remplir("SET %d%s" % [numero, " · PORTÉ" if porte else ""],
		sort.icone if sort != null else "", arme.nom, " · ".join(coups),
		StyleVerre.DORE if porte else couleur)
	var speciale := SetsEnregistres.speciale_de(contenu, arme)
	carte.ajouter_ligne("Spéciale : %s" % speciale.attaque.nom)
	if sort != null:
		carte.ajouter_ligne("Sort : %s" % sort.nom)
	carte.choisie = porte
	carte.pressed.connect(func() -> void: porter_demande.emit(numero))
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 8)
	rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var remplacer := _creer_un_bouton("Remplacer")
	remplacer.confirme.connect(func() -> void: garder_demande.emit(numero))
	rangee.add_child(remplacer)
	var vider := _creer_un_bouton("Vider")
	vider.confirme.connect(func() -> void: vider_demande.emit(numero))
	rangee.add_child(vider)
	carte.ajouter_noeud(rangee)
	return carte


func _creer_un_bouton(texte: String) -> BoutonSur:
	var bouton := BoutonSur.new()
	bouton.text = texte
	bouton.theme_type_variation = &"SousOnglet"
	bouton.custom_minimum_size = Vector2(112.0, HAUTEUR_BOUTON)
	return bouton
