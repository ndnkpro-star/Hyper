# Modèles 3D du jeu

## D'où viennent-ils ?
- `kaykit/` : personnages des packs **KayKit** de **Kay Lousberg** (www.kaylousberg.com),
  sous licence **CC0** (domaine public : utilisables partout, même dans un jeu vendu, sans obligation
  de citer l'auteur ; on le cite quand même, par politesse). Licences d'origine : `kaykit/LICENCE_*.txt`.
  - « KayKit : Adventurers Character Pack 1.0 » : `chevalier.glb` (le héros), `barbare.glb` (ennemi de
    base, boss des Ruines), `voleur_capuche.glb` (archer), `mage.glb` (M le Maudit).
    `chevalier_noir_texture.png` : la texture du chevalier repeinte pour le Frère de sang (armure noire,
    cape rouge), et `voleur_noir_texture.png` : le voleur repeint en violet sombre pour le marché noir.
    Faites par `outils/modeles/repeindre_textures.py` ; une fiche les donne dans `texture`.
    Pour le Glacier (étape 197) : `barbare_loup_texture.png` (le Loup-garou : fourrure sombre, yeux
    jaunes) et `mage_glace_texture.png` (l'Esprit du blizzard : blanc et bleu glace).
    Pour les évolutions de Buddy (étape 224) : `barbare_puissance_texture.png`,
    `chevalier_vigueur_texture.png`, `voleur_agilite_texture.png` et `mage_concentration_texture.png`.
  - « KayKit Character Pack : Skeletons 1.0 » : `squelette_guerrier.glb` (squelette, Champion des
    Ruines), `squelette_mage.glb` (nécromancien), `squelette_sbire.glb` (Colosse d'os), et leurs armes à
    part : `lame_squelette.glb`, `hache_squelette.glb`, `baton_squelette.glb`, `bouclier_squelette.glb`
    (posées dans la main par la fiche : `objet_main_droite` / `objet_main_gauche`).

- `creatures/` (étape 197) : les créatures du Glacier, à partir de deux modèles libres (licences dans
  `creatures/LICENCE_*.txt`) :
  - `loup.glb` : le renard « Fox » des exemples glTF de Khronos (modèle CC0 de PixelMannen ; squelette
    et animations de tomkranis et conversion glTF d'AsoboStudio et scurest, **CC BY 4.0 : il faut les
    citer**, c'est fait dans `LICENCE_loup.txt`). Repeint en loup : `loup_glace_texture.png` (loup des
    glaces, yeux bleus) et `loup_alpha_texture.png` (loup alpha, plus sombre, yeux ambre).
  - `golem.glb` : le robot « RobotExpressive » de Quaternius (CC0), en couleurs de glace (sans texture :
    les couleurs sont dans ses matériaux).
  - `oreilles_loup.glb` : deux oreilles pointues faites pour le jeu, posées sur la tête du barbare
    (Loup-garou) par la fiche (`objet_tete`, os `head`).
  - Préparés par `outils/modeles/preparer_creatures.py` (mis en mètres, animations triées, repeints).
  - `grenouille_verte.glb`, `grenouille_orange.glb`, `grenouille_rouge.glb` (étape 265) : Buddy avec la tenue
    Ninja. Faites pour le jeu par `outils/modeles/construire_grenouilles.py` : des formes arrondies (sphères
    étirées, tubes) collées aux os du squelette du chevalier, dont elles gardent toutes les animations. Sans
    image : les couleurs sont dans les matériaux. Orange : shuriken dans le dos ; rouge : écharpe bleue et
    2 katanas.
    `golem.glb` et `oreilles_loup.glb` n'ont pas d'image (donc pas de coordonnées de texture) : leurs
    `.import` ont `meshes/ensure_tangents=false` (sinon Godot affiche « UVs are required to generate
    tangents »).
  - Volcan (étape 238), faits par `outils/modeles/preparer_volcan.py` depuis les fichiers déjà là (aucun
    téléchargement) : `loup_lave_texture.png` (Molosse de lave : basalte, poitrail de lave, yeux de braise)
    et `golem_magma.glb` (Titan de magma : le golem en basalte, ses pièces claires en lave qui brille
    grâce à l'« émission » du matériau ; `.import` comme `golem.glb`).
    Étape 239 : `marteau_forge.glb`, le marteau du Roi des cendres (boss du Volcan), fait de boîtes et
    d'un prisme par `preparer_volcan.py` (sans image, `.import` comme `golem.glb` ; tenu par l'os
    `handslot.r` du barbare, manche le long de +Y). Le Roi lui-même est le barbare repeint
    (`kaykit/barbare_cendres_texture.png`, par `repeindre_textures.py`).

- `tenues/` (étape 235) : les ornements des tenues du héros, faits en code par
  `outils/modeles/construire_tenues.py` (aucun téléchargement) et posés sur la tête du chevalier par la
  fiche (`objet_tete`, os `head`) : `aureole.glb`, `cornes.glb`, `plumet.glb`, `crete.glb`, `couronne.glb`.
  Sans image (couleurs dans les matériaux) : `.import` avec `meshes/ensure_tangents=false`. Les couleurs
  des tenues sont des textures repeintes du chevalier (`kaykit/chevalier_<tenue>_texture.png`,
  `outils/modeles/repeindre_textures.py`).

- Faits dans l'**atelier 3D** (dépôt ndnkpro-star/hyper-atelier-3d, Blender, étapes 296 à 298) : chaque
  modèle y a son script `modeles/<nom>/construire.py`, qui le refait à l'identique. Copiés ici tels quels
  (`.glb` + `<nom>_texture.png` à part ; `.import` comme `loup.glb`) :
  - `loup_garou.glb` (étape 296, livré et validé) : le Loup-garou du Glacier, noir à rayures bleu clair,
    sur le squelette du chevalier allongé (mêmes animations). Ses yeux brillent (« émission » du
    matériau) : `ModeleAnime.faire_briller()` les laisse tels quels. Remplace le barbare + `oreilles_loup.glb`.
  - `porte_dalle.glb` + `porte_dalle_dalle.glb` (étape 297) : le Porte-dalle des Ruines (boule de poils
    aux yeux jaunes) et sa dalle, posée par la fiche sur l'os `dalle` (`objet_main_gauche`).
  - `phoque_belier.glb` (étape 298) : le Phoque-bélier de la Crypte.
  - `animations/` (étapes 422 et 423) : des fichiers qui ne servent que pour leurs **animations**, faites sur le
    squelette du chevalier (armature « Rig », mêmes 41 os que `chevalier.glb` et `voleur_capuche.glb`). Le jeu les
    ajoute à celles du modèle grâce à `animations_en_plus` dans la fiche (`donnees/modeles/*.tres`). Chacun garde
    sa petite texture à côté (`<nom>_texture.png`, le fichier y renvoie) et ses `.import` (comme `loup_garou.glb`) :
    - `taijutsu.glb` : les coups du Taijutsu (`Taijutsu_Uppercut`, `Taijutsu_Rafale`... et `Taijutsu_Foo_Fighter`, étape 546), fiches du héros ;
    - `bras_leves.glb` : `Bras_leves` (bras levés au-dessus de la tête, en boucle), fiches du héros et du Marché noir.
  - `allies/` (étapes 424 et 425) : les compagnons de l'Ébullition, à leur taille du jeu (échelle 1), fiches
    `donnees/modeles/the_lover.tres` et `the_loved.tres` (posées dans la carte : `AmeliorationCompagnon.modele`) :
    - `the_lover.glb` : petit ange blanc qui vole, SON squelette (15 os) et 7 animations (`Vol`, `Deplacement`,
      `Tir` = flèche lâchée à 3,0 s, `Lien` = main tendue à 2,0 s, `Lien_tenu` en boucle, `Touche`, `Mort`) ;
    - `the_loved.glb` : gros ours rose (2,5 m) sur le squelette du chevalier agrandi (les 20 animations du chevalier).
  - `effets/souffle_glace.glb` (étape 426) : le souffle du Loup-garou (83 petites formes, sans squelette, sans texture),
    animations `Preparation` et `Souffle` ; hors animation tout est minuscule (0,001). Joué par `SouffleGivreLoup`.
  - `animations/taijutsu.glb` relivré (étape 431 : + `Taijutsu_Ippon`, la Prise de lutte) et `animations/epee.glb`
    (étapes 431-432 : `Epee_Tourbillon_Charge`, `Epee_Tourbillon_Charge_Tenue` en boucle, `Epee_Tourbillon`,
    `Epee_Saut_Vrille`), fiches du héros.
  - `heros/heros_taijutsu.glb` (étape 433) : le héros Boxeur thaï (squelette du chevalier, échelle 1,0), fiche
    `donnees/modeles/heros_taijutsu.tres`, tenue `donnees/tenues/boxeur.tres`. Il n'a pas d'épée : `armes/epee_chevalier.obj`
    (l'épée sortie de `chevalier.glb`) est posée dans sa main par `armes/epee_en_main.tscn`.
  - `effets/sorts/` (étapes 434 à 438) : les 17 effets de sorts commandés (`docs/EFFETS_SORTS.md`), sans squelette, une
    animation chacun ; joués par `EffetAtelier` (scènes `acteurs/effets/sorts/*.tscn`) ou par `ModeleEffet` (tige du
    Paratonnerre, couronne de la Rouquine). Ils regardent vers +Z (le héros vers -Z : tourner d'un demi-tour).
  - `decors/` (étape 453) : les **décors des 4 mondes**, un kit par monde (`decor_ruines.glb` 16 pièces, `decor_crypte.glb` 9,
    `decor_glacier.glb` 7, `decor_volcan.glb` 2), sa palette à côté (`decor_<monde>_texture.png`), et les images des vitraux
    dans `decors/images/`. Commande et liste des pièces : `docs/MODELES_DECORS.md`. Un objet à la racine = une pièce (le jeu la
    demande par son nom) ; ses enfants `Glace`, `Lave`, `Verre`, `Grille`, `Feuillage`, `Lueur` ont une matière ou un rôle à part.
    Étape 472 : `decor_horlogerie.glb` et `decor_cirque.glb` (la porte et 3 murs chacun), complétés à l'étape 496 : 21 et
    24 pièces (murs, piliers, objets, 4 grands repères chacun). Étape 499 : les grands repères de l'arrière-plan ajoutés aux
    Ruines (21 pièces), à la Crypte (15) et au Volcan (6). Étape 505 : ceux du Glacier (11 pièces).
    Étape 515 : `decor_echiquier.glb` (39 pièces : tout le décor de l'Échiquier, sauf le sol et l'horizon, faits en code).
  - `effets/projectiles_mondes.glb` (étape 497) : 4 projectiles, un objet à la racine chacun (`rouage`, `carte`, `couteau`,
    `balle_jongle`), sans animation, origine au milieu, devant vers +Z. Le jeu en prend un par son nom avec `FormeAtelier`.
  - `effets/sorts/` (étapes 468 à 470) : `tempete_fuego.glb` (`Naissance`, `Tourne` en boucle, `Fin`) et `sol_fuego.glb`
    (tornade), `rayon_blaster.glb` (`Tir`, 28 m de long), `pilier_kirin.glb` (`Foudre`) et `impact_kirin.glb` (`Impact`).

  - `heros/` (étape 479) : 5 héros jouables, tenues de Zango : `zango.glb`, `heros_illusionniste.glb`, `voyageur.glb`, `maitre_armes.glb`,
    `maitre_armes_ronin.glb` (squelette du chevalier, échelle 1,0). Les 4 premiers sont aussi les personnages du hub (`ModelePnj`).
  - `creatures/` (étapes 480 à 483) : les ennemis de l'Horlogerie (`soldat_cle`, `garde_cuivre`, `planetaire`, `remonteur`, `coucou`) et du
    Cirque (`illusionniste`, `echassier`, `imitateur`, `lanceur_couteaux`, `acrobate` avec deux textures, `diable_en_boite`), échelle 1,
    chacun avec son squelette et ses animations. Objets à part que le jeu fait bouger ou colore : `cle` (automates), `aiguille`
    (Coucou), `verre` (miroir de l'Imitateur). Plus `bouclier_magique.glb` et `etoile_filante.glb` (Planétaire).
  - `creatures/veuve_minuit.glb` (étape 516) : le boss de l'Horlogerie. Ni squelette ni animation : 10 morceaux à la racine du fichier
    (`corps`, `mecanisme`, `sablier`, `couvercle`, `aiguille`, `tete`, `yeux`, `cuisse`, `patte`, `grande_aiguille`), que le jeu bouge.

Les modèles KayKit sont provisoires : ils seront remplacés par ceux faits dans Blender.

### Les pièces du décor (étape 185)
- `kaykit/donjon/pieces_donjon.glb` : un **kit** de pièces du pack « KayKit Dungeon Remastered 1.0 »
  (dalles, murs, muret, pilier, tonneaux, caisses, torche murale, bannières...) et des cristaux de glace
  faits pour le jeu. Chaque pièce porte un nom en français (`dalle`, `mur_abime`, `tonneau`...).
  Ses couleurs viennent d'une **palette** : `palette_donjon.png` (d'origine, Ruines), `palette_glacier.png`,
  `palette_crypte.png` (les mêmes cases, repeintes).
- `kaykit/cimetiere/pieces_cimetiere.glb` : un kit du pack « KayKit Halloween Bits 1.0 » (tombes,
  cercueil, os, crânes, bougies, lanterne, autel), avec sa texture `texture_cimetiere.png`.
- Chaque monde choisit ses pièces dans sa fiche de décor `donnees/decors/*.tres` (`DecorMonde`).
  Pour ajouter une pièce faite dans Blender : l'ajouter dans un kit (un objet = une pièce, avec son nom),
  puis écrire son nom dans une fiche de décor.
- **Les flammes** (étape 186) : une pièce qui porte une flamme (torche, bougies, lanterne) a un ou
  plusieurs objets vides nommés `lumiere_1`, `lumiere_2`... à l'endroit de la flamme (leur taille = la
  taille de la flamme). Le jeu y pose un halo qui vacille et, pour quelques-unes, une vraie lumière.
  Dans Blender : ajouter un « Empty » à cet endroit, enfant de la pièce, avec ce nom.
- **Ce qui brille** : `lueurs_donjon.png`, `lueurs_glacier.png`, `lueurs_cimetiere.png` ont la même
  disposition que les palettes : une case noire ne brille pas, une case en couleur brille de cette couleur.

### Les coffres (étape 194)
- `kaykit/donjon/coffres.glb` : le coffre du pack « KayKit Dungeon Remastered 1.0 » (`coffre` +
  `couvercle`, et `coffre_or` + `couvercle_or` rempli de pièces), un `socle` de pierre à deux marches et
  des tas de pièces (`pieces_petit`, `pieces_moyen`, `pieces_grand`). Le couvercle est rangé dans le
  repère de sa charnière (le jeu le fait basculer autour). Posé par `ModeleCoffre`
  (`systemes/visuel/modele_coffre.gd`).
- Palettes : `palette_donjon.png` (trésor : bois et fer), `palette_midas.png` (or, pourpre et marbre),
  `palette_statistique.png` (argent et bleu nuit).

## Comment ils ont été préparés
Les fichiers d'origine (.gltf) ont été allégés avant d'être ajoutés ici :
- seules les animations utilisées par le jeu sont gardées (repos, marche, course, roulade, coup reçu,
  mort, attaques, lancer, sort...) ;
- la texture est séparée du modèle (`*_texture.png`, réduite à 256 × 256 pixels).

## Ajouter un modèle (par exemple depuis Blender)
1. Exporter le modèle en **glTF binaire (.glb)** depuis Blender, avec ses animations.
2. Le mettre dans ce dossier `modeles/` (un sous-dossier par source). Godot crée alors un fichier
   `.import` à côté : **il faut le committer** avec le modèle.
3. Créer sa **fiche** dans `donnees/modeles/` (clic droit > Nouvelle ressource > `DescriptionModele`) :
   le fichier, la taille (`echelle`), les objets à cacher, et le **nom de chaque animation**.
4. Donner cette fiche au personnage (propriété `modele` du Joueur ou d'un ennemi, dans l'Inspecteur).

Si le fichier du modèle manque ou ne se charge pas, le personnage garde sa forme simple (sa capsule) :
le jeu marche quand même.

## `effets/` (étape 327)
Formes faites pour le jeu dans **Blender** par `outils/modeles/construire_effets.py` (sur le PC de Nicolas, où
Blender est installé : `blender -b --factory-startup --python outils/modeles/construire_effets.py -- <projet>`).
Des `.obj` SANS matériau (le jeu met les siens) : boule de feu, explosion de feu (shader `systemes/visuel/feu.gdshader`),
goutte d'eau (Torrent), tourbillon de l'orbe d'eau, élémentaire (corps, poing, queue, chevelures de flammes et
d'éclairs), spectre (corps à capuche, chaîne) et arbre de compétence (tronc, feuillage, pierres).
Leurs `.obj.import` ont `generate_tangents=false` (pas de coordonnées de texture).
`effets/typhon_eau.glb` (étape 535) : le ruban et le dragon d'eau du Typhon mystique, écrits par
`outils/modeles/construire_typhon.py` (Python + numpy, sans Blender) ; tout droits, ce sont les shaders du jeu qui les
enroulent autour du héros. Son `.import` est sans LOD ni compression : les shaders lisent des nombres dans ses UV.

## Livraison de l'atelier 3D du 24/12/2026 (étapes 537 à 541)
- `creatures/loup_garou.glb` relivré : + `Loup_Course_Gauche`, `Loup_Course_Droite`, `Loup_Saut_Griffe`.
- `decors/decor_crypte.glb` relivré : + 12 dalles `sol_*` (« les eaux mortes »), liste `dalles` de `donnees/decors/crypte.tres`.
- `effets/onde_tranchante/` : la bourrasque (`onde*.glb`) et ses petits effets (`petits_*.glb`), un fichier par élément, jouées par `BourrasqueOnde`.
- `animations/epee.glb` relivré : + `Epee_Onde_Tranchante` et les 7 coups commandés dans `docs/ANIMATIONS_EPEE.md`.
- `animations/combinaisons.glb` : les 6 gestes `Combo_*` de la scène des combinaisons, cités par les fiches du héros (`animations_en_plus`).

## Livraison de l'atelier 3D du 25/12/2026 (étape 574)
- `animations/taijutsu.glb` relivré (28 animations) : + `Taijutsu_Charge_Tigre` (0,667 s, les deux poings touchent à 45 %).
- `effets/sorts/tigre_rugit.glb` : la tête du tigre bleu qui rugit (`Rugit`, 0,70 s, 54 petites formes, sans texture), jouée par
  `acteurs/effets/sorts/tigre_rugit.tscn`. Ne pas toucher au `cull_mode` de ses matériaux `halo_*` (un liseré dont on ne voit que l'arrière).

## Les huit livraisons de l'atelier 3D du 28/12/2026 (étapes 595 à 599)
Tout est fait dans l'atelier, sauf le squelette et les animations des loups (CC BY 4.0, voir `creatures/LICENCE_loup.txt`).
- `decors/portes_boss.glb` : une pièce par boss, `porte_` + le nom du fichier de sa scène (`PorteMonde.du_boss`). Parties `Grille` (se lève), `Lueur`, `Lave`.
- `effets/sorts/` : `aspiration`, `feu_petit` / `feu_moyen` / `feu_grand` (Naissance, Brule, Fin), `bracelets` (Surcharge), `balayage`, `etoiles_depart` /
  `_trajet` / `_arrivee` (Poursuite lunaire), `grand_coeur` (The Loved), `corbeau_tranchant`, `shuriken_roue`.
- `animations/jet.glb` : + `Jet_Corbeaux`, `Jet_Ciel`, `Jet_Roue`, `Jet_Sabre`, `Envol_Tourbillon`.
- `creatures/` : `loup_rayures.glb` et `loup_alpha_rayures.glb` (Glacier ; `loup.glb` reste pour le Molosse de lave), `faux_maudite.glb` (M le Maudit et ses
  fantômes ; dans sa main : `faux_en_main.tscn`).
- À côté de leur script, et non ici : `acteurs/effets/coups_elementaires/elements_coups.glb` et `acteurs/effets/malus/malus.glb`.

## Livraison de l'atelier 3D du 28/12/2026 (étape 590)
- 21 effets relivrés RÉPARÉS (mêmes formes, mêmes animations, mêmes durées) dans `effets/sorts/` et `effets/onde_tranchante/` : chaque forme `<nom>` est
  maintenant rangée dans un nœud vide `<nom>_pose` (sa place et son orientation), ce qui évite des formes déformées. Rien à changer dans le jeu.

## Les livraisons de l'atelier 3D du 28/12/2026 au soir (étapes 601 et 602)
Tout est fait dans l'atelier.
- `creatures/pylone_echo.glb` : le pylône de l'Écho des Ruines (845 triangles, sans squelette : des pierres séparées et animées). Animations `Apparition`,
  `Repos`, `Fissure_1` / `Repos_fissure_1`, `Fissure_2` / `Repos_fissure_2`, `Detruit` ; fiche `donnees/modeles/pylone_echo.tres`.
- `creatures/miroir_givre.glb` : le miroir de la Valseuse de givre (844 triangles, 31 os). Animations `Apparition`, `Repos`, `Renvoi`, `Fissure_1` / `Repos_fissure_1`,
  `Fissure_2` / `Repos_fissure_2`, `Renvoi_fissure_1`, `Renvoi_fissure_2`, `Mort` ; fiche `donnees/modeles/miroir_givre.tres`.
- `effets/runes_echo.png` : 8 runes blanc sur noir (cases de 128 px), lues par `trait_de_rune.gdshader`. Ses **mipmaps** sont activés exprès : sans eux,
  les runes scintillent.
- `effets/sorts/court_circuit.glb` : les anneaux de runes (`Court_circuit`, 0,80 s), joués par `acteurs/effets/sorts/court_circuit.tscn`.
- `animations/echo_ruines.glb` : le geste `Echo_Court_circuit` du boss (squelette « Rig » de KayKit).
- `decors/decor_glacier.glb` relivré (34 pièces) : + 10 plaques de sol `sol_taniere_*` (4 × 4 m, dessus à 1,5 cm au plus) et 13 restes `reste_*`.

## Livraisons de l'atelier du 30/12/2026 (étapes 632 et 633)
Tout est fait dans l'atelier.
- `effets/sorts/flaque_mord.glb` : la flaque de Résurgence qui mord. Sept formes sans animation : c'est `acteurs/sorts/gueule_flaque.gd` qui les bouge
  (goutte, mâchoire ouverte, claquement, retour en flaque).
- `animations/projections.glb` : `Projete_Debout` (0,7 s), `Projete_Roule` et `Projete_Roule_Loin` (le héros roule, puis se relève), cités par les fiches du héros.
- `effets/sorts/poussiere_projection.glb` : la poussière d'une projection (`acteurs/effets/poussiere_projection.gd`).
- **Fichiers d'animations seules** (`animations/*.glb`) : importés en « bibliothèque d'animations » (`importer="animation_library"` dans leur `.import`) depuis
  l'étape 634 : le jeu ne garde plus leur modèle. À faire aussi pour tout nouveau fichier d'animations.
