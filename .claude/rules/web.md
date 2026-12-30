---
paths:
  - ".github/workflows/**"
  - "outils/web/**"
  - "outils/moteur/**"
  - "systemes/page_web.gd"
  - "systemes/boite_noire.gd"
  - "systemes/brouillons.gd"
  - "systemes/verification/verifier_decor.gd"
  - "systemes/verification/essai_memoire.gd"
  - "systemes/verification/essai_combat.gd"
  - "outils/essais/**"
  - "export_presets.cfg"
---

# La version web : construction, page, gardien, moteur, rapport de l'iPhone

- Version web : `export_presets.cfg` (préréglage « Web », sans threads) + workflow
  `.github/workflows/version_web.yml` (image `barichello/godot-ci:4.7.2`, GitHub Pages). Le web utilise le
  rendu Compatibility : éviter les effets propres à Forward+/Mobile. Pas de Mac : pas de build iOS natif.
  `export_presets.cfg` est versionné : n'y mettre JAMAIS de mot de passe (signature Android/iOS) ;
  utiliser les secrets GitHub ou les réglages locaux de l'éditeur.
  `project.godot` : `editor/export/convert_text_resources_to_binary=false` À GARDER : la conversion des
  `.tres` en binaire à l'export vidait les `PackedStringArray` (`DecorMonde.dalles`...) → aucun décor de
  salle sur le web. Vérification automatique à chaque construction : `-- --verifier-decor` (lu par
  `Jeu._ready()`) ajoute `systemes/verification/verifier_decor.gd` (lignes « VERIF » du journal GitHub),
  lancée avec l'éditeur ET avec la version publiée de Godot sur le `.pck` exporté (4 machines à la fois, étape 635). La version publiée
  n'écrit PAS les erreurs de script (la fonction s'arrête et renvoie null) ; `outils/` n'est pas exporté.
  Étape 257 : `_traverser_les_mondes()` (entrée + `SALLES_PAR_MONDE` salles de chaque monde, via `partie._entrer_dans_monde`
  / `_changer_de_salle`) écrit des lignes « VERIF mémoire » (objets, nœuds, orphelins, ressources, groupes, classes
  les plus nombreuses) : une fuite = un nombre qui monte de salle en salle. `CompteurImages` : 2e ligne (nœuds,
  dessins, mémoire vidéo).
- PAGE WEB (étape 543) : après l'export, `outils/web/preparer_page.py` (travail « Préparer la page » de `version_web.yml`) donne aux fichiers un nom tiré
  de leur contenu, écrit `version.txt` et ajoute `outils/web/gardien.html` en haut de la page : version périmée → va chercher la neuve ; « webglcontextlost »
  → panneau en français. `PageWeb.noter(etat)` (`systemes/page_web.gd`) dit à la page où on en est ; `PageWeb.coupures()` = les coupures notées (Pause >
  Options > Image). Si une mise à jour de Godot change sa page, `preparer_page.py` s'arrête et rien n'est publié : l'adapter. Essai en quelques secondes :
  `node outils/web/essai_gardien.js <page exportée par Godot>`. `Statistiques.noter_salle()` enregistre la progression à chaque salle.
  MÉMOIRE GRAPHIQUE (étape 542) : `-- --essai-memoire [--monde N] [--tours N]` dans un vrai navigateur (`outils/essais/essai_web.js`, workflow
  `essai_web.yml`) : lignes « CARTE » du journal (images, formes, tampons, mémoire du moteur après chaque lieu). Règles (étape 544) : tout nouveau
  `Sky` a `radiance_size = 1` ; ombre du soleil et finesse de l'écran selon la qualité (`Options.OMBRES`, `Options.NETTETE` →
  `PageWeb.limiter_la_nettete()`, un nombre ENTIER) ; après avoir refait `emoji.ttf`, lancer `outils/polices/alleger_emojis.py` ; pas de nouvelle taille
  d'écriture sans besoin (chaque taille garde ses propres images de lettres). `project.godot` (étape 545) : `gl_compatibility/item_buffer_size` 1024
  (dessin des menus : 21 réserves de 2 Mo avec la valeur de Godot, de 128 Ko depuis l'étape 634) et limites de Jolt réduites (réserve de calcul de la physique).
- BOÎTE NOIRE : `BoiteNoire` (`systemes/boite_noire.gd`, web seulement, créée par `Jeu`) dit à la page ce qui se passe (`PageWeb.noter_evenement()`) ;
  `gardien.html` garde les 60 derniers événements, le rythme des 12 dernières secondes et les comptes de la puce ; bouton « Copier le rapport » du
  panneau de coupure et de Pause > Options > Image (`PageWeb.dernier_rapport()`). `WEBGL_provoking_vertex` y est réglé sur le premier coin (moins de
  travail pour Safari).
  ESSAIS : `-- --essai-combat [--monde N] [--arme X] [--coups a,b] [--sans sorts,cartes] [--grace]` (`essai_combat.gd`, combat sans fin joué tout seul) ;
  workflow `essai_safari.yml` (à la main, vrai Safari sur Mac, iPhone simulé, ou Chrome : `outils/essais/essai_safari.js`, lignes « RYTHME », « LECTURES »,
  « IMAGE COUPÉE ») ; les machines Mac peuvent se faire attendre longtemps, Chrome part tout de suite.
- MÉMOIRE DU JEU SUR LE WEB : `gardien.html` réserve `RESERVE` Mo au lancement (160 : deux tours des 7 mondes demandent 138, étape 634 ; `hyper_reserve` dans la page : « non » = ce téléphone a refusé, plus jamais essayé). Si l'essai
  web montre que la mémoire grandit encore en pleine partie, augmenter `RESERVE`. Une page fermée par le téléphone est reconnue au retour (`#relance`).
  Ce que chaque morceau du jeu pèse : workflow `essai_place.yml` (`outils/essais/mesurer_memoire.gd`, lignes « PLACE »).
- MÉMOIRE DU JEU SUR LE TÉLÉPHONE (étape 631 ; un iPhone ferme la page quand elle prend trop de place ; la mémoire du jeu ne fait que grandir, jamais rétrécir) :
- Mesurer : workflow `essai_moteur.yml` (à la main) : `quoi` = `["chrome"]` (lignes « PLACE », « GRANDIT », « CARTE », « LETTRES » ; `jeu` = `--essai-memoire --tours 2`, ou `--detail`
  = les grands menus) ou `["tas"]` (lignes « TAS » : la mémoire famille par famille) ; vrai Safari : `essai_safari.yml`, lignes « EMPREINTE ».
