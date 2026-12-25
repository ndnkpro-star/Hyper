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
| **Après les étapes 563 à 565** : arme de jet, Shuriken explosif (nouveau), Toupie, Danse des ombres | Kunai explosif | **86 %** | 17 m |
| **Après les étapes 563 à 565** : Taijutsu, Retourné, **Rush**, Uppercut céleste | Lotus | **94 %** | 10 m |
| **Après les étapes 563 à 565** : Taijutsu, Poing-canon, **Rush**, Dragon levant | Lotus | **94 %** | 7 m |

Ce que ça disait avant l'étape 563 : le Taijutsu a déjà ses combos. L'arme de jet, non : aucun coup ne **rattrape** (le Shuriken explosif le fait
maintenant : il ramène l'ennemi), aucune spéciale ne **prolonge**, et la Toupie céleste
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

---

# Réinventer la recette (suite, 25/12/2026)

Demande : « comme en cuisine, cherche à réinventer la recette », par exemple 1er coup → spéciale → 2e et 3e coups → spéciale, le tout cohérent.
**Rien n'est codé.** « S » = la spéciale.

## Ce qui bloque aujourd'hui
1. **La spéciale remet le combo à zéro** (`CombatJoueur._lancer_speciale()` : `index_combo = 0`) : après elle, on refait toujours le 1er coup.
2. **La recharge** (4 à 20 s) : entre deux spéciales de l'exemple, il se passe 1,1 à 3,3 s.

## L'exemple, essayé (`-- --photos --reglages --combos --recettes`, les deux règles simulées dans l'essai seulement, deux tours)
| Enchaînement | Dégâts | Durée | Dégâts par seconde | Malmené |
|---|---|---|---|---|
| Aujourd'hui, Taijutsu : Uppercut, Retourné, Poing-canon, S (Poursuite) | 259 | 3,0 s | 86 | 95 % |
| Retourné → S (Poursuite) → Uppercut → Poing-canon → S | 391 | 4,8 s | 81 | 95 % |
| Retourné → S (Poursuite) → Dragon levant → Poing-canon → S | 411 | 5,7 s | 72 | 96 % |
| Uppercut → S (Lotus) → Retourné → Bicyclette → S | 605 | 10,5 s | 58 | 99 % |
| Poing éclair → S (Lotus) → Balayage → Dragon levant → S | 568 | 9,4 s | 60 | 98 % |
| Aujourd'hui, épée : Assaut aérien, Harpon, Vrille, S (Coup de grâce) | 366 | 4,9 s | 75 | 95 % |
| Fend-terre → S (Coup de grâce) → Assaut aérien → Harpon → S | 874 | 6,9 s | 127 | 91 % |
| Assaut aérien → S (Coup de grâce) → Harpon → Vrille → S | 846 | 7,2 s | 117 | 95 % |

Toutes les spéciales ont touché, et le 2e tour repart sans trou. Au Taijutsu, la force ne change pas. À l'épée, elle monte de plus de moitié : garder la
recharge du Coup de grâce. À savoir : un boss debout ne se soulève pas et ne se projette pas ; une spéciale de combo doit prévoir ce cas.

## Les règles proposées
- **Le combo se souvient** : après une spéciale, on continue au coup suivant.
- **Une spéciale peut avoir deux temps** : le 1er appui prépare, le 2e récolte ; la recharge part au 2e (comme la Marque de rappel aujourd'hui).
- **Ou bien les coups la rendent** : une spéciale légère revient dès qu'un coup projette ou soulève.

## Cinq recettes
1. **Préparer, puis récolter** : 1 → S → 2 → 3 → S (l'exemple de la personne).
   - **12. L'élastique** (spéciale, Taijutsu). S1 : un lien d'énergie accroche l'ennemi au héros. Chaque projection **l'étire**. S2 : il claque, l'ennemi
     **revient comme une balle** dans le poing du héros, et percute ceux qui sont sur son chemin. Plus il est loin, plus ça fait mal. Un boss ne bouge
     pas : c'est le héros qui est tiré vers lui. Combo : Uppercut céleste → S → Retourné acrobatique → Poing-canon → S (que des coups existants).
   - **13. L'ombre jumelle** (spéciale, arme de jet). S1 : une ombre du héros reste sur place ; elle **relance les mêmes coups** que lui, depuis sa place
     (tirs croisés). S2 : le héros et l'ombre **échangent leurs places** en tranchant tout ce qui est entre eux. Combo : Danse des ombres → S → Parchemin
     explosif → Shuriken explosif → S (que des coups existants).
   - Le **6. Fil du marionnettiste** peut aussi devenir une spéciale en deux temps : S1 accroche les fils, S2 fait tournoyer et lance.
2. **Le plat du jour** : même suite, mais la spéciale **change selon l'état de l'ennemi**.
   - **14. L'instinct** (spéciale, Taijutsu) : en l'air → plongeon (petit Lotus) ; projeté → téléportation derrière lui (Poursuite) ; à terre → pluie de
     poings (petit Foo fighter) ; debout → il est saisi et soulevé. Combo : Uppercut → S (plongeon) → Dragon levant → Retourné → S (poursuite).
3. **Le refrain** : 1 → S → 2 → S → 3 → S.
   - **15. Pas lunaire** (spéciale, Taijutsu) : le héros apparaît **de l'autre côté** de l'ennemi projeté. Chaque projection rend la spéciale : il joue au
     tennis tout seul. Combo : Retourné → S → Poing-canon → S → Renvoi (n° 9) → S.
4. **Le dessert en premier** : S → 1 → 2 → 3.
   - **16. Filet d'acier** (spéciale, arme de jet, contre les groupes) : un filet **rassemble** les ennemis devant lui et les soulève en un paquet ; les trois
     coups touchent tout le paquet, et le dernier le fait éclater.
5. **Laisser reposer** : 1 → 2 → (un silence d'une demi-seconde) → 3.
   - **17. Le silence** (règle, pour les deux armes) : le héros se met en garde, un éclat signale le bon moment ; le 3e coup devient une **version forte**.
     Arme de jet : pendant le silence, tout ce qui est planté explose, et l'ennemi est cueilli en l'air.

Conseil : la règle « le combo se souvient », puis **12** et **13**.
