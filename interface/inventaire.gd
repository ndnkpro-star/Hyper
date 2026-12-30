# inventaire.gd
# L'inventaire du menu Pause : des onglets (un TabContainer).
# - « Améliorations » : les éléments de chaque partie de l'arme, le niveau de chaque élément,
#   puis les améliorations choisies en montant de niveau ;
# - « Objets » : les objets des coffres et du Shopper ;
# - « Lexique » : les mots du jeu ;
# - « Options » (étape 167) : les réglages (aide à la visée, tremblement), gérés par le HUD.
# Le HUD appelle remplir(joueur) à chaque ouverture du menu Pause.
class_name Inventaire
extends TabContainer

const COULEUR_SECTION: Color = StyleVerre.DORE
const COULEUR_TEXTE: Color = StyleVerre.TEXTE
const COULEUR_GRISEE: Color = Color(0.5, 0.53, 0.58)
## La taille des titres d'onglets, pour que les quatre tiennent sur la ligne.
const TAILLE_ONGLETS: int = 19
const TAILLE_ONGLETS_ETROITE: int = 17
## Largeur donnée d'avance aux textes du Lexique, si la liste n'a pas encore la sienne.
const LARGEUR_MIN_LEXIQUE: float = 260.0
## Les fiches du Lexique sont écrites un peu avant d'arriver à l'écran (en pixels).
const AVANCE_LEXIQUE: float = 260.0

## On garde les hauteurs de ses fiches pour tant de largeurs (avec et sans barre, debout, couché).
const LARGEURS_GARDEES: int = 4

# La hauteur de chaque fiche du Lexique, pour chaque largeur de la liste déjà vue.
static var _hauteurs: Dictionary[int, PackedFloat32Array] = {}

## Le contenu de l'onglet « Lexique » (donnees/lexique.tres).
@export var lexique: Lexique

# Les fiches du Lexique, tant qu'on le regarde (étape 634 : FicheLexique).
var fiches: Array[FicheLexique] = []
var largeur_des_fiches: int = 0

@onready var liste_ameliorations: VBoxContainer = $Ameliorations/Liste
@onready var liste_objets: VBoxContainer = $Objets/Liste
@onready var liste_lexique: VBoxContainer = $Lexique/Liste
@onready var defilement_lexique: ScrollContainer = $Lexique


func _ready() -> void:
	# Le titre de chaque onglet (par défaut, ce serait le nom du nœud, sans accent).
	set_tab_title(0, "Améliorations")
	set_tab_title(1, "Objets")
	set_tab_title(2, "Lexique")
	set_tab_title(3, "Options")
	_adapter_a_l_ecran()
	Ecran.disposition_changee.connect(_adapter_a_l_ecran)
	visibility_changed.connect(_suivre_le_lexique)
	liste_lexique.visibility_changed.connect(_suivre_le_lexique)
	liste_lexique.sort_children.connect(_ecrire_les_fiches_visibles, CONNECT_DEFERRED)
	defilement_lexique.get_v_scroll_bar().value_changed.connect(
		func(_place: float) -> void: _ecrire_les_fiches_visibles())


func _adapter_a_l_ecran() -> void:
	add_theme_font_size_override("font_size",
		TAILLE_ONGLETS_ETROITE if Ecran.est_etroit() else TAILLE_ONGLETS)


