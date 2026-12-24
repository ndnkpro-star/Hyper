# Commande de modèles pour l'atelier 3D : les décors des 4 mondes (22/12/2026)

> ♟ **À FAIRE : la 4e commande, l'Échiquier** (tout en bas de cette page, 24/12/2026). Les trois premières sont livrées.

> ✅ **Tout est livré et dans le jeu** (étape 453, 22/12/2026) : les 4 kits, 34 pièces et 3 images de vitraux, rangés dans
> `modeles/decors/`. Pour changer une pièce : relivrer le même fichier `decor_<monde>.glb` (mêmes noms de pièces).

> **Retenues par la personne le 22/12/2026** : les idées **9, 14, 15, 17, 19, 25** (et les plantes d'eau de la 13,
> le volcan de la 28) de `docs/IDEES_GRAPHIQUES.md`. La personne transmet cette commande au projet de l'atelier 3D
> (dépôt `hyper-atelier-3d`). Le jeu est **déjà prêt à les recevoir** (étapes 445 à 452) : tant qu'un modèle manque,
> il montre une version simple faite avec les pièces qu'il a déjà. On peut donc livrer dans l'ordre qu'on veut, un
> monde à la fois.

But : rendre chaque monde **reconnaissable d'un coup d'œil**, sans faire ramer un téléphone.

## Règles communes
- **Un fichier `.glb` par monde**, un « kit » : `decor_ruines.glb`, `decor_crypte.glb`, `decor_glacier.glb`,
  `decor_volcan.glb`. Dans chaque fichier, **chaque pièce est un objet à la racine**, avec **le nom exact** écrit
  ci-dessous (sans accent). Le jeu les retrouve par ce nom. On peut relivrer le même fichier avec plus de pièces.
- En **mètres du jeu, échelle 1**. **Origine au sol, au milieu** de la pièce ; le devant regarde vers **+Z**
  (vers la caméra). Pour une pièce **accrochée à un mur** : le dos est à z = 0, et y = 0 est le sol.
- **Une palette par kit** (256 × 256, cases de couleur, à côté du `.glb`), **un seul matériau** par objet.
- **Pas de transparence dans le fichier.** Ce qui doit être transparent ou lumineux est un **objet enfant à part**,
  avec le nom demandé (`Glace`, `Verre`, `Lave`...) : c'est le jeu qui le rend transparent ou brillant.
- Style de la bible (`STYLE.md`) : low-poly arrondi, grosses formes, pas d'ombre peinte. Le jeu ajoute l'éclairage
  toon, le contour et l'ombre au sol.
- La caméra regarde **d'en haut** et vient du **sud** : on voit surtout le **dessus** et la **face +Z**. Inutile de
  modeler le dos des pièces posées contre un mur.
- Ces décors **ne bloquent pas** : le héros peut traverser ce qui est au sol. Dans la salle, tout ce qui est sur le
  chemin doit donc rester **bas (30 cm au plus)** ; ce qui est haut est posé contre les murs ou derrière.
- Pour situer : le héros fait 2 m, les murs 3 m, les piliers
  1,2 à 2 m de côté.

## 1. Les portes (idée 9) — à faire en premier, on les voit à chaque salle
Une porte par monde, même gabarit : **3,0 m de large, 3,4 m de haut, 0,9 m de profondeur**, avec une ouverture
libre de **1,8 m × 2,6 m** au milieu (≤ 1 200 triangles). Le jeu remplit l'ouverture d'un voile de lumière de la
couleur de la salle suivante : ne pas en mettre dans le modèle.

