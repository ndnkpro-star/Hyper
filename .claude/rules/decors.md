---
paths:
  - "systemes/visuel/constructeur_*"
  - "systemes/visuel/decor_monde.gd"
  - "systemes/visuel/ambiance_monde.gd"
  - "systemes/visuel/lueur_decor.gd"
  - "systemes/visuel/modele_coffre.gd"
  - "systemes/visuel/selon_qualite.gd"
  - "systemes/visuel/grand_decor/**"
  - "donnees/decors/**"
  - "donnees/ambiances/**"
  - "niveaux/ambiances/**"
  - "niveaux/hub/**"
  - "niveaux/commun/carte_postale.gd"
  - "niveaux/commun/coffre*"
  - "niveaux/commun/fontaine*"
  - "niveaux/commun/porte_monde.gd"
  - "modeles/decors/**"
  - "modeles/kaykit/**"
  - "outils/decor/**"
  - "interface/reglages_qualite.gd"
---

# Le décor des salles et des mondes, l'horizon, les ambiances, la qualité d'image

- 4e monde, le Volcan (étape 237) : `donnees/mondes/volcan.tres`, salles `donnees/salles/volcan/`, décor
  `donnees/decors/volcan.tres` (palette `palette_volcan.png` + kit en plus `modeles/kaykit/volcan/pieces_volcan.glb`,
  texture `texture_volcan.png`, faits par `outils/decor/construire_volcan.py`), ambiance `volcan.tres` (braises
  `niveaux/ambiances/braises.tscn`). Dernier monde de la partie (`partie.tscn`, liste aussi chez Zango et dans
  `verifier_decor.gd`).
