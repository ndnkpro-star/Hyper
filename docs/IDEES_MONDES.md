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

## Deux nouveaux mondes : l'Échiquier et le Lac noir (demandes du 24/12/2026)
**L'Échiquier est en construction (étape 509 et suivantes ; son décor est complet, fait par l'atelier 3D, étape 515) ; le Lac noir n'est pas codé.** Les chiffres sont des points de départ. Page à lire et à cocher : « Deux nouveaux mondes ». Croquis dans
`docs/croquis/` : `echiquier_arene.jpg` (script `echiquier_arene.py`), `lac_noir.jpg` (`lac_noir.py`), `lac_noir_reflet.jpg` (`lac_noir_reflet.py`), `dimensions.jpg` (`dimensions.py`),
`univers_connus.jpg` (`univers_connus.py`) ; anciennes versions : `echiquier_ruines.jpg`, `mondes_nouveaux_idees.jpg`.

### L'Échiquier : une arène de gladiateurs en ruine (DÉCIDÉ)
« Le rendu du monde des échecs est impeccable, c'est ce que je veux » : les croquis sont la référence à suivre.
- **Noir et blanc**, ruines en plein air construites comme le monde 1 (`ConstructeurPleinAir`), remparts en damier.
- **Le sol est un échiquier, mais seulement pour la beauté** : les cases ne comptent dans aucune règle. Longues fissures, dalles cassées,
  morceaux manquants ; au hasard dans chaque salle, des **trous d'obus** (bourrelet de terre, suie) et des **chemins de terre** qui
  serpentent là où les dalles ont été enlevées (deux ornières, cailloux, dalles empilées au bord). Les tranchées sont retirées. Tout cela
  est décoratif : on marche dessus normalement, rien de solide.
- **Les pièces ont vieilli** : mousse, herbe, lierre, coulures de pluie, éclats, fentes ; quelques-unes sont **à moitié enterrées**.
- **Dix grands décors** (un par salle) : le Cavalier géant (arrivée), les pièces enterrées, l'arène effondrée, le Fou cassé en deux, la
  main de pierre qui tient un pion, la pendule arrêtée, les pièces prises, l'échiquier brisé, le Roi renversé, la Tour en ruine.
- **Souvenirs de guerre et de gladiateurs** : lances, glaives, boucliers, casques, étendards des deux camps, roue de char, trophée.
- Horizon : des silhouettes de pièces à la place des montagnes.
- **Règle : chacun son tour.** Toutes les 8 s, un camp joue ; l'autre attend et reçoit 30 % de dégâts en plus.

