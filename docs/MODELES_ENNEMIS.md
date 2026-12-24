# Commande de modèles pour l'atelier 3D : les ennemis de l'Horlogerie et du Cirque (22/12/2026)

> ✅ **Tout est livré** : la commande n° 1 (l'Horlogerie et le Cirque), la n° 2 (la Veuve de minuit), et la n° 3 (les ennemis et les
> deux boss de l'Échiquier, dans le jeu depuis les étapes 525 à 527, le 24/12/2026).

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

# Commande n° 2 : le boss de l'Horlogerie, « La Veuve de minuit » (23/12/2026)

> Elle remplace « Le Banquier du temps » (**annulé** : ne plus le modéliser, ses 23 animations ne servent plus). Forme choisie par la personne
> sur `docs/croquis/boss_horlogerie_idees.jpg` (la n° 1). Le combat est **déjà programmé** (étapes 506 à 508), avec un corps provisoire fait
> de formes simples : il attend ce modèle.
>
> ✅ **Livrée et dans le jeu le 24/12/2026** (étape 516) : `modeles/creatures/veuve_minuit.glb`, 10 morceaux. **Commande terminée.**

## La fiche en bref (à lire en premier ; le détail est dessous)
| | |
|---|---|
| **Qui** | La Veuve de minuit, boss de l'Horlogerie : une **montre à gousset géante devenue araignée**, élégante et inquiétante. |
| **Allure** | Métal noir bleuté cerclé de laiton, 12 longues pattes qui sont des **aiguilles d'horloge**, 8 yeux de rubis, 2 crochets d'acier. |
| **Taille** | Environ 10 m de large pattes posées, 4 m de haut (le héros : 2 m). Le boîtier : ⌀ 4,9 m. |
| **Le plus important** | Le **cadran d'émail sur son dos**, à plat et bien dégagé : tout le combat se lit dessus. |
| **Son point faible** | Sous le cadran, un **sablier de rubis** couché dans le mécanisme. |
| **Animations** | **Aucune. Pas de squelette non plus** : le jeu fait bouger chaque morceau lui-même. |
| **Ce qu'il faut livrer** | **10 objets à part** dans un seul fichier, chacun avec son origine au bon endroit. |
| **Limites** | 9 000 triangles à l'écran (les pattes comptent 12 fois). |
| **Fichiers** | `veuve_minuit.glb`, `veuve_minuit_texture.png`, `FICHE.md`. |

**Les trois choses à ne pas rater** : le cadran bien plat et bien clair ; les pattes fines et pointues, qu'on compte d'un coup d'œil ; une
silhouette d'araignée **vue d'en haut** (la caméra est à 16 m, presque au-dessus).

## Qui elle est, et comment on la combat
Cachée au mur, elle ressemble à une simple horloge. Elle sonne minuit, ses pattes sortent, elle bondit. Une patte par heure.
- **L'aiguille de son dos pointe vers le héros** : la patte de cette heure va frapper là.
- **Le cadran fermé bloque tout**, mais chaque coup fait avancer l'heure. De 9 h à minuit, c'est le **quart rouge** : une attaque chargée ou
  spéciale fait sauter le cadran, et tout explose sur elle. À minuit, ses 12 pattes frappent ensemble.
- **Cadran ouvert**, on voit le mécanisme et le sablier de rubis : les coups y font plus mal.
- **En colère** (à la moitié de sa vie), ses yeux et le sablier flamboient, elle saute au plafond, et son ombre est un cadran.

## Les 10 objets (noms exacts, dans `veuve_minuit.glb`)
Chaque objet est **à la racine du fichier**, sans parent, sans animation. **L'avant du jeu est +Z** (le -Y de Blender) : la tête et « midi » sont
de ce côté. Le dessus est vers le haut.

**Cinq objets partagent la même origine : le milieu du boîtier.** Les dessiner **à plat** (c'est le jeu qui penche la montre de 28°).

| Objet | Taille | Place (par rapport au milieu du boîtier) | Ce que c'est |
|---|---|---|---|
| `corps` | ⌀ 4,9 m, 2,3 m d'épaisseur | de -1,75 m à +0,55 m de haut | Le boîtier noir, bombé dessous, cerclé de laiton cranté. À l'arrière : la charnière, puis le remontoir et son anneau (jusqu'à 4,4 m du milieu). Tout autour, **12 rotules** pour les pattes. Creux au-dessus. |
| `mecanisme` | ⌀ 4 m | de +0,26 à +0,6 m | Le fond du boîtier et 4 gros rouages. On ne le voit que cadran ouvert. |
| `sablier` | 2,4 m de long, ⌀ 1,3 m | centre à +0,8 m, couché vers l'avant | **Le point faible** : deux ampoules de rubis, deux **petits** bouts dorés (⌀ 0,9 m au plus : de tous les côtés, on voit du rouge). La chose la plus lumineuse du corps. Il doit rester à part. |
| `couvercle` | ⌀ 4,2 m, 0,35 m d'épaisseur | de +0,33 à **+0,70 m** | Dessus : l'émail ivoire (rayon 1,9 m). Dessous : du cuivre rayonnant, qu'on voit quand il se lève. Il s'ouvre autour de sa charnière, à **2,1 m derrière** et +0,4 m de haut (le jeu s'en charge). |
| `aiguille` | 2,5 m de long, pointe large de 1,1 m | posée à +0,8 m, pivot au milieu, **pointée sur midi** (+Z) | Une très grosse flèche noire : **ce qu'on doit lire en premier sur un téléphone**. Sa pointe passe sur la couronne, sans dépasser 1,76 m du centre. |

**Sur l'émail, laisser vide l'anneau entre 1,4 et 1,9 m du centre** : plat, à +0,70 m exactement. Le jeu y dessine les 12 repères, le quart rouge et
la couronne qui se remplit. Au milieu (0,6 m de rayon), un **sablier rouge** peint à même l'ivoire (pas de rond noir dessous : l'aiguille noire s'y perdrait), la marque de la veuve noire.

**Les cinq autres** ont chacun leur origine :

| Objet | Taille | Origine | Ce que c'est |
|---|---|---|---|
| `tete` | 2,1 × 1,6 × 1,9 m, crochets en plus | au milieu de la tête | Une boule noire à col de laiton (vers l'arrière), 2 crochets d'acier recourbés vers le bas. **Sans les yeux.** |
| `yeux` | 8 boules de 13 à 23 cm de rayon | la même que `tete` | Les 8 yeux de rubis, 4 de chaque côté, tournés vers l'avant **et vers le haut**, pour que la caméra les voie. À part : le jeu les fait briller. |
| `cuisse` | **2,3 m** de long, ⌀ 0,55 m au plus | à la hanche ; s'étend vers **+Z** | De la hanche au genou : une rotule de laiton à chaque bout, du métal noir un peu plus clair entre les deux. |
| `patte` | **4,1 m** de long, ⌀ 0,5 m au plus | au genou ; s'étend vers **+Z**, la pointe à 4,1 m | Du genou au sol : une **aiguille d'horloge** noire, un anneau de laiton aux deux tiers, la pointe en fer de lance d'acier. |
| `grande_aiguille` | 20 × 1,6 × 0,5 m | au centre du moyeu ; s'étend vers **+Z**, avec un petit talon de 1 m derrière | Une aiguille géante en laiton : un moyeu rond (⌀ 1,5 m) à tête de rubis, une longue lame, une pointe en flèche. Elle fait le tour de la salle, sur un axe planté dans le mécanisme. |

Le jeu dessine **12 fois** `cuisse` et `patte` : une seule de chaque suffit. Les longueurs 2,3 et 4,1 m doivent être **exactes** (il calcule le genou avec).

## Ce que le jeu fait en code (rien à livrer)
La marche des 12 pattes (chaque pied reste planté, elle enjambe les piliers), l'aiguille qui tourne, le cadran qui sonne, s'ouvre et saute, les 12 repères
et la couronne d'or, les yeux qui flamboient, la vapeur et les rouages qui jaillissent, l'entrée (l'horloge du mur), le saut au plafond, son ombre,
sa mort (les pattes se recroquevillent), la transparence quand elle cache le héros.

## Triangles et couleurs
| Objet | Triangles au plus | | Objet | Triangles au plus |
|---|---|---|---|---|
| `corps` | 1 800 | | `tete` | 700 |
| `mecanisme` | 900 | | `yeux` | 500 |
| `sablier` | 400 | | `cuisse` | 130 (× 12) |
| `couvercle` | 800 | | `patte` | 170 (× 12) |
| `aiguille` | 100 | | `grande_aiguille` | 400 |

- **Une seule matière**, avec la texture-palette de l'atelier (`veuve_minuit_texture.png`). Pas de lueur, pas de transparence : le jeu s'en charge.
- Le métal noir doit rester **bleuté et assez clair** (≈ `#3A3A52`) : le sol de l'Horlogerie est sombre, un vrai noir disparaît.
- Contour noir de 3 à 6 cm ajouté par le jeu : pas de détail plus fin que 8 cm.

**Ordre conseillé** : 1. deux ou trois idées d'allure à choisir par la personne ; 2. `corps`, `couvercle`, `aiguille`, `tete`, `yeux` ; 3. `cuisse` et `patte` ;
4. `mecanisme`, `sablier`, `grande_aiguille`. Pour juger une image : poser 12 pattes autour (hanches à 1,95 m du milieu et 2 m de haut, genoux à
3,5 m du milieu et 3,7 m de haut, pieds à 5,15 m), le boîtier à 2,75 m de haut penché de 28° vers la tête, la tête 2,15 m devant à 1,75 m de haut.

---

# Commande n° 3 : les ennemis et les deux boss de l'Échiquier (24/12/2026) : LIVRÉE

> Tout est **validé par la personne** (« Les ennemis pour le monde des échecs sont somptueux. Tout est top »). **Les croquis sont la référence** :
> `docs/croquis/echiquier_arene.jpg`, et leur script `docs/croquis/echiquier_arene.py`, écrit avec la `Piece` de l'atelier : chaque ennemi y est une
> fonction (`pion_gladiateur`, `tour_en_char`, `fou_augure`, `destrier`, `reine_imperatrice`, `roi_cesar`), les boss sont dans
> `docs/croquis/mondes_nouveaux.py` (`mains`, `gambit`). **Garder cette allure**, l'embellir et l'animer. Le jeu les montrera d'abord avec ces
> croquis, animés comme des marionnettes, en attendant les vrais modèles. **L'ordre des livraisons est libre.**

**Les règles communes** sont celles du haut de la page (un `.glb` par ennemi + sa texture, mètres, origine au sol, avant vers +Z, ≤ 6 000 triangles,
animations `Repos`, `Marche`, `Touche`, `Mort`, dire à quel moment le coup porte).

**Une armée blanche, une armée noire.** Deux ennemis et César existent **dans les deux couleurs** : un seul modèle, **deux textures**
(`<nom>_blanc_texture.png` et `<nom>_noir_texture.png`). Le blanc : ivoire chaud `#E6E1D4`, détails noirs, yeux blancs dans une fente noire. Le noir :
bleuté et **pas trop sombre** (`#333340` au moins, sinon il disparaît), détails clairs, **yeux dorés qui brillent**. On doit savoir en une seconde de
quel camp est un ennemi : c'est la règle du monde (« chacun son tour »).

## Les six ennemis
| Fichier | Taille (L × H × P) | Qui est-ce ? | Parties à part | Animations en plus |
|---|---|---|---|---|
| `pion_gladiateur.glb` **(2 couleurs)** | 1,6 × 2,1 × 1,3 m | Un **gladiateur** à tête de pion : casque rond à large bord, grille et crête, collerette de pion, torse nu, manche de plaques, pagne, jambières, **grand bouclier courbe** (scutum, un pion peint dessus) et glaive. | `bouclier` et `glaive` (le jeu cache le bouclier quand il est brisé) | `Glaive` (≈ 0,9 s, estoc), `Garde` (boucle : bien caché derrière le bouclier, il avance), `Saute_devant` (≈ 0,5 s : il **plonge devant un allié**, bouclier tendu), `Bloque` (≈ 0,3 s), `Brise` (≈ 0,8 s puis boucle : bouclier perdu, sonné), `Porte` (boucle : il marche, une litière sur l'épaule), `Releve` (≈ 1 s : il se relève d'entre les morts) |
| `tour_char.glb` **(2 couleurs)** | 2,9 × 3,7 × 4,8 m | Une **Tour d'échecs debout dans un char romain**, tirée par **deux Cavaliers d'échecs** posés sur leur socle, qui bondissent. Faux aux roues, bouclier à l'avant, étendard du camp. | `roue_gauche`, `roue_droite` (tournent), `cheval_gauche`, `cheval_droit` | `Marche` (les chevaux trottent), `Vise` (boucle ≈ 1 s : les chevaux grattent le sol, le char recule un peu), `Charge` (boucle rapide), `Choc` (≈ 0,5 s puis boucle : les chevaux sonnés, la tour penche) |
| `augure.glb` (blanc) | 1,6 × 2,9 × 1,1 m | Le **Fou, devin de l'arène** : un prêtre qui **flotte**, longue robe plissée, mitre fendue qui luit, bâton recourbé (lituus). | `Lueur` (la fente de la mitre, la boule, le bâton) | `Repos` et `Marche` (il flotte, la robe ondule), `Croix` (≈ 1,2 s : il lève le bâton et l'abat), `Oiseaux` (≈ 1 s : il ouvre les bras), `Releve_un_pion` (≈ 2 s, boucle : bâton tendu) |
| `destrier.glb` (noir) | 1 × 4,6 × 3,4 m (corps : 2,7 m de haut) | Le **Cavalier** : un **cheval de guerre entier** à tête de pièce d'échecs, housse en damier, chanfrein de fer, qui porte **l'étendard** de son camp. Personne dessus. | `etendard` (origine au pied de la hampe : il tombe et se plante au sol) | `Marche` (trot), `Galop` (boucle), `Ruade` (≈ 0,9 s : les deux pattes arrière), `Cabre` (≈ 0,8 s : il hennit, l'étendard brille), `Saut` (≈ 0,9 s : le saut du cavalier, en L), `Tombe` (≈ 0,6 s puis boucle : l'étendard perdu, sonné) |
| `imperatrice.glb` (noire) | 2,4 × 3,5 × 1,6 m | La **Reine** à la tribune de l'arène : elle flotte, robe en cloche, haute couronne à pointes et liseré d'or, sceptre-soleil. Elle fait le geste du **pouce**. Mini-boss. | `Lueur` (yeux, or de la couronne, sceptre) ; `lance` (1 m, une seule : le jeu en fait tourner huit derrière elle, tout seul) | `Lances` (≈ 1 s : le sceptre en avant), `Pouce_bas` (≈ 1,2 s : bras tendu, pouce levé puis **baissé**), `Pouce_haut` (≈ 1,5 s : sa grâce), `Epuisee` (≈ 0,5 s puis boucle : sans lances, tête basse) |
| `cesar.glb` **(2 couleurs)** | 1,4 × 3,8 × 1,7 m (litière comprise, 4,3 m de brancards) | Le **Roi**, laurier et croix, écharpe d'or, assis sur sa **litière**. Peureux et vexé. **Les deux porteurs ne sont pas dans le modèle** : ce sont deux `pion_gladiateur` (animation `Porte`, brancards à 1,3 m de haut, porteurs 1,45 m devant et derrière). | `litiere` (à part : elle tombe) | `Repos` et `Marche` (assis, il gigote, il montre du doigt), `Ordre` (≈ 1 s : il désigne le héros), `Chute` (≈ 0,8 s : la litière tombe), `Course` (boucle : à pied, robe relevée), `Mort` (≈ 1,5 s : il **se couche comme un Roi qu'on renverse**) |

## Le 1er boss : les Deux Mains (`deux_mains.glb`)
**Les mains des deux joueurs invisibles**, une blanche et une noire, énormes, gantées, qui jouent la partie… contre le héros. Elles flottent, sans bras.

- **Un seul modèle de main**, la **droite** (le jeu retourne l'autre), avec un squelette de main (poignet, 5 doigts à 3 os). **3,1 m de large, 6 m
  du poignet au bout des doigts**, ≤ 5 000 triangles. Gant de tissu, trois coutures sur le dos, poignet évasé à bord d'or.
- Deux textures : `deux_mains_blanc_texture.png`, `deux_mains_noir_texture.png`. Origine **au milieu de la paume**, les doigts vers +Z, le dos vers le haut.
- **Animations** : `Repos` (boucle : elle flotte, les doigts pianotent), `Saisit` (≈ 0,8 s : elle referme les doigts sur une pièce), `Tient` (boucle, la
  pièce au bout des doigts, sous la paume), `Abat` (≈ 0,4 s : elle plaque la pièce au sol), `Pichenette` (≈ 0,9 s : l'index se détend), `Pointe`
  (boucle : l'index tendu vers le héros), `Pouce_bas` (≈ 1,2 s puis boucle : poing fermé, pouce vers le sol), `Pouce_haut` (≈ 1 s), `Poing` (boucle), `Souleve`
  (boucle : les doigts sous le bord du plateau, elle force), `Touche`, `Sonnee` (boucle : à plat sur le dos, doigts mous), `Mort` (≈ 2 s : elle se
  recroqueville).
- Les **pièces géantes** qu'elles abattent (Tour, Fou, Dame, Pion, 4 à 5 m) sont celles du décor : rien à livrer.

## Le 2e boss : Gambit, la boîte affamée (`gambit.glb`)
**Une boîte d'échecs vivante** : un échiquier de voyage qui s'ouvre comme une gueule. Velours rouge dedans (**la seule couleur vive du monde**), des pions
blancs et noirs pour **dents**, deux yeux au fond de la gueule, une langue de velours, quatre pattes de lion en or. Au milieu, **le Roi blanc qu'elle a
avalé** : son point faible.

| Objet à part (nom exact) | Taille | Origine | Ce que c'est |
|---|---|---|---|
| `bas` | 7,6 × 1,1 × 3,9 m | au milieu de la charnière | La moitié du bas, ses dents, le velours. |
| `haut` | 7,6 × 1,1 × 3,9 m | au milieu de la charnière | La moitié du haut (l'échiquier est dessus quand elle est fermée), ses dents, les yeux. Le jeu l'ouvre en tournant autour de X. |
| `patte` | 1,4 × 1,3 × 1,5 m | à la hanche | Une patte de lion en or (le jeu en pose quatre). |
| `langue` | 1,2 m de large, 8 m de long | à la base | **Un os tous les 80 cm** : le jeu la fait claquer, attraper, avaler. |
| `roi_avale` | 1,3 × 2,3 × 1,3 m | au pied | Le Roi blanc, un cercle d'or autour de lui. |
| `yeux` | 2 × 1,7 m | comme `haut` | Les deux yeux, à part pour qu'ils brillent. |

**Aucune animation à faire** pour Gambit (comme la Veuve de minuit) : le jeu ouvre, ferme, fait bondir la boîte et bouge la langue. ≤ 9 000 triangles en tout.

## Les petites choses (`petites_echiquier.glb`, un objet à la racine par chose, origine au milieu)
| Objet | Taille | Ce que c'est |
|---|---|---|
| `oiseau` | 0,9 × 0,3 × 0,6 m | L'oiseau de papier blanc de l'Augure (ailes en deux objets enfants `aile_gauche`, `aile_droite` : le jeu les fait battre). |
| `lance_de_lumiere` | 0,2 × 0,2 × 1,7 m | Une lance de l'Impératrice, or pâle. |

## Ce que le jeu fait en code (rien à livrer)
Les cercles et bandes au sol, la croix de lumière, la colonne sous le pouce, les huit lances qui tournent, l'aura de l'étendard, la poussière des sabots,
les ombres des mains, le grand sablier qui dit à quel camp est le tour, les chutes et les projections.

**Ordre conseillé** : `pion_gladiateur` (on en voit partout, et il porte César), `tour_char`, `augure`, `destrier`, `imperatrice`, `cesar`, puis `deux_mains`,
puis `gambit`.