# Remplit les deux onglets.
# - Améliorations : d'abord les éléments de chaque partie de l'arme (combo, attaque
#   chargée, spéciale), puis les améliorations prises en montant de niveau.
# - Objets : ceux des coffres et du Shopper.
# Dans l'ordre où on les a eus.
func remplir(joueur: Joueur) -> void:
	_vider_liste(liste_ameliorations)
	_vider_liste(liste_objets)
	if joueur == null:
		return
	_ajouter_titre(liste_ameliorations, "Ton arme : %s" % joueur.combat.arme.nom)
	for partie in Arme.Partie.values():
		_ajouter_ligne_arme(joueur, partie)
	_ajouter_niveaux_elements(joueur)
	_ajouter_titre(liste_ameliorations, "Améliorations choisies")
	var nombre_ameliorations := 0
	var objets: Array[Bonus] = []
	var deja_listes: Array[Bonus] = []
	for bonus in joueur.bonus_obtenus:
		# Un bonus pris plusieurs fois (bonus général) n'est listé qu'une fois, avec « ×n ».
		if bonus in deja_listes:
			continue
		deja_listes.append(bonus)
		var nombre := joueur.bonus_obtenus.count(bonus)
		# Le sort n'est pas listé : il est déjà affiché (bouton Sort ou haut de l'écran).
		if bonus is BonusSort:
			continue
		# Une Amélioration est un Objet (elle utilise ses crochets), mais on la range
		# avec les améliorations.
		if bonus is Objet and not bonus is Amelioration:
			objets.append(bonus)
		else:
			_ajouter_entree(liste_ameliorations, bonus, true, nombre)
			nombre_ameliorations += 1
	if nombre_ameliorations == 0:
		_ajouter_message(liste_ameliorations, "Aucune pour l'instant : monte de niveau !")
	_lister_objets(objets)


# Les objets, rangés par famille (Feu, Eau, Vent, Foudre, puis Neutre), avec un titre par famille.
func _lister_objets(objets: Array[Bonus]) -> void:
	if objets.is_empty():
		_ajouter_message(
			liste_objets, "Aucun objet pour l'instant : on en trouve dans les coffres et chez le Shopper."
		)
		return
	# sort_custom : trie la liste avec notre propre règle (Objet.avant).
	objets.sort_custom(func(a: Bonus, b: Bonus) -> bool: return Objet.avant(a, b))
	var titre_actuel := ""
	for bonus in objets:
		var titre := (bonus as Objet).titre_famille()
		if titre != titre_actuel:
			titre_actuel = titre
			_ajouter_titre(liste_objets, titre)
		_ajouter_entree(liste_objets, bonus, false)


# Une partie de l'arme et ses éléments, ex. « Attaque chargée : Feu, Eau »
# (dans la couleur du premier élément).
func _ajouter_ligne_arme(joueur: Joueur, partie: Arme.Partie) -> void:
	var elements := joueur.combat.arme.elements_de_la_partie(partie)
	var noms := PackedStringArray()
	for element in elements:
		noms.append(element.nom)
	var ligne := Label.new()
	ligne.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ligne.add_theme_font_size_override("font_size", 17)
	if noms.is_empty():
		ligne.text = "%s : aucun élément" % Arme.NOMS_PARTIES[partie]
		ligne.add_theme_color_override("font_color", COULEUR_GRISEE)
	else:
		ligne.text = "%s : %s" % [Arme.NOMS_PARTIES[partie], ", ".join(noms)]
		ligne.add_theme_color_override("font_color", elements[0].couleur)
	liste_ameliorations.add_child(ligne)


# Le niveau de chaque élément pris (une carte ou un objet de cet élément = +1),
# ex. « 💧 Eau : niveau 4 ». Il débloque des améliorations (ex. Marée haute : Eau niveau 5).
func _ajouter_niveaux_elements(joueur: Joueur) -> void:
	var elements: Array[Element] = []
	for bonus in joueur.bonus_obtenus:
		var element := bonus.element_du_bonus()
		if element != null and not element in elements:
			elements.append(element)
	for objet in joueur.objets:
		if not objet is Amelioration and objet.famille != null and not objet.famille in elements:
			elements.append(objet.famille)
	# L'élément neutre (étape 219) : ses cartes prises (Vigueur, Puissance...).
	var niveau_neutre := Bonus.niveau_neutre(joueur)
	if elements.is_empty() and niveau_neutre == 0:
		return
	_ajouter_titre(liste_ameliorations, "Niveaux d'élément")
	for element in elements:
		_ajouter_niveau(
			"%s : niveau %d" % [element.nom_avec_icone(), Bonus.niveau_element(joueur, element)],
			element.couleur
		)
	if niveau_neutre > 0:
		_ajouter_niveau(
			"%s %s : niveau %d" % [Bonus.ICONE_NEUTRE, Bonus.NOM_NEUTRE, niveau_neutre],
			Bonus.COULEUR_NEUTRE
		)


