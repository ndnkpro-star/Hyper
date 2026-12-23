# Commande de modèles pour l'atelier 3D : les ennemis de l'Horlogerie et du Cirque (22/12/2026)

> ⏸️ **EN PAUSE : le boss de l'Horlogerie** (23/12/2026 au soir). Il **change de forme** : la personne ne veut plus d'un humanoïde. **Ne pas
> modéliser le banquier** ; une nouvelle commande suivra son choix (`docs/croquis/boss_horlogerie_idees.jpg`).
> C'est la **commande n° 2**, tout en bas de cette page. La commande n° 1 (les ennemis) est terminée.

> ✅ **Livrés et dans le jeu le 23/12/2026** (étapes 480 à 483) : les 10 ennemis, plus un onzième demandé par la personne, le
> **Diable en boîte** (Cirque). Le **Planétaire** (un magicien) remplace l'Arbalétrier, mis de côté ; le Lanceur de couteaux est
> devenu la **Lanceuse de couteaux**.
> ✅ **Projectiles livrés et dans le jeu le 23/12/2026** (étape 497) : `modeles/effets/projectiles_mondes.glb` (rouage, carte,
> couteau, balle). **Commande terminée.**
>
> La commande d'origine, telle qu'elle a été envoyée à l'atelier 3D (dépôt `hyper-atelier-3d`) :
> les 10 ennemis sont **déjà dans le jeu** (étapes 462, 463,
> 466, 467), avec un corps simple fait en code et animé comme une marionnette. Leurs mécaniques sont réglées : il manque
> leurs vrais modèles. Chaque livraison remplacera un corps provisoire par une petite étape du jeu. L'ordre est libre.
> **Pas de boss dans cette commande** : la personne les inventera plus tard avec le projet du jeu.

## Règles communes
- **Un `.glb` par ennemi** + sa texture à côté (`<nom>_texture.png`), comme `porte_dalle` et `phoque_belier`. **Mètres du jeu,
  échelle 1**, **origine au sol entre les pieds**, l'avant vers **+Z** (le jeu fait le demi-tour).