| Ennemi | Couleur | Ce qu'il fait |
|---|---|---|
| **Pion gladiateur** | les deux | Bouclier (`bouclier.tres` : seules la chargée et la spéciale le brisent, puis Groggy). Tant qu'il l'a, il saute devant un allié visé par un projectile et le prend à sa place. Frappe à l'épée. |
| **Tour en char** | les deux | Char romain tiré par deux cavaliers d'échecs. Se place à la verticale ou à l'horizontale du héros, puis fonce tout droit (bande rouge ; poussée ; un mur la sonne). |
| **L'Augure** (Fou) | blanc | Magie, reste loin : croix de lumière en diagonale qui explose, oiseaux chercheurs, relève un pion une fois. C'est lui que les pions protègent. |
| **Le Destrier** (Cavalier) | noir | Soutien : porte l'étendard, ses alliés proches frappent plus vite ; galope en rond, rue vers l'arrière ; une chargée fait tomber l'étendard. |
| **L'Impératrice** (Reine) | noir | Mini-boss, magie : huit lances de lumière dans les huit directions, pouce baissé (colonne de lumière sous le héros), grâce (relève un pion). Sans lances : 3 s sans défense. |
| **César** (Roi) | les deux | Sur une litière portée par deux pions, il fuit ; vaincu = échec et mat (sa couleur s'écroule, Groggy 4 s). |

- **Boss** (un tiré au sort) : **les Deux Mains** (les mains des joueurs invisibles : pièces géantes abattues, pichenettes, pouce baissé =
  écrase, pouce levé = relève un pion ; une main qui tient une pièce est protégée ; colère : elles soulèvent le plateau, tout glisse) et
  **Gambit, la boîte affamée** (fermée = protégée, bondit ; ouverte = sa langue attrape les pièces et les recrache ; point faible : le Roi
  avalé ; colère : la moitié de la salle se referme comme un livre).
- **Retirés par la personne** : le Lancier (cavalier blanc), la Championne (reine blanche), le Rétiaire (fou noir). L'Hydre des cavaliers
  n'a pas été choisie.
- **« Pour le monde de l'échiquier tout est bon »** (24/12/2026) : compris comme l'accord sur les deux conseils. Le Destrier **saute aussi en L**,
  par-dessus murs et pions. Placement **A, au tirage** : le 3e monde de la partie est la Crypte ou l'Échiquier (à brancher quand le monde est
  complet, boss compris ; en attendant, on le visite depuis la salle d'essai).

### Le Lac noir (CHOISI : « le 4e monde que tu proposes est parfait, partons dessus »)
Demande : un monde « alternatif », comme l'ultime de Mordekaiser, les Chemins de l'Attaque des Titans, la dimension d'Obito et Kakashi.
Une eau noire sans fin, lisse comme un miroir, sous une éclipse rouge. On marche dessus. Peu de couleurs : noir, rouge, os.
- **L'idée du monde : le reflet ne montre pas la même chose.** En haut tout est mort, dans l'eau tout est encore vivant. Grands décors : les
  Côtes géantes (arrivée), le Trône vide (une reine assise dans l'eau), la Porte (ouverte et lumineuse, quelqu'un attend), l'Arbre mort
  (en fleur), le Pont rompu (entier, lanternes allumées), le Navire échoué (toutes voiles dehors), le Phare tombé (il éclaire toujours).
- **Vu du téléphone, tout se passe dans l'eau** : ciel rouge et éclipse reflétés, ronds sous les pas, la Baleine qui passe dessous.
- Pour le code : pas de vrai miroir (interdit en Compatibility, trop cher). Le « reflet » = une copie retournée sous une eau
  à moitié transparente, donc un modèle différent ne coûte rien de plus. À mesurer au banc d'essai.
- **Règle : le reflet dit la vérité** (gardée). **Certains** ennemis plongent ; seul leur reflet reste visible et montre où ils ressortent.
  **D'autres frappent par l'eau** : ils restent en surface, leurs attaques surgissent sous les pieds, leur reflet prévient (demande du 24/12). L'eau conduit la
  foudre (un éclair touche aussi les ennemis à moins de 4 m). Le feu fait remonter tout de suite un ennemi qui a plongé.
- **Ennemis gardés** : **le Héron de craie** (immobile, coup de bec en ligne ; touché, il plonge et ressort derrière), **le Lotus** (ne bouge pas,
  se referme 2 s sur celui qui passe, ennemis compris ; une roulade libère), **la Stèle** (son œil pétrifie 1,5 s ceux qui le regardent ; œil
  fermé, la pierre arrête tout).
- **Ennemis proposés** (à cocher sur la page). Deux plongent : **les Carpes d'encre** (en banc sous l'eau, bonds en arc, onde qui repousse à la
  chute ; frappées en plein saut, elles retombent sonnées), **la Lanterne** (une petite lumière qui suit le héros ; dans l'eau, une gueule immense qui se
  referme autour ; après avoir mordu dans le vide, 2 s hors de l'eau). Deux frappent par l'eau : **la Barque vide** (le rameur n'existe que dans l'eau,
  sa rame surgit trois fois de suite là où était le héros), **l'Arpenteuse** (araignée d'eau géante : une ligne d'aiguilles court jusqu'au héros ;
  une chargée casse une patte, elle tombe).