func _ajouter_niveau(texte: String, couleur: Color) -> void:
	var ligne := Label.new()
	ligne.add_theme_font_size_override("font_size", 17)
	ligne.text = texte
	ligne.add_theme_color_override("font_color", couleur)
	liste_ameliorations.add_child(ligne)


# Le Lexique n'existe que pendant qu'on le regarde (étape 631). Avant, ses 200 fiches étaient
# écrites dès l'arrivée dans chaque lieu, menu fermé : tout ce texte prenait 80 Mo de mémoire,
# et sur un téléphone le navigateur finissait par fermer la page.
# Étape 634 : et même ouvert, seules les fiches à l'écran sont écrites (FicheLexique).
func _suivre_le_lexique() -> void:
	if not is_visible_in_tree():
		_vider_liste(liste_lexique)
		fiches.clear()
	elif _lexique_a_remplir():
		# Deux images : le temps que la liste prenne sa vraie largeur.
		for _i in 2:
			await get_tree().process_frame
		if is_inside_tree() and _lexique_a_remplir():
			_remplir_lexique()


func _lexique_a_remplir() -> bool:
	return liste_lexique.is_visible_in_tree() and liste_lexique.get_child_count() == 0


# L'onglet « Lexique » : les éléments (lus dans leurs fichiers), puis chaque entrée, rangée
# sous le titre de sa catégorie (dans l'ordre où les catégories apparaissent).
func _remplir_lexique() -> void:
	_vider_liste(liste_lexique)
	fiches.clear()
	if lexique == null:
		return
	var categories: Array[String] = []
	for entree in lexique.entrees:
		if not entree.categorie in categories:
			categories.append(entree.categorie)
	# Les éléments viennent juste après la première catégorie (« Les bases »).
	var place_elements := mini(1, categories.size())
	categories.insert(place_elements, "Éléments")
	for categorie in categories:
		_ajouter_titre(liste_lexique, categorie)
		if categorie == "Éléments":
			for element in lexique.elements:
				_ajouter_definition(element.nom_avec_icone(), element.description, element.couleur)
		for entree in lexique.entrees:
			if entree.categorie == categorie:
				var titre := entree.titre if entree.icone.is_empty() \
					else "%s %s" % [entree.icone, entree.titre]
				_ajouter_definition(titre, entree.texte, COULEUR_SECTION.lightened(0.3))
	_mesurer()


func _ajouter_definition(titre: String, texte: String, couleur: Color) -> void:
	var fiche := FicheLexique.new()
	fiche.titre = titre
	fiche.texte = texte
	fiche.couleur = couleur
	liste_lexique.add_child(fiche)
	fiches.append(fiche)


func _largeur_lexique() -> int:
	return roundi(maxf(liste_lexique.size.x, LARGEUR_MIN_LEXIQUE))


# La hauteur de chaque fiche, avec un vrai texte écrit puis effacé. Une seule fois par largeur.
func _mesurer() -> void:
	largeur_des_fiches = _largeur_lexique()
	if not _hauteurs.has(largeur_des_fiches):
		if _hauteurs.size() >= LARGEURS_GARDEES:
			_hauteurs.clear()
		_hauteurs[largeur_des_fiches] = _hauteurs_pour(largeur_des_fiches)
	var hauteurs := _hauteurs[largeur_des_fiches]
	for i in fiches.size():
		fiches[i].montrer(false, largeur_des_fiches, 0)
		fiches[i].custom_minimum_size.y = hauteurs[i]


