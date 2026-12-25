# Commande d'animations pour l'atelier 3D : le Taijutsu (20/12/2026)

> **Livrée et intégrée le 21/12/2026 (étape 422)** : `modeles/animations/taijutsu.glb` (17 animations : les 15
> ci-dessous + `Taijutsu_Pied` et `Taijutsu_Poing`, gestes de secours). Ce fichier reste comme trace de la commande.
> Suite (24/12/2026) : `docs/ANIMATIONS_EPEE.md` (l'épée et le Foo fighter, qui remplace la Prise de lutte).
> Suite (25/12/2026) : `docs/ANIMATIONS_TAIJUTSU_2.md` (Poing éclair, Dragon levant, Bicyclette, Lotus).
> Suite (25/12/2026) : `docs/ANIMATIONS_JET_RUSH.md` (double lancer de shurikens, Rush).
> Suite (25/12/2026) : `docs/ANIMATIONS_TIGRE.md` (Charge du tigre).

Le jeu attend **un seul fichier** : `res://modeles/animations/taijutsu.glb` (dans le jeu : `modeles/animations/taijutsu.glb`).
Il ne contient **que des animations** (pas besoin de maillage), faites sur le **squelette du chevalier KayKit**
(armature « Rig », les 41 os de `chevalier.glb` / `voleur_capuche.glb`, mêmes noms). Le jeu les ajoute à celles du
héros (toutes les tenues), grâce à `DescriptionModele.animations_en_plus`.

Règles du jeu pour une animation de coup :
- le **moment de l'impact** doit tomber à **40 % de la durée** de l'animation (`moment_du_coup` = 0,4) : le jeu
  accélère ou ralentit l'animation pour que ce moment tombe sur le coup ;
- le héros reste **sur place** dans l'animation (pas de déplacement de la racine) : c'est le jeu qui le fait avancer,
  bondir, reculer ou s'élever ;
- mains **vides** (le bouclier et l'épée sont cachés avec cette arme) ;
- les **noms** ci-dessous doivent être recopiés exactement (majuscules et tirets bas compris).

| Nom de l'animation | Coup | Ce que fait le héros | Durée environ |
|---|---|---|---|
| `Taijutsu_Double_Jab` | Double jab éclair (coup retiré à l'étape 564) | 2 jabs très rapides (gauche puis droit), le 2e en avançant | 0,4 s |
| `Taijutsu_Balayage` | Balayage lunaire | accroupi, jambe tendue qui balaie le sol sur un tour complet | 0,6 s |
| `Taijutsu_Paume` | Paume du dragon (coup retiré à l'étape 560) | paume ouverte poussée droit devant, jambes fléchies, puissante | 0,6 s |
| `Taijutsu_Uppercut` | Uppercut céleste | uppercut de bas en haut, le corps qui se déplie vers le ciel | 0,55 s |
| `Taijutsu_Poing_Canon` | Poing-canon (nouveau geste à l'étape 567, « le poing sauté » ; celui-ci s'appelle maintenant `Taijutsu_Poing_Final`) | recule le poing, puis direct en avant, bras tendu longtemps | 0,55 s |
| `Taijutsu_Crochet_Tornade` | Crochet-tornade (coup retiré à l'étape 560) | pivote sur lui-même, bras tendu en crochet (un tour) | 0,7 s |
| `Taijutsu_Salto` | Salto fouetté (coup retiré à l'étape 560) | salto ARRIÈRE, une jambe qui fouette vers le haut en passant | 0,65 s |
| `Taijutsu_Retourne` | Retourné acrobatique | « la retournette » : ciseau retourné comme au foot (bascule en arrière, frappe du pied au-dessus de la tête), puis retombe | 0,8 s |
| `Taijutsu_Pied_Volant` | Pied volant | coup de pied sauté, jambe tendue devant (en l'air pendant tout le coup) | 0,9 s |
| `Taijutsu_Ricochet` | Ricochet (coup retiré à l'étape 564) | en l'air, pieds joints qui frappent vers le bas puis repoussent (peut se répéter) | 1,1 s |
| `Taijutsu_Rafale` | Rafale (attaque chargée) | rafale de coups de poing alternés, sur place ; JOUÉE EN BOUCLE (doit boucler proprement) | 0,25 s par boucle |
| `Taijutsu_Marque` | Marque de rappel (1er appui) | pose deux doigts / la paume au sol, comme pour poser un sceau | 0,3 s |
| `Taijutsu_Rappel` | Marque de rappel (2e appui) | geste rapide (signe de main), le héros « disparaît » | 0,3 s |
| `Taijutsu_Prise` | Prise de lutte (saisie) | tend les deux bras et agrippe l'ennemi devant lui (garde la prise à la fin) | 0,7 s |
| `Taijutsu_Prise_Lancer` | Prise de lutte (lancer) | projette l'ennemi saisi par-dessus l'épaule / vers l'avant | 0,35 s |

Deux animations « génériques » servent aussi de secours (réglages `anim_coup_de_poing` et `anim_coup_de_pied` des fiches
`donnees/modeles/chevalier*.tres`) : un coup de poing simple et un coup de pied simple. Si l'atelier les fait (par exemple
`Taijutsu_Poing` et `Taijutsu_Pied`), il suffira de recopier ces noms dans les fiches.

Tant que `taijutsu.glb` n'existe pas, le jeu ne plante pas : chaque coup joue un geste de secours (coup de poing de
KayKit, lancer, estoc...).