| Pièce | Kit | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `porte_ruines` | Ruines | Une **arche de pierre moussue**, un peu de travers, du lierre qui pend d'un côté, deux pierres tombées au pied. | — |
| `porte_crypte` | Crypte | Un **portail en ogive** de pierre violacée, deux crânes ou petits cierges éteints sur les côtés. | `Grille` : la herse en fer forgé, baissée (le jeu la fait monter de 2,3 m, dans la pierre, quand la porte s'ouvre). |
| `porte_glacier` | Glacier | Un encadrement de **blocs de glace** taillés, des stalactites au linteau, de la neige sur le dessus. | `Glace` : les blocs de glace (le jeu les rend un peu transparents). |
| `porte_volcan` | Volcan | Une **bouche de lave** : gueule de roche noire avec des crocs en haut et en bas. | `Lave` : les coulées et le bord de la gueule (le jeu les fait briller et palpiter). |

## 2. Ruines (idées 13, 14, 15)
| Pièce | Taille (L × H × P) | Triangles | Ce qu'on voit | Où le jeu la pose |
|---|---|---|---|---|
| `fronton_temple` | 10 × 6,5 × 3 m | ≤ 3 000 | La façade d'un **temple effondré** : 5 colonnes (2 cassées), un fronton triangulaire fendu, des marches. | **Derrière** le mur du fond : on ne voit que les deux tiers du haut. |
| `colonne_couchee` | 4,5 × 0,9 × 0,9 m | ≤ 500 | Une colonne tombée, en 3 tronçons un peu décalés. | Le long des murs et dehors. |
| `statue_gardien_a` | 1,4 × 3,2 × 1,2 m | ≤ 1 500 | Un **gardien de pierre** debout sur son socle, un bras cassé, de la mousse sur les épaules. | Contre les murs. |
| `statue_gardien_b` | 2 × 1,6 × 1,6 m | ≤ 1 200 | Le même, brisé : les jambes sur le socle, la grosse tête par terre à côté. | Contre les murs. |
| `fresque_a`, `fresque_b` | 2,4 × 1,8 × 0,15 m | ≤ 300 | Un panneau sculpté aux couleurs passées (un héros face à un monstre ; un soleil et des vagues). Bas du panneau à y = 0,7. | Accrochées aux murs du fond. |
| `arbre_geant` | 9 × 10 × 9 m, tronc de 3 m | ≤ 2 500 | Un **arbre immense** au tronc noueux. | Derrière un coin de la salle. Objet à part : `Feuillage`. |
| `racine_mur` | 3,5 × 3 × 1,8 m | ≤ 800 | Une grosse racine qui **passe par-dessus le mur** (haut de 3 m, à z = 0) et descend jusqu'au sol de la salle, vers +Z. | Sur le mur, devant l'arbre. |
| `racine_sol_a`, `racine_sol_b` | 4 × 0,3 × 1 m | ≤ 300 | Une racine qui court au sol en ondulant, à demi enterrée. | Du mur vers la salle. |
| `margelle_droite`, `margelle_angle` | 2 × 0,15 × 0,5 m ; 0,5 × 0,15 × 0,5 m | ≤ 120 | Le bord de pierre usé d'un **vieux bassin** (la droite va de x = −1 à 1 ; l'angle ferme un coin). | Autour de l'eau (l'eau est faite par le jeu). |
| `nenuphar_a`, `nenuphar_b` | ⌀ 0,7 m | ≤ 100 | Une feuille de nénuphar ; la même avec une fleur rose. | Sur l'eau. |
| `roseaux` | 0,8 × 1,3 × 0,8 m | ≤ 150 | Une touffe de roseaux. | Au bord de l'eau. |

