# Idées de nouveaux mondes (demande du 22/12/2026)

La personne veut **2 nouveaux mondes**. **Choisis et construits (étapes 460 à 467)** : l'Horlogerie (2) et le Cirque des
cauchemars (5), sans boss ni portail pour l'instant ; leurs règles exactes sont dans `docs/DESIGN.md`. Les 3 autres thèmes, et les
ennemis et boss décrits plus bas qui ne sont pas dans le jeu, restent des idées.
Chaque monde suit le modèle des autres : une règle de décor, 4 ou 5 ennemis, 1 mini-boss, 2 boss de monde (un seul par partie).
« Repris de » = ce qui existe déjà dans le jeu et qu'on réutilise.

## 1. La Citadelle des orages (vent et foudre)
**Ambiance** : îles de pierre blanche et or au-dessus des nuages, ponts brisés, ciel d'orage, éclairs au loin.
**La règle du monde : le vide.** Certains bords de salle n'ont pas de mur. Un ennemi projeté dans le vide est vaincu d'un coup.
Si le héros tombe, il perd 15 % de ses PV et revient au bord.

| Ennemi | Sa mécanique | Comment le battre | Repris de |
|---|---|---|---|
| **Harpie** | Vole trop haut pour l'épée, puis plonge en ligne droite (ligne annoncée). | L'esquiver : elle reste plantée au sol 1,5 s. | Ruée du loup, `en_l_air` |
| **Porte-foudre** | Plante sa lance : la foudre tombe dessus toutes les 4 s, en cercle. | Frapper la lance : l'éclair suivant part vers les ennemis. | Paratonnerre |
| **Joufflu** (nuage) | Souffle fort : pousse le héros vers le vide et renvoie ses tirs. | L'approcher par le côté, ou rouler au moment du souffle. | Attaques de poussée, Bourrasque |
| **Sentinelles jumelles** | Un arc électrique les relie et balaie la salle. Si une seule meurt, l'autre la relève après 5 s. | Vaincre les deux presque en même temps. | Lien d'amour, Réaction en chaîne |
| **Golem aimanté** | Change de pôle : bleu, il attire le héros et les tirs ; rouge, il les repousse. | L'attaquer en bleu, se servir du rouge pour lui échapper. | Aspiration |

- **Mini-boss, le Griffon** : attrape le héros, s'envole et le lâche ; le frapper 5 fois en l'air le fait lâcher plus tôt.
- **Boss A, le Dragon de l'orage** : tourne autour de l'île et souffle en ligne ; quand il se pose, ses ailes chargées de foudre se
  brisent une par une (sans ailes, il ne vole plus).
- **Boss B, le Juge des nuées** : il prononce une **interdiction** de 5 s (« Ne roule pas », « Ne lance pas de sort », « Ne frappe pas »).
  Désobéir = foudre sur la tête. Lui faire manquer sa sentence le laisse étourdi.

## 2. L'Horlogerie (le temps)
**Ambiance** : ville de cuivre, engrenages géants, tuyaux, cadrans lumineux, vapeur.
**La règle du monde : les engrenages.** Des tapis roulants et de grandes roues au sol déplacent tout ce qui est dessus (héros,
ennemis, tirs). Un coup d'éclair en inverse le sens.

| Ennemi | Sa mécanique | Comment le battre | Repris de |
|---|---|---|---|
| **Soldat à clé** | Très rapide, mais son ressort se vide en 6 s : il s'arrête et reçoit 2 fois plus de dégâts. | Survivre, puis frapper ; viser le Remonteur d'abord. | Statut `groggy` |
| **Remonteur** | Court derrière les automates pour remonter leur clé ; ne combat pas. | Le vaincre en premier. | Archer qui fuit |
| **Coucou** | Caché dans une horloge du mur ; il sort tirer à heure fixe. | Frapper l'horloge juste quand il sort. | Archer, statue d'écho |
| **Souris-bombe** | Court vers le héros en faisant tic-tac, explose après 3 s. | La projeter sur les autres ennemis. | Squelette calciné, projection |
| **Rembobineur** | Une fois par combat, revient où il était il y a 3 s, avec les PV d'alors. | L'étourdir, ou le vaincre d'un gros coup. | Écho des Ruines |

