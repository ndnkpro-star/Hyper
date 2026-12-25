# Commande pour l'atelier 3D : le double lancer de shurikens et le coup « Rush » (25/12/2026)

**LIVRÉE le 25/12/2026 et branchée dans le jeu (étape 567). Rien à refaire.** En plus, demandé par la personne à l'atelier : un nouveau
`Taijutsu_Poing_Canon` (le poing sauté) ; l'ancien geste s'appelle maintenant `Taijutsu_Poing_Final` (Poing final de la Rafale, Foo fighter).

Le jeu marche déjà sans cette commande : les deux coups jouent des animations de secours. Dès que ces 3 animations sont livrées sous ces noms, le
jeu les prend tout seul.

Référence donnée par la personne pour Rush : le **« spinning hook kick »** (coup de pied circulaire retourné du taekwondo et des jeux de combat).
S'en INSPIRER pour le geste ; ne rien recopier d'un autre jeu (ni modèle, ni costume, ni fichier).

**Règles** (les mêmes que d'habitude) : squelette du chevalier KayKit (« Rig »), animations seules, noms recopiés EXACTEMENT, gestes grands et
lisibles de loin (le héros est vu d'en haut, petit à l'écran). Le héros reste **sur place** : c'est le jeu qui le fait avancer, tourner vers sa
cible et décoller du sol.

## 1 · Arme de jet : `Jet_Double_Shuriken`

**Où** : un NOUVEAU fichier `modeles/animations/jet.glb` (cette arme n'a encore aucune animation à elle ; les suivantes iront dedans).

**Le coup** : deux shurikens explosifs lancés à 0,3 s d'intervalle. Le premier file droit sur l'ennemi et l'envoie en arrière ; le second part en
cloche, se plante derrière lui et le ramène. **Les deux gestes doivent se voir et être différents** : un lancer à plat, puis un lancer en cloche.

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Jet_Double_Shuriken` | 0,75 s | **1er lancer** : de profil, bras DROIT ramené contre l'épaule gauche, il le déplie d'un coup sec à l'horizontale, comme un frisbee (le shuriken part à hauteur de poitrine), le buste suit. **2e lancer** : dans le même élan, il finit de pivoter et le bras GAUCHE monte de derrière la hanche jusqu'au-dessus de la tête, paume vers le ciel : le shuriken part haut. Il finit bras gauche levé, genoux fléchis, puis revient en garde | bras armé à 8 %, **1er shuriken lâché à 19 %**, bras gauche en bas à 40 %, **2e shuriken lâché à 59 %**, pose tenue jusqu'à 72 %, garde à 100 % |

- Le jeu lâche les shurikens à ces deux instants précis : c'est ce qui compte le plus. S'ils changent, me le dire dans la fiche.
- Les mains : le shuriken tenu par le jeu est dans la main DROITE. La main gauche est vide (le jeu ne montre rien dedans).

## 2 · Taijutsu : `Taijutsu_Rush_Course` et `Taijutsu_Rush_Coup`

**Où** : dans le fichier déjà livré `modeles/animations/taijutsu.glb`, À CÔTÉ des autres (ne rien retirer). Mains vides.

**Le coup** : le héros fonce à toute vitesse sur l'ennemi (17 m/s, souvent sur un ennemi qui vole encore), puis enchaîne un coup de pied circulaire
retourné très puissant qui le jette à terre.

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Taijutsu_Rush_Course` | 0,34 s, **en boucle** (2 foulées : pied droit, pied gauche) | Course de sprinteur, très penché en avant (le buste à 40° environ), le menton bas, le regard devant ; les deux bras tendus en arrière, le long du corps ; grandes foulées rasantes, genoux hauts. Le bassin reste à la même hauteur (pas de sautillement) | pied droit au sol à 0 %, pied gauche au sol à 50 % ; la fin rejoint le début |
| `Taijutsu_Rush_Coup` | 0,53 s | Il plante le pied GAUCHE, **tourne le dos** à l'ennemi, la tête passe par-dessus l'épaule droite pour le regarder, puis la jambe DROITE se déplie et fauche à l'horizontale, à hauteur de tête, **talon en avant**, sur un tour complet (dans le sens des aiguilles d'une montre, vu de dessus). Le buste bascule du côté opposé pour faire contrepoids, les bras s'ouvrent. La jambe termine sa course de l'autre côté et se repose : il se reçoit de profil, genoux fléchis, en garde | dos à l'ennemi à 14 %, **le talon touche à 30 %** (la jambe est tendue, droit devant lui), la jambe finit son arc à 48 %, pied reposé à 65 %, garde à 100 % |

- **C'est l'animation qui fait le tour sur lui-même** cette fois (pas le jeu) : au début ET à la fin, il regarde devant lui.
- Il commence **penché en avant, en pleine course** : la première image doit pouvoir suivre n'importe quelle image de `Taijutsu_Rush_Course`.
- C'est très rapide (0,16 s entre le début et l'impact) : l'image qui compte est celle de l'impact, jambe complètement tendue, silhouette bien ouverte.
  L'exagérer. Le jeu fige l'image un court instant à ce moment-là.
- Le jeu le soulève de 0,35 m pendant le coup (plus haut si l'ennemi est en l'air) : le pied d'appui peut donc quitter le sol.

## À livrer
- `livraison/animations_jet/` : `jet.glb` (et son image de couleurs si le fichier en demande une) ;
- `livraison/animations_rush/` : le `taijutsu.glb` COMPLET.

Chaque dossier avec sa `FICHE.md` (durées réelles, instants réels, ce qui a changé) et des planches de contrôle : au moins 6 images par animation, de
profil ET vues de la caméra du jeu, avec l'image exacte de chaque lâcher et de l'impact.