- **LE REFLET, mini-boss seul à la dernière vague de CHAQUE salle** (demande du 24/12 ; le premier, qui répétait les coups 2 s après, était « trop
  simple »). Tenue et arme du héros, en violet. Idées proposées (page, croquis `lac_noir_reflet.jpg`) :
  1. *Il vole le reflet du héros* : l'eau se calme, le reflet cesse de suivre, puis sort. Le héros n'a plus de reflet pendant tout le combat.
  2. *Son reflet a un temps d'avance* : dans l'eau, son image fait chaque geste 1 s avant lui.
  3. *Deux éléments* : le corps attaque avec le premier, l'image avec le second, par en dessous ; réunis = la grande attaque de la combinaison.
  4. *L'esquive parfaite rend le reflet* du héros 5 s, en doré : il répète ses coups depuis l'eau. Ses attaques venues de l'eau le blessent aussi.
  Ses six formes : **Vents ardents** (tornade de feu qu'on se renvoie, de plus en plus vite), **Njord** (typhon, seul l'œil est calme : corps à corps),
  **Aquafulgur** (le nuage n'existe que dans l'eau, la foudre tombe où passe son reflet : l'emmener au-dessus de lui), **Supersub** (quatre reflets
  courent sous l'eau, un seul porte la foudre), **Plasma** (deux rayons opposés, l'un en surface, l'un dans l'eau, qui tournent ; puis surchauffe 3 s),
  **Ébullition** (un compagnon relié par un fil : dégâts partagés et soin ; passer entre les deux casse le fil).
  De salle en salle il apprend : + l'attaque chargée du héros en salle 2, + son sort en salle 3 ; avant le boss, il a les deux éléments les plus forts, l'arme et
  le sort du héros. Récompense : 3 cartes au choix de ses deux éléments. Les portes montrent ses éléments dans l'eau : on choisit le prochain.
- **Boss** (un tiré au sort, aucun n'est humanoïde) : **la Baleine d'en dessous** (squelette géant, éclipse à la place de l'œil : bondit et
  retombe, aspire la salle, côtes en cage ; point faible : son cœur rouge quand elle retombe ; colère : l'eau bascule vers sa gueule) et
  **l'Éclipse** (elle n'est plus dans le ciel : lames de sa couronne, attire tout même les tirs, plonge ; le disque avale les coups, seul son
  « diamant » de lumière est fragile ; colère : éclipse totale, on ne voit plus que les reflets).
- **À CHOISIR, l'entrée** : A (conseil) une flaque noire, une fois par partie : le reflet du héros l'y attire, 4 salles et un boss, puis
  retour au même endroit ; on peut ne pas y aller. B en mourant, une fois par partie : boss vaincu = le héros revit avec la moitié de ses
  PV. C une porte normale. **Les boss** : les deux, un seul, ou à changer.

### Gardés en réserve
- **Autres dimensions** (`dimensions.jpg`). *Les Sentiers* : désert clair, arbre de lumière ; les ennemis sont reliés par des fils, ce que
  l'un subit, l'autre en subit la moitié (éléments compris) ; Modelé, Phalène, Fuseau, Potier ; boss la Grande Fileuse. *Le Hors-monde* :
  blocs gris dans le vide, deux passages en spirale ; Absent, Bloc, Pli ; boss le Regard. *Les Limbes* : royaume des morts, la dîme des
  âmes ; Armure vide, Passeur, Glas ; boss la Couronne sans roi.
- **Univers connus** (`univers_connus.jpg`) : les Arcanes (avaient retenu l'attention ; boss la Lune), le Tombeau du pharaon (Ammout),
  Vingt mille lieues sous les mers (le Kraken coiffé d'une épave), le Pays des merveilles (le Jabberwock), le Bestiaire enluminé (la
  Lettrine). Écartés : la Nuit des yokai, le Monde de papier, la Borne d'arcade.
