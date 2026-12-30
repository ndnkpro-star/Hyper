---
paths:
  - "interface/**"
  - "systemes/ecran.gd"
  - "systemes/options.gd"
  - "systemes/lexique/**"
  - "outils/polices/**"
---

# Les menus, le HUD, les cartes à l'écran, les dialogues, le tactile, les options

- Boîte de dialogue réutilisable : `interface/boite_dialogue.tscn` (`BoiteDialogue.montrer(titre, message,
  choix, rappel)`). `Salle.points_loin_de(position, nombre)`.
- Interactions (E ou B) : scène `acteurs/pnj/interaction.tscn` (signal `interagi`).
- Téléphone tenu DEBOUT (portrait). Autoload `Ecran` (`systemes/ecran.gd`) : `Ecran.tactile`,
  `Ecran.portrait`, `Ecran.est_etroit()`, `Ecran.largeur()`, signal `disposition_changee`. Il règle
  `content_scale_size` (540 au tactile, 720 sinon, sur le petit côté). Tout menu doit tenir sur un écran
  d'environ 500 px de large : largeur adaptée à `Ecran.largeur()` + `ScrollContainer` « Defilement »
  autour du `CenterContainer` (modèle : `menu_armes.tscn`), `BoxContainer.vertical` si écran étroit.
