# menu_armes.gd
# Le menu du maître d'armes, sur UN seul écran (refait à l'étape 586, choix de la personne du
# 28/12/2026) :
# - en haut (à gauche sur un écran large), TOUT l'équipement : l'arme, les 3 coups du combo,
#   l'attaque chargée, la spéciale et le sort de départ (BandeauEquipement). La case en or est
#   celle qu'on règle ;
# - en dessous (à droite sur un écran large), la liste de ce qu'on peut y mettre : elle seule
#   défile ;
# - « Fermer » (la croix), « Combo d'origine » et « Mes sets » restent toujours sous le doigt.
# Un seul toucher suffit : un coup se place dans la case en or, et la case suivante est choisie
# toute seule. Un coup déjà dans le combo change de place (pas de doublon). Retoucher une case en or
# la vide (le combo garde toujours au moins un coup).
# Rester appuyé sur un coup : le héros le joue en 3D (FenetreCoup). Sur un sort : ses niveaux 2 et 3
# (FicheSort).
# Toucher une arme la porte tout de suite. Une arme ou un sort pas encore débloqué chez la
# Collectionneuse est éteint : on peut regarder l'arme, mais pas partir avec.
# Chaque changement est sauvegardé tout de suite, et le héros du hub le reçoit (pour l'essayer).
class_name MenuArmes
extends CanvasLayer

## Les cases de l'équipement, dans l'ordre du bandeau (les 3 premières : le combo).
enum Case { COUP_1, COUP_2, COUP_3, CHARGEE, SPECIALE, SORT }

const COULEUR_CHOISIE: Color = StyleVerre.DORE
const COULEUR_VERROUILLE: Color = Color(0.55, 0.55, 0.6)
# Ce qu'on montre à la place du nom d'un coup jamais obtenu (étape 328).
const COUP_SECRET: String = "???"
const CASE_VIDE: String = BandeauEquipement.CASE_VIDE
# Le panneau n'est jamais plus large que cela, et sa colonne de gauche (écran large).
const LARGEUR_MAX: float = 1100.0
const LARGEUR_GAUCHE: float = 410.0
const BORD: int = 12

## La liste des armes à afficher.
@export var catalogue: CatalogueArmes
## La liste des sorts à afficher.
@export var catalogue_sorts: CatalogueSorts

var arme: Arme = null
# Le combo en cours de modification : 3 cases, chacune une Attaque ou null (vide).
var combo_edite: Array = []
var case_choisie: int = Case.COUP_1
# Vrai : la liste montre les sets, au lieu de ce qui va dans la case choisie.
var sets_ouverts: bool = false
# Les sorts sont rangés par élément : celui qu'on regarde (null = « Neutre »).
var element_affiche: Element = null
var element_choisi: bool = false
# Les coups débloqués que le joueur n'avait pas encore vus (marqués « Nouveau » dans ce menu).
var coups_nouveaux := PackedStringArray()
# Les cartes de la liste : le coup, la spéciale ou le sort -> sa carte. (Après un choix, on change
# leur aspect sans refaire la liste : elle ne bouge pas sous le doigt.)
var cartes: Dictionary = {}

@onready var bords: MarginContainer = $Bords
@onready var boite: VBoxContainer = $Bords/Panneau/Boite
@onready var corps: BoxContainer = $Bords/Panneau/Boite/Corps
@onready var gauche: VBoxContainer = $Bords/Panneau/Boite/Corps/Gauche
@onready var bandeau: BandeauEquipement = $Bords/Panneau/Boite/Corps/Gauche/Equipement
@onready var aide: Label = $Bords/Panneau/Boite/Corps/Gauche/Aide
@onready var defilement: ScrollContainer = $Bords/Panneau/Boite/Corps/Defilement
@onready var liste: VBoxContainer = $Bords/Panneau/Boite/Corps/Defilement/Marges/Liste
@onready var actions: HBoxContainer = $Bords/Panneau/Boite/Actions
@onready var bouton_fermer: Button = $Bords/Panneau/Boite/Entete/BoutonFermer
@onready var bouton_origine: BoutonSur = $Bords/Panneau/Boite/Actions/BoutonOrigine
@onready var bouton_sets: Button = $Bords/Panneau/Boite/Actions/BoutonSets


