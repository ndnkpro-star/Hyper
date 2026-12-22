# Commande d'effets visuels pour l'atelier 3D : les sorts (21/12/2026)

> **Retenues par la personne le 21/12/2026** (17 idées sur les propositions du même jour) : **1b, 1c, 2a, 2b, 4b,
> 5a, 5b, 6a, 6b, 8a, 8b, 10a, 10b, 11b, 11c, 12a, 12c**. La personne transmet cette commande au projet de
> l'atelier 3D (dépôt `hyper-atelier-3d`). Rien n'est encore fait dans le jeu : chaque livraison de l'atelier
> (`livraison/<nom>/` + `FICHE.md`) sera ensuite intégrée par une étape du jeu.
> Idées NON retenues : 1a, 3a, 3b, 4a, 7a, 7b, 9a, 9b, 10c, 11a, 12b.
>
> **LIVRÉ ET INTÉGRÉ (21/12/2026, étapes 434 à 438)** : les 17 effets ont été livrés par l'atelier (9 lots
> `livraison/effets_<sort>/`, fichiers dans `res://modeles/effets/sorts/`) et sont dans le jeu : scènes
> `acteurs/effets/sorts/*.tscn` (classe `EffetAtelier`) ou modèles posés dans un sort à effet (`ModeleEffet`) ;
> silhouettes de 2b et 10b faites en code (`SilhouetteRemanente`). Détail par sort dans `docs/JOURNAL.md`.

But : rendre les sorts plus **dynamiques**. Un effet peut **remplacer** l'effet actuel d'un sort s'il est mieux.

## Règles communes (comme le souffle de glace du Loup-garou, livraison `souffle_glace`)
- **Un `.glb` par effet**, en **mètres du jeu**, échelle 1. Il regarde vers **+Z** (le jeu fait le demi-tour,
  comme pour les autres modèles). **Origine = au sol**, sous le centre de l'effet (sauf si la fiche dit autre chose).
- **Animations nommées** (noms à recopier exactement dans la `FICHE.md`). Le jeu règle la **vitesse de lecture**
  (`speed_scale`) pour caler l'effet sur la durée réelle (vitesse d'attaque, niveaux du sort...).
- **Hors animation, tout est invisible** : taille 0,001 (pas 0), et chaque animation fait bouger tous les objets.
- **Pas de transparence** dans le fichier (le web est en rendu Compatibility) : un objet qui disparaît **rétrécit**.
  Si un effet doit vraiment s'effacer en fondu (traces au sol), le dire : le jeu animera l'opacité lui-même.
- Couleurs simples avec une **légère émission** ; **pas de contour toon** ; **peu de triangles** (téléphone :
  des effets peuvent être plusieurs à l'écran) ; formes partagées quand c'est possible.
- **Effets étirés par le jeu** (traits, fils, sillons) : les faire **longs de 1 m le long de +Z**, départ à
  l'origine : le jeu les étire entre deux points.
- Le jeu s'occupe du reste : où et quand les poser, les retirer si le sort est coupé, la **coop** (effets
  recopiés chez les coéquipiers), les **tremblements d'écran** et les **lumières**.

