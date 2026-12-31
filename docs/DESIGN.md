# Décisions de design

Nom du jeu (provisoire) : **Hyper**.

Ce qu'on a décidé ensemble, et ce qui reste à décider. On le met à jour à chaque décision.

---

## Décidé

### Caméra
- Vue de dessus inclinée, **fixe** : elle ne tourne jamais, elle suit le personnage en douceur.

### Ressenti des coups (étape 81, choix du 01/12/2026)
Autoload `Ressenti` (`systemes/ressenti.gd`) :
- **Micro-pause** (réglée à l'étape 106 : plus discrète, et selon les **dégâts du coup**) : le jeu presque
  figé (5 % de sa vitesse). Coups du joueur : rien en dessous de **12 dégâts**, puis de plus en plus long,
  jusqu'à **0,07 s** pour **100 dégâts** ou plus. Coups reçus : rien sous 5 dégâts, jusqu'à 0,06 s pour 45.
  Pas deux micro-pauses à moins de 0,12 s. Le tremblement suit la même règle.
- **Chiffres des dégâts** (étape 106) : plus le coup est gros, plus le chiffre est **grand** (taille normale
  jusqu'à 20, jusqu'à 2,2 fois plus grand pour 150 ou plus), pour les dégâts faits comme reçus.
- **Tremblement de l'écran** : aux gros coups, quand le joueur est touché (plus fort) et aux explosions.
  Option « Tremblement de l'écran » dans le menu Pause, onglet « Options » (cochée par défaut, sauvegardée).
- **Flash blanc** : un ennemi touché devient blanc 0,12 s, avec un voile blanc lumineux par-dessus.
- **Ralenti final** : quand le dernier ennemi d'une salle tombe (vague finale, mini-boss, boss), le jeu passe
  à **30 %** de sa vitesse pendant **0,9 s** (temps réel).
- **Le héros touché (étape 484, demande du 23/12/2026 : « écran qui devient un peu rouge, tremblement »)** : les **bords de l'écran
  rougissent** (0,55 s), surtout **du côté d'où vient le coup** ; force selon la part des PV max perdue (la plus forte à 25 %). Des
  **étincelles** jaillissent du héros, à la couleur de l'élément du coup. **Tout** coup reçu secoue l'écran (0,4 à 0,85, contre 0 à 0,45
  avant). Rien pour un coup évité ou bloqué, ni pour les dégâts qui durent (brûlure). Le centre de l'écran reste toujours clair.

### Visée
- Le personnage attaque **dans la direction où il regarde**, c'est-à-dire là où il marche.
- Au tactile seulement : **aide à la visée** (voir ci-dessous), qu'on peut couper dans le menu Pause.
- **Visée automatique des sorts (étape 226, demande du 07/12/2026)** : partout (clavier, manette, doigt),
  un sort qui part devant (projectile ou zone) vise l'ennemi **le plus en face** du personnage : le plus
  petit angle avec son regard, **60° au plus de chaque côté**, **14 m au plus** (choix de la personne). Le
  personnage se tourne vers lui (sauf en pleine roulade). Aucun ennemi devant : le sort part tout droit.
  Option **« Visée automatique des sorts »** du menu Pause (Options), **cochée par défaut**
  (`Options.visee_auto_sorts`, `LanceurSort._direction_du_sort()`).

### Téléphone et commandes tactiles (étape 13)
- Sur téléphone, on joue **tenu à la verticale** (portrait) ; sur ordinateur, à l'horizontale.
  Le jeu s'adapte à la forme de l'écran : en portrait, la caméra regarde plus vers le bas et garde
  une largeur de vue fixe ; les menus passent sur une colonne et défilent au doigt.
- **Joystick flottant** sur la moitié gauche de l'écran : il apparaît là où l'on pose le pouce.
- Boutons à droite : **Attaque** (le plus gros ; maintenir puis relâcher = attaque chargée),
  **Spéciale**, **Roulade**, **Sort** (à la couleur du sort, son emoji dessus, nom en dessous).
  Pendant la recharge de la Spéciale et du Sort : une part sombre qui diminue et les secondes restantes.
- Bouton pour **interagir** seulement à côté de quelque chose ; il dit l'action (Parler, Acheter, Ouvrir…).
- **Contrôle à une main (étape 258, demande du 11/12/2026, choisi par défaut)** : plus de boutons Attaque ni
  Roulade ; un doigt posé n'importe où (sauf sur un bouton et tout en haut) : **toucher** = un coup du combo (au
  lever du doigt) ; **rester appuyé** 0,25 s sans bouger = l'attaque chargée commence (elle part au lever ; on peut
  glisser pour marcher pendant qu'elle se charge) ; **glisser** (plus de 24 px) = joystick qui apparaît là où le
  doigt s'est posé ; **balayer** (lever en moins de 0,3 s après au moins 70 px) = roulade dans ce sens, quel que
  soit le côté. Spéciale et Sort restent, l'un au-dessus de l'autre à droite. Petite aide écrite en bas de
  l'écran jusqu'au premier geste. Option « Contrôle à une main (tactile) » (Pause > Options) : décochée = les
  anciens boutons. Deux doigts marchent aussi (l'un marche, l'autre touche pour attaquer).
- **Marcher pendant une attaque (étape 290, demande du 16/12/2026)** : pendant un coup (combo, attaque chargée,
  spéciale), le héros peut **continuer à se déplacer, ralenti de 50 %** (avant : presque immobile, × 0,2 ou 0).
  Un coup réglé pour laisser aller plus vite garde son réglage (Substitution 0,6) ; la Traversée garde le sien (c'est
  le coup qui fait foncer). Ce ralentissement **ne diminue pas** les bonus qui suivent la vitesse de déplacement
  (Transformateur, Surcharge) : ils lisent la vitesse sans lui.
- **Aide à la visée** (activée par défaut) : si l'on attaque ou lance son sort sans diriger le joystick,
  le personnage se tourne vers l'ennemi le plus proche (à moins de 7 m pour l'arme, 14 m pour le sort).
  Option « Aide à la visée (tactile) » dans le menu Pause, onglet « Options », sauvegardée.
- **Menu Pause** : Échap, Start, ou le bouton « II » en haut à droite au tactile. Depuis l'étape 193
  (demande du 05/12/2026), il s'ouvre aussi **pendant le choix d'un bonus** (Échap, Start ou le bouton
  « II » en haut à droite, à la même place qu'en jeu depuis l'étape 203), pour consulter son inventaire ;
  en le fermant, on revient au choix.
  Un 3e onglet, **« Lexique »** (étape 116, 02/12/2026) : tout ce qu'il faut savoir, par catégories (les bases,
  éléments, statuts, salles, événements, personnages du hub, bonus et objets). Les éléments y sont expliqués à
  partir de leur fichier ; le reste est écrit dans `donnees/lexique.tres`, **complété à chaque nouveauté**.
  Un 4e onglet, **« Options »** (étape 167, demande du 03/12/2026) : l'aide à la visée et le tremblement de
  l'écran (avant, ces cases étaient sous les onglets).
  Section **« Image »** des Options (étape 245, demande du 08/12/2026) : deux curseurs, **Luminosité** et
  **Contraste**, de **50 % à 150 %** (pas de 5 %, 100 % = l'image normale), et un bouton **« Par défaut »**
  qui remet les deux à 100 %. Ils règlent l'image 3D (pas les menus), par-dessus l'ambiance de chaque monde
  (ils la multiplient), au hub, en partie et dans le bac à sable ; sauvegardés (`Options.luminosite`,
  `Options.contraste`, signal `image_changee`). Fait avec les « réglages de couleurs » de l'Environment de
  Godot (`EnvironnementReglable`), qui marchent aussi sur la version web.
  Pendant une partie, un bouton **« Abandonner la partie »** (étape 97) : au 1er appui il demande de confirmer
  (« Sûr ? Appuie encore pour abandonner »), au 2e l'écran de fin « **Partie abandonnée** » s'affiche, avec
  les statistiques, puis le retour au hub. L'Essence déjà gagnée est gardée.
  Il contient l'**inventaire**, en deux onglets :
  - **Améliorations** : les éléments de chaque partie de l'arme (combo, attaque chargée, spéciale),
    puis les améliorations choisies en montant de niveau (éléments, cartes « Amélioration »),
    avec leur description ;
  - **Objets** : les objets des coffres et du Shopper, avec leur description.
  Le sort n'y est pas : il est déjà affiché (bouton Sort, ou haut de l'écran).
  En haut, sous « Pause » : le **message du lieu** (« Salle 3 / 6 : Combat (vague 1 / 2) »,
  « Salle terminée ! Choisis ta prochaine salle. », l'accueil du hub...).
- Pour alléger l'écran de jeu, les éléments de l'arme, les objets et le message du lieu ne sont
  **plus écrits en jeu** : on les voit dans le menu Pause.
- Les commandes tactiles s'affichent dès qu'on touche l'écran (et d'emblée sur téléphone ou tablette) ;
  le clavier, une vraie souris ou la manette les cachent. Au tactile, toute l'interface est plus grande.

### Armes
- **Une arme = une classe** : l'arme définit la façon de jouer.
- Chaque arme possède **un seul set d'attaques**.
- Ce set **évolue** en fonction de l'utilisation de l'arme et d'autres facteurs, à définir plus tard.
- Le set d'attaques a trois parties :
  - **appui court** sur « attaque » : un **combo** de plusieurs coups enchaînés ;
  - **appui long** puis relâcher : une **attaque chargée** ;
  - **2e bouton** : une **attaque spéciale**, avec un temps de recharge.
- Technique : une arme et ses attaques sont des fichiers de données (`donnees/armes/*.tres`),
  pour pouvoir faire évoluer une attaque sans réécrire le code du joueur.
- **Étape 181 (demande du 03/12/2026) : tous les dégâts des armes +30 %** (chaque coup de l'épée et de l'arme
  de jet : combo, attaques chargées, spéciales ; ex. Taille 10 → 13, Tourbillon 30 → 39, Coup de pommeau 4 → 5,2).
  Les tableaux de dégâts plus bas donnent les chiffres d'avant ; le maître d'armes affiche les nouveaux.
- **Choix de l'arme** : chez le **maître d'armes** : toucher une arme débloquée l'équipe tout de suite (étape 586). L'arme équipée est
  sauvegardée et utilisée à chaque partie (et tout de suite dans le hub, pour l'essayer).

### Première arme : l'épée (`donnees/armes/epee.tres`, refaite à l'étape 520, demande du 24/12/2026)
| Partie | Attaque | Dégâts | Description |
|---|---|---|---|
| Combo 1 | Coup bondissant | 20 | bondit de 3,6 m (2,6 m avant l'étape 529) et abat la lame à la verticale (comme Link) |
| Combo 2 | X | 2 × 9,5 | deux entailles croisées |
| Combo 3 | (vide) | | À remplir chez le maître d'armes avec un coup débloqué |
| Chargée | Tourbillon | 39 | Coup circulaire tout autour du personnage |
| Spéciale | 🗡 Coup de grâce | 160 (100 avant l'étape 560) | il faut un ennemi **à terre** (projeté ou étourdi) : le héros saute sur lui, **peu importe la distance**, et lui plante l'épée dans le ventre. Personne à terre : la spéciale est rendue. Recharge **6 s** (2 s un court moment ; demande du 24/12/2026, étape 529) |

- **Coups à débloquer** (utilisations) : Demi-lune 30 (18 dégâts, l'épée passe au-dessus de la tête, **projette** à 3,5 m), Harpon de lame 80
  (14, lancée à **6 m** au bout d'une chaîne, **ramène** l'ennemi touché, voir plus bas), **Fend-terre** 250 (62, saut périlleux avant, entaille de
  4,6 m dans le sol et 2,2 m tout autour du héros, **fait tomber à terre** depuis l'étape 559, **brise les boucliers**), **Assaut aérien** 400 (ruée de 2,5 m, 2 coups de pied de 7 qui soulèvent, puis 20 qui **projettent** à
  6 m), Onde tranchante 500 (13,65 ; étape 629, demande du 30/12/2026 : 2 fois plus large, 9 m de portée, + 50 % de dégâts), Traversée 1000 (19,5, refaite à l'étape 547), Saut en vrille 1100 (2 × 24, bond de 5 m, la 2e frappe **projette** à 6 m). « Fend-terre » et « Assaut aérien » : noms de Claude.
- **Étape 529 (demande du 24/12/2026)** : le **Harpon de lame** a une priorité invisible : il vise d'abord le **dernier ennemi projeté** par l'arme du
  héros (dans les 2,5 s, à 6 m au plus) ; le héros se tourne vers lui et la lame traverse les autres. **Coup de grâce** plus rapide (0,6 s en tout au
  lieu de 1 s) : décollage, salto, plongeon, silhouettes dorées. **Assaut aérien** : + 1 m de projection (le nom du coup manquait
  dans la demande ; confirmé par la personne le 24/12/2026). **Fente** et **Retraite tranchante** retirées.
- **Étape 547 (demande du 24/12/2026)** : **Saut en vrille** : tout va 50 % plus vite (préparation, bond, frappes), projection + 2 m (6 m). **Harpon** :
  portée 7 m, 20 % plus rapide. **Traversée** : une roulade INVINCIBLE qui amène le héros **devant** l'ennemi (avant : derrière), puis une grande entaille
  avec son liseré ; dégâts 19,5 (la demande « + 10 » sans nom de coup était pour le Fend-terre, voir l'étape 551). **Coup de grâce** : une fois
  lancé, il aboutit **toujours** : un ennemi qui se relève, ou debout depuis moins de 0,35 s, retombe sous le héros ; si l'ennemi disparaît, un autre à
  terre prend sa place, sinon la spéciale est rendue. Son plongeon a un **liseré doré** (bleu depuis l'étape 560, comme la Demi-lune et l'Assaut aérien : demande du 25/12/2026).
- **Étape 551 (demande du 25/12/2026)** : **Fend-terre** + 20 dégâts (**62**), et il touche aussi **tout près du héros, derrière et sur les côtés**
  (cercle de 2,2 m là où il retombe, `Attaque.rayon_autour`, dessiné au sol avec le rectangle).
- **Étape 591 (demande du 28/12/2026)** : le **Coup de grâce** attend que l'ennemi ait vraiment **touché le sol** : pendant son vol (projeté, soulevé,
  qui bascule), la spéciale ne part pas et reste prête (« Pas encore à terre »). La tolérance de 0,35 s pour un ennemi juste relevé reste.
- **Retirés** (demande) : Taille, Coup puissant, Moulinet, Écrasement, Percée, Marque élémentaire, Double entaille, Coup de pommeau, et la spéciale
  **Estoc**. Un joueur qui les avait dans son combo sauvé retrouve le combo de départ.
- **Coup fort** (`Coup.est_fort()`) : ce qui brise un bouclier = attaque chargée, spéciale, ou un coup avec `Attaque.brise_boucliers` (Fend-terre).
- **Ennemi étourdi = à terre** (demande) : il bascule sur le dos et y reste jusqu'à la fin de l'étourdissement. Les gros boss restent debout, mais comptent
  comme « à terre » pour le Coup de grâce. Un ennemi projeté reste maintenant à terre 0,5 s (0,2 s avant), le temps de l'achever.

**La spéciale part à tout moment (étape 248, demande du 09/12/2026)** : dès qu'elle est prête, elle part
tout de suite, même au milieu d'un coup du combo, de l'attaque chargée, d'une autre attaque ou pendant le geste
d'un sort (elle les coupe). Seule exception (choix fait sans demander) : **pas pendant une roulade**. Avant :
l'estoc pouvait seulement « couper le combo » (réglage « Spéciale coupe combo » de l'arme, retiré).

**Attaque spéciale au choix (étape 214, demande du 05/12/2026)** : chez le maître d'armes, section
« Attaque spéciale (une au choix) », on choisit la spéciale de l'arme (sauvegardé, par arme) :
| Spéciale (épée) | Effet | Recharge |
|---|---|---|
| 🗡 Coup de grâce (de base, étape 520 ; avant : l'Estoc) | saute sur un ennemi à terre et lui plante l'épée : 100 dégâts | 6 s |
| 🧪 **Potion** | ne frappe pas : le héros boit une potion, **+50 PV** (éclat vert) | **1 min 30** depuis le 07/12/2026 (2 minutes depuis l'étape 225 ; avant : 50 coups qui touchent un ennemi ; 25 avant l'étape 216) |
- La recharge **en coups** compte les coups de l'arme (combo et attaque chargée, projectiles compris) qui
  touchent un ennemi ; **un coup = un ennemi touché** (un coup qui touche 3 ennemis compte 3). Les sorts,
  orbes et dégâts dans le temps ne comptent pas. Le mannequin du hub compte aussi (pour l'essayer).
  Les bonus « recharge » réduisent le nombre de coups (arrondi au-dessus).
- La Potion est prête en début de partie. « Potion prête ! » s'affiche quand elle se recharge ; appuyer
  trop tôt affiche « Encore N coups ». Au tactile, le bouton Spéciale affiche le nombre de coups qui manquent.
- La Potion est disponible **dès le départ** (pas de déblocage). L'arme de jet a deux spéciales : le Piège
  (de base) et la **Substitution** (étape 244), disponibles dès le départ. Le **Parchemin explosif** (étape 242)
  et la **Danse des ombres** (étape 243) ont d'abord été des spéciales ; depuis l'étape 245 (demande du
  08/12/2026) ce sont des **coups du combo** (voir plus bas). Une spéciale sauvegardée qui n'existe plus
  revient à la spéciale de base (le Piège).
- Données : `SpecialeArme` (`donnees/armes/epee/potion.tres`), liste `Arme.speciales`.

### Deuxième arme : l'arme de jet (`donnees/armes/jet.tres`)
Une arme à distance : shurikens et kunai lancés dans la direction où l'on regarde.
| Partie | Attaque | Dégâts | Description |
|---|---|---|---|
| Combo 1 | Deux shurikens | 2 × 3,9 | Deux shurikens en petit éventail |
| Combo 2 | Trois kunai | 3 × 3,25 | Trois kunai en éventail |
| ~~Combo 3~~ | ~~Shuriken géant~~ | | **Supprimé** à l'étape 582 (demande du 28/12/2026) : les **Grues de papier** prennent sa place dans le combo de départ |
| Chargée | Kunai explosif | 40 | Un kunai qui **explose** à l'impact (rayon 2,5 m). Étape 248 : profite de l'**aide à la visée** (tactile), vers l'ennemi le plus proche à portée de tir |
| Spéciale | Piège à kunai | 45,5 | Posé au sol ; explose (2,6 m) quand un ennemi entre dans son cercle ; recharge 5 s |
| Spéciale (au choix) | Substitution | 50 | Voir plus bas ; recharge 15 s (10 s avant l'étape 246) |
| Coup (200 utilisations) | Toupie céleste | 7,8 par passage | Voir plus bas (étape 534) |
| Coup (250 utilisations) | Shuriken explosif | 2 × 40 | Voir plus bas (refait à l'étape 563) |
| Coup (350 utilisations) | Parchemin explosif | 40 | Voir plus bas (spéciale à 91 avant l'étape 245) |
| Coup (450 utilisations) | Danse des ombres | 40 par kunai | Voir plus bas (spéciale à 39 avant l'étape 245) |

**Étape 569 (demande du 25/12/2026)** : « chaque explosion (shuriken, parchemin, etc.) fait **40 de dégâts** », des dégâts d'arme normaux (bonus et
éléments compris). Shuriken explosif 10,4 → 40 **par explosion** (80 si les deux touchent), Parchemin 13 → 40, Danse des ombres 7,8 → 40 **par
kunai**, Kunai explosif (l'attaque chargée) 36,4 → 40. Choix de Claude : le Piège à kunai (45,5) et la bûche de la Substitution (50) faisaient déjà
plus, ils ne baissent pas.

**Étape 247 (demande du 08/12/2026)** : les dégâts de **tous les coups du combo** sont **divisés par 2** (choix
« coups du combo seulement » : l'attaque chargée et les spéciales ne changent pas) : Lune revenante 7,15,
Kunai perforant 9,1, Shuriken explosif 10,4, Parchemin explosif 13, Danse des ombres 7,8 par kunai (valeurs
ci-dessus). Les **Grues de papier** passent à **7 dégâts** chacune (choix : 7, pas divisé par 2) et les grues
sont **plus grandes** (× 2,4 au lieu de × 1 : l'animation du pliage écrasait la taille × 1,5 réglée dans la
scène ; talisman × 1,6, traînée plus large).
**Plusieurs projectiles d'un même coup** (étape 247, choix « un seul par ennemi ») : un ennemi touché par
plusieurs projectiles du même lancer (Deux shurikens, Trois kunai, Grues, explosions des marques de la Danse
des ombres...) reçoit **tous les dégâts**, mais **une seule fois les effets** : statuts et cumuls des éléments,
réactions élémentaires, statut posé par le coup, effets des objets (`quand_coup_porte`, ennemi déplacé),
compteurs (orbes, Soif de sang, recharge en coups de la Potion...). Trois ennemis différents en reçoivent un
chacun, comme pour un coup d'épée. Le MÊME projectile qui retouche un ennemi (Toupie céleste au retour) pose
de nouveau ses effets. Les sorts ne sont pas concernés.
**Surcharge et projectiles** (bug corrigé à l'étape 247) : le Shuriken géant agrandi × 2 touchait le **sol**
dès son lancer et disparaissait ; le sol (nœud `Sol`) ne compte plus comme un obstacle pour les projectiles.

Coups à débloquer : **Grues de papier** (150, étape 243), **Toupie céleste** (200, étape 534),
**Shuriken explosif** (250, refait à l'étape 563), **Parchemin explosif** (350, étape 245) et **Danse des
ombres** (450, étape 245). Éventail (5 shurikens en large éventail) et Salve
(5 kunai serrés) ont été **retirés à l'étape 243** (demande du 08/12/2026) : un combo sauvegardé qui en
contenait un revient au combo de départ de l'arme. Une utilisation = un lancer dont au moins un
projectile touche un ennemi. **Lune revenante** et **Kunai perforant** ont été **retirés à l'étape 564** (demande
du 25/12/2026), avec le statut « Lune rattrapée » que seule la Lune revenante donnait. Les pièges disparaissent au bout de 20 s, ou quand on change de salle.
Au tactile, l'aide à la visée cherche un ennemi jusqu'à presque toute la portée de tir.

**Parchemin explosif (étape 242, demande du 08/12/2026 ; coup du combo depuis l'étape 245, 350 utilisations)** :
d'abord une spéciale de l'arme de jet (recharge 10 s, 91 dégâts), devenue un coup du combo (26 dégâts, sans
recharge, recul 8). Le héros lance devant lui un parchemin qui **s'accroche au premier ennemi touché**, ou **tombe
au sol au bout de 5 m** (ou contre un mur). En même temps, le héros fait un **saut périlleux arrière** (il recule
d'environ 1,5 m ; seulement l'allure : pas d'invulnérabilité). Le parchemin **explose 2 secondes après s'être
accroché** (rayon **1,5 m**, 26 dégâts, flammes) ; un cercle au sol se remplit et clignote pour annoncer
l'explosion. Si l'ennemi meurt avant, le parchemin tombe au sol et explose quand même. Plusieurs parchemins
peuvent être collés au même ennemi.
Les parchemins disparaissent au changement de salle (groupe des pièges).

**Shuriken explosif (refait à l'étape 563, demande du 25/12/2026, coup du combo, 250 utilisations)** : le héros lance **deux shurikens à 0,3 s
d'intervalle**, et leurs deux explosions sont aussi à **0,3 s** l'une de l'autre.
- Le **premier** va droit sur l'ennemi, s'y plante un instant, explose (40 dégâts depuis l'étape 569, 2,2 m autour) et le **projette en arrière** (4 m, à l'opposé
  du héros).
- Le **second** part en cloche, **se plante dans le sol derrière l'ennemi** (il prévoit où il sera), explose (40 dégâts) et le **projette vers le
  héros** : il retombe juste devant lui, quelle que soit la distance (9 m au plus).
- Les règles des projections valent ici aussi : un boss debout ne bouge pas (il prend les dégâts), un ennemi très lourd bouge moins. Contre un mur,
  l'ennemi s'y écrase puis revient quand même. Sans ennemi, les deux explosent au bout de leur course (12 m).
- Choix de Claude : les effets des éléments posés une seule fois pour les deux.
- **Geste (étape 567, atelier 3D, choix de la personne : « la pirouette »)** : le premier part de la main droite, à plat ; le héros fait un tour
  complet ; le second part de sa main gauche, vers le ciel. L'arme de sa main disparaît pendant le coup.

**Toupie céleste (étape 534, demande du 24/12/2026, coup du combo, 200 utilisations)** : un **grand shuriken** part à **9 m** (3 m avant l'étape 551), s'y **arrête et tourne
sur place 1 s**, puis revient vers le héros (par-dessus les murs). Sur place, il met **en l'air** pendant 1 s chaque ennemi qu'il
touche (statut du Taijutsu : il n'agit plus et prend 25 % de dégâts en plus ; pas les boss debout). Un ennemi peut être touché trois fois : à l'aller,
sur place, au retour (7,8 dégâts à chaque fois). Contre un mur, il s'arrête là. Nom, dégâts et nombre d'utilisations : choix de Claude.

**Grues de papier (étape 243, coup du combo, 150 utilisations)** : trois talismans (9 dégâts chacun, 7 depuis l'étape 247) lancés
en éventail (70°). Chacun file tout droit 0,3 s en ralentissant, puis **se plie en grue de papier** qui
**chasse** l'ennemi le plus proche (jusqu'à 14 m) : elle vire peu à peu vers lui (320° par seconde au plus)
et vole par-dessus les murs. Les grues d'un même lancer se partagent les ennemis (un ennemi déjà chassé
compte comme 6 m plus loin). Sans ennemi, la grue va tout droit et disparaît au bout de 16 m (ou de 4 s).

**Danse des ombres (étape 243 ; coup du combo depuis l'étape 245, 450 utilisations)** : d'abord une spéciale
(recharge 12 s, 39 dégâts par kunai), devenue un coup du combo (15,6 dégâts par kunai, sans recharge ; un
coup ne peut être qu'une fois dans le combo : une ruée invincible au plus par tour de combo, comme la
Traversée de l'épée). le héros **devient une ombre** (voile sombre,
fumée violette derrière lui) et **fonce tout droit sur 6 m** en 0,3 s, **invincible**, à travers les ennemis
(vers l'ennemi le plus en face s'il y en a un, sinon droit devant ; les murs l'arrêtent). **Étape 248 (demande
du 09/12/2026)** : avant la ruée, il se **tourne vers sa cible** (l'ennemi le plus en face, sinon le plus proche
tout autour de lui) et, après la ruée, il se **retourne vers elle** (avant : il ne se retournait pas). Chaque ennemi frôlé (à moins de 0,9 m de son bord) reçoit un **kunai d'ombre** planté (une fois
par ennemi) ; tous les kunai **explosent ensemble 1 s après la fin de la ruée** (rayon 1,2 m, 15,6 dégâts
chacun ; des ennemis serrés peuvent prendre plusieurs explosions). Si un ennemi meurt avant, son kunai tombe
et explose quand même. Réglages : `Attaque.traverse_tout`, `scene_marque`, `delai_marques`, `scene_trainee`.

**Substitution (étape 244, demande du 08/12/2026, recharge 15 s depuis l'étape 246, 10 s avant)** : la technique des ninjas.
Le héros fait un signe (geste d'invocation) et des **feuilles tourbillonnent** autour de lui pendant **2 s**
(statut « Substitution »). Pendant ce temps, le **premier coup** qu'il reçoit (un coup ou un tir, pas les dégâts
dans le temps) **ne lui fait rien** :
- **un nuage de fumée** et une **bûche piégée** apparaissent là où il a été frappé ; la bûche **explose 0,3 s
  plus tard** (50 dégâts, rayon **2 m**, flammes ; le cercle au sol annonce la zone) ;
- le héros **réapparaît derrière l'ennemi qui l'a frappé** (de l'autre côté de lui, vu depuis l'endroit du
  coup, juste derrière son corps, toujours sur le sol où l'on marche), **tourné vers lui**, dans un 2e nuage ;
- **étape 274 (demande du 11/12/2026)** : le héros **récupère 10 PV** (chiffre vert ; `Attaque.soin_substitution`) ;
- (étapes 244 à 247 : il devenait aussi **Invisible pendant 1,5 s**, les ennemis ne le visaient plus ;
  **retiré à l'étape 248**, demande du 09/12/2026 : les ennemis le revoient tout de suite.)
Une seule substitution par spéciale lancée. Si l'attaquant est inconnu (tir d'un ennemi déjà vaincu, coop),
le héros réapparaît derrière l'ennemi le plus proche (12 m au plus) ; sans ennemi, il reste sur place.
Données : `donnees/armes/jet/substitution.tres` ; statut `substitution.tres` (2 s, aura de feuilles).
(`invisible.tres` et `Statut.invisible` restent dans le jeu, sans plus servir à la Substitution.)

**Allure des armes de jet (étape 242)** : shurikens à 4 lames avec un trou au milieu, kunai avec poignée
enroulée et anneau, shuriken géant à anneau rouge, kunai explosif avec un papier-sceau, traînées d'air ou
d'étincelles, piège = kunai planté la pointe en bas dans un cercle. Le héros tient un **kunai** en main
(au lieu de rien) quand l'arme de jet est équipée.

### Troisième arme : le Taijutsu (`donnees/armes/taijutsu.tres`, étapes 417 à 421, demande du 20/12/2026)
Combat **à mains nues** : coups de poing et coups de pied rapides, dynamiques et « graphiques ». Le héros ne tient
rien en main (bouclier et épée cachés, `DescriptionModele.objets_caches_par_arme`). Débloqué chez la Collectionneuse
(**80 Essence**, exploit « Vaincre 150 ennemis »). Coups choisis par la personne parmi 15 propositions de Claude
(n° 1, 2, 3, 5, 6, 8 sans la chute, 9, 12, 14) + un **retourné acrobatique** (« la retournette », ciseau retourné
comme au foot, qui projette l'ennemi). Chiffres de Claude (à régler au peaufinage) :
| Coup | Débloqué à | Effet |
|---|---|---|
| 🦶 Balayage lunaire | dès le départ (**combo 1**) | balayage bas tout autour (12) ; **sans la chute** (choix de la personne) |
| Retourné acrobatique | dès le départ (**combo 2** ; 350 avant l'étape 560) | ciseau retourné : projette à **6 m** (9 m avant l'étape 562) (22) ; choc contre un ennemi = 14 dégâts et Sonné |
| Poing-canon | dès le départ (**combo 3** ; 80 avant l'étape 560) | un poing d'énergie (**7 m** ; 6 m avant l'étape 562) qui **explose au premier ennemi touché** : **70 dégâts** à 4 m autour, et projette (4,5 m) ; avant : 15 dégâts, traversait tout |
| Uppercut céleste | 30 utilisations | l'ennemi est **En l'air** (immobile, +25 % de dégâts reçus) (14) |
| Pied volant | 450 | bond de 5,5 m (étape 517) sur le 1er ennemi devant (18), puis rebond en arrière ; ne projette plus depuis l'étape 439 ; **suit sa cible en vol** depuis l'étape 562 (il manquait un ennemi projeté) |
| **Rush** (étape 565) | 600 | **court à 17 m/s** sur un ennemi (d'abord celui qui vient d'être **projeté**), puis coup de pied circulaire retourné : **40 dégâts** (70 avant l'étape 569), **À TERRE** |
| 🐯 **Charge du tigre** (étape 572) | 700 | la même course, puis une **glissade de 2 m** et un coup des **deux poings** : **40 dégâts**, **projette à 5 m** tous ceux qui sont devant |
| ⚡ Poing éclair | 750 | un pas en avant et un poing droit qui remonte, crépitant : **En l'air** (18) |
| 🐲 Dragon levant | 900 | uppercut sauté en tournant (2 m tout autour) : **En l'air** (24) ; intouchable pendant qu'il monte |
| 🚲 Bicyclette | 1100 | saute sur un ennemi (5 m, d'abord un ennemi déjà en l'air), 6 coups de pied « en vélo » (5 chacun) en l'emportant, **En l'air** |

**Ces trois derniers coups (étape 554, demande du 25/12/2026)** s'inspirent du poing électrique de Kazuya (Tekken), de l'uppercut de Ryu (Street
Fighter ; la demande disait « un shuriken comme celui de Ryu », puis « uppercuts comme Ryu ») et des coups de pied de Liu Kang (Mortal Kombat). Les
noms sont de Claude. L'électricité du Poing éclair est un dessin : il ne pose pas de Foudre (sauf avec les cartes de l'élément).

**Étape 560 (demande du 25/12/2026)** : **Paume du dragon**, **Crochet-tornade** et **Salto fouetté** sont **retirés** ; le combo de départ devient
Balayage lunaire, Retourné acrobatique, Poing-canon. Un joueur qui avait un coup retiré dans son combo sauvé retrouve ce combo de départ ; les autres
gardent le leur. Choix de Claude : le Double jab reste disponible dès le départ ; « une explosion de 4 m » = 4 m **autour** du point touché, comme
l'explosion de 1,5 m du Planétaire ; elle projette à 4,5 m ; sans ennemi touché, le poing s'éteint au bout de sa course (7 m depuis l'étape 562).

**Rush et les coups retirés (étapes 564 et 565, demande du 25/12/2026)** : **Double jab éclair** et **Ricochet** sont **retirés** ; un joueur qui en
avait un dans son combo sauvé retrouve le combo de départ. **Rush** : « le joueur court très rapidement sur l'ennemi (priorité à ceux qui viennent
d'être projetés), et enchaîne avec un coup de pied circulaire puissant (spinning hook kick) qui fait tomber » (70 dégâts). Choix de Claude : il prend la place du
Ricochet (600 utilisations) ; « vient d'être projeté » = depuis moins de 2,5 s, jusqu'à 13 m, même derrière le héros ; sinon l'ennemi le plus proche
devant lui (10 m) ; il contourne les piliers et passe à travers les autres ennemis ; sa jambe touche aussi tous ceux qui sont devant lui (2 m) ; un
ennemi rattrapé en plein vol est rabattu au sol ; à terre 1,2 s ; il n'est **pas invulnérable** ; un boss debout prend les dégâts sans tomber.
**Gestes (étape 567, atelier 3D, choix de la personne)** : la course « la flèche », le coup de pied « la faux », et pour le Poing-canon « le poing
sauté » (l'ancien geste reste celui du Poing final de la Rafale).

**Charge du tigre (étape 572, demande du 25/12/2026)** : « le joueur court très rapidement vers un ennemi (comme le coup Rush), il glisse sur les
2 derniers mètres et effectue un coup avec ses deux poings. Le coup projette. » Choix de Claude : le nom, les **40 dégâts** (comme Rush) et les
**700 utilisations** ; il choisit son ennemi comme Rush (d'abord celui qui vient d'être projeté) ; la glissade dure **0,3 s** en freinant et laisse
deux traces au sol et de la poussière ; les poings touchent tout ce qui est devant (1,9 m, 130°) et **projettent à 5 m** ; un boss debout prend les
dégâts sans bouger ; le héros n'est pas invulnérable.
**Étape 574 (atelier 3D, choix de la personne)** : le geste « la gueule du tigre » (il glisse de profil, puis frappe un poing au-dessus de l'autre) et,
quand les poings touchent, la tête d'un **tigre bleu qui rugit** devant le héros, même si le coup part dans le vide. C'est un dessin : les dégâts et la
zone ne changent pas (sa gueule s'arrête là où le coup s'arrête ; il grandit avec la zone du coup, ex. la Surcharge). L'étoile d'impact, la trace et les
silhouettes de la course restent **orange** (à revoir si la personne préfère tout en bleu).

**La mise en l'air (étape 559, demande du 25/12/2026)** : un ennemi mis en l'air **monte pour de vrai**. Règle : **1 m par coup** qui met en l'air, et
un nouveau coup le fait **remonter de 1 m** à partir de là où il est. Il flotte un instant, retombe de plus en plus vite, et finit **À TERRE** (rebond,
0,5 s au sol : le Coup de grâce peut l'achever). Choix de Claude : un coup qui frappe plusieurs fois (Bicyclette, coups de pied de l'Assaut aérien)
compte pour **un seul** ; **5 m** au plus haut ; les coups touchent un ennemi en l'air comme s'il était au sol ; une ombre reste au sol sous lui ; le
Lotus part de sa hauteur (jusqu'à 6 m). Boss et mini-boss : seulement étourdis, comme avant.

**Attaque chargée : la Rafale** (idée de la personne) : tant que le bouton est **maintenu**, le héros reste
**planté sur place** (il ne marche plus), le joystick sert seulement à **l'orienter**, et il enchaîne des coups de
poing en boucle (2 frappes de 4,5 dégâts toutes les 0,24 s, sur 1,7 m devant lui). La rafale part dès que la charge
est pleine (0,35 s) et dure tant qu'on tient, sans limite (`Attaque.repetee_tant_que_tenue`).
**Étape 429 (demande du 21/12/2026)** : le rythme des poings suit **toute la vitesse d'attaque du héros** (statuts,
Transformateur… et maintenant aussi la carte Cadence : `CombatJoueur.vitesse_du_coup()`, la même pour le jeu,
l'animation et les coéquipiers) ; la zone est un **rectangle de 2 m de long sur 1 m de large** devant lui ; quand on
**lâche** le bouton, la rafale finit par un **Poing final** : **40 dégâts**, projette l'ennemi à **5 m**
(`Attaque.attaque_finale`, compté comme l'attaque chargée).
**Étape 626 (demande du 30/12/2026)** : pendant la Rafale et son Poing final, **rien ne déplace le héros** (recul, poussée, blizzard, bousculade ; les
coups le blessent toujours) ; zone **30 % plus grande** (2,6 m × 1,3 m) ; **+ 20 % de dégâts par seconde tenue** (additionnés, arrondis à l'unité
inférieure, Poing final compris), sans autre limite que l'énergie.

**Spéciale de base : la Marque de rappel** 🌀 (idée de la personne) : 1er appui = une **marque** lumineuse au sol, à
ses pieds (la spéciale reste prête) ; 2e appui = il est **téléporté sur la marque** (fumée au départ et à l'arrivée),
puis la recharge (6 s) part. Une seule marque ; changer de salle l'efface.

**2e spéciale (au choix chez le maître d'armes) : le Foo fighter** 🤼 (étape 521, demande du 24/12/2026 ; il remplace la Prise de lutte) :
le héros attrape l'ennemi le plus proche devant lui (2,6 m ; sinon tout autour, 2 m) et le **couche par terre**, puis lui donne **17 coups de poing**
très rapides (toutes les 0,07 s), chacun aux dégâts **d'un coup de la Rafale** (4,5, cartes de l'attaque chargée comprises), puis **3 gros coups** :
**× 4, × 16 et × 42**. Total sans bonus : **355 dégâts**. Le dernier coup crée une **onde de choc** qui **projette** tous les ennemis à **4 m** autour,
sauf la cible, qui reste **à terre 1 s**. Boss et mini-boss : seulement **étourdis**. Recharge **20 s**. Choix de Claude : le héros est invulnérable
pendant l'enchaînement (3 s) ; personne à saisir = spéciale rendue ; cible vaincue trop tôt = il passe tout de suite au dernier
coup. Animation commandée à l'atelier (`docs/ANIMATIONS_EPEE.md`).
**Étape 569 (demande du 25/12/2026)** : pendant l'enchaînement, le héros est **cloué au sol** : rien ne le déplace (ni le joystick, ni un ennemi, ni
un sol qui bouge), rien ne le blesse, **même pas une brûlure**, et il ne peut plus rouler. Un **sort** reste possible : il arrête la prise.

**3e spéciale (au choix) : la Poursuite lunaire** 🌙 (étape 430, demande du 21/12/2026) : le héros se **téléporte
derrière le dernier ennemi qu'il a projeté** (depuis moins de 3 s ; s'il y en a plusieurs, **d'abord celui qu'un coup
du combo a projeté**, puis le plus récent), l'**arrête net** dans son vol, puis enchaîne aussitôt le **Balayage
lunaire × 4** (48 dégâts, tout autour, sans recul ; × 3 avant l'étape 569). Recharge **3 s** (4 s avant). Aucun ennemi projeté : message « Aucun ennemi
projeté » et la spéciale reste prête. Qui a projeté, quand et par quel coup : retenu par `ProjectionEnnemi`.

**4e spéciale (au choix) : le Lotus** 🪷 (étape 555, demande du 25/12/2026, d'après la « fleur du lotus » de Rock Lee, dans Naruto) : le héros se
**téléporte sur un ennemi en l'air** (le plus proche, dans toute la salle), s'agrippe à lui, ils montent à 4 m, puis redescendent **la tête la première
en tournoyant**. **115 dégâts** pour lui (185 avant l'étape 560) ; l'**onde de choc** (4,5 m) inflige **60 dégâts** aux autres et les **projette** (5 m). Choix de Claude :
recharge **8 s** ; un ennemi **projeté** qui vole encore compte aussi ; intouchable pendant le vol (0,9 s), une roulade l'arrête ; personne en l'air =
spéciale rendue ; boss : seulement étourdi, puis mis en l'air. Animations et effets de l'atelier 3D : livrés et branchés aux étapes 557 et 558.

**Animations** : chaque coup a son nom d'animation (`Attaque.animation`, ex. « Taijutsu_Uppercut »), faites dans
**l'atelier 3D** sur le squelette du chevalier, toutes dans `res://modeles/animations/taijutsu.glb`
(`DescriptionModele.animations_en_plus`). **Livrées et intégrées à l'étape 422 (demande du 21/12/2026)** : 17
animations (les 15 de la commande + Taijutsu_Pied et Taijutsu_Poing, gestes de secours coup de pied / coup de poing).
La **Rafale** tourne **en boucle** (un tour par frappe, sans repartir du début à chaque relance, chez les coéquipiers
aussi). Le **Salto** et le **Retourné** font leur figure dans l'animation (le jeu ne fait plus tourner ni monter le
héros) ; le **Pied volant** est toujours soulevé par le jeu. Si le fichier manquait, le héros
jouerait un geste de secours (coup de poing, coup de pied, lancer...).

### Maîtrise des armes (progression permanente)
- Chaque arme compte ses **utilisations** : une attaque (combo, chargée ou spéciale) qui touche
  **au moins un ennemi pendant une partie** (le mannequin du hub ne compte pas).
- Les utilisations **débloquent de nouveaux coups de combo**. Pour l'épée :
  | Coup | Débloqué à | Description |
  |---|---|---|
  | Coup bondissant, X | dès le départ | le combo d'origine (2 coups ; le 3e se choisit) |
  | Les autres | 30 à 1100 utilisations | la liste est plus haut, « Première arme : l'épée » (étape 520) |
  Seuils volontairement rapides pour tester ; à ralentir au peaufinage.
- Le **niveau** d'une arme = 1 + le nombre de coups débloqués par l'utilisation.
- Un **combo contient au plus 3 coups, tous différents**.
- Le **maître d'armes**, un PNJ du hub (E ou B pour lui parler), liste toutes les armes et leur
  avancement, et permet de **placer** un coup débloqué dans un emplacement du combo (un coup déjà
  placé change de place) ou de **retirer** un coup (le combo garde au moins un coup).
- Seule l'utilisation fait progresser une arme (d'autres facteurs pourront s'ajouter plus tard).
- La progression est **sauvegardée sur l'appareil**, pour toujours (fichier `user://progression.cfg`).
- Un coup débloqué en partie est annoncé **discrètement** (étape 142, demande du 02/12/2026) : son nom
  s'affiche **en haut à droite** pendant 3 s puis s'efface ; il reste une **petite icône « ⚔ ! »** dans ce coin,
  et un **« ! » jaune flotte au-dessus du maître d'armes** dans le hub, tant que le coup n'a pas été vu dans
  son menu (il y est marqué ✨). Le coup est aussi rappelé dans le tableau de fin de partie.

**Le menu du maître d'armes (étapes 585 à 588, choix de la personne le 28/12/2026)** ; le style (Verre, or, noir fumé) n'a pas changé :
- **Un seul écran, plus d'onglets** : l'équipement reste visible en haut (arme, 3 coups, chargée, spéciale, sort), la liste défile dessous. Téléphone
  couché ou grand écran : deux colonnes (équipement à gauche, liste à droite). La croix et les autres boutons ne défilent jamais.
- **Le combo se voit d'un coup d'œil (étape 589, demande du 28/12/2026 : « un indicateur visuel pour le combo »)** : un seul cadre d'or réunit les
  3 coups, avec le mot « Combo » posé dans son trait et une petite flèche entre deux coups (éteinte si le suivant est vide). La case en or plein =
  celle qu'on est en train de changer.
- **Un toucher place le coup**, et la case suivante est choisie toute seule. Toucher encore la case en or la vide (le combo garde au moins un coup).
  Toucher une arme débloquée l'équipe ; une arme verrouillée se regarde seulement. « Combo d'origine » demande « Remettre ? ».
- **Étiquettes** sur chaque coup : À terre, En l'air, Projette, Attire, De loin, Brise ; et « Demande : ... » pour un coup qui a besoin d'un ennemi à
  terre, en l'air ou projeté.
- **Appui long sur un coup** : le héros, dans sa tenue du moment, le joue en 3D, en boucle, sur un squelette qui réagit. Sur un sort : ses niveaux.
- **Les sets (demande : « ajoute le fait de pouvoir sauvegarder des sets »)** : 6 places ; un set = arme + combo + spéciale + sort de départ. Toucher une
  place vide enregistre, toucher un set le porte. « Remplacer » et « Vider » demandent « Sûr ? ». Pas de nom à écrire (le clavier est pénible sur le
  web). Un coup ou un sort retiré du jeu depuis est remplacé par celui de base.
- **Refusées** (ne pas les reproposer) : filtres par effet, ligne du combo, coups secrets regroupés, comparer, essayer au mannequin, combos par arme.

### Sorts
- **Un seul sort à la fois**, lancé avec **L**, la **molette** ou **RB**, puis un temps de recharge.
  Il ne part pas pendant qu'un coup d'épée frappe, ni en roulade, ni étourdi ; il coupe la fin d'une attaque.
- Le **sort de départ** se choisit chez le **maître d'armes** (case « Sort » depuis l'étape 586, choix sauvegardé).
  Les sorts y sont **rangés par élément** dans des **sous-onglets** (étape 63 ; des titres à l'étape 41) :
  🔥 Feu, 💨 Vent, ⚡ Foudre, 💧 Eau... ; on ne voit que les sorts de l'onglet ouvert (au départ, celui de
  l'élément du sort de départ). L'élément d'un sort = `Sort.element`, sinon celui de son attaque (Surcharge : Foudre).
  Cet onglet recense tous les sorts : ce qu'ils font et leurs chiffres.
- Depuis l'étape 91 (01/12/2026), **on ne trouve plus de sort dans les trésors** : le sort est celui choisi
  chez le maître d'armes pour toute la partie (avant : un trésor pouvait le remplacer). Au pupitre du bac à
  sable, les sorts restent dans la liste pour les tester.
**Étape 501 (demande du 23/12/2026) : les dégâts de tous les sorts sont doublés**, à tous les niveaux : ce que le sort inflige lui-même, la
fée Rouquine et Âme sœur comprises. Pas doublés : la Brûlure, les gouttes du Mouillé, les orbes d'eau et les zones de feu (effets des
ÉLÉMENTS), les sorts sans dégâts (Surcharge, Fouet de l'Osa) et les sorts des ennemis. Buddy Concentration lance les mêmes sorts : ses
Torrents et ses Boules de feu sont doublés aussi. L'éclair des sorts (Ruée d'orage, Rouquine) a sa fiche, `eclair_sort.tres` (60).

| Sort | Effet | Recharge |
|---|---|---|
| 🔥 **Boule de feu** | Projectile qui explose à l'impact : **120 dégâts** (60 avant l'étape 501, 30 avant l'étape 208 : dégâts de tous les sorts doublés, demande du 05/12/2026 ; 20 avant l'étape 89) et brûlure dans un rayon de 2,5 m | **14 s** (étape 290, demande du 16/12/2026 ; 12 s de l'étape 89 à 289 ; 4 avant) |
| 💨 **Bourrasque** | Cône de vent de 5 m devant soi (70°) : **64 dégâts** (32 avant l'étape 501, 16 avant l'étape 208, 8 avant l'étape 203 : dégâts doublés deux fois, demandes du 05/12/2026) et très fort recul. **Dissipe les projectiles ennemis** présents dans le cône. **Étape 155** : se lance **à tout moment**, même pendant une roulade, une attaque ou une spéciale, **sans les couper** (pas quand on est étourdi) | 5 s |
| 💧 **Torrent** | Jet d'eau : **60 dégâts** (30 avant l'étape 501, 15 avant l'étape 208, 10 avant l'étape 198) et **Mouillé**. **2 utilisations** d'affilée (elles reviennent une par une) | **7 s** (4 s avant l'étape 228) |
| 🌩 **Surcharge** | Sort d'amélioration (foudre) : **+30 % de vitesse de déplacement et d'attaque pendant 5 s** (le personnage prend une teinte violette). Depuis l'étape 102, pendant la Surcharge, **chaque coup pose 1 charge de foudre en plus** (ou la foudre, si le coup n'en avait pas). Depuis l'étape 127 (demande du 02/12/2026), **tous les coups gagnent 10 % de la vitesse de déplacement en dégâts** : dégâts × (1 + 0,1 × vitesse par rapport à la normale) ; ex. +30 % de vitesse → +13 % de dégâts (niveau 3 : +14 % ; plus avec l'Agilité ou la Fureur). **Étape 209** (demande du 05/12/2026), à tous les niveaux : la **zone touchée par les coups de l'arme est 2 fois plus grande** (portée et largeur ×2, même angle ; projectiles et pièges de l'arme 2 fois plus gros) ; quand un coup frappe, la zone au sol **s'illumine** (couleur de la Surcharge, clignote) et **crépite de petits éclairs**, et la lame (ou sa traînée) s'allonge pendant l'attaque. Pas les sorts | 16 s (12 avant l'étape 56) |
| 🌟 **Fouet de l'Osa** (étape 219, demande du 06/12/2026) | **Sort neutre** (sans élément, sous-onglet « ⭐ Neutre » du maître d'armes) d'amélioration : à chaque lancer, **soigne de 10 % de la vie maximum**, puis pendant **7 s** : **+10 % de vitesse d'attaque**, **+10 % de vitesse de déplacement**, **+10 % de dégâts** (statut « Fouet de l'Osa » : `facteur_vitesse_attaque`, `facteur_vitesse`, `facteur_degats_infliges` ; soin par `Sort.part_soin_lanceur`). Choix du 06/12/2026 : 7 s, 30 s de recharge. **Niveaux 2 et 3 (étape 532, chiffres de Claude)** : soin 15 % et + 15 % partout pendant 8 s ; puis soin 20 %, + 20 %, 10 s, recharge 25 s. **Étape 234 (demande du 07/12/2026, choix « Bonus et soin »)** : le bonus ET le soin vont aussi à **tous les alliés présents** (Buddy, pas s'il est K.O.), chacun soigné de 10 % de **sa** vie maximum (`Sort.aux_allies`) | **30 s** |
| 🔥 **Embrasement** (étape 282, demande du 16/12/2026) | Les **Brûlures** des ennemis à moins de **7 m** s'embrasent d'un coup : chaque ennemi subit **40 dégâts + 12 par cumul de Brûlure** qu'il porte ; ses Brûlures sont **consumées**, puis l'explosion lui en pose **2** neuves. **Niv. 2** : 9 m, 60 dégâts + 18 par Brûlure, 3 Brûlures posées. **Niv. 3** (refait à l'étape 413, demande du 20/12/2026) : le héros **s'envole** (2,5 m), les **bras levés** au-dessus de la tête (animation « bras levés » de l'atelier 3D, en boucle, depuis l'étape 423 ; avant : une image figée de « Cheer »), et un **soleil de feu** se forme au-dessus de lui pendant **3 s** : il **avale les Brûlures de toute la salle** (les cumuls quittent les ennemis et volent vers lui en petites flammes ; une zone de feu du héros au sol compte pour 2 Brûlures et s'éteint), **50 au plus**. Plus il en avale, plus il grossit : ses **dégâts** vont de **60** (aucune Brûlure) à **600** (50 Brûlures), son **rayon** de **1,5 m** à **5 m**, et le soleil a **la taille de la zone qu'il va frapper**. Pendant ce temps, les commandes de déplacement dirigent un **cercle au sol** (choix de la personne : « cercle à diriger ») ; le bouton du sort le lance plus tôt (après 0,6 s). Au bout des 3 s, il tombe sur le cercle et explose (Brûlure posée). Le héros est intouchable pendant le sort. Exploit : 1 500 dégâts de brûlure ; 40 Essence | 10 s |
| 💧 **Résurgence** (étape 283, demande du 16/12/2026) | Une **source** jaillit du sol, là où est le joueur, pour **8 s** : une flaque de **3 m** ; les ennemis dans l'eau prennent **1 Mouillé par seconde**, et la source **crache une orbe d'eau toutes les 2 s** (elle retombe dans la flaque : soin si on la ramasse, et elle blesse l'ennemi qui la touche ; Kirin et Typhon s'en servent comme des autres). **Niv. 2** : 10 s, **5 m**, une orbe toutes les 1,5 s. **Niv. 3** : **7 m** (tailles de l'étape 530 : « 5 m » et « 7 m » demandés = la taille écrite dans le jeu, du centre au bord ; avant 4,5 et 5 m), et à la fin, la source **jaillit** : **80 dégâts et 3 Mouillé** à tous les ennemis dans l'eau. Pas de dégâts directs avant (le Mouillé à 5 cumuls fait jaillir ses gouttes). Exploit : ramasser 80 orbes d'eau ; 40 Essence. **La flaque (étape 522, demande du 24/12/2026)** : dans l'eau, tant qu'il **garde le bouton du sort appuyé**, le héros est une **flaque d'eau** qui glisse dans l'eau de la source (× 1,35 sa vitesse, jamais dehors) ; rien ne le touche ; les ennemis sous lesquels il passe perdent **10 PV/s**. **Niv. 2** : 20 PV/s, + 1 PV/s, une orbe par seconde. **Niv. 3** : 40 PV/s, + 2 PV/s, une orbe par seconde. **Étape 530 (demande du 24/12/2026)** : le sort se lance **pendant un combo sans le couper** ; avec plusieurs utilisations, **dans l'eau** le bouton change toujours le héros en flaque, **hors de l'eau** il pose une autre source ; l'eau est redessinée (reflets, vagues, écume, grand jet et petits jets). **La flaque mord (étapes 623 et 632, demandes du 30/12/2026)** : aux niveaux 2 et 3, la flaque se ramasse en grosse goutte, saute hors de l'eau et avale la tête de l'ennemi : toutes les 0,5 s, **20 dégâts au niv. 2, 40 au niv. 3**, + 1 Mouillé (au niv. 1, elle ne mord pas : 10 PV/s sous l'ennemi) | 19 s (14 s avant) |
| ⚡ **Paratonnerre** (étape 284, demande du 16/12/2026) | Une tige de métal plantée là où est le joueur, pour **8 s** : **chaque seconde**, la foudre tombe dessus et **saute sur les 3 ennemis les plus proches** (7 m) : **20 dégâts + 1 charge de foudre** chacun (5 charges = étourdi). **Frapper le paratonnerre avec l'arme** fait tomber **un éclair de plus** tout de suite (0,3 s au moins entre deux). Un cercle au sol montre sa portée. **Niv. 2** : 10 s, 4 ennemis, 28 dégâts. **Niv. 3** : un éclair toutes les **0,75 s**, sur 5 ennemis. Exploit : étourdir 30 ennemis avec la foudre ; 40 Essence | 14 s |
| 💨 **Envol** (étape 285, demande du 16/12/2026) | Un **bond de 8 m** (0,55 s) dans la direction du sort, **par-dessus les ennemis et les obstacles** : on retombe sur le sol où l'on peut marcher le plus proche du point visé. **Intouchable** pendant le saut (ni coups, ni projectiles, ni dégâts des malus). À l'atterrissage, une **onde de vent de 4 m** : **40 dégâts** et un grand recul (élément Vent : chaque ennemi repoussé compte pour Vent arrière, Collision...). **Niv. 2** : 10 m, onde de 5 m, 60 dégâts. **Niv. 3** : **deux bonds** d'affilée (2 utilisations). Exploit : faire 400 roulades ; 40 Essence | 8 s |
| ⚡ **Ruée d'orage** (étape 286, demande du 16/12/2026) | Une **ruée de 7 m** (10 m à l'étape 286, 5 m à l'étape 290 : portée ÷ 2, puis + 2 m à l'étape 291, demandes du 16 et du 17/12/2026) tout droit (0,25 s) dans la direction du sort, arrêtée avant un mur. **Intouchable** pendant la ruée ; le héros **traverse les ennemis** : chacun reçoit **180 dégâts** (une fois). À l'arrivée, une **explosion de foudre de 3 m** : encore **180 dégâts** (choix de la personne : « 90 + 90 », doublés à l'étape 501 : un ennemi traversé puis pris dans l'explosion prend 360). Chaque coup pose 1 charge de foudre. **Niv. 2** : 8 m (12 à l'étape 286, 6 à l'étape 290), 240 + 240, explosion de 4 m. **Niv. 3** : les ennemis traversés sont aussi **étourdis**. Exploit : infliger 6000 dégâts avec les sorts ; 40 Essence | 12 s |
| ✨ **Rouquine** (étape 288, demande du 16/12/2026) | Une **fée de feu** (une **invocation** : l'Os du compagnon la renforce) vole près de l'épaule du héros **8 s** et tire **chaque seconde** une petite boule de feu sur l'ennemi le plus proche (11 m) : **24 dégâts** (12 avant l'étape 501, 8 avant l'étape 291, demande du 17/12/2026) + Brûlure ; depuis l'étape 291, ses tirs sont **plus fins** (boule, traînée et éclat d'impact plus petits). **Si le héros est touché, la fée disparaît** ; la **recharge (20 s) démarre quand elle disparaît**. **Niv. 2** : elle reste **12 s** ; **toutes les 4 s**, un **champ électrique** autour d'elle (4 m) : **120 dégâts** (60 avant l'étape 501, 30 avant l'étape 291), **sonne** (1 s) et pose **3 charges de foudre**. **Niv. 3** : **16 s**, un tir **toutes les 0,5 s**, champ de **120 dégâts** et **5 charges** ; **toutes les 8 s** (choix de la personne : à 8 s et à 16 s), une **colonne de feu** jaillit sous chaque ennemi à moins de 6 m du héros : **600 dégâts**. **Étape 294 (demande du 17/12/2026) : RELANCE** : avec une utilisation en plus (objets, cartes), relancer le sort pendant que la fée est là **soigne le héros de 10 % de ses PV max**, donne **8 s de plus** à la fée, **+15 % de vitesse d'attaque** (tirs, champs, colonnes et pouvoirs) et **+1 niveau de fée** (4 au plus ; au-delà, seulement le soin, le temps et la vitesse). **Fée niv. 2** : **toutes les 2 s**, des **éclairs** tombent sur les ennemis à moins de 7 m du héros (4 au plus, 60 dégâts + 1 charge de foudre). **Niv. 3** : **toutes les 5 s**, **10 gouttes** d'eau qui filent vers les ennemis (24 dégâts chacune, élément eau). **Niv. 4** : **toutes les 8 s**, 🐸 **Métamorphose** : l'ennemi le plus solide à moins de 9 m (jamais un boss ni un mini-boss) devient une **grenouille 4 s** : il n'attaque plus, ne bouge plus (la grenouille sautille sur place) et prend **deux fois plus de dégâts**. Exploit : vaincre 300 ennemis en feu ; 40 Essence | 20 s |
| 💜 **Âme sœur** (étape 289, demande du 16/12/2026) | Sort **neutre**. Invoque **Âme sœur**, une **magicienne alliée** (une **invocation** : l'Os du compagnon la renforce) qui **reste jusqu'à sa mort** et **suit le héros de salle en salle** (choix de la personne). Elle a **50 % des PV max du héros** et profite de sa **vitesse d'attaque**. **Étape 292 (demande du 17/12/2026)** : elle **tire de loin** (un ennemi à moins de 4 m : elle **recule** d'abord, 1,5 s au plus, puis tire) et **esquive** : un ennemi tout près prépare un coup qui peut l'atteindre, un tireur la vise, un tir ennemi fonce sur elle, ou un cercle de boss va tomber sous ses pieds → elle se **téléporte à 5 m** (son sort de déplacement, **toutes les 6 s**, durée choisie par Claude ; aussi quand un ennemi se colle à elle), sinon elle **court de côté** (0,35 s). Une esquive annule le coup qu'elle préparait. Elle tire à distance un **combo neutre de 4 coups** (trait 56, trait 56, éventail 3 × 40, orbe qui explose 160 : dégâts × 2 à l'étape 501, et déjà **× 2** à l'étape 291, demande du 17/12/2026) ; **niv. 1 : 2 coups seulement**. **Tant qu'elle est là, le sort sert à ÉCHANGER les places** du héros et d'Âme sœur (une fois **toutes les 10 s** ; depuis l'étape 291, cette attente est **montrée sur le bouton du sort** comme une recharge) : **explosion de 100** là où était le héros. **À sa mort, la recharge (30 s) démarre.** **Niv. 2** : 3e coup ; explosion **2 fois plus grande** ; sort **Bouclier** (bloque le 1er coup reçu, posé sur elle ET le héros quand l'un des deux est à 50 % de PV ou moins ; **toutes les 20 s au plus**, choix de la personne). **Niv. 3** : 4e coup ; explosion **2 fois plus forte (200)** ; sort **Météorite** toutes les **15 s** ; **étape 293 (demande du 17/12/2026 : « niveau 20 », c'est-à-dire le niveau 3 du sort, proposé au niveau 20 du héros)** : sort **Sanctuaires** : **2 zones de 5 m de diamètre**, une sous le héros, une sous Âme sœur (à 4,5 m au moins l'une de l'autre), qui durent **8 s** : le **héros et les invocations** (Buddy, Âme sœur) qui s'y tiennent **ne perdent pas de vie** (coups et dégâts des malus ; les malus sont quand même posés) ; lancé quand un combat a lieu, **toutes les 20 s au plus** (Météorite : 1 000 dégâts, 500 avant l'étape 501, 250 avant l'étape 291 ; sur le groupe d'ennemis le plus serré près du héros). Exploit : vaincre 5 boss ou mini-boss ; 40 Essence | 30 s (après sa mort) |
- **Rouquine, ce qu'on voit d'elle** (étape 571, demande du 25/12/2026) : tant qu'elle est là, un **carré orange** au début de la ligne des bonus
  montre le **temps qu'il lui reste** (il se vide, les secondes sont écrites, il clignote à la fin) ; dès le **niveau de fée 2**, **5 petites sphères
  rouges** tournent autour d'elle (gardées aux niveaux 3 et 4 : choix de Claude).
- **Sorts « à effet »** (étape 282) : un sort peut poser une scène qui fait tout le travail (`Sort.scene_effet`,
  classe `EffetSort`) au lieu d'une simple zone ou d'un projectile. Base des sorts de la demande du 16/12/2026
  (Embrasement, Résurgence, Paratonnerre, Envol, Ruée d'orage, vol de la Boule de feu niv. 3, Rouquine, Âme sœur).
- **Cercle magique des canalisations** (étape 416, demande du 20/12/2026) : tout sort, ennemi ou allié qui
  **canalise** (il reste occupé un moment à préparer ou tenir un sort) a un **cercle magique** qui tourne au sol sous
  lui, et **sa cible** en a un aussi (plus petit), de la couleur du sort ; ils disparaissent quand la canalisation
  s'arrête. Aujourd'hui : The Lover (Lien d'amour, Flèche du cataclysme), le Marché noir (Kirin 2, Pierre traqueuse ;
  sous le héros pendant son envol), le héros (soleil d'Embrasement niv. 3, vol de la Boule de feu niv. 3). **Règle :
  toute nouvelle canalisation pose ces cercles.**
- **Images** : chaque sort et chaque objet a un **emoji** (cartes, menus, bouton tactile du sort).
- **Niveaux des sorts** (étapes 58 à 62, demandés le 30/11/2026) : niveau 2 au niveau 10 du joueur, niveau 3 au
  niveau 20 (voir « Amélioration du sort » plus bas).

  | Sort | Niveau 2 | Niveau 3 |
  |---|---|---|
  | 🔥 Boule de feu | **2 boules en plus tournent** autour de la première (1,1 m) | En plus : **explosion plus grande** (3,5 m au lieu de 2,5), **zone de feu** au sol (3 s), et chaque boule **se divise en 3 éclats** (48 dégâts depuis l'étape 501, 24 avant ; petite explosion) qui s'éloignent de la cible (ils ne se divisent pas). **Étape 287 (demande du 16/12/2026)** : le niveau 3 devient un **vol** : le héros s'envole **5 s**, **intouchable** ; ses **déplacements bougent un curseur** au sol (cercle = taille de l'explosion, 1,5 à 11 m du héros, sur le sol où l'on marche) ; le **bouton du sort tire** cette attaque du ciel vers le curseur (**3 tirs au plus**, 0,3 s entre deux) ; les tirs **ne sont plus arrêtés par les murs** et explosent en arrivant au curseur (ou sur un ennemi en chemin). Après le 3e tir (0,4 s plus tard) ou au bout des 5 s, le héros **retombe** et le sort s'arrête ; la **recharge (14 s depuis l'étape 290) démarre à l'atterrissage**. **Étape 290 (demande du 16/12/2026)** : pendant le vol, **la caméra suit le curseur** (puis revient sur le héros à l'atterrissage) ; le curseur va **50 % plus vite** (16,5 m/s) ; ce niveau n'a qu'**une utilisation** : chaque **utilisation en plus** gagnée (objets, cartes : Focus...) donne, à chaque lancer, **+1 tir** et **+1 s de vol** (choix de la personne : bonus permanent). **Étape 423 (demande du 21/12/2026)** : pendant tout le vol, le héros garde les **bras levés** (animation de l'atelier 3D) ; il les baisse pour redescendre (le Marché noir aussi, pendant son envol) |
  | 🌩 Surcharge | Vitesse d'attaque **+40 %** (au lieu de 30) ; chaque ennemi vaincu pendant l'effet le **prolonge de 1 s** ; **+15 % de dégâts** (demande du 07/12/2026) | Attaque **+50 %**, déplacement **+40 %** ; chaque ennemi vaincu le **prolonge de 2 s** ; **+30 % de dégâts** (demande du 07/12/2026) |
  | 💨 Bourrasque | Vent sur **180°**, **200 %** des dégâts (128 depuis l'étape 501) ; puis le vent **souffle encore 2 fois** (1 par seconde, devant le joueur, 100 % = 64 dégâts, dissipe aussi les projectiles) | Vent sur **160°**, **300 %** (192) ; puis **3 souffles** (1 par seconde, 200 % = 128) |
  | 💧 Torrent | **2 cumuls** de Mouillé par jet ; **1 orbe d'eau derrière** le joueur au lancer, et **2 à côté de l'ennemi touché** | **4 cumuls** ; 1 orbe derrière, **3 autour** de l'ennemi touché ; **3 s après chaque lancer, toutes les orbes d'eau explosent**, chacune en **3 gouttes** (12 dégâts depuis l'étape 225) vers les ennemis les plus proches |

- **Effets graphiques des sorts (choix du 21/12/2026)** : sur les propositions du jour, la personne a retenu **17 idées**
  (**1b, 1c, 2a, 2b, 4b, 5a, 5b, 6a, 6b, 8a, 8b, 10a, 10b, 11b, 11c, 12a, 12c** : impact et colonne de la Boule de feu,
  éclair et silhouettes de la Surcharge, gerbe du Torrent, fouet et fils du Fouet de l'Osa, colonnes et anneau de
  l'Embrasement, chute et grésillement du Paratonnerre, sillon et silhouettes de la Ruée d'orage, couronne et éclat de
  la Rouquine, apparition et échange d'Âme sœur). Elles sont **faites dans l'atelier 3D** (la personne lui transmet
  la commande `docs/EFFETS_SORTS.md`), puis intégrées dans le jeu ; les silhouettes (2b, 10b) seront faites en code.
  **Intégrées le 21/12/2026 (étapes 434 à 438)** : la Boule de feu (les 3 niveaux) a son propre projectile
  (`boule_de_feu_sort.tscn`, impact de l'atelier) ; le Pyromancien, le Marché noir et la Rouquine gardent l'ancienne
  boule. L'éclair et les étincelles de la Surcharge ne sont que pour la Surcharge (pas l'aura du Plasma). Les
  silhouettes (couleur du sort, 0,35 à 0,4 s, plus pâles et plus petites en s'effaçant) : une toutes les 0,1 s quand
  le héros court en Surcharge, une toutes les 0,04 s pendant la Ruée d'orage. Colonne de l'Embrasement : sur chaque
  ennemi touché, 1 m (sans Brûlure) à 3 m (10 Brûlures). L'éclat en braises de la Rouquine joue à chaque départ de la
  fée (héros touché, fin du temps). Sans un fichier de l'atelier, chaque sort garde son ancien effet.
- **Tenue Boxeur thaï (21/12/2026, étape 433)** : le héros du Taijutsu fait par l'atelier (torse nu, short rouge, gants
  et bandeau noirs) est une **tenue** de plus chez Zango (onglet Sapologie), utilisable avec **toutes les armes** (il
  tient l'épée du chevalier et le kunai). Choix de la personne.
- **Saut en vrille (21/12/2026, étape 432)** : l'animation de l'atelier devient un **nouveau coup du combo de l'épée**
  (débloqué chez le maître d'armes après 1 100 utilisations) : 2 frappes, 18 dégâts chacune, le héros avance de 4 m.
  Choix de la personne.

### Objets
- Passifs, gardés jusqu'à la fin de la partie (tout repart à zéro au hub). Un objet ne se possède qu'une fois.
- On les trouve dans les **trésors** et chez le **Shopper** (prix en or ci-dessous, **doublés** à l'étape 39).
**Familles d'objets** (étape 122, demandées le 02/12/2026) : chaque objet appartient à une famille, affichée
sur sa carte (« OBJET · FEU »), dans l'inventaire (un titre par famille) et chez le voyageur D.D :
- 🔥 **Feu** : Bottes de braise, Braise contagieuse, Braises tenaces, Chandelle infernale, Cœur de volcan,
  Écaille de dragon, Lame ardente ;
- 💧 **Eau** : Amulette des marées, Anneau des marées, Fiole d'averse, Source vive, Larme d'ondine ;
- 💨 **Vent** : Œil du cyclone, Roulade tempête, Plume du vent, Aimant brutal, Siphon, Voile du zéphyr,
  Quilles de Borée ;
- ⚡ **Foudre** : Arc électrique, Conducteur, Boucle d'Enel, Mjölnir, Transformateur,
  Essence de poursuite, Tambour de Raijin, Pile de Volta ;
- **Neutre** : Talon d'Achille, Baguette vorace, Baume du guérisseur, Coupe du vainqueur, Éclat de rage, Gantelets de force,
  Lentille du mage, Marteau sonnant, Parchemin d'écho, Sablier ensorcelé, Sangsue, Coup de grâce, Talisman étoilé,
  Sablier complice, Os du compagnon, Médaille du maître d'armes.

| Objet | Catégorie | Effet | Prix |
|---|---|---|---|
| 🏆 Coupe du vainqueur | Effet déclenché | Chaque ennemi vaincu rend 4 PV | 80 |
| 🗡 Lame ardente (refaite à l'étape 218, demande du 06/12/2026) | Effet déclenché | **Tous les 6 coups de l'arme qui touchent** (combo, chargée, spéciale ; un coup qui touche 3 ennemis compte 3 fois), le joueur reçoit le **Bouclier de feu pendant 3 s** (le même que Doux foyer : dégâts directs reçus ET infligés -30 %). Choix du 06/12/2026 : 6 coups, 3 s, même bouclier. Avant l'étape 218 : le 3e coup du combo enflammait | 100 |
| 🦠 Braise contagieuse | Effet déclenché | Un ennemi qui meurt passe ses brûlures à l'ennemi le plus proche (8 m) | 80 |
| 🩸 Sangsue | Effet déclenché | Chaque malus posé sur un ennemi (brûlure, charge de foudre, étourdissement) rend **1 PV**, et (étape 54) **chaque dégât qu'un malus inflige ensuite** (chaque seconde de brûlure) rend aussi **1 PV** | 90 ; **étape 255 (demande du 11/12/2026)** : plus de soin quand un malus agit (`aussi_quand_il_agit` décoché), ni quand une **zone au sol** pose un malus (`ZoneElement.pose_en_cours`) : seulement les malus posés par les coups ; **étape 439 (demande du 22/12/2026)** : **1 PV par seconde au maximum** |
| ⚡ Arc électrique | Effet déclenché | Toucher un ennemi chargé de foudre : les **2 ennemis les plus proches** de lui subissent **5 dégâts** (étape 169 ; avant : le plus proche, 1 dégât par charge ; sans étourdir, sans réaction en chaîne) | 90 |
| 📿 Boucle d'Enel (étape 170, demande du 03/12/2026) | Effet déclenché | Chaque ennemi que le joueur **étourdit** lui donne **+10 % de vitesse d'attaque** pendant **5 s** (statut « Boucle d'Enel », **3 cumuls** au plus = +30 % ; chaque étourdissement relance les 5 s) | 80 |
| ☠ Coup de grâce (étape 175, demande du 03/12/2026) | Neutre | Les coups du joueur font **2 fois plus de dégâts** aux ennemis **étourdis** (statut Étourdi ; pas Sonné, ni les dégâts dans le temps) | 90 |
| 🌟 Talisman étoilé (étape 269, demande du 11/12/2026) | Neutre | Les coups du joueur (arme, sorts, projectiles) font **+1 % de dégâts par niveau neutre** ⭐ (nombre de cartes neutres prises : niveau 20 = +20 %) | 80 |
| ⌛ Sablier complice (étape 271, demande du 11/12/2026) | Neutre | Les **bonus** des sorts **neutres** du joueur (Fouet de l'Osa : sur lui et sur Buddy) et des **sorts de Buddy** durent **50 % plus longtemps** (7 s → 10,5 s). Les coéquipiers en coop gardent la durée normale | 80 |
| 🦴 Os du compagnon (étape 275, demande du 11/12/2026) | Neutre | Les **invocations** du joueur (Buddy) ont **+20 %** de PV max, de dégâts (coups, sorts et pouvoirs), de vitesse de déplacement et de vitesse d'attaque | 80 |
| 🌩 Mjölnir (étape 170, demande du 03/12/2026) | Effet déclenché | Chaque ennemi que le joueur **étourdit** reçoit **un éclair** (une fois par étourdissement) : **30 dégâts + 1 charge de foudre** (coup du joueur, partie -1 ; `donnees/attaques/eclair.tres`) | 90 |
| ⏳ Braises tenaces | Élémentaire | Brûlure +2 s | 70 |
| ⌛ Sablier ensorcelé | Élémentaire | Les malus posés sur les ennemis (brûlure, charges de foudre, mouillé) **durent deux fois plus longtemps** ; **pas les étourdissements** depuis l'étape 174 | 100 |
| 🔋 Conducteur | Élémentaire | 2 charges de foudre par coup au lieu d'1 | 90 |
| ⚙ Transformateur (étape 180, demande du 03/12/2026) | Foudre | Le joueur gagne **10 % de sa vitesse de déplacement actuelle en vitesse d'attaque** : +10 % à vitesse normale, +13 % s'il va 30 % plus vite (Agilité, Surcharge, Vent arrière...). Calculé à chaque instant (`Joueur.facteur_vitesse_attaque`) ; accélère les coups et la charge de l'attaque chargée | 90 |
| 🧿 Amulette des marées | Élémentaire | 2 cumuls de **Mouillé** par coup d'eau au lieu d'1 (les ennemis éclatent deux fois plus vite) | 90 |
| 🧪 Fiole d'averse | Effet déclenché | Quand une **attaque ou un sort** touche un ennemi **déjà mouillé** (avant le coup), **1 goutte d'eau** jaillit de lui vers l'ennemi le plus proche (12 dégâts depuis l'étape 225, 6 avant ; sur lui-même s'il est seul). Les gouttes ne déclenchent rien (pas de réaction en chaîne) | 90 |
| 🔮 Lentille du mage | Projectiles | Les **projectiles des sorts et des éléments** (boule de feu, torrent, gouttes d'eau du Mouillé...) font **+50 % de dégâts**. Pas ceux de l'arme (shurikens, kunai, pièges de l'arme de jet) | 90 |
| 🐉 Écaille de dragon | Zone | Dans une **zone de feu** (Bottes de braise, Boule de feu niv. 3, Tempête de fuego 2), le joueur regagne **1 PV toutes les 0,5 s** (une seule fois même dans plusieurs zones) | 90 |
| 🌋 Cœur de volcan | Zone | Dans une **zone de feu**, les **coups de feu** du joueur font **+20 % de dégâts** (pas la brûlure dans le temps) | 90 |
| 🔨 Marteau sonnant (étape 96) | Neutre | Les **étourdissements** que le joueur pose sur les ennemis durent **2 fois plus longtemps** (foudre : 3 s au lieu de 1,5 depuis l'étape 225 ; le Sablier ne les allonge plus depuis l'étape 174) | 90 |
| 🕯 Chandelle infernale (étape 96) | Feu | La **brûlure** que pose le joueur peut monter jusqu'à **15 cumuls** au lieu de 10 (**+5**, depuis l'étape 164 ; avant : 20 cumuls) | 90 |
| 💥 Éclat de rage (étape 104) | Effet déclenché | Chaque fois que le joueur **étourdit** un ennemi, il gagne **1 cumul de Fureur** (+15 % de vitesse de déplacement et d'attaque par cumul, 10 au plus, -1 cumul toutes les 3 s ; **3 au plus pour le héros** depuis l'étape 249, demande du 10/12/2026 : `Statut.cumuls_max_joueur`) | 90 |
| 🧲 Aimant brutal (étape 104) | Effet déclenché | Chaque ennemi **déplacé** par le joueur (repoussé ou attiré par le vent : combo, Bourrasque ; poussé par la Roulade tempête ; ou un coup de recul 14 ou plus ; depuis l'étape 517, aussi chaque ennemi **projeté**) subit **40 dégâts** (20 avant) | 90 |
| 💍 Anneau des marées (étape 113) | Effet déclenché | Quand le **dernier coup du combo** touche un ennemi, **3 gouttes d'eau** jaillissent de lui (pour chaque ennemi touché) et filent vers les ennemis les plus proches | 90 |
| 💙 Source vive (étape 85) | Effet déclenché | À **chaque soin reçu** (orbe, Sangsue, Coupe, Vigueur...), une **goutte d'eau** jaillit du joueur et file vers l'ennemi le plus proche (12 dégâts depuis l'étape 225 ; 15 m au plus ; une goutte toutes les 0,3 s au plus) | 90 |
| 💧 Larme d'ondine (étape 199, demande du 05/12/2026) | Eau | **+50 PV maximum** (et 50 PV soignés tout de suite) | 90 |
| 🩹 Baume du guérisseur (étape 118) | Soin | **Chaque soin reçu rend 1 PV de plus** (orbes d'eau, fontaine, Coupe, Sangsue, Vigueur...) ; le « +PV » affiché en tient compte | 70 |
| 🪄 Baguette vorace | Sort | Chaque ennemi que le joueur **achève** retire de l'attente de son sort **10 % de la recharge totale** (ex. Boule de feu, 14 s depuis l'étape 290 : 1,4 s de moins ; étape 218, demande du 06/12/2026 ; 30 % de l'étape 90 à l'étape 217 ; avant : 1 utilisation rendue) | 90 |
| 📜 Parchemin d'écho | Sort | Les **sorts offensifs** ont **une utilisation de plus** (Torrent : 3 ; boule de feu, bourrasque : 2). Sans effet sur un sort d'amélioration (Surcharge) ; proposé seulement si le sort actuel est offensif | 90 |
| 🌑 Siphon (étape 165, demande du 03/12/2026) | Combo | Le **3e coup du combo** donne l'**Aspiration** (2 s) à l'ennemi touché | 70 |
| 🌀 Œil du cyclone | Élémentaire | (Vent : recul +50 % jusqu'à l'étape 164, retiré à la demande du 03/12/2026.) **Étape 155** : un ennemi que le joueur déplace et qui heurte aussitôt un mur ou un autre ennemi est **Sonné 0,5 s** (immobilisé ; à part de l'Étourdi : ni bloqué par sa résistance de 10 s, ni ne la déclenche) | 60 |
| 👢 Bottes de braise | Roulade | La roulade laisse une traînée de feu | 100 |
| 🌪 Roulade tempête | Roulade | La roulade va **1,5 fois plus loin** (6 m, en 0,42 s au lieu de 0,35 ; étape 203, demande du 05/12/2026 ; avant : 2 fois, 8 m en 0,49 s depuis l'étape 95) et repousse les ennemis traversés | 80 |
| 🧤 Gantelets de force | Roulade | Chaque roulade donne **1 cumul de Force** (10 au plus, perdus 5 s après le dernier gagné, affichés « Force 3/10 » au-dessus du joueur). **Chaque attaque de l'arme** (combo, chargée ou spéciale ; **pas les sorts**, étape 45) en dépense **un seul** (étape 64 ; avant : tous) : **+30 % de dégâts** sur tous ses coups (projectiles compris) | 90 |
| 🪶 Plume du vent | Roulade | Une roulade coûte **2 fois moins d'énergie** (25 au lieu de 50 ; étape 594, demande du 28/12/2026 ; avant : 1 roulade de plus d'affilée) | 90 |
| 🔋 Pile de Volta (étape 611, demande du 29/12/2026 ; nom et prix choisis par Claude) | Foudre | **+100 d'énergie maximum** (300 → 400), jusqu'à la fin de la partie ; les 100 en plus arrivent pleins. La léthargie dure toujours 4 s. 35 Essence chez la Collectionneuse | 90 |
| 🦶 Talon d'Achille (étape 591, demande du 28/12/2026) | Neutre | **+50 % de dégâts aux ennemis à terre**, boss compris (BREAK) : coups, sorts et malus qui durent (Brûlure). Un ennemi encore en l'air ne compte pas | 90 |
| 💨 Voile du zéphyr (étape 205, demande du 05/12/2026) | Roulade (Vent) | L'**invulnérabilité de la roulade dure 50 % plus longtemps** : 80 % de la roulade normalement, 120 % avec l'objet (toute la roulade, puis encore 0,07 s après, pendant laquelle le héros reste blanchi). Disponible dès le départ jusqu'à l'étape 207 ; depuis, à débloquer chez la Collectionneuse (35 Essence) | 90 |

### Progression entre les parties : l'Essence et la Collectionneuse (étape 15)
- **L'Essence** est la monnaie **permanente**. Elle est lâchée par les ennemis vaincus **pendant une
  partie** : 1 par ennemi, 2 par élémentaire, 15 pour le mini-boss. Ce sont des gouttes bleues
  lumineuses, ramassées automatiquement comme l'or. Pas d'Essence dans la salle d'essai.
- **On garde toute l'Essence gagnée**, mort ou victoire, et une **victoire donne une prime de 25**.
- L'or reste la monnaie **de la partie** (Shopper) et repart à zéro.
- On la dépense chez **la Collectionneuse**, un nouveau personnage du hub, pour **débloquer** :
  | Contenu | Prix (Essence) |
  |---|---|
  | Arme de jet | 60 |
  | Taijutsu | 80 |
  | Sort Bourrasque | 30 |
  | Coupe du vainqueur | 15 |
  | Œil du cyclone, Roulade tempête | 20 |
  | Braises tenaces, Conducteur | 25 |
  | Bottes de braise, Lame ardente | 30 |
  | Braise contagieuse | 25 |
  | Arc électrique | 30 |
  | Plume du vent | 25 |
  | Sangsue | 30 |
  | Sort Torrent | 35 |
  | Sablier ensorcelé | 35 |
  | Amulette des marées | 30 |
  | Parchemin d'écho | 40 |
  | Lentille du mage | 35 |
  | Fiole d'averse | 35 |
  | Gantelets de force | 35 |
  | Baguette vorace | 40 |
  | Écaille de dragon, Cœur de volcan, Source vive, Marteau sonnant, Chandelle infernale, Éclat de rage, Aimant brutal, Anneau des marées, Baume du guérisseur | 35 |
  | Sort Surcharge | 40 |
  | Sort Fouet de l'Osa (étape 219 ; exploit : lancer 60 sorts) | 40 |
  | Sort Embrasement (étape 282 ; exploit : 1 500 dégâts de brûlure) | 40 |
  | Sort Résurgence (étape 283 ; exploit : ramasser 80 orbes d'eau) | 40 |
  | Sort Paratonnerre (étape 284 ; exploit : étourdir 30 ennemis avec la foudre) | 40 |
  | Sort Envol (étape 285 ; exploit : faire 400 roulades) | 40 |
  | Sort Ruée d'orage (étape 286 ; exploit : infliger 6000 dégâts avec les sorts) | 40 |
  | Sort Rouquine (étape 288 ; exploit : vaincre 300 ennemis en feu) | 40 |
  | Sort Âme sœur (étape 289 ; exploit : vaincre 5 boss ou mini-boss) | 40 |
  | Siphon, Boucle d'Enel, Mjölnir, Coup de grâce, Transformateur | 35 |
  | Larme d'ondine, Voile du zéphyr (étape 207, demande du 05/12/2026) | 35 |
  | Talisman étoilé (étape 269), Sablier complice (étape 271), Os du compagnon (étape 275) : dès le départ | 35 |
- **Règle (demande du 05/12/2026)** : **chaque nouvelle arme, chaque nouveau sort et chaque nouvel objet
  est ajouté à la Collectionneuse** (`donnees/collection/catalogue.tres`), pour que ses onglets soient
  toujours complets. Seuls l'épée et la Boule de feu (le départ) n'y sont pas.
- **Au départ** : l'épée et le sort Boule de feu seulement, **aucun objet**. Les bonus d'éléments
  (cartes de niveau) restent tous disponibles.
- Ce qui n'est pas débloqué n'apparaît ni dans les coffres ni chez le Shopper, et ne peut pas être
  choisi chez le maître d'armes (affiché « verrouillé »).
- Un **coffre sans aucun trésor à proposer** donne **10 Essence** à la place. Le **Shopper ne vient pas**
  s'il n'a rien à vendre.
- L'Essence possédée s'affiche en haut de l'écran, à côté de l'or ; « Essence gagnée » apparaît
  dans le tableau de fin de partie.
- Liste et prix : `donnees/collection/catalogue.tres` (ce qui n'y est pas est gratuit).
- **Rangement du menu** (étape 206, demande du 05/12/2026 : plus lisible) : 3 **onglets** (Armes, Sorts,
  Objets), puis pour les sorts et les objets des **sous-onglets par élément** (🔥 Feu, 💧 Eau, 💨 Vent,
  ⚡ Foudre, Neutre ; seulement ceux qui ont quelque chose). Chaque onglet affiche « débloqués / en tout »
  (« Objets 12/32 », ✨ devant s'il cache un exploit tout juste réussi). Dans un sous-onglet, les cartes
  sont groupées sous des titres : **À débloquer**, **Exploits à réussir**, **Déjà débloqués** (cartes
  plus petites). À l'ouverture, le menu s'ouvre sur l'onglet et l'élément où l'on peut **acheter quelque
  chose tout de suite** (sinon où il reste quelque chose à débloquer). Choix faits sans demander : pas
  de sous-onglet « Tout », pas de sous-onglets pour les armes (une seule à débloquer).
- **Onglet « 💎 À acheter »** (étape 207, demande du 05/12/2026) : le **premier onglet** réunit tout ce
  qu'on peut acheter maintenant (exploit réussi, pas encore débloqué), armes, sorts et objets mélangés,
  **sans sous-onglets** : groupés par sorte (Armes, Sorts, Objets), du moins cher au plus cher. Son
  texte dit combien il y en a (« 💎 À acheter (5) ») ; caché s'il n'y a rien. Ce qu'on vient d'acheter
  y reste jusqu'à la fermeture du menu, en bas, sous « Tout juste débloqués » (pour voir sa carte faire
  la fête). Il s'ouvre en premier dès qu'il y a quelque chose à acheter. Sur un téléphone, le nombre de
  chaque onglet passe sous son titre, pour que les 4 onglets tiennent sur la largeur.
- **Les exploits** (étape 144, demande du 02/12/2026) : la plupart des choses de la Collectionneuse
  demandent d'abord un **exploit**. Choix du 02/12/2026 : les exploits se **cumulent d'une partie à
  l'autre** ; une fois réussi, la chose **s'achète toujours en Essence** ; avant, elle s'affiche en
  **mystère « 🗝 ??? »** (nom caché) avec l'exploit et la progression (« 37 / 100 »). Un exploit réussi
  affiche « 🏆 Exploit réussi ! » en haut à droite, la chose révélée est marquée ✨, et un « ! » flotte
  au-dessus de la Collectionneuse jusqu'à la prochaine visite. Rien ne compte hors d'une partie (hub,
  salle d'essai). Ce qui était déjà acheté reste acquis.
  | Chose | Exploit |
  |---|---|
  | Coupe du vainqueur, Œil du cyclone, Roulade tempête, Braises tenaces, Conducteur, Siphon, Boucle d'Enel, Mjölnir, Coup de grâce, Transformateur (35 Essence) | aucun (dès le départ) |
  | Arme de jet (Kunai explosif) | vaincre un boss ou un mini-boss |
  | Taijutsu | vaincre 150 ennemis |
  | Sort Bourrasque | repousser ou attirer 50 ennemis |
  | Sort Surcharge | poser 100 charges de foudre |
  | Sort Torrent | mouiller des ennemis 100 fois |
  | Lame ardente | enflammer des ennemis 100 fois |
  | Bottes de braise | faire 150 roulades |
  | Braise contagieuse | vaincre 30 ennemis en train de brûler |
  | Chandelle infernale | infliger 1000 dégâts de brûlure |
  | Écaille de dragon / Cœur de volcan | rester 60 s / 180 s dans une zone de feu |
  | Source vive | se soigner de 100 PV avec les orbes d'eau |
  | Fiole d'averse | mouiller des ennemis 250 fois |
  | Amulette des marées | faire éclater 30 ennemis mouillés |
  | Anneau des marées | ramasser 50 orbes d'eau |
  | Arc électrique | poser 250 charges de foudre |
  | Marteau sonnant | étourdir 50 ennemis avec la foudre |
  | Éclat de rage | garder des ennemis étourdis 120 s au total |
  | Plume du vent / Gantelets de force | faire 300 / 600 roulades |
  | Aimant brutal | repousser ou attirer 200 ennemis |
  | Sangsue | poser 300 malus |
  | Sablier ensorcelé | vaincre 300 ennemis |
  | Baume du guérisseur | être soigné de 300 PV (sans les fontaines) |
  | Parchemin d'écho / Baguette vorace | lancer 100 / 250 sorts |
  | Lentille du mage | infliger 1500 dégâts avec les sorts |
  Un fichier par exploit (`donnees/exploits/`) : texte, compteur, objectif, réglables dans l'Inspecteur.

### Le hub : le Voyageur D.D et Zango le Dozo (étape 115, 02/12/2026)
- **Le voyageur D.D** (capsule brune, sac à dos) liste tous les objets des trésors : on peut en **retirer
  jusqu'à 5** de ses parties (3 avant l'étape 198). Un objet retiré n'est plus proposé **nulle part** (coffres, Shopper, trésor de
  Midas). On peut changer sa sélection quand on veut ; elle est **sauvegardée** (section « voyageur »).
  **Étape 153** : comme chez la Collectionneuse, un objet dont l'**exploit n'est pas réussi** s'affiche
  « 🗝 ??? » (ni nom ni famille) et ne peut pas être retiré ; un objet dont l'exploit est réussi mais pas
  encore acheté montre son nom avec « (à débloquer chez la Collectionneuse) ». Ordre : objets débloqués,
  puis à acheter, puis les « ??? ».
  **Étape 272 (11/12/2026)** : même présentation que le **trésor de Midas** : cartes rangées par **élément**,
  pastilles en haut pour n'en voir qu'un, mystères à part (« 🗝 Mystères », à la fin). Toucher une carte retire
  l'objet (cadre lumineux, « ✖ RETIRÉ »), la toucher encore le remet ; compte « Retirés : n / 5 » sous le titre ;
  bouton « Terminé » (ou Échap). Plus de boîte de dialogue.
  **Étape 281 (14/12/2026)** : bouton **« Tout remettre en jeu »** à côté de « Terminé » : tous les objets retirés
  reviennent d'un coup (sans confirmation : il suffit d'en retirer de nouveau) ; éteint quand aucun objet n'est retiré.
- **Zango le Dozo** (capsule verte, un livre) tient le **bestiaire** : tous les ennemis, avec leurs **PV**
  et l'**expérience** qu'ils rapportent, classés par **monde** (ennemis des salles, mini-boss, boss, et les
  créatures qu'ils invoquent), plus une page **« Partout »** (M le Maudit). Les PV affichés tiennent compte du
  multiplicateur du monde (pas des +5 % par salle). La liste est lue dans les mondes : un nouvel ennemi y
  apparaît tout seul (il faut seulement lui donner un « Nom Bestiaire »).
- **Sapologie** (étape 235, demande du 07/12/2026) : Zango a maintenant **deux onglets** (deux boutons sur sa
  première page) : **📜 Bestiaire** et **✨ Sapologie**. Dans la Sapologie, on change de **tenue**, **gratuitement**
  et quand on veut ; le choix est **sauvegardé** (réglages, `Options.tenue`) et gardé en partie. Choix du
  07/12/2026 : **« 5 chevaliers »** (le même chevalier, mêmes animations et même épée, repeint, avec une armure
  qui change : casque ou tête nue, cape ou non, forme du bouclier, ornement sur la tête) et **« thèmes libres »**
  (pas liés aux éléments). La tenue de départ reste.

  | Tenue | Couleurs | Armure |
  |---|---|---|
  | 🛡 Chevalier d'acier (départ) | acier, cape rouge | casque, cape, bouclier rond |
  | ✨ Paladin d'ivoire | ivoire et or, cape et blason bleu roi | casque + **auréole d'or**, cape, bouclier à blason |
  | 🪓 Chef de clan | fer sombre, fourrure et cuir bruns, cape vert mousse | casque + **cornes**, cape, bouclier rond |
  | 🪶 Nomade des sables | sable, terre cuite, turquoise, laiton | casque + **longue plume turquoise**, **sans cape**, bouclier carré |
  | ⚔ Légionnaire de bronze | bronze, tabard crème, cape cramoisie | casque + **crête rouge**, cape, grand bouclier carré |
  | 🌙 Prince de la nuit | acier bleu nuit, cape violette, argent | **tête nue** (cheveux sombres) + **couronne d'argent**, cape, bouclier à pointes |
  | 🌑 Ninja de l'ombre (étape 242) | bleu nuit, cuir sombre, écharpe rouge | **capuche** + **masque sur la bouche**, **longue écharpe rouge qui flotte** derrière lui (1,5 × la cape des autres), sans cape ni bouclier, dague (épée) ou kunai (jet) ; étape 249 : il **court penché en avant, les bras tendus vers l'arrière** (`CourseBrasEnArriere`) |

  Le Ninja (demande du 08/12/2026) n'est pas un chevalier : c'est le **voleur à capuche** du même kit (même
  squelette, mêmes animations), repeint, avec un masque construit pour suivre la forme du visage et une écharpe
  à deux pans animée en code (elle traîne derrière quand il court).
  Le noir à cape rouge reste au Frère de sang. Les tenues ne changent **rien au jeu** (seulement l'allure).
  **Buddy grenouille (étape 265, demande du 11/12/2026, choix « Une par niveau »)** : avec la tenue Ninja, Buddy
  devient une grenouille, une par niveau de Buddy : **verte** toute simple (niveau 1), **orange avec un shuriken
  dans le dos** (niveau 2, niveau neutre 14), **rouge avec une écharpe bleue et 2 katanas croisés dans le dos**
  (niveau 3, niveau neutre 28, géante). Elle remplace aussi le modèle de son évolution ; ses pouvoirs restent.
  Les grenouilles sont construites par un script (formes arrondies posées sur le squelette du chevalier : elles
  ont toutes ses animations). Fichiers : `Tenue.modeles_buddy`, `TenueBuddy`.
  Fichiers : `Tenue` (`donnees/tenues/*.tres`), catalogue `donnees/tenues/catalogue.tres` (ordre de la page).

### Or, Shopper et trésors
- **Liste du trésor de Midas** (étape 263, demande du 11/12/2026) : des cartes (comme chez la Collectionneuse),
  rangées par élément sous un titre de sa couleur ; pastilles « Tous », « 🔥 Feu »... pour n'en voir qu'un ;
  2 cartes par ligne sur grand écran. Toucher une carte la choisit (cadre lumineux), « Prendre » (ou la toucher
  une 2e fois) la prend : pas de choix par erreur en faisant défiler la liste du doigt. « Plus tard » / Échap.
- **Couleur d'un objet = couleur de son élément** (étape 262, demande du 11/12/2026) : Feu orange, Eau bleu, Vent
  vert d'eau, Foudre violet ; sans élément (neutre) : le doré pâle de l'élément neutre (`Bonus.COULEUR_NEUTRE`).
- L'écran de choix (niveau, trésor, boutique) n'accepte un choix qu'**après 0,7 s** (les cartes
  apparaissent en fondu) : on ne prend pas une carte par erreur en tapant vite pour attaquer.
- Chaque carte de choix (niveau, trésor, boutique) indique sa **catégorie** en haut : SORT, OBJET
  ou ÉLÉMENT.
- Chaque ennemi vaincu lâche de l'**or** (5 ; élémentaires 8 ; mini-boss 40), qui vole vers le joueur
  et est ramassé automatiquement. L'or appartient à la partie (remis à zéro au hub).
- Le **Shopper** (PNJ marchand) apparaît **au hasard** (30 % de chance ; **jamais dans la toute première
  salle** de la partie, étape 47) quand une salle est terminée,
  dans **toutes les salles sauf celle du mini-boss**. Il propose 3 objets ; on peut en acheter plusieurs.
  Son allure (étape 640, choix de la personne) : un marchand roux au grand sourire, long manteau **safran** ouvert, doublure rouge couverte de marchandises. Il s'incline si on lui a acheté
  quelque chose ; sinon il secoue la tête, toujours souriant.
- Le **Shopper du marché noir** (étape 196, demande du 05/12/2026) : un marchand encapuchonné (le voleur
  KayKit repeint en violet sombre, boucle dorée, lueur violette au sol). Il apparaît **10 fois plus
  rarement** que le Shopper (**3 %** de chance, mêmes salles, jamais dans la première salle), à côté du
  Shopper si celui-ci est là. Il vend des **améliorations de niveau** à **300 or l'une**, **autant qu'on
  veut** : chacune se choisit **comme une montée de niveau** (2 éléments ou « Général », puis 1 bonus parmi
  3, relance et « prendre de l'or » possibles), **sans gagner de niveau** et sans l'amélioration du sort
  (comme les cadeaux du Frère de sang). S'il ne reste plus aucun bonus à proposer, il ne vend rien (et ne
  vient pas). Pour le tester : bac à sable, pupitre → « Poser : Marche Noir ».
- **Salle au trésor** : un type de salle derrière les portes, avec des ennemis (2 vagues). Une fois
  vaincus, un **coffre** apparaît : on choisit **1 trésor parmi 3** (des objets ; plus de sorts depuis l'étape 91).
  Ou bien on prend de l'or à la place : bouton « Prendre de l'or à la place », **10 or × le niveau
  du joueur** (comme pour les niveaux).

### Salle d'essai (bac à sable)
- Reliée au hub par un portail (« Salle d'essai »), elle sert à tester sans contrainte.
- Trois mannequins, et un **pupitre** (E ou B) qui permet de : faire apparaître n'importe quel ennemi
  (ou vider la salle), obtenir n'importe quel bonus d'élément, sort ou objet, se soigner, devenir
  invincible, gagner un niveau, gagner 100 pièces d'or, tout réinitialiser.
- Rien n'y compte pour la progression (ni utilisations d'arme, ni statistiques).

### Défense : la roulade
- Bouton « esquive » (Espace, Maj ou A) : roulade de 4 m en 0,35 s dans la direction des commandes
  (droit devant si on ne touche à rien).
- Invulnérable pendant les 80 % premiers de la roulade. Étape 594 : plus d'attente entre deux roulades (0,8 s avant), c'est
  l'ÉNERGIE qui limite.
- **Le répit après un coup** (étape 617, demande du 30/12/2026) : un coup qui blesse le héros le rend **invulnérable 0,5 s** (`Joueur.PROTECTION_APRES_COUP`) : coups,
  tirs (ils le traversent) et dégâts des malus. Plusieurs ennemis ne peuvent donc plus l'écraser d'un seul coup. Le coup reçu fait tout son effet
  (dégâts, malus, poussée) ; c'est le suivant qui passe à côté.
- **L'esquive parfaite** (étape 617, même demande) : la roulade part dans les **0,2 s** avant qu'un coup touche l'endroit que le héros vient de quitter. Alors : le
  jeu ralentit un instant (à 25 % pendant 0,45 s, puis 0,3 s pour revenir ; l'image pâlit un peu), « **Esquive parfaite** » s'écrit en or, et **l'énergie de la
  roulade est rendue** (50, ou 25 avec la Plume du vent), même si elle venait de provoquer la léthargie.
  - Comment : un leurre invisible reste 0,2 s au départ de la roulade (`EsquiveParfaite`) ; si une attaque le touche, c'est gagné. Une par roulade.
  - Compte : coups au corps à corps, flèches et boules, cercles et couloirs annoncés au sol, charges, corps des boss.
  - Ne compte pas (choix de Claude) : la lave et le feu qui durent, les zones qui ralentissent, la grande aiguille de la Veuve (une roulade ne l'évite pas), et une
    roulade faite pendant le répit de 0,5 s (il n'y avait rien à esquiver). Pas encore en coop : les coups y sont calculés par le serveur.

### L'énergie et la léthargie (étape 594, demande du 28/12/2026)
- Barre de **300**, fine et verte, sous la barre de vie (`Endurance`, `BarreEndurance`).
- **Roulade : 50**. **Sort : rien** (étape 608, demande du 29/12/2026 ; avant : ses dégâts). Un sort part donc **même en léthargie** :
  seul son temps de recharge compte.
- **Spéciale : la moitié de ses dégâts** (étape 608, même demande ; avant : tous ; `Endurance.PART_SPECIALE`) : Coup de grâce 80, Lotus 58,
  Substitution 25, Poursuite lunaire 24, Piège à kunai 23, Foo fighter 178 (il ne vide plus toute la barre). Potion, Marque de rappel : 0.
- **Coup de grâce : rendu s'il achève sa cible** (étape 610, demande du 29/12/2026 ; `Attaque.energie_rendue_si_victoire`) : il ne coûte alors rien, même
  s'il restait trop peu d'énergie (pas de léthargie). « Énergie rendue » s'écrit au-dessus du héros. Marche aussi en coop.
- **Poursuite lunaire : rendue si elle achève un ennemi, + 80 d'énergie** (étape 612, demande du 30/12/2026 ; `Attaque.energie_gagnee_si_victoire`) :
  une seule fois par Poursuite, même si elle en achève trois. « +80 d'énergie » s'écrit au-dessus du héros.
- **Coup d'arme : la moitié de ses dégâts** (étape 609, demande du 29/12/2026 ; `Endurance.PART_COUP` ; avant : tous, étape 605, demande du
  28/12/2026 ; encore avant : gratuit), combo et attaque chargée. Le prix des spéciales, déjà divisé par 2 à l'étape 608, n'a pas changé. On compte le total de
  ce que le coup fait à UN ennemi (dégâts × frappes × projectiles), avec ses dégâts **de base** : les cartes de dégâts ne le rendent pas
  plus cher. Ex. Balayage lunaire 6, Demi-lune 9, Shuriken explosif 40. Le prix est écrit sur la fiche du coup. Il se paie **au moment où le coup frappe** : un coup
  coupé avant ne coûte rien, une spéciale rendue (personne à toucher) ou gratuite (Essence de poursuite) non plus.
- Mesuré en vrai (combo de départ, sans jamais s'arrêter, barre pleine ; étape 609, entre parenthèses avant) : léthargie après **36 s** à l'épée (11,6),
  **15 s** à l'arme de jet (7,2), **12 s** au Taijutsu (5,5 ; Rafale tenue : 17 s, avant 8,7) ; puis 4 s sans pouvoir frapper (8,1). Leviers :
  `retour_par_seconde`, `attente_du_retour`, `duree_lethargie` et `maximum` (nœud Endurance du joueur), ou le prix d'un coup (`cout_energie`).
- **La trace jaune** (étape 604, même demande) : ce qu'on vient de dépenser reste en jaune derrière la barre 0,35 s, puis descend,
  comme la vie perdue.
- Le temps de recharge des sorts ne change pas.
- Une action est permise tant qu'il reste de l'énergie, même s'il en manque ; elle tombe alors à 0.
- À **0** : **léthargie**. Plus aucune action qui coûte de l'énergie (plus de roulade ni d'attaque ; les sorts et la Potion, si) tant que
  la barre n'est pas **pleine**. La barre est violette
  et porte le mot, les boutons montrent les secondes, le héros a un voile violet.
- **La léthargie dure 4 s** (étape 609, demande du 29/12/2026 ; avant : 8,1 s ; `duree_lethargie`) : la barre se remplit alors plus vite, de quoi être pleine
  pile à la fin. Même durée avec la Pile de Volta (choix de Claude : sinon l'objet aurait allongé la léthargie).
- Choix faits sans demander : hors léthargie, l'énergie revient de **40 par seconde**, 0,6 s après la dernière dépense.
- **Plume du vent** : roulade à **25** (avant : une roulade de plus d'affilée). **Pas de l'éclair** : roulade 30 % moins chère
  (avant : elle revenait 30 % plus vite).
- **Depuis l'étape 225 (demande du 07/12/2026)**, elle part **à tout moment**, même en pleine frappe : elle
  coupe net l'attaque en cours (avant : seulement pendant la récupération). Une **spéciale coupée avant de
  frapper** (pendant sa préparation) est **rendue** (la Potion n'est pas perdue pour 1 min 30).

### Pousser les ennemis (étape 230, demande du 07/12/2026)
- Le joueur qui marche (ou roule) contre un ennemi le **pousse doucement** : à la moitié de sa vitesse, au plus
  3 m/s. **Tous les ennemis**, boss, mini-boss et M le Maudit compris : encerclé, on n'est jamais bloqué.
- Pendant qu'il est poussé, l'ennemi qui le poursuit **n'avance plus vers le joueur** (sinon il avancerait plus
  vite qu'il n'est poussé) ; le reste de son mouvement est gardé. En pleine attaque (ruée, bond...), son élan
  n'est pas annulé : la poussée s'y ajoute seulement.
- Ce n'est pas un coup : ni dégât, ni interruption, ni objet « quand un ennemi est déplacé ».

### Vie, mort et hub
- Barre de points de vie en haut à gauche de l'écran.
- À la mort : le personnage s'effondre, le message **« Tu es mort »** s'affiche avec un bouton
  **Retour au hub**.
- Le **hub** est le lieu de départ : on s'y entraîne (mannequin) et un portail lance une partie.
- **Étape 202 (05/12/2026) : la clairière en ruines.** Le hub devient une **grande clairière ronde**
  (26 m de diamètre où l'on marche, au lieu d'une salle carrée de 14 m) : de l'herbe, des arbres d'automne
  (dorés, roux, quelques arbres morts) et des rochers tout autour, des feuilles qui tombent, une lumière
  d'après-midi dorée. Au centre, une **place pavée** et une **grande statue en or du héros** (le chevalier,
  épée levée, sur un socle de pierre à bandeau doré, plaque « Au héros qui revient toujours », étincelles
  dorées) ; elle devient **transparente** quand le héros passe derrière. Un **cercle de colonnes en ruines**
  (hauts piliers au nord, tronçons et murets bas au sud, côté caméra). Des **chemins de pierres** partent
  de la place vers chaque personnage. Chacun a **son décor** : le maître d'armes un pilier chargé d'armes
  et un mur aux armes dorées ; la Collectionneuse des étagères de fioles et des tas de pièces ; le Voyageur
  ses malles et une lanterne ; Zango un autel aux bougies, un crâne sur un poteau, des os ; le mannequin un
  enclos ; le portail des parties une **grande arche** entre deux lanternes ; la salle d'essai un banc.
  Placement : portail des parties au nord, Collectionneuse et maître d'armes de part et d'autre, Voyageur à
  l'ouest, mannequin à l'est, Zango et la salle d'essai au sud ; on arrive par le sud.
  Rien de haut au sud (entre la caméra et le héros) : seulement des rochers, des murets et de petits arbres.
- Une salle vidée de ses ennemis allume un portail de retour au hub (en attendant l'enchaînement
  de plusieurs salles, au jalon 2).

### Expérience et niveaux
- **+5 PV maximum à chaque niveau** (étape 242, demande du 08/12/2026) : le maximum monte de 5 et le héros
  récupère ces 5 PV (`Experience.vie_par_niveau`).
- Chaque ennemi vaincu rapporte **10 points d'expérience** à celui qui l'a terminé (dégâts de brûlure compris).
- **L'expérience est donnée à la fin de la salle** (étape 517, demande du 24/12/2026) : pendant le combat, elle se met en réserve (arc pâle autour du
  niveau) ; les cartes de niveau arrivent donc quand la salle est finie, jamais au milieu du combat.
- Niveau 2 à 20 points, puis 40, 60… de plus à chaque niveau (environ 6 niveaux par partie au début du projet).
- **Courbe longue (étape 232, demande du 07/12/2026)** : pareille jusqu'au niveau 13 (20 × niveau), puis chaque
  niveau coûte **10 % de plus, cumulés** (× 1,1 au niveau 14, × 1,21 au 15... : `Experience.croissance_par_niveau`
  à partir de `niveau_debut_croissance`). But : **environ le niveau 30 à la fin du monde 5** (choix de la personne ;
  2 mondes restent à créer). Coûts : niveau 13 → 14 : 260 ; 14 → 15 : 308 ; 19 → 20 : 779 ; 29 → 30 : 2665
  (ancienne courbe : 580). XP totale pour le niveau 30 : environ **20 400** (8 700 avant).
  Estimation (moyenne des types de salle pondérée par leur poids, ennemis en plus compris, boss, sans les
  événements, M le Maudit ni les salles spéciales ; mondes 4 et 5 supposés à 11 salles, XP × 2,5 et × 3) :
  | Fin du monde | XP gagnée (cumul) | Niveau avant | Niveau après |
  |---|---|---|---|
  | 1. Ruines | ~780 | 9,4 | 9,4 |
  | 2. Glacier | ~3 500 | 19,3 | 18,2 |
  | 3. Crypte | ~8 000 | 28,8 | 23,5 |
  | 4. Volcan (étape 237) | ~13 800 | 37,7 | 27,2 |
  | 5. (à créer) | ~20 900 | 46,2 | 30,2 |
  À revoir quand les mondes 4 et 5 existeront (voir PEAUFINAGE). Le lot « Niveaux » de la Loterie suit la
  nouvelle courbe (`Experience.necessaire_au_niveau()`).
- À chaque niveau, le jeu se met en pause. Depuis l'étape 48, le choix se fait **en deux étapes** :
  1. **2 éléments tirés au hasard** (3 avant l'étape 53 ; parmi ceux qui ont encore des bonus à prendre), chacun sur une carte
     (emoji, nom, nombre d'améliorations possibles ; ce qu'il fait n'y est plus écrit depuis l'étape 111 :
     c'est dans le Lexique du menu Pause ; en bas, **son niveau** depuis l'étape 225, comme la carte neutre) :
     le joueur en choisit **1** ;
  2. **3 bonus de cet élément** tirés au hasard (ses bonus de combo / attaque chargée / spéciale, et ses
     cartes « Amélioration ») : il en choisit **1**. S'il en reste moins de 3, on complète avec les bonus
     sans élément (ex. Allonge).
  Quand plus aucun élément n'a de bonus, on revient à 3 bonus au hasard (ceux qui restent).
- **Élément neutre** (étape 219, demande du 06/12/2026) : la carte « ⭐ Général » s'appelle désormais
  **« ⭐ Neutre »** (catégorie « ÉLÉMENT », comme les autres). Le **niveau neutre** = le nombre de cartes
  prises derrière elle (chaque prise d'un bonus cumulable compte ; `Bonus.niveau_neutre()`), affiché sur la
  carte, dans le menu Pause et le tableau de fin. Une carte peut le demander (`Bonus.niveau_neutre_requis`,
  ex. Buddy : niveau 7). Les objets sans famille (« Neutre » chez la Collectionneuse) ne le comptent pas.
- **🛡 Buddy** (étape 220, demande du 06/12/2026) : carte « Buddy ! » de l'élément neutre (une seule prise),
  **demande le niveau neutre 7**. **Proposée d'office** (demande du 07/12/2026) : la PREMIÈRE fois qu'elle peut
  sortir (niveau neutre 7 atteint), la carte Buddy est forcément parmi les 3 cartes neutres proposées ; si le
  joueur ne la prend pas, elle revient ensuite au hasard comme les autres (`Bonus.propose_d_office`).
  Un **petit chevalier blanc et or** (le modèle du héros, en petit, repeint ;
  choix « Mini-chevalier ») se bat à côté du joueur, le suit d'une salle à l'autre et le rejoint s'il est
  à plus de 18 m. Il fonce sur l'ennemi le plus proche de lui **parmi ceux à moins de 10 m du joueur**.
  Il **attire les ennemis** (choix du 06/12/2026) : un ennemi vise Buddy s'il est **plus près de lui que du
  joueur (d'au moins 1 m)** ; ses coups et les tirs ennemis le touchent (avec le bonus de dégâts des salles).
  **Il évolue** avec le niveau neutre (paliers 7, 14, 28 ; le 3e était 21 avant l'étape 264) ; son combo « Bête de combat » (choix du 06/12/2026)
  ne contient que les coups débloqués :

  | Niveau de Buddy | Niveau neutre | Vie | Dégâts | Taille | Coups du combo |
  |---|---|---|---|---|---|
  | 1 | 7 (la carte) | 96 | ×1 | ×1 | **Bond griffu** : bondit sur l'ennemi (de 6,75 m depuis l'étape 278, 4,5 m avant) et le lacère de 3 griffures de lumière, 12 dégâts |
  | 2 | 14 | 144 | ×1,25 | ×1,15 | + **Toupie** : tourne sur lui-même, 2 frappes de 8 dégâts tout autour (2 m) |
  | 3 | 28 | 192 | ×1,5 | ×1,3 | + **Écrasement** : saute haut et retombe, onde de choc de 22 dégâts (2,6 m), gros recul, **étourdit 1 s** |

  Quand il évolue : annonce « Buddy évolue ! », éclat doré, vie rendue. Pause de 0,7 s entre deux combos.
  **Niveau 3** (étape 249, demande du 10/12/2026) : Buddy devient **géant, 1,5 fois la taille du héros** (barre de
  vie, nom et collision suivent), avec une **aura** selon son évolution (`AuraBuddy`) : flammes orange (Puissance),
  bulles vertes de vie (Vigueur), vent bleu clair qui tourne (Agilité), éclats violets d'arcanes (Concentration),
  éclats dorés sans évolution. Le 3e coup (Écrasement) venait déjà avec ce niveau.
  Seul l'Écrasement interrompt les ennemis. Ses victoires rapportent **expérience, or et Essence au joueur**
  (comme si le joueur les avait vaincus) ; ses coups ne déclenchent PAS les objets ni les éléments du joueur.
  **Vaincu**, il disparaît et **revient 30 s plus tard** à côté du joueur, avec toute sa vie.
  Choix faits sans demander : vie, dégâts et tailles ci-dessus ; barre de vie et « Buddy niv. N » au-dessus
  de sa tête ; il ne reçoit pas de recul ; il ne prend pas les dégâts des ondes de choc et zones des boss
  (seulement leurs coups et projectiles).

  **Part des caractéristiques du joueur** (étape 231, demande du 07/12/2026, choix « % des bonus du joueur ») :
  Buddy gagne **10 %** des caractéristiques du héros, **25 % une fois évolué** : 10 % de ses **PV max** ajoutés à sa
  vie (héros à 200 PV -> +20 PV ; un gain de PV max du héros est aussi rendu à Buddy), et 10 % de ses **bonus** de
  dégâts (héros à +40 % -> Buddy +4 %), de vitesse, de vitesse d'attaque (Cadence) et de protection (Peau dure).
  Seuls les bonus durables comptent (bonus neutres, objets), pas les statuts du moment.
  Réglages : `AmeliorationBuddy.part_du_joueur` (0,1) et `part_du_joueur_evolue` (0,25).
  **Étape 264 (demande du 11/12/2026, choix « +10 % par niveau »)** : pour les **PV seulement**, la part des PV max
  du héros gagne **+10 % à chaque niveau** de Buddy : niveau 1 = 10 %, niveau 2 = 20 % (35 % s'il a évolué),
  niveau 3 = 30 % (45 % évolué). Les autres caractéristiques gardent 10 % / 25 %.
  **Étape 274 (demande du 11/12/2026, choix « 90 % »)** : à son **dernier niveau** (niveau 3, niveau neutre 28),
  Buddy gagne **90 %** des PV max du héros (`AmeliorationBuddy.part_vie_dernier_niveau`).
  **Étape 266 (demande du 11/12/2026)** : ses PV de base + 20 % (96 / 144 / 192 au lieu de 80 / 120 / 160).
  **Étape 267** : au changement de salle, Buddy est caché et ne réapparaît (à côté du héros) qu'une fois
  la salle prête, quand l'écran se rallume ; on ne le voit plus arriver avant le héros.
  **Le 3e niveau** (2e évolution : géant, aura, Écrasement) arrive au **niveau neutre 28** (au lieu de 21).
- **💚 Soins partagés** (étape 264, demande du 11/12/2026) : carte neutre (une prise, il faut avoir Buddy) : à
  chaque soin du héros, Buddy est soigné de **25 %** de ce soin (pas s'il est K.O.). Chiffre « +N PV » sur Buddy.
- **⚔ Complicité** (étape 270, demande du 11/12/2026) : carte neutre (une prise, il faut avoir Buddy, proposée à partir
  du **niveau neutre 25**) : Buddy gagne **+0,5 % d'attaque par niveau neutre** du héros (niveau 30 : +15 % ; niveau
  40 : +20 %). Ses coups, ses sorts et ses pouvoirs suivent (`Buddy.facteur_degats()` ; le tournoiement et les épées de
  Damoclès de Buddy depuis l'étape 277).
- **🪓 Buddy Puissance 2** (étape 277, demande du 11/12/2026, choix « au dernier niveau ») : carte neutre (une prise ;
  il faut l'évolution **Buddy Puissance** et le **niveau neutre 28**, son dernier niveau) :
  - les dégâts de Buddy **× 2** (+100 %) : ses coups, son tournoiement, ses épées de Damoclès ;
  - **Ruée**, toutes les **20 s**, quand un ennemi est à moins de 5 m : « Ruée ! », il fonce **tout droit sur 5 m**
    en 0,3 s vers lui (s'arrête avant un mur) et **traverse** tous les ennemis du couloir (1,6 m de large) :
    **400 dégâts** (fixes) à chacun, petit recul ; traînée lumineuse orange. Les coups comptent pour ses épées de
    Damoclès.
- **Évolutions de Buddy** (étape 224, demande du 07/12/2026) : quand le joueur atteint le **niveau neutre 14**
  avec Buddy, un écran de choix « Buddy peut évoluer ! » s'ouvre (une seule fois, sans « or à la place » ni
  relance). Les cartes proposées : celle de la **carte neutre la plus prise** parmi Puissance, Vigueur,
  Agilité, Concentration ; **en cas d'égalité, toutes les égales** ; **si aucune n'a été prise, les 4**
  (choix faits sans demander). Chaque évolution donne au moins **le 2e coup du combo** (la Toupie), un
  **nouveau modèle** et un pouvoir ; la vie est rendue.

  | Évolution | Modèle | Pouvoir |
  |---|---|---|
  | 🪓 Buddy Puissance | petit barbare rouge sang et or, hache à deux mains | **Tournoiement** : 3 s, **50 dégâts toutes les 0,5 s** autour de lui (2,3 m), **toutes les 8 s** (choix du 07/12/2026) quand un ennemi est à moins de 3 m ; **tous les 5 coups qui touchent : épée de Damoclès** (100 dégâts 3 s plus tard) |
  | 💚 Buddy Vigueur | petit paladin blanc, cape émeraude, bouclier | **Soin** : quand le joueur passe **sous 50 % de vie** (choix du 07/12/2026), +**30 %** de sa vie max ; **30 s** de recharge |
  | 🪶 Buddy Agilité | petit voleur vert feuille aux deux dagues | **Fouet de l'Osa** (niveau 1, recharge 30 s) en combat : le statut (7 s, +10 % vitesse, vitesse d'attaque, dégâts) sur **Buddy ET le joueur**, Buddy se soigne de 10 % (et, depuis l'étape 234, le joueur aussi, de 10 % de sa vie maximum) ; **+2 Fureur tous les 5 coups qui touchent** |
  | 🔮 Buddy Concentration | petit mage bleu roi au bâton | **Torrent** et **Boule de feu** (niveau 1) vers son ennemi (à moins de 12 m), **5 s de recharge** chacun ; **+2 Fureur tous les 5 coups qui touchent** |

  « Ferveur » = la **Fureur** existante (choix du 07/12/2026) : +15 % de vitesse et de vitesse d'attaque
  **par cumul**, 10 au plus, 1 cumul perdu toutes les 3 s sans en gagner. Buddy porte maintenant des statuts
  (composant `Statuts`). Les dégâts du tournoiement sont fixes (50) ; ceux des sorts suivent ceux de Buddy.
  **Taille d'évolué (étape 247, demande du 08/12/2026)** : en évoluant, le nouveau modèle apparaît à la taille de
  l'ancien puis **grandit d'un coup** (0,6 s, petit rebond) jusqu'à être **un peu plus petit que le héros**
  (fiches `buddy_*.tres` : 0,7 à 0,74, le héros est à 0,82 ; il ne grandit plus avec son niveau ensuite). Sa barre
  de vie, son nom et ses statuts montent au-dessus de sa tête, et sa forme de collision grandit.
- **Prudence de Buddy** (étape 247, demande du 08/12/2026, « plus intelligent : vie basse, se battre avec plus de
  précaution, mais continuer à se battre » ; règles choisies sans demander) : sous **35 % de sa vie**, « Prudence ! »
  s'affiche et il devient prudent jusqu'à repasser **au-dessus de 55 %** (soin, retour après un K.O.) :
  - un ennemi tout près **prépare ou porte une attaque** qui peut l'atteindre (portée du coup ou de l'explosion
    + 1,5 m, 7 m au plus) : il **s'écarte** de 3 m (il recule) ; contre un **tireur qui le vise** (jusqu'à 12 m),
    il fait un **pas de côté**, du côté du joueur. Il revient frapper quand l'ennemi a fini (sa récupération) ;
  - après son combo, il **recule** à 2,8 m au lieu de rester collé, et sa **pause est × 1,8** (1,26 s) ;
  - pour choisir sa cible, il préfère un ennemi **déjà blessé** (à achever) et évite celui qui attaque.
  Code : `PrudenceBuddy` (`acteurs/allies/prudence_buddy.gd`).
- **Joie de Buddy** (étape 247, demande du 08/12/2026) : à la **fin de chaque salle**, dès qu'il a fini son coup,
  il se tourne vers le héros, fait **deux petits bonds** bras levés (animation « Cheer » des modèles KayKit),
  « Youpi ! » et un éclat doré (1,5 s ; il ne bouge pas pendant ce temps). Code : `FeteBuddy`
  (`acteurs/allies/fete_buddy.gd`), lancé par la carte (`AmeliorationBuddy.quand_salle_terminee`).
- **Bonus simples** (étape 72, choix du 01/12/2026) : à la 1re étape, à côté des 2 éléments, une 3e carte
  **« ⭐ Général »** (« ⭐ Neutre » depuis l'étape 219 ; toujours là) mène à 3 bonus généraux tirés parmi 4. Ils sont **cumulables sans
  limite** (on peut reprendre le même autant de fois qu'on veut ; l'inventaire affiche « ×3 ») :
  | Bonus | Effet (par prise) |
  |---|---|
  | ❤ Vigueur | **+15 PV max**, et soigne de 15 PV ; **+5 d'énergie maximum** (étape 624, demande du 30/12/2026) |
  | 🗡 Puissance | **+8 % de dégâts** aux coups de l'**arme** (corps à corps et arme de jet ; depuis l'étape 111, plus les sorts ni les effets des éléments) |
  | 👢 Agilité | **+6 % de vitesse** de déplacement |
  | ⏳ Concentration | recharge de la spéciale et du sort **8 % plus courte** (chaque prise réduit ce qui reste : 0,92 × 0,92…) |
  | 🌿 Souplesse (étape 119) | roulade **20 % plus rapide** (même distance en moins de temps) — **une seule fois** depuis l'étape 150 (avant : cumulable). Depuis l'étape 192 (demande du 04/12/2026), le héros esquive d'une **vraie roulade** : un tour complet vers l'avant, ramassé en boule (sans Souplesse : un pas d'esquive) |
  | 🌟 Maîtrise élémentaire (étape 103) | **+15 % de dégâts aux sorts** et aux **effets indirects des éléments** (brûlure et autres dégâts dans le temps, gouttes, orbes, éclats) — **3 fois au plus** depuis l'étape 218 (demande du 06/12/2026 ; avant : sans limite) |
  | 🛡 Peau dure (étape 145, après 3 Vigueur) | **8 % de dégâts subis en moins** (chaque prise réduit ce qui reste : 0,92 × 0,92…) |
  | 🔪 Cadence (étape 145 ; après **3 Agilité** depuis l'étape 218, 5 de l'étape 150 à 217) | coups du **combo 20 % plus rapides** — **une seule fois** (avant l'étape 150 : 10 % cumulables, après 2 Puissance) |
  | 🧨 Charge rapide (étape 145, après 1 **Agilité** depuis l'étape 578) | **attaque chargée prête 25 % plus vite** — **une seule fois** |
  | ~~💰 Avarice~~ (étape 145, dès le départ ; **supprimée à l'étape 169**, demande du 03/12/2026) | ~~+25 % d'or ramassé — une seule fois~~ |
  | 💚 Second souffle (étape 146, après 5 Vigueur) | la **1re fois par salle** que la vie passe **sous 30 %**, **+25 PV** — une fois |
  | 🏹 Élan (étape 146, après **5 Agilité** depuis l'étape 218 ; avant : 3) | **après chaque roulade, +15 % de vitesse pendant 2 s** — une fois |
  | 🦇 Soif de sang (étape 179, après 5 Puissance ; demande du 03/12/2026) | **tous les 3 coups de l'arme qui touchent** (combo, chargée, spéciale ; un coup qui achève compte aussi), **+1 % de la vie max + 10 % des dégâts du coup** qui déclenche le soin. Sorts et effets des éléments ne comptent pas — une fois |
  | 🌱 Combativité (étape 199, après 2 Vigueur ; demande du 05/12/2026) | **+30 PV maximum** (et 30 PV soignés tout de suite) ; **à la fin de chaque salle** (tous les ennemis vaincus, boss compris ; aussi les salles sans combat), **+20 PV** — une fois |
  | 👁 Focus (étape 199, après 2 Concentration ; demande du 05/12/2026) | le sort gagne **une utilisation de plus** d'affilée (comme le Parchemin d'écho, et ils s'ajoutent) ; proposé seulement si le sort est **offensif** (pas la Surcharge) — une fois |
  | 🍀 Récupération (étape 146, après 5 Concentration) | chaque ennemi achevé **raccourcit de 1 s** l'attente de la **spéciale** — une fois |
  | ⚔ Épée de Damoclès (étape 147, après **7 Puissance** depuis l'étape 218 ; avant : 10) | au **3e coup de l'arme sur un même ennemi**, une épée apparaît au-dessus de lui ; **3 s plus tard elle tombe : 100 dégâts** (fixes). Puis le compte repart (une épée à la fois par ennemi). Sorts et effets des éléments ne comptent pas — une fois. Modèle (étape 153) : pointe, rainure sombre, garde dorée à boules, gemme rouge, poignée de cuir, pommeau |
  | ⚔ Épée de Damoclès 2 (étape 276, demande du 11/12/2026 ; après l'**Épée de Damoclès** + **niveau neutre 20**) | les épées de Damoclès font **+1 % de dégâts par niveau neutre** ⭐ (niveau 30 : 130 au lieu de 100). Aussi les épées de **Buddy** (évolution Puissance) — une fois |
  Dégâts et vitesse s'additionnent (+8 %, +16 %, +24 %…). Ils ne complètent pas les cartes d'un élément :
  ils ont leur propre carte. Une longue partie propose donc toujours quelque chose.
- **Amélioration du sort** (étape 58) : aux **niveaux 10 et 20**, à la place du choix d'élément, une seule
  carte « SORT — NIVEAU 2 » (puis 3) qui décrit ce que le niveau apporte (ou « Prendre de l'or à la place »).
  Chaque niveau d'un sort est un fichier à part (`Sort.niveau`, `niveau_suivant`, `description_amelioration`).
  Si l'on change de sort (trésor), le nouveau arrive **au même niveau** (choix du 30/11/2026). Au pupitre du
  bac à sable : bouton « Améliorer le sort ».
- **Relancer** (étape 57) : un petit bouton sous les cartes tire de nouvelles cartes (éléments, améliorations,
  ou trésors d'un coffre ; pas la boutique), en évitant celles qu'on vient de voir. **3 relances par partie**
  (le compteur est affiché sur le bouton ; il repart à 3 à chaque partie).
- Ou bien il **vend** l'amélioration (aux deux étapes) : bouton « Prendre de l'or à la place », qui rapporte
  **10 or × le niveau atteint** (niveau 2 : 20 or ; niveau 5 : 50 or). Les bonus non pris peuvent
  revenir aux niveaux suivants.
- Les bonus sont des **éléments sur une partie du set d'attaques** (combo, attaque chargée ou attaque
  spéciale), et des **améliorations** (carte « AMÉLIORATION ») proposées seulement si le joueur a déjà
  l'élément demandé sur son arme (étape 24) :
  | Amélioration | Demande | Effet |
  |---|---|---|
  | 🌊 Ressac | l'eau | Chaque ennemi touché par l'**attaque chargée** laisse une **orbe d'eau** |
  | 🌊 Ressac 2 (étape 152, après Ressac) | l'eau | Chaque **orbe d'eau ramassée** soigne de **1 PV de plus** |
  | ✨ Pas de l'éclair | la foudre | La roulade coûte **30 % d'énergie en moins** (étape 594 ; avant : elle revenait 30 % plus vite) ; chaque roulade lance un éclair (« Charge éclair ») sur l'ennemi le plus proche (10 m) : **1 charge de foudre** et, depuis l'étape 176, **15 dégâts** (coup du joueur, partie -1) |
  | ✨ Pas de l'éclair 2 (étape 176, après Pas de l'éclair) | la foudre | L'éclair de la roulade touche **1 ennemi de plus** (les 2 plus proches), fait **15 dégâts de plus** (30), **compte comme un projectile** (Lentille du mage...) et va **2 fois plus loin** (20 m). Carte `AmeliorationRouladeRenfort` |
  | 💎 Marée haute (étape 114) | l'eau | Les **gouttes** et les **orbes d'eau** font **+20 % de dégâts** ; depuis l'étape 192 (demande du 04/12/2026), les **sorts d'eau** aussi (le Torrent et ses éclats) |
  | ☀ Fournaise (étape 114) | le feu | **Tous les dégâts de feu** font **+20 %** (étape 164 ; avant : seulement la brûlure) : les coups qui portent le feu (cartes de feu et des Vents ardents, Boule de feu...), la brûlure, la Combustion et la Tempête de fuego |
  | 💜 Haute tension (étape 114) | la foudre | Les **éclairs** (Arc électrique) font **+20 % de dégâts** |
  | 💣 Combustion (étape 148, après Combo de feu) | le feu | Un ennemi qui **atteint le maximum de brûlures explose** : **20 dégâts** à lui et aux ennemis à 3,5 m, et ses voisins prennent **3 brûlures** (ils peuvent exploser à leur tour) — **incompatible avec Doux foyer** (étape 156) |
  | 🌞 Doux foyer (étape 156, après Tourbillon de feu) | le feu | « Tourbillon protecteur » : tant que le joueur se tient dans un **sol enflammé** (toute zone de feu : Bottes de braise, Boule de feu niv. 3, Tempête de fuego 2 ; le Tourbillon de feu n'en laisse plus depuis l'étape 161), il a le statut **Bouclier de feu** : les **dégâts directs** (les coups, pas la brûlure) qu'il **reçoit ET inflige** sont **réduits de 30 %**. Le bouclier dure encore 1 s après la sortie de la zone. **Incompatible avec Combustion** (dans les deux sens : il faut choisir une voie) |
  | 🪤 Doux foyer 2 (étape 156, après Doux foyer) | le feu | Chaque ennemi qui **touche le joueur** (même de loin, avec un projectile) **prend feu** : **1 brûlure par coup**. Et le joueur gagne **1 Épine** par coup reçu : chaque Épine **renvoie 5 %** des dégâts directs reçus à l'attaquant ; **10 au plus** (50 %) ; elles durent **5 s depuis la dernière gagnée**, puis **disparaissent toutes ensemble** |
  | ⚗ Eau lourde (étape 148, après Spéciale d'eau) | l'eau | Les ennemis **mouillés** te font **15 % de dégâts en moins** |
  | ⛓ Réaction en chaîne (étape 148, après Combo de foudre) | la foudre | Quand la foudre **étourdit** un ennemi, **2 charges** sautent sur l'ennemi le plus proche (8 m), qui peut être étourdi à son tour |
  | 🕸 Champ électrique (étape 148, après Tourbillon de foudre) | la foudre | Tes coups font **+3 % de dégâts par charge de foudre** sur l'ennemi |
  | 🪨 Collision (étape 149, après Tourbillon de vent) | le vent | Un ennemi **déplacé** (repoussé, attiré) qui **heurte un mur ou un autre ennemi** dans les 0,8 s suivantes, encore lancé, subit **10 dégâts** (une fois par déplacement) |
  | 💨 Vent arrière (étape 149, après Combo de vent ; **+ vent niveau 2** depuis l'étape 228) | le vent | Chaque ennemi **déplacé** te donne **+15 % de vitesse pendant 3 s** (2 s avant l'étape 228 ; 3 cumuls au plus : +45 %). **Étape 155** : pendant ce bonus, la **roulade** est aussi **5 % plus rapide par cumul** (+15 % au plus ; même distance, en moins de temps) . **Étape 255 (demande du 11/12/2026)** : **1 Vent arrière tous les 5 ennemis déplacés** (`deplacements_par_statut_joueur` = 5), au lieu de chaque ennemi |
  | 🪓 Coupe-vent (étape 149, après Estoc de vent) | le vent | Un ennemi **déplacé** est **Fragilisé** 2 s : il subit **20 % de dégâts en plus** (de toutes les sources du joueur) |
  | 🌀 Tourbillon de vent 2 (étape 160, après Tourbillon de vent) | le vent | Chaque ennemi **touché par l'attaque chargée de vent** est **Sonné 0,5 s** (immobile, sans résistance ensuite, comme avec l'Œil du cyclone) ; pas les boss, mini-boss ni golems de glace (qui résistent aux interruptions). **Étape 165** : il reçoit aussi l'**Aspiration** pendant 2 s (boss compris) |
  | ~~💨 Tourbillon de vent 3~~ (étape 160) | le vent | **Retiré à l'étape 228** (demande du 07/12/2026). Il donnait 1 Vent arrière par ennemi touché par l'attaque chargée de vent |
  | 💨 Combo de vent 3 (étape 228, après Combo de vent 2 **+ vent niveau 2**) | le vent | **Tous les 6 coups du combo de vent qui touchent**, le joueur gagne **1 Vent arrière** (un coup qui touche 3 ennemis compte 3 fois) |
  | 🎯 Allonge | rien | L'**attaque chargée** porte **50 % plus loin** (zone plus grande au corps à corps, projectiles qui vont plus loin), et depuis le 07/12/2026 les **coups du combo** portent **30 % plus loin** (pas la spéciale). Depuis l'étape 100, elle est **derrière la carte « Général »** (une seule fois) |
  Un bonus déjà pris n'est plus proposé, sauf **Marée haute, Fournaise et Haute tension** : depuis l'étape 128
  (demande du 02/12/2026), chacune peut être prise **3 fois** (+20 % par prise, qui s'additionnent : +20 %,
  +40 %, +60 %), puis elle n'est plus proposée.
- **Prérequis des améliorations** (étape 143, demande du 02/12/2026) : certaines améliorations ne sont
  **pas proposées dès le début de la partie**. Elles apparaissent quand le joueur a pris d'autres bonus
  pendant cette partie. Sur leur carte, une ligne « ✨ Débloqué par : … » le rappelle.
  | Amélioration | Proposée après |
  |---|---|
  | 🌿 Souplesse | 👢 Agilité × 3 |
  | 🛡 Peau dure | ❤ Vigueur × 3 |
  | 🔪 Cadence | 👢 Agilité × 3 (étape 218) |
  | 🧨 Charge rapide | 💨 Agilité × 1 (Concentration avant l'étape 578) |
  | 💚 Second souffle | ❤ Vigueur × 5 |
  | 🏹 Élan | 👢 Agilité × 5 (étape 218) |
  | 🍀 Récupération | ⏳ Concentration × 5 |
  | 🌱 Combativité | ❤ Vigueur × 2 |
  | 👁 Focus | ⏳ Concentration × 2 |
  | ⚔ Épée de Damoclès | 🗡 Puissance × 7 (étape 218) |
  | ⚔ Épée de Damoclès 2 | ⚔ Épée de Damoclès + niveau neutre ⭐ 20 (étape 276) |
  | 🦇 Soif de sang | 🗡 Puissance × 5 |
  | 🎯 Allonge | 🗡 Puissance × 2 |
  | 🌟 Maîtrise élémentaire | ⏳ Concentration × 2 |
  | 🌊 Ressac | Vague chargée **+ 💧 Eau niveau 4** (étape 151) |
  | ✨ Pas de l'éclair | Estoc de foudre **+ ⚡ Foudre niveau 3** (étape 177 ; niveau 4 depuis l'étape 151) |
  | ✨ Pas de l'éclair 2 | Pas de l'éclair **+ ⚡ Foudre niveau 4** (étape 177) |
  | 💎 Marée haute | **💧 Eau niveau 3** (étape 173 ; niveau 5 depuis l'étape 151, avant : 2 bonus d'eau) |
  | ☀ Fournaise | **🔥 Feu niveau 5** (étape 151 ; avant : 2 bonus de feu) |
  | 💣 Combustion | Combo de feu 1 **+ 🔥 Feu niveau 4** (étape 151) |
  | ⚗ Eau lourde | **💧 Eau niveau 8** (étape 151 ; avant : Spéciale d'eau) |
  | ⛓ Réaction en chaîne | **⚡ Foudre niveau 8** (étape 151 ; avant : Combo de foudre) |
  | 🕸 Champ électrique | Tourbillon de foudre **+ ⚡ Foudre niveau 6** (étape 151) |
  | 🪨 Collision | Tourbillon de vent |
  | 💨 Vent arrière | Combo de vent **+ 💨 Vent niveau 2** (étape 228) |
  | 🪓 Coupe-vent | Estoc de vent |
  | 🌀 Tourbillon de vent 2 | Tourbillon de vent |
  | 💜 Haute tension | **⚡ Foudre niveau 5** (étape 151 ; avant : 2 bonus de foudre) |
  | Combo d'eau / de feu / de foudre 2 | le niveau 1 du même combo |
  | Combo d'eau / de feu / de foudre / de vent 3 | le niveau 2 du même combo **+ niveau 2 de cet élément** (étape 225 ; niveau 5 depuis l'étape 152 ; Combo de vent 3 depuis l'étape 228). Combo de vent 2 ne demande que Combo de vent |
  | 🌊 Ressac 2 | Ressac |
  | 🌞 Doux foyer | Tourbillon de feu **+ 🔥 Feu niveau 4** (étape 161) ; **pas si Combustion a été prise** (et Combustion n'est plus proposée après Doux foyer) |
  | 🪤 Doux foyer 2 | Doux foyer |
  Sont disponibles dès le départ : Vigueur, Puissance, Agilité, Concentration, et les 3 bonus de base de
  chaque élément (combo, attaque chargée, spéciale). Deux sortes de prérequis (réglages `Bonus`, groupe
  « Prérequis ») : un bonus précis pris N fois, ou un **niveau d'élément** (souple : valable pour toutes
  les armes futures).
- **Niveau d'élément** (étape 151, demande du 02/12/2026) : chaque carte d'un élément prise pendant la
  partie (bonus d'élément, chaque niveau du combo, amélioration, chaque prise de Marée haute...) augmente
  de 1 le **niveau** de cet élément. Il est affiché dans le **menu Pause** (onglet Améliorations,
  « Niveaux d'élément ») et débloque des améliorations (tableau ci-dessus). Le vent n'a pas encore de
  seuils (« ne touche pas encore à l'élément vent »). **Étape 155** : chaque **objet** possédé compte aussi
  **+1** dans le niveau de sa famille (ex. l'Écaille de dragon : +1 Feu ; pas les améliorations, déjà
  comptées comme cartes).
- **Combinaison élémentaire** (étape 158, demande du 03/12/2026) : quand le joueur atteint le **niveau 7
  dans deux éléments** (10 avant l'étape 192, 8 à l'étape 192, 7 depuis l'étape 193 : demande du 05/12/2026), il débloque leur **combinaison** : un **nouvel élément** aux **couleurs des deux**
  (cartes au cadre de la 1re couleur, texte et lueur de la 2e), proposé **en premier** à la montée de niveau
  suivante avec l'annonce « Combinaison élémentaire : ... ! », puis tiré au hasard comme les autres.
  Ses cartes posent **les deux éléments à la fois**. D'abord une seule (choix : commencer par
  Feu + Vent), puis **💧💨 Njord** (Eau + Vent, étape 168) **💧⚡ Aquafulgur** (Eau + Foudre, étape 171), **💨⚡ Supersub** (Vent + Foudre, étape 172) et **🔥⚡ Plasma** (Feu + Foudre, étape 223). Nommée **🔥💨 Vents ardents** à l'étape 159 (« Incendie » à l'étape 158) :
  | 🔥💨 Vents ardents (Feu niveau 7 + Vent niveau 7) | Effet |
  |---|---|
  | Combo ardent | **tous les coups** du combo portent le feu ET le vent (Brûlure ; les premiers attirent, le dernier repousse) ; le dernier pose **2 Brûlures** |
  | Tourbillon ardent | l'attaque chargée porte le feu ET le vent ; **2 Brûlures** |
  | Estoc ardent | la spéciale porte le feu ET le vent ; **2 Brûlures** |
  | 🌪 Tempête de fuego (étape 159) | donne la réaction **Tempête de fuego** (tornade de feu, voir « Réactions élémentaires ») ; **étape 255 (demande du 11/12/2026)** : **1re carte des Vents ardents, proposée seule** (Vents ardents a des « cartes seules », et ses Combo / Attaque chargée / Spéciale demandent Tempête de fuego) |
  | 🌋 Tempête de fuego 2 (après Tempête de fuego) | la tornade laisse une **traînée de feu** (zones de feu tous les 0,8 m) qui reste **toute la vie de la tornade et 2 s après** |
  | 💧💨 Njord (Eau niveau 7 + Vent niveau 7 ; étape 168, demande du 03/12/2026) | Effet |
  |---|---|
  | Combo de Njord | **tous les coups** du combo portent l'eau ET le vent (Mouillé ; les premiers attirent, le dernier repousse) ; le dernier pose **2 Mouillé** |
  | Tourbillon de Njord | l'attaque chargée porte l'eau ET le vent ; **2 Mouillé** |
  | Estoc de Njord | la spéciale porte l'eau ET le vent ; **2 Mouillé** |
  | 🌀 Typhon mystique | quand le joueur lance son sort (**n'importe lequel**) et qu'il y a **au moins une orbe d'eau** sur le terrain, **toutes** les orbes d'eau volent vers lui et **tourbillonnent** autour de lui (cercle de 2 m, 1 tour par seconde). Chaque orbe inflige **5 dégâts par tour** (20 avant l'étape 229) à chaque ennemi touché (au plus 1 coup par tour et par ennemi ; sans recul, sinon chaque coup donnerait un Vent arrière). Pendant le typhon, les orbes sont **indestructibles** : elles ne soignent pas, ne s'évaporent pas, n'explosent pas (Torrent 3). Durée : **3 s + 1 s par Vent arrière** porté au lancer, puis **+1 s à chaque nouveau Vent arrière** reçu. À la fin, les orbes restent où elles sont et reprennent leur vie normale (leur temps de vie était arrêté). Un sort relancé pendant le typhon y ajoute les nouvelles orbes |
  | 🌀 Typhon mystique 2 (étape 229, après Typhon mystique **+ Njord niveau 3**) | pendant le typhon, les orbes tournent **15 % plus vite par Vent arrière** porté par le joueur (+45 % avec 3) : plus de coups par seconde |
  | 🌀 Typhon mystique 3 (étape 229, après Typhon mystique 2 **+ Njord niveau 5**) | les orbes d'eau du joueur sont **50 % plus grosses** (toujours : dessin et zone qui touche) ; pendant le typhon, **10 dégâts par tour** au lieu de 5 |
  | 💧 Source de Njord (étape 229, après Typhon mystique) | chaque fois que la **spéciale part** (Estoc, Potion...), **3 orbes d'eau** apparaissent en cercle autour du joueur (1,6 m, sur le sol où l'on marche) |
  - **Étape 229** (demande du 07/12/2026) : Njord a des **« cartes seules »** (comme Aquafulgur) et **Typhon mystique est sa 1re carte, proposée seule** : Combo, Tourbillon et Estoc de Njord, Source de Njord et Typhon mystique 2 demandent Typhon mystique. Typhon 2 et 3 sont des `AmeliorationTyphon` aux réglages plus forts (la dernière carte prise règle le typhon, comme Kirin 2).
  - **Étape 278** (demande du 14/12/2026) : **nombre d'orbes limité** (`AmeliorationTyphon.orbes_max`) : **9** avec Typhon mystique (6 avant l'étape 532), **18** avec Typhon mystique 2 (12 avant), **sans limite** avec Typhon mystique 3 (choix de la personne). Au lancer, les orbes libres **les plus proches du joueur** sont capturées d'abord, jusqu'à la limite ; les autres restent au sol. Un sort relancé quand le typhon est plein le prolonge quand même.
  - **Étapes 535 et 536** (demande du 24/12/2026, parmi 5 idées de Claude) : le **dessin** du typhon. **Typhon 1 et 2 : un ruban d'eau**, chaque orbe
    laisse une traînée qui se tord ; à partir de 7 orbes environ, elles se rejoignent en un anneau fermé. **Typhon 3 : un dragon d'eau**, les orbes
    deviennent son corps enroulé autour du héros et la 1re reste devant lui, c'est la **perle** qu'il poursuit ; 1 orbe = petit dragon de 4,5 m,
    9 orbes et plus = adulte, tout le cercle. **Rien d'autre ne change** (dégâts, durée, nombre d'orbes, zone qui touche). Idées non retenues : la
    spirale, l'œil du typhon, la pluie finale.
  | 💧⚡ Aquafulgur (Eau niveau 7 + Foudre niveau 7 ; étape 171, demande du 03/12/2026) | Effet |
  |---|---|
  | ~~Combo / Tourbillon / Estoc d'Aquafulgur~~ | **retirés à l'étape 204** (demande du 05/12/2026) : Aquafulgur n'a plus que Kirin et Kirin 2, **proposées seules** (pas de cartes sans élément pour compléter, `Element.cartes_seules`) : Kirin est donc le **premier et unique choix** la 1re fois qu'on choisit Aquafulgur |
  | 🐉 Kirin (refait à l'étape 216, demande du 06/12/2026) | les orbes d'eau du joueur **s'envolent** (après 0,3 s au sol) et forment au-dessus de lui un **énorme nuage noir** qui le suit (même d'une salle à l'autre) et **grossit avec chaque orbe** (**35 au plus** ; le nombre d'orbes est écrit au milieu du nuage). Dès **10 orbes** : **pluie** sur le terrain, **+5 PV toutes les 2 s** au joueur jusqu'à la fin du nuage. À **15 orbes, puis toutes les 5 orbes** (20, 25, 30, 35) : **foudroiement**, un gros éclair bleu qui tombe sur l'ennemi qui a **le plus d'ennemis autour de lui** (à égalité, le plus proche du joueur) : **100 dégâts** + 1 charge de foudre à **chaque ennemi dans 3,5 m** (coup du joueur : ses bonus comptent). **Après le 5e foudroiement** (à 35 orbes), le nuage **se dissipe**. Un nouveau nuage ne peut commencer à se former que **30 s après la fin** du précédent ; pendant ce temps (et quand le nuage est plein), les orbes restent **au sol, normales** (soin ou dégâts au contact). Choix du 06/12/2026 : éclairs à 15, 20, 25, 30, 35 (pas à 10) ; orbes normales pendant l'attente. Choix faits sans demander : un foudroiement sans ennemi à toucher **attend** le prochain ennemi ; 0,6 s au moins entre deux foudroiements ; une orbe en route ne soigne ni ne blesse, et le Typhon mystique ne la capture pas. Avant l'étape 216 : orbes noires à 3 vies qui lançaient un éclair de 30 dégâts au 3e contact. **Étape 236 (demande du 07/12/2026)** : dégâts et soins **divisés par 2** (avant : 200 dégâts, 5 PV par seconde) ; le nuage est **un peu transparent** (alpha 0,55, sans contour noir : on voit le terrain à travers) et **plus haut** (8 m au-dessus du joueur et 2,5 m vers le haut de l'écran sur un téléphone debout, 6 m sur un écran large ; 5,5 m avant) . **Étape 255 (demande du 11/12/2026), refait en DEUX TEMPS** : 1) **il se charge** : plus de pluie ; **toutes les 5 orbes**, un **éclair** classique (`eclair.tres`, 30 dégâts + 1 charge de foudre) sur l'ennemi le plus proche du joueur ; 2) **plein (35 orbes)**, **il pleut pendant 35 s** (le temps restant est écrit au milieu du nuage) : +5 PV toutes les 2 s et **un foudroiement toutes les 5 s** ; puis il se dissipe et le suivant attend 30 s. Un éclair ou un foudroiement sans ennemi à toucher attend le prochain ennemi |
  | 🐉 Kirin 2 (après Kirin ; refait à l'étape 216, demande du 06/12/2026) | le nuage peut contenir **50 orbes** (au lieu de 35 ; 45 à l'étape 216, 50 depuis l'étape 218), donc **8 foudroiements** (à 15, 20, ..., 50 orbes) avant de se dissiper ; foudroiements à **150 dégâts** (au lieu de 100) ; pluie à **10 PV toutes les 2 s** (au lieu de 5) (étape 236 : divisés par 2, avant 300 dégâts et 10 PV par seconde). (Avant l'étape 216 : chaque éclair du joueur passait par l'orbe d'eau la plus proche et la chargeait.) **Étape 255** : plein à 50 orbes, il pleut pendant **50 s** (au lieu de 35), foudroiements 150, pluie 10 PV. **Étape 548** (demande du 24/12/2026) : il faut l'**Eau niveau 9 ET la Foudre niveau 9**. **Étape 551** (demande du 25/12/2026) : tous les dégâts de Kirin **× 2** : foudroiements 200 (Kirin) et 300 (Kirin 2), éclairs du nuage 60 (`eclair_kirin.tres`) ; le Kirin du Marché noir ne change pas. |
  | 💨⚡ Supersub (Vent niveau 7 + Foudre niveau 7 ; étape 172, demande du 03/12/2026) | Effet |
  |---|---|
  | Combo Supersub | **tous les coups** du combo portent le vent ET la foudre (charges ; les premiers attirent, le dernier repousse) ; le dernier pose **2 charges de foudre** |
  | Tourbillon Supersub | l'attaque chargée porte le vent ET la foudre ; **2 charges** |
  | Estoc Supersub | la spéciale porte le vent ET la foudre ; **2 charges** |
  | 🌙 Supersub | chaque ennemi **étourdi** par le joueur lui donne **1 cumul de Supersub** (statut sur le joueur, 10 au plus). À **10 cumuls** : **état Supersub** (anneau aux pieds du joueur). Pendant l'état, chaque ennemi touché par un coup de l'**arme** (combo, attaque chargée, spéciale ; pas les sorts ni les effets) reçoit une **lame**, en alternance : **lame d'éclair** (10 dégâts + 1 charge de foudre), puis **lame de vent** (10 dégâts, l'ennemi est **attiré** vers le joueur, 7 m/s). L'état **consomme 2 cumuls par seconde** (5 s) et s'arrête à 0 ; **pas de cumul gagné pendant l'état**. Choix du 03/12/2026 : coup 1 lame d'éclair, coup 2 lame de vent, etc. ; l'alternance se fait sur toutes les lames (pas par ennemi) |
  | 🔥⚡ Plasma (Feu niveau 7 + Foudre niveau 7 ; étape 223, demande du 07/12/2026, sur le modèle d'Aquafulgur : une carte, proposée seule) | Effet |
  |---|---|
  | 💥 Blaster | les coups de l'**arme** (combo, attaque chargée, spéciale) ne posent **plus de Brûlure** et ne laissent **plus de zone de feu** (les sorts gardent leur feu). Chaque ennemi **étourdi** par le joueur lui donne **1 charge de plasma** (**2** pour un boss, mini-boss et M le Maudit compris : étape 227) (statut sur le joueur, 5 au plus, **jamais perdues**). À **5 charges** : **état Plasma**, 7 s : **+25 %** de vitesse de déplacement et d'attaque, et le **3e coup du combo** lance un **rayon d'énergie** (jaune au bord rouge) tout droit, **28 m**, **1,6 m** de large : **60 dégâts + 5 Brûlures** à chaque ennemi touché (étape 562, demande du 25/12/2026 : +50 % ; avant : 39,9, et 33,25 avant l'étape 299) (**même dégâts sur un boss** depuis l'étape 274, demande du 11/12/2026 ; avant : × 1,34 = 89 ; étape 290, demande du 16/12/2026 : dégâts ÷ 2, avant : 66,5 ; étape 249, demande du 10/12/2026 : dégâts ÷ 2 ; avant : 133, et 178 sur un boss ; étape 248, demande du 09/12/2026 : un tiers en moins, et un tiers de moins sur les boss ; avant : 200, et × 2 sur un boss = 400, étape 227), **traînée de feu** au sol pendant **10 s** (d'un seul morceau depuis l'étape 227, coupée dans les murs ; elle pose le feu 1 fois par seconde ; le rayon fige peu l'image : `facteur_ressenti` 0,3). L'état ne revient que **10 s après sa fin** |
  Choix faits sans demander (07/12/2026) : le rayon **traverse tout** (murs, ennemis) ; la traînée de feu =
  petites zones tous les 1,6 m, seulement sur le sol où l'on marche ; pas de charge gagnée PENDANT l'état,
  mais on en gagne pendant les 10 s d'attente ; si les 5 charges sont là à la fin de l'attente, l'état
  revient tout seul.
  Les améliorations d'un élément combiné (Tempête de fuego, Typhon mystique, Kirin, Supersub, Blaster) sont proposées dès que la
  combinaison est débloquée.
  Le « +1 Brûlure » du dernier coup est un ajout (sinon une carte n'apportait rien à un joueur qui a déjà
  le feu et le vent sur cette partie) : à confirmer. **Attention** : le vent n'a que **12 choses** en tout
  (cartes + objets) : il en faut 7 sur 12 pour le niveau 7 (voir `docs/PEAUFINAGE.md`).
  Le niveau demandé est un réglage de l'élément combiné (`niveau_requis_composants`).
- **Combo en 3 niveaux** (étape 151) pour l'**eau**, le **feu** et la **foudre** (pas encore le vent) :
  | Niveau | Effet |
  |---|---|
  | Combo d'eau 1 (feu 1, foudre 1) | le **dernier coup** du combo (le 3e à l'épée, le 4e à l'arme de jet) pose **1 cumul** (Mouillé, Brûlure, charge de foudre) |
  | Combo 2 (demande le 1) | le dernier coup pose **2 cumuls** |
  | Combo 3 (demande le 2) | **chaque coup** du combo pose 1 cumul (le dernier en pose toujours **2** : un niveau n'enlève rien) |
  Avant l'étape 151, une seule carte « Combo d'eau » mettait l'eau sur les 3 coups. Réglages
  `BonusElement.seulement_dernier_coup` et `cumuls_en_plus_dernier_coup` (→ `Attaque.cumuls_par_element`).
- **Tout repart à zéro à chaque partie** (niveau 1, aucun élément).

### Éléments
| Élément | Effet sur la cible touchée |
|---|---|
| **Feu** | **Brûlure** : chaque coup ajoute **1 cumul (10 au plus)** ; **1,5 dégât par seconde par cumul** (étape 140, divisé par 2 ; 3 entre les étapes 66 et 140, 5 avant : 3 cumuls = 4,5/s, 10 cumuls = 15/s), pendant 3 s (un nouveau coup relance les 3 s ; tous les cumuls partent ensemble à la fin). Le mini-boss aussi est limité à 10 cumuls. |
| **Eau** (étape 21) | **Mouillé** : 1 cumul par coup (**5 au plus**, s'efface après 4 s sans coup). À **5 cumuls**, ou quand un ennemi mouillé **meurt**, il lâche **une goutte par cumul** : elles flottent 0,5 s puis foncent sur les ennemis les plus proches (**12 dégâts** chacune depuis l'étape 225, 6 avant ; sur lui-même s'il est seul). **Tous les 5 coups d'eau**, une **orbe d'eau** apparaît entre l'ennemi touché et le joueur : le joueur qui la ramasse regagne **1 PV** (8 avant l'étape 40, 4 avant l'étape 83, 2 avant l'étape 152 ; **+1 avec Ressac 2**), l'ennemi qui la touche subit **36 dégâts** (12 avant l'étape 225). Elle n'est **active qu'1 s après son apparition** (elle grossit pendant ce temps) et s'évapore après **15 s** (10 avant l'étape 56). |
| **Vent** | **Gros recul** : chaque coup repousse l'ennemi bien plus loin (+10 de recul). Pas de statut. **Sur le combo** (étape 94) : les coups **avant le dernier attirent** l'ennemi vers le joueur (environ 1 m), le **dernier le repousse** (gros recul). **Étape 177** : avec la carte **Combo de vent**, le dernier coup **ne repousse plus** (`BonusElement.recul_dernier_coup` = 0) ; la nouvelle carte **Combo de vent 2** (après Combo de vent) le fait **repousser légèrement** (× 0,5). Les combos des combinaisons (Combo ardent, de Njord, Supersub) gardent leur gros recul, sauf si le joueur a aussi Combo de vent. |
| **Foudre** | **1 charge de foudre** par coup. À **5 charges**, la cible est **étourdie 1 s** (elle ne bouge plus et n'attaque plus) et les charges disparaissent. Les charges s'effacent après 4 s sans nouveau coup. **Résistance (étape 153)** : un ennemi étourdi ne peut plus l'être pendant **10 s après la fin** de son étourdissement (« Résiste » s'affiche ; les charges disparaissent quand même à 5). Vaut pour tout statut Étourdi (Coup de pommeau, Réaction en chaîne...), pas pour la courte interruption des gros coups, et pas pour le joueur. |
- Les éléments, les statuts et les bonus sont des fichiers de données (`donnees/elements/`,
  `donnees/statuts/`, `donnees/bonus/`).
- **Éclairs plus visibles (étape 153)** : les éclairs (Arc électrique, Réaction en chaîne, Pas de l'éclair,
  éclair du Tourbillon de foudre) sont des **zigzags** avec un cœur presque blanc visible à travers tout,
  un halo coloré, un éclat au point d'impact et un petit clignotement (0,45 s). La braise qui saute d'un
  ennemi à l'autre reste un trait simple.
- **Bonus de foudre renforcés (étape 141, demande du 02/12/2026)** :
  - **Estoc de foudre** (spéciale) : si la spéciale **achève un ennemi**, sa **recharge est rendue** (elle est
    prête aussitôt ; « Spéciale prête ! » s'affiche).
  - **Tourbillon de foudre** (attaque chargée) : quand elle part, un **éclair** tombe sur **tous les ennemis
    qui ont déjà au moins 1 charge de foudre**, à n'importe quelle distance, et leur ajoute **1 charge**
    (sans dégâts ; à 5 charges, l'ennemi est étourdi comme d'habitude).
- **Potions élémentaires (étape 215, demande du 05/12/2026)** : quand la spéciale choisie est la **Potion**,
  les cartes d'élément de la spéciale sont **remplacées** par des cartes « Potion » (les cartes de l'Estoc ne
  sont plus proposées, et inversement). La Potion rend toujours ses **50 PV**, puis :
  | Carte | Effet en plus quand on boit |
  |---|---|
  | 🔥 Potion de feu | une **zone de feu** sous le joueur pendant **10 s** (elle brûle les ennemis ; les objets de zone de feu marchent) |
  | 💧 Potion d'eau | **Régénération** : **2 PV par seconde** pendant **10 s** (20 PV en tout) |
  | ⚡ Potion de foudre | **Célérité** : **+20 % de vitesse de déplacement** pendant **5 s** |
  | 💨 Potion de vent | les ennemis à **4 m** autour du joueur sont **repoussés** (coup sans dégâts, qui porte le vent) |
  | Potion de Njord (eau + vent) | Régénération + poussée ; les ennemis repoussés sont **mouillés** (2 Mouillé) |
  | Potion Supersub (vent + foudre) | Célérité + poussée ; **2 charges de foudre** aux ennemis repoussés |
  | Potion ardente (feu + vent) | zone de feu + poussée ; **2 Brûlures** aux ennemis repoussés |
  - **Étape 228** (demande du 07/12/2026) : chaque carte Potion demande le **niveau 4 de son élément** (Potion de
    Njord : Njord niveau 4...). Avant, la carte de la spéciale n'est pas proposée du tout au joueur à la Potion.
  - Plusieurs cartes Potion se cumulent (ex. Potion d'eau + Potion de vent : Régénération + poussée qui mouille).
  - Elles comptent pour le **niveau d'élément** comme les cartes de l'Estoc. Une carte qui demande un Estoc
    (**Coupe-vent** : Estoc de vent ; **Pas de l'éclair** : Estoc de foudre) accepte aussi **sa Potion**
    (« Débloqué par : 💨 Estoc de vent ou sa Potion »).
  - Données : `BonusPotion` (`donnees/bonus/potion_*.tres`), statuts `regeneration.tres`, `celerite.tres`.
- **Réaction feu + foudre : aucune pour l'instant**, reportée au peaufinage (`docs/PEAUFINAGE.md`).
- **Réactions élémentaires (étape 157, demande du 03/12/2026)** : un coup d'un élément sur un ennemi qui porte
  beaucoup de cumuls d'un statut **consomme** ces cumuls et fait apparaître un effet. Toujours actives à
  l'étape 157 ; **depuis l'étape 159, il faut la CARTE** qui donne la réaction (`AmeliorationReaction`).
  - **🌪 Tempête de fuego** (vent sur feu ; « Tornade de fuego » à l'étape 157 ; carte des Vents ardents ; **étape 255** :
    **8 dégâts** par Brûlure consommée et par seconde au lieu de 10, et **l'ennemi qui l'a fait naître ne peut pas en refaire
    naître une pendant 10 s** : `ReactionElementaire.delai_par_ennemi`, ses Brûlures restent sur lui) : un coup de **vent** du joueur (attaque, sort, projectile) sur un
    ennemi qui a **10 Brûlures ou plus** retire toutes ses Brûlures ; une **tornade de feu** naît à cet
    endroit (même si ce coup l'achève). Elle dure **0,5 s par Brûlure consommée** et inflige, **chaque
    seconde** (dès son apparition), **10 dégâts par Brûlure consommée** (× Maîtrise élémentaire) aux ennemis
    à **2,4 m** (1,6 m avant l'étape 166 : la zone qui brûle est 50 % plus large que le dessin de la tornade).
    Depuis l'étape 166, sa **taille** (dessin et zone) est **proportionnelle aux Brûlures consommées** : normale
    pour 10, × 1,5 pour 15 (Chandelle infernale)... Ex. 10 Brûlures : 5 s, 100 dégâts par seconde. Elle ne bouge pas seule, mais les attaques du
    joueur qui **déplacent** les ennemis (Bourrasque et ses échos, coups de vent, gros reculs) la **poussent**
    de la même façon (les premiers coups du combo du vent l'**attirent**) ; elle reste sur le sol de la salle.
- **Tourbillon de vent (étape 160, demande du 03/12/2026)** : pendant qu'on **charge** l'attaque chargée
  (bouton maintenu plus de 0,15 s), les ennemis à **6 m** ou moins sont **attirés** vers le joueur
  (3,5 m/s, moins s'ils résistent au recul ; ils s'arrêtent à 1,3 m). Puis l'attaque les repousse.
  **Étape 173** : cette poussée est **divisée par 2** (recul de l'attaque + recul du vent, × 0,5 :
  `BonusElement.facteur_recul` → `Attaque.facteur_recul`).
- **Échos de la Bourrasque (étape 157)** : comme la Bourrasque se lance à tout moment, ses échos continuent
  pendant une roulade ou une attaque (ils n'attendent que si le joueur est étourdi).

**Aspiration** (statut, étape 165, demande du 03/12/2026) : pendant **2 s**, le monstre qui la porte devient un
tourbillon qui **attire tout ce qui est à 5 m autour de lui** : les **autres ennemis** (3 m/s depuis l'étape 174, 6 avant ; moins s'ils résistent
au recul ; ils s'arrêtent à 1,3 m), les **projectiles des ennemis** (déviés vers lui, puis **avalés** à 0,8 m) et
les **Tempêtes de fuego** (elles viennent sur lui). Il continue d'agir normalement. Anneaux vert pâle au sol qui
se resserrent (un peu plus transparents depuis l'étape 174, où l'aspiration est aussi **2 fois moins forte**, projectiles
compris ; encore plus discrets depuis l'étape 192 : environ 40 % de moins). Posée par **Tourbillon de vent 2** (attaque chargée de vent) et l'objet **🌑 Siphon** (3e coup du combo).

### Déroulement d'une partie
- Depuis le hub, le portail lance une partie, qui traverse **quatre mondes** (étapes 20, 36 et 237) :
  1. **Les Ruines** : **8 salles** (6 avant l'étape 212), puis le **mini-boss** ;
  2. le mini-boss vaincu, un **portail** mène au **Glacier** (sol gris-bleu, murs bleu sombre, piliers
     de glace pâle, ciel froid ; couleurs choisies pour bien voir la salle et les monstres) :
     on y arrive dans une **fontaine de soin**, puis **10 salles** (11 avant l'étape 274 ; fontaine comprise ; 6 avant l'étape 193, 7 avant l'étape 198, 9 avant l'étape 212, demandes du 05/12/2026) et le **boss du Glacier** ;
  3. le loup-garou vaincu, un portail mène à **la Crypte** (étape 36 : sol de pierre sombre, murs presque
     noirs, tombeaux de pierre pâle verdâtre, ciel violet et brume verte, lumière de lune verdâtre) :
     une fontaine, **9 salles** (11 avant l'étape 274, 6 avant l'étape 198, 9 avant l'étape 212) et le **Gardien de la Crypte**. Pas d'élément Ombre pour l'instant (choix du
     30/11/2026). Ennemis **de la Crypte** depuis l'étape 52 (corbeaux, spectres, nécromanciens) ;
     son boss est le **Vampire** (étape 55) ;
  4. le Vampire vaincu, un portail mène au **Volcan** (étape 237, demande du 07/12/2026 « crée le monde 4 avec
     la même méthode que les autres mondes » ; thème choisi sans demander, à changer si besoin : le feu, à
     l'opposé du Glacier) : basalte sombre, dalles **fissurées de lave** qui brillent, cristaux de magma (aussi
     autour du pied des piliers), flaques de lave **décoratives** (sans dégât), rochers, braseros, fumerolles,
     obsidienne ; ciel rouge sombre, brume rouge, **braises** qui montent. Une fontaine, **11 salles**, puis
     son **gardien**. **PV × 2,5** et **expérience × 2,5**. C'est maintenant le dernier monde : sa victoire
     termine la partie.
     Ennemis **du Volcan** (étape 238, choisis sans demander) : tous leurs coups portent le **feu** (Brûlure) ;
     - **Molosse de lave** (loup repeint basalte et lave) : rapide, bond + morsure ;
     - **Pyromancien** (mage repeint cendre et flammes) : tireur, **boules de lave** lentes qui **explosent**
       (rayon 1,8 m) sur le joueur ou sur un mur ;
     - **Squelette calciné** : à sa mort, un **disque orange** se remplit au sol (1,1 s), puis il **explose**
       (rayon 2,5 m) : joueur et alliés touchés (16 dégâts × la difficulté, sauf en roulade) ET **les autres
       ennemis** (50 % de ses PV max ; vaincus = comptés pour le joueur). Pas d'explosion s'il s'effondre
       (son mini-boss vaincu). Synergie voulue : l'achever au milieu des autres, réactions en chaîne ;
     - mini-boss **Titan de magma** (golem repeint : basalte, articulations de lave qui brillent) : Poing de
       magma (zone autour de lui), Ruée de lave ; énervé : **Séisme de magma** (onde de choc) et **Appel des
       cendres** (2 Squelettes calcinés, 3 au plus), dont l'explosion le blesse aussi.
     Boss **du Volcan : le Roi des cendres** (étape 239, attaques proposées puis validées le 07/12/2026, SANS le
     « Choc thermique » : refusé) : le barbare en géant (× 1,75) d'obsidienne et de lave, marteau de forge.
     **6 720 PV** (× 1,2 en partie ; 4 800 avant le 07/12/2026 : +40 %). Phase 1 (4 attaques) :
     - **Marteau de forge** (de près, bande de 2,2 m × 4,2 m devant lui, 26 dégâts) : une **fissure de lave**
       (6 m × 1,6 m) reste **6 s** et pose 1 Brûlure toutes les 0,5 s à qui est dessus (pas en roulade) ;
     - **Pluie de météores** (toutes les 13 s) : **5 cercles** (rayon 1,6 m), un sous le joueur, les autres
       autour ; météores **1,5 s** plus tard (20 dégâts) ; chacun laisse un **rocher de basalte** (vrai mur)
       **8 s**, sauf si quelqu'un est dessus. Les rochers arrêtent les projectiles (ceux du joueur aussi) ;
     - **Charge du titan** (de loin, 10 m, 28 dégâts) : s'il heurte un **mur ou un rocher** de face, il est
       **Sonné 2 s** (le statut Sonné prolongé) : la fenêtre pour frapper. Idée : se placer devant un rocher ;
     - **Souffle ardent** (cône de 70°, 6,5 m, 14 dégâts) : **5 Brûlures** d'un coup.
     Phase 2 (étape 240, à la moitié de sa vie : il s'énerve, × 1,2 de vitesse, et 3 attaques de plus) :
     - **Marée de lave** (toutes les 16 s) : la salle est coupée en deux (en long ou en large, au hasard) ; la
       moitié où est le joueur **clignote en rouge 2 s**, puis devient **lave 6 s** : 8 dégâts + 1 Brûlure
       toutes les 0,5 s (pas en roulade) ;
     - **Geysers en spirale** (toutes les 11 s) : **16 geysers** (rayon 1,1 m, 18 dégâts) en spirale autour de
       lui (premier à 1,8 m, chaque suivant + 0,5 m et + 40°), un cercle toutes les 0,1 s, jaillissement 0,7 s
       après son cercle : une colonne de feu ;
     - **Cœur en fusion** (la première de la phase 2, puis toutes les 40 s) : **bouclier de basalte** (dégâts
       reçus × 0,1, brûlures comprises ; il ne bouge plus, mais attaque encore) et **3 Squelettes calcinés**.
       Seule **l'explosion d'un Squelette calciné** près de lui (rayon de l'explosion + 1,2 m, son corps est
       large) **brise le bouclier** : il est **Sonné 2 s**, et reçoit tous les dégâts de cette explosion.
       Sans squelette pendant 3 s, il en rappelle ; le bouclier se fissure tout seul après 25 s (sécurité).
     Ses « grandes » attaques (météores, marée, geysers, cœur) sont espacées d'au moins 3 s.
  Le joueur garde tout d'un monde à l'autre (niveau, objets, or, sort).
- **Changement de salle** (étape 211, pour la fluidité) : court **fondu au noir** (0,15 s), la salle se
  construit à l'abri, puis l'écran revient (0,25 s) ; les vagues attendent la fin du fondu. À l'entrée
  d'un monde : écran noir **« Chargement… »** le temps de préparer les modèles et les shaders du monde.
- **Fluidité (étape 273, demande du 11/12/2026)** : la roue de la Loterie est dessinée en une seule image ; Buddy se
  relève sans recréer son modèle ; les épées de Damoclès partagent leurs formes ; au plus **14 effets de sort** à la
  fois (au-delà, l'effet en plus n'est pas montré : les dégâts restent) ; particules et textes 3D sans ombre ; ombres
  du hub jusqu'à 40 m (comme en partie).
- **Expérience selon le monde** (étape 198, demande du 05/12/2026) : les ennemis du Glacier donnent
  **+50 %** d'expérience (× 1,5), ceux de la Crypte **+100 %** (× 2), boss et M le Maudit compris
  (`Monde.multiplicateur_experience`). Zango le Dozo affiche l'expérience déjà multipliée.
  Les ennemis sont plus solides dans les mondes suivants (étape 39, `Monde.multiplicateur_vie_ennemis`) :
  **PV × 1,5** dans le Glacier, **× 2** dans la Crypte. Pas les boss (PV réglés à la main), mais bien les
  créatures qu'ils invoquent.
  **Étape 228** (demande du 07/12/2026) : en partie, les PV de **tous les ennemis** sont **× 1,1** (+10 %, créatures
  invoquées comprises) et ceux des **boss** (boss de monde, mini-boss, M le Maudit, mini-boss du Parieur) **× 1,2**
  (`Salle.FACTEUR_VIE_ENNEMIS` / `FACTEUR_VIE_BOSS`). Zango les affiche déjà multipliés. Pas dans le bac à sable.
  En plus, la **difficulté monte à chaque salle** de la partie (étape 67, réglages de la partie) :
  **+5 % de PV** par salle déjà traversée (3 % avant l'étape 70 ; en plus du monde ; ex. 20e salle : × 2), et
  **+1 ennemi par vague toutes les 4 salles** (5 avant l'étape 70 ; jusqu'à +5). Pas dans la salle du boss.
  **Ennemis d'élite (étape 248, demande du 09/12/2026 : « trop d'ennemis à partir du monde 3, mais les salles
  doivent rester difficiles » ; solution choisie par Noé parmi 3)** : à partir du **3e monde** (la Crypte), chaque
  groupe de **3 ennemis en plus** d'une vague (ceux ajoutés par la difficulté ci-dessus) devient **UN élite** :
  plus grand (× 1,3), lueur dorée et anneau d'or au sol, **PV × 3**, **dégâts +30 %**, **expérience et or × 3**
  (`Partie.monde_debut_elites` = 3, `ennemis_par_elite` = 3 ; ex. +5 ennemis = 1 élite + 2 ennemis). Jamais un
  boss ni un mini-boss. En coop, le serveur dit aux téléphones quels ennemis sont des élites. Chez Zango, le
  bestiaire de la Crypte et du Volcan le rappelle.
  Depuis l'étape 124 (demande du 02/12/2026), les **dégâts des ennemis** montent aussi, très doucement :
  **+2 % par salle déjà traversée** (boss, mini-boss, M le Maudit et créatures invoquées compris ; coups,
  projectiles, zones et dégâts dans le temps ; ex. 1er boss +12 %, 20e salle +40 %).
  **Étape 236 (demande du 07/12/2026, « augmente les dégâts de tous les ennemis de manière progressive »)** :
  **+3 % par salle** au lieu de +2 % (choix fait sans demander : la 1re salle ne change pas, l'écart grandit à
  mesure qu'on avance : 10e salle +30 % au lieu de +20 %, 20e +60 % au lieu de +40 %, 40e +120 % au lieu de +80 %).
  **Étape 247 (demande du 08/12/2026, « augmente les dégâts des monstres, courbe comme celle de l'XP », choix
  « Forte »)** : **+4 % par salle**, puis, après **13 salles traversées**, × **1,03 de plus à chaque salle**
  (ça se cumule), comme la courbe d'expérience (droite jusqu'au niveau 13, puis +10 % par niveau) :
  multiplicateur = (1 + 0,04 × salles) × 1,03^(salles − 13). Exemples : 10 salles × 1,4 (avant 1,3) ;
  20 salles × 2,2 (avant 1,6) ; 30 salles × 3,6 ; 40 salles × 5,8 (avant 2,2). Réglages de la partie :
  `bonus_degats_par_salle` (0,04), `croissance_degats_par_salle` (0,03), `salle_debut_croissance_degats` (13).
  La **victoire** (et sa prime d'Essence) arrive quand le boss du dernier monde est vaincu.
  Depuis l'étape 163 (demande du 03/12/2026) : **tous les ennemis font 20 % de dégâts en plus** (réglage
  « Facteur Degats » de chaque ennemi, 1,2 ; boss compris ; en plus de la difficulté qui monte), et **une vague
  qui n'est pas vaincue en 27 s** (7 s à l'étape 163, +10 s aux étapes 169 et 192) est rejointe par **la vague suivante** (s'il en reste une) : on ne peut plus
  prendre son temps.
- Mondes : `donnees/mondes/*.tres` (salles, boss, matériaux du décor, ciel, lumière).
- **Portes** (étape 82) : une porte reste **terne** pendant sa 1re seconde (elle ne marche pas encore), puis
  s'illumine. Si le joueur est déjà dessus quand elle s'allume, il doit y **rester 1 seconde** (un anneau
  se remplit au sol, « reste dessus ») ; s'il en sort, il pourra y revenir normalement.
- La 1re salle est un combat. Ensuite, quand une salle est terminée, **2 portes** s'ouvrent : chacune
  annonce le type de la salle suivante, le joueur choisit sa route. Après la 6e salle, une seule
  porte mène au mini-boss.
- Types de salle (`donnees/salles/`) :
  | Type | Contenu | Chance d'être proposé |
  |---|---|---|
  | Combat | 2 vagues (2 puis 3 ennemis) | élevée |
  | Combat difficile | 3 vagues (3, 3, 4 ennemis), expérience ×1,5 | moyenne |
  | Fontaine de soin | pas de combat, rend 50 % des PV (une fois) | faible |
  | Salle au trésor | 2 vagues, puis un coffre : 1 objet parmi 3 | faible |
  | Combat doré (étape 107 ; le Combat de sagesse, créé à l'étape 120, a été supprimé à l'étape 137) | des ennemis comme un combat normal (vagues de 2 et 3), qui lâchent **4 fois plus d'or** (2 fois avant l'étape 174, 3 fois avant l'étape 192) | poids 1,5 |
  | **Coffre-fort de Midas** (étape 108, salle spéciale) | pas de combat : **2 coffres au trésor** + le **trésor de Midas** (coffre doré : on choisit **n'importe quel objet** du catalogue des trésors, pas encore possédé, dans une liste ; « Plus tard » pour revenir) | **1 chance sur 40** de remplacer une porte (jamais la porte du boss ; 1 sur 20 avant l'étape 193) |
- Une fontaine compte comme une des salles du monde : c'est un choix entre se soigner et gagner de l'expérience.
- **Plans de salle** (étape 201, demande du 05/12/2026) : les salles de combat (normal, difficile, doré) et
  au trésor des **3 mondes** tirent au hasard l'un de **10 plans** (avant : 3 plans, piliers, couloirs et
  salle ouverte, gardés pour les salles spéciales) ; les **4 derniers plans vus** ne sont pas repris
  tout de suite (`Partie.PLANS_A_EVITER`), pour que les salles alternent. Formes variées mais qui restent
  **à peu près carrées ou rectangulaires** (choix de la personne, pour le gameplay) :
  | Plan | Forme |
  |---|---|
  | La cour | carré, 4 piliers en carré et 2 murets sur les côtés |
  | La galerie | large rectangle, 2 rangées de piliers |
  | La croix | rectangle avec une niche en haut (portes) et en bas (départ) |
  | Les alcôves | rectangle avec une niche de chaque côté |
  | L'équerre | grand rectangle + une aile en bas à droite (léger L) |
  | Les murets | carré, 4 murets en coin (abris) autour d'une place |
  | La nef | long rectangle vertical, 2 rangées de piliers |
  | L'éboulis | rectangle, blocs de pierre tombés çà et là |
  | Le T | large barre en haut (portes), tige en bas (départ) |
  | Le vestibule | rectangle + petite entrée en bas (départ) |
  Chaque monde les habille avec son propre décor (dalles, murs, objets : `Monde.decor`).
  Les **salles de boss** (Ruines, Glacier, Crypte) tirent l'une de **3 arènes** très aérées : l'arène
  carrée d'origine, **la grande cour** (piliers seulement près des murs) et **la grande croix** (coins
  rentrés) ; le milieu reste vide sur 6 m (la course du loup-garou tourne à 8 m du centre).
- Le joueur garde sa vie, son niveau et ses bonus d'une salle à l'autre ; tout repart à zéro au hub.
- Les **créatures invoquées** (par un boss ou un nécromancien) ne donnent **ni Essence ni expérience** (étape 65).
- Boss du dernier monde vaincu : écran **« Victoire ! »** puis retour au hub. Le tableau de fin indique
  le monde et la salle atteints (« Le Glacier · salle 3 / 6 »).

### Événements de salle : la maison de monstres (étape 44)
- En entrant dans une salle de **combat** (combat, combat difficile, salle au trésor ; **pas** la salle du
  boss ni la fontaine), la partie tire les événements : **1 chance sur 20** d'une **maison de monstres** (1 sur 10 avant l'étape 192).
- Elle s'annonce **en rouge** en grand (« MAISON DE MONSTRES ! ») et dans le menu Pause (titre de la salle).
- Chaque vague a **deux fois plus d'ennemis**. Après la dernière vague, le **mini-boss du monde** surgit
  (au point d'apparition le plus éloigné du joueur, annoncé en rouge) ; la salle est finie quand il est vaincu.
- Dans une **salle au trésor**, une maison de monstres donne **2 coffres** à la fin (étape 46).
- Ailleurs, elle donne un **coffre au trésor** (étape 99 ; de l'étape 75 à 98 : un coffre de statistique). Le
  coffre de statistique existe toujours (pupitre du bac à sable) : un coffre argent et bleu nuit,
  « Statistique », qui propose **3 bonus généraux** (Vigueur, Puissance, Agilité, Concentration) : on en
  choisit 1 (ou de l'or, ou une relance, comme un coffre au trésor). Dans une salle au trésor, pas de coffre de
  statistique : les 2 coffres au trésor restent.
- Mini-boss des maisons de monstres (scènes héritées de `boss.tscn`, 2 fois plus de cumuls pour
  l'étourdir, PV réglés à la main). **Étape 551 (demande du 25/12/2026) : −30 % de PV** : Champion des Ruines 816, Loup alpha 1035, Colosse d'os 1361,
  Titan de magma 1190, Impératrice 1050 (les PV du tableau sont ceux du début du projet) :

  | Monde | Mini-boss | PV | Attaques |
  |---|---|---|---|
  | Ruines | **Champion des Ruines** (pierre bronze) | 450 | Balayage tout autour, charge. Pas de colère |
  | Glacier | **Loup alpha** (gris glacé, rapide) | 570 | Morsure (rectangle, 22), bond (7 m, 20), hurlement : 2 loups des glaces dès le début (3 au plus) |
  | Crypte | **Colosse d'os** (couleur d'os, lent) | 750 | Fauchage tout autour (25), charge ; à 50 % : lueur verte, plus rapide, **onde maudite** |
- Données : `donnees/evenements/*.tres` (`EvenementSalle` : chance, multiplicateur des vagues, mini-boss
  oui/non, annonce, couleur), liste « Evenements » de la partie ; `Monde.mini_boss`.

### M le Maudit : l'embuscade au départ (étape 88, choix du 01/12/2026)
- Quand le joueur touche une porte pour quitter une salle (n'importe laquelle sauf celle du boss, ni, depuis
  l'étape 192 (demande du 04/12/2026), une salle où se trouve une **fontaine**), il y a
  **1 chance sur 160** (étape 618, demande du 30/12/2026 ; 1 sur 80 avant, 1 sur 40 à l'étape 173, 1 sur 20 au début) que **M le Maudit** surgisse : les portes **disparaissent** et « **« M le Maudit » vous
  attaque !** » s'affiche **en grand et en rouge**. Une seule chance par salle.
- M (grande capsule violet sombre, qui luit) : **1000 PV** × le multiplicateur du monde et de la difficulté
  qui monte ; rapporte l'or et l'Essence d'un mini-boss, et **2 fois son expérience** (120, étape 110). Pas interrompu par les coups.
  Il garde ses distances (5 à 10 m) et choisit au hasard parmi ses attaques prêtes :
  | Attaque | Effet | Recharge |
  |---|---|---|
  | **Zones maudites** | 4 disques violets au sol (un sous le joueur, 3 au hasard), de 1,6 m de rayon : le joueur qui marche dessus est **ralenti de moitié** (Entrave) ; ils **explosent 3 s** après leur apparition (**20 dégâts** sur le joueur encore dessus) | 7 s |
  | **Rayon maudit** | après 1 s (couloir au sol), un **rayon continu pendant 3 s** (**28 m** depuis l'étape 618, 14 avant ; arrêté par les murs et les piliers), qui suit **lentement** le joueur (45°/s) : **5 dégâts toutes les 0,25 s** ; puis **2 s de repos** | 8 s |
  | **Téléportations** | **2 à 8 fois de suite** (5 avant l'étape 110 ; toutes les **0,6 s** : 0,3 s de l'étape 163 à l'étape 173), il disparaît et réapparaît ailleurs dans la salle (4 à 12 m du joueur), et lance à chaque fois une **boule d'énergie** sur le joueur (**12 dégâts**) | 9 s |
- Depuis l'étape 163 : **ses dégâts sont doublés** (« Facteur Degats » 2,4 = le double des autres ennemis ;
  les chiffres du tableau sont ceux d'avant ce doublement).
- **Toutes ses attaques posent l'Anti-soin** (élément « Malédiction ») : **aucun soin pendant 4 s**, renouvelé à
  chaque coup reçu (orbes, objets, fontaine : « Anti-soin » s'affiche à la place du « +PV »).
- Vaincu : un court ralenti, puis un **coffre au trésor** là où il est tombé, et **les portes reviennent**
  (les mêmes choix qu'avant). **Étape 198** (demande du 05/12/2026) : **trois coffres** côte à côte au lieu
  d'un : le coffre au trésor, un **trésor de Midas** (au milieu) et un **coffre de statistique**.
- Pour le tester : bac à sable (pupitre → Maudit), ou « Chance Maudit » à 1 dans `niveaux/partie.tscn`.

### La salle du Parieur (étape 109, choix du 01/12/2026)
- **Salle spéciale** : **1 chance sur 40** (1 sur 20 avant l'étape 193) de remplacer une porte (jamais celle du boss). Pas d'ennemis au départ ;
  au milieu, **le Parieur** (étape 639, choix de la personne : un grand maigre très élégant, assis sur un dé d'or géant, sept cartes en éventail dans le dos). Les portes sont ouvertes : on peut partir.
- Il propose une partie de **pierre-feuille-ciseaux** (Pierre bat Ciseaux, Ciseaux bat Feuille, Feuille bat
  Pierre ; égalité : on rejoue) :
  - **le joueur gagne** : il prend **1 trésor**, ou tente le **quitte ou double** : il rejoue ; gagné :
    **2 trésors** ; perdu : **3 mini-boss** surgissent (vaincus : **2 trésors**) ;
  - quand le Parieur gagne, on voit d'abord **sa carte sortir de l'éventail pendant 1,5 s** (« Perdu ! », sans bouton ; étape 642, décidé le 31/12/2026), puis le combat commence ;
  - **le Parieur gagne** : **2 mini-boss** surgissent. Une fois vaincus, le Parieur propose une **revanche**
    (gagnée : **2 trésors** ; perdue : **3 mini-boss**, puis 2 trésors) ou de **partir sans rien**.
- Les mini-boss sont tirés au hasard parmi le Champion des Ruines, le Loup alpha et le Colosse d'os (sans
  doublon). Pendant leur combat, les **portes disparaissent** ; elles reviennent une fois tous vaincus. Depuis
  l'étape 249 (demande du 10/12/2026), le **Parieur et les autres personnages de la salle disparaissent** aussi
  dans un nuage pendant ce combat, et reviennent avec les portes.
- Pour le tester : bac à sable, pupitre → « Poser : Parieur ».
- En coop (08/12/2026) : un pari pour toute l'équipe, mini-boss chez tous, trésors pour chacun (voir Coop).

### La salle de la Loterie (étape 200, demande du 05/12/2026)
- **Une fois par monde**, garantie avant le boss du monde. En entrant dans un monde, on tire au hasard
  la salle terminée après laquelle elle est proposée (de la 1re à l'avant-dernière avant le boss) :
  elle **remplace la dernière porte**. Si le joueur ne la prend pas, elle **revient** au choix suivant ;
  au **dernier choix avant le boss**, si elle n'a toujours pas été visitée, c'est la **seule porte**.
  Elle compte comme une salle (dans les « salles / N » du monde).
- Pas d'ennemis : au milieu, **le forain** (le mage KayKit repeint en costume rouge et or, une baguette
  en main) et sa **grande roue** (estrade rouge bordée d'or, roue en bois, cercle doré, ampoules qui
  clignotent, aiguille rouge en haut, panneau « LA LOTERIE », trois ballons). La roue est un peu
  penchée vers l'arrière pour bien se voir avec la caméra vue de haut.
- **Un seul tirage gratuit** : on parle au forain (« Tourner la roue ! »), la roue fait 5 tours et
  ralentit (4,5 s) jusqu'à un lot (10 parts depuis l'étape 213, toutes aussi probables) :
  | Part | Lot |
  |---|---|
  | ❤ Vigueur / 🗡 Puissance / 👢 Agilité / ⏳ Concentration | ce bonus général, **1 à 3 fois** (au hasard) |
  | ⭐ +2 niv | **2 niveaux** (les montées de niveau habituelles ; la jauge garde ce qu'elle avait) |
  | 🪙 300 | **300 pièces d'or** |
  | 👑 Midas | un **trésor de Midas** (le coffre apparaît à la place de la roue) |
  | 🎰 Bingo | **Super bingo** : **5 améliorations générales**, choisies l'une après l'autre (3 cartes « Général » à chaque fois, comme après un boss) — étape 213 ; le grand titre quitte l'écran avant que le choix s'ouvre (étape 562) |
  | 🔄 +3 | **Choix supplémentaire** : **3 relances de la boutique** du Shopper, pour cette partie (bouton « 🔄 Relancer » dans la boutique : de nouveaux objets, à garder si on revient) — étape 213 |
  | 🎫 -30% | **Carte de fidélité** : les objets du Shopper coûtent **30 % moins cher** pour cette partie (une 2e carte réduit encore : -30 % du nouveau prix) — étape 213 |
- Le lot est annoncé en grand (« Loterie : ❤ Vigueur × 2 ! »), le forain lève les bras, puis la roue
  **disparaît** (elle rétrécit dans un éclat doré). Les portes sont ouvertes dès l'arrivée.
- Pour le tester : bac à sable, pupitre → « Poser : Loterie ».
- **Un vrai spectacle (étape 519, demande du 24/12/2026)** : une scène avec des rideaux rouges qui s'ouvrent quand on approche, une roue dorée refaite. Au
  tirage, la salle s'assombrit, deux projecteurs éclairent la roue, la caméra s'approche quand elle ralentit ; puis le lot éclate en grand.
  **Étape 531 (demande du 24/12/2026)** : plus de texte blanc sur les parts de la roue (l'emoji seul, plus grand ; le nom du lot arrive à
  l'annonce) ; tapis épais posé nettement au-dessus des dalles.

### La salle du Frère de sang (étape 154, demande du 03/12/2026)
- **Salle spéciale rare**, comme le Parieur : **1 chance sur 40** (1 sur 20 avant l'étape 193) de remplacer une porte (jamais celle du
  boss). Pas d'ennemis ; au milieu, **le Frère de sang** : le même modèle que le joueur, mais **tout noir**,
  avec une **cape rouge** (et une lame sombre aux reflets rouges). Depuis l'étape 195 (demande du
  05/12/2026) : le **vrai modèle du héros** (le chevalier), repeint : armure d'acier noirci, cape et
  tabard rouge sang, visage blême, épée et bouclier noirs à bords rouges, avec une **lueur rouge** au sol.
  Il **lève le bras** quand on accepte son pacte.
- Quand on lui parle, il offre **3 améliorations** (2 avant l'étape 198). Chacune se choisit **comme une montée de niveau** :
  2 éléments ou la carte « Général », puis 1 bonus parmi 3 (relance et « prendre de l'or » possibles).
  On ne gagne **pas de niveau**, et il n'y a **jamais l'amélioration du sort**. Il ne les donne **qu'une
  fois** (on ne peut plus lui parler ensuite).
- **Pacte de sang (étape 326, demande du 12/12/2026, remplace les 3 améliorations offertes)** : chaque amélioration
  se PAIE en vie : **10 % des PV max** la 1re fois, puis **+5 %** à chaque pacte (15 %, 20 %...), pris sur la vie
  actuelle (les PV max ne baissent pas). **Autant de fois qu'on veut.** Il refuse s'il resterait moins de 1 PV (on ne
  peut pas mourir en payant), et s'il n'y a plus rien à proposer. Le prix repart à 10 % dans une autre salle.
- Pour le tester : bac à sable, pupitre → « Poser : Frere De Sang ».

### Le Repos des Danaïdes (étape 549, demande du 24/12/2026)
- **Une petite salle** (demande du 24/12/2026) : 18 × 18 m, un peu plus grande que celle de la fontaine (16 × 16 m). Plan `salle_danaides`,
  fait par `outils/salles/generer_plans.py`. Le bassin est au centre, le Shopper derrière lui, entre les deux portes.
- **Toujours juste avant le boss de chaque monde** (étape 553, demande du 25/12/2026 ; avant : 1 chance sur 20 par porte) : après la dernière salle du
  monde, une seule porte y mène, et sa seule porte mène au boss (`Partie.type_avant_boss`). Choix de Claude : elle est **en plus** (elle ne compte pas
  dans le nombre de salles et ne rend pas les ennemis plus forts) ; elle existe aussi avant les boss de l'Horlogerie, du Cirque et de l'Échiquier.
- Au milieu, un **bassin** : une grande **jarre percée** perd son eau par cinq trous, et deux jarres penchées la remplissent sans fin (la légende des
  Danaïdes). **The Lover** (l'ange de l'Ébullition) flotte au-dessus de l'eau. Le bassin est dessiné par le programme (`BassinDanaides`).
- On lui parle : **15 % des PV max** contre de l'or. Premier prix selon le monde : **20, 30, 40, 50** (puis 50) ; **× 2,7** à chaque achat dans cette
  salle (20, 54, 146, 394...). Refus sans rien prendre : vie pleine, pas assez d'or, malus Anti-soin. Le prix repart de zéro dans une autre salle.
- Le **Shopper** est toujours là (`TypeSalle.avec_shopper`), sauf s'il n'a plus rien à vendre. **M le Maudit** n'y vient jamais.
- Pour le tester : bac à sable, pupitre → « Poser : Repos Danaides ».

### Fin de partie : le tableau de statistiques
Affiché après la mort **et** après la victoire, avant le retour au hub.
- **Résumé** : durée (les pauses ne comptent pas), salle atteinte, niveau atteint, ennemis vaincus.
  Après une **mort** (étape 192, demande du 04/12/2026) : « **Mort dans** » (monde, salle 3 / 6) et
  « **Salle** » = le nom de la salle où le joueur est tombé, avec son événement (ex. « Combat difficile ·
  Maison de monstres », « Combat doré · M le Maudit »).
- **Combat** : dégâts infligés (coups + brûlures), dégâts subis, soins reçus **hors fontaine**,
  temps passé par les ennemis à être étourdis **par un élément** (pas l'interruption à chaque coup).
- **Éléments** (ceux des bonus choisis ; depuis l'étape 167, aussi ceux des améliorations et la famille des
  objets) : le **niveau de l'élément** (« Feu · niv. 7 », étape 167, demande du 03/12/2026), les dégâts
  propres à l'élément (brûlure ; la foudre n'en fait pas) et ce qu'il a posé (ex. « 85 × Foudre · 12 × Étourdi »).
- **Records** : plus gros coup (et son attaque), attaque la plus utilisée (combo, chargée ou spéciale).
- **Bonus choisis** pendant la partie.
- La « graine » de partie est abandonnée.

### Coop : la cérémonie des meilleurs (étape 248, demande du 09/12/2026)
Après l'écran de fin d'une partie **à plusieurs**, le bouton devient « **La cérémonie !** » (choix de Noé : un
bouton sur l'écran de fin) : la cérémonie dure **10 s au plus** (bouton « Passer »), puis retour au hub.
**Étape 256 (demande du 11/12/2026)** : **20 s**, et **plus de suspense** : chaque prix apparaît avec « ? », les
pseudos de l'équipe **défilent** (machine à sous, de plus en plus lentement, 1,8 s) puis le gagnant tombe (le panneau
saute et brille, son chiffre **monte** de 0). Prix à 1 / 3,8 / 6,6 s. À 9,6 s : « **Et le MVP est...** » (points un à
un, titre qui **bat comme un cœur**, de plus en plus vite), les autres prix s'effacent un peu, les **projecteurs
balaient le sol** (ils cherchent), se posent sur le podium (12,8 → 13,5 s) ; le héros monte (1,5 s, 3 tours) ; à son
arrivée : son nom, un **éclair blanc**, les confettis et sa joie. Fondu à 18,8 s. La **caméra recule** (7,8 m au lieu
de 5,6) : le MVP est plus loin. Le bouton **« Passer »** est **en haut à droite** dès le début (il existait déjà, en
bas) : il ne ramène au hub **que ce joueur** (chacun a sa propre cérémonie).
- **💚 Le plus grand soutien** : le plus de « points de soutien » donnés aux alliés = **PV soignés** + **20 points
  par bonus** donné (Fouet de l'Osa sur Buddy ou un coéquipier). Pour qu'il y ait de quoi compter, le **Fouet de
  l'Osa** atteint aussi les **coéquipiers à moins de 10 m** (même bonus de 7 s, soin de 10 % de LEUR vie).
- **🩹 Le sauveteur** : le plus d'alliés relevés. **💀 Le chasseur** : le plus d'ennemis vaincus.
- **⭐ Le MVP** : le plus de **dégâts infligés** (ceux du tableau de fin). Son héros (sa tenue, son arme) **monte
  sur un podium en tournant**, sous **3 projecteurs** qui s'allument, avec une gerbe de **confettis** et des
  étincelles dorées, puis **fête sa victoire** (animation « Cheer »).
- Égalité : tous les gagnants sont nommés (« Léa et Tom ») ; tout le monde à 0 : « Personne cette fois-ci ».
- Chaque téléphone envoie son bilan aux autres quand l'écran de fin s'affiche (`BilanCoop`) ; un joueur parti
  avant la fin n'y figure pas.

### L'antichambre : Para et Doxe (étape 249, demande du 10/12/2026)
Après le portail du hub, on entre d'abord dans **l'antichambre** (`donnees/salles/antichambre.tres`, petit plan
`niveaux/salles/antichambre.tscn` de 12 m × 10 m depuis l'étape 250, 16 m × 12 m depuis l'étape 443, porte juste derrière Para et Doxe) : **pas d'ennemis**, et elle **ne compte pas** dans les salles du monde (la salle suivante reste la
« salle 1 »), ni dans la difficulté, ni dans le tableau de fin. Ni trésor, ni boutique, ni M le Maudit ; **une seule
porte**, « Vers le donjon », vers la 1re salle du 1er monde. Deux personnages :
- **Para** (le mage, en bleu nuit et argent) : le héraut des boss. Pour l'instant il annonce qu'il présentera
  bientôt les nouveaux boss (la présentation elle-même est à faire : voir PEAUFINAGE).
- **Doxe** (le voleur à capuche, en bleu Essence) : choix de Noé, il **montre 2 objets** (tirés comme ceux du
  Shopper, parmi les objets débloqués que le joueur n'a pas) et en **vend UN seul**, pour **400 💎 Essence** (la
  monnaie permanente). L'objet va tout de suite dans le sac : on entre dans le donjon avec.

### Interface en combat (étape 249)
- **Barre de vie des boss** (choix de Noé : en haut de l'écran) : boss de monde et M le Maudit (en salle d'essai :
  tout boss) ; nom, vie avec la traînée des dégâts, pourcentage ; rouge vif et battante en colère. Étape 250 :
  montée (téléphone : juste sous la plaque du héros ; grand écran : en haut, décalée à droite des carrés des
  statuts) ; jamais montrée sans boss (au lancement, elle ressemblait à une barre de chargement).
- **Bonus et malus du héros** : petits carrés de couleur JUSTE À DROITE DE LA BARRE DE VIE du héros (étape 250 ;
  avant : sous la ligne des images par seconde), bonus sur la 1re ligne, malus sur la 2e (s'il y en a trop, une
  ligne de plus en dessous, avant le bouton Pause du tactile et la barre des boss) ; chaque carré se vide avec le temps qui reste, clignote sous 1 s et montre ses
  cumuls. Les textes au-dessus du héros sont retirés (ceux des ennemis restent).
  Étape 260 (demande du 11/12/2026) : SAUF les bonus importants, de nouveau écrits au-dessus de sa tête
  (`Statut.montre_sur_le_heros`) : Substitution, charges de Plasma et état Plasma, Supersub, Surcharge (1 à 3),
  Fouet de l'Osa.
- **0,5 s de protection** après le choix d'une montée de niveau (élément, carte, sort).
- **Textes courts (étape 259, demande du 11/12/2026)** : le joueur doit lire vite. Une carte dit l'effet et les
  chiffres utiles en une ou deux phrases (environ 150 caractères au plus) ; le détail des règles va dans le
  Lexique. Une porte : le nom de la salle + une ligne (« XP × 1,5 », « Or × 4 », « Un objet »...), rien pour un
  simple combat. Une annonce d'événement : son nom seul (« MAISON DE MONSTRES ! »). Les personnages disent
  l'essentiel en deux lignes.

### L'interface et les effets « juteux » (choix du 23/12/2026)
Réponses de la personne aux propositions de style :
- **Le style** (étape 494) : **« Verre », noir fumé, liseré d'or**. Les premières propositions étaient « trop enfantins, trop chargés » ;
  références : **Hades 2, Dragon Quest 11**. Réponse du 23/12 : « Presque... le reste est bon je pense ».
  - **L'écriture** (étape 495) : titres et boutons en **Rempart** (la police Grenze), textes en **Piazzolla**. « Pour l'instant c'est
    bien » : une ultime vérification est prévue plus tard (PEAUFINAGE).
  - **Règles** : sobre, peu de traits. Plaques de verre sombre aux coins ronds, un fin bord d'or. L'or pour ce qui compte (titres, choix en
    cours, nombres d'une description) ; la couleur d'un élément seulement sur sa carte ou son bouton.
  - **En combat** : le niveau dans un disque dont le bord d'or se remplit (expérience) ; barre de vie fine, ses points écrits au-dessus ;
    boutons ronds en verre, avec des emojis plutôt que des mots ; le bouton pour interagir, tout en or, appelle le doigt.
  - **Quand quelqu'un parle** : la boîte est en bas de l'écran, le personnage dépasse au-dessus, le jeu reste visible derrière.
- **Les petites images** : garder les emojis. **La couleur selon le monde** : non, toujours pareil.
- **Les personnages qui parlent** (étape 492) : le personnage **3D animé, à côté du texte**, cadré des cuisses à la tête (étape 494). Une longue liste (le
  bestiaire de Zango, plus de 280 lettres) prend toute la largeur, sans portrait. Le Parieur joue la partie dans son portrait (étape 639) : la carte qu'il montre sort de sa roue.
- **L'écran pendant le combat** (étape 491) : discret. L'or et l'Essence se montrent 3 s quand ils changent ; toujours là au hub, dans le
  menu Pause et près d'un personnage. Derrière un écran de choix, tout le HUD s'efface (étape 494) : la boutique écrit l'or qui reste.

Les idées « juteuses » retenues (5, 6, 11, 13, 16, 17, 18). **Aucun son** : la personne n'a pas choisi ces idées-là.
- **Chiffres de dégâts** (485) : ils surgissent, sautent à gauche puis à droite, et retombent. Blancs pour un petit coup, de plus en plus dorés
  ensuite ; à partir de **100 dégâts**, une étoile s'ouvre derrière. Les dégâts dans le temps et les soins sautent à peine.
- **Corps élastiques** (486) : le héros s'étire dès qu'il va 1,35 fois plus vite que sa marche, et rebondit en s'arrêtant. Un ennemi touché
  s'écrase de 30 % et s'élargit de 20 %. Purement visuel : ni les coups ni les collisions ne changent.
- **Coup final** (487) : le dernier ennemi d'une salle (ou un boss) fige l'image 0,24 s en noir et blanc, puis la couleur revient en 0,4 s.
- **Montée de niveau** (488) : colonne de lumière, deux ondes ; les ennemis à moins de 5 m sont repoussés (3,5 m tout près, 1,2 m au loin ; ni
  dégâts, ni synergie). Le héros est protégé 1 s ; les cartes s'ouvrent environ 0,6 s après.
- **Boutons et cartes** (489) : ils s'écrasent sous le doigt et rebondissent ; la carte choisie vole jusqu'au héros (pas à la boutique).
- **Barre de vie** (490) : elle tremble à chaque coup de 1 % des PV ou plus ; **sous 25 % de vie**, la barre et les bords de l'écran battent.
- **Entre deux salles** (493) : un pan de verre sombre penché, au liseré d'or, entre en 0,28 s, couvre la construction de la salle, et repart
  en 0,4 s. À l'entrée d'un monde, l'image de chargement reste.

### Entrée en scène des boss (étape 415, demande du 20/12/2026)
- « Comme pour le Marché noir » : **les 8 boss de monde et M le Maudit** (choix de la personne : pas les mini-boss)
  ont une entrée théâtrale. Le héros est **figé**, le boss **attend** (rien ne le touche) ; la caméra s'approche de lui
  et la salle s'assombrit ; quand il apparaît, une **onde au sol** de sa couleur, de la poussière, l'écran qui tremble,
  son geste de sort, et un **grand titre** : son nom + une phrase à lui (`Boss.sous_titre_entree`, `couleur_entree`).
  Au bout de 2,6 s, tout reprend.
- Phrases : Boss des Ruines « Gardien des pierres oubliées », Écho des Ruines « Chaque coup revient », Vampire « La
  nuit a soif », Dame aux Cierges « N'éteins pas la dernière flamme », Loup-garou « La lune est pleine », Valseuse de
  givre « Une dernière danse ? », Roi des cendres « Tout finit en poussière », Serpent des braises « La lave a des
  crocs », M le Maudit « Tu n'aurais pas dû toucher cette porte ».
- Pas en coop (chacun bloquerait les autres) ; le Marché noir garde la sienne. Aussi dans la salle d'essai.
- Le Boss des Ruines a enfin son nom sur sa barre de vie (« Le Boss des Ruines » au lieu de « Le mini-boss »).
- En solo, l'annonce rouge « M le Maudit vous attaque ! » est retirée (le titre la remplace) ; gardée en coop.

### La scène des combinaisons élémentaires (étape 541, demande du 24/12/2026)
- Quand une combinaison se déclenche, **le jeu s'arrête le temps de l'animation** (2,5 s) : la caméra s'approche et descend, la salle s'assombrit, le
  héros range ses armes, fait son grand geste (un par combinaison), et le nom de la combinaison traverse l'écran. Il est **intouchable 1 s** ensuite.
- **Fréquence** (choix de la personne) : **à chaque activation** pour Kirin, le Plasma, le Supersub, The Lover (**chaque flèche** ; la personne jugera si
  c'est trop souvent) et The Loved ; **une fois par salle, puis le geste seul** pour la Tempête de fuego et le Typhon mystique. Réglage : la case
  « A Chaque Fois » de `donnees/combinaisons/*.tres`.
- **Plusieurs combinaisons** (étape 607, demande du 28/12/2026) : dès que le héros en a **plus d'une** (au moins une carte de chacune), chaque
  combinaison ne joue sa scène qu'**une fois par salle**, puis plus rien (pas même le geste seul). Choix fait sans demander : l'Ébullition compte pour
  UNE combinaison (la flèche de The Lover, l'arrivée et le dernier battement de The Loved se partagent la scène de la salle).
- **Le geste seul** ne fige rien : il s'arrête dès que le héros bouge ou attaque. En **coop**, c'est toujours le geste seul (on ne fige pas les autres).
- **Une scène vraiment à elle** (étape 630, demande du 30/12/2026 : « j'ai l'impression que c'est toujours la même animation ») : les 6 gestes existaient, mais vus
  sous le même éclair, dans la même lumière, ils se ressemblaient. Chaque combinaison a maintenant **son décor** et **sa caméra** : cercle de foudre (Kirin), flammes et
  éclairs (Plasma), tourbillon (Supersub), tornade et mur de feu (Tempête de fuego), jets d'eau en cercle vus de plus haut (Typhon), grand cœur (Ébullition).
  Deux combinaisons déclenchées ensemble passent **l'une après l'autre** (avant, la première arrivée effaçait les autres).
- Le héros roule, vole ou est à terre : la scène l'attend un peu, sinon elle n'a pas lieu (l'effet, lui, a toujours lieu).
- Un allié collé au héros est caché pendant la scène (étape 542) : il serait devant la caméra.

### Mini-boss
- **Récompense du boss d'un monde** (étape 125, demande du 02/12/2026) : à sa mort, en plus du portail vers le
  monde suivant, un **coffre de statistique** apparaît devant le portail : **un bonus général au choix**
  parmi 3 (Vigueur, Puissance, Agilité, Concentration, Maîtrise élémentaire, Souplesse). Pas après le boss
  du dernier monde (c'est la victoire).
- **Choix « Général » après un boss** (étape 150, demande du 02/12/2026) : après chaque **boss de monde**
  (sauf le dernier : victoire), chaque **mini-boss** (maison de monstres) et **M le Maudit**, l'écran de
  choix s'ouvre aussitôt avec **3 bonus généraux au choix**, exactement comme la carte « ⭐ Général » d'une
  montée de niveau (mêmes prérequis ; relance et « prendre de l'or » possibles). C'est **en plus** de leur
  coffre. Si un niveau est gagné au même moment, les deux choix se suivent (`Hud.offrir_bonus_general()`,
  `generaux_en_attente`).
- **Boss et mini-boss vaincus** (étape 93) : toutes les créatures qu'ils ont invoquées **s'effondrent avec eux**.
  **Boss de monde** (étape 105) : sa mort **termine la salle** : tous les ennemis encore présents s'effondrent.
- **PV doublés à l'étape 84, puis +20 % à l'étape 123, puis encore +20 % à l'étape 152, puis -10 % à l'étape 161 sauf les boss de monde** (demande du 03/12/2026 : champion 1166, loup alpha 1478, colosse 1944, M le Maudit 1296 ; ennemi de base 104, archer 65, golem 311 ; boss de monde inchangés : boss des Ruines 2160, loup-garou 3888, Vampire 4320 ; **étape 174 : boss des Ruines -10 %, 1944 ; étape 181 : encore -20 %, 1555**) ; les chiffres plus bas peuvent être ceux d'avant.
- (Étape 70) Tous les boss et mini-boss ont **50 % de PV en plus** et se déplacent **environ 25 % plus vite**.
- Plus grand, **750 points de vie** (500 avant l'étape 70), rapporte 100 points d'expérience.
- **Pas interrompu par les coups** et presque pas repoussé.
- Peut être étourdi, mais il lui faut **4 fois plus de cumuls** (20 charges de foudre au lieu de 5).
- **Étape 178 (demande du 03/12/2026)** : les boss, mini-boss et M le Maudit peuvent aussi être étourdis par le
  **Coup de pommeau**. Étourdi, un boss **arrête net son attaque en cours** (préparation ou attaque : charge,
  ruée, nuée, rayon, téléportations...). Ce qui est déjà lancé (projectiles, onde de choc, créatures) continue.
- Deux attaques, annoncées au sol :
  - **Balayage** circulaire (20 dégâts) quand le joueur est proche ;
  - **Charge** en ligne droite sur 9 m (25 dégâts) quand le joueur est loin, au plus une toutes les 4 s.
    Pendant la préparation, le couloir de la charge s'affiche au sol.
- **Il s'énerve à la moitié de sa vie** (étape 16) : il devient rouge, un message s'affiche, il se
  déplace et attaque **25 % plus vite**, et gagne deux attaques :
  - **Onde de choc** (joueur à moins de 7 m, toutes les 7 s) : un anneau rouge s'élargit autour de lui
    jusqu'à 9 m (18 dégâts au passage) ; on l'évite en s'éloignant ou en roulant à travers ;
  - **Invocation** (toutes les **8 s** depuis l'étape 173, 12 s avant) : un cercle violet au sol, puis **2 créatures au hasard** du
    bestiaire (soldat, archer, élémentaires) apparaissent à ses côtés ; au plus 4 en même temps.
    Elles ne rapportent pas d'Essence ; il faut aussi les vaincre pour gagner.
- **Tourbillon de hache** (demande du 07/12/2026 : « un coup qui le rend plus difficile et plus intéressant » ;
  choisi sans demander, à revoir si besoin) : **dès le début du combat**, joueur à moins de 9 m, toutes les
  **12 s** (÷ 1,25 une fois énervé). Il se ramasse 0,9 s (zone rouge de 3 m autour de lui), puis **tourne sur
  lui-même 3 s** (animation de toupie du barbare) en **avançant vers le joueur à 3,5 m/s** (plus lent que le
  héros, 6 m/s : on peut le fuir ou rouler à travers) ; la zone touche **toutes les 0,5 s** (12 dégâts, recul).
  Puis il a le **TOURNIS 2 s** (« Tournis ! », il titube sur place) : il prend **+50 % de dégâts**. Pas accéléré
  quand il s'énerve (en coop, les téléphones reconnaissent l'attaque à son fichier). Seul le Boss des Ruines l'a :
  scène `acteurs/ennemis/boss_ruines.tscn` (héritée de `boss.tscn`, qui sert de base à 8 autres boss).

### Boss du Glacier : le loup-garou (étape 23)
- **PV doublés à l'étape 84, puis +20 % à l'étape 123, puis encore +20 % à l'étape 152, puis -10 % à l'étape 161 sauf les boss de monde** (demande du 03/12/2026 : champion 1166, loup alpha 1478, colosse 1944, M le Maudit 1296 ; ennemi de base 104, archer 65, golem 311 ; boss de monde inchangés : boss des Ruines 2160, loup-garou 3888, Vampire 4320) ; les chiffres plus bas peuvent être ceux d'avant.
- Énorme et velu (brun-gris), **1350 PV** (900 avant l'étape 70), rapporte 150 d'expérience, 60 or et **25 Essence**.
  Comme le mini-boss : pas interrompu par les coups, presque pas repoussé, 4 fois plus de cumuls
  pour l'étourdir.
- Trois attaques, annoncées au sol :
  - **Morsure** (joueur proche) : un **rectangle** large de 5 m et profond de 2,2 m devant lui, **35 dégâts** ;
  - **Souffle de givre** (joueur plus loin, toutes les 5 s) : un cône de 70° sur 7 m, 15 dégâts et Gelure ;
  - **Appel de la meute** (toutes les 14 s, dès le début du combat) : 2 **loups des glaces** apparaissent
    (4 au plus en même temps ; sans Essence ni expérience).
- **Seconde phase** (étape 37), à **50 % de sa vie**, comme le premier boss : annonce « Le loup-garou
  s'énerve ! », pelage **noir aux reflets rouges** (lueur), **40 % plus rapide** (déplacement et attaques ;
  25 % avant l'étape 39), il rappelle aussitôt sa meute (**3 loups** à la fois une fois énervé, au lieu de 2),
  et il gagne la **course du loup** (étape 38, à la place du Bond de l'étape 37), toutes les 9 s :
  - il **court en cercle** autour de l'arène (8 m du centre, 12 m/s, par-dessus les obstacles) et fait
    **demi-tour au hasard** (un essai toutes les 0,5 à 1,3 s, une chance sur deux) ;
  - il court un **temps tiré au hasard** (1 à 3 s), puis s'arrête dès que le joueur est sur la ligne qui
    traverse l'arène (au plus 4 s de course) ;
  - puis il **bondit en ligne droite** à travers l'arène, jusqu'au côté opposé (16 m en **0,35 s**), après
    **0,7 s** pendant lesquelles la ligne s'affiche au sol : **45 dégâts** et très gros recul sur toute
    la ligne (environ 2,5 m de large). Il faut sortir de la ligne sur le côté.
  - **Fureur** (étape 86, choix du 01/12/2026) : chaque fois qu'un de ses loups est vaincu, il gagne
    **1 cumul de Fureur** : **+15 % de vitesse de déplacement et d'attaque** par cumul (**10 au plus**,
    soit +150 %). Depuis l'étape 101, la Fureur **perd 1 cumul toutes les 3 s** (avant : jusqu'à la fin du combat) ; depuis l'étape 126, **chaque cumul gagné relance ces 3 s** (rien n'est perdu dans les 3 s qui suivent un gain), et le loup-garou gagne **2 cumuls par loup vaincu** (demande du 02/12/2026), puis de nouveau **1 seul** depuis l'étape 203 (demande du 05/12/2026 : deux fois moins). Il rougit et affiche « Fureur ! ». À double tranchant :
    tuer ses loups le rend plus dangereux.
  - son allure (étape 80, formes simples) : il court **penché en avant, par petits bonds** ; avant la ruée
    il se **ramasse** (tassé, de plus en plus penché) ; pendant le bond il s'**étire presque à
    l'horizontale** ; en retombant il s'**écrase** un instant puis reprend sa forme.
  - **Étape 248 (demande du 09/12/2026)** : il **enchaîne** la course et la ruée **de 1 à 3 fois de suite**
    (tiré au hasard à chaque fois) : après une ruée, il repart aussitôt en course. Le cercle reste autour du
    centre de l'arène (choix fait sans demander). La recharge de 9 s part après la dernière ruée.

### Boss de la Crypte : le Vampire (étape 55)
- **Son allure (étape 638, choix de la personne : « la bête »)** : une grande chauve-souris violette aux ailes rouges, à quatre pattes sur ses poings, yeux de braise, jabot blanc et
  rubis. Un geste pour chaque attaque. Sa nuée : **18** chauves-souris. Quand il est **intangible** (Appel des corbeaux), il devient une **ombre violette** sans contour, seuls ses yeux
  rouges restent allumés : on VOIT que les coups passent au travers. Ses règles et ses chiffres n'ont pas changé.
- **PV doublés à l'étape 84, puis +20 % à l'étape 123, puis encore +20 % à l'étape 152, puis -10 % à l'étape 161 sauf les boss de monde** (demande du 03/12/2026 : champion 1166, loup alpha 1478, colosse 1944, M le Maudit 1296 ; ennemi de base 104, archer 65, golem 311 ; boss de monde inchangés : boss des Ruines 2160, loup-garou 3888, Vampire 4320) ; les chiffres plus bas peuvent être ceux d'avant.
- **5 616 PV** depuis le 07/12/2026 (4 320 avant : +30 %, demande de Noé).
- Pâle, avec une cape rouge sombre ; **1500 PV** (1000 avant l'étape 70), rapporte 180 d'expérience, 70 or et **30 Essence**.
  Comme les autres boss : pas interrompu par les coups, presque pas repoussé.
- Trois attaques (choisies le 30/11/2026) :
  - **Morsure vampirique** (joueur proche, 2,6 m) : 30 dégâts ; **il se soigne d'autant** (vol de vie).
  - **Orbes de sang** (joueur à 5 m ou plus, toutes les 3,5 s) : **3 orbes en éventail** (12 dégâts
    chacune) ; chaque orbe qui touche **le soigne de 6 PV**.
  - **Nuée de chauves-souris** (joueur à 4 m ou plus, toutes les 7 s) : il se ramasse **0,25 s** (0,35 avant l'étape 98), puis devient
    une **nuée** (corps invisible, **intangible** ; 12 chauves-souris qui tournoient en battant des ailes, étape 73) qui file vers le joueur (**32 m/s** depuis l'étape 98, 22 avant ; 2 s au plus) et
    **réapparaît derrière ou à côté de lui** (1,8 m) ; il frappe aussitôt (« Griffes de la nuée »,
    25 dégâts, 0,4 s pour esquiver). La nuée **passe à travers le héros sans le bousculer** (étape 643, décidé le 31/12/2026), et à travers ses alliés et les corbeaux ; les murs
    l'arrêtent toujours. Si le héros est dos au mur, il se reforme du côté libre le plus proche.
- **Seconde phase** à 50 % (« Le Vampire s'énerve ! ») : rouge sombre avec une lueur rouge, **30 % plus
  rapide**, et ses **téléportations** : une nuée toutes les **3,5 s**, et **deux nuées de suite** à
  chaque fois (nuée, frappe, nuée, frappe).
  Et (étape 71) la **Pluie de sang** : si le joueur est à **6 m ou plus** (toutes les 6 s), après 0,9 s de
  préparation (couloir au sol), **3 vagues de 5 orbes de sang** en éventail (70°), à 0,4 s d'intervalle ;
  il vise de nouveau à chaque vague et décale l'éventail une vague sur deux. 10 dégâts par orbe ; chacune
  qui touche le soigne de 3 PV.
  Et (étape 98, choix du 01/12/2026) :
  - l'**Appel des corbeaux** : après 0,8 s, il devient **intangible 3 s** (presque transparent) et fait
    venir **5 corbeaux** (ceux de la Crypte) autour de lui. Il les rappelle (toutes les 14 s au plus) quand
    il n'en reste **plus aucun**. Il le lance juste après s'être énervé.
  - le **Festin de sang** : s'il a perdu au moins 15 % de sa vie (toutes les 10 s au plus), il se
    **téléporte à côté d'un de ses corbeaux** et **se régénère de 20 PV par seconde**. Il ne s'arrête que
    quand sa **vie est pleine**, ou quand un **coup du joueur lui fait des dégâts** (« Festin interrompu ! » ;
    la brûlure dans le temps ne suffit pas, mais un étourdissement l'arrête aussi).
- Vaincu, ses corbeaux s'effondrent avec lui (étape 93).

### Deux boss par monde (étape 251, demande du 10/12/2026)
- Chaque monde a **deux boss** : la salle du boss (`Monde.type_boss`) en tire **un au hasard** dans sa liste
  `ennemis` (50/50, le même peut revenir deux fois de suite : choix par défaut, à revoir si Noé veut « jamais deux
  fois de suite »). La porte et le titre ne disent plus qui attend : « **Le boss** » + « Qui garde la sortie ? »
  (Ruines), « Qui règne sur la Crypte ? »... On découvre le boss en entrant (sa barre de vie dit son nom).
- Les 4 nouveaux boss ont été proposés le 10/12/2026 et validés tels quels (« Tous les boss sont incroyables »).

#### L'Écho des Ruines (Ruines, étape 251)
- Mage de pierre (mage KayKit repeint `mage_pierre_texture.png`, × 1,5), **1 450 PV**, combat **à distance** : il
  recule si le héros est à moins de 5 m, reste sur place jusqu'à 8 m.
- **Écho** : chaque Dalles levées et chaque Disque est **rejoué 1,5 s plus tard au même endroit** (dalles et disque
  bleu pâle, silhouette bleu pâle à l'endroit du lancer). Énervé (50 %) : **deux échos** (1,5 s et 3 s).
- **Dalles levées** (recharge 4,5 s) : 7 dalles en ligne vers le héros, 1,6 m d'écart, cercle de 0,9 m, 0,8 s
  d'annonce, 0,09 s entre deux dalles ; 18 dégâts chacune.
- **Disque ricochet** (recharge 7 s) : 9 m/s, **3 rebonds** sur les murs et piliers, traverse ce qu'il touche et peut
  retoucher après un rebond ; 14 dégâts.
- **Pylônes d'écho** (« statues » avant l'étape 593) : 3 pylônes, **3 coups chacun** (chaque coup retire 1 point, les malus
  ne font rien) ; tant qu'ils tiennent, ses dalles et disques partent **aussi d'eux** (pas d'écho pour ceux des
  pylônes). Il n'en repose que quand **tous** sont brisés (et pas avant 20 s).
  Étape 593 (demande du 28/12/2026) : **écartés** tout autour de la salle (82 % du chemin vers les murs ; avant : en cercle à
  5,5 m de lui) ; un **trait de runes** au sol relie chacun à lui et le suit (décor : il ne blesse pas) ; un pylône brisé
  par le joueur (ou la foudre) = **court-circuit** : attaque en cours annulée, boss figé **0,8 s**, le trait brûle jusqu'à
  lui et disparaît. Pas de court-circuit quand il se cache lui-même dans un pylône ; ses échos déjà lancés partent quand même.
  Étape 601 (atelier 3D, choix de la personne : « la pierre levée », « les portes », « la sphère », « le cambré ») : le pylône est fait de tambours qui
  flottent ; il **penche un peu plus à chaque coup** (on voit combien il en reste) et ne se tourne plus vers le héros. Le court-circuit = trois anneaux
  de runes qui se referment sur le boss, et son geste à lui. Aucune règle changée.
- **Étape 621 (demande du 30/12/2026)** : chaque pylône brisé par le joueur vide aussi **3 %** de la barre de break du boss. Défaut corrigé : un coup de foudre
  abîmait tous les autres pylônes en même temps ; il faut maintenant les briser un par un.
- **Onde de pierre** (héros à 2,8 m ou moins) : 360°, 3,4 m, 12 dégâts, gros recul.
- **Cachette** (énervé) : s'il perd 6 % de sa vie en ~3 s (recharge 10 s), il prend la place de la statue la plus
  loin du héros (elle vole en éclats, sans rien rapporter).
- **Synergies** : un coup de **foudre** sur une statue → éclair vers les autres statues (un simple trait depuis l'étape 621 : il ne leur fait plus rien) et
  vers l'Écho (les dégâts du coup) ; la **Bourrasque** (toute attaque qui dissipe les projectiles) **renvoie** le disque
  vers lui, dégâts × 4 (coup du joueur : ses bonus comptent).

- **Étape 261 (demande du 11/12/2026)** : dégâts × 2 (`facteur_degats` 2,4 au lieu de 1,2). Attaques plus lisibles :
  toute la ligne des Dalles levées s'annonce d'un coup (cercles vides au bord lumineux, qui se remplissent l'un
  après l'autre), couleur orange ; trait de visée au sol (de lui et de chaque statue vers le héros) pendant la
  préparation des dalles et du disque ; disque plus gros, traînée bleue et marque au sol ; silhouette de l'écho
  plus opaque, avec un cercle au sol qui se remplit jusqu'à l'écho.
- **Étape 266 (demande du 11/12/2026)** : dégâts ÷ 2 (`facteur_degats` revenu à 1,2) ; les attaques restent lisibles.

#### La Dame aux Cierges (Crypte, étape 252)
- Dame en deuil (mage KayKit repeint `mage_cierges_texture.png`, × 1,45, sans chapeau ni bâton, un chandelier allumé
  à la main), **5 200 PV** (le Vampire : 5 616). Elle s'approche du héros (vitesse 2,6).
- **Salle sombre** : à son arrivée, soleil et lumière ambiante passent à **12 %** en 1,5 s (`ObscuriteSalle`), et
  reviennent à sa mort. **6 cierges** (`CiergeDame`, pas des ennemis : ni frappés, ni bloquants) en cercle à 6,5 m du
  centre du sol ; chacun allumé fait un **cercle de lumière de 3,2 m**.
- **Ténèbres** (malus, `tenebres.tres`) : hors de toute lumière, le héros le reçoit (vérifié 4 fois par seconde,
  après 3 s de répit au début) : **5 dégâts par seconde** (× sa difficulté), il dure 0,6 s après la sortie du noir.
- **Souffle glacé** (héros à 7 m ou moins, recharge 6 s) : cône de 7 m et 60°, 16 dégâts, Givre (Gelure) ; il
  **éteint** les cierges du cône.
- **Pluie de cire** (recharge 8 s) : 6 gouttes (9 énervée) : une sur le héros, une sur 2 cercles de lumière, les
  autres autour du héros ; cercle de 1,3 m, 1,2 s d'annonce, 14 dégâts ; puis une **flaque** de 6 s : malus **Cire
  collante** (vitesse × 0,5 tant qu'on marche dedans ; la roulade passe au-dessus).
- **Danse des flammes** (recharge 12 s, dès qu'il y a 2 cierges) : elle devient une flamme et fait **3 sauts** (4
  énervée) de cierge en cierge, à 13 m/s, 0,3 s posée sur chaque ; elle traverse le héros (contact : 18 dégâts, Feu)
  et laisse une **traînée de feu** (une flamme tous les 1,5 m depuis l'étape 268 (1,1 avant), 0,8 m de rayon, 4 s :
  une Brûlure toutes les 0,5 s).
  Chaque cierge atteint est **rallumé** (énervée : **éteint**, elle avale la flamme).
- **Coup de chandelier** (héros à 2,6 m ou moins) : 140°, 2,8 m, 22 dégâts.
- **Énervée** (50 %) : tous les cierges s'éteignent ; sa **lueur** (3,6 m autour d'elle) devient la seule lumière
  sûre ; attaques plus rapides.
- **Synergies** : chaque **Brûlure posée sur elle** (coup de feu) rallume le cierge éteint le plus proche du héros
  (1 par seconde au plus) ; **Mouillée** (eau) : toutes ses flaques et flammes s'éteignent (vapeur), et si elle
  danse, elle est **sonnée 2 s**.
- **Étape 268 (chutes d'images, demande du 11/12/2026)** : seuls les **2 cierges allumés les plus proches du héros**
  éclairent vraiment (une vraie lampe) ; les autres gardent leur cercle de lumière au sol (la règle des Ténèbres ne
  change pas). Le cercle au sol ne vacille plus (seule la flamme et sa lampe vacillent).

#### La Valseuse de givre (Glacier, étape 253)
- Patineuse de glace (voleur KayKit à capuche repeint `voleur_givre_texture.png`, × 1,35, sans armes), **3 900 PV**
  (le Loup-garou : 3 888). Elle s'approche du héros (vitesse 3,4).
- **Arabesque** (recharge 16 s) : elle glisse au centre du sol puis patine un **grand 8** (7 m × 3,5 m, le long du
  grand côté du sol) à 10 m/s ; contact 16 dégâts (Givre), une fois par boucle. Elle pose un **mur de glace**
  (`MurGlace`, 1,8 m de long, 1,8 m de haut) tous les 1,7 m, en travers de sa trace, sauf si un héros est tout près.
  Un mur dure **10 s**, bloque héros et projectiles (pas elle), se brise en **3 coups** (arme ou projectile du
  joueur) et **fond** au feu (coup de feu, zone de feu ou tornade de feu tout près).
- **Verglas** (recharge 10 s) : **3 plaques** de 2,4 m de rayon autour du héros (0,8 s d'annonce, 10 dégâts),
  qui durent **12 s** : malus **Verglas** (`Statut.adherence` 0,12 : le héros accélère et freine 8 fois moins vite,
  `Joueur._glisser()`). Elles fondent au feu.
- **Pluie de stalactites** (recharge 9 s) : **7 pics** (11 énervée) autour du héros, ombre de 1,2 m, 1,4 s
  d'annonce, 20 dégâts.
- **Galerie des glaces** (recharge 22 s, s'il n'y a plus de miroir) : **3 miroirs** (`MiroirGivre`, 3 coups chacun)
  en cercle à 6,5 m du centre. Tant qu'il en reste, **éclats** (recharge 4,5 s) : un éclat vers chaque miroir, qui
  **rebondit** vers le héros le plus proche (14 dégâts), plus un éclat direct. **Chaque miroir brisé la fait tomber :
  sonnée 2 s.**
  - **Allure du miroir (étape 644, choix de la personne : « l'éclat hanté »)** : un éclat de glace géant jailli du sol, une danseuse prisonnière de son reflet, visible des deux côtés. Il
    s'illumine quand un éclat repart. À chaque coup il se fend, et la danseuse change : elle tourne par à-coups, puis elle vous fixe en tremblant. Au 3e, tout éclate. Les règles n'ont pas changé.
- **Pirouette** (héros à 2,6 m ou moins) : 360°, 2,6 m, 20 dégâts, Givre.
- **Énervée** (50 %) : attaques plus rapides, arabesque plus rapide, **blizzard** : toutes les 8 s, 1 s d'annonce
  (flèche « Blizzard → » et neige), puis 2,5 s de vent qui pousse le héros à 3,6 m/s dans une des 4 directions.
- **Synergies** : **coup de feu** sur elle → sa glace (murs et verglas) fond dans 4,5 m autour du héros (1 fois
  par seconde au plus) ; **coup de vent** pendant l'arabesque → elle tombe, **sonnée 2 s** ; coup de vent quand
  elle est sur son propre verglas → recul × 2,5.
- **Ronde de glace (étape 636, idée de la personne, 30/12/2026)** : chaque fois qu'elle a perdu **30 % de sa vie maximum** (à 70, 40 et 10 %), elle quitte le combat.
  1. Elle file vers une place libre, à 6 m du héros environ, et y **patine un cercle** de 2,8 m de rayon (1,3 s) : la glace sort de terre juste derrière elle. Le héros pris
     dedans est doucement poussé dehors.
  2. Enfermée, elle tourne au milieu, les bras levés, et appelle **4 danseuses miniatures**. Dès le premier coup de patin, **rien ne la touche** (coups, sorts, brûlures, break) ;
     le cercle ne casse ni aux coups ni au feu : « Bloqué ».
  3. **Danseuse de givre** : 60 PV (× l'étage, comme toute invocation), 11 dégâts (Givre), ni expérience, ni or, ni Essence. Elles dansent en rond autour du héros et, chacune
     son tour (toutes les 1,5 s), le traversent d'une **glissade** de 7,5 m (couloir allumé au sol 0,7 s avant). Un coup les interrompt, elles tombent et volent comme les autres.
  4. Chaque danseuse vaincue **fissure un quart** du cercle ; la dernière le **fait voler en éclats** et le combat reprend.
  - À terre, étourdie, en l'air ou au milieu de sa colère : la ronde attend. Deux tranches de 30 % perdues d'un seul coup : une seule ronde.
  - **Son allure (étape 641, choix de la personne : 1B, 2A, 3B)** : la danseuse est « la toupie » (une vis de glace pour jambe, une jupe de huit lames, un cœur qui brille) ; le cercle est
    « la vague figée », dont chaque quart blanchit et s'affaisse ; enfermée, la Valseuse danse comme « l'automate » d'une boîte à musique, cran par cran. Les règles n'ont pas changé.

#### Le Serpent des braises (Volcan, étape 254)
- Formes simples (tête ronde à cornes, gueule de lave, collier de lave ; anneaux de roche ceinturés de lave).
  **7 200 PV** (le Roi des cendres : 6 720), vitesse 3,6. **Tête : dégâts × 2 ; corps : dégâts × 0,5** (un coup sur
  un anneau est transmis à la tête ; un coup large qui touche plusieurs anneaux ne compte qu'une fois).
- **Corps** : **10 anneaux** (`AnneauSerpent`, 1 m d'écart, de plus en plus fins) qui suivent la trace de la tête.
  On le traverse, mais il **brûle** au contact : 10 dégâts (Feu), une fois toutes les 0,7 s par cible ; pas en roulade.
- **Plongeon** (recharge 12 s, le 1er après 5 s) : une mare se forme là où il plonge ; il nage sous le sol ;
  la lave **bouillonne** sous le héros (cercle de 2,2 m) puis il **jaillit** (28 dégâts, Feu). Une mare reste.
- **Mares de lave** (`MareSerpent`, 12 s) : 1 Brûlure toutes les 0,5 s au héros qui est dedans (pas en roulade).
- **Anneau de feu** (recharge 16 s, héros à 10 m ou moins) : il rejoint un cercle de 3,6 m autour du héros
  (12 m/s), en fait le tour en **2,2 s** (contact 18 dégâts), puis tout l'intérieur **s'embrase** (26 dégâts).
  Il faut sortir avant, ou rouler par-dessus son corps.
- **Crachats de magma** (recharge 7 s, héros à 3 m ou plus) : **3 boules** (5 énervé) sur et autour du héros
  (cercles de 1,5 m, 16 dégâts), qui deviennent des mares.
- **Morsure** (héros à 2,6 m ou moins) : 100°, 2,8 m, 24 dégâts, Feu.
- **Énervé** (50 %) : attaques × 1,2 plus rapides, et il **se divise** : la moitié arrière de son corps devient le
  **Serpenteau** (`SerpenteauBraises`, 18 % des PV max du boss, 5 anneaux ; morsure 14, crachat 12 toutes les 7 s,
  mares de 8 s, contact 7). C'est une invocation : il s'effondre avec le boss.
- **Synergies** : **eau** : un coup d'eau du joueur sur une mare la **durcit** (obsidienne, ne brûle plus) ; Mouillé
  sur le serpent → les mares à 5 m autour de lui durcissent (1 fois par seconde au plus). S'il jaillit d'une mare
  durcie : **« Il se cogne ! »**, sonné 2,5 s. **Foudre** (coup du joueur) : un éclair court le long de tous ses
  anneaux hors du sol, **6 dégâts par anneau** (4 pour le Serpenteau), 1 fois par seconde au plus.

#### Vie des boss de monde (étape 255, demande du 11/12/2026)
- **+20 %** pour les 8 boss de monde : Boss des Ruines 1 866 (1 555, valeur de `boss.tscn` ; la vie est maintenant
  écrite dans `boss_ruines.tscn`), Écho des Ruines 1 740, Vampire 6 739, Dame aux Cierges 6 240, Loup-garou 4 666,
  Valseuse de givre 4 680, Roi des cendres 8 064, Serpent des braises 8 640. Les mini-boss ne changent pas.
- **Étape 547 (demande du 24/12/2026)** : - 10 % pour les deux boss du 1er monde : Boss des Ruines **1 680**, Écho des Ruines **1 566**.

### Ennemis
Les PV ci-dessous sont ceux de l'étape 123 (tous les PV des monstres doublés le 01/12/2026, puis +20 % le 02/12/2026, boss compris).

| Ennemi | PV | Comportement |
|---|---|---|
| **Ennemi de base** (rouge) | 96 | Fonce sur le joueur, coup de griffes annoncé au sol. |
| **Archer** (vert, fin) | 60 | Garde ses distances (recule sous 4,5 m **sans foncer dans un mur**, s'approche au-delà de 9 m **ou s'il ne te voit pas**). Tire une flèche (tige, pointe rouge, plumes) annoncée par une ligne rouge au sol, **seulement s'il te voit** (étape 79). Murs et piliers arrêtent les flèches ; une roulade les traverse. |
| **Élémentaire de feu / de foudre** (couleur de l'élément, brillant) | 120 | Corps à corps. **Immunisé** contre son élément (« Immunisé » s'affiche). Ses coups posent son élément **sur le joueur** (brûlure, ou charges de foudre puis étourdi). |
| **Mini-boss** | 1800 | Voir plus bas. |
- Les salles de combat mélangent les ennemis au hasard (l'ennemi de base reste le plus fréquent).
- **Une arrivée en deux temps** (étape 606, demande du 28/12/2026 ; répartition validée par la personne le 29/12/2026) : dans les **4 premières salles** d'un monde, environ **60 %** de ses sortes d'ennemis ;
  à partir de la **5e**, toutes. Ce sont toujours les mêmes qui arrivent tard (les plus particuliers ; choix fait sans demander), pour que la 5e salle
  soit une découverte. Boss, mini-boss et invocations : inchangés. Réglage : `Ennemis Tardifs` et `Salle De Tous Les Ennemis` de `donnees/mondes/*.tres`.

  | Monde | Dès la 1re salle | À partir de la 5e |
  |---|---|---|
  | Les Ruines | ennemi de base, Archer, Élémentaire de feu | + Élémentaire de foudre, Porte-dalle |
  | Le Glacier | Loup des glaces, Esprit du blizzard | + Golem de glace, Phoque-bélier |
  | La Crypte | Corbeau, Spectre | + Nécromancien |
  | L'Échiquier | Pion gladiateur, Tour en char, Augure | + Destrier, César |
  | Le Volcan | Molosse de lave, Squelette calciné | + Pyromancien |
  | L'Horlogerie | Soldat à clé, Garde de cuivre, Coucou | + Planétaire, Remonteur |
  | Le Cirque | Acrobates, Échassier, Diable en boîte, Lanceuse de couteaux | + Illusionniste, Imitateur |

**Ennemis du Glacier** (étape 22) ; leur givre pose la **Gelure** sur le joueur (60 % de vitesse pendant 2 s) :
| Ennemi | PV | Comportement | Essence |
|---|---|---|---|
| **Loup des glaces** (corps allongé, gris clair) | 72 | Rapide ; à 4,5 m, il **bondit** de 4 m vers le joueur (couloir annoncé au sol). Après le bond, il reprend son souffle **1,6 s** (0,6 s avant l'étape 217, demande du 06/12/2026 : « ils attaquent trop rapidement ») : un bond toutes les **2,3 s** au plus (1,3 s avant). Vaut aussi pour les loups appelés par le loup alpha et le Loup-garou. | 2 |
| **Golem de glace** (gros bloc cyan) | 288 | Lent, ni interrompu par les coups ni presque repoussé ; **frappe le sol** tout autour de lui (2,8 m) et pose la Gelure. | 3 |
| **Esprit du blizzard** (mauve pâle, flottant) | 60 | Comme l'archer : garde ses distances et tire des **éclats de glace** qui posent la Gelure. | 2 |
- Salles du Glacier : loups (souvent), esprits, golems (plus rares).

**Ennemis de la Crypte** (étapes 49 à 52, choisis le 30/11/2026 ; PV avant le × 2 de la Crypte) :
| Ennemi | PV | Comportement | Essence |
|---|---|---|---|
| **Corbeau** (violet, ailes, vole à 1,5 m) | 48 | Vole vite (6,5 m/s), **au-dessus des piliers** (étape 74) ; à 5 m, il **s'immobilise** 0,6 s (couloir annoncé au sol), puis **pique** de 5,5 m (10 dégâts) ; il met ensuite **2 s** avant de repartir. | 2 |
| **Spectre** (bleu pâle, transparent, flotte) | 84 | Lent (2,8 m/s) ; **traverse les murs et les piliers**, sans jamais sortir de la salle (étape 74). Pendant la préparation de sa griffe (0,8 s, 14 dégâts), il est **intangible** : les coups et projectiles le traversent (« Intangible »). Il faut frapper juste après son attaque. À moitié repoussé. | 2 |
| **Nécromancien** (robe vert pâle) | 96 | N'attaque pas lui-même : **garde ses distances** (fuit à moins de 5 m, se rapproche au-delà de 9 m) et **relève des squelettes** (cercle vert pendant 1,4 s, toutes les 6 s, **2 au plus** à lui). Vaincu, **ses squelettes s'effondrent**. | 3 |
| **Squelette** (couleur d'os ; seulement relevé par le nécromancien) | 53 | Comme l'ennemi de base : coup d'épée (9 dégâts). PV renforcés comme ceux du monde ; pas d'Essence. | 0 |
- Salles de la Crypte (étape 52) : corbeaux (souvent), spectres, nécromanciens (plus rares).
- Le joueur peut porter des statuts : étourdi, il ne peut plus bouger, attaquer ni rouler.
- Avant de frapper, un ennemi **s'allume** et sa zone d'attaque apparaît au sol : le joueur peut esquiver.
- **Mort d'un ennemi** (étape 112, choix du 02/12/2026) : ses **projectiles encore en vol** (flèches, orbes de
  sang, boules...) et ses **effets au sol** (zones de M le Maudit, ondes de choc) **disparaissent** avec lui.
- **Apparition** (étape 78) : chaque ennemi (vagues, mini-boss, boss, créatures invoquées) « sort de terre »
  en **0,9 s** : un cercle de sa couleur se resserre au sol et son corps grandit. Pendant ce temps, il ne
  bouge pas, n'attaque pas et ne peut pas être touché. Les vagues apparaissent aux points situés à
  **au moins 5 m** du joueur (s'il y en a).
- **Se mettre à l'abri** (étape 87) : après chaque tir, l'**archer** et l'**esprit du blizzard** courent se
  cacher derrière le mur ou le pilier le plus proche (à moins de 6,5 m, d'où ils ne te voient plus, à plus de
  3 m de toi) et y restent **2,5 s** ; le **nécromancien** fait de même après avoir relevé ses squelettes
  (**3 s**). Sans abri possible, ils gardent leurs distances comme avant. Ils ressortent ensuite pour tirer.
- **Calcul de chemin** (étape 77) : chaque salle calcule à son arrivée la surface où l'on peut marcher
  (`CarteNavigation`) ; les ennemis qui marchent suivent un chemin qui contourne les piliers (recalculé
  4 fois par seconde). Spectres et corbeaux, qui passent à travers ou au-dessus, vont tout droit.
- Depuis l'étape 76 (choix du 01/12/2026), seuls les **gros coups** du joueur **interrompent** l'ennemi
  (étourdissement court) : l'**attaque chargée**, la **spéciale** et le **dernier coup du combo** (pour
  l'arme de jet : le 3e lancer). Les premiers coups du combo, les sorts, les orbes et les gouttes font leurs
  dégâts sans l'interrompre. Les boss et le golem ne sont jamais interrompus ; l'étourdissement de la
  foudre marche toujours.
- **Depuis l'étape 193** (demande du 05/12/2026) : **tout coup du joueur** (arme, sort, projectile, orbe,
  éclair...) qui touche un ennemi **pendant son attaque** (préparation ou frappe) l'**interrompt** (même
  court étourdissement). Les gros coups l'étourdissent toujours aussi hors attaque. Les dégâts dans le temps
  (brûlure...) n'interrompent pas. Toujours pas les **boss, mini-boss, M le Maudit** ni le **golem de glace**
  (choix du 05/12/2026 : il garde sa résistance).

### Attaques de poussée (étape 295, demande du 18/12/2026)
Une **catégorie d'attaques des ennemis** (réglage « Poussee » d'une attaque). Quand un coup de poussée touche le
héros :
- il est **projeté 6 m en arrière, en ligne droite** (dans le sens du coup) : très vite au départ, il ralentit
  jusqu'à l'arrêt (environ 0,7 s), d'abord en l'air, penché en arrière, puis en glissant sur ses pieds ;
- **sans obstacle** sur ces 6 m : il glisse et **se rattrape**, sans chute ni étourdissement ;
- s'il heurte **un obstacle qu'il ne peut pas traverser** (mur, pilier, rocher, mur de glace, coffre... **mais pas
  un ennemi**) : il s'écrase **dos au mur** (l'écran tremble, un nuage de poussière, « Étourdi ! »), puis **tombe en
  avant, à plat ventre** : l'animation du choc et de la chute dure **exactement 0,5 s** ; il reste un instant au sol
  (0,2 s) et se relève (0,3 s) : il est **étourdi 1 s** en tout depuis le choc ;
- **intouchable** du coup reçu jusqu'à ce qu'il soit relevé (choix de la personne), et il ne peut rien faire
  pendant ce temps (ni marcher, ni attaquer, ni rouler, ni lancer de sort) ;
- les dégâts du coup comptent normalement ; un coup évité (roulade, Substitution, Bouclier d'Âme sœur,
  Sanctuaire...) ne pousse pas. Buddy et Âme sœur ne sont pas projetés (simple recul).
- Couché, le héros est incliné de 72° (pas 90°), bras tendus devant lui : sa grosse tête de chibi touche le sol
  avant son ventre (pose mesurée avec l'atelier 3D, pour que rien ne passe sous le sol).
- En coop, le coup passe par le serveur comme les autres ; les coéquipiers voient le vol et la chute.
- Premier ennemi à attaque de poussée : le **Phoque-bélier** (étape 298, ci-dessous). Essai : bouton **« Poussée »** du menu des outils de la salle
  d'essai (non / debout / roulé : tous les coups des ennemis poussent alors le héros).
- **Deux façons d'être projeté (étape 633, animations de l'atelier, demande du 30/12/2026)** : une poussée simple (Phoque-bélier, rouages de la Veuve) : le héros
  **reste debout**, décolle, glisse sur ses pieds et se rattrape. Une grosse charge (**Destrier, Tour en char, pichenette des Deux Mains, Ruée d'orage du Marché
  noir**) : il **roule au sol**, rebondit, puis se relève un poing par terre (0,4 s de plus, toujours intouchable). Les distances ne changent pas (6 m, 12 m
  pour la Ruée d'orage). De la poussière au sol, de la couleur du monde, montre d'où il vient.

### Ennemis « protégés » et Porte-dalle (étape 297, décisions du 18/12/2026)
- **Ennemis « protégés »** (une classe d'ennemis) : ils ont un **bouclier** qui ne peut être cassé **que par une
  attaque chargée ou une attaque spéciale**. Quand leur bouclier est cassé, ils sont **« groggy » 1,5 s** : ce n'est
  **pas un étourdissement** (statut à part : ce qui vise les étourdis, comme le Coup de grâce, ne compte pas ; pas de
  résistance aux étourdissements après). Groggy, il titube et ne fait rien.
- **Porte-dalle** (Ruines, 1er ennemi protégé, modèle fait dans l'atelier 3D) : une boule de poils noire aux yeux
  jaunes cachée derrière une grande dalle de pierre.
  - Sa dalle le protège **de tous les côtés** (choix de la personne) : tous les coups sont « Bloqués » (ni dégâts,
    ni statut, à peine un recul), sorts compris ; seule une attaque chargée ou spéciale la casse (et fait ses
    dégâts). Les dégâts des malus déjà posés continuent.
  - Sans dalle, il se bat normalement (coup de poing) et **reprend une nouvelle dalle 10 s plus tard** (choix de
    la personne).
  - **Rempart** (s'il y a des archers dans la salle, toutes les 12 s environ) : il plante sa dalle devant lui :
    un **mur de 8 s** qui bloque le héros, ses alliés et tous les tirs. **Les archers viennent se cacher derrière**,
    et lui aussi (il reste du côté opposé au héros). Une **attaque chargée ou spéciale CASSE** le mur, un **coup de
    vent** (arme ou sort) le **RENVERSE** (choix de la personne) : dans les deux cas, la dalle est perdue (nouvelle
    dalle 10 s plus tard). Sinon, au bout de 8 s, il la reprend en main. Le mur ne se dresse jamais sur quelqu'un.
  - Le Porte-dalle vaincu : son mur tombe à plat.
- **Étape 592 (demande du 28/12/2026)** : tant qu'un ennemi est protégé (dalle, bouclier du Pion, bouclier magique, boîte fermée,
  cadran fermé, Cœur en fusion du Roi des cendres...), rien ne peut le **faire tomber**, le **projeter** ni le **mettre en l'air** :
  `ProtectionEnnemi.est_protege(ennemi)`. Le coup qui BRISE le bouclier, lui, garde ses effets.

### Phoque-bélier (étape 298, décisions du 18/12/2026)
- **Glacier** (le monde 2 de la partie), modèle fait dans l'atelier 3D. Il avance lentement, coup de cornes de près.
- **Glissade** : il annonce un couloir au sol, se jette sur le ventre et glisse tout droit à 10 m/s, **3 s au
  plus**. C'est une **attaque de poussée** (le héros est projeté 6 m, et tombe s'il heurte un mur).
- Il **rebondit 2 fois** sur les murs, puis **s'arrête au 3e mur** (choix de la personne).
- Il laisse une **traînée de verglas** (une plaque tous les 2,8 m) qui dure **4 s** : le héros y glisse.
- Un **coup de vent le dévie** pendant la glissade (il part dans le sens du coup) ; les autres coups ne l'arrêtent
  pas (sauf un gros coup qui interrompt).

### Direction artistique (étape 182, choix du 03/12/2026)
- **Style « toon » avec contour** (dessin animé) : la lumière en **aplats nets** (une partie éclairée,
  une partie à l'ombre, sans long dégradé, sans reflet brillant) et un **contour sombre** (presque noir,
  un peu violet, environ 2 pixels) autour des personnages, des murs et des obstacles. Pas de contour
  autour du sol, ni autour d'un ennemi transparent (spectre, vampire intangible).
- **Modèles 3D** : d'abord des modèles gratuits (licence CC0, pack « KayKit » de Kay Lousberg), puis ceux
  préparés par la personne dans Blender. Les formes simples (capsules) restent pour les créatures qui
  n'ont pas encore de modèle.
- **Le héros** (étape 183) : le Chevalier KayKit (épée à une main, bouclier rond, casque, cape). Il joue
  une animation par action : repos, marche/course (selon la vitesse), roulade, coup reçu, mort, sort, et un
  **geste** par coup (taille, balayage, estoc, tournoiement, lancer, écrasement), calé pour que le coup de
  l'animation tombe au moment où l'attaque touche. La lame de couleur (élément, charge) devient une
  **traînée lumineuse**, visible seulement pendant le coup et la charge. Avec l'arme de jet, il n'a rien
  en main (le pack n'a pas de shuriken).
- **Les ennemis** (étape 184, modèles KayKit provisoires) : ennemi de base = barbare (hache) ; archer =
  voleur à capuche (arbalète) ; squelette = squelette guerrier (épée) ; nécromancien = squelette mage
  (bâton) ; boss des Ruines = chef barbare géant (grande hache ; il pousse un cri de guerre pour appeler
  ses renforts) ; Champion des Ruines = squelette guerrier géant (épée et bouclier) ; Colosse d'os =
  squelette géant (hache) ; M le Maudit = mage géant (bâton). Les squelettes **sortent de terre** quand
  ils apparaissent et **s'effondrent en tas d'os** à leur mort. Les autres créatures (corbeau, spectre,
  élémentaires, Vampire) gardent leur forme simple en style toon, en attendant leurs modèles (Blender).
- **Les créatures du Glacier** (étape 197, choix du 05/12/2026) : **loup des glaces** = un loup à
  quatre pattes, pelage gris-bleu glacé, yeux bleus lumineux ; **loup alpha** (mini-boss) = le même loup,
  bien plus grand, pelage sombre, yeux ambre ; **golem de glace** = un robot de glace (bleu glace, blanc
  givré, bleu nuit), qui saute en apparaissant et garde sa résistance aux coups ; **esprit du blizzard**
  = un mage de glace (robe blanche et bleue, peau pâle, yeux et bâton de glace) ; **Loup-garou** (boss)
  = une bête **debout** (le barbare couvert de fourrure sombre, oreilles pointues, yeux jaunes), qui
  **hurle** (bras levés) pour appeler la meute. **Étape 296** : il a son propre modèle, fait dans l'atelier 3D
  (une vraie tête de loup, griffes ; mêmes animations que les personnages KayKit). Les loups n'ont pas d'animation d'attaque : ils
  bondissent en courant.
- Lisibilité des ennemis avec un modèle : un **voile rouge** monte sur eux pendant qu'ils préparent leur
  coup (comme la couleur d'alerte des capsules), un voile de la couleur de leurs statuts, un **flash
  blanc** quand ils sont touchés ; un boss énervé **brille** de la couleur de sa colère.
- **Le décor des salles** (étape 185, pièces KayKit Dungeon et Halloween Bits) : sol en dalles de pierre
  de 2 m, murs en pierre de 3 m de haut au fond et sur les côtés, **muret bas** (1 m) pour le mur du bas
  de l'écran (il ne cache jamais le héros). Les objets décoratifs sont **le long des murs** (jamais devant
  une porte, au départ ni au centre de la salle) et ne bloquent rien ; seuls des os, plats, sont éparpillés
  au milieu (Crypte). Un monde = une palette de couleurs + ses objets : Ruines (pierre grise, herbes, terre,
  tonneaux, bannières rouges), Glacier (glace bleue, piliers et amas de cristaux, bannières bleues), Crypte
  (pierre violacée, ardoise, tombes, cercueils, crânes à bougies, bannières vertes), Volcan (étape 237 :
  basalte, dalles fissurées de lave, cristaux de magma, flaques de lave, rochers, braseros, fumerolles,
  obsidienne, cailloux ; kit à part `modeles/kaykit/volcan/pieces_volcan.glb`, fait en code par
  `outils/decor/construire_volcan.py`).
- **Piliers du Glacier (étape 233, demande du 07/12/2026)** : les obstacles carrés du Glacier étaient des amas de
  cristaux, pris pour du décor. Ce sont maintenant des **colonnes gelées pleines** (la colonne de pierre du kit,
  aux couleurs de glace), **1,4 fois plus hautes** que leur boîte (3,5 m, un peu plus que les murs), avec les
  **cristaux autour de leur pied** : on voit tout de suite que c'est un mur. Réglages `DecorMonde` :
  `facteur_hauteur_piliers`, `habillage_piliers`, `echelle_habillage_piliers`. Pas plus haut, pour ne pas trop
  cacher le héros quand il passe derrière.
- **Fontaine de soin (étape 233, demande du 07/12/2026 : « plus belle »)** : socle et bassin de pierre à 8 côtés
  (style toon) avec un rebord, eau verte qui brille en « respirant », **jet d'eau** au centre (gouttes qui
  montent et retombent), **étincelles de soin** qui s'élèvent, lueur verte au sol. Vide : eau grise, plus de
  jet ni d'étincelles. Construite en code (`niveaux/commun/fontaine.gd`).
- **L'ambiance lumineuse** (étape 186) : chaque monde a sa lumière. **Ruines** = fin d'après-midi (soleil
  doré et bas, longues ombres bleutées, brume chaude, poussière dorée ; **plein jour depuis l'étape 221**) ; **Glacier** = lumière froide et
  claire (ombres bleues, brume bleue, neige qui tombe) ; **Crypte** = clair de lune violet (brume au ras
  du sol, feux follets verts) ; **Volcan** (étape 237) = lumière orangée, ombres rouges, brume rouge sombre,
  halo fort sur la lave, **braises** qui montent (`niveaux/ambiances/braises.tscn`). Les flammes (torches, bougies, lanternes) **brillent** avec un halo qui
  vacille, et quelques-unes (3 ou 4 par salle, loin les unes des autres) **éclairent vraiment** autour
  d'elles : des îlots de lumière chaude dans une lumière froide. Les bords de l'écran sont doucement
  assombris (vignette teintée). Option « Lumières des torches » pour couper les vraies lumières.
- **Les menus : style « Grimoire »** (remplacé par « Verre » à l'étape 494, voir « L'interface et les effets « juteux » ») (étape 187, choix du 03/12/2026 parmi 3 maquettes : Grimoire,
  Parchemin, Toon) : panneaux sombres (bleu nuit presque noir) à **bordure dorée**, titres en lettres
  gravées dorées (police Cinzel), texte couleur parchemin dans une écriture de livre ancien (Alegreya),
  boutons sombres à cadre doré (plus clair au survol, contour lumineux quand on les choisit à la manette).
  La couleur des éléments reste celle des cartes et des noms (feu orange, eau bleue...).
- **Les cartes de choix** (étape 188 ; montée de niveau, trésor, boutique, amélioration du sort) :
  cadre sombre à bordure dorée, **bandeau de la couleur** de l'élément en haut (deux moitiés pour une
  combinaison), catégorie en petites capitales de la même couleur, **médaillon rond** avec l'emoji,
  nom en lettres gravées, description, puis les lignes en plus (« Débloqué par », « Remplace », prix 💰).
  Elles **apparaissent l'une après l'autre** (fondu + elles grandissent), **grossissent un peu** et
  s'entourent d'une lueur de leur couleur quand on les survole (souris) ou qu'on les choisit au clavier
  ou à la manette, et un **reflet de lumière** les traverse. Au tactile : pas d'effet de survol, et on
  peut faire défiler la liste en glissant le doigt sur une carte (le toucher ne choisit que si le doigt
  n'a pas glissé). Carte éteinte (déjà achetée, pas assez d'or) : grisée.
- **Les listes en cartes** (étape 189) : chez la **Collectionneuse**, chaque chose à débloquer est une
  carte (ARME, SORT · FEU, OBJET · EAU...) avec son prix en 💎 Essence (grisée si pas assez),
  « Débloqué » en vert une fois achetée (elle fait alors une petite fête : elle gonfle et brille), et
  les « ??? » montrent l'exploit avec une **barre d'avancement**. Chez le **maître d'armes**, les coups
  et les sorts sont des cartes (les coups du combo et le sort de départ ont un cadre lumineux, ceux pas
  encore débloqués sont grisés). Dans le **menu Pause**, les améliorations et les objets sont de petites
  cartes à lire (emoji, nom, description).
- **L'interface en jeu** (étape 190) : en haut à gauche, une plaque : le **niveau** dans un médaillon
  doré entouré d'un **anneau violet** qui se remplit avec l'expérience (le médaillon brille à chaque
  niveau), la **barre de vie** rouge à bordure dorée (la vie perdue laisse une **traînée claire** qui
  descend un instant après ; un soin la fait briller en vert ; sous 30 % de vie, la bordure **bat** en
  rouge), puis l'**or** 🪙 et l'**Essence** 💎 (le nombre « saute » quand il augmente). En bas à droite
  (clavier, manette) : le **sort dans un médaillon** avec son emoji, une part sombre qui diminue pendant
  la recharge et les secondes restantes, un petit rond par utilisation, et un **anneau de lumière** quand
  il est de nouveau prêt (aussi sur le bouton du sort au tactile).
- **Les effets des sorts** (étape 191) : chaque sort lancé fait un **éclat** aux pieds du héros (un anneau
  de lumière qui s'élargit et des étincelles qui montent, de la couleur du sort). La **Boule de feu**
  brille d'un halo orange et laisse une **traînée de flammes** ; elle explose en **boule de flammes**
  (éclair blanc, flammes qui s'étalent, braises qui retombent, fumée sombre, une **onde** au sol jusqu'au
  bord de la zone touchée et une lueur orange). Le **Torrent** est une goutte allongée qui laisse des
  **gouttelettes** derrière elle et **éclabousse** en touchant (gouttes qui retombent, brume, onde bleue).
  La **Bourrasque** (et ses échos, plus légers) souffle des **traits de vent** qui filent jusqu'au bord
  du cône en se courbant, avec des bouffées de poussière. La **Surcharge** entoure le héros de **petits
  éclairs** qui crépitent, d'étincelles et d'une lueur violette qui bat à ses pieds, tant qu'elle dure.
  Les projectiles des ennemis gardent leur dessin.
- **Lumière plus douce** (étape 192, demande du 04/12/2026) : moins de halo (glow) dans les trois mondes,
  flammes des torches moins lumineuses (lumières −30 %, lueur des flammes et taches au sol plus discrètes).
- **Les coffres** (étape 194, demande du 05/12/2026) : de vrais coffres 3D (KayKit) en style toon, dont le
  couvercle **bascule vers l'arrière** à l'ouverture, avec un **jaillissement d'étincelles**. Tant qu'il est
  fermé, un coffre a une **lueur au sol** qui respire doucement et quelques étincelles qui montent.
  **Coffre au trésor** : bois brun cerclé de fer, lueur dorée discrète. **Trésor de Midas** : bien plus
  prestigieux : un coffre **plus grand**, **or et pourpre**, rempli de pièces, posé sur un **socle de
  marbre** à deux marches, entouré de **tas de pièces d'or**, sous un **rayon de lumière dorée**, avec une
  grande lueur et beaucoup d'étincelles ; il est **au milieu** des autres coffres de la salle (plus
  écartés). **Coffre de statistique** : argent et bleu nuit, lueur et étincelles bleutées.
- **Les Ruines en plein air** (étape 221, version A choisie le 06/12/2026, « comme le hub ») : le monde 1
  n'est plus un donjon mais des **ruines à ciel ouvert**, en plein jour. Le décor est posé tout seul sur
  chaque plan de salle (les 10 salles, l'arène du boss et les salles spéciales) :
  - le sol est une **prairie** (la même herbe que le hub, à perte de vue) : une **place pavée** au centre
    (là où sont le coffre, la fontaine, le marchand...), quelques autres **coins pavés**, des dalles
    cassées au bord (l'herbe pousse dans leurs creux), des **dalles perdues** dans l'herbe, des **chemins
    de pierres plates** de chaque porte jusqu'à la place, des touffes d'herbe ;
  - les **murs du fond et des côtés sont en ruine** : chaque pan a sa hauteur (jusqu'à moitié moins haut),
    des **pans effondrés** (1 m), des **colonnes** dans le mur (environ tous les 6 m, pas devant une porte),
    du **lierre** qui pend du haut des murs (un pan sur deux) ; le mur du bas de l'écran reste un **muret**
    bas ; les obstacles sont des **piliers ou des colonnes brisées** et des murets en ruine ;
  - **dehors**, une **forêt** derrière les murs du fond et des côtés (sapins verts, quelques sapins dorés et
    roux, arbres feuillus ronds), que l'on voit en haut de l'écran ; **jamais de grand arbre au sud** ni là
    où il cacherait une partie de la salle (vu de la caméra) : à la place, des buissons et des pierres ;
  - contre les murs, des **buissons**, des petits tas de pierres et des tronçons de colonne (plus de
    tonneaux ni de torches) ;
  - **lumière de jour** (comme le hub : soleil clair, ombres bleutées douces, brume légère), et des
    **feuilles qui tombent**. Le Glacier et la Crypte ne changent pas.
- **Coop en ligne (décidé le 07/12/2026 avec Noé, à faire)** : jusqu'à 3 joueurs (Noé, David, Nicolas),
  **chacun sur son appareil**, en ligne (une personne héberge la partie).
  - **Se retrouver** : l'hôte crée une partie et donne un **code** ; les autres rejoignent **son hub**, on se
    voit, puis on part ensemble.
  - **Expérience et niveaux communs** (l'équipe monte de niveau ensemble), mais chacun choisit **ses propres
    cartes** ; **le jeu continue** pendant les choix (pas de pause). **Or séparé** : chacun le sien.
  - **Coffres** : un coffre pour l'équipe, chacun choisit un trésor dans la même offre, **à tour de rôle**.
  - **Boutique** (Shopper, Marché noir...) : **des offres pour chacun**, payées avec son or.
  - **Portes** : **vote** (chacun se place devant une porte, la majorité l'emporte, l'hôte tranche en cas
    d'égalité).
  - **Mort** : le joueur **tombe à terre** ; un coéquipier reste quelques secondes à côté pour le **relever**.
    Si toute l'équipe est à terre : **partie perdue**.
  - **Difficulté** : un peu **plus d'ennemis** ET un peu **plus de vie** selon le nombre de joueurs.
    Réglé le 07/12/2026 (demande de Noé) : **+100 % de vie par joueur en plus** (× 2 à deux, × 3 à trois ;
    +50 % avant) et 1 ennemi de plus par vague (`Reseau.VIE_PAR_JOUEUR_EN_PLUS`).
  - **Progression permanente** (Essence, déblocages, maîtrise des armes) : **chacun la sienne**, gardée sur
    son appareil.
  - **Révisé le 07/12/2026 (après les premiers essais)** : les **portes** restent choisies par l'hôte seul
    (pas de vote) ; **un coffre par joueur** (pas de tour de rôle) ; **M le Maudit** apparaît aussi en coop ;
    les **ondes de choc** et autres effets des ennemis se voient **comme en solo** ; les ennemis font leurs
    **gestes d'attaque** ; **tous les bonus** doivent marcher en coop ; quand un joueur est **en pause** (menu
    ou choix de carte), **les ennemis s'arrêtent aussi** (remplace « le jeu continue pendant les choix »).
    Précisé après le 1er vrai test : **tout le monde est figé** (les autres joueurs ne peuvent plus bouger
    ni frapper), avec le message « En pause : <pseudo> ».
    Révisé le 07/12/2026 (3e essai) : une fois la salle FINIE, les choix (coffres, personnages, boutique)
    ne mettent plus personne en pause (le héros de celui qui choisit reste immobile) ; pendant un combat,
    montées de niveau et menu Pause figent toujours tout le monde. Les PORTAILS attendent que chaque joueur
    ait ouvert ses coffres et fermé ses menus (ils affichent « on attend : ... ») ; un joueur à terre n'est
    pas attendu. Un joueur à terre garde les niveaux gagnés et les choisit une fois relevé.
    Décidé le 07/12/2026 (4e essai) : tout ce qu'un joueur crée se VOIT chez les autres (Buddy, nuage de
    Kirin, Typhon, épée de Damoclès, tornades, zones, rayons, éclairs...). Les ORBES D'EAU sont communes :
    celui qui ramasse en profite (avec ses bonus), le nuage de Kirin n'aspire que celles de son joueur. Les
    ennemis visent et frappent les Buddy comme en solo. Zones et auras sont visibles mais n'agissent que pour
    leur joueur ; les sorts « aux alliés » (Fouet de l'Osa) profitent aussi aux autres joueurs.
    Décidé le 08/12/2026 : le PARIEUR, c'est UN pari pour l'équipe : le premier qui lui parle joue pour tout
    le monde (les autres voient « joue avec ... ») ; ses mini-boss apparaissent chez tous et se combattent
    ensemble ; TOUS les trésors gagnés (au jeu, ou après avoir vaincu les mini-boss) vont à CHAQUE joueur.

- **✨ Salle parfaite** (étape 279, demande du 14/12/2026) : une salle de **combat** (avec des vagues d'ennemis)
  finie **sans perdre un seul PV** → annonce dorée **« Salle parfaite ! »** en haut de l'écran. Plusieurs d'affilée :
  **« Salle parfaite ! (3 d'affilée) »**. Compte : tout coup ou malus qui retire des PV au héros entre son entrée dans
  la salle et la fin du dernier ennemi (un coup évité par roulade, Substitution ou protection ne compte pas). Les salles
  **sans ennemis** (fontaine, coffre-fort de Midas, Parieur, Loterie, Frère de sang, antichambre) ne comptent pas : elles
  ne font **ni avancer ni casser** la série. Une salle de combat où l'on est touché remet la série à 0. Les boss comptent.
  M le Maudit (après la fin de la salle) ne compte pas. En coop, chacun a ses salles parfaites.
- **Objets des salles parfaites** (étape 280, demande du 14/12/2026 ; neutres, trésors et boutique, 80 or, 35 Essence
  chez la Collectionneuse) :
  - **💍 Anneau de Midas** : **+15 pièces d'or** à chaque salle parfaite (fixe : l'Avarice et les bonus d'or des pièces
    ne comptent pas).
  - **💍 Anneau du précurseur** : à chaque salle parfaite, **+10 % de l'expérience gagnée dans cette salle** (choix de
    la personne : « 10 % de l'XP de la salle », pas 10 % d'un niveau). En coop, cette expérience va aussi aux
    coéquipiers (l'expérience est commune, comme le lot de la Loterie).
  - Deux exemplaires (ou plus) s'additionnent. Chiffres « +15 or » et « +N XP » au-dessus du héros.

- **Lot du 18/12/2026 (étapes 299, 300 et 401 à 403)** :
  - **Réglages (étape 299)** : rayon du **Blaster** +20 % de dégâts (39,9) ; un **malus qui dure** (brûlure, poison,
    saignement...) ne tue jamais le héros : il lui laisse toujours **1 PV** (`Joueur.PV_MIN_STATUTS`) ; **Ruée d'orage** :
    recharge 12 → 20 s ; **courbe d'expérience** : +19 % par niveau après le niveau 13 (au lieu de +10 %) : une partie
    finit vers le niveau **24** au lieu de 27 (choix de la personne : « ≈ 24 ») ; **Combat doré** : plus d'or × 4, mais
    **+200 or** à la fin de la salle (`TypeSalle.or_fin_de_salle`) ; **Volcan** : plus clair (soleil plus fort, moins de
    brume et de vignette), ennemis **+20 % de dégâts** (`Monde.multiplicateur_degats_ennemis`), boss du Volcan
    **+50 % de PV** (Roi des cendres 12 096, Serpent des braises 12 960) ; **Résurgence** : flaque +1 m de diamètre au
    niveau 2 (rayon 4,5 m) et encore au niveau 3 (5 m).
  - **Foudre (étape 300)** : **Ruée d'orage niv. 2 et 3** : pendant la ruée, chaque ennemi à moins de **1 m** du héros
    reçoit **1 éclair** (une fois par ruée ; « Ruée de l'éclair » de la demande = Ruée d'orage). **Kirin 2** : tous les
    **2 foudroiements**, un **Sol chargé** de 3 m de diamètre naît sous l'ennemi frappé, pendant **5 s** (choix de
    Claude) : les ennemis dedans prennent **+20 % de dégâts de FOUDRE** (statut `sol_charge.tres`,
    `Statut.element_des_degats_recus`). Objet de foudre **💧 Pluie d'orage** (80 or, 35 Essence) : tous les
    **10 éclairs** lancés par le joueur, une **orbe d'eau** naît sur l'ennemi frappé. Comptent comme éclairs : Mjölnir,
    Kirin (éclairs et pendant la charge), Ruée d'orage niv. 2/3, éclairs de la Rouquine, Paratonnerre.
  - **Coups qui portent (étape 401)** : déjà là avant : le **flash blanc** (raccourci à 0,1 s), le **recul** et le
    geste « touché » du modèle, le **tremblement de l'écran** sur les gros coups. Ajoutés : des **étincelles** à la
    couleur de l'élément du coup (blanc sans élément ; plusieurs éléments = les couleurs mêlées), un **recul animé**
    pour TOUS les ennemis (le modèle se penche en arrière puis revient ; sans modèle, le corps glisse un peu), et un
    **tremblement** de l'ennemi touché (choix de la personne : « Il tremble quand touché »). Plus fort pour un gros
    coup, plus faible pour un ennemi lourd ou un boss.
  - **🔥💧 Ébullition (étapes 402-403)** : élément combiné **Feu 7 + Eau 7**, sur le modèle d'Aquafulgur (cartes
    seules). Deux cartes, **une seule des deux** (`Bonus.bonus_incompatibles`) :
    - **🏹 The Lover** : le **lancer du sort** l'appelle ; il reste jusqu'à sa mort, puis **30 s** avant de pouvoir
      revenir (au lancer suivant). 40 % des PV max du héros. Il cherche un **abri** (aucun ennemi à moins de 5 m ; au
      bout de 4 s il agit quand même). **Lien d'amour** (si le héros ou lui est blessé) : 2 s de canalisation, puis un
      lien rose de **6 s** avec l'allié qui a la plus petite **part** de ses PV : cet allié ET The Lover regagnent
      **10 PV/s** (choix de la personne : « L'allié lié et The Lover »), l'allié fait **+20 % de dégâts**. **Flèche du
      cataclysme** (héros et Lover à 100 %) : 3 s de canalisation, puis une flèche-cœur de **3 m** vers l'ennemi qui a
      le plus de PV : **150 dégâts** Feu + Eau (choix de Claude), traverse les murs et transperce. 1 s de repos après.
    - **🛡 The Loved** : arrive **dès qu'on prend la carte**, revient seul 30 s après sa mort. 60 % des PV max du héros.
      **En boucle toutes les 15 s** (choix de la personne), dès qu'un ennemi est proche : **provocation** des ennemis à
      moins de **8 m** (choix de Claude) pendant **4 s**, **-50 % de dégâts** pour lui ; puis **zone de soin** de **3 m**
      de diamètre autour de lui : **30 PV/s pendant 6 s** au héros et aux alliés dedans (il y reste).
    - En coop : les deux sont vus des coéquipiers (reflets) mais la provocation ne change rien aux ennemis du serveur
      (voir PEAUFINAGE).
    - **🛡 The Loved 2** (étape 428, demande du 21/12/2026) : après **The Loved** + **Feu OU Eau niveau 10** (nouveau
      prérequis `Bonus.autre_element_des_bonus_requis` : « l'un ou l'autre »). C'est le MÊME Loved, mieux réglé (la
      carte remplace ses réglages sans le renvoyer) : **zone de soin 2 fois plus grande** (6 m de diamètre) ; et quand
      il a **encaissé 200 dégâts**, il lance une **canalisation de 3 s, ininterrompable** (cercles sous lui et sous le
      héros, rayon rose de lui au héros) : à la fin, **le sort du héros est rechargé** (« réduit de 100 % » : prêt
      tout de suite ; s'il l'était déjà, rien). Pendant ce temps, il reste sur place (provocation en pause).

- **Lot du 19/12/2026 (étapes 404 à 407)** :
  - **Réglages (étape 404)** : Combat doré = **+100 or** à la fin de la salle ; la **flèche-cœur** de The Lover fait
    **2 × les PV max du héros** (au lieu de 150) ; **The Loved ne se téléporte jamais** quand le héros s'éloigne (il le
    rejoint à pied ; The Lover garde la téléportation) ; **l'Âme sœur n'a qu'UNE utilisation** (`Sort.une_seule_utilisation` :
    les objets et cartes qui en ajoutent ne changent rien). **Courbe d'XP** (choix de la personne : « ≈ 2 niveaux de moins ») :
    les premiers niveaux demandent **60 XP de plus** au niveau 1, ce surplus diminue jusqu'à 0 au niveau 13.
  - **Retour des invocations (étape 405)** : quand une invocation meurt (Buddy K.O., The Lover / The Loved, Âme sœur),
    un **carré de sa couleur** avec le **chrono** avant son retour s'affiche à côté des carrés des statuts du héros.
  - **Ennemis projetés (étape 406)** : `Attaque.projection` (m). La **Boule de feu** (3 niveaux) projette chaque ennemi
    touché à **4 m** ; la **Ruée d'orage** ATTRAPE le 1er ennemi touché, le **traîne** jusqu'au bout de la ruée, puis le
    projette à **5 m**. Pendant le vol : statut **Projeté** (sonné). Les **boss, mini-boss et morceaux de boss** ne sont
    ni attrapés ni projetés, **sauf si le coup les achève** (leur corps vole alors jusqu'au 1er mur) et, depuis
    l'étape 440, **sauf si le boss est étourdi**.
  - **🪙 Le Marché noir (étape 407)** : depuis l'étape 477 (demande du 23/12/2026), il est **uniquement le boss du Cirque des
    cauchemars**, le dernier combat de la partie. **Son duel est retiré** (une salle proposée après 15 salles parfaites, étapes 407 à
    476), avec son PNJ et ses trois « … ». **15 600 PV** (12 000 avant l'étape 577) tout rond (ni les + 20 % des boss, ni la difficulté ; ses dégâts, eux,
    suivent la salle). Il s'énerve à la moitié de ses PV. (Le **marchand** du marché noir, qui vend à 300 or, reste.)
    - **Ouverture** : il lance **Boule de feu niv. 3** (il s'envole, tirs du ciel annoncés au sol). Étape 408 (demande
      du 19/12/2026, « plus théâtral ») : il s'envole **2 fois plus haut** (3,2 m), fait tomber **8 tirs** (3 + 5) et
      reste en l'air jusqu'à ce que le dernier soit tombé ; **en l'air (au-dessus de 1 m) il est hors d'atteinte** :
      coups, tirs et sorts passent sous lui (« Hors d'atteinte ») ; les malus déjà posés continuent d'agir.
    - Ensuite il choisit au hasard (jamais 2 fois la même d'affilée) : **combo** au corps à corps (Entaille, Revers,
      Estoc = UNE action), **pierre traqueuse**, **Boule de feu niv. 3**, ou aller **frapper son mur** s'il en a un.
      Choix de la personne : **après 7 actions** (étape 478 ; 4 avant ; sorts et combo complet = 1 action chacun, l'ouverture compte), il lance
      **Kirin 2** ; puis ça recommence (pas de boucle fixe).
    - **Mur de pierre** : à tout moment, quand le héros lance un **sort à projectile** (pas un sort à effet), il dresse un
      mur de **3 m** entre eux qui arrête les projectiles (2 murs au plus, 8 s). Le héros peut le casser (4 coups). Le
      Marché noir peut le **frapper** : le mur éclate en **5 pierres** lancées vers le héros.
    - **Pierre traqueuse** : suit le héros à **80 % de sa vitesse max**. Touché : **Pétrifié** (immobilisé, la
      Substitution, le Bouclier d'âme et les contres ne marchent pas : `Attaque.imparable`) puis **Ruée d'orage** du
      Marché noir sur lui, qui le **projette** (poussée). Pas touché au bout de **2 s** : pendant **3 s**, des **rochers**
      surgissent devant le héros pour le ralentir ; puis rochers et pierre disparaissent.
    - **Kirin 2 canalisé 10 s** : des **orbes d'eau rouges** naissent au hasard dans la salle et volent vers lui ; une orbe
      qui touche le héros lui retire **5 PV**. Choix de la personne : une orbe attrapée est **remplacée** pour qu'il en
      arrive quand même **100** (50 avant l'étape 414). À 100 orbes (ou au bout des 10 s) : **foudroiement** → **300 dégâts**,
      tels quels : ni bonus, ni réduction, ni esquive (étape 477 ; avant, il mourait). Le combat continue, et un autre Kirin vient
      après 7 actions. Une **barre de break violette** apparaît sous lui : **3000 dégâts** (2000 avant l'étape 477) la brisent
      → « BREAK ! », le sort s'arrête et il est **étourdi 3 s fixes** (il ne peut pas être étourdi pendant la canalisation).
    - **Réglages de l'étape 414 (demande du 20/12/2026)** :
      - **Ruée d'orage** (après la pierre traqueuse) : la ruée a **toujours la portée pour toucher le héros** (elle va
        jusqu'à lui, et 1,5 m plus loin, à travers les obstacles : murs de pierre, piliers ; 50 m/s au plus) ; la
        **projection est doublée** : **12 m** au lieu de 6 (`Attaque.distance_poussee`, le vol dure un peu plus
        longtemps).
      - **Boule de feu niv. 3** : les boules **partent de lui** (de ses mains, en l'air) vers le héros au lieu de
        tomber du ciel ; une **toutes les 0,7 s** (0,5 s avant l'étape 427 ; 8 boules) ; **30 % plus rapides** (20,8 m/s) ; elles explosent à
        l'impact ou en fin de course (2,2 m).
      - **Pierre traqueuse** : une **traînée de pierre et de poussière** derrière elle.
      - **Kirin 2** : il faut **100 orbes** (au lieu de 50) pour le foudroiement, qui reste **toujours mortel** (choix
        de la personne).
    - **Mise en scène (étapes 409 à 411, idées choisies par la personne le 19/12/2026)** :
      - **Entrée en scène** (choix : « tout se fige ») : 2,6 s où le héros est figé et le boss attend ; la caméra
        s'approche (deux fois plus près), la salle tombe à 30 % de lumière, ses **yeux s'allument en violet** (ils le
        restent tout le combat) et un **grand titre traverse l'écran** avec des bandes de cinéma : « LE MARCHÉ NOIR —
        Tout a un prix ». Puis la Boule de feu d'ouverture.
      - **Nom de chaque action en grand** au-dessus de lui : « Pluie de feu ! » (Boule de feu niv. 3), « Pierre
        traqueuse ! », « Ruée d'orage ! », « Coupe-bourse ! » (le combo), « Éboulement ! » (il frappe son mur),
        « Mur de pierre ! », « Kirin 2 ! ».
      - **Envol** : ombre ronde au sol sous lui, **cercle magique de feu** qui tourne, la caméra recule (× 1,3)
        pendant les tirs, et une **onde de choc à l'atterrissage** (choix : « visuelle seulement » : aucun dégât).
      - **Kirin 2** : la salle plonge dans le noir (15 %), de grands éclairs tombent avec un flash sur tout l'écran,
        et un **grand compteur « N / 50 »** s'affiche en haut de l'écran (pas au centre exact : il cacherait le héros).
      - **BREAK** : ralenti de 0,5 s (vitesse × 0,25), zoom sur lui, écran qui tremble, énorme « BREAK ! », le nuage
        éclate en gouttes.
    - **Retour à l'envoyeur (étape 412, idée 14)** (choix : « chargée ou spéciale ») : une **attaque chargée** ou la
      **spéciale** du héros sur un de ses murs (de près, ou un projectile de ces coups) le fait éclater, et ses
      **5 pierres** filent vers LUI (60 dégâts chacune ; ce sont les pierres du héros : ses bonus comptent, elles
      remplissent la barre de break). En l'air, il reste hors d'atteinte.
    - **Arène à lui (idée 8)** : un bazar de nuit (étals, tapis, lanternes violettes, marchands fantômes qui regardent).
      Choix : **avec des modèles de l'atelier 3D**, donc plus tard (une session dans l'atelier, puis l'intégration).

- **Lot du 22/12/2026 (étapes 439 à 443)** :
  - **Réglages (étape 439)** : la **Sangsue** soigne au maximum **1 PV par seconde** (le reste ne change pas) ; le **Pied
    volant** du Taijutsu ne projette plus (dégâts et rebond gardés).
  - **Boss projetés (étape 440)** : un **boss** (ou mini-boss) **étourdi** peut être projeté et attrapé comme un ennemi
    normal (Boule de feu, Ruée d'orage, coups du Taijutsu, Foo fighter). Jamais les morceaux de boss (anneaux du
    Serpent...). Pour le Marché noir : pendant son BREAK aussi. Un boss étourdi résiste ensuite 10 s à l'étourdissement :
    on ne peut pas l'enchaîner sans fin.
  - **3 objets (étape 441)**, 35 Essence chacun chez la Collectionneuse (noms proposés par Claude) :
    - 🎳 **Quilles de Borée** (Vent, 90 or) : un ennemi projeté qui en touche un autre lui fait **50 dégâts** et le
      projette un peu (**2 m**) ; les ennemis touchés en touchent d'autres, chacun une fois par lancer.
    - 🌙 **Essence de poursuite** (Foudre, 90 or) : la **1re projection** que subit un ennemi ou un boss **étourdi**
      donne une **spéciale gratuite**, à lancer dans les **3 s** (elles s'additionnent ; avec n'importe quelle arme ; une fois par étourdissement ;
      étape 518, demande du 24/12/2026 ; avant : elle lançait la Poursuite lunaire).
    - 🏅 **Médaille du maître d'armes** (Neutre, 80 or) : tous les **3 « 3e coup du combo »** qui touchent, la prochaine
      **spéciale** fait **+30 %** de dégâts (une seule utilisation ; statut « Spéciale renforcée » ; une Potion, qui ne
      frappe pas, ne l'use pas).
  - **Lot du 25/12/2026 (étapes 551 à 555, demandes de la personne)** : Fend-terre, Toupie céleste, mini-boss, Kirin, Repos des Danaïdes, 3 coups du
    Taijutsu et la spéciale Lotus (chacun à sa place plus haut), et un objet :
    - ⚱ **Cendre de grâce** (Neutre, 35 Essence chez la Collectionneuse, 100 or) : chaque ennemi tué **par la spéciale** donne **+2 %** de dégâts à la
      spéciale pour toute la partie, un **boss** (mini-boss compris) **+10 %** (doublé à l'étape 600, demande du 28/12/2026), une créature **invoquée** rien. Sans limite.
  - **Lot du 24/12/2026 (étapes 517 à 522, demandes de la personne)** :
    - **Dernier coup d'une salle** : le ralenti dure **1 s entière**, même si on appuie. Étape 532 (demande du 24/12/2026) : **1,7 s**, et le noir et
      blanc dure deux fois plus longtemps.
    - **Choisir une carte** (étape 532, demande du 24/12/2026) : on peut valider après **0,45 s**, et après **0,25 s** quand plusieurs choix se suivent.
    - **Niveaux du sort** (étape 532) : proposés aux niveaux 10 et 20 du héros, même s'il gagne plusieurs niveaux d'un coup (avant, le passage de 9 à 11
      sautait l'amélioration : l'expérience arrive d'un bloc à la fin de la salle depuis l'étape 517).
    - **Maître d'armes** (étape 533, demande du 24/12/2026) : **rester appuyé** sur un sort montre ses niveaux 2 et 3 ; un niveau jamais obtenu en partie
      reste vide, avec « ??? » au milieu. Aussi avec un clic droit, ou la touche du sort au clavier et à la manette.
    - **Chiffres de dégâts** à la couleur de l'élément du coup (blanc sans élément). **Compteur de combo** plus petit.
    - **3 objets**, 35 Essence chacun (noms de Claude, sauf La buveuse) : 🧨 **Dernière étincelle** (Feu, 90 or) : un ennemi vaincu explose sur 3 m et
      inflige aux autres **30 % de ses PV max** ; 💀 **La buveuse** (Neutre) : chaque ennemi tué **par le sort** donne **+2 %** de dégâts pour
      toute la partie (doublé à l'étape 600, demande du 28/12/2026 ; **+10 %** pour un boss ou un mini-boss, 0 pour une invocation ; la Rouquine et l'Âme sœur comptent) ; 🌊 **Sillage
      d'écume** (Vent) : un ennemi déplacé laisse une **orbe d'eau** là où il était.
    - **1 objet** (étape 548, demande du 24/12/2026) : 🏺 **Jarre des Danaïdes** (Eau, 90 or, 35 Essence, nom de Claude). Après **20 gouttes d'eau
      lancées**, la suivante est une grosse goutte qui met l'ennemi **à terre** (1,2 s). Un **boss** compte les gouttes **reçues** : la 20e le met à
      terre, étourdi 2 s (la Veuve, le Serpent, le Marché noir et Gambit restent debout) ; protégé, il attend que son bouclier s'ouvre. **20 s** avant
      la chute suivante (chaque boss a les siennes) ; les gouttes lancées pendant ce temps comptent. Une grosse goutte perdue n'est pas perdue : la
      jarre reste pleine.
    - **1 objet** (étape 570, demande du 25/12/2026) : 🔄 **Tambour de Raijin** (Foudre, 90 or, 35 Essence, nom de Claude). Chaque **3e coup du combo**
      donné (même dans le vide) avance la recharge de la **spéciale** de **1 s**. Potion : 1 coup de moins à donner. Un combo
      de deux coups (l'épée au départ) n'a pas de 3e coup, comme pour le Siphon et la Médaille.
    - **Parchemin explosif** (son explosion) et **Kunai explosif** : **projettent** à 4 m.
    - **Ruée d'orage** : 1 m plus loin (8 m, 9 m au niveau 3), 20 % plus rapide, projection de fin 5 → **7,5 m**.
  - **Barre de BREAK des boss (étape 573, demande du 25/12/2026)** : sous la grande barre de vie, une barre **violette** qui vaut **40 % des PV max** (étape 577 ; 60 % avant) du
    boss. Tout ce qui le blesse la vide aussi ; les dégâts de **Brûlure** et les attaques **chargées** la vident **2 fois plus** (sa vie, elle, perd
    les dégâts normaux). Vide : « **BREAK !** », le temps ralentit et le boss **tombe par terre**. Choix de Claude :
    - il reste **5 s** à terre (il ne fait plus rien ; on peut le projeter, l'achever ou l'attraper comme un ennemi étourdi) ; pendant ces 5 s, la
      barre **se remplit** de nouveau, puis elle est pleine à son réveil ;
    - tous les boss qui ont la grande barre l'ont : les boss de monde, **M le Maudit**, ceux de la salle d'essai. Pas les mini-boss ;
    - s'il ne peut pas tomber (la Veuve au plafond, le Serpent sous la lave, Gambit en plein bond, le Marché noir en vol, une cinématique), il tombe
      **dès qu'il le peut** ; à la moitié de ses PV pendant qu'il est à terre, il s'énerve **en se relevant** ;
    - la Veuve, le Serpent, Gambit et les Deux Mains tombent chacun à leur façon (cadran ouvert, tête couchée, couvercle ouvert, mains à plat) ; le
      bouclier du **Roi des cendres** se brise avec lui ; pendant le **Kirin 2 du Marché noir**, les dégâts comptent pour la barre de Kirin, pas pour
      celle-ci. En coop, la barre est la même pour tous.
  - **Colère des boss (étape 442)** : quand un des 8 **boss de monde** s'énerve (moitié de ses PV), une **cinématique** de
    3,6 s : **tout le jeu est en pause** (rien ne bouge, personne ne peut être blessé). La caméra plonge sur lui, la
    salle s'assombrit, il tremble, des braises montent et le bord de l'écran bat comme un cœur ; puis il **rugit** :
    flash, 2 ondes au sol, écran qui tremble, bras levés, et un **grand titre** (son nom + une phrase). Ensuite le héros
    est **protégé 1 s**. Phrases : Boss des Ruines « Les pierres tremblent ! », Écho « Chaque écho se dédouble »,
    Vampire « La lune est rouge », Dame aux Cierges « Toutes les flammes s'éteignent », Loup-garou « La bête prend le
    dessus », Valseuse « Le blizzard entre en piste », Roi des cendres « Que tout brûle ! », Serpent « Une tête ne
    suffit plus ». Les mini-boss gardent l'annonce simple ; pas en coop. M le Maudit ne s'énerve pas ; le
    Marché noir, lui, s'énerve depuis l'étape 476 (« Les projecteurs sont à moi ! »).
  - **Salles + 30 % (étape 443)** : la **longueur et la largeur** de toutes les salles sont multipliées par 1,3 (antichambre,
    fontaine et arènes de boss comprises ; au mètre près). Les piliers gardent leur grosseur, les murets s'allongent.
    Les attaques des boss qui dépendent de la salle suivent : Loup-garou (cercle de 10 m, ruée de 20 m), Dame aux Cierges
    (cierges à 8,5 m, lumière de 4 m), Écho (9 dalles), Valseuse (huit de 9 × 4,5 m), Roi des cendres (20 geysers,
    marée annoncée 2,6 s). Les orbes du Kirin du Marché noir ne naissent pas à plus de 12 m de lui (comme avant).
  - **Idées graphiques** : 34 idées dans `docs/IDEES_GRAPHIQUES.md`, à choisir par la personne.

- **Des mondes plus beaux (étapes 445 à 452, demande du 22/12/2026)** : idées 1, 3, 8, 9, 11, 13, 14, 15, 17, 19, 22, 24, 25 et
  28 de `docs/IDEES_GRAPHIQUES.md`. L'idée 34 (le village grandit) est gardée pour le peaufinage. Règles :
  - **Seulement du décor** : rien de tout cela ne bloque, ne blesse ni ne cache un danger. Les objets nouveaux restent
    loin des portes, du départ et du centre ; l'eau du bassin se traverse à pied ; les cercles des attaques restent
    dessinés par-dessus les ombres, l'eau et la neige.
  - **Les vrais modèles viennent de l'atelier 3D** (demande du 22/12/2026 : « Si tu dois créer des éléments / modèles,
    indique-le-moi pour que je les transmette »). Commande : `docs/MODELES_DECORS.md`. **Livrés et en place à l'étape 453**
    (34 pièces). Styles choisis par la personne dans l'atelier : Ruines = arche moussue, chevaliers de pierre, vieux chêne ;
    Crypte = cathédrale, corbeaux de pierre ; Glacier = cristaux penchés, mammouth cabré ; Volcan = orgues de basalte, grand
    cône. Les versions faites en code restent en secours si un fichier manque.
  - **Qualité de l'image (11)**, menu Pause > Options : **Économe** (l'ancienne allure, sans les grands décors ni l'ombre
    du décor), **Normale** (par défaut), **Belle** (un peu plus de détails, bords plus lisses). Le jeu lui-même ne
    change jamais selon la qualité. Les ombres de contact et les portes restent en Économe.
  - **Une porte par monde (9)** : elle sort du sol quand la salle est finie. C'est toujours le **rond de lumière**, devant
    elle, qui fait passer. Son voile a la couleur de la salle suivante. Après un boss, c'est la porte du monde
    **suivant**. Au hub, le portail ne change pas.
  - **Ruines (13, 14, 15)** : temple effondré et aqueduc derrière le mur du fond, ruisseau, arbre géant dont les racines
    passent par-dessus le mur, bassin aux nénuphars, statues de gardiens, fresques.
  - **Glacier (22, 24, 25)** : aurore boréale (elle teinte la neige), neige sur tout ce qui regarde le ciel, congères,
    traces de pas qui s'effacent en 9 s, mammouth et navire pris dans la glace derrière le mur, guerriers gelés.
  - **Crypte (17, 19)** : vitraux dont la lumière dessine les couleurs au sol, grand arc brisé derrière chaque porte,
    départs de voûte cassés, gargouilles, une colonne sur deux torsadée, ville de tours dans la brume.
  - **Volcan (28)** : salle perchée au-dessus d'une mer de lave ; le grand volcan entre en éruption toutes les 14 à 22 s
    (l'écran tremble à peine ; jamais si l'option « tremblement » est coupée).
  - **Carte postale (8)** : 2,9 s à l'entrée de chaque monde, héros figé et ennemis en attente ; un appui la passe. Pas en
    coop.

- **Combo, chutes, arrière-plans, images de chargement (étapes 455 à 459, demande du 22/12/2026)** :
  - **Glacier (monde 2)** : un ennemi de moins par vague : combat, combat doré et trésor [1, 2] ; combat difficile [2, 2, 3].
    La maison de monstres multiplie toujours ces nombres.
  - **Combo** : + 1 par coup **direct** du héros (arme, sort, projectile, éclair). Ne comptent pas : les dégâts qui durent, les
    alliés. Remis à zéro si le héros est **touché** (un coup esquivé ou évité ne compte pas), ou après **5 s** sans dégâts
    directs. Le temps s'arrête quand le joueur ne peut rien faire (menu, choix, entrée d'un boss, changement de salle).
    Montré à partir de 2 coups ; couleurs à 10, 25, 50 et 100. **Personnel en coop.** Il ne donne aucun bonus pour l'instant.
  - **Chute des ennemis projetés** : vol en vrille (1 tour dès 2,5 m, 2 dès 7,5 m ; les gros basculent d'un bloc), impact
    (poussière, sol fissuré, l'écran tremble un peu), un rebond, puis il se relève. Contre un mur : plaqué, puis il glisse. Il ne
    peut pas attaquer couché : environ 0,5 s de plus hors de combat qu'avant.
  - **Repères d'arrière-plan** : un par salle (deux au Glacier), jamais deux fois de suite le même : Ruines = temple, tour de
    guet, moulin, amphithéâtre, colosse ; Glacier = mammouth, drakkar, phare, igloos, palais, dragon ; Crypte = cathédrale,
    colline de tombes, clocher, faucheuse ; Volcan = forge, crâne de dragon, citadelle, orgues. La personne les a validés tels
    quels (« super, garde-les »). Vrais modèles de l'atelier 3D depuis l'étape 499 (Glacier : étape 505), choisis et validés par
    la personne ; la Crypte en a deux de plus : le clocher ensorcelé et l'arbre aux lanternes.
  - **Images de chargement** : de vrais moments du jeu, titre + une phrase d'aide courte. Au moins 1,8 s à l'entrée d'un monde.
    Le fondu au noir entre deux salles reste sans image. Refaites à l'étape 500 avec les nouveaux décors du fond.
    **Jamais d'image de l'Horlogerie ni du Cirque** (demande du 23/12/2026) : seulement les quatre premiers mondes.

- **Deux mondes à part : l'Horlogerie et le Cirque des cauchemars (étapes 460 à 467, demande du 22/12/2026)**. Choisis par la
  personne parmi 5 thèmes (`docs/IDEES_MONDES.md`). Règles :
  - **REMPLACÉE à l'étape 576** (voir « Lot du 28/12/2026 », à la fin de ce document). Ancienne règle (étape 471, demande du 22/12/2026) : avec **14 salles parfaites** dans la partie (d'affilée ou non),
    le portail du boss du monde en cours mène à **l'Horlogerie**, puis l'Horlogerie mène au **Cirque**.
    - **Le Cirque vaincu, « Partie terminée »** (étape 473, demande du 22/12/2026) : l'écran de fin, avec la prime de victoire. Les
      mondes normaux qui restaient ne viennent plus. Après le boss du Volcan, le passage s'ouvre aussi ;
    - **Le boss du Cirque : le Marché noir** (étape 475, demande du 23/12/2026 : « l'un des boss du monde », d'autres pourront
      s'ajouter). Le vaincre termine la partie. Il apparaît tout seul, comme les autres boss, avec son entrée en scène ;
      **15 600 PV** (étape 577 ; 12 000 avant). Choix de Claude : les **projecteurs restent allumés** dans son arène, avec leur
      propre règle (voir plus bas) ; à plus de 7 m du héros, il s'approche avant d'agir (3,5 s au plus), pour rester à
      l'écran même sur un téléphone tenu debout ;
    - la salle du boss compte : finie sans être touché, elle peut être la 14e ;
    - l'Horlogerie a son boss (étapes 504 et 508) : la Veuve de minuit, après la 8e salle. Le vaincre donne le coffre et le bonus de boss,
      puis le portail du Cirque ;
    - leurs ennemis ne sont **jamais plus faibles** que ceux des mondes déjà traversés (PV, dégâts, expérience) ;
    - une fois par partie ; **jamais en coop** ; annonce violette à la 14e, compte « x / 14 » dans le menu Pause.
  - On peut toujours les **visiter** : hub → salle d'essai → pupitre → « Visiter un monde à part » (8 salles, le boss s'il y en a un, puis une porte
    vers le hub : pas d'écran de fin ni de prime de victoire, la visite ne fait pas gagner la partie).
  - **Encore à inventer ensemble** : d'autres boss pour le Cirque. Les mini-boss des deux mondes : au peaufinage (`docs/PEAUFINAGE.md`).
  - **Le boss de l'Horlogerie CHANGE DE FORME (demande de la personne, 23/12/2026 au soir)** : les boss du jeu sont trop « humanoïdes » ; celui-ci
    doit être une **créature**, plus impressionnante et plus originale (ses exemples : Bongo Bongo, l'Ender Dragon, Mother Brain). Les
    mécaniques peuvent changer. **RÈGLE pour TOUS les prochains boss (« J'aime beaucoup ces nouveaux
    designs, garde en tête ces inspirations originales pour la conception des prochains boss ») : partir d'une créature ou d'une machine à la
    silhouette surprenante, liée à son monde, dont la forme fait la mécanique (bouclier, point faible, parties à détruire) ; jamais un
    humanoïde par défaut ; toujours une planche de croquis avant de choisir.** Quatre idées proposées
    (`docs/croquis/boss_horlogerie_idees.jpg`). **Choix de la personne : la n° 1, la Veuve de minuit.** Les trois autres restent en réserve
    pour d'autres boss : le Cerveau de l'usine, le Dragon à ressort, l'Œil du carillon.
  - **Le boss de l'Horlogerie : La Veuve de minuit (étapes 506 à 508, modèle de l'atelier 3D à l'étape 516 ; elle remplace le Banquier du temps).** Une montre à gousset géante devenue
    araignée, 12 pattes, une par heure. Demande de la personne : « intégrer le fait qu'elle possède un cadran sur son dos dans son gameplay ».
    Gardés de l'ancien combat : la banque, le quart rouge, le contre parfait, la Grande aiguille. 13 000 PV (étape 577 ; 10 000 avant), aucun ennemi appelé. Chiffres réglables.
    - **LE CADRAN DE SON DOS commande tout.** Son aiguille **pointe toujours vers le héros** : la patte de cette heure va frapper là. Fermé, il
      la protège (« Bloqué »), mais **chaque coup avance l'heure** (100 dégâts = 1 heure, 2 au plus par coup, 1 pour un éclair) : la patte
      change, et un coup qui s'annonçait sur le héros passe à côté.
    - **Le faire sauter** : seulement une attaque **chargée ou spéciale**. Avant 9 h : Groggy 1,5 s, ouvert 6 s. **Dans le rouge (9 h à
      minuit)** : il explose sur elle, dégâts en banque × 2, elle s'effondre 4 s, ouvert 10 s. **À minuit** : ses 12 pattes frappent, une
      onde de 9 m, 40 dégâts, 1,2 s pour réagir ; retour à zéro.
    - **Point faible : le sablier de rubis**, sous le cadran : × 1,5, d'où qu'on frappe. **Contre parfait** : une chargée pendant les 0,8 s où le
      cadran se referme = Groggy 3 s, rouvert 6 s.
    - **Attaques** : Patte de l'heure (là où est le héros, 7 m au plus, 0,9 s, 22 + poussée de 6 m), Ronde des heures (12 cercles autour
      d'elle, un par patte, l'un après l'autre comme une aiguille : on marche avec elle ; 1 s, 22), 5 Rouages crachés (16 m, 0,8 s, 10
      chacun), **Grande aiguille** (toute la salle, 2,5 s, 45, la roulade ne suffit pas ; seul abri, en bleu : **sous son cadran levé**, dans
      son dos ; les tapis roulants s'arrêtent).
    - **Colère (50 %)** : l'aiguille avance toute seule (1 heure par seconde) ; **elle saute au plafond**, son ombre est un cadran qui suit le héros,
      s'arrête dans le rouge, et à minuit elle tombe (4,2 m, 35 + poussée). Un coup bloqué sur l'ombre n'existe pas : on esquive. À 20 % : vapeur.
    - **Entrée** : une simple horloge au mur ; « DONG ! », les pattes sortent, elle bondit. **Mort** : les pattes se recroquevillent, elle se retourne.
    - **Choix de Claude en la programmant** : les 12 pattes marchent toutes seules (chaque pied reste planté, elle enjambe les piliers) ; on
      peut passer **sous elle** entre les pattes, seul le corps arrête ; elle devient transparente si elle cache le héros ; un second cadran, de
      lumière, au sol, seulement quand le vrai est illisible (ouvert : le temps qu'il reste ; au plafond : son ombre). Les coups des
      **alliés** sont bloqués **sans** avancer l'heure. La caméra recule de 85 % pendant son entrée et sa colère.
  - PV et expérience des ennemis **× 1,5** en visite ; dans une partie, au moins comme le monde d'avant (Crypte × 2, Volcan × 2,5).
  - **Pas en coop** pour l'instant.
  - **Modèles** : la personne voit avec l'atelier 3D. Tout est livré et en place : les ennemis (étapes 480 à 483), les
    décors (étape 496, 45 pièces) et les projectiles (étape 497), la Veuve de minuit (étape 516). Restent les boss et mini-boss à inventer.
  - **Pas de faux projectile par terre** (étape 498) : un objet du décor qui ressemble à un tir d'ennemi (petit rouage, balle de
    jonglage) se pose le long des murs, jamais au milieu du sol. Les petites cartes blanches y restent : celles de l'Illusionniste sont violettes.
  - **Mécaniques retenues** par la personne, sur 27 proposées : 1, 2, 3 (Horlogerie), 13, 15, 18, 19, 25 (Cirque). Les autres
    restent des idées pour d'autres mondes.

  **L'Horlogerie. Sa règle : le sol bouge.** 3 tapis roulants et 1 grande roue dentée par salle (2,2 m/s) : ils transportent le
  héros, les ennemis, les alliés, et dévient les tirs. **La foudre inverse leur sens** (toutes les 2,5 s au plus). En l'air,
  on n'est pas transporté.
  **« Être remonté »** (demande de la personne : au moins la moitié des ennemis de ce monde) : une clé dans le dos. Remonté, il
  agit ; le ressort s'use avec le temps et à chaque attaque ; vide, il est vulnérable, à sa façon ; puis il se remonte seul.

  | Ennemi | PV | Comportement | Ressort |
  |---|---|---|---|
  | **Soldat à clé** | 95 | Rapide, sabre 11 dégâts. | 6 s, puis **arrêté** 3,5 s : dégâts reçus × 2. |
  | **Garde de cuivre** | 150 | Lent, hallebarde 18. **Rien ne le blesse tant qu'il est remonté** : un coup bloqué use 0,35 s de ressort, une chargée ou une spéciale 2 s. | 9 s, puis vulnérable 4,5 s (× 1,25). |
  | **Planétaire** | 68 | Magicien. **Bouclier magique** (voir plus bas). Une **étoile filante qui suit le héros**, puis explose sur 1,5 m (12). Un tir use 1 s. | 8 s, puis **affaibli** 5 s : lent (45 %), ne tire plus, plus de bouclier, × 1,5. |
  | **Remonteur** | 62 | Ne se bat pas. Remonte les automates vides (1,3 s, cercle, interrompu par un coup). Fuit le héros. Sans automate : découragé. | — |
  | **Coucou** | 72 | Horloge fixe contre un mur, **fermée, protégée par un bouclier** (étape 627, demande du 30/12/2026 ; intouchable avant) : un coup simple est « Bloqué », un coup fort le brise, l'oiseau tombe dehors, Groggy, sans tirer cette fois. Toutes les 6,5 s, l'oiseau sort 2,6 s : 3 salves de 3 rouages (9). Tous les coucous sonnent ensemble. | — |

  **Le Planétaire** (étape 481, demandes du 23/12/2026 ; il prend la place de l'Arbalétrier, mis de côté) :
  - **L'étoile** (« Elle te suit puis crée une explosion de 1,5 m ») : 7,5 m/s, elle vire de 105° par seconde ; elle explose sur le héros,
    sur un obstacle, ou toute seule après 3,2 s. Une toutes les 2,4 s.
  - **Le statut « Bouclier »** : un coup normal, un sort ou une zone ne fait rien (« Bloqué ») ; une attaque **chargée ou spéciale** le
    **brise** : elle fait ses dégâts, et l'ennemi est Groggy 1,5 s. On ne peut pas en avoir deux.
  - **Le sort de bouclier** : il **canalise 2 s** (cercles sous lui et sous l'allié) pour donner ce statut à **un allié qui ne l'a pas**. Réglages
    validés par la personne (23/12/2026) : l'allié le plus proche du héros, à moins de 12 m ; le bouclier donné dure 12 s ; un sort toutes les 7 s (3 s s'il est
    interrompu) ; jamais à un boss, un Coucou ou un Garde de cuivre remonté. **Interrompu** par un coup quand il n'a pas de
    bouclier, ou si on brise le sien.
  - Le sien s'éteint quand son ressort est vide (sans Groggy), et revient dès qu'il est remonté, ou 10 s après avoir été brisé.

  **Le Cirque des cauchemars. Sa règle : les projecteurs** (refaite à l'étape 476, demande du 23/12/2026).
  - **Toutes les 30 s**, un tirage au sort désigne la **Vedette** parmi **toutes les entités présentes** (le héros, ses alliés debout,
    chaque ennemi), **à parts égales**. Les 3 projecteurs se mettent à la **suivre**, et elle fait **+ 30 % de dégâts** jusqu'au tirage
    suivant. Passer dans la lumière d'un autre ne donne plus rien.
  - **Contre le Marché noir** : la Vedette est **toujours le héros**. À la moitié de ses PV, il **s'énerve** (cinématique « Les projecteurs
    sont à moi ! ») : les projecteurs le suivent, lui, jusqu'à la fin du combat.
  - Choix de Claude : le 1er tirage a lieu 1 s après l'arrivée des premiers ennemis ; si la Vedette est vaincue, les projecteurs se
    promènent sans bonus pour personne jusqu'au tirage suivant ; pas de tirage sans ennemi ; énervé, le Marché noir ne va
    pas plus vite (son bonus, c'est la lumière) ; sa colère attend la fin de son action (envol, Kirin 2, étourdissement).

  | Ennemi | PV | Comportement | Comment le battre |
  |---|---|---|---|
  | **Illusionniste** (13) | 82 | 3 cartes en éventail (9). Toutes les 6 s environ : 3 Illusionnistes à 5 m du héros, pendant 8 s. | Seul le **vrai a une ombre**. Vrai frappé : copies parties, sonné 2,2 s. Faux frappé : une carte, puis fumée (pas de récompense). |
  | **Échassier** (15) | 100 | Pas écrasant annoncé (cercle de 1,6 m, 17). Perché : dégâts reçus × 0,2. | **3 coups** dans les échasses : à terre 4 s, × 1,5. |
  | **Imitateur** (18) | 88 | Gifle (10). Copie le **dernier sort du héros** selon son élément : feu 3 boules, eau 3 jets, vent bourrasque, foudre 3 éclairs annoncés ; neutre : se soigne de 20 %. | Un coup pendant qu'il se prépare (1 s, cercle) l'interrompt. |
  | **Lanceuse de couteaux** (19, nom choisi par la personne) | 80 | 3 silhouettes au sol à la suite, sous le héros (14 chacune). | Sortir du contour en 0,95 s. |
  | **Acrobates** (25) | 2 × 54 | Toujours par deux. L'un saute sur l'autre (blessé sous 70 %, ou après 8 s) : porteur × 0,55, « Double culbute » (16) ; celui du haut est intouchable et jette des balles (8). | Chargée, spéciale, projection ou étourdissement : séparés et sonnés 1,2 s. |
  | **Diable en boîte** (étape 483) | 95 | **Fermé, protégé** : il s'approche, rien ne le blesse. À 2 m, « Bouh ! » : il **surgit**, donne 1 ou 2 coups de tête (16), puis se referme (« Il surgit pour frapper », choix de la personne). | Le frapper quand il est **ouvert**, ou briser sa boîte (chargée, spéciale) : dégâts, Groggy, et il reste ouvert 10 s. |

  **L'Échiquier** (étapes 509 à 528, tout validé par la personne le 24/12/2026 ; histoire et décors : `docs/IDEES_MONDES.md`).
  - **Sa place** (« Placement A ») : le **3e monde** est la Crypte **ou** l'Échiquier, **une chance sur deux** à chaque partie. En coop, toujours la
    Crypte (l'Échiquier n'y est pas prêt). Mêmes chiffres que la Crypte : 9 salles, première salle = fontaine, expérience × 2 ; PV des ennemis **× 1,8**
    (au lieu de 2 : la moitié du temps ils attendent leur tour, mais ils sont plus nombreux à se protéger). Choix de Claude, à régler en jouant.
  - **Sa règle : chacun son tour** (8 s). Le camp qui attend reçoit + 30 % de dégâts.
  - **Ses deux boss**, un tiré au sort, 6 400 PV chacun (entre la Dame aux Cierges et le Vampire).

  | Les Deux Mains | Ce qui se passe | La réponse du héros |
  |---|---|---|
  | Une vie pour deux | Une main blanche, une noire ; chacune joue au tour de son camp. | Frapper celle qui attend (+ 30 %). |
  | Pièce géante | Tour = croix, Fou = diagonales, Pion = rond (un vrai pion en sort), Dame = rond puis onde de choc. Zone rouge avant. En colère : 20 % plus vite, et deux poings de suite. | Sortir de la zone. La pièce reste plantée quelques secondes : elle peut arrêter une autre attaque. |
  | Main qui tient une pièce | Protégée (« Bloqué »). | Chargée ou spéciale : elle lâche tout, **sonnée 3 s, dégâts × 1,5**, à terre pour le Coup de grâce. |
  | Pouce baissé / levé | Le poing s'écrase sur le héros / un pion de son camp se relève (2 au plus par main). | Bouger au dernier moment / la frapper pendant l'appel. |
  | Pichenette | Un doigt envoie le héros au loin (bande rouge). | Sortir de la bande. |
  | Le plateau (colère, à 50 %) | Elles soulèvent le bord de la salle : tout glisse vers le bas de l'écran, des pièces dévalent (une sur deux vise le héros). | Un gros coup sur une main le fait retomber. |

  | Gambit, la boîte affamée | Ce qui se passe | La réponse du héros |
  |---|---|---|
  | Fermée | Protégée. Elle bondit sur le héros (rond rouge) et écrase aussi les pions. | Chargée ou spéciale : **forcée**, groggy 3 s. |
  | Ouverte | Vulnérable. De **face**, on touche le Roi qu'elle a avalé : **dégâts × 2**. | Se mettre en face... là où part la langue. |
  | La langue (10) puis la morsure (24) | Elle attrape le héros, le ramène et le mord. | De côté, ou **un pion entre les deux** : elle l'avale et le recrache. |
  | Le crachat | Des pions géants en cloche ; un vrai pion sort de chacun (noir, puis blanc). | Garder un pion **blanc** : au tour des blancs, elle l'attend gueule ouverte tout le tour (sinon 2,5 s). |
  | Le livre (colère, à 50 %) | Au centre, ouverte à plat, une page géante s'abat sur une moitié du sol, puis sur l'autre (34). Point faible offert (× 2). | Changer de côté entre les deux pages. |

### Lot du 28/12/2026 (étapes 576 à 583, demandes de la personne)
« Choix de Claude » = à valider ou à régler en jouant.

**L'enchaînement des mondes** (étape 576). Une partie = **4 mondes**, dans l'ordre Ruines, Glacier, Crypte (ou l'Échiquier), Volcan ; le 4e fini, la
partie est terminée. Deux exploits changent le monde **suivant**, qui prend la place de celui qui était prévu :

| Exploit | Effet |
|---|---|
| Le boss du **2e** monde vaincu en moins de **90 s** (choix de Claude ; `Partie.temps_boss_pour_l_horlogerie`) | le **3e** monde est l'**Horlogerie** |
| **10 salles parfaites** dans la partie, d'affilée ou non | le prochain monde est le **Cirque** |
| Les deux à la fois | l'Horlogerie, puis le Cirque |
| Le Cirque en 3e monde | le 4e est le **Lac noir** ; tant que ce monde n'existe pas : le Volcan |

**Les boss** (étape 577). PV des boss de monde **+ 30 %** ; barre de break à **40 %** des PV ; à terre **4 s** (5 avant). Chaque coup reçu pendant qu'il est
brisé ou étourdi ajoute **0,1 s** (2 s de plus au maximum : choix de Claude). Un boss à terre est projeté **2 fois plus loin**. M le Maudit : **+ 50 %** de PV.

**M le Maudit : trois grandes attaques, trois actes** (étape 583 ; « difficile, des attaques démentielles et très théâtrales »).

| Attaque | Ce qui se passe | La réponse du héros |
|---|---|---|
| **Le Festin** (« À table ! ») | 6, 8 puis 10 gueules jaillissent sous le héros (17 chacune) ; une sur deux là où il VA. La dernière est géante. | Zigzaguer. Attirer la géante sur M : il est **mordu** (− 4 % de sa vie, groggy 2,5 s). |
| **Le Bal des faux** (« Dansez ! ») | Il disparaît ; 5, 7 puis 9 fantômes traversent la salle en fauchant leur couloir (16). Au 3e acte, par deux, en croix. Le dernier, c'est lui. | Sortir des couloirs ; après le dernier, il est **essoufflé** 2,4 s. |
| **L'Éclipse** (« Que la nuit tombe ! ») | La salle s'éteint, une lune noire grossit ; 3 ou 4 ronds de lumière meurent un par un. Puis elle tombe partout (36). | Être dans le **dernier** rond. L'étourdir ou le briser arrête l'éclipse. |

Les actes : « ACTE II, Le public retient son souffle » sous 2/3 de sa vie, « ACTE III, Personne ne quitte la salle » sous 1/3. Chacun s'ouvre sur une
éclipse, et tout s'accélère. L'Éclipse épargne les alliés du héros.

**Cartes, objets, taux** (étape 578)
- **Agilité** : + 6 % de vitesse d'attaque en plus de la vitesse. **Charge rapide** : après 1 Agilité (Concentration avant).
- **Objets RARES** (`Objet.rare`) : 4 fois moins de chances de sortir. Dernière étincelle et Sangsue, et rien d'autre pour l'instant (28/12/2026).
  Étape 616 (demande du 30/12/2026) : leur carte est **précieuse** partout où on la voit (`ParurePrecieuse`) : verre ambré, double liseré d'or aux coins creusés,
  pierre taillée à la couleur de l'objet, étincelle qui court sur le bord, rayons d'or derrière l'image, et « OBJET RARE » en haut de la carte.
  Étape 620 (demandes du 30/12/2026) : ce dessin a tellement plu que **toutes les cartes** en ont une version sobre (`ParureCarte` : second cadre fin aux coins
  creusés, 4 petites pierres et anneau à la couleur de l'élément ; pas d'or, pas de pierre au sommet). Les cartes rares deviennent un tableau : cadre
  d'orfèvre, ferrures en volutes aux coins, grands rayons, poussière d'or, deux étincelles qui se poursuivent, couronne de perles.
- **Enclume d'Héphaïstos** (feu, **RARE** depuis l'étape 591, demande du 28/12/2026) : les dégâts de feu vident 50 % plus vite la barre de break des boss de monde. **Lotus des naïades** (eau) : un ennemi
  achevé par la spéciale rend 5 PV.
- Shopper : 15 % (30 avant). Salle de Midas : deux fois plus rare. Repos des Danaïdes : 40, 50, 60, 70 pièces au 1er soin (20 de plus dans chaque monde).
  Loterie : un lot de 300 Essence. Le mot « Bloqué » est plus gros.

**Les sorts** (étapes 579 et 580)

| Sort | Ce qui change |
|---|---|
| 🔥 **Embrasement** | Vide 2 fois plus vite la barre de break. Niv. 2 : 1 PV rendu par Brûlure consumée (le niv. 3 le garde : choix de Claude). Niv. 3 : 90 à 900 dégâts (+ 50 %, écrits sur la carte) et un sol en feu 2 fois plus large que la cible, 4 s. |
| 🌩 **Surcharge** | Vitesse d'attaque divisée par 2 (+ 15, 20, 25 %) ; 5, 6, 7 s ; recharge + 2 s (18 s) ; plus de prolongation par ennemi vaincu. Niv. 3 : **intangible** pendant les combos d'arme. |
| 🌪 **Tempête de fuego** | Chaque dégât met **en l'air**. Tempête 2 : Feu 9 **et** Vent 9 ; traînée de feu 2 fois plus large. |
| 💧 **Résurgence** | En flaque : 30 % plus vite, et **sous les murs**. Niv. 2 : une gueule d'eau **mord** l'ennemi au-dessus. Étape 623 (demande du 30/12/2026) : dès le niv. 2, passer dessous ne fait plus de dégâts ; **le héros bondit hors de l'eau et mord** : 20 dégâts et 1 Mouillé, toutes les 0,5 s (niv. 3 : 40, choix de Claude). |
| 💨 **Envol** | Refait : un saut de **10 m** par-dessus les murs, en tourbillonnant ; 3 coups de pied de 30 ; **× 3** sur un ennemi à terre ou en l'air. Niv. 2 : 45, sur 3 m. Niv. 3 : deux sauts, le dernier coup met en l'air (niveaux inventés par Claude). |

**Les invocations** (étape 581)
- **Âme sœur** : portée + 50 % ; **indépendante** : elle choisit ses ennemis, les boss d'abord, et ne rejoint le héros que quand il n'y a plus personne.
- **The Lover** : la flèche fait **tomber** les ennemis, même les boss, et passe les boucliers sauf ceux des boss. Son prix : la moitié des PV du moment
  (ne tue pas, ne casse pas une salle parfaite : choix de Claude).
- **The Loved** : la provocation devient un **charme** (16 m : vitesse ÷ 2, les ennemis viennent à lui) ; il **court là où il y a le plus d'ennemis** ; à sa
  mort, la scène de l'Ébullition puis une **explosion** de 3 × les PV max du héros sur 6 m. (La demande disait « the lover » pour courir au milieu des
  ennemis : compris comme The Loved, celui qui les attire.) Un boss charmé ralentit et le vise, sans marcher vers lui.
- Les compagnons viennent aussi quand on **relance** un sort (Âme sœur, Rouquine, Résurgence).

**Les armes** (étape 582)
- **Meurtre de corbeaux** (jet, 400 utilisations) : 3 corbeaux à gauche, 3 à droite, 0,6 s d'attente, puis ils se croisent sur l'ennemi : 6 × 12 ; le sol est
  tranché en dés de pierre ; à terre.
- **Ten-Chi-Jin** (jet, 500 utilisations ; nom de Claude : « ciel, terre, homme ») : en l'air, kunai explosif (40, projette) ; à terre, sabre géant (90, tout
  ce qui est devant) ; debout, shuriken de 2 m qui roule, agrippe et monte (30, puis 4 × 10).
- **Poing-canon** : se charge 0,5 s (une boule d'énergie grossit dans le poing).

### Le sol du Glacier, « la tanière » (étape 602, demande de la personne : « améliore la visibilité des attaques des ennemis vis à vis du sol »)
- **Le sol passe après les attaques** : roche sombre gris-bleu et plaques de glace au lieu de dalles claires. Un sol clair efface les zones de danger.
- **Pas de carreaux** : 10 grandes plaques de 4 m, tournées au hasard, dont le dessin ne touche pas les bords (on ne voit pas les joints).
- **Des restes par terre** (18 par salle) : branches, cailloux, os, traîneau cassé, sac... Décor seulement : on marche dessus, rien ne bloque.

### Ce qui se VOIT (étapes 595 à 599, demandes de la personne à l'atelier 3D, « Tout est validé » le 28/12/2026)
- **Une porte par boss** : 13 portes à son image (12 boss ; la Veuve en a deux). Le boss est tiré quand la porte s'ouvre : elle dit donc la vérité. Une seule porte,
  au milieu du mur. Une 14e est prête pour un 2e boss du Cirque (`porte_dernier_acte`).
- **Zones au sol en trait de lumière** : un liseré net, et un front qui avance ; quand il touche le bord, le coup part. Mêmes formes et mêmes durées.
- **Coups imprégnés d'un élément** : niveau 1, l'élément s'enroule autour de ce qui frappe ; niveau 2, il laisse aussi un sillage. Ce qui allume
  le sillage : la **première carte d'élément du combo** (Combo de feu 1, Combo ardent...), pour toute la partie et pour tous les coups qui portent un
  élément (étape 603, demande de la personne ; avant : Maîtrise élémentaire). Deux éléments au plus.
- **Malus sur les ennemis** (brûlure, foudre, mouillé, en l'air) : proportionnel au nombre de charges. Les textes (« Brûlure 4/10 ») **restent** (la personne, 28/12/2026).
- **Aucune règle ne change** : dégâts, portées, durées et zones sont les mêmes.

---

## À décider
- Ce qu'on trouvera dans le hub plus tard (personnages, améliorations, choix de l'arme…).
- D'autres facteurs d'évolution des armes (en plus de l'utilisation) : plus tard.
- Sujets reportés au peaufinage (réactions entre éléments, autres bonus, équilibrage…) :
  voir `docs/PEAUFINAGE.md`.

### Lot du 30/12/2026 (étapes 612 à 619, demandes de la personne)
- **Poursuite lunaire**, **répit après un coup**, **esquive parfaite** : voir « Défense » et « L'énergie et la léthargie ». **M le Maudit** : voir son embuscade.
  **Objets rares** : voir « Cartes, objets, taux ».
- **Repos des Danaïdes** (étape 613) : le Shopper est **à gauche de la porte du boss** (avant : loin de la porte, au milieu du mur).
- **Malus visibles sur les ennemis** (étape 614) : à la 1re charge, l'élément est **2 fois plus petit** et **presque transparent** (30 %) ; taille et opacité montent
  au prorata des charges ; au maximum, il retrouve sa taille et son opacité d'avant.
- **Le feu a la forme de la zone** (étape 615) : toutes les zones de feu qui durent ont maintenant un vrai feu de l'atelier, qui remplit **exactement** la zone qui
  brûle : un rectangle pour la traînée du Plasma, la fissure et la marée du Roi des cendres ; un rond pour les flaques (coupé au bord de la salle pour
  l'Embrasement niv. 3). Règle : liseré **orange** = ton feu ; liseré **rouge** = celui d'un ennemi. Les cercles des attaques passent toujours par-dessus.
- **Embrasement niv. 3** (étape 619) : tant que ce sort est équipé, un ennemi peut porter **5 Brûlures de plus** (15 au lieu de 10, en plus de la Chandelle
  infernale) ; et le soleil **rend à chaque ennemi touché toutes les Brûlures qu'il a avalées** (jusqu'au maximum de l'ennemi). Avant : 4 Brûlures neuves.

### Lot du 30/12/2026, 2e partie (étapes 620 à 630, demandes de la personne)
- **Cartes**, **Écho des Ruines**, **Résurgence**, **Vigueur**, **Rafale**, **Coucou**, **Onde tranchante**, **scènes des combinaisons** : voir leurs paragraphes.
- **Effets d'élément sur les projectiles** (étape 622) : 2 fois plus petits (`CoupsElementaires.TAILLE_DES_TIRS`). Ceux des coups d'épée et des poings ne changent pas.
- **Voyageur D.D** (étape 628) : une **grosse croix rouge** en travers de la carte d'un objet retiré.
- **La page qui se relance toute seule** (étape 625) : un téléphone ferme une page qui prend trop de mémoire, sans prévenir, et la recharge. Le jeu demandait de la place en pleine
  partie ; il la **réserve maintenant d'un coup au lancement**. Si le téléphone refuse, il revient tout seul à l'ancienne façon. Et si la page est quand même relancée, un petit
  message le dit au retour, avec un bouton « Copier le rapport ».
- **Valseuse de givre** : « Le faux pas » et les 10 autres idées sont refusés ; la personne a donné la sienne, la **Ronde de glace** (étape 636, voir la Valseuse).
- **Le soin se voit** (étape 637, demande de la personne, idée « la source ») : un gros soin (**12 % de la vie** ou plus) ouvre une source verte aux pieds du héros, trois anneaux et dix croix
  montent ; un petit soin : un reflet au sol et trois petites croix, au plus toutes les 0,45 s. Jamais rien devant son visage. Sur la barre de vie, la part gagnée s'allume en vert, puis le
  rouge la remplit, et « +43 » s'écrit à côté. À pleine vie, rien.
