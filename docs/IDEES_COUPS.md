# Idées de coups : arme de jet et Taijutsu

Demande du 25/12/2026 : retrouver, avec ces deux armes, ce que donne le combo de l'épée **Assaut aérien → Harpon de lame → Saut en vrille**
(le héros bouge, on comprend ce qu'il fait, l'ennemi est déplacé et malmené, une spéciale prolonge le tout). **Rien n'est codé : à choisir ensemble.**

## La recette du combo de l'épée
1. **Ouvrir** : on soulève ou on déplace l'ennemi. 2. **Rattraper** : on le rejoint, ou on le ramène. 3. **Conclure** : on l'envoie au sol ou au loin.
4. **Prolonger** : la spéciale a besoin de l'état où le 3e coup laisse l'ennemi, et le remet au départ du combo.

## Mesures (essai automatique `EssaiCombos`, un squelette seul, le bouton appuyé sans arrêt, deux tours de combo et la spéciale entre les deux)
« Malmené » = la part du temps où l'ennemi ne peut rien faire (en l'air, projeté, à terre).

| Combo | Prolongé par | Malmené | L'ennemi est déplacé de |
|---|---|---|---|
| Épée : Assaut aérien, Harpon de lame, Saut en vrille | Coup de grâce | 95 % | 30 m |
| Taijutsu de départ : Balayage, Retourné, Poing-canon | Poursuite lunaire | 81 % | 14 m |
| **A.** Retourné, Bicyclette, Dragon levant | Lotus | 96 % | 16 m |
| **B.** Poing-canon, Bicyclette, Retourné | Poursuite lunaire | 94 % | 21 m |
| **C.** Uppercut céleste, Retourné, Poing-canon | Poursuite lunaire | 95 % | 14 m |
| **D.** Retourné, Pied volant, Poing-canon | Poursuite lunaire | 92 % | 17 m |
| Arme de jet de départ : Deux shurikens, Trois kunai, Shuriken géant | Kunai explosif | 49 % | 6 m |
| Arme de jet, le meilleur trouvé : Parchemin, Toupie, Danse des ombres | Kunai explosif | 60 % | 4 m |

Ce que ça dit : le Taijutsu a déjà ses combos. L'arme de jet, non : aucun coup ne **rattrape**, aucune spéciale ne **prolonge**, et la Toupie céleste
ne met en l'air qu'au bout de ses 9 m (elle traverse l'ennemi visé sans l'arrêter).

## Arme de jet : idées (thème : le héros vole d'une lame à l'autre)
| N° | Coup | Rôle | Ce qu'il fait |
|---|---|---|---|
| 1 | **Pas de foudre** | ouvrir | Un kunai marqué file à 9 m. Dès qu'il touche, le héros **apparaît dessus** et donne un coup de pied vers le haut : l'ennemi monte de 1 m. |
| 2 | **Tremplin de l'ombre** | ouvrir / éloigner | Le héros **prend appui sur l'ennemi**, saute en arrière et lui lance 3 kunai pendant sa pirouette : l'ennemi est projeté à 5 m. |
| 3 | **Fil d'acier** | rattraper | Un kunai au bout d'un fil accroche le **dernier ennemi projeté** (8 m). Le héros tire : l'ennemi passe **par-dessus sa tête** et s'écrase derrière lui. |
| 4 | **Grand Fûma** | ouvrir / déplacer | Un shuriken géant **emporte** l'ennemi à 7 m, puis le **ramène** aux pieds du héros. |
| 5 | **Averse d'acier** | conclure | Le héros saute et fait pleuvoir des kunai : un ennemi en l'air est **cloué au sol** 1 s, les voisins sont touchés. |
| 6 | **Fil du marionnettiste** (spéciale) | prolonger | Des fils attrapent un ennemi en l'air, projeté ou à terre, le font **tournoyer autour du héros** (il percute les autres), puis le lancent à 6 m. |
| 7 | Retouche : **Toupie céleste** | rattraper | Elle **s'arrête sur le premier ennemi touché** (9 m au plus) et le tient en l'air 1 s. |

Combo conseillé : **1 → 2 → 3, prolongé par 6**.

## Taijutsu : idées
| N° | Coup | Rôle | Ce qu'il fait |
|---|---|---|---|
| 8 | **Percée du tigre** | ouvrir | Un coup d'épaule qui **emporte** l'ennemi sur 5 m, avec ceux qui sont derrière lui. Contre un mur : choc et Sonné. |
| 9 | **Renvoi** | rattraper | Le héros **dépasse le dernier ennemi projeté** et le renvoie d'où il vient, d'un coup de pied tournant. |
| 10 | **Talon-marteau** | conclure | Il monte à la hauteur de l'ennemi et l'**écrase au sol** du talon : petite onde de choc, l'ennemi rebondit de 1 m. |
| 11 | **Planchette** | ouvrir | Il attrape l'ennemi, roule sur le dos et le **catapulte derrière lui**, à 2 m de haut. |

Combo conseillé : **8 → 9 → 10, prolongé par le Lotus** (le rebond du Talon-marteau laisse l'ennemi en l'air).

## Animations
- **Taijutsu** : les animations des coups retirés le 25/12/2026 sont toujours dans le fichier et peuvent resservir : `Taijutsu_Paume` (8),
  `Taijutsu_Crochet_Tornade` (9), `Taijutsu_Salto` (10), `Taijutsu_Prise_Lancer` (11). Rien d'obligatoire à commander.
- **Arme de jet** : jouable tout de suite avec des gestes existants (`Taijutsu_Uppercut`, `Taijutsu_Pied_Volant`, `Epee_Harpon`, `Throw`). Des animations
  à elle seraient plus belles : à commander à l'atelier 3D une fois les coups choisis (à essayer d'abord : l'arme tenue en main change le geste).