func _ready() -> void:
	visible = false
	bouton_fermer.pressed.connect(fermer)
	bouton_origine.confirme.connect(_remettre_le_combo_d_origine)
	bouton_sets.pressed.connect(_ouvrir_ou_fermer_les_sets)
	bandeau.arme_touchee.connect(_choisir_arme)
	bandeau.case_touchee.connect(_toucher_une_case)
	Ecran.disposition_changee.connect(_adapter_a_l_ecran)


func est_ouvert() -> bool:
	return visible


func ouvrir() -> void:
	if catalogue == null or catalogue.armes.is_empty():
		return
	_adapter_a_l_ecran()
	# Pause : le hub s'arrête, sauf ce menu (réglé sur « Process > Mode : Always »).
	get_tree().paused = true
	visible = true
	# Les nouveaux coups sont marqués « Nouveau » pendant ce passage, puis comptent comme vus
	# (l'icône ⚔ du HUD et le « ! » au-dessus du maître d'armes disparaissent).
	coups_nouveaux = Progression.nouveaux_coups(true)
	bandeau.preparer(catalogue.armes)
	sets_ouverts = false
	element_choisi = false
	# On ouvre sur l'arme équipée.
	_regarder(Progression.arme_choisie(catalogue))
	montrer_la_case(Case.COUP_1)
	bandeau.cases[0].grab_focus.call_deferred(Ecran.tactile)


func fermer() -> void:
	visible = false
	_vider_la_liste()
	# À la fin de l'image : la touche utilisée pour fermer ne déclenche rien d'autre.
	get_tree().set_deferred("paused", false)


# Échap (ou B sur la manette) ferme aussi le menu.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()


# Écran large (téléphone couché, ordinateur) : l'équipement et les boutons à gauche, la liste à
# droite. Téléphone debout : tout en une colonne, les boutons en bas.
func _adapter_a_l_ecran() -> void:
	var large := not Ecran.est_etroit()
	var cote := maxi(BORD, roundi((Ecran.largeur() - LARGEUR_MAX) / 2.0))
	bords.add_theme_constant_override("margin_left", cote)
	bords.add_theme_constant_override("margin_right", cote)
	corps.vertical = not large
	gauche.custom_minimum_size.x = LARGEUR_GAUCHE if large else 0.0
	# (Le message prend la place qui reste : les boutons sont tout en bas de la colonne.)
	aide.size_flags_vertical = Control.SIZE_EXPAND_FILL if large else Control.SIZE_SHRINK_BEGIN
	var place: Control = gauche if large else boite
	if actions.get_parent() != place:
		actions.reparent(place, false)


# --- Ce qu'on règle --------------------------------------------------------------------

# Regarde cette arme : son combo, sa spéciale. (Sans la porter : voir _choisir_arme.)
func _regarder(nouvelle_arme: Arme) -> void:
	arme = nouvelle_arme
	combo_edite = []
	for attaque in Progression.combo_choisi(arme):
		combo_edite.append(attaque)
	while combo_edite.size() < Arme.TAILLE_COMBO_MAX:
		combo_edite.append(null)


# On a touché une arme : elle devient l'arme équipée (sauvegardé), et le joueur du hub la reçoit
# tout de suite. Verrouillée : on la regarde seulement.
func _choisir_arme(nouvelle_arme: Arme) -> void:
	_regarder(nouvelle_arme)
	sets_ouverts = false
	montrer_la_case(Case.COUP_1)
	if not Progression.est_debloque_contenu(arme):
		_dire("Verrouillée : %d Essence chez la Collectionneuse." % Progression.prix_deblocage(arme))
		return
	Progression.definir_arme_choisie(arme)
	var joueur := _joueur()
	if joueur != null:
		joueur.combat.equiper_arme(arme)
	_dire("Tu pars avec : %s." % arme.nom)


# On a touché une case : elle passe en or et la liste montre ce qui y va. Déjà en or : on la vide
# (un coup du combo seulement).
func _toucher_une_case(index: int) -> void:
	if index == case_choisie and not sets_ouverts and index <= Case.COUP_3:
		if combo_edite[index] != null:
			_vider_la_case()
			return
	sets_ouverts = false
	montrer_la_case(index)