- **Mini-boss, le Casse-Noisette** : sa mâchoire avale les tirs du héros et les recrache ; un coup chargé la coince ouverte.
- **Boss A, le Grand Horloger** : l'arène est un cadran. Les aiguilles balaient le sol (il faut rouler au travers) et l'heure
  annoncée allume les seules cases sûres.
- **Boss B, ton Reflet d'hier** : il porte ta tenue et **rejoue tes propres coups** des 5 dernières secondes. Plus tu attaques
  fort, plus il est dangereux : il faut lui faire « enregistrer » des gestes faciles à esquiver.

## 3. Les Abysses (eau)
**Ambiance** : cité engloutie, coraux lumineux, bulles, rayons de lumière, statues couvertes d'algues.
**La règle du monde : les courants.** Des bandes d'eau au sol poussent tout dans leur sens, et changent de sens toutes les 15 s.

| Ennemi | Sa mécanique | Comment le battre | Repris de |
|---|---|---|---|
| **Méduse** | Chaque coup reçu la charge ; elle lâche ensuite un anneau électrique (plus grand si on est Mouillé). | La frapper puis s'écarter, ou la projeter sur les autres. | Squelette calciné, Charge de foudre |
| **Bernard-l'ermite** | Sa coquille arrête tout sauf un coup chargé ou spécial. Cassée, il court en chercher une autre. | Casser les coquilles vides posées dans la salle. | Porte-dalle |
| **Murène** | Nage sous le sol (ombre), surgit en ligne et traîne le héros. | Se placer devant un mur : elle s'y assomme. | Serpent des braises, prise de la Ruée d'orage |
| **Poisson-globe** | Souffle des bulles qui enferment le héros en l'air 1,5 s. | Renvoyer la bulle : elle enferme un ennemi. | `en_l_air`, renvoi du disque |
| **Sirène** | Son chant attire le héros vers elle et protège les ennemis proches. | N'importe quel coup coupe son chant. | Aspiration, Lien d'amour |

- **Mini-boss, le Crabe-forteresse** : marche de côté ; ses deux pinces ont leurs propres PV ; sans pinces, il se retourne sur le dos.
- **Boss A, le Kraken** : au bord de la salle ; 6 tentacles frappent en ligne. En couper 3 fait descendre sa tête. Son encre plonge la
  salle dans le noir.
- **Boss B, la Reine des marées** : la mer monte et descend. Marée haute : on est lent mais ses vagues portent plus loin nos sorts d'eau ;
  marée basse : les flaques conduisent la foudre (la sienne et la nôtre).

## 4. La Forêt ensorcelée (nature)
**Ambiance** : nuit turquoise et rose, champignons géants lumineux, lianes, lucioles, brume.
**La règle du monde : les champignons.** Les gros font rebondir (le héros saute par-dessus les attaques), les petits lâchent des spores.
Le feu brûle les ronces et ouvre des passages.

| Ennemi | Sa mécanique | Comment le battre | Repris de |
|---|---|---|---|
| **Sporin** | En mourant, il laisse un nuage qui soigne les ennemis. | Le brûler : ses spores explosent à la place. | Zones d'élément |
| **Ronce-mère** | Plantée ; ses lianes attrapent le héros et le tirent vers elle. | Trancher la liane pendant qu'elle tire. | Entravé, Aspiration |
| **Dryade** | Soigne les autres par des racines visibles au sol. | Couper la racine d'un coup : elle est étourdie. | Lien d'amour |
| **Tisseuse** | Ses toiles ralentissent ; elle court dessus très vite. | Le feu brûle les toiles, la foudre court le long. | Verglas, Réaction en chaîne |
| **Mimique** | Se cache en faux coffre ou faux buisson. | Il bouge un peu : le frapper avant qu'il morde. | Coffres |