- Commandes tactiles : `interface/commandes_tactiles.gd` (nœud du HUD), via `Input.action_press`.
  Une nouvelle chose avec laquelle on interagit : groupe `interactifs` + `peut_interagir()` +
  `texte_action()` (déjà fourni par `Interactif`). Aide à la visée : `Joueur.viser_ennemi_proche()`.
  Contrôle à une main (étape 258, `Options.controle_une_main`, vrai par défaut) : `GestesUneMain`
  (`interface/gestes_une_main.gd`, un `Geste` par doigt : toucher = appui bref d'`attaque`, appui long = `attaque`
  tenue, glisser = `CommandesTactiles.prendre_joystick()` / `bouger_pouce()`, balayage = `diriger()` + appui bref
  d'`esquive`) ; boutons Attaque et Roulade cachés. Cases d'options sans code dans `hud.gd` : `CaseOption`
  (`interface/case_option.gd`, export `reglage` = nom de la variable d'`Options`, `Options.definir_option()`).
- Les clics de souris des actions (Input Map) sont sur l'appareil 0 (`"device":0`) : les touchers créent
  de faux clics (appareil -1) qui ne doivent pas attaquer. Garder ce réglage pour tout nouveau clic.
- Action `pause` (Échap, Start) : menu Pause du HUD, avec l'inventaire (`TabContainer` « Onglets » :
  Améliorations / Objets / Lexique / Options, script `Inventaire`, `remplir(joueur)` ; un nouveau réglage
  va dans `Onglets/Options/Liste`, branché par `hud.gd`) et le message du lieu (`MessageLieu`,
  caché en jeu, lu via le groupe `MessageLieu.GROUPE`). Section « Image » (étape 245, `interface/reglages_image.gd`,
  construite en code comme `panneau_coop.gd`) : `Options.luminosite` / `contraste` (0,5 à 1,5), signal `image_changee`,
  `remettre_image_par_defaut()` ; appliqués par `EnvironnementReglable extends WorldEnvironment`
  (`systemes/visuel/environnement_reglable.gd`, script du nœud « Environnement » du hub, de la partie et du bac à sable :
  règle une COPIE de l'Environment, × les réglages de couleurs du lieu, suit le changement d'Environment de la partie) ;
  tout nouveau lieu 3D doit mettre ce script sur son WorldEnvironment. Curseurs du thème : `HSlider/styles/*`. Réglages joueur : autoload `Options`
  (`user://options.cfg`).
- Emojis (images des sorts et objets) : `Bonus.icone` / `Sort.icone`, affichés via `nom_avec_icone()`.
  La police `interface/polices/emoji.ttf` (ajoutée en secours par `Ecran`) n'en contient qu'une sélection :
  un nouvel emoji doit y être ajouté (voir `interface/polices/LISEZMOI.md`). Jamais de U+FE0F.
  (Étape 294 : 🐸 ajouté, refaite avec `pyftsubset` depuis Noto Color Emoji.)
  Le `.ttf.import` créé par l'éditeur doit être committé.
- Barre des boss : `BarreBoss` (`interface/barre_boss.gd`, nœud du HUD) : boss de monde (salle du boss), M le Maudit,
  ou tout ennemi du groupe `BarreBoss.GROUPE` (salle d'essai) ; jamais sans boss (`_part_vie`/`_part_trainee` à 0
  au départ, étape 250) ; portrait : sous la plaque (`HAUT_ETROIT`), grand écran : à droite de `GAUCHE_MIN_LARGE`.
  Carrés des statuts du héros : `StatutsHeros` (`interface/statuts_heros.gd`, À DROITE DE LA BARRE DE VIE de
  `PlaqueJoueur` depuis l'étape 250 : `GAUCHE`/`HAUT` suivent `PlaqueJoueur.CADRE_VIE`, s'arrêtent avant le bouton
  Pause tactile et la barre des boss, `_fin_de_ligne()`) ; malus = `Statut.est_un_malus()` ; le composant `Statuts`
  du joueur a `textes_au_dessus = false` (sauf les statuts `Statut.montre_sur_le_heros`, étape 260 : Substitution,
  Plasma, Supersub, Surcharge, Fouet de l'Osa ; `Statuts.facteur_vitesse()` remplacé par `produit(&"facteur_vitesse")`). `Statut.cumuls_max_joueur` (Fureur : 3) lu par `Statuts.cumuls_max_de()`.
- Style « Verre » de toute l'interface (étape 494, règles dans DESIGN.md) : noir fumé, liseré d'or. Trois outils, à utiliser pour TOUT
  nouvel écran : `StyleVerre` (`interface/style_verre.gd`, static : couleurs `DORE`, `TEXTE`, `LISERE`..., `ecrire()` = texte à halo posé
  sur le jeu, `dessiner_creux()` / `remplir_barre()` = barre fine, `dessiner_disque()` = bouton rond, `nombres_en_or(texte)`),
  `BoiteVerre extends StyleBox` (la plaque : dégradé, `teinte` / `teinte_bis` d'un élément, `liserer()` ; `installer()` la donne aux
  `PanelContainer` du thème au démarrage), `FondNuit` (à la place d'un `ColorRect` noir ; `force` ; dès 0,7 il cache
  les nœuds du groupe `sous_la_nuit` = HUD dessiné, par `self_modulate`, sauf si `cache_le_hud` est faux). Jamais une couleur « en dur ».
  Dialogues : `BoiteDialogue` se place en bas quand un personnage parle (portrait qui dépasse), au milieu sinon ; 2 ou 3 réponses
  courtes côte à côte. Bouton de la spéciale (tactile) = `Arme.icone_speciale` : à remplir pour toute nouvelle arme.
  Photos de tous les écrans, debout et couché : `-- --photos --menus` (`systemes/verification/photos_menus.gd`, workflow `photos.yml`).
- Thème des menus : `interface/theme_verre.tres` (réglage du projet `gui/theme/custom`) : polices
  `interface/polices/texte.ttf`, `texte_gras.ttf`, `titres.ttf` (titres et boutons ; emojis en secours ; étape 495 :
  titres « Rempart » = Grenze, textes = Piazzolla ; les changer : `outils/polices/preparer_polices.py`), panneaux
  (`PanelContainer`), boutons, onglets, barres. Variantes (`theme_type_variation`) : `Titre`, `SousTitre`,
  `Section` (titres de section), `Explication` (texte d'aide), `BoutonPrincipal`, `BoutonRond` (rond « II »
  du menu Pause sur l'écran de choix, en haut à droite comme le bouton tactile), `Onglet` / `SousOnglet`
  (boutons à bascule dans un `ButtonGroup`) + `PanneauOnglets` (cadre sous les onglets) : modèle =
  `menu_collection.gd` (étape 206 : onglets Armes / Sorts / Objets, sous-onglets par élément ; étape 207 :
  1er onglet `SECTION_ACHATS` « À acheter », texte d'onglet sur 2 lignes si `Ecran.est_etroit()`). Un nouveau menu : PAS de
  `theme_override_styles/panel` ni de couleur de texte « en dur » : utiliser le thème et ses variantes.
  Cartes de choix du HUD : `CarteChoix extends PanelContainer` (`interface/carte_choix.gd`, signal `pressed`,
  `disabled`, `remplir(categorie, icone, nom, texte, couleur, couleur_bis)`, `ajouter_ligne(texte, variation)`,
  `animer_apparition(rang, ecart)`, `choisissable` (faux = fiche à lire), `choisie` (cadre lumineux),
  `rendre_compacte()`, `ajouter_barre(valeur, max, texte)`, `celebrer()` ; variations `Carte`, `CarteActive`,
  `CarteEteinte`, `CarteCategorie`, `CarteNom`, `CarteTexte`, `CartePrix`, `CarteObtenue`). Aussi utilisée
  chez la Collectionneuse, le maître d'armes (coups, sorts) et dans l'inventaire du menu Pause. Variation
  `Essence` (texte bleu de l'Essence, emoji 💎).
- Interface en jeu (étape 190) : `PlaqueJoueur` (`interface/plaque_joueur.gd`, nœud `Plaque` du HUD,
  `brancher(joueur)`) dessine niveau + anneau d'expérience, vie (traînée, soin, vie basse), or 🪙 et
  Essence 💎 ; `IconeSort` (`interface/icone_sort.gd`, nœud `Sort`, `brancher(lanceur)`) : le sort hors
  tactile (recharge circulaire, utilisations, éclat quand il est prêt). Animations en temps réel
  (`Time.get_ticks_msec()`), car `Engine.time_scale` change (Ressenti). `mouse_filter` PASS sans `accept_event()` sur les clics : le
  `ScrollContainer` parent défile au doigt. Tweens d'interface : `set_ignore_time_scale(true)` (Ressenti).
- Menus en `CanvasLayer` : mettre `visible = false` DANS la scène (.tscn), pas seulement dans `_ready()`,
  pour qu'un script qui ne se charge pas ne laisse pas un menu bloquer l'écran.
- Coup débloqué : `interface/notification_nouveaute.gd` (nœud du HUD, en haut à droite, écoute
  `Progression.coup_debloque` / `nouveautes_changees`) ; `Progression.nouveaux_coups(marquer_vus)` (section
  `nouveautes` de la sauvegarde), vidée à l'ouverture du menu du maître d'armes (« ! » au-dessus de lui).
  `progression.gd` est à 20 fonctions publiques (limite gdlint) : ajouter plutôt des fonctions privées.
- `interface/hud.gd` approche la limite de 1000 lignes de gdlint (984 à l'étape 249) : avant d'y ajouter beaucoup, en extraire
  une partie dans un script à part (comme `inventaire.gd`, `tableau_fin.gd` = tableau de fin de partie).
  Menu Pause ouvrable depuis l'écran de choix (`Hud.pause_sur_choix`, bouton `BoutonMenuPause` ; fermer la
  pause rouvre le choix sans relancer le jeu).
  `Hud.offrir_bonus_general()` : 3 bonus généraux au choix (après boss de monde, mini-boss, M le Maudit),
  file `generaux_en_attente` traitée dans `_fermer_choix()` comme `niveaux_en_attente`.
- COMBO : `CompteurCombo` (`interface/compteur_combo.gd`, nœud du HUD, tout en `_draw()`) lit `Ressenti.coup_porte(coup)` (émis par
  `Ressenti.quand_coup_porte`, donc chaque coup DIRECT du héros de cet appareil) et `Joueur.coup_recu` ; `DELAI` 5 s, figé quand le
  héros ne peut rien faire. Toute nouvelle façon de frapper qui doit compter passe par `Ressenti.quand_coup_porte`.
- IMAGES DE CHARGEMENT (étape 459) : `ImagesChargement` (`interface/images_chargement.gd`, dans le `Rideau` quand « Chargement… » est
  écrit ; liste `SCENES`, fichiers `interface/chargement/<scene>_debout.jpg` et `_couche.jpg`, `.import` pré-écrits en compression avec
  perte). Photos faites par le PHOTOGRAPHE : `-- --photos [--angles] --monde N` (`systemes/verification/photographe.gd`, workflow
  `photos.yml`) : une fonction `_scene_<nom>()` par image, jeu figé, caméra à part dans un `SubViewport`. Refaire une image =
  changer sa scène ou son angle (`CADRES`), pousser, puis `outils/essais/lire_captures.py` et `outils/essais/ranger_images.py`.
  JAMAIS d'image de l'Horlogerie ni du Cirque dans `SCENES` (demande du 23/12/2026).
- Héros touché (étape 484) : `EffetTouche` (`interface/effet_touche.gd` + `.gdshader`, 1er nœud du HUD, donc sous le reste), branché sur
  `Joueur.coup_recu` : bords rouges du côté du coup (`_cote_de_l_ecran()`), étincelles `ReactionCoup.etinceler(lieu, point, direction, elements,
  couleur_sans_element)` (static, aussi pour les ennemis) ; tremblement dans `Ressenti.quand_joueur_touche()` (`TREMBLEMENT_RECU_MIN` / `MAX`).
  Un effet plein écran se dessine transparent quelques images au départ (`IMAGES_DE_PREPARATION`), sinon à-coup au 1er usage.
- Effets « juteux » et interface (étapes 485 à 493, 23/12/2026, choix de la personne dans DESIGN.md) :
  `ChiffreDegats.afficher(cible, montant, couleur, coup = false)` : `coup` vrai = un coup direct (grand saut, doré, étoile dès 100 dégâts).
  `CorpsElastique` (`acteurs/joueur/corps_elastique.gd`, `Joueur.elastique`, `rebondir(force)`) ; écrasement des ennemis dans `ReactionCoup`.
  `Ressenti.noir_et_blanc()` (coup final) lu par `EnvironnementReglable`. `CelebrationNiveau.jouer(joueur)` (await, dans
  `Hud._quand_niveau_gagne`, `Hud.fete_en_cours`). `BoutonsElastiques` (nœud d'`Ecran`) anime TOUS les `BaseButton` tout seul ;
  `VolDeCarte.lancer(joueur)` prend `CarteChoix.derniere_choisie`. `EffetTouche.battement_du_coeur()` (static, sous `PART_VIE_BASSE`),
  lu aussi par `PlaqueJoueur` (or et Essence discrets : `_reste_or`, `_vue_or`...).
  Dialogues : `BoiteDialogue.personnage` (fiche `DescriptionModele`) ou `formes` (formes simples) à remplir avant `montrer()` : le
  `PortraitDialogue` (`interface/portrait_dialogue.gd`, SubViewport à part) montre qui parle ; rien = texte seul ; plus de `TEXTE_LONG`
  lettres = sans portrait. Tout nouveau personnage qui parle le remplit.
  Entre deux salles : `Rideau.fermer()` / `ouvrir()` = `PanDeVerre` (`avancee` 0 → 1 → 2) ; `fermer_tout_de_suite()` = image et fondu.
  Photos de tout l'écran : `-- --photos --ressenti` (`systemes/verification/photos_ressenti.gd`, workflow `photos.yml`).
  `hud.gd` est à 996 lignes (PLEIN). Pas de son, pas de couleur par monde, emojis gardés (choix de la personne).
- `Hud._proposer_niveau()` : le niveau traité = `experience.niveau - niveaux_en_attente`, le sort
  s'améliore dès que `niveau >= 10 × niveau_sort` (jamais d'égalité : on peut gagner plusieurs niveaux d'un coup). `Hud.DELAI_AVANT_CHOIX` 0,45 /
  `DELAI_ENTRE_DEUX_CHOIX` 0,25 ; `hud.gd` est à 998 lignes.
- Étape 562 : un `TexteEcran` se cache tout seul pendant une pause (`NOTIFICATION_PAUSED`), sauf en `PROCESS_MODE_ALWAYS` (scènes jouées jeu figé).
  Avant d'ouvrir une fenêtre de choix, attendre la fin d'un titre (`SpectacleLoterie.attendre_la_fin_du_titre()`), jamais une durée. Essai des
  enchaînements : `-- --photos --reglages --combos` (`EssaiCombos`, lignes « COMBO » : dégâts, hauteur, part du temps où l'ennemi est malmené ;
  ajouter un combo = une ligne de `COMBOS` ; `--seulement-combos` pour eux seuls).
- Menu du maître d'armes (étapes 585 à 588, règles dans DESIGN.md) : `MenuArmes` (`interface/menu_armes.gd`, `Case` COUP_1 … SORT, `montrer_la_case()`,
  `cartes` mises à jour sur place par `_actualiser()`), en haut `BandeauEquipement` (cadre d'or « Combo » dessiné dans son `_draw()`, étape 589), « Mes sets » = `ListeSets` + `SetsEnregistres`
  (`systemes/progression/sets_enregistres.gd`, static, section « sets » de la sauvegarde, 6 places, chemins des fichiers) ; `BoutonSur` = bouton qui demande
  « Sûr ? » ; textes d'un coup = `TextesArmes`. ÉTIQUETTES : `Attaque.effets` (cases à cocher `EFFET_...`) et `Attaque.demande`, à REMPLIR pour tout
  nouveau coup. APPUI LONG : `FenetreCoup.jouer(menu, attaque, arme)` (`extends FicheSort`) → `TheatreCoup` (`systemes/visuel/theatre_coup.gd`, monde à
  part, aucune règle du jeu) qui suit une fiche de `ScenesDesCoups.FICHES` (clé = `Attaque.nom`) : tout nouveau coup qui n'est pas un simple coup sur
  place a la sienne (renommer un coup = renommer sa clé). Vérifié par `VerifierCoups` (lignes « VERIF coups », « VERIF sets »). Essais :
  `-- --photos --reglages --menu-armes` (+ `--theatre` : chaque coup en 4 images).
- CARTES PRÉCIEUSES : `CarteChoix.precieuse = Objet.est_rare(contenu)`, à écrire partout où l'on crée la carte d'un objet ; dessin = `ParurePrecieuse`.
- CARTES : `ParureCarte` = toutes les cartes, `ParurePrecieuse` = les rares ; `CarteChoix.barree` = grosse croix rouge.