- Style de la bible (`STYLE.md`) : low-poly arrondi, grosses formes, têtes un peu grosses, pas d'ombre peinte ; le jeu ajoute
  le toon et le contour. **≤ 6 000 triangles** (jusqu'à 7 ennemis à la fois sur un téléphone).
- La caméra regarde **d'en haut** : chapeaux, épaules et dos comptent plus que les pieds. On doit reconnaître chaque ennemi
  **à sa silhouette** en une seconde.
- Squelette au choix : celui du chevalier (toutes ses animations servent) ou un squelette à lui.
- **Animations de base** pour tous : `Repos` (boucle), `Marche` (boucle), `Touche` (≈ 0,4 s), `Mort` (≈ 1 s, reste au sol).
  Dans une animation de coup, dire dans la `FICHE.md` **à quel moment le coup porte** (ex. 40 %) : le jeu cale la vitesse.
- **Parties mobiles** demandées ci-dessous (clé, aiguille, miroir...) : un **os à part** du nom indiqué, ou un **objet enfant** du
  même nom. Le jeu les fait bouger ou change leur couleur.
- Tailles : largeur × hauteur × profondeur, armes comprises. Pour comparer : le héros fait 2 m.

## L'Horlogerie : « être remonté »
Des **automates de cuivre, de laiton et d'acier**, avec des articulations visibles. Les trois premiers ont une **clé de jouet
mécanique plantée dans le dos**, bien visible d'en haut : quand elle tourne, l'automate agit ; quand elle s'arrête, il est
vide. C'est **la** chose à voir en jeu : la clé doit être grosse et claire.

Animations en plus pour ces trois-là : **`Vide`** (boucle : tête basse, bras ballants, corps affaissé) et **`Remonte`** (≈ 0,6 s :
il se redresse d'un coup, en vibrant).

| Fichier | Taille | Qui est-ce ? | Parties mobiles | Animations en plus |
|---|---|---|---|---|
| `soldat_cle.glb` | 0,9 × 2,1 × 1,4 m | Un **soldat de plomb** : haut shako, veste rouge à boutons dorés, moustache peinte, joues roses, sabre. Vif et saccadé. | `cle` (dos, y ≈ 1 m, ⌀ 0,7 m) : tourne sur son axe avant-arrière | `Sabre` (≈ 0,9 s), `Vide`, `Remonte` |
| `garde_cuivre.glb` | 1,7 × 2,7 × 1,2 m (corps ≈ 1,8 m) | Une **grosse armure ronde de cuivre**, sans cou, une fente lumineuse pour les yeux, hallebarde. Lourd, sûr de lui : rien ne le blesse tant qu'il est remonté. | `cle` (dos) | `Hallebarde` (≈ 1,8 s, grand arc devant lui), `Bloque` (≈ 0,3 s : le coup ricoche), `Vide`, `Remonte` |
| `arbaletrier.glb` | 0,8 × 1,9 × 1,1 m | Un **tireur mince** au chapeau à plume, manteau vert, une arbalète à ressort dont l'arc est une lame d'acier. | `cle` (dos, plus petite) | `Tir` (≈ 1,1 s : il vise puis tire), `Vide` (il marche encore, très lentement : prévoir `Marche_vide`), `Remonte` |
| `remonteur.glb` | 0,7 × 1,2 × 1,4 m | Un **petit mécanicien** à lunettes rondes, tablier de cuir, qui porte une **clé aussi grande que lui**. Peureux, pressé, drôle. | — | `Course` (boucle), `Tourne_la_cle` (boucle : il remonte un automate), `Decourage` (boucle : il se traîne) |
| `coucou.glb` | 1,6 × 2,5 × 0,8 m | Une **horloge-coucou vivante** : un petit chalet de bois, cadran au milieu, balancier, poids en pommes de pin. Elle ne marche pas. | `aiguille` (centre du cadran : tourne), `volets` (s'ouvrent), `oiseau` (0,6 × 0,4 × 1,2 m, au bout d'un ressort en accordéon : sort de 1 m vers l'avant) | `Sortie` (≈ 0,3 s), `Dehors` (boucle : il crache des rouages), `Rentree` (≈ 0,3 s) ; `Repos` = tic-tac |

## Le Cirque des cauchemars
Des **artistes de cirque inquiétants** : visages d'ivoire peints, sourires trop larges, yeux jaunes qui brillent. Couleurs vives,
rayures, étoiles. Pas de sang.

| Fichier | Taille | Qui est-ce ? | Parties mobiles | Animations en plus |
|---|---|---|---|---|
| `illusionniste.glb` | 1 × 2,2 × 1,4 m | Un **magicien** en frac violet, haut-de-forme, cape doublée de rouge, baguette. Le jeu en montre parfois **trois identiques** : seul le vrai a une ombre (faite par le jeu). | — | `Cartes` (≈ 1 s : il lance trois cartes en éventail), `Tour` (≈ 0,8 s : grand geste de cape, il disparaît dans la fumée), `Demasque` (≈ 0,8 s puis boucle : penaud, sonné) |
| `echassier.glb` | 1,4 × 1,9 × 0,9 m + échasses de 1,7 m | Un **clown triste et maigre** au très long pantalon rayé, sur de **hautes échasses**. | `echasse_gauche`, `echasse_droite` : **objets à part** (0,2 × 1,7 × 0,3 m, origine en haut), car il les perd en tombant | `Marche` (sur échasses, grands pas), `Pas_ecrasant` (≈ 1 s : il lève une échasse et l'abat devant), `Chute` (≈ 0,6 s), `A_terre` (boucle : assis, sonné), `Remontee` (≈ 0,8 s) |
| `imitateur.glb` | 0,9 × 1,7 × 0,6 m | Un **mime** en marinière, visage blanc, gants, qui tient un **miroir à main** presque aussi grand que lui. | `miroir` (0,8 × 1,3 × 0,1 m) avec la **vitre dans un objet à part `verre`** : le jeu lui donne la couleur du sort copié | `Gifle` (≈ 0,8 s), `Copie` (boucle : miroir tendu, il canalise), `Renvoi` (≈ 0,5 s : il pousse le miroir en avant) |
| `lanceur_couteaux.glb` | 1,2 × 1,7 × 1 m | Un **lanceur de couteaux** costaud, **yeux bandés**, moustache en guidon, bandoulière de couteaux, un éventail de lames dans chaque main. | — | `Lancer` (≈ 0,6 s, répété trois fois de suite : bras droit puis gauche) |
| `acrobate.glb` | 0,8 × 1,5 × 0,4 m | Un **acrobate** en justaucorps à losanges, bonnet à grelots. Toujours par **deux** ; un seul modèle, deux couleurs (**deux textures** : `acrobate_rouge_texture.png`, `acrobate_bleu_texture.png`). | — | `Coup_de_pied` (≈ 0,7 s), `Saute_sur` (≈ 0,5 s : il bondit sur les épaules de l'autre), `Porteur` (boucle : jambes fléchies, il tient les chevilles ; épaules à **1,02 m**), `Porteur_marche` (boucle), `Double_culbute` (≈ 1 s : le duo tourne sur lui-même), `En_haut` (boucle : debout sur les épaules, il jongle), `Jette` (≈ 0,4 s) |

## Les projectiles (sans animation)
Dans un seul fichier `projectiles_mondes.glb`, un objet à la racine par projectile, **origine au milieu**, pointe vers +Z.

| Objet | Taille | Ce qu'on voit |
|---|---|---|
| `rouage` | ⌀ 0,45 × 0,12 m | Une roue dentée de laiton (le Coucou). |
| `carte` | 0,44 × 0,03 × 0,6 m | Une carte à jouer, dos à étoile, bords tranchants (l'Illusionniste). |
| `couteau` | 0,12 × 0,05 × 0,6 m | Un couteau de lancer (le Lanceur de couteaux : ils se plantent au sol, pointe en bas). |
| `balle_jongle` | ⌀ 0,38 m | Une balle de jonglage rayée (les Acrobates). |

## Ce que le jeu fait en code (rien à livrer)
La clé qui tourne et ralentit, la vapeur, les cercles au sol, la silhouette du Lanceur de couteaux, la fumée des
disparitions, les ombres, la couleur du miroir, les chutes et les projections.

**Ordre conseillé** : Soldat à clé, Garde de cuivre et Arbalétrier ensemble (même famille, même clé), puis Illusionniste,
Échassier, Coucou, Remonteur, Acrobate, Imitateur, Lanceur de couteaux.

---

# Commande n° 2 : le boss de l'Horlogerie, « Le Banquier du temps » (23/12/2026)

> ⏸️ **EN PAUSE, ne pas commencer** : ce boss change de forme (il ne sera plus un humanoïde). Cette commande sera réécrite.
>
> Combat inventé et **validé avec la personne** le 23/12/2026 (`docs/DESIGN.md`, « Le Banquier du temps »). Le combat est
> **programmé** (étapes 502 à 504) avec un corps provisoire fait de formes simples : il attend ce modèle. Les **règles communes** de la
> commande n° 1 valent aussi ici, sauf la limite de triangles et la **clé dans le dos** : il n'en a **pas** (chez ses voisins, elle veut dire
> « attends qu'il soit vide » ; ici, ce serait un faux indice).

## La fiche en bref (à lire en premier ; le détail est dessous)
| | |
|---|---|
| **Qui** | Le Banquier du temps, boss de l'Horlogerie : un automate banquier géant, lent et sûr de lui. |
| **Allure** | Cuivre, laiton et acier. Ventru, petites jambes solides, haut-de-forme, monocle, moustache ou favoris de métal. Pas de clé dans le dos. |
| **Taille** | 5,5 m avec le chapeau, 4,6 m sans (le héros : 2 m). Corps ≤ 3 m de large, ≤ 2,2 m de profondeur. |
| **Son ventre** | Un coffre-fort ouvert : trou rond de 2,2 m, penché de 20° vers le haut, plein d'or qui brille. **C'est son point faible.** |
| **Main gauche** | Son bouclier : la porte ronde du coffre, ⌀ 2,8 m × 0,5 m, penchée de 25° vers le haut, avec un **cadran d'horloge** (12 repères, quart rouge de 9 h à midi, une grosse aiguille). |
| **Main droite** | Une canne à pommeau d'engrenage. |
| **Ce qui change** | À 50 % de vie : le chapeau tombe (un rouage tourne sur son crâne), le verre du cadran casse, le coffre rougit. À 20 % : fissures lumineuses. |
| **Objets à part** | Une pièce d'or (⌀ 0,5 m), une pièce géante (⌀ 2,6 m), une aiguille d'horloge géante (20 m). |
| **Animations** | 23 : 7 pour se déplacer et réagir, 8 pour ses attaques, 6 pour le bouclier, 2 de mise en scène. |
| **Limites** | 9 000 triangles, son propre squelette rigide de 30 os au plus. |
| **Fichiers** | `banquier.glb`, `banquier_texture.png`, `banquier_objets.glb`, `FICHE.md`. |

**Les trois choses à ne pas rater** : le cadran se lit en une seconde sur un téléphone, vu d'en haut ; le coffre ouvert attire l'œil ; les gestes
qui préviennent (`Coup_de_porte`, `Balayage_canne`, `Leve_porte`) se reconnaissent de loin.

## Son nom, son rôle, sa taille
- **Nom** : Le Banquier du temps. **Fichiers** : `banquier.glb` + `banquier_texture.png`, et `banquier_objets.glb` (les objets à part).
- **Rôle** : le boss de l'Horlogerie. Lent, énorme, sûr de lui. **Son bouclier met en banque les coups qu'il bloque** ; quand il est plein, il
  rend tout d'un coup. Le joueur doit le briser juste avant, avec une attaque chargée ou spéciale.
- **Taille** : **5,5 m de haut avec le chapeau** (≈ 4,6 m sans), le héros fait 2 m. Corps ≤ 3 m de large et ≤ 2,2 m de profondeur ; bouclier et
  canne dépassent.
- **Allure** : un **automate banquier** de cuivre, laiton et acier, ventru, petites jambes solides : haut-de-forme, monocle, costume de banquier,
  moustache ou favoris de métal, **canne à pommeau d'engrenage** dans la main droite. **Son ventre est un coffre-fort** : un trou rond de
  2,2 m, plein d'or et de rouages qui brillent, **penché de 20° vers le haut** pour qu'on le voie d'en haut. **Son bouclier est la porte ronde de
  ce coffre**, tenue à la main gauche.

## Le bouclier : la porte du coffre (le plus important)
Ronde, **⌀ 2,8 m, 0,5 m d'épaisseur**, acier et laiton, gros verrous. Sur sa face avant, un **cadran d'horloge** : c'est la jauge du combat.
- Tenue devant le ventre, **penchée de 25° vers le haut**, sinon la caméra (en haut) ne voit pas le cadran.
- **12 gros repères** ; le quart de **9 h à midi est rouge**. Une seule aiguille, large, très contrastée. À lire en une seconde sur un téléphone.
- C'est un **objet à part**, accroché à un os `porte` : le jeu le cache quand le boss le perd, pose une copie au sol, puis la fait revenir.

## Ses attaques
« Pour réagir » = le temps entre le début du geste et le coup : la durée de l'élan dans l'animation. Les distances partent de ses pieds.

| Attaque | Ce que le joueur voit | Où elle touche | Pour réagir |
|---|---|---|---|
| **Coup de porte** | Il ramène la porte contre lui, puis la projette devant lui à bout de bras. | 4,5 m devant, 100° | 0,9 s |
| **Balayage de canne** | La canne passe loin derrière son épaule, puis fauche un demi-cercle au ras du sol, de sa droite vers sa gauche. | 5,5 m, 180° | 1,1 s |
| **Pièces d'or** | Il soulève son chapeau, plonge la main dedans et lance 5 pièces en éventail. | 16 m | 0,8 s |
| **Grande aiguille** | Il plante sa porte debout à 3 m devant lui, lève la canne, frappe le sol : une aiguille d'horloge géante fait le tour de la salle. Le seul abri est entre la porte et lui. | Toute la salle | 2,5 s |
| **Il rend tout** (bouclier plein) | La porte tremble, il la lève au-dessus de sa tête et l'abat à plat : une onde dorée part. | 9 m tout autour | 1,2 s |
| **Pluie de pièces** (en colère) | Il puise à pleines mains dans son coffre et jette tout en l'air : 6 pièces géantes retombent sur des cercles. | 6 cercles de 1,5 m de rayon | 1,2 s (après le jet) |

## Ses animations (noms exacts)
Durées en secondes. Les moments de coup doivent être **exacts** ; le reste peut bouger de ± 0,2 s. Les écrire dans la `FICHE.md`.

**Déplacements et réactions**

| Animation | Durée | Boucle | Ce qu'il fait |
|---|---|---|---|
| `Repos` | 2,4 | oui | Porte devant lui, il tapote sa canne au rythme d'une horloge. |
| `Marche` | 1,4 | oui | Pas lourds, au rythme d'un tic-tac ; il avance à 2,4 m/s dans le jeu. Donner la vitesse du pas dessiné. |
| `Repos_sans_porte` | 2,4 | oui | Gêné : le bras gauche essaie de cacher le coffre ouvert, sans y arriver. |
| `Marche_sans_porte` | 1,2 | oui | Pareil en marchant, plus pressé. |
| `Bloque` | 0,3 | non | Le coup sonne sur la porte, il ne bouge presque pas. |
| `Touche` | 0,4 | non | Il tressaute, des pièces sautent dans le coffre. |
| `Mort` | 2,2 | non | Il ralentit cran par cran, tombe à genoux (1,1 s) puis en avant (1,8 s), et **reste au sol**. |

**Attaques**

| Animation | Durée | Boucle | Le coup part à | Ce qu'il fait |
|---|---|---|---|---|
| `Coup_de_porte` | 1,9 | non | **0,9** | voir le tableau des attaques |
| `Balayage_canne` | 2,2 | non | **1,1** | la canne au plus loin derrière à 0,9 s |
| `Pieces` | 1,5 | non | **0,8** | les 5 pièces quittent la main droite |
| `Pieces_colere` | 1,5 | non | **0,8** | la même attaque **sans chapeau** : il prend les pièces dans son coffre |
| `Grande_aiguille` | 2,8 | non | **2,5** | porte plantée à **0,8 s** (son centre à 3 m de ses pieds : le héros se cache dans l'espace entre les deux), canne levée, sol frappé à 2,5 s |
| `Aiguille_tenue` | 1,0 | oui | — | canne plantée, il tremble sous l'effort pendant que l'aiguille tourne (≈ 3 s) |
| `Rend_tout` | 2,0 | non | **1,2** | la porte touche le sol à 1,2 s |
| `Pluie_de_pieces` | 1,4 | non | **0,6** | les pièces partent en l'air |

**Le bouclier**

| Animation | Durée | Boucle | Ce qu'il fait |
|---|---|---|---|
| `Leve_porte` | 0,8 | non | Bras gauche tendu et vide, la porte revient dans sa main à **0,6 s** ; il se remet en garde. **C'est le moment du contre parfait** : le geste doit se voir de loin. |
| `Porte_brisee` | 0,5 | non | Le bras gauche est rejeté en arrière, la porte lui échappe à **0,1 s**. |
| `Groggy` | 1,5 | oui | Debout, il titube, la tête tourne, le coffre grand ouvert vers l'avant. |
| `Explosion` | 1,0 | non | Le coffre explose dans son ventre : la porte lui échappe à 0,1 s, il décolle à peine et tombe **assis** (0,6 s). |
| `A_terre` | 1,5 | oui | Assis, jambes écartées, bras ballants, le coffre ouvert **bien face à l'avant et vers le haut**. |
| `Se_releve` | 1,0 | non | Il se relève en s'aidant de la canne. |

**Mise en scène** (le jeu arrête tout et zoome sur lui)

| Animation | Durée | Boucle | Ce qu'il fait |
|---|---|---|---|
| `Entree` | 2,6 | non | Il soulève son chapeau, salue, puis claque la porte devant lui à **1,8 s**. |
| `Colere` | 3,1 | non | Il se fige et tremble ; à **1,2 s** il explose de rage : le chapeau saute de sa tête et le verre du cadran casse. |

## Ses phases : ce qui change sur son corps
| Moment | Ce qu'on voit | À livrer |
|---|---|---|
| Début | Chapeau, cadran intact, or qui brille en **doré** dans le coffre. | — |
| **50 % de vie : la colère** | **Le chapeau tombe** et découvre un gros rouage qui tourne sur son crâne (bien visible d'en haut). **Le verre du cadran casse.** Le coffre **rougit**. | `chapeau`, `rouage_tete`, `vitre`, `vitre_cassee`, matériau `banquier_coffre` |
| **20 % de vie** | **Des fissures lumineuses** courent sur le corps, la vapeur sort de partout. | `fissures`, points `vapeur_1` à `vapeur_4` |

## Son point faible
**Le coffre ouvert, dans son ventre.** Sans la porte, les coups y font 1,5 fois plus de dégâts. Il doit attirer l'œil : l'intérieur a son propre
matériau qui brille, l'endroit le plus lumineux du corps, et il ne se cache jamais derrière un bras dans `Groggy` et `A_terre`.

## Les parties mobiles (dans `banquier.glb`)
Des **objets enfants** à part, avec ces noms exacts. Le jeu les cache, les fait tourner ou change leur couleur. Aucune animation n'y touche, sauf
`porte` et `chapeau`.

| Nom | Ce que c'est | Ce que le jeu en fait |
|---|---|---|
| `porte` | Le bouclier entier (les 4 suivants sont ses enfants). Origine au centre. | Le cache, le pose au sol, le fait revenir. |
| `aiguille` | L'aiguille du cadran, **posée sur midi**, origine au centre du cadran, axe = l'avant de la porte. | La tourne : 1 heure = 30°. |
| `quart_rouge` | Le quart de 9 h à midi, avec son propre matériau `banquier_rouge`. | L'allume quand l'aiguille y entre. |
| `vitre`, `vitre_cassee` | Le verre intact ; le verre étoilé (même place). | Montre l'un ou l'autre. |
| `chapeau` | Le haut-de-forme, sur un os `chapeau`. | Le cache à la fin de `Colere`. |
| `rouage_tete` | Le rouage du crâne, sous le chapeau. Origine en son centre. | Le fait tourner. |
| `fissures` | Des fentes lumineuses, à peine au-dessus de la surface du corps. | Les montre à 20 % de vie. |
| `vapeur_1` à `vapeur_4` | 4 points vides : les deux épaules, le dos, le crâne. | De la vapeur en sort. |

Matériaux à part, en plus de la texture : `banquier_coffre` (intérieur du coffre, doré), `banquier_rouge` (quart rouge), `banquier_lueur` (yeux,
monocle, fissures). Tous en « émission », force 1.

## Les objets à part (dans `banquier_objets.glb`)
Un objet à la racine par ligne, sans animation, comme `projectiles_mondes.glb`.

| Objet | Taille | Origine | Ce qu'on voit |
|---|---|---|---|
| `piece` | ⌀ 0,5 × 0,1 m | au milieu, couchée | La pièce d'or qu'il lance : un sablier gravé sur chaque face, bord cranté. |
| `piece_geante` | ⌀ 2,6 × 0,35 m | au milieu, couchée | La même, en énorme : elle tombe du ciel à plat. |
| `grande_aiguille` | 20 × 1,6 × 0,5 m | au gros bout, sur l'axe ; pointe vers **+Z** | Une aiguille d'horloge en laiton, droite, pointe en cœur ou en flèche. Le jeu peut l'allonger de 20 % : pas de détail rond au milieu. |

**Il n'appelle aucun ennemi.** La canne fait partie de `banquier.glb` : il ne la lâche jamais.

## Triangles et squelette
- `banquier.glb` : **9 000 triangles au plus**, porte et chapeau compris (il est seul à l'écran, mais c'est un téléphone). Objets : `piece` ≤ 150,
  `piece_geante` ≤ 400, `grande_aiguille` ≤ 400.
- **Squelette : le sien**, façon pantin comme le Garde de cuivre (chaque pièce est rigide et suit un seul os), **30 os au plus**. Pas celui du
  chevalier : ses proportions sont trop différentes. Os demandés par leur nom : `porte`, `chapeau`, `tete`, `torse`, `main.r`, `main.l`.
- Origine au sol entre les pieds, avant vers **+Z**, échelle 1. Rien sous le sol, sauf dans `Mort` (3 cm au plus).

## Ce que le jeu fait en code (rien à livrer)
L'aiguille qui avance, la couleur du coffre, l'onde dorée, la vapeur, les éclats du verre et de l'explosion, les cercles et l'abri bleu au sol, l'aiguille
géante qui tourne et passe au-dessus de la porte, la porte qui tombe et qui revient, un second cadran de lumière au sol autour de lui (visible
même quand il tourne le dos).

**Ordre conseillé** : 1. deux ou trois idées d'allure à choisir par la personne ; 2. le corps et la porte ; 3. `Repos`, `Marche`, `Coup_de_porte`,
`Leve_porte`, `Porte_brisee`, `Groggy` (assez pour un premier essai dans le jeu) ; 4. les autres animations ; 5. `banquier_objets.glb`.