## Choisit une case de l'équipement (voir Case) et montre la liste de ce qu'on peut y mettre.
func montrer_la_case(index: int) -> void:
	# D'une case du combo à l'autre, la liste est la même : on ne la refait pas.
	var meme_liste := index <= Case.COUP_3 and case_choisie <= Case.COUP_3 and not cartes.is_empty()
	meme_liste = meme_liste and liste.get_meta(&"arme", null) == arme
	case_choisie = index
	_actualiser()
	if not meme_liste:
		_remplir_la_liste.call_deferred()
	match index:
		Case.CHARGEE:
			_dire("Garde le bouton d'attaque appuyé. Elle ne se change pas.")
		Case.SPECIALE:
			_dire("Touche une spéciale. Reste appuyé pour la voir.")
		Case.SORT:
			_dire("Touche ton sort de départ. Reste appuyé : niveaux 2 et 3.")
		_:
			_dire("Touche le coup %d. Reste appuyé pour le voir." % (index + 1))


# Place un coup dans la case en or, puis passe à la suivante. S'il est déjà ailleurs dans le combo,
# les deux cases échangent leur contenu.
func _placer_coup(attaque: Attaque) -> void:
	if case_choisie > Case.COUP_3:
		return
	var ancienne := combo_edite.find(attaque)
	if ancienne >= 0 and ancienne != case_choisie:
		combo_edite[ancienne] = combo_edite[case_choisie]
	combo_edite[case_choisie] = attaque
	var message := "%s : coup %d." % [attaque.nom, case_choisie + 1]
	case_choisie = (case_choisie + 1) % Arme.TAILLE_COMBO_MAX
	_enregistrer_le_combo(message)


func _vider_la_case() -> void:
	if _nombre_de_coups() <= 1:
		_dire("Garde au moins un coup.")
		_actualiser()
		return
	var nom := (combo_edite[case_choisie] as Attaque).nom
	combo_edite[case_choisie] = null
	_enregistrer_le_combo("%s retiré." % nom)


func _nombre_de_coups() -> int:
	return combo_edite.size() - combo_edite.count(null)


func _remettre_le_combo_d_origine() -> void:
	var combo: Array[Attaque] = []
	combo.append_array(arme.combo)
	Progression.definir_combo(arme, combo)
	_regarder(arme)
	_recharger_arme_du_joueur()
	sets_ouverts = false
	montrer_la_case(Case.COUP_1)
	_dire("Combo d'origine remis.")


# Sauvegarde le combo et le donne tout de suite au joueur du hub (pour l'essayer).
func _enregistrer_le_combo(message: String) -> void:
	var combo: Array[Attaque] = []
	for attaque in combo_edite:
		if attaque != null:
			combo.append(attaque)
	Progression.definir_combo(arme, combo)
	_recharger_arme_du_joueur()
	_actualiser()
	_dire(message)


# Le joueur du hub reçoit tout de suite le nouveau réglage, s'il porte cette arme.
func _recharger_arme_du_joueur() -> void:
	var joueur := _joueur()
	if joueur != null and joueur.combat.arme_originale == arme:
		joueur.combat.charger_arme()


# Choisit l'attaque spéciale de l'arme (étape 214) : sauvegardée, et essayable tout de suite.
func _choisir_speciale(speciale: SpecialeArme) -> void:
	arme.choisir_speciale(speciale)
	_recharger_arme_du_joueur()
	_actualiser()
	_dire("Ta spéciale : %s." % speciale.attaque.nom)


func _choisir_sort_de_depart(sort: Sort) -> void:
	Progression.definir_sort_de_depart(sort)
	var joueur := _joueur()
	if joueur != null:
		joueur.lanceur_sort.equiper(sort)
	_actualiser()
	_dire("Ton sort de départ : %s." % sort.nom)


func _joueur() -> Joueur:
	return get_tree().get_first_node_in_group(&"joueur") as Joueur


# --- Les sets (étape 587) ----------------------------------------------------------------

func _ouvrir_ou_fermer_les_sets() -> void:
	sets_ouverts = not sets_ouverts
	if not sets_ouverts:
		montrer_la_case(case_choisie)
		return
	_actualiser()
	_remplir_la_liste.call_deferred()
	_dire("Un set garde ton arme, ton combo, ta spéciale et ton sort.")


func _porter_le_set(numero: int) -> void:
	var portee := SetsEnregistres.porter(numero, catalogue, catalogue_sorts)
	if portee == null:
		_dire("Cette arme est verrouillée.")
		return
	_regarder(portee)
	var joueur := _joueur()
	if joueur != null:
		joueur.combat.equiper_arme(portee)
		joueur.lanceur_sort.equiper(Progression.sort_de_depart(catalogue_sorts))
	_refaire_les_sets("Set %d porté : %s." % [numero, portee.nom])


