# Commande pour l'atelier 3D : 3 coups et la spéciale « Lotus » du Taijutsu (25/12/2026)

**LIVRÉE le 25/12/2026 et branchée dans le jeu (étapes 557 et 558). Rien à refaire.**

Le jeu marche déjà sans cette commande : les coups jouent des animations de secours et des effets faits en code.
- **Partie 1, les 5 animations du héros** : dès qu'elles sont livrées sous ces noms, le jeu les prend tout seul.
- **Partie 2, les 4 effets** : facultatifs ; je les branche à la livraison.

Références données par la personne : le poing électrique de Kazuya Mishima (Tekken), l'uppercut sauté de Ryu (Street Fighter), les coups de pied
« en vélo » de Liu Kang (Mortal Kombat), et la « fleur du lotus » de Rock Lee (Naruto). S'en INSPIRER pour les gestes ; ne rien recopier (ni
modèle, ni costume, ni logo, ni fichier de ces jeux).

## Partie 1 : les animations

**Où** : dans le fichier déjà livré `modeles/animations/taijutsu.glb`, À CÔTÉ des 19 autres (ne rien retirer).

**Règles** (les mêmes que d'habitude) : squelette du chevalier KayKit (« Rig »), animations seules, noms recopiés EXACTEMENT, mains vides, gestes
grands et lisibles de loin. Le héros reste **sur place** : c'est le jeu qui le fait avancer, monter et retomber.

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Taijutsu_Poing_Eclair` | 0,48 s | Il plonge d'un pas en avant, très bas, le poing DROIT ramené à la hanche ; puis tout le corps se déplie d'un coup et le poing droit remonte devant lui jusqu'au-dessus de sa tête, bras presque tendu, épaule en avant. Il tient la pose un instant | plongée 0 à 25 %, **le poing touche à 40 %**, pose tenue jusqu'à 65 %, retour en garde |
| `Taijutsu_Dragon_Levant` | 1,00 s | Il s'accroupit, puis jaillit en tournant sur lui-même, le poing DROIT levé droit vers le ciel, l'autre bras collé au corps, un genou remonté, l'autre jambe tendue. **2 tours complets** autour de son axe vertical pendant la montée (de 10 à 45 %). Il retombe le poing encore levé et se reçoit genoux pliés | il quitte le sol à 10 %, **tout en haut à 40 %**, il touche le sol à 70 %, garde à 100 % |
| `Taijutsu_Bicyclette` | 0,40 s, **en boucle** | Couché en arrière dans le vide (le dos presque à plat, les hanches à la hauteur normale, la tête en arrière, les pieds vers l'AVANT), il donne des coups de pied l'un après l'autre en pédalant : jambe droite tendue pendant que la gauche se replie, puis l'inverse. Bras écartés pour l'équilibre | pied droit tendu à 25 %, pied gauche tendu à 75 % ; la fin rejoint le début |
| `Taijutsu_Lotus_Prise` | 0,40 s, **en boucle** | DEBOUT, corps bien droit et tendu, jambes serrées, pointes de pieds tendues ; ses deux bras sont refermés autour d'un ennemi collé devant lui (son torse est à 36 cm), la tête contre l'épaule de l'ennemi. Très peu de mouvement (il serre, il tremble d'effort) | la fin rejoint le début. **C'est le jeu qui le retourne la tête en bas et le fait tournoyer** avec l'ennemi |
| `Taijutsu_Lotus_Fin` | 0,50 s | Il lâche l'ennemi et se dégage en arrière : il se ramasse en boule, s'ouvre, se reçoit genoux pliés, une main au sol, et se redresse en garde. **C'est le jeu qui fait tourner le salto** | en boule 0 à 45 %, il s'ouvre 45 à 65 %, **pieds au sol à 70 %** |

## Partie 2 : les effets (facultatif)

**Règles** : celles de `docs/EFFETS_SORTS.md` (un `.glb` par effet, en mètres, face à +Z, origine au sol, animations nommées, tout invisible hors
animation (taille 0,001), pas de transparence, légère émission, peu de triangles). **Où** : `modeles/effets/sorts/`.

| Fichier | Ce qu'on voit | Animation |
|---|---|---|
| `poing_eclair.glb` | Un éclat électrique bleu qui explose au bout du poing : un cœur blanc, 5 ou 6 éclairs courts en zigzag tout autour (≈ 1,2 m de large). Origine = le CENTRE de l'éclat (pas le sol). Couleur `#3D8CFF` (bleu franc : un bleu pâle ne se voit pas sur l'herbe claire), cœur blanc | `Eclat`, 0,3 s |
| `dragon_levant.glb` | Un petit dragon de flammes dorées qui jaillit du sol et s'enroule en spirale autour du héros en montant (1,5 tour, ≈ 1,2 m de rayon, jusqu'à 3,2 m de haut), gueule ouverte vers le ciel, puis s'effile et disparaît. Fin, élégant (le dragon d'eau du Typhon mystique est la référence du jeu), pas une grosse bête. Couleur `#FFA940`, crête plus claire | `Montee`, 0,6 s |
| `lotus_tourbillon.glb` | Le tourbillon autour des deux corps qui tombent : 3 rubans de vent roses en spirale serrée et des pétales qui tournent avec eux (≈ 1,6 m de large, 2,4 m de haut), pointe vers le BAS. Origine = le bas de la pointe. Couleur `#FF80B8`, bords blancs | `Tourne`, 0,4 s **en boucle** |
| `lotus_impact.glb` | L'impact : une grande fleur de lotus de lumière s'ouvre à plat sur le sol (8 larges pétales pointus, puis 8 plus petits au-dessus), les bords filent jusqu'au bout de la zone, puis tout se referme. Faite pour **1 m de rayon** (le jeu l'agrandit à 4,5 m). En plus, un objet plat à part, `Trace` : des fissures en étoile, presque noires (le jeu les fait fondre) | `Impact`, 0,7 s |

## À livrer
Un dossier `livraison/animations_taijutsu_2/` (le `taijutsu.glb` complet) et, si les effets sont faits, un dossier `livraison/effets_taijutsu/`, chacun avec sa
`FICHE.md` (durées réelles, instants, ce qui a changé). Planches de contrôle : au moins 6 images par animation, de profil ET vues de la caméra du jeu.