- **Mini-boss, l'Ours moussu** : mange les champignons pour se soigner ; l'en empêcher, ou lui en faire manger un empoisonné.
- **Boss A, le Vieux Chêne** : planté au milieu, il traverse les **4 saisons** : printemps (racines), été (ronces en feu), automne (pluie de
  feuilles tranchantes), hiver (branches de glace). Chaque saison a sa faiblesse.
- **Boss B, le Renard aux neuf queues** : chaque queue **copie un élément** que le héros utilise, et y résiste. Il faut varier ses attaques, et
  couper les queues.

## 5. Le Cirque des cauchemars (illusions)
**Ambiance** : chapiteau rouge et or dans la nuit, guirlandes, miroirs déformants, rideaux.
**La règle du monde : les projecteurs.** Dans la lumière, tout le monde frappe 30 % plus fort (le héros comme les ennemis). (Changée à l'étape 476 : voir DESIGN.md.)

| Ennemi | Sa mécanique | Comment le battre | Repris de |
|---|---|---|---|
| **Jongleur** | Ses balles rebondissent sur les murs. | Renvoyer une balle le fait trébucher. | Disque à ricochets |
| **Marionnettiste** | Dirige 3 pantins qui ne meurent jamais. | Couper ses fils, ou le vaincre lui. | Nécromancien |
| **Illusionniste** | Se dédouble en 3 ; seul le vrai a une ombre. | Regarder le sol. | Substitution |
| **Homme-canon** | Se tire lui-même à travers la salle et rebondit. | L'esquiver près d'un mur : il s'assomme. | Phoque-bélier |

- **Mini-boss, le Dompteur** : fouette ses fauves pour les énerver ; un fauve projeté sur lui se retourne contre lui.
- **Boss A, Monsieur Loyal** : fait tourner une roue (celle de la Loterie) : chaque case change les règles pour 15 s.
- **Boss B, le Montreur d'ombres** : combat dans le noir ; on ne voit que son ombre, agrandie, sur les murs.

## Où les placer ?
- **A. À la suite** : la partie passe de 4 à 6 mondes (environ une fois et demie plus longue).
- **B. En échange** : la partie garde 4 mondes, et certains sont tirés au sort entre deux (ex. monde 2 = Glacier **ou** le nouveau). Même durée, plus de
  variété. *(conseillé)*

## Conseil
**La Citadelle des orages** et **l'Horlogerie** : ce sont celles qui changent le plus la façon de jouer (jeter les ennemis dans le vide ; le boss
qui rejoue tes coups), qui réutilisent le plus de choses déjà faites, et dont les couleurs ne ressemblent à aucun des 4 mondes actuels.

## Les mécaniques d'ennemis proposées, et le choix (22/12/2026)
Liste de 27 mécaniques proposée pour l'Horlogerie et le Cirque ; **la personne a gardé : 1, 2, 3, 13, 15, 18, 19, 25**. Et : « J'adore
la mécanique d'être *remonté* : la moitié au moins des ennemis du monde de l'horloge auront cette mécanique ; certains ne seront
vulnérables qu'une fois qu'ils devront être remontés, d'autres ne seront qu'affaiblis dans ce cas ».