# Garde l'équipement PORTÉ (pas l'arme verrouillée qu'on serait en train de regarder).
func _garder_le_set(numero: int) -> void:
	SetsEnregistres.enregistrer(numero, Progression.arme_choisie(catalogue),
		Progression.sort_de_depart(catalogue_sorts))
	_refaire_les_sets("Set %d enregistré." % numero, numero)


func _vider_le_set(numero: int) -> void:
	SetsEnregistres.vider(numero)
	_refaire_les_sets("Set %d vidé." % numero)


func _refaire_les_sets(message: String, a_feter: int = 0) -> void:
	_actualiser()
	_dire(message)
	for enfant in liste.get_children():
		if enfant is ListeSets:
			# call_deferred : on ne supprime pas une carte pendant qu'elle signale le toucher.
			(enfant as ListeSets).remplir.call_deferred(a_feter)


# --- Affichage ---------------------------------------------------------------------------

func _dire(message: String) -> void:
	aide.text = message


# Met à jour le bandeau et l'aspect des cartes déjà là, sans refaire la liste.
func _actualiser() -> void:
	var contenus: Array[String] = []
	for attaque: Attaque in combo_edite:
		contenus.append(attaque.nom if attaque != null else CASE_VIDE)
	contenus.append(arme.attaque_chargee.nom if arme.attaque_chargee != null else CASE_VIDE)
	var speciale := arme.speciale_choisie()
	contenus.append(speciale.attaque.nom)
	var sort := Progression.sort_de_depart(catalogue_sorts)
	contenus.append(sort.nom if sort != null else CASE_VIDE)
	bandeau.montrer(arme, contenus, -1 if sets_ouverts else case_choisie)
	bouton_sets.set_pressed_no_signal(sets_ouverts)
	for contenu: Resource in cartes:
		var carte := cartes[contenu] as CarteChoix
		if contenu is Attaque:
			_marquer_un_coup(carte, contenu as Attaque)
		elif contenu is SpecialeArme:
			_marquer_une_speciale(carte, contenu as SpecialeArme, speciale)
		elif contenu is Sort:
			_marquer_un_sort(carte, contenu as Sort, sort)


# Enlève toutes les cartes. Aussi à la fermeture (étape 634) : cachées, elles gardaient leur place
# en mémoire jusqu'à la prochaine visite.
func _vider_la_liste() -> void:
	for ancienne in liste.get_children():
		liste.remove_child(ancienne)
		ancienne.queue_free()
	cartes.clear()


# Refait la liste. Elle est appelée avec call_deferred : on ne supprime pas un bouton au moment
# même où il signale qu'on vient de le toucher.
func _remplir_la_liste() -> void:
	_vider_la_liste()
	# Fermé entre-temps : rien à écrire.
	if not visible:
		return
	liste.set_meta(&"arme", arme)
	defilement.scroll_vertical = 0
	if sets_ouverts:
		var sets := ListeSets.new(catalogue, catalogue_sorts)
		sets.porter_demande.connect(_porter_le_set)
		sets.garder_demande.connect(_garder_le_set)
		sets.vider_demande.connect(_vider_le_set)
		liste.add_child(sets)
		sets.remplir()
		return
	match case_choisie:
		Case.CHARGEE:
			_lister_la_chargee()
		Case.SPECIALE:
			for speciale in arme.speciales_possibles():
				_ajouter_une_speciale(speciale)
		Case.SORT:
			_lister_les_sorts()
		_:
			_montrer_l_avancement()
			for coup in arme.coups:
				_ajouter_un_coup(coup)
	_actualiser()


# L'avancement de l'arme, au-dessus de ses coups : son niveau, et la barre du prochain coup.
func _montrer_l_avancement() -> void:
	var utilisations := Progression.utilisations(arme)
	var prochain := Progression.prochain_coup(arme)
	var texte := Label.new()
	texte.theme_type_variation = &"Explication"
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.text = "Niveau %d · %d utilisations" % [Progression.niveau(arme), utilisations]
	liste.add_child(texte)
	if prochain == null:
		texte.text += " · tous les coups sont débloqués"
		return
	texte.text += " · prochain coup à %d" % prochain.utilisations_requises
	var barre := ProgressBar.new()
	barre.show_percentage = false
	barre.custom_minimum_size.y = 12
	barre.max_value = prochain.utilisations_requises
	barre.value = utilisations
	liste.add_child(barre)


