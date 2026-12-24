# Commande d'animations pour l'atelier 3D : l'épée et le Foo fighter (24/12/2026)

**LIVRÉ le 24/12/2026 : les 7 animations de l'épée** (étape 540), plus le geste de l'Onde tranchante (`Epee_Onde_Tranchante`, étape 539).
**LIVRÉ aussi : `Taijutsu_Foo_Fighter`** (étape 546). Tout ce qui suit est donc fait.

**Facultatif, une 9e animation : `Epee_Traversee`** (étape 547 : le coup a changé). Durée 0,60 s, dans `modeles/animations/epee.glb`. Le héros plonge en
avant et fait UNE roulade complète (de 0 à 38 %), se relève genoux pliés, épée dans le dos, et tranche de bas en haut (**la lame passe à 40 %**), puis se
redresse. Il reste sur place : c'est le jeu qui le fait avancer. En attendant, le jeu fait tourner le modèle tout seul.

Huit animations du HÉROS à faire. En attendant, le jeu marche déjà : chaque coup joue une animation de secours.
Dès que les fichiers sont livrés sous ces noms, le jeu les prend tout seul (rien à programmer).

## Où les livrer
- Les 7 animations de l'épée : dans le fichier déjà livré `modeles/animations/epee.glb`, À CÔTÉ de celles qu'il contient
  (`Epee_Tourbillon`..., `Epee_Saut_Vrille`) : ne rien retirer.
- Celle du Foo fighter : dans `modeles/animations/taijutsu.glb`, à côté des 18 autres.

## Règles (les mêmes que pour le Taijutsu)
- Squelette du chevalier KayKit (« Rig »), animations seules, noms recopiés EXACTEMENT.
- Le héros reste **sur place** : c'est le jeu qui le fait bondir, courir et monter. Le corps, lui, bouge librement
  (il se penche, il tourne, il fait un salto autour de ses hanches).
- **L'instant du coup est à 40 % de la durée** (le jeu cale l'animation dessus). Les autres instants sont donnés dessous.
- L'épée est dans la main droite, le bouclier dans la gauche (épée) ; mains vides (Foo fighter).
- Références données par la personne : le coup sauté de Link (Zelda) pour le Coup bondissant. Les gestes sont grands et
  lisibles de loin : la caméra est haute, le héros mesure 2 cm à l'écran.

## Les 8 animations

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Epee_Coup_Bondissant` | 0,87 s | Il s'accroupit, bondit bras levés, l'épée tenue à deux mains au-dessus de la tête, et l'abat à la verticale en retombant genoux pliés | départ du sol 15 %, plus haut 27 %, **lame au sol 40 %** |
| `Epee_Croix` | 0,55 s | Deux grands coups croisés qui dessinent un X : du haut droit vers le bas gauche, puis du haut gauche vers le bas droit (le poignet se retourne entre les deux) | 1re entaille 15 %, **2e entaille 40 %** |
| `Epee_Demi_Lune` | 0,50 s | L'épée part du sol DEVANT lui, monte et passe au-dessus de sa tête en demi-cercle jusque dans son dos ; il se cambre | **la lame monte devant lui 30 à 40 %**, derrière la tête 60 % |
| `Epee_Harpon` | 0,88 s | Il LANCE son épée devant lui (bras tendu), tient la chaîne à deux mains, puis tire de tout son corps vers l'arrière. La lame lancée et la chaîne sont dessinées par le jeu (l'épée en main est cachée) | lancer 16 %, au bout de la chaîne 36 %, **il tire 40 à 64 %** |
| `Epee_Fend_Terre` | 1,40 s | Salto AVANT groupé, épée en main, puis il l'abat à deux mains dans le sol devant lui ; la lame reste plantée un instant, il l'arrache | salto 6 à 36 %, **lame dans le sol 40 %**, il l'arrache 70 % |
| `Epee_Assaut` | 0,98 s | Il fonce corps en avant, donne deux coups de pied vers le haut (droit puis gauche, le 2e plus haut), et finit par un grand revers d'épée horizontal en l'air | 1er pied 24 %, **2e pied 40 %**, épée 64 % |
| `Epee_Coup_De_Grace` | 1,40 s | Il saute, retourne l'épée pointe vers le bas tenue à deux mains au-dessus de la tête, et retombe À GENOUX en la plantant dans l'ennemi couché ; il appuie, puis se relève en l'arrachant | épée retournée 20 %, **plantée 40 %**, il se relève 70 % |
| `Taijutsu_Foo_Fighter` | 3,00 s | Voir dessous | |

### `Taijutsu_Foo_Fighter` (3,00 s, la seule où 40 % ne compte pas : le jeu la joue du début à la fin)
L'ennemi est couché par terre juste DEVANT ses pieds : tous les coups vont vers le bas, à 60 cm devant lui.
- 0,00 à 0,36 s : il attrape l'ennemi à deux mains et le couche en se penchant (un genou plié).
- 0,36 à 1,55 s : 17 coups de poing vers le bas, un toutes les 0,07 s, droite et gauche à tour de rôle. Le torse suit.
- 1,55 à 1,78 s : il arme le bras droit ; **1,78 s : 1er gros coup**.
- 1,78 à 2,14 s : il arme le bras gauche, plus loin en arrière ; **2,14 s : 2e gros coup**, tout le corps tombe avec.
- 2,14 à 2,44 s : il se redresse et joint les deux poings au-dessus de la tête.
- 2,44 à 2,86 s : le jeu le fait sauter ; il se cambre, puis **2,86 s : les deux poings au sol**, à genoux.
- 2,86 à 3,00 s : il reste là, tête baissée.