func _hauteurs_pour(largeur: int) -> PackedFloat32Array:
	var hauteurs := PackedFloat32Array()
	var ecart := liste_lexique.get_theme_constant(&"separation")
	# (Dans la liste, pour avoir les bonnes polices ; effacé avant qu'elle ne se range.)
	var essai := Control.new()
	liste_lexique.add_child(essai)
	for fiche in fiches:
		var nom := FicheLexique.ligne(fiche.titre, FicheLexique.TAILLE_TITRE, Color.WHITE, largeur)
		var suite := FicheLexique.ligne(fiche.texte, FicheLexique.TAILLE_TEXTE, Color.WHITE, largeur)
		essai.add_child(nom)
		essai.add_child(suite)
		hauteurs.append(nom.get_minimum_size().y + ecart + suite.get_minimum_size().y)
		nom.free()
		suite.free()
	essai.free()
	return hauteurs


# Seules les fiches à l'écran (et juste autour) sont écrites ; les autres rendent leur mémoire.
func _ecrire_les_fiches_visibles() -> void:
	if fiches.is_empty() or not is_visible_in_tree():
		return
	# La barre est apparue, ou l'écran a tourné : les hauteurs ne sont plus les bonnes.
	if largeur_des_fiches != _largeur_lexique():
		_mesurer()
	var ecart := liste_lexique.get_theme_constant(&"separation")
	var haut := defilement_lexique.scroll_vertical - AVANCE_LEXIQUE
	var bas := defilement_lexique.scroll_vertical + defilement_lexique.size.y + AVANCE_LEXIQUE
	for fiche in fiches:
		var a_l_ecran := fiche.position.y + fiche.size.y > haut and fiche.position.y < bas
		fiche.montrer(a_l_ecran, largeur_des_fiches, ecart)


func _ajouter_titre(liste: VBoxContainer, texte: String) -> void:
	var titre := Label.new()
	titre.text = texte
	# Variante « Section » du thème : lettres gravées dorées.
	titre.theme_type_variation = &"Section"
	titre.add_theme_font_size_override("font_size", 20)
	# Un peu d'espace au-dessus des titres (sauf le premier).
	if liste.get_child_count() > 0:
		var espace := Control.new()
		espace.custom_minimum_size.y = 10
		liste.add_child(espace)
	liste.add_child(titre)


func _vider_liste(liste: VBoxContainer) -> void:
	for enfant in liste.get_children():
		liste.remove_child(enfant)
		enfant.queue_free()


# Une ligne de l'inventaire : une petite carte (voir CarteChoix), à lire seulement :
# l'emoji, le nom (« ×3 » si on l'a pris plusieurs fois), la description.
# « avec_categorie » : la sorte de bonus en haut (AMÉLIORATION, GÉNÉRAL...).
func _ajouter_entree(
	liste: VBoxContainer, bonus: Bonus, avec_categorie: bool, nombre: int = 1
) -> void:
	var carte := CarteChoix.new()
	carte.rendre_compacte()
	carte.choisissable = false
	var nom := bonus.nom
	if nombre > 1:
		nom += " ×%d" % nombre
	# La carte d'un élément combiné (Vents ardents) a ses deux couleurs.
	var couleur_bis := Color(0, 0, 0, 0)
	if bonus.element_du_bonus() != null:
		couleur_bis = bonus.element_du_bonus().couleur_secondaire
	carte.remplir(
		bonus.categorie().to_upper() if avec_categorie else "", bonus.icone_affichee(), nom,
		bonus.description.strip_edges(), bonus.couleur, couleur_bis
	)
	carte.precieuse = Objet.est_rare(bonus)
	liste.add_child(carte)


func _ajouter_message(liste: VBoxContainer, texte: String) -> void:
	var message := Label.new()
	message.text = texte
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size", 16)
	message.add_theme_color_override("font_color", COULEUR_GRISEE)
	liste.add_child(message)