# La carte d'un coup de l'arme : ce qu'il fait (dégâts, portée...), son effet spécial et ses
# étiquettes. Pas encore débloqué : grisée, SANS son nom (« ??? », étape 328 : on voit qu'il existe
# et quand il arrive, pas ce qu'il est).
func _ajouter_un_coup(coup: CoupDeblocable) -> void:
	var carte := _nouvelle_carte()
	var attaque := coup.attaque
	if not Progression.est_debloque(arme, coup):
		carte.remplir(
			"VERROUILLÉ", "", COUP_SECRET,
			"Débloqué à %d utilisations" % coup.utilisations_requises, COULEUR_VERROUILLE
		)
		carte.disabled = true
		return
	cartes[attaque] = carte
	if attaque.description != "":
		carte.ajouter_ligne(attaque.description)
	carte.ajouter_etiquettes(attaque.noms_des_effets())
	carte.pressed.connect(_placer_coup.bind(attaque))
	_montrer_en_3d_si_on_reste_appuye(carte, attaque)


func _marquer_un_coup(carte: CarteChoix, attaque: Attaque) -> void:
	var place := combo_edite.find(attaque)
	var nom := attaque.nom
	if attaque.resource_path in coups_nouveaux:
		nom = "✨ " + nom
	carte.remplir(
		"COUP %d" % (place + 1) if place >= 0 else "COUP", "", nom, TextesArmes.decrire(attaque),
		COULEUR_CHOISIE if place >= 0 else attaque.couleur_affichee()
	)
	carte.choisie = place >= 0


# L'attaque chargée : une seule carte, à lire (la toucher la montre en 3D).
func _lister_la_chargee() -> void:
	var attaque := arme.attaque_chargee
	if attaque == null:
		return
	var carte := _nouvelle_carte()
	carte.remplir("ATTAQUE CHARGÉE", "", attaque.nom, TextesArmes.decrire(attaque),
		attaque.couleur_affichee())
	if attaque.description != "":
		carte.ajouter_ligne(attaque.description)
	if attaque.attaque_finale != null:
		carte.ajouter_ligne("%s : %s" % [
			attaque.attaque_finale.nom, TextesArmes.decrire(attaque.attaque_finale)])
	carte.ajouter_ligne("Prête après %s s." % TextesArmes.nombre(arme.duree_charge))
	carte.ajouter_etiquettes(attaque.noms_des_effets())
	carte.pressed.connect(func() -> void: FenetreCoup.jouer(self, attaque, arme))
	_montrer_en_3d_si_on_reste_appuye(carte, attaque)


# La carte d'une attaque spéciale : ce qu'elle fait, ce qu'elle demande et sa recharge.
func _ajouter_une_speciale(speciale: SpecialeArme) -> void:
	var carte := _nouvelle_carte()
	cartes[speciale] = carte
	var attaque := speciale.attaque
	if speciale.description.is_empty() and attaque.description != "":
		carte.ajouter_ligne(attaque.description)
	var recharge := speciale.texte_recharge()
	# (Une spéciale qui a sa propre description ne montre pas ses chiffres : son énergie est ici.)
	if not speciale.description.is_empty():
		recharge += " · " + TextesArmes.energie(attaque, true)
	carte.ajouter_ligne(recharge)
	var demande := TextesArmes.demande(attaque)
	if not demande.is_empty():
		carte.ajouter_ligne(demande)
	carte.ajouter_etiquettes(attaque.noms_des_effets())
	carte.pressed.connect(_choisir_speciale.bind(speciale))
	_montrer_en_3d_si_on_reste_appuye(carte, attaque, true)


func _marquer_une_speciale(carte: CarteChoix, speciale: SpecialeArme, portee: SpecialeArme) -> void:
	var attaque := speciale.attaque
	var choisie := speciale.resource_path == portee.resource_path
	var texte := speciale.description
	if texte.is_empty():
		texte = TextesArmes.decrire(attaque, true)
	carte.remplir(
		"SPÉCIALE CHOISIE" if choisie else "SPÉCIALE", speciale.icone, attaque.nom, texte,
		COULEUR_CHOISIE if choisie else attaque.couleur_affichee()
	)
	carte.choisie = choisie


