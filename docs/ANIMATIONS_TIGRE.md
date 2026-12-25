# Commande pour l'atelier 3D : la « Charge du tigre » du Taijutsu (25/12/2026)

> **Livrée et intégrée (étape 574)** : le geste « la gueule du tigre », et en plus un effet, le tigre bleu qui rugit (`tigre_rugit.glb`).

Le jeu marche déjà sans cette commande : le coup joue une animation de secours (`Taijutsu_Prise`, les deux bras tendus, le corps penché par le
jeu). Dès que l'animation est livrée sous ce nom, le jeu la prend tout seul.

**Règles** (les mêmes que d'habitude) : squelette du chevalier KayKit (« Rig »), animation seule, nom recopié EXACTEMENT, geste grand et lisible de
loin (le héros est vu d'en haut, petit à l'écran). Mains vides. Le héros reste **sur place** : c'est le jeu qui le fait avancer et tourner vers sa
cible.

## Taijutsu : `Taijutsu_Charge_Tigre`

**Où** : dans le fichier déjà livré `modeles/animations/taijutsu.glb`, À CÔTÉ des 27 autres (ne rien retirer).

**Le coup** : le héros fonce sur l'ennemi en courant très vite (la course est déjà faite : `Taijutsu_Rush_Course`), **glisse sur les 2 derniers
mètres** en freinant des deux pieds, puis frappe des **deux poings en même temps**. L'ennemi s'envole à 5 m.

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Taijutsu_Charge_Tigre` | 0,667 s | **La glissade** : en pleine course, il se laisse tomber très bas, assis sur ses jambes, le corps penché EN ARRIÈRE (il freine) ; jambe gauche tendue devant, talon au sol, jambe droite pliée sous lui ; les deux poings sont ramenés contre la hanche droite, le buste tourné, le regard sur l'ennemi. Il garde cette pose pendant toute la glissade, en se tassant un peu plus (il se charge comme un ressort). **Le coup** : il se détend d'un coup vers l'avant, les hanches passent devant, et les DEUX poings partent ensemble droit devant lui, à hauteur de poitrine, bras complètement tendus, dos bien droit, jambe arrière tendue (une grande fente). Il tient la pose un instant, puis revient en garde | pose de glissade atteinte à 10 %, le plus tassé à 34 %, **les deux poings touchent à 45 %** (bras tendus, droit devant), pose tenue jusqu'à 66 %, garde à 100 % |

- L'instant qui compte le plus est **45 %** : le jeu y fait partir l'ennemi. S'il change, me le dire dans la fiche.
- La première image doit pouvoir suivre n'importe quelle image de `Taijutsu_Rush_Course` (il arrive penché en avant, en pleine course).
- Pieds au sol tout le temps : le jeu dessine deux traces de freinage et de la poussière sous eux. Écart entre les deux pieds : environ 35 cm.
- La différence entre la pose de glissade (bas, en arrière, poings cachés) et la pose du coup (grande fente en avant, bras tendus) doit se voir d'un
  seul coup d'œil : l'exagérer. Le jeu fige l'image un court instant à l'impact.
- À ne pas confondre avec les autres coups de poing : `Taijutsu_Poing_Final` (un seul poing) et `Taijutsu_Poing_Canon` (un poing sauté).

## À livrer
`livraison/animations_tigre/` : le `taijutsu.glb` COMPLET (28 animations), avec sa `FICHE.md` (durée réelle, instants réels, ce qui a changé) et une
planche de contrôle : au moins 6 images, de profil ET vues de la caméra du jeu, avec l'image exacte de l'impact.