## 3. Crypte (idées 17, 19)
| Pièce | Taille (L × H × P) | Triangles | Ce qu'on voit | Où le jeu la pose |
|---|---|---|---|---|
| `vitrail_a`, `vitrail_b`, `vitrail_c` | 1,6 × 2,6 × 0,3 m | ≤ 400 | Une fenêtre en ogive : un cadre de pierre et un **vitrail coloré** (un calice, une lune, une rose). Bas à y = 0,3. Objet à part : `Verre` (une plaque à plat, UV de 0 à 1 sur toute la plaque). | Dans les murs du fond et des côtés. |
| images `vitrail_a.png`, `_b`, `_c` | 128 × 256 points | — | Le dessin du verre vu de face, **grosses taches de couleur vive**, plombs presque noirs, noir autour. | Sur le `Verre`, **et** projetées au sol par le jeu. |
| `arc_ogive` | 5 × 5 × 0,8 m | ≤ 900 | Un grand **arc brisé** à cheval sur le mur : deux piles et l'ogive, cassée d'un côté. | Sur le mur du fond, au-dessus de lui. |
| `depart_voute` | 1 × 4,5 × 1,6 m | ≤ 500 | Une demi-colonne contre le mur, d'où part une **nervure de voûte** cassée net. | Contre les murs. |
| `colonne_torsadee` | 1,5 × 3 × 1,5 m | ≤ 800 | Une colonne en torsade, base et chapiteau carrés. | À la place des piliers (le jeu l'étire à leur taille). |
| `gargouille_a`, `gargouille_b` | 1 × 1 × 1,2 m | ≤ 900 | Une gargouille accroupie qui se penche vers la salle ; la seconde a les ailes ouvertes. Origine sous ses pattes. | Sur le haut des murs. |

## 4. Glacier (idée 25)
Chaque bloc = la créature (l'objet principal) + un objet à part `Glace` (le bloc autour d'elle, faces taillées à
grands coups ; le jeu le rend transparent, bleuté).

| Pièce | Taille (L × H × P) | Triangles | Ce qu'on voit | Où le jeu la pose |
|---|---|---|---|---|
| `bloc_mammouth` | 5 × 3,6 × 3,2 m | ≤ 2 800 | Un **mammouth** pris dans la glace, défenses en avant, l'une d'elles dépasse. | Derrière le mur du fond, à demi dans le mur. |
| `bloc_navire` | 7 × 4,5 × 3,5 m | ≤ 2 500 | La **proue d'un drakkar** (tête de dragon, boucliers ronds) qui sort d'un mur de glace. | Derrière le mur du fond. |
| `bloc_guerrier_a`, `bloc_guerrier_b` | 1,5 × 2,5 × 1,2 m | ≤ 1 200 | Un guerrier figé en plein geste (hache levée ; bouclier devant lui). | Contre les murs. |
| `congere_a`, `congere_b` | 2,5 × 0,6 × 1 m ; 1,5 × 0,4 × 0,8 m | ≤ 120 | Un tas de neige poussé par le vent, dos plat contre un mur (z = 0). | Au pied des murs. |

## 5. Volcan (idée 28)
| Pièce | Taille (L × H × P) | Triangles | Ce qu'on voit | Où le jeu la pose |
|---|---|---|---|---|
| `volcan_lointain` | 30 × 14 × 20 m | ≤ 900 | Le **grand volcan** à l'horizon, cratère ouvert. Objet à part : `Lave` (les rivières et le cratère). Écrire dans la fiche la hauteur du bord du cratère. | Très loin derrière la salle. L'éruption est faite par le jeu. |

## Ce que le jeu fait en code (rien à livrer)
Les ombres au pied des murs, les silhouettes de l'horizon, l'eau et ses reflets, l'aurore boréale, l'éruption, la
neige posée sur les murs et les objets, les traces de pas, la lumière des vitraux au sol, le voile des portes.

## Ordre conseillé
1. Les 4 **portes** (on les voit à chaque salle). 2. Le **Glacier** (4 blocs, 2 congères). 3. Les **Ruines** (arbre
géant et temple d'abord). 4. La **Crypte** (vitraux d'abord). 5. Le **volcan lointain**.

---

# 2e commande : les grands repères de l'arrière-plan (22/12/2026, étape 458)

> 🔨 **À transmettre à l'atelier 3D.** Demande de la personne : « Ajoute d'autres éléments à l'arrière-plan des mondes afin
> qu'ils soient plus différents (ex. dans les ruines ajoute un autre bâtiment à la place des ruines avec les colonnes). »
> Le jeu montre **déjà** une version simple de chacun, faite en code. Dès qu'une pièce du même nom existe dans
> `decor_<monde>.glb`, elle la remplace toute seule. On peut livrer dans l'ordre qu'on veut.
>
> ✅ **Ruines, Crypte et Volcan : dans le jeu depuis l'étape 499 (23/12/2026)**, avec deux pièces en plus choisies par la personne
> à la Crypte : `clocher_ensorcele` et `arbre_lanternes`.
> ✅ **Glacier : dans le jeu depuis l'étape 505 (23/12/2026)** : `phare_gele`, `village_igloos`, `palais_glace`, `dragon_gele`.
> **Commande terminée.**

Chaque salle tire un grand repère au hasard (le Glacier : deux), posé **derrière le mur du fond**. On n'y va jamais : c'est
un tableau vu de la salle, **d'en haut et du sud**. Donc :
- **mêmes règles que la 1re commande** (repère au sol et au milieu, devant vers +Z, mètres, une palette par kit) ;
- soigner la **face +Z et le dessus** ; le dos ne se voit jamais ;
- une **silhouette reconnaissable** en une seconde, de loin : c'est elle qui rend deux salles différentes ;
- **≤ 3 000 triangles** par pièce ;
- ajouter ces pièces au kit **déjà livré** du monde (ne pas renommer ni enlever les anciennes).

Parties à part (objets enfants), en plus de `Glace` et `Lave` : **`Lueur`** = tout ce qui brille dans le noir (fenêtres
éclairées, lanternes, flammes, yeux). Le jeu lui donne une couleur vive sans ombre : une forme simple suffit.

### Ruines (dans `decor_ruines.glb`)
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `tour_guet` | 10 × 10,5 × 7 m | Une **tour de guet ronde éventrée** : le devant est tombé, on voit dedans (plancher de bois, escalier en colimaçon), les créneaux debout derrière, un drapeau rouge déchiré, un reste de rempart de chaque côté. | — |
| `moulin_ruine` | 10 × 8 × 4 m | Un **moulin à eau** : bas en pierre, haut à colombages, toit de tuiles troué, cheminée, une charrette abandonnée. Laisser un axe à x = 1,4, y = 1,75 devant la façade (z de 1,7 à 3,3) : la roue s'y pose. | — |
| `roue_moulin` | ⌀ 4 × 1,2 m | La **roue à aubes** du moulin, debout, face à +Z. **Origine en son centre** : le jeu la fait tourner. | — |
| `amphitheatre` | 14 × 3,5 × 9 m | Un **amphithéâtre** : quatre rangs de gradins en demi-cercle, une scène ronde devant, des arcades derrière (deux sont tombées), un masque de théâtre en pierre par terre. | — |
| `colosse_tombe` | 11 × 7,5 × 5 m | Un **géant de pierre englouti** par la prairie : sa tête casquée penchée, une main qui sort de terre, son épée plantée. | — |

### Glacier (dans `decor_glacier.glb`)
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `phare_gele` | 6 × 8,2 × 5 m | Un **phare rayé** rouge et blanc sur son rocher, un côté pris dans la glace, une barque renversée. Lanterne centrée à x = 0, z = 0, y = 6,8 : le jeu y pose un rayon qui tourne. | `Glace`, `Lueur` (lanterne, fenêtres) |
| `village_igloos` | 9 × 4 × 7 m | **Trois igloos** autour d'un feu, un totem peint, un traîneau, du poisson qui sèche. | `Lueur` (feu, entrées) |
| `palais_glace` | 9 × 9,5 × 6 m | Un **palais de glace** : six flèches serrées, un rempart, une porte en ogive, des marches. | `Glace` (cristaux au pied), `Lueur` (fenêtres bleues) |
| `dragon_gele` | 10 × 5,5 × 6 m | Le **squelette d'un dragon** qui sort de la glace : colonne, côtes, crâne cornu, une aile dressée en lambeaux. | `Glace` |

### Crypte (dans `decor_crypte.glb`)
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `cathedrale` | 9 × 9,5 × 6,5 m | Une **cathédrale gothique** : deux tours (une a perdu sa flèche), une grande rosace, des arcs-boutants. | `Lueur` (rosace, vitraux, portail) |
| `colline_tombes` | 10 × 7,5 × 7 m | Une **butte couverte de tombes** de travers, un arbre mort tordu, un petit mausolée entrouvert, une grille tordue. | `Lueur` (lanternes, porte du mausolée) |
| `clocher_brise` | 7 × 10 × 6 m | Un **clocher penché** dont la chambre est ouverte : on voit la grosse cloche de bronze. Horloge arrêtée, corbeaux. | `Lueur` (fenêtre) |
| `faucheuse` | 6 × 8 × 5 m | Une **statue géante de la Mort** : robe à capuche, faux, lanterne tendue, crânes à ses pieds. | `Lueur` (yeux, lanterne) |

### Volcan (dans `decor_volcan.glb`)
Ces pièces sont posées sur un piton de roche au-dessus de la mer de lave ; la lave peut tomber dans le vide devant (+Z).

| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `forge_titan` | 10 × 6 × 6 m | La **forge d'un titan** : une enclume grande comme une maison, un marteau posé, un four et deux cheminées. | `Lave` (four, rigole, chute), `Lueur` (lame rougie) |
| `crane_dragon` | 9 × 5,5 × 7 m | Le **crâne d'un dragon** aux grandes cornes ; la lave coule de sa gueule. | `Lave`, `Lueur` (yeux) |
| `citadelle_noire` | 9 × 8 × 7 m | Une **citadelle d'obsidienne** : cinq tours hérissées de lames, un pont, des douves de lave. | `Lave`, `Lueur` (meurtrières) |
| `orgues_basalte` | 10 × 7,5 × 6 m | De **grandes colonnes à six pans**, serrées comme des tuyaux d'orgue, une cascade de lave au milieu, une pierre gravée de runes. | `Lave` |

**Ordre conseillé** : les Ruines d'abord (tout le monde les voit), puis Crypte, Volcan, Glacier.

---

# 3e commande : l'Horlogerie et le Cirque des cauchemars (22/12/2026, étapes 460 à 465)

> 🔨 **À transmettre à l'atelier 3D.** Deux mondes tout neufs. Le jeu montre **déjà** une version simple de chaque pièce,
> faite en code. Dès qu'un kit existe, ses pièces remplacent les simples toutes seules, **une par une** : on peut livrer
> dans l'ordre qu'on veut, et relivrer le même fichier avec plus de pièces.
>
> ✅ **1re livraison, dans le jeu depuis l'étape 472 (22/12/2026)** : `porte_horlogerie`, `mur_cuivre`, `mur_tuyaux`,
> `mur_rouages`, `porte_cirque`, `mur_toile`, `mur_rideau`, `mur_miroirs`.
> ✅ **2e livraison, dans le jeu depuis l'étape 496 (23/12/2026)** : toutes les autres pièces. **Commande terminée** : 21 pièces
> pour l'Horlogerie, 24 pour le Cirque.

**Deux nouveaux kits** : `decor_horlogerie.glb` et `decor_cirque.glb` (rangés dans `modeles/decors/`). Mêmes règles que
les deux premières commandes : une pièce = un objet à la racine avec son **nom exact**, mètres du jeu, **origine au sol et
au milieu**, devant vers **+Z**, une palette par kit, un seul matériau.

Objets enfants à part : **`Lueur`** (tout ce qui brille : ampoules, fenêtres, feux, yeux ; le jeu lui donne sa couleur) et
**`Grille`** (dans les portes : ce qui se lève quand la porte s'ouvre).

Les murs vont par **pans de 4 m** posés bout à bout : leurs bords gauche et droit doivent se raccorder avec n'importe quel
autre pan. Leur face visible regarde +Z ; le mur est épais de 1 m, centré sur l'origine.

Triangles : murs ≤ 900 (il y en a beaucoup à l'écran), obstacles et portes ≤ 1 200, petits objets ≤ 500, grands repères
≤ 3 000.

## L'Horlogerie (`decor_horlogerie.glb`)
Une usine de cuivre, de laiton et d'acier bleuté : engrenages, tuyaux, vapeur, cadrans. **Couleurs** : cuivre orangé, laiton
doré, acier gris-bleu, émail crème pour les cadrans, un peu de rouge.

### Murs, piliers, porte
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `mur_cuivre` | 4 × 4 × 1 m | Le pan de mur courant : plaques de cuivre rivetées, une poutre d'acier en haut et en bas. | — |
| `mur_tuyaux` | 4 × 4 × 1 m | Le même, parcouru de gros tuyaux avec un manomètre et une vanne rouge. | — |
| `mur_rouages` | 4 × 4 × 1 m | Le même, avec un renfoncement où l'on voit trois roues dentées. | — |
| `pilier_pendule` | 1,5 × 3 × 1,6 m | Un pilier de la salle : une grande horloge de parquet en bois, cadran, balancier. | — |
| `pilier_chaudiere` | 1,5 × 3 × 1,6 m | Un pilier de la salle : une chaudière ronde rivetée, hublot de feu, tuyau. | `Lueur` (hublot) |
| `porte_horlogerie` | 3,7 × 3,6 × 1 m | Une porte prise dans un **grand engrenage**, cadran au-dessus. Ouverture libre : 1,8 × 2,6 m. | `Grille` (deux roues dentées qui ferment le passage) |

### Objets
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `cadran_mural` | 2,2 × 3,3 × 0,3 m | Une horloge accrochée au mur, poids et chaînes. **Dos à z = 0**, y = 0 = le sol. | — |
| `reverbere_horlogerie` | 0,6 × 2,7 × 0,6 m | Un réverbère de laiton à ampoule. | `Lueur` (ampoule) |
| `rouages_poses` | 2 × 1,5 × 0,8 m | Trois roues dentées appuyées contre le mur. | — |
| `tas_rouages` | 1,2 × 0,6 × 1,2 m | Un tas de pièces : roues, écrous, ressorts. | — |
| `cle_geante` | 1,3 × 1,5 × 0,8 m | Une clé de jouet mécanique, énorme, posée debout. | — |
| `pendulette` | 0,9 × 1,4 × 0,7 m | Une pendulette ronde sur pieds, deux cloches dessus. | — |
| `ressort_geant` | 0,9 × 1,2 × 0,9 m | Un gros ressort d'acier debout. | — |
| `cheminee_vapeur` | 0,8 × 1,5 × 0,8 m | Une petite cheminée de cuivre (le jeu y met de la vapeur). | — |
| `petit_rouage`, `petit_ressort`, `ecrou` | 0,4 × 0,1 × 0,4 / 0,2 × 0,3 × 0,2 / 0,2 m | De petites pièces perdues par terre. | — |

### Grands repères derrière le mur du fond
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `grande_horloge` | 9 × 14 × 5 m | Une **tour de l'horloge** façon Big Ben, cadran énorme. | `Lueur` (cadran, fenêtres) |
| `rouages_geants` | 11,6 × 8,4 × 2,8 m | Des **engrenages grands comme des maisons**, pris les uns dans les autres. | — |
| `automate_geant` | 9,4 × 9,5 × 5,7 m | Un **automate géant** assis, éteint, une clé dans le dos. | `Lueur` (yeux) |
| `fonderie_vapeur` | 11 × 13,7 × 5,5 m | Une **fonderie** : cheminées, cuves, passerelles. | `Lueur` (fenêtres, fours) |

## Le Cirque des cauchemars (`decor_cirque.glb`)
Un chapiteau la nuit, joyeux et inquiétant. **Couleurs** : toile rouge et ivoire rayée, violet profond, doré ; un peu de bleu
vif. Le côté cauchemar vient des sourires, des yeux et des toiles déchirées : **pas de sang**.

### Murs, piliers, porte
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `mur_toile` | 4 × 4 × 1 m | Le pan courant : toile rayée tendue, déchirée par endroits, une plinthe à étoiles, un bord en dents. | — |
| `mur_rideau` | 4 × 4 × 1 m | Un lourd rideau rouge à glands dorés, entrouvert sur du noir ; deux yeux dedans. | `Lueur` (yeux) |
| `mur_miroirs` | 4 × 4 × 1 m | Un palais des glaces : trois miroirs déformants dans des cadres dorés. | — |
| `mat_chapiteau` | 1,7 × 3,2 × 1,7 m | Un pilier de la salle : un mât rayé sur son socle à étoiles, haut doré. | — |
| `caisse_magique` | 1,5 × 3 × 1,5 m | Un pilier de la salle : la caisse du magicien, percée d'épées (qui dépassent jusqu'à 2,4 m). | — |
| `porte_cirque` | 4 × 4 × 1,2 m | Une **bouche de clown géante** : on entre entre ses dents. Ouverture libre : 1,8 × 2,6 m. | `Grille` (dents du bas et barreaux), `Lueur` (yeux) |

### Objets
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `masque_clown` | 2,2 × 1,8 × 1,2 m | Un masque de clown accroché au mur, **son milieu à y = 2,15**. Dos à z = 0. | `Lueur` (yeux) |
| `affiche` | 1,4 × 1,9 × 0,1 m | Une affiche de cirque à moitié décollée. Dos à z = 0. | — |
| `guirlande_ampoules` | 3,8 × 0,6 × 0,2 m | Une guirlande qui pend entre deux clous, à y ≈ 3,3. Dos à z = 0. | `Lueur` (ampoules) |
| `guirlande_fanions` | 3,8 × 0,8 × 0,1 m | La même en fanions de couleur. | — |
| `lampadaire_cirque` | 0,6 × 2,8 × 0,6 m | Un poteau en sucre d'orge avec une grosse ampoule. | `Lueur` |
| `ballon_etoile` | 1,3 × 1,25 × 1,3 m | Un gros ballon d'acrobate à étoiles. | — |
| `boite_surprise` | 1,1 × 2 × 1,3 m | Une boîte ouverte, un clown à ressort dehors. | `Lueur` (yeux) |
| `cage_fauve` | 1,9 × 2 × 1,4 m | Une cage à roulettes ; deux yeux dedans. | `Lueur` (yeux) |
| `cheval_manege` | 1,9 × 2,4 × 0,9 m | Un cheval de bois sur sa barre, un peu cassé. | — |
| `tambour` | 1,15 × 0,7 × 1,15 m | Un tambour rouge et doré. | — |
| `canon_cirque` | 1,8 × 1,6 × 1 m | Le canon de l'homme-canon, à roues et étoiles. | — |
| `quille`, `balle_jongle`, `carte_jouer` | 0,2 × 0,5 × 0,2 / 0,24 / 0,4 × 0,04 × 0,4 m | De petites choses perdues par terre. | — |

### Grands repères derrière le mur du fond
| Pièce | Taille (L × H × P) | Ce qu'on voit | Objets à part |
|---|---|---|---|
| `grand_chapiteau` | 11,6 × 12,2 × 8,5 m | Le **grand chapiteau** rayé et ses guirlandes ; l'entrée est noire. | `Lueur` (ampoules) |
| `grande_roue` | 12 × 13 × 3,6 m | Une **grande roue** arrêtée, une nacelle qui pend de travers. | `Lueur` (ampoules) |
| `montagnes_russes` | 12,2 × 10 × 3,2 m | Des **montagnes russes** en bois, une boucle, des rails coupés. | `Lueur` (ampoules) |
| `clown_geant` | 9 × 11 × 7,6 m | Un **clown géant** qui se penche par-dessus le mur et sourit. | `Lueur` (yeux) |

## Ce que le jeu fait en code (rien à livrer)
Le sol et la piste, les tapis roulants, la grande roue dentée du sol, les projecteurs et leurs cônes de lumière, la vapeur,
les confettis, les silhouettes à l'horizon.

**Ordre conseillé** : les portes et les murs (on les voit tout le temps), puis les piliers, puis les grands repères, puis les
objets. **Les ennemis** de ces deux mondes sont dans un autre fichier : `docs/MODELES_ENNEMIS.md`.

---

# 4e commande : l'Échiquier (`decor_echiquier.glb`, 24/12/2026)

> Un nouveau monde, **validé par la personne** (« Le rendu du monde des échecs est impeccable, c'est ce que je veux »). **Les croquis sont la
> référence** : `docs/croquis/echiquier_arene.jpg`, et surtout leurs scripts, faits avec la `Piece` de l'atelier (`outils/decor.py`) :
> `docs/croquis/echiquier_ruines.py` et `echiquier_arene.py`. Une **première version de tout le kit** en est déjà sortie et sert dans le jeu :
> `outils/decor/construire_echiquier.py` → `modeles/decors/decor_echiquier.glb` (39 pièces). Le plus simple est de **partir d'elle** et de
> l'embellir pièce par pièce. Relivrer le même fichier, avec **les mêmes noms** : le jeu prend la place tout seul.

**L'ambiance** : une arène de gladiateurs en ruine, en plein air, où deux armées de pièces d'échecs se sont battues pendant des siècles. Tout est
**noir et blanc** (blanc ivoire chaud, noir bleuté, gris de pierre) ; la seule couleur est un **vert-gris passé** : mousse, lierre, herbe.
Les pièces ont **vieilli** : fentes, coulures de pluie, éclats, touffes d'herbe dans les joints. Rien de neuf, rien de lisse.
Mêmes règles que plus haut (mètres, origine au sol au milieu, devant vers +Z, une seule palette 256 × 256, un seul matériau).

### Murs, piliers, porte (on les voit tout le temps : à faire en premier)
Un pan de mur doit faire **exactement 4 × 4 m** (rien ne dépasse à gauche, à droite, ni au-dessus de 4 m) et **se raccorder** au suivant.

| Pièce | Taille (L × H × P) | Ce qu'on voit | Triangles |
|---|---|---|---|
| `rempart_damier` | 4 × 4 × 1,2 m | Le pan courant : cinq rangs de blocs **noirs et blancs en damier**, un couronnement de pierre grise. | ≤ 1 300 |
| `rempart_creneaux` | 4 × 4 × 1,2 m | Le même, avec trois créneaux. | ≤ 1 300 |
| `rempart_meurtriere` | 4 × 4 × 1,2 m | Avec des créneaux et une meurtrière en ogive, son rebord. | ≤ 1 300 |
| `rempart_niche` | 4 × 4 × 1,7 m | Une niche en ogive : un **pion gardien** dedans, sur sa tablette. | ≤ 1 500 |
| `muret_damier` | 4 × 1 × 1,2 m | Le mur bas du côté de la caméra : deux rangs et un couronnement. | ≤ 800 |
| `pilier_tour`, `pilier_tour_noire` | 1,8 × 2,3 × 1,8 m | Les piliers de la salle : une **Tour** d'échecs, blanche ; la même en noir, un créneau cassé. | ≤ 1 200 |
| `pilier_pion` | 1,7 × 2,8 × 1,7 m | Un pilier : un gros **Pion** noir. | ≤ 1 200 |
| `porte_echiquier` | 3,8 × 3,7 × 1,2 m | Une tour blanche et une tour noire, un linteau en damier, une petite couronne de Dame. Ouverture libre : 1,8 × 2,6 m. Objet à part : **`Grille`** (la herse ; le jeu la fait monter de 2,3 m). | ≤ 2 500 |

### Les objets (contre les murs, et dehors)
| Pièce | Taille (L × H × P) | Ce qu'on voit |
|---|---|---|
| `pion_enterre`, `fou_enterre`, `dame_enterree` | ≈ 2 × 1,2 à 2 × 1,8 m | Une pièce **à moitié enterrée**, de travers, dans un petit tas de terre. |
| `pion_couche`, `roi_couche` | 2,3 et 2,9 × 1,3 × 1,4 m | Une pièce tombée sur le flanc. |
| `tour_cassee` | 2,4 × 1,4 × 2 m | Le bas d'une tour noire, cassée net, deux morceaux au pied. |
| `etendard_blanc`, `etendard_noir` | 1,7 × 4,3 × 0,3 m | L'étendard **déchiré** d'un camp : la silhouette d'un Roi, une pointe de lance en haut. |
| `trophee` | 2,7 × 3,3 × 1,1 m | Un trophée de guerre : cuirasse, casque de pion, deux boucliers ronds, deux lances, sur un poteau. |
| `armes_a`, `armes_b` | 2,2 × 2,6 × 1,4 m | Ce qui reste d'un combat : lances plantées, bouclier, casque, glaive dans le sol (un camp, puis l'autre). |
| `roue_de_char` | 1,4 × 1,3 × 0,6 m | Une roue de char romain, appuyée. |
| `pile_de_dalles` | 2 × 0,9 × 1,7 m | Des dalles noires et blanches enlevées du sol, empilées. |
| `buisson_gris_a`, `_b`, `touffe_grise_a`, `_b` | 1,3 et 1,1 m ; 0,4 m | Buissons et touffes d'herbe, gris. |
| `sapin_noir_grand`, `sapin_noir_moyen`, `arbre_noir` | 6,5 ; 4,7 ; 5,7 m de haut | Les arbres autour de la salle, presque noirs. **Très peu de triangles** (≤ 300 : il y en a beaucoup). |

### Les dix grands décors, derrière le mur du fond (un par salle, ≤ 4 000 triangles)
Le devant regarde la caméra ; la moitié du bas est souvent cachée par le mur (4 m) : **ce qui compte est au-dessus**.

| Pièce | Taille (L × H × P) | Ce qu'on voit |
|---|---|---|
| `cavalier_geant` | 8,7 × 10,2 × 7 m | **La vedette du monde, toujours dans la 1re salle** : une statue géante de Cavalier sur son socle à marches, de trois quarts, une oreille cassée, la crinière sculptée, du lierre. |
| `pieces_enterrees` | 13 × 4,1 × 8,4 m | Une Dame, un Roi, une Tour et un Pion géants, à moitié avalés par la terre. |
| `arene_effondree` | 12,7 × 6 × 4,9 m | Des arches de l'arène en damier, sur deux étages, la moitié tombée, deux étendards, un trophée. |
| `fou_casse` | 11 × 4,1 × 7 m | Un Fou noir cassé en deux ; sa tête a roulé à côté. |
| `main_de_pierre` | 7 × 8 × 5,7 m | Une main de pierre sort de terre et tient encore le pion qu'elle allait jouer. |
| `pendule_arretee` | 12,9 × 6,2 × 5 m | Une pendule d'échecs géante, penchée, à moitié enterrée, ses deux cadrans arrêtés. |
| `pieces_prises` | 14,3 × 5 × 4 m | Les pièces prises, alignées sur une longue marche de pierre ; une est tombée. |
| `echiquier_brise` | 12,7 × 6,4 × 9,8 m | Un échiquier de 10 m planté de travers dans le sol, fendu en deux. |
| `roi_renverse` | 11,8 × 4,3 × 4,8 m | Un Roi blanc géant couché : la partie est finie. |
| `tour_en_ruine` | 7,4 × 7,1 × 7,5 m | Une Tour d'échecs grande comme une vraie tour, ouverte devant, une petite porte. |

### Ce que le jeu fait en code (rien à livrer)
Le sol en échiquier cassé, ses fissures, les trous d'obus, les chemins de terre, l'horizon (silhouettes de pièces géantes et de sapins), la lumière,
la poussière dans l'air.

**Ordre conseillé** : la porte et les murs, les piliers, le `cavalier_geant`, puis les autres grands décors, puis les objets.
**Les ennemis et les deux boss** sont dans `docs/MODELES_ENNEMIS.md`, commande n° 3.