func _montrer_en_3d_si_on_reste_appuye(
		carte: CarteChoix, attaque: Attaque, speciale: bool = false) -> void:
	carte.appui_long_actif = true
	carte.appui_long.connect(func() -> void: FenetreCoup.jouer(self, attaque, arme, speciale))


func _nouvelle_carte() -> CarteChoix:
	var carte := CarteChoix.new()
	carte.rendre_compacte()
	liste.add_child(carte)
	return carte


# --- Les sorts ---------------------------------------------------------------------------

# Les sorts sont rangés par élément (🔥 Feu, 💨 Vent, ⚡ Foudre, 💧 Eau...) : une rangée de boutons,
# puis les sorts de l'élément choisi. Toucher un sort le choisit comme sort de départ.
func _lister_les_sorts() -> void:
	var depart := Progression.sort_de_depart(catalogue_sorts)
	var groupes := _sorts_par_element()
	if groupes.is_empty():
		return
	# La première fois : l'élément du sort de départ.
	if not element_choisi:
		element_choisi = true
		element_affiche = depart.element_du_sort() if depart != null else null
	var groupe_affiche: Dictionary = groupes[0]
	for groupe in groupes:
		if groupe["element"] == element_affiche:
			groupe_affiche = groupe
	element_affiche = groupe_affiche["element"] as Element
	# La rangée des éléments (elle passe à la ligne sur un écran étroit).
	var rangee := HFlowContainer.new()
	rangee.add_theme_constant_override("h_separation", 8)
	rangee.add_theme_constant_override("v_separation", 8)
	liste.add_child(rangee)
	for groupe in groupes:
		rangee.add_child(_creer_bouton_d_element(groupe["element"] as Element))
	for sort: Sort in groupe_affiche["sorts"]:
		_ajouter_un_sort(sort)


# Le nom de l'élément (avec son emoji), en or s'il est ouvert.
func _creer_bouton_d_element(element: Element) -> Button:
	var bouton := Button.new()
	# Sans élément : les sorts neutres (Fouet de l'Osa, étape 219).
	bouton.text = (
		element.nom_avec_icone() if element != null
		else "%s %s" % [Bonus.ICONE_NEUTRE, Bonus.NOM_NEUTRE]
	)
	bouton.custom_minimum_size = Vector2(110, 44)
	bouton.theme_type_variation = &"SousOnglet"
	# toggle_mode : le bouton peut rester « enfoncé » (celui de l'élément ouvert).
	bouton.toggle_mode = true
	bouton.button_pressed = element == element_affiche
	bouton.pressed.connect(_ouvrir_un_element.bind(element))
	return bouton


func _ouvrir_un_element(element: Element) -> void:
	element_affiche = element
	_remplir_la_liste.call_deferred()


# Les sorts du catalogue rangés par élément, dans l'ordre où les éléments apparaissent :
# une liste de { "element": Element (ou null), "sorts": [Sort, ...] }.
func _sorts_par_element() -> Array[Dictionary]:
	var groupes: Array[Dictionary] = []
	for sort in catalogue_sorts.sorts:
		var element := sort.element_du_sort()
		var trouve: Dictionary = {}
		for groupe in groupes:
			if groupe["element"] == element:
				trouve = groupe
		if trouve.is_empty():
			trouve = {"element": element, "sorts": []}
			groupes.append(trouve)
		(trouve["sorts"] as Array).append(sort)
	return groupes


# La carte d'un sort : son nom, ce qu'il fait et ses chiffres. Verrouillé : grisée.
func _ajouter_un_sort(sort: Sort) -> void:
	var carte := _nouvelle_carte()
	cartes[sort] = carte
	carte.ajouter_ligne(TextesArmes.decrire_sort(sort))
	if not Progression.est_debloque_contenu(sort):
		carte.ajouter_ligne("À débloquer chez la Collectionneuse.")
		carte.disabled = true
	carte.pressed.connect(_choisir_sort_de_depart.bind(sort))
	carte.appui_long_actif = sort.niveau_suivant != null
	carte.appui_long.connect(
		func() -> void: FicheSort.ouvrir(self, sort, TextesArmes.decrire_sort))


func _marquer_un_sort(carte: CarteChoix, sort: Sort, depart: Sort) -> void:
	var categorie := "SORT DE DÉPART" if sort == depart else "SORT"
	if carte.disabled:
		categorie = "VERROUILLÉ"
	carte.remplir(categorie, sort.icone, sort.nom, sort.description, sort.couleur)
	carte.choisie = sort == depart
