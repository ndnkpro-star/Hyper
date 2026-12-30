---
paths:
  - "acteurs/ennemis/animation_sonne*"
  - "acteurs/ennemis/augure*"
  - "acteurs/ennemis/camp*"
  - "acteurs/ennemis/cesar*"
  - "acteurs/ennemis/corps_gambit*"
  - "acteurs/ennemis/destrier*"
  - "acteurs/ennemis/deux_mains*"
  - "acteurs/ennemis/gambit*"
  - "acteurs/ennemis/imperatrice*"
  - "acteurs/ennemis/main_geante*"
  - "acteurs/ennemis/piece_echecs*"
  - "acteurs/ennemis/pion_*"
  - "acteurs/ennemis/relevement*"
  - "acteurs/ennemis/tour_en_char*"
  - "acteurs/effets/anneau_etendard*"
  - "acteurs/effets/frappe_piece*"
  - "acteurs/effets/lumiere_au_sol*"
  - "acteurs/effets/page_echiquier*"
  - "acteurs/effets/piece_geante*"
  - "acteurs/effets/piece_glissante*"
  - "acteurs/effets/pion_crache*"
  - "acteurs/effets/sablier_attente*"
  - "acteurs/effets/trace_en_l*"
  - "niveaux/commun/tour_de_jeu.gd"
  - "niveaux/commun/plateau_incline.gd"
  - "systemes/partie/regle_tours.gd"
  - "systemes/visuel/constructeur_echiquier.gd"
  - "systemes/visuel/formes_echecs.gd"
  - "systemes/visuel/corps_transparent.gd"
  - "systemes/visuel/grand_decor/*echiquier*"
  - "interface/sablier_tours.gd"
  - "donnees/mondes/echiquier.tres"
  - "donnees/salles/echiquier/**"
---

# Le monde de l'Échiquier : tours de jeu, pièces, les Deux Mains, Gambit

- L'Échiquier (étapes 509 à 528, règles dans DESIGN.md, histoire dans `docs/IDEES_MONDES.md`) = JUMEAU de la Crypte : `Monde.jumeau` (un CHEMIN),
  tiré par `partie._tirer_les_jumeaux()` (une chance sur deux ; jamais en coop ni pendant les essais de GitHub) ; `Jeu.MONDES_JUMEAUX` = la liste pour Zango,
  le pupitre et les essais.
  `ConstructeurEchiquier extends ConstructeurPleinAir` (chemins, trous d'obus, `SolEchiquier` = tout le damier en UNE forme,
  sous les ronds rouges des attaques), `GrandDecorEchiquier` (repère posé d'après sa boîte `boite_de`, étendards, horizon). Ses 39 pièces =
  `modeles/decors/decor_echiquier.glb`, faites par l'atelier 3D (étape 515) : ne pas les refaire ici. `energie_soleil` 0,35 : ses murs sont presque blancs.
  RÈGLE (étape 510) : `RegleTours` → `TourDeJeu` (`niveaux/commun/tour_de_jeu.gd`, `TourDeJeu.de(noeud)`, `rejouer(camp, temps)`) + `SablierTours` ; `Camp`
  (`acteurs/ennemis/camp.gd`, static : `de(ennemi)` lit sa variable `camp`, `attend(ennemi)`, `pieces()`, `place_libre()`) ; statut `attend_son_tour.tres`
  (`Statut.montre_sur_les_ennemis` faux = pas de texte). ENNEMIS (étapes 511 à 514) : base `PieceEchecs` (`camp` -1 = tiré à l'arrivée, `modele_noir`, `_avant_le_modele()`,
  `AnimationSonne`, `_sonner(duree)`) → `PionGladiateur`, `TourEnChar`, `Augure`, `Destrier`, `Cesar` ; `Imperatrice extends Boss` (mini-boss, a son propre `camp`).
  Toute nouvelle pièce, boss compris : une variable `camp`, et rien faire si `Camp.attend(self)`. `PionTombe` + `Relevement` = relever un pion ; `LumiereAuSol` = cercle ou croix.
  Modèles de l'atelier 3D (étape 525, réglages dans leurs `FICHE.md`) : `DescriptionModele.moments_du_coup` = { animation : moment où elle porte } quand
  un ennemi a plusieurs attaques ; leurs animations `Brise` / `Tombe` / `Chute` montrent elles-mêmes l'objet perdu par terre : ne le cacher qu'à la fin
  (`bouclier_a_terre`, `etendard_a_terre`, `Cesar._laisser_la_litiere()`). Pas de coop.
  BOSS (`donnees/salles/echiquier/boss.tres`) : les Deux Mains (étape 526) = `DeuxMains extends Boss` (le CHEF : invisible, intouchable, pas dans le groupe `ennemis`,
  porte la vie ; `Boss.compte_comme_boss` ; le plateau = `PlateauIncline` + `PieceGlissante` + `CameraSuiveuse.pencher`) + 2 `MainGeante extends Ennemi` (la noire = la
  blanche en échelle -1 ; `Geste`, `obeir(ordre...)`, vie relayée au chef ; couche de collision `Projectile.COUCHE_DES_MAINS` : à ajouter au masque de toute
  nouvelle Area3D qui doit toucher les ennemis). Pièces géantes : `FormesEchecs` (formes faites en code), `FrappePiece` (zone CERCLE / CROIX / COULOIR), `PieceGeante`.
  Gambit (étape 527) = `Gambit extends Boss` (les RÈGLES : `Geste`, `programme`, `ouverte`, `est_protege()`, × 2 de face) + `CorpsGambit` (l'IMAGE) ;
  `PionCrache`, `PageEchiquier extends FrappeAuSol`. Faire apparaître un pion : `PieceEchecs.appeler_un_pion(boss, scene, camp, point)` (static).
  Très grand ennemi qui cache le héros : `CorpsTransparent` (`systemes/visuel/corps_transparent.gd`, `cacher(oui)`). Essais et photos : `-- --photos --echecs`
  (`photos_echecs.gd`) et `--gambit` (`photos_gambit.gd`).