| N° | Mécanique | Gardée |
|---|---|---|
| 1 | Ressort : très rapide, puis s'arrête (Soldat à clé) | **oui** |
| 2 | Remontage : court remonter les autres (Remonteur) | **oui** |
| 3 | Horaire fixe : sort tirer à heure fixe (Coucou) | **oui** |
| 4 | Bombe à retardement (Souris-bombe) | non |
| 5 | Retour en arrière (Rembobineur) | non |
| 6 | Patate chaude (bombe collée au héros, à refiler) | non |
| 7 | Poupée gigogne (3 tailles) | non |
| 8 | Métronome (accélère les autres) | non |
| 9 | Rouille (eau ralentit, foudre surcharge) | non |
| 10 | Aimant (attire le héros, dévie ses tirs) | non |
| 11 | Balles rebondissantes (Jongleur) | non |
| 12 | Marionnettes (Marionnettiste) | non |
| 13 | Vrai ou faux (Illusionniste) | **oui** |
| 14 | Boulet humain (Homme-canon) | non |
| 15 | Échasses (3 coups dans les jambes le font tomber) | **oui** |
| 16 | Boîte à surprise (faux cadeau) | non |
| 17 | Trapéziste (touchable au plus bas) | non |
| 18 | Imitateur (recopie le dernier sort du héros) | **oui** |
| 19 | Lanceur de couteaux (silhouette au sol) | **oui** |
| 20 | Lien (deux ennemis enchaînés) | non |
| 21 | Voleur (vole l'or et s'enfuit) | non |
| 22 | Garde du corps | non |
| 23 | Grappin (la roulade casse la corde) | non |
| 24 | Parasite (la roulade le décroche) | non |
| 25 | Fusion (deux ennemis n'en font plus qu'un) | **oui** |
| 26 | Meute peureuse | non |
| 27 | Pondeur (des œufs) | non |

Les « non » restent des idées pour d'autres mondes.

## Le boss de l'Horlogerie : idées autour du bouclier (23/12/2026)
Demande de la personne : « Je souhaite que le boss possède la fonctionnalité "bouclier" ou qu'il joue avec ». **Choisi par la
personne le 23/12/2026 : le n° 3, le Banquier du temps, avec les pièces 5 et 9**, puis **remplacé le même jour par la Veuve de minuit**, qui garde ses
règles (voir `docs/DESIGN.md`). Règle gardée partout : seule une attaque chargée ou spéciale agit sur le bouclier (comme pour le Planétaire).

