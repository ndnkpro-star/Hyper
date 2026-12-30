# Commande pour l'atelier 3D : la Ronde de glace de la Valseuse (30/12/2026)

La Valseuse de givre (boss du Glacier) a une nouvelle attaque : tous les 30 % de vie perdus, elle **patine un cercle**, la glace sort de terre derrière elle, et elle s'y
**enferme**. **Quatre danseuses miniatures** arrivent. Chaque danseuse vaincue fissure **un quart** du cercle ; la dernière le fait voler en éclats.

Le jeu marche déjà sans cette commande : la danseuse est la Valseuse en plus petit, et le cercle est fait de blocs et de cristaux simples dessinés par le code. Chaque partie se
livre et se branche **séparément**.

**Ce que la personne a demandé, mot pour mot** : « à chaque fois que le boss a perdu 30% de vie max il s'enferme dans un cercle de glace (qu'il aura patiné) puis invoque
4 danseuse miniature (ennemis) tuer les patineuse détruit le cercle de glace et le combat reprend »

**Style** : celui du Glacier ; toon, arêtes franches, vu d'en haut et de loin sur un téléphone. Glace **bleu pâle** `#B8E6FF`, cassures presque blanches `#F2FCFF`. Rien de rouge ni
d'orange (les zones de danger). Rien d'enfantin : une boîte à musique un peu inquiétante, pas un jouet.

## 1. La danseuse miniature : `modeles/creatures/danseuse_givre.glb` (le plus important)

| | |
|---|---|
| Taille | **1,3 m** de haut (le héros : environ 1,7 m). Origine au sol, au centre. Regarde vers +Z |
| Ce qu'on voit | Une figurine de **boîte à musique** en glace : une seule jambe terminée par une **pointe** qui glisse, un tutu de lames de glace, un visage lisse **sans traits**, des bras fins. Pas une petite humaine : un objet qui danse |
| À éviter | Un visage souriant, une robe de princesse, trop de petits détails : on doit la reconnaître à 20 m, et il y en a quatre à la fois |
| Budget | Moins de **1 200 triangles**, 1 matière (une 2e, lumineuse, pour le cœur dans la poitrine si besoin). Petit squelette, ou objets séparés et animés |

| Animation | Durée | Ce qui se passe |
|---|---|---|
| `Repos` (boucle) | 2,00 s | Elle tourne lentement sur sa pointe, les bras en couronne |
| `Glisse` (boucle) | 1,00 s | Elle avance penchée, une jambe tendue en arrière (elle va à 5,6 m/s) |
| `Elan` | 0,70 s | Elle s'arrête, se ramasse et tourne de plus en plus vite : on doit comprendre qu'elle va partir |
| `Glissade` | 0,50 s | Bras tendus, elle file droit devant en vrille (7,5 m ; le jeu la déplace, elle reste sur place) |
| `Touchee` | 0,50 s | Un choc : elle vacille sur sa pointe, un éclat se détache |
| `Mort` | 0,70 s | Elle se fige, se fend de haut en bas et tombe en morceaux |

## 2. Le rempart de glace : `modeles/effets/rempart_glace.glb`

| | |
|---|---|
| Taille | Un **quart de cercle** de **2,8 m** de rayon (le jeu en pose quatre), **1,7 m** de haut, 45 cm d'épaisseur. Origine au centre du cercle, au sol |
| Ce qu'on voit | Une vague de glace figée derrière les patins : des lames penchées vers l'extérieur, plus hautes par endroits, translucides. On doit **voir la Valseuse** par-dessus |
| Budget | Moins de **500 triangles** le quart, 1 matière |

| Animation | Durée | Ce qui se passe |
|---|---|---|
| `Pousse` | 0,33 s | Les lames sortent de terre l'une après l'autre, dans le sens où elle patine (de l'angle 0 vers 90°) |
| `Fissure` | 0,25 s | Le quart se fend, s'affaisse de moitié et **reste** ainsi, plus blanc |
| `Eclat` | 0,55 s | Il vole en éclats vers l'extérieur ; plus rien à 100 % |

## 3. Le geste de la Valseuse : `Valseuse_Boite_a_musique` (boucle, 2,00 s)

- Fichier d'animation seule, `modeles/animations/valseuse.glb`, squelette KayKit (« Rig »), elle reste **sur place** (le jeu la fait tourner).
- Enfermée, elle danse sans regarder personne : une jambe repliée, les bras en couronne au-dessus de la tête, le buste qui ondule à peine, comme portée par un mécanisme.

## À livrer
Un dossier `livraison/ronde_de_glace/` avec les fichiers prêts et une `FICHE.md` (durées réelles, instants, ce qui a changé). Planches de contrôle : les quatre danseuses autour du
héros vues de la caméra du jeu, dans le Glacier ; le cercle entier, puis avec 1, 2 et 3 quarts fissurés ; au moins 6 images par animation.
