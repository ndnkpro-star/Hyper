# Commande pour l'atelier 3D : les pylônes de l'Écho des Ruines (28/12/2026)

L'Écho des Ruines (boss du monde 1, un mage taillé dans la pierre) pose **3 pylônes** loin les uns des autres. Un **trait de runes** au sol relie chaque
pylône au boss. Quand le joueur brise un pylône (3 coups), le boss reçoit un **court-circuit** : son attaque s'arrête net.

Le jeu marche déjà sans cette commande : le pylône est fait de formes simples (un fût, une boule, deux yeux), les runes sont dessinées par le code, et le
court-circuit réutilise des éclairs. Chaque partie ci-dessous se livre et se branche **séparément**.

**Ce que la personne a demandé, mot pour mot** : « Entre les pylônes et l'écho de rune crée un tracer de rune (esthétique) lorsque le pylône est détruit
retire le trait correspondant. »

**Style** : celui des Ruines (pierre chaude, mousse, plein soleil) ; toon, arêtes franches, vu d'en haut et de loin sur un téléphone. La MAGIE de l'Écho est
**bleu pâle** : `#73D9FF`, cœur presque blanc `#E6FAFF`. Rien de violet (c'est la couleur du BREAK), rien de rouge ni d'orange (ce sont les zones de danger).

## 1. Le pylône : `modeles/creatures/pylone_echo.glb` (le plus important)

| | |
|---|---|
| Taille | **2,7 m** de haut, socle de 1,2 m de côté au plus. Origine au sol, au centre. Regarde vers +Z |
| Ce qu'on voit | Un pylône ancien qui tient par magie : un **socle** de pierre fendu, puis **3 tambours de colonne** cannelés qui FLOTTENT l'un au-dessus de l'autre, un peu de travers, et au sommet une **pierre gravée** (la même rune sur ses 4 faces). Entre les tambours, le cœur de lumière bleu pâle qu'on aperçoit |
| À éviter | Une statue à visage (c'est ce qu'il y a aujourd'hui), un obélisque lisse, trop de petits détails : on doit reconnaître un pylône à 20 m |
| Budget | Moins de **900 triangles**, 2 matières : `Pierre` et `Rune` (la lumière). Pas de squelette : des objets séparés et animés, comme les effets des sorts |
| Objets | `Socle`, `Tambour_1`, `Tambour_2`, `Tambour_3`, `Sommet`, `Coeur`, plus les `Eclat_1` à `Eclat_6` (cachés au repos, échelle 0) |

| Animation | Durée | Ce qui se passe |
|---|---|---|
| `Apparition` | 0,60 s | Le socle sort du sol, les tambours tombent un par un et s'arrêtent net avant de se toucher, le cœur s'allume à **70 %** |
| `Repos` (boucle) | 3,00 s | Les tambours tournent très lentement, chacun dans son sens, et montent et descendent de 4 cm |
| `Fissure_1` | 0,25 s | 1er coup : le tambour du haut se décale d'un coup et **reste de travers** ; le cœur vacille |
| `Fissure_2` | 0,25 s | 2e coup : le tambour du milieu aussi ; un morceau se détache ; le cœur clignote |
| `Detruit` | 0,80 s | 3e coup : le cœur se contracte puis éclate à **15 %**, les tambours s'écroulent, le sommet tombe et roule. Tout a disparu dans le sol à 100 % (sauf le socle, qui s'enfonce en dernier) |

## 2. Les runes du trait : `modeles/effets/runes_echo.png`

- Une bande de **8 runes** côte à côte, chacune dans une case carrée de 128 px : image de **1024 × 128 px**, blanc sur fond noir (le jeu la colore).
- Un alphabet inventé, cohérent avec la rune du sommet du pylône : 3 à 5 traits droits par rune, extrémités taillées en biseau, comme gravées au ciseau.
  Épaisseur d'un trait : 12 à 16 px (à l'écran, une rune fait environ 40 cm). Pas d'alphabet existant (ni nordique, ni autre).
- Le jeu les fait glisser lentement du pylône vers le boss, entre deux filets fins, et y fait courir une vague de lumière.

## 3. Le court-circuit : `modeles/effets/sorts/court_circuit.glb`

| | |
|---|---|
| Où | Sur le boss (2,7 m de haut), origine au sol sous lui |
| Ce qu'on voit | Trois **anneaux de runes** bleu pâle se referment sur lui comme un étau, se bloquent, puis se **brisent** en éclats ; des fissures de lumière rayonnent au sol (rayon 2 m) et s'éteignent |
| Animation | `Court_circuit`, **0,80 s** : anneaux grands ouverts à 0 %, serrés à **18 %**, ils tremblent jusqu'à 45 %, éclatent à **50 %**, plus rien à 100 % |
| Budget | Moins de 700 triangles, une seule matière lumineuse. Mêmes règles que les effets des sorts (objets à l'échelle 0 quand ils ne se voient pas) |

## 4. Le geste du boss : `Echo_Court_circuit` (0,80 s)

- Fichier d'animation seule, `modeles/animations/echo_ruines.glb`, squelette KayKit (« Rig »), le boss reste **sur place**.
- Foudroyé par sa propre magie : le corps se cambre d'un coup, bras écartés, tête en arrière (**12 %**), il tremble (jusqu'à 50 %), puis s'effondre à moitié
  sur son bâton, un genou presque à terre (70 %), et se redresse (100 %). Il tient un long bâton dans la main droite.

## À livrer
Un dossier `livraison/echo_ruines/` avec les fichiers prêts et une `FICHE.md` (durées réelles, instants, ce qui a changé). Planches de contrôle : le pylône
vu de la caméra du jeu, au milieu des Ruines, dans ses 5 états ; la bande des 8 runes en grand ET à la taille du jeu ; au moins 6 images par animation.
