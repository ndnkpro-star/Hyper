---
paths:
  - "niveaux/**"
  - "systemes/partie/**"
  - "systemes/jeu.gd"
  - "acteurs/pnj/**"
  - "donnees/mondes/**"
  - "donnees/salles/**"
  - "donnees/evenements/**"
  - "outils/salles/**"
---

# La partie, les mondes, les salles, le hub et ses personnages, la Loterie, le Parieur

- Scène principale : `niveaux/hub.tscn`. L'autoload `Jeu` (`systemes/jeu.gd`) passe du hub à la partie.
- Une partie = `niveaux/partie.tscn` (garde Joueur, Camera, Hud) ; `partie.gd` remplace le plan de salle
  enfant de `SalleActuelle`. Elle enchaîne des MONDES (`Monde`, `donnees/mondes/*.tres` : salles, boss,
  matériaux appliqués aux nœuds Sol/Murs/Obstacles des plans, ciel, lumière, `multiplicateur_vie_ennemis`
  appliqué par la salle via `Ennemi.renforcer_vie()` avant `add_child`, sauf aux boss ; `Monde.multiplicateur_experience`
  → `Salle.multiplicateur_experience` (× `experience_donnee` de chaque ennemi, boss et Maudit compris) ; difficulté qui monte
  à chaque salle : `Partie.bonus_vie_par_salle`, `bonus_degats_par_salle` (+ `croissance_degats_par_salle` après
  `salle_debut_croissance_degats`, étape 247 : courbe comme l'XP, `partie._multiplicateur_degats_apres()`) → `Salle.multiplicateur_degats` →
  `Ennemi.multiplicateur_degats` (à transmettre à tout ennemi qu'on fait apparaître ; appliqué dans
  `Joueur.recevoir_coup` / `subir_degats_statut`, fois `Ennemi.facteur_degats` = 1,2 par défaut, M le Maudit 2,4,
  via `Joueur._multiplicateur_de()`), `salles_par_ennemi_en_plus` → `Salle.ennemis_en_plus_par_vague`).
  Vague suivante au plus tard `Salle.DELAI_VAGUE_SUIVANTE` (27 s) après la précédente. PV en partie (étape 228) :
  × `Salle.FACTEUR_VIE_ENNEMIS` (1,1, invocations comprises) ou × `Salle.FACTEUR_VIE_BOSS` (1,2 : boss, mini-boss,
  Maudit, mini-boss du Parieur) ; tout nouvel ennemi qu'on fait apparaître en partie doit les recevoir. Plans de salle : `niveaux/salles/*.tscn` (racine `salle.gd`, repères
  PointDepart / PointsApparition / PointsPortes). Types de salle : `donnees/salles/*.tres` (`TypeSalle`).
  Événements de salle : `EvenementSalle` (`donnees/evenements/`, liste `evenements` de la partie), tirés
  par `partie._tirer_evenement()` ; `EvenementSalle.coffre_sans_tresor` (coffre de statistique,
  `niveaux/commun/coffre_statistique.tscn` = coffre hérité, catalogue `catalogue_statistique.tres`,
  `titre`/`sous_titre` passés à `Hud.ouvrir_tresor`) ; `Salle.evenement` (vagues × n), `Salle.mini_boss` = `Monde.mini_boss`
  après la dernière vague (signal `mini_boss_apparu`). `Hud.annoncer(texte, couleur, taille)`.
  Plans de salle générés (étape 201) : `outils/salles/generer_plans.py <projet> [--apercu <dossier>]`
  (10 plans `salle_*.tscn` + `arene_boss_cour` / `arene_boss_croix` ; murs calculés autour du sol, garde les
  UID) ; sol en plusieurs boîtes `Sol/Forme`, `Forme2`... (+ `Collision2`...), `Salle.limites_du_sol()` =
  la boîte principale seulement ; `ConstructeurDecor` pave toutes les `Forme*` (`sols`, `_sur_le_sol()`,
  normale d'un mur = côté où il y a du sol). `partie._tirer_plan()` évite les `PLANS_A_EVITER` derniers plans.
  M le Maudit : `partie._le_maudit_surgit()` au contact d'une porte (`chance_maudit`, `scene_maudit`),
  butin = rangée de coffres (`scene_coffre`, `scene_coffre_midas`, `scene_coffre_boss`) dans `_quand_maudit_vaincu()`,
  `_ouvrir_portes()` / `types_portes` pour les rouvrir ; `Maudit extends Boss` (`acteurs/ennemis/maudit.gd`),
  `ZoneMaudite`, élément `malediction.tres` → statut `anti_soin.tres` (`Statut.bloque_soins`,
  `Statuts.bloque_les_soins()`) ; `Joueur.soigner()` renvoie les PV rendus (0 si pas de soin ; afficher
  ce nombre, il compte `Joueur.soin_en_plus`) ; `Salle.point_loin_de()`. Jamais dans une salle avec une
  fontaine (groupe `&"fontaines"`, `partie._salle_a_une_fontaine()`).
  Salle parfaite (étape 279) : `Partie.salles_parfaites`
  (`SallesParfaites`, `niveaux/commun/salles_parfaites.gd` : `commencer(salle)` dans `_entrer_dans_salle`, `terminer(joueur, hud)`
  dans `_quand_salle_terminee` ; touché = `Statistiques.degats_subis` a monté ; salles sans `vagues` ignorées ; `serie`).
  Récompenses (étape 280) : `ObjetSalleParfaite.recompenser(joueur, experience_de_la_salle)` (static ; `or_par_salle`,
  `part_experience` ; Anneau de Midas, Anneau du précurseur), XP de la salle = `SallesParfaites.experience_totale()` fin − entrée.
  Tableau de fin : `Statistiques.noter_salle(
  numero, est_boss, nom_salle)` → `nom_salle_atteinte` (« Mort dans » / « Salle » si le joueur est mort).
- Hub = clairière ronde (étape 202) : `niveaux/hub/clairiere.gd` (`Clairiere`, construit tout en code au
  `_ready` : herbe en `Image`, bordure invisible à `rayon` + 0,6, place pavée, chemins, colonnes, forêt,
  décor de chaque PNJ PLACÉ D'APRÈS LEUR POSITION (exports), `graine` fixe ; `places_prises` évite les
  chevauchements ; RIEN DE HAUT AU SUD, côté caméra, `_au_sud()`), fiches `donnees/decors/hub.tres` et
  `donnees/ambiances/hub.tres` (feuilles `niveaux/ambiances/feuilles.tscn`). Pièces posées à la main via
  `ConstructeurDecor.poser(nom, place, contour, ombre)` / `boite_de(nom)` / `terminer()`. Statue au centre :
  `niveaux/hub/statue_heros.tscn` (`StatueHeros`, fiche `statue_heros.tres` = chevalier + `chevalier_or_texture.png`,
  pose figée, transparente si le héros est derrière). Nouveau PNJ du hub : lui ajouter un export et un décor.
- Hub : Voyageur D.D (`acteurs/pnj/voyageur.gd`, objets retirés : `ObjetsRetires` (`tout_remettre()`, bouton « Tout
  remettre en jeu » de la liste, étape 281), filtrés dans
  `CatalogueBonus.disponibles_pour` ; liste = `ListeVoyageur extends ListeMidas`, `interface/liste_voyageur.gd`,
  étape 272 : crochets `_avant_dans_la_liste`, `_texte_du_sous_titre`, `_famille_de`, `_creer_carte`...) ; Zango le Dozo (onglets Bestiaire / Sapologie ; bestiaire lu dans les
  `Monde` ; chaque ennemi a un `nom_bestiaire` : le remplir pour tout nouvel ennemi).
- Salles spéciales : `TypeSalle.chance_speciale` + liste `Partie.types_speciaux` (`_ajouter_salles_speciales`) :
  coffre-fort de Midas (`nombre_coffres`, `coffre_en_plus` = `coffre_midas.tscn`, coffre avec `tout_proposer`
  → `ListeMidas` (`interface/liste_midas.gd`, étape 263 : cartes par élément, pastilles, « Prendre »)),
  Parieur (`scene_pnj` posé au centre du sol ; `acteurs/pnj/parieur.gd`), Frère de sang (`frere_de_sang.gd` :
  `Hud.offrir_ameliorations(nombre, titre)` = montées de niveau sans niveau ni sort, file `cadeaux_en_attente`).
  Loterie (étape 200) : `Partie.type_loterie` (`donnees/salles/loterie.tres`), `salle_loterie` / `loterie_visitee`,
  `partie._proposer_loterie()` (dernière porte, seule porte au dernier choix avant le boss) ; stand
  `acteurs/pnj/loterie.tscn` (`loterie.gd` : lots, forain = `donnees/modeles/forain.tres`) + `RoueLoterie`
  (`roue_loterie.gd`, construite en code : `remplir(lots)`, `tourner(index)` → signal `arretee`, `disparaitre()`).
  Étape 273 : face de la roue = UNE image (`FaceRoue extends Control`, `acteurs/pnj/face_roue.gd`, `FaceRoue.creer(disque,
  lots, rayon)` : SubViewport `UPDATE_ONCE` dessiné par `_draw()`, posé sur un disque) ; ampoules = 2 MultiMesh.
  Lots de l'étape 213 : Super bingo (`Hud.offrir_bonus_general(nombre, titre)`), boutique pour la partie
  (`Joueur.relances_boutique`, `Joueur.facteur_prix_boutique`, prix via `Hud._prix_boutique()`,
  `Hud.ouvrir_boutique(offres, catalogue)` : la relance remplit la liste du marchand).
  Marché noir (`acteurs/pnj/marche_noir.gd`, étape 196) : `Partie.scene_marche_noir` / `chance_marche_noir`
  (0,03), posé par `partie._placer_marchand()` comme le Shopper (`a_quelque_chose_a_vendre(joueur)`) ;
  `prix` (300) puis `Hud.offrir_ameliorations(1, ...)`.
  `TypeSalle.multiplicateur_or`
  (Combat doré). Partie dans le groupe `partie` : `retirer_portes()` / `ouvrir_portes()`.
- Salle d'essai : `niveaux/bac_a_sable.tscn` (`Jeu.aller_au_bac_a_sable()`), menu `interface/menu_outils.gd`
  construit depuis les catalogues. Pratique pour faire tester une nouveauté.
- Traces au sol : `partie._entrer_dans_salle()` libère les groupes `ZoneElement.GROUPE` et `TornadeFeu.GROUPE`
  (comme pièges et orbes) : tout effet qui dure au sol doit être dans un de ces groupes (ou `pieges`).
- Antichambre : `Partie.type_antichambre` (`donnees/salles/antichambre.tres`, scène `acteurs/pnj/antichambre.tscn` =
  Para + Doxe) : 1re salle du 1er monde, ne compte pas (`_entrer_dans_salle` : ni `numero_salle`, ni
  `salles_traversees`, ni `Statistiques.noter_salle`), une seule porte vers `monde.type_premiere_salle`, jamais de
  Maudit ; petit plan `niveaux/salles/antichambre.tscn` (12 × 10 m, dans `outils/salles/generer_plans.py`).
  Para (`para.gd`) / Doxe (`doxe.gd` : `catalogue` = celui du Shopper, `nombre_offres` 2, `prix_essence` 400,
  un achat) ; modèle posé par `PersonnageAntichambre.habiller()`. `Progression.ajouter_essence(montant)` accepte un
  montant NÉGATIF (jamais sous 0) : sauvegarder après.
- Parieur : `parieur.gd._cacher_les_personnages(cacher)`.
- SALLES (étape 443) : `AGRANDISSEMENT = 1.3` dans `outils/salles/generer_plans.py` (les tailles de `PLANS` sont celles
  d'AVANT) ; les 16 plans utilisés sont tous générés (aussi `arene_ouverte`, `arene_boss`, `salle_fontaine`) : ne plus les
  modifier à la main ; `arene_couloirs` et `arene_piliers` ne servent pas. Une attaque de boss qui dépend de la taille de
  la salle doit lire `Salle.limites_du_sol()`. Idées graphiques : `docs/IDEES_GRAPHIQUES.md`.
- Mondes à part (étapes 460 à 467, 22/12/2026, règles dans DESIGN.md) : `Jeu.MONDES_A_PART` (`donnees/mondes/horlogerie.tres`,
  `cirque.tres` ; PAS dans `partie.tscn`), visités par `Jeu.visiter(monde)` (pupitre de la salle d'essai, `Partie.en_visite`).
  Étape 576 : quel monde après celui-ci = `EnchainementMondes` (`systemes/partie/enchainement_mondes.gd`, nœud de la partie : `choisir_la_suite()`
  au boss vaincu, `finit_au_cirque()`, `texte_des_defis()`) : 4 mondes par partie ; boss du 2e monde en moins de
  `Partie.temps_boss_pour_l_horlogerie` (90 s) → l'Horlogerie ; 10 salles parfaites → le Cirque ; jamais en coop ni en visite. Le Lac noir
  (4e monde après un Cirque en 3e) reste à construire. Boss du Cirque (étape 475) = `marche_noir_boss.tscn`
  (`donnees/salles/cirque/boss.tres` : en ajouter un autre = l'ajouter à la liste `ennemis`). Boss de l'Horlogerie (étape 504) =
  `veuve_minuit.tscn` (`donnees/salles/horlogerie/boss.tres`). `_ouvrir_la_sortie()` (appelé par `ouvrir_portes()` quand `types_portes` est
  vide) = portail suivant d'un monde sans boss. EN VISITE,
  un boss vaincu passe aussi par `_ouvrir_la_sortie()` (porte vers le hub), JAMAIS par `_gagner_la_partie()` (sa prime d'Essence se
  gagnerait sans jouer la partie) ; `mini_boss` encore vides. Un `Ennemi` peut être créé SANS entrer dans le jeu (`Partie._modeles_du_monde()`, Zango) : il ne fabrique
  jamais de nœud en dehors de `_ready()` (pas de `var x := UnNoeud.new()`), sinon ce nœud reste perdu en mémoire (« orphelins » de
  la vérification). `_reglage_du_monde(nom)` = le plus fort des
  mondes traversés. Zango les ajoute à son bestiaire.
  RÈGLE D'UN MONDE : `Monde.regle` = `RegleMonde` (`systemes/partie/regle_monde.gd` : `installer(salle, graine)`, `sols_de(salle)`) →
  `RegleTapis` / `RegleProjecteurs`. Sol qui bouge : `SolMouvant` (`niveaux/commun/`, static `transporter(corps, delta)` = héros, ennemis,
  alliés ; `vitesse_sous(point)` = tirs ; `foudroyer(point)`) ; bases `TapisRoulant`, `GrandeRoue`. Projecteurs (étape 476) : `TirageVedette`
  (`niveaux/commun/tirage_vedette.gd`, un par salle, posé par `RegleProjecteurs` : `tirer()` toutes les `duree_vedette` s parmi
  `entites()` = groupes joueur, alliés, ennemis ; pose le statut `vedette.tres`, commande les `Projecteur.suivre(corps)`) ; un boss
  impose sa vedette avec une fonction `vedette_des_projecteurs()` (groupe `BarreBoss.GROUPE`) ; `braquer(corps)` marche jeu figé.
- Personnages du hub en 3D (étape 479) : `ModelePnj` (`acteurs/pnj/modele_pnj.gd`) pose la fiche d'une tenue sur un PNJ et le tourne vers le
  héros proche. Photos de toutes les tenues : `-- --photos --tenues` (`systemes/verification/photos_tenues.gd`, workflow `photos.yml`).
- LOTERIE : `TheatreLoterie` (scène, rideaux, projecteurs), `SpectacleLoterie` (le tirage, l'annonce du lot).
- REPOS DES DANAÏDES : `donnees/salles/repos_danaides.tres` (`Partie.type_avant_boss` depuis l'étape 553 : seule porte avant chaque boss de monde, ne compte pas ; petit plan `salle_danaides`), PNJ `acteurs/pnj/danaides/repos_danaides.gd` (`prix()`, `soin(joueur)`,
  groupe `fontaines` = pas de Maudit), décor en code `BassinDanaides` ; `TypeSalle.avec_shopper` = Shopper toujours là. Essai :
  `-- --photos --reglages --danaides` (`EssaiDanaides`).
- SOL : `Salle.rectangles_du_sol(noeud)`, `Salle.garder_sur_le_sol(noeud, point)`. Très grande zone au sol = `ZoneRonde` (coupée au bord de la salle).
- PERSONNAGES EN MODÈLE 3D (étapes 639 et 640) : `ModeleParieur` et `ModeleShopper` (`extends ModelePnj`) : `faire("Geste")` joue un geste. Le Parieur : `_gesticuler([...])` joue des gestes
  à la suite dans son portrait ; s'il gagne, `_montrer_sa_victoire()` montre sa carte `TEMPS_CARTE_GAGNANTE` (1,5 s), puis `_lancer_combat()` (étape 642). Le Shopper : `modele.servir(hud, joueur)` à l'ouverture de la boutique, il regarde l'or pour savoir s'il remercie. Le Shopper apparaît en plein jeu : sa
  fiche est préparée par `partie._modeles_du_monde()` ; un personnage déjà là quand la salle se construit (le Parieur) n'en a pas besoin.