Couleurs des sorts dans le jeu (sRGB) : feu `#FF6B1F` · Surcharge `#CCB3FF` · foudre (Paratonnerre, Ruée d'orage)
`#B399FF` · eau `#4D99FF` · Fouet de l'Osa `#FFD973` · Âme sœur `#D999FF`.

## Les 17 effets

### 🔥 Boule de feu
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **1b** | À l'impact : un **anneau de choc** qui court au sol, des **braises projetées** en gerbe, puis une **trace noircie** au sol qui s'efface en **3 s**. | `impact_boule_feu.glb` : animation `Impact` (≈ 0,6 s : anneau + braises), faite pour une explosion de **1 m de rayon** (le jeu met à l'échelle : 2,5 à 3,5 m selon le niveau). La **trace** = un objet plat à part dans le même fichier (`Trace`, sans animation, bord irrégulier, presque noir) : le jeu la pose et la fait fondre en 3 s. Aujourd'hui : `acteurs/effets/sorts/impact_feu.tscn` (boule d'explosion de l'étape 327), aussi utilisée par d'autres tirs de feu : le jeu ne changera que celle de la Boule de feu, sauf avis contraire. |
| **1c** | **Niveau 3** (le héros vole et tire du ciel vers un curseur) : une **colonne de lumière** descend du ciel sur le curseur et **annonce chaque tir**, puis disparaît quand le tir arrive. | `colonne_tir_ciel.glb` : colonne fine (≈ 0,6 m de large, ≈ 8 m de haut, plus claire au centre), animation `Annonce` (≈ 0,5 s : elle apparaît, palpite, puis se resserre jusqu'à rien au moment de l'impact). |

### ⚡ Surcharge
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **2a** | Au lancer : un **éclair tombe sur le héros**, avec un **flash** violet-bleu et une petite onde au sol. | `eclair_surcharge.glb` : animation `Frappe` (≈ 0,4 s) : éclair en zigzag de ≈ 6 m de haut jusqu'aux pieds, éclat à l'impact, onde au sol de ≈ 1,5 m. (Le jeu sait déjà tracer des éclairs en code : l'atelier peut ne faire que l'éclat et l'onde s'il préfère.) |
| **2b** | Pendant les **5 s** de Surcharge : des **silhouettes bleues** du héros restent derrière lui quand il court (images rémanentes), et des **étincelles** jaillissent sous ses pieds. | Les **silhouettes** sont des copies du modèle du héros figé dans sa pose : **le jeu les fera en code** (même système que **10b**). L'atelier peut proposer leur aspect (couleur, dégradé) sur une planche. **Étincelles** : `etincelles_pas.glb`, animation `Etincelle` (≈ 0,3 s, petite gerbe de ≈ 0,5 m), jouée par le jeu à chaque pas. |

### 💧 Torrent
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **4b** | À l'impact du jet d'eau : une **grosse gerbe d'éclaboussures** et une **flaque** qui reste un moment. | `impact_torrent.glb` : animation `Gerbe` (≈ 0,6 s, gouttes et éclaboussures qui retombent, ≈ 1,5 m), + objet plat `Flaque` (sans animation) que le jeu pose et fait fondre en ≈ 2 s. Aujourd'hui : `acteurs/effets/sorts/impact_eau.tscn` (le jeu le remplacera pour le Torrent). |

### 🌟 Fouet de l'Osa (sort neutre d'amélioration, soigne et renforce le héros et ses alliés)
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **5a** | Un **fouet de lumière dorée** qui **claque en arc de cercle** autour du héros (un tour), avec un éclat au bout au moment du claquement. | `fouet_osa.glb` : animation `Claquement` (≈ 0,5 s), ruban de lumière à ≈ 1,6 m du héros et ≈ 1 m de haut, qui fait un tour puis claque (éclat). |
| **5b** | Un **fil de lumière** part du héros vers **chaque allié** qui reçoit le bonus (Buddy, Âme sœur, compagnons, coéquipiers en coop). | `fil_osa.glb` : fil long de **1 m le long de +Z** (le jeu l'étire jusqu'à chaque allié), animation `Fil` (≈ 0,5 s : une perle de lumière file du héros vers l'allié, puis le fil s'amincit jusqu'à rien). |

### 🔥 Embrasement (les Brûlures des ennemis s'embrasent d'un coup, 7 m ; 9 m au niveau 2)
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **6a** | Une **colonne de feu jaillit** de chaque ennemi touché, **plus haute** s'il avait beaucoup de Brûlures. | `colonne_embrasement.glb` : animation `Jaillir` (≈ 0,8 s), colonne de **1 m de haut** et ≈ 0,8 m de large (le jeu l'allonge selon les Brûlures, jusqu'à ≈ 3 m). Elle pourra aussi servir à la colonne de feu de la Rouquine niv. 3 (4,5 m, faite en code aujourd'hui). |
| **6b** | Un **anneau de chaleur orange** part du héros et s'élargit jusqu'au bord de la zone du sort. | `anneau_embrasement.glb` : animation `Onde` (≈ 0,5 s), anneau au sol (avec un peu de hauteur, flammes basses) qui finit à **1 m de rayon** (le jeu le met à l'échelle : 7 ou 9 m). |

### ⚡ Paratonnerre (tige plantée 8 s ; la foudre tombe dessus chaque seconde et saute sur les ennemis)
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **8a** | La tige **tombe du ciel et se plante**, avec un petit rebond (le jeu ajoute un petit tremblement d'écran). | `paratonnerre.glb` = **le modèle de la tige** (aujourd'hui faite en code : mât de **2,3 m**, socle de ≈ 0,4 m de rayon), métal sombre et pointe claire ; animation `Chute` (≈ 0,35 s : tombe de ≈ 8 m, se plante, rebondit un peu, éclats de terre). |
| **8b** | Des **arcs électriques grésillent sans cesse** sur sa pointe, et le **sol noircit en étoile** à chaque frappe de foudre. | Dans le même fichier : animation `Gresille` **en boucle** (≈ 1 s, doit boucler proprement : petits arcs autour de la pointe). + `etoile_foudre.glb` (ou objet `Etoile` à part) : trace plate en étoile, presque noire avec un liseré violet ; le jeu la pose à chaque frappe et la fait fondre. |

### ⚡ Ruée d'orage (ruée de 7 m en 0,25 s ; 8 m au niveau 2 ; explosion de foudre à l'arrivée)
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **10a** | (idée de la personne) Un **sillon électrique au sol** derrière le héros, qui **grésille 1,5 s** puis s'éteint. | `sillon_orage.glb` : sillon long de **1 m le long de +Z** (le jeu l'étire sur toute la ruée), ≈ 0,8 m de large : terre brûlée + petits éclairs qui courent dessus ; animation `Gresille` (≈ 1,5 s, finit éteint). |
| **10b** | Des **silhouettes bleues** du héros tout le long de la ruée. | **Fait par le jeu en code** (même système que **2b**, couleur foudre). Rien à livrer, ou l'aspect sur une planche. |

### ✨ Rouquine (fée de feu près de l'épaule du héros, à ≈ 1,75 m de haut ; halo de ≈ 0,3 m)
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **11b** | Quand on **relance** le sort pendant qu'elle est là : une **couronne de flammes tourne** autour d'elle. | `couronne_rouquine.glb` : animation `Couronne` (≈ 1,2 s : 6 à 8 petites flammes apparaissent, font 2 tours autour d'elle à ≈ 0,5 m, puis s'éteignent). Origine = **centre de la fée** (pas le sol). |
| **11c** | Quand le héros est touché, elle **éclate en braises** au lieu de disparaître d'un coup. | `eclat_rouquine.glb` : animation `Eclat` (≈ 0,8 s : flash, braises qui partent en gerbe puis retombent en s'éteignant). Origine = centre de la fée. |

### 💜 Âme sœur (magicienne alliée, modèle `mage.glb` de KayKit)
| N° | Ce qu'on voit | Ce que le jeu attend |
|---|---|---|
| **12a** | Elle **apparaît de bas en haut** au-dessus d'un **cercle magique**. | `apparition_ame_soeur.glb` : cercle magique au sol (≈ 1,6 m, runes, qui se dessine puis tourne) + colonne de lumière qui monte ; animation `Apparition` (≈ 1 s). Le jeu fera apparaître son modèle de bas en haut en même temps (en code). |
| **12c** | Pendant l'**échange de places** : **deux traits de lumière se croisent**, avec un **flash aux deux places**. | `trait_echange.glb` : trait long de **1 m le long de +Z** (le jeu en pose deux, étirés en sens inverse), animation `Trait` (≈ 0,3 s) ; + `flash_echange.glb`, animation `Flash` (≈ 0,4 s, ≈ 1,5 m), joué aux deux places. |

## À l'intégration (côté jeu)
- Une étape par lot livré ; fichiers rangés dans `res://modeles/effets/sorts/` avec leurs `.import` pré-écrits.
- Silhouettes (2b, 10b) : un seul outil en code pour les deux.
- Garder l'ancien effet tant que le fichier n'existe pas (le jeu ne doit pas planter sans la livraison).
- Penser au nombre d'effets à la fois (`EffetPonctuel.NOMBRE_MAX`) et aux reflets de la coop.

## Livrés en plus (22/12/2026, dans le jeu depuis les étapes 468 à 470)
- **Tempête de fuego**, « le cyclone de lave » (`tempete_fuego.glb`, `sol_fuego.glb`).
- **Blaster**, « le rayon torsadé » (`rayon_blaster.glb`).
- **Kirin, foudroiement**, « le pilier du ciel » (`pilier_kirin.glb`, `impact_kirin.glb`).