- Décor des salles : `Monde.decor` (`DecorMonde`, `systemes/visuel/decor_monde.gd`, fiches `donnees/decors/*.tres`)
  → `ConstructeurDecor` (`constructeur_decor.gd`), appelé à la fin de `Monde.habiller()` avant `add_child` :
  pièces des kits (`modeles/kaykit/donjon/pieces_donjon.glb`, `cimetiere/pieces_cimetiere.glb` : un nœud racine
  par pièce, nom en français), posées en `MultiMeshInstance3D` (nœud `Decor` de la salle) par-dessus les
  boîtes `Sol/Forme`, `Murs/*/Forme`, `Obstacles/*/Forme` (cachées, collisions gardées). Mur du bas de
  l'écran (normale vers -Z) = muret bas. `DecorMonde.palette` remplace la texture des pièces du kit principal.
  Objets jamais près de `PointsPortes`, `PointDepart` ni du centre. Kits refaits par `outils/decor/construire_kits.py`
  (dalles : dessus à y = 0 ; pièces accrochées : dos à z min, hauteur prévue pour un mur de 4 m ;
  `mur_ruine`, `muret_ruine`, `eboulis` partent de leur origine vers +x ; arbres, `arche`, `chemin_*`,
  `poteau_lanterne` (bras vers +z), étagères, fioles, malles... ajoutés à l'étape 202 pour le hub).
- Coffres 3D (étape 194) : nœud `Modele` (`ModeleCoffre`, `systemes/visuel/modele_coffre.gd`) de `coffre.tscn`,
  pièces du kit `modeles/kaykit/donjon/coffres.glb` (`outils/decor/construire_coffres.py` ; couvercle dans le
  repère de sa charnière, `ModeleCoffre.CHARNIERE`), `palette` par coffre (`palette_midas.png`,
  `palette_statistique.png`), `echelle`, `piece_socle`/`hauteur_socle`, `nombre_tas` ; enfants animés s'ils
  existent : `Lueur`, `Etincelles`, `Jaillissement` (au `ouvrir()`), `Rayon` (`rayon_lumiere.gdshader`).
  `process_mode` ALWAYS. Boîtes `Caisse`/`Couvercle` cachées si `construit` (sinon gardées). Le coffre spécial
  d'une salle (`coffre_en_plus`) est au milieu de la rangée (`partie._placer_tresor_et_boutique`).
- Ambiance lumineuse : `Monde.ambiance` (`AmbianceMonde`, `systemes/visuel/ambiance_monde.gd`, fiches
  `donnees/ambiances/*.tres`) : `appliquer(environnement, soleil, vignette)` dans `partie._entrer_dans_monde`
  (copie de l'Environment : lumière ambiante en couleur, brume, glow, tonemap Filmic, réglages de couleurs ;
  soleil) et `decorer(salle)` à la fin de `Monde.habiller()` (particules `ParticulesAmbiance extends
  CPUParticles3D`, `niveaux/ambiances/*.tscn`, `adapter(ConstructeurDecor.boite_du_sol(salle))`). Vignette :
  `interface/vignette.tscn` (`Vignette`, CanvasLayer -1, shader `vignette.gdshader`), nœud de `partie.tscn`.
  Flammes : nœuds vides `lumiere_N` dans les pièces des kits (échelle = taille de la flamme, écrits par
  `kit.piece(..., lumieres=...)`) → `ConstructeurDecor._allumer_les_flammes()` pose un `LueurDecor`
  (`systemes/visuel/lueur_decor.gd` : halo, tache au sol, `OmniLight3D` pour `DecorMonde.lumieres_max`
  flammes au plus, à 4 m les unes des autres, coupée par `Options.lumieres_torches`). Ce qui brille :
  masques d'émission `DecorMonde.lueurs` / `lueurs_kit_en_plus` (`lueurs_*.png`, noir = rien) × `force_lueurs`.
- Plein air (étape 221, Ruines) : `DecorMonde.plein_air` → `ConstructeurPleinAir extends ConstructeurDecor`
  (`systemes/visuel/constructeur_plein_air.gd` : herbe = grand `PlaneMesh` « Herbe » + `materiau_herbe(hasard)`
  partagé avec `Clairiere`, Sol caché ; coins pavés `coins`, `dalles_posees` ; chemins ; murs du fond en ruine
  `_poser_les_ruines()` (variation de hauteur, `murs_effondres`, `colonnes_murs`, lierre accroché au HAUT de
  chaque pan, repère = haut de la face avant) ; dehors `_planter_le_dehors()` : arbres sauf au sud et sauf
  `_cacherait_le_sol()`, sinon `plantes_basses`). Exports du groupe « Plein air » (faux/vides par défaut) ;
  `DecorMonde.piliers` (obstacles carrés au hasard). Copies du décor rangées par `[Mesh, ombre]`.
  Piliers (étape 233) : `DecorMonde.facteur_hauteur_piliers`, `habillage_piliers` (+ `echelle_habillage_piliers`),
  posés par `ConstructeurDecor._poser_le_pilier()` (Glacier : colonne `pilier` × 1,4 + `pilier_glace` au pied).
  Fontaine de soin construite en code (`niveaux/commun/fontaine.gd`, étape 233).
  Pièces faites en code (`kit_decor.py` : `boule`, `buisson`, `touffe`, `lierre`, `arbre_feuillu`,
  `changer_de_case`) ; verts peints dans les cases (3..6, 3) de `texture_cimetiere.png`.
- QUALITÉ (étape 445) : `Options.qualite` (`Options.Qualite` ECONOME / NORMALE / BELLE, signal `qualite_changee`) ;
  `SelonQualite` (`systemes/visuel/selon_qualite.gd`) = une boîte dont le contenu se voit à partir de `minimum` (caché = aucun
  dessin) ; ses `avec_ombre` perdent leur ombre en Économe, ses `deux_matieres` changent de matériau. Tout nouveau décor
  coûteux va dans un `SelonQualite`.
  PIÈCES (étapes 446-453) : `DecorMonde.kit_atelier` (`modeles/decors/decor_<monde>.glb`, commande `docs/MODELES_DECORS.md`,
  LIVRÉS à l'étape 453, repères du fond aux étapes 499 et 505 : 53 pièces, lignes « VERIF atelier » ; jamais d'image de lueurs sur ces pièces) ; si une pièce
  manque, `ConstructeurDecor._piece(nom)` prend la version provisoire de `PiecesProvisoires`
  (`systemes/visuel/grand_decor/provisoires_*.gd`, faite avec `FormesDecor`). Parties spéciales par le nom du nœud
  (`Glace`, `Lave`, `Verre`, `Grille`, `Fresque`, `Feuillage`) → `MatieresDecor` (glace = `glace_decor.gdshader` : opacité
  selon l'angle de vue, 0,34 pour un bloc, 0,72 pour une porte). `ConstructeurDecor.monter(nom)` = une pièce seule.
  Pièces rares collées : `FusionDecor` (`fusion_decor.gd`) = un seul dessin par matière pour toutes les pièces provisoires et de
  l'atelier (`ConstructeurDecor.a_fusionner`) ; les formes de `FormesDecor` gardent leurs listes de points en meta.
  GRAND DÉCOR : `DecorMonde.grand_decor` = une fiche `GrandDecor` (`donnees/decors/grand_decor_*.tres`, classes `GrandDecorRuines`
  / `Glacier` / `Crypte` / `Volcan`) : `preparer(chantier)` pose les pièces AVANT les autres objets (son propre hasard), réserve
  `places_prises`, `murs_pris`, `dehors_pris` ; `construire(chantier)` = `HorizonDecor` (mer, falaise, 3 plans de silhouettes : 3
  dessins) puis `_ajouter_le_reste()` (eau, aurore, `EruptionLointaine`, `TracesDePas`, lumière des vitraux). `OmbresContact` :
  une seule forme par salle (`ombres` toujours, `ombres_en_plus` avec le grand décor). Neige = `DecorMonde.neige` →
  `neige_decor.gdshader` sur le kit principal. Priorités de dessin (transparents) : ombres -20, empreintes -18, eau -17, vitraux
  -16 : tout le reste (cercles des attaques) passe par-dessus. Shaders : `unshaded` ou toon, jamais SCREEN_TEXTURE ni DEPTH_TEXTURE.
  Images peintes par `outils/decor/dessiner_images.py`. Rien de solide : les collisions restent celles du plan.
  PORTES (étape 448) : `PorteMonde.creer(decor, couleur)` → `Portail.habiller(porte)` (`niveaux/commun/porte_monde.gd`).
  CARTE POSTALE (étape 452) : `CartePostale.jouer(...)` (`niveaux/commun/carte_postale.gd`, 2e caméra, héros DISABLED,
  `Salle.en_attente`), à la fin de `partie._entrer_dans_monde()` ; jamais en coop ni sans écran ; `CartePostale.en_cours`.
- REPÈRES d'arrière-plan (étape 458) : `GrandDecor.reperes` (noms de pièces) + `reperes_par_salle`, un sac par monde (`_sacs`), posés par
  `_poser_les_reperes()` ; versions provisoires `ReperesClairs` / `ReperesSombres` (`systemes/visuel/grand_decor/`), partie spéciale
  `Lueur` (sans ombre, couleur par pièce : `MatieresDecor.LUEURS`). Nouveau repère = une pièce du kit + son nom dans la fiche
  `donnees/decors/grand_decor_*.tres`. `GrandDecor.repere_d_essai` : impose un repère (banc d'essai, photographe).
  Modèles de l'atelier (étapes 499 et 505, tous les mondes) ; `clocher_ensorcele` et `arbre_lanternes` n'ont PAS
  de version en code. La lave d'un repère tombe jusqu'à y = -7,6 m : suit `HorizonDecor.piton` (`RAYON_PITON` 5), ne pas le changer.
- Tout ce qui est posé au sol dans le monde 1 passe au-dessus de ses dalles (5 cm).
- SOL du Glacier : plaques `sol_taniere_*` de 4 m
  (`ConstructeurDecor._paver()` tourne la dalle AVANT de l'étirer : garder cet ordre), restes = `DecorMonde.objets_epars`. Un sol de monde doit rester assez
  sombre ou assez neutre pour que les zones de danger s'y voient. Essais : `-- --photos --reglages --pylones` et `--taniere` (`EssaiTaniere`).