| N° | Boss | Son bouclier |
|---|---|---|
| 1 | **Le Général Tic-Tac** | **Un seul bouclier pour deux.** Une chargée ou une spéciale le lui arrache : il tombe, les tapis l'emportent (la foudre les inverse), et le premier qui le touche le prend. Avec lui, le héros est protégé de 3 coups, et sa chargée le lance sur le boss. Le Général le lance aussi (ricochets) : il est alors sans défense. Colère : debout dessus, il fonce comme une toupie, 3 rebonds puis le tournis. |
| 2 | **Le Grand Horloger** | **Trois anneaux, trois pouvoirs** (rouages, aiguille qui balaie, rappel d'automates). Chaque chargée ou spéciale brise l'anneau de devant : ils tournent, on choisit lequel. Plus d'anneau : à terre 5 s. Colère : un anneau se reforme toutes les 8 s. |
| 3 | **Le Banquier du temps** | **Il met les coups en banque.** Les dégâts bloqués s'additionnent sur le bouclier. Plein, il rend tout en une onde. Brisé dans le dernier quart (rouge), il explose sur lui, × 2. Colère : il se remplit tout seul. |
| 4 | **Les jumeaux Tic et Tac** | **Il passe de l'un à l'autre** toutes les 6 s ; seul celui qui ne l'a pas peut être blessé. Rouler entre eux pendant la passe = le voler 5 s. Une seule barre de vie. Colère : passes plus rapides, et fausses passes. |

Pièces à ajouter à n'importe lequel :

| N° | Pièce |
|---|---|
| 5 | **Contre parfait** : une chargée pile quand il lève le bouclier : Groggy deux fois plus long. |
| 6 | **Bouclier-miroir** : il renvoie les tirs et les sorts. |
| 7 | **La clé dans le dos** : son bouclier marche au ressort ; frapper la clé, derrière lui, le vide plus vite. |
| 8 | **Il protège ses soldats** : il canalise un bouclier pour ses automates ; l'interrompre lui fait perdre le sien. |
| 9 | **La grande aiguille** : elle balaie toute la salle ; le seul abri est derrière son bouclier, donc près de lui. |
| 10 | **La bulle** : il enferme le héros dans son bouclier ; on roule comme une boule, à lancer contre lui. |
| 11 | **Les éclats** : le bouclier brisé laisse 3 morceaux ; chacun protège d'un coup. |
| 12 | **Midi sonne** : 12 coups de cloche, 12 ondes à esquiver ; au 12e, son bouclier tombe 4 s. |

Conseil de Claude : le n° 1 avec les pièces 9 et 10.

**Pour chaque nouveau boss, une fois ses mécaniques décidées** (demande de la personne, 23/12/2026) : écrire la commande pour l'atelier 3D dans
`docs/MODELES_ENNEMIS.md`, avec :
- son nom, son rôle, et sa taille en mètres ;
- la liste de ses attaques : ce que le joueur voit, à quelle distance elles touchent, combien de temps il a pour réagir ;
- le nom exact de chaque animation, sa durée, le moment où le coup part, et si elle tourne en boucle ;
- ses phases : ce qui change sur son corps quand il perd de la vie (pièce qui casse, partie qui s'allume...) ;
- son point faible, s'il en a un ;
- les objets à part : armes, projectiles, ennemis qu'il appelle ;
- le nombre maximum de triangles et le squelette à utiliser.

### Du Banquier du temps à la Veuve de minuit (23/12/2026)
Le Banquier (un automate géant dont le bouclier était la porte de son ventre-coffre) a été programmé puis **remplacé** : la personne trouvait les boss trop
« humanoïdes ». La Veuve garde ses règles (la banque, le quart rouge, le contre parfait, la Grande aiguille) et les met sur son dos. **Ses idées en
réserve** pour un autre personnage : le chapeau qui tombe pendant la colère, les pièces géantes qui pleuvent, l'ennemi qui plante sa porte pour s'abriter.

## Deux nouveaux mondes : l'Échiquier et un univers connu (demande du 24/12/2026)
« Un monde sur la thématique des échecs, noir et blanc, avec comme ennemis des pièces d'échecs » ; pour le second, « un univers déjà
existant », intéressant à dessiner et par ses ennemis. **Propositions : rien n'est encore choisi ni codé.** Croquis :
`docs/croquis/mondes_nouveaux_idees.jpg` (script `mondes_nouveaux.py`). Les chiffres sont des points de départ.

### L'Échiquier
**Ambiance (refaite le 24/12/2026 d'après la personne : « quelque chose de plus classique », « la structure du monde 1 (les ruines) », « une
statue géante du cavalier », « des pièces renversées », « un échiquier géant », « un fou noir géant cassé en 2 »)** : des ruines en plein
air où une partie géante s'est jouée il y a très longtemps. Croquis : `docs/croquis/echiquier_ruines.jpg` (script `echiquier_ruines.py`).
La première version (damier suspendu dans le noir) est abandonnée. Même construction que les Ruines (`ConstructeurPleinAir`) :
- le pavé du milieu = un grand échiquier usé, des trous où l'herbe pousse ; remparts en blocs noirs et blancs, plus ou moins tombés ;
- obstacles = pièces renversées ou cassées (pion couché, tour et dame brisées) ;
- repères du fond, un par salle : **le Cavalier géant** (statue de l'arrivée), **le Fou noir cassé en deux**, **l'échiquier brisé** (12 m, planté
  de travers), **le Roi renversé**, **la Tour en ruine**. En idées, sans croquis : les pièces prises (rangée au bord), la pendule
  arrêtée, la main de pierre qui tient un pion (elle annonce les Deux Mains) ;
- horizon : des silhouettes de pièces à la place des montagnes.
**Couleurs, à choisir** : tout en noir et blanc, herbe et arbres compris (conseil), ou avec de la verdure (plus proche du monde 1).
Les cases visées par une attaque deviennent rouges et suivent les vrais déplacements des échecs.
**La règle du monde : chacun son tour.** Toutes les 8 s, on change de camp. Les pièces du camp qui joue bougent et frappent ;
les autres dorment (figées, yeux éteints, 30 % de dégâts reçus en plus).

| Pièce | Sa mécanique | Comment la battre | Repris de |
|---|---|---|---|
| **Pion** | Avance en rang ; ses 2 lames ne frappent qu'en diagonale. S'il traverse la salle : promu en petite Dame. | Rester pile en face de lui. | Soldat à clé |
| **Tour** | Fonce sur toute une ligne ou une colonne, écrase même ses alliés. | Mettre d'autres pièces sur sa route ; un mur l'assomme. | Phoque-bélier, charge du Roi des cendres |
| **Fou** | Glisse en diagonale, lance une croix de lames ; ne touche que les cases de sa couleur. | Se tenir sur une case de l'autre couleur. | Disque de l'Écho |
| **Cavalier** | Saute en L par-dessus murs et pièces (L dessiné au sol). | Quitter la case d'arrivée : il reste planté 1 s. | `FrappeAuSol`, Envol |
| **Roi** | Ne se bat pas, fuit une case à la fois ; échange une fois sa place avec une Tour (roque). | Vaincu = échec et mat : sa couleur s'écroule, Groggy 4 s. | Âme sœur (échange), Groggy |

**Mini-boss, la Dame** : huit lames dans les huit directions ; près d'elle, les seules cases sûres sont celles du saut du Cavalier.
**Boss A, Gambit, la boîte affamée** (conseil) : la boîte de rangement vivante. Fermée = protégée, elle bondit ; ouverte, elle avale
et recrache les pièces de la salle ; point faible = le Roi avalé, au fond de sa gueule. Colère : la moitié de la salle se referme
comme un livre.
**Boss B, les Deux Mains** (conseil) : les mains des joueurs invisibles, une blanche et une noire, chacune son tour ; elles abattent des
pièces géantes et donnent des pichenettes (poussée). Une main qui tient une pièce est protégée (chargée ou spéciale pour la casser).
Colère : elles soulèvent le plateau, tout glisse.
**En réserve, l'Hydre des cavaliers** : trois têtes de cheval qui frappent en L ; il faut assommer les trois à la suite.

### Le second monde : quatre univers connus
1. **La Nuit des yokai** (conseil : le plus coloré après le noir et blanc, et ses ennemis réagissent aux éléments). Règle « les objets
   dorment » : des objets du décor sont des yokai endormis ; frappés en premier, ils se réveillent étourdis, sinon ils attaquent dans le
   dos. Parapluie borgne (s'ouvre contre les tirs, le vent l'emporte), Lanterne fendue (feu, l'eau l'éteint), Kappa (renversé, il perd
   l'eau de son crâne et sa force), Daruma (toujours debout, enrage quand son 2e œil se peint). Boss : Namazu, le silure des séismes,
   cloué par une pierre sacrée qu'il faut renfoncer.
2. **Le Monde de papier** (origamis, livres animés). Règle « la page tourne » (30 s : une page balaie la salle, le décor change). Cocotte,
   Grue, Grenouille, Renard, qui se replient en un autre animal à mi-vie ; le feu se propage, l'eau les ramollit. Boss : le Grand Pli
   (dragon, grue, bateau).
3. **La Borne d'arcade** (premiers jeux vidéo ; inspiré, jamais copié). Règle « les blocs tombent » (une ligne complète explose).
   Envahisseurs, Serpent, Raquettes. Boss : la Borne, qui change de jeu ; point faible = la fente à pièces.
4. **Les Arcanes** (tarot). Règle « le tirage » : une carte parmi trois à l'entrée de chaque salle, à l'endroit (aide) ou à l'envers.
   Épée (vent), Coupe (eau), Bâton (feu), Denier (or). Boss : la Lune et ses phases.

### Où les placer ?
**A (conseil)** : au tirage, 3e monde = Crypte ou Échiquier, 4e = Volcan ou second monde (partie pas plus longue). **B** : à la suite
(6 mondes). **C** : cachés, avec un exploit pour y entrer.
