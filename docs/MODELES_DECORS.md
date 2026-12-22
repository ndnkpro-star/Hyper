# Commande de modèles pour l'atelier 3D : les décors des 4 mondes (22/12/2026)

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
