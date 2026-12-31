# Plan du projet : Hyper

Roguelike 3D fantasy, combat en temps réel, caméra vue de dessus inclinée.
Le cœur du jeu : **les synergies** entre sorts, objets, éléments, ennemis et terrain.

Chaque jalon se termine par un critère simple : « c'est fini quand… ».
On avance par petites étapes testables, avec un commit git à chaque étape qui marche.

---

## Jalon 0 : Installation
- Installer Godot 4.7.2, récupérer le projet, le lancer.
- **C'est fini quand** le projet s'ouvre et se lance dans Godot.

## Jalon 1 : Prototype jouable
1. ~~Installer Godot et créer le projet~~ (étape 1)
2. ~~Un personnage (capsule) qui se déplace dans une salle 3D avec des murs ; la caméra le suit.~~ (étape 2)
3. ~~Une première arme (l'épée) et son set d'attaques décrits en données, un ennemi qui poursuit le joueur et l'attaque.~~ (étape 3)
4. ~~Points de vie du joueur à l'écran, mort (« Tu es mort »), retour au hub de démarrage, roulade.~~ (étape 4)
5. ~~Le socle du système d'effets (éléments, statuts en fichiers de données), le feu et la foudre, l'expérience et les bonus de niveau.~~ (étape 5)
   La réaction entre le feu et la foudre est reportée au peaufinage (voir `docs/PEAUFINAGE.md`).
- **C'est fini quand** on joue 2 minutes, on meurt, on recommence, et on voit une réaction entre deux éléments.

## Jalon 2 : La boucle roguelike
- ~~Des salles faites à la main (5 plans), enchaînées au hasard ; 2 portes au choix quand la salle est vidée.~~ (étape 6)
- ~~Types de salle : combat, combat difficile, fontaine de soin.~~ (étape 6)
- ~~Une partie : 6 salles puis un mini-boss (2 attaques). Victoire ou mort = retour au hub.~~ (étape 6)
- ~~Récompenses : le choix d'1 bonus parmi 3 se fait à chaque niveau (décidé à l'étape 5).~~
- ~~Tableau de statistiques à la fin de chaque partie (mort ou victoire).~~ (étape 7)
- Une « graine » aléatoire (seed) pour rejouer la même partie : **abandonnée** (décision du 29/11/2026).
- **C'est fini quand** une partie complète dure 10 à 15 minutes et change à chaque fois.

## Jalon 3 : Les synergies (le cœur du jeu)
- ~~Nouveaux ennemis : l'archer (tirs annoncés par une ligne au sol) et les élémentaires de feu et de
  foudre (immunisés contre leur élément, leurs coups le posent sur le joueur).~~ (étape 8)
- ~~Nouvel élément : le vent (gros recul), avec ses 3 bonus.~~ (étape 8)
- Le joueur peut maintenant porter des statuts (brûlure, foudre, étourdi). (étape 8)
- ~~L'évolution des armes : l'utilisation débloque de nouveaux coups de combo ; le maître d'armes du hub
  affiche l'avancement et permet de composer son combo (3 coups). Progression sauvegardée.~~ (étape 9)
- ~~L'épée : 7 nouveaux coups à débloquer (Percée, Marque élémentaire, Onde tranchante, Double
  entaille, Retraite tranchante, Coup de pommeau, Traversée) ; Revers et Fauchage retirés.~~ (étapes 129 à 136)
- ~~Une deuxième arme (= une autre classe) : l'arme de jet (shurikens, kunai, piège), choisie chez le
  maître d'armes.~~ (étape 14) D'autres armes pourront suivre.
- ~~Sorts (Boule de feu, Bourrasque) et objets (7, en 3 catégories), en fichiers de données ; or, salles
  au trésor, Shopper ; sort de départ et fiche des sorts chez le maître d'armes.~~ (étape 10)
- ~~Une salle d'essai (« bac à sable »), reliée au hub, pour tester les combinaisons.~~ (étape 11)
- Reportés au peaufinage (`docs/PEAUFINAGE.md`) : les réactions entre éléments et le terrain réactif.
- **C'est fini quand** on ajoute un nouvel élément, un nouvel ennemi ou un nouvel objet en créant des
  fichiers de données, sans réécrire le code existant.
  **Atteint** après l'étape 14 (arme de jet validée en jeu).

## Jalon 4 : Contrôles et premiers tests sur appareil
- ~~Version web automatique, publiée sur GitHub Pages à chaque mise à jour, pour jouer dans Safari
  sur iPhone (pas de Mac pour l'instant : pas d'application iPhone native).~~ (étape 12)
- ~~Clavier + souris, manette, écran tactile (joystick virtuel + boutons).~~ (étape 13)
- ~~Interface lisible sur petit écran (téléphone tenu debout), menu pause, premier réglage
  (aide à la visée).~~ (étape 13)
- Premier export natif sur téléphone : **reporté** (pas de Mac pour Xcode, pas de téléphone Android
  pour l'instant). On teste avec la version web ; l'application native viendra avec la publication.
- **C'est fini quand** la même partie se joue confortablement sur ordinateur et sur téléphone.
  **Atteint** : validé sur iPhone (version web) après l'étape 13 bis.

## Jalon 5 : Contenu et progression
- Boss, 2 ou 3 biomes, davantage d'ennemis, de sorts et d'objets.
  (Étapes 20 à 23 : deux mondes, les Ruines puis le Glacier ; l'élément Eau et le sort Torrent ;
  les ennemis du Glacier ; le loup-garou, boss du Glacier.)
  3e monde, **la Crypte** (sans nouvel élément pour l'instant) :
  - ~~la structure en trois mondes et le décor de la Crypte~~ (étape 36) ;
  - ~~les ennemis de la Crypte~~ (étapes 49 à 52 : corbeau, spectre, nécromancien et ses squelettes) ;
  - ~~le boss de la Crypte : le **Vampire**~~ (étape 55) ;
  - ~~des bonus de niveau simples (PV, dégâts, vitesse, recharge), pour qu'une longue partie propose
    toujours des cartes~~ (étape 72 : carte « Général », bonus cumulables).
  - L'élément Ombre : **reporté au peaufinage** (décision du 01/12/2026).
  4e monde, **le Volcan** (demande du 07/12/2026) :
  - [x] la structure (11 salles, PV et expérience × 2,5) et le décor du Volcan (étape 237) ;
  - [x] les ennemis du Volcan et son mini-boss (étape 238 : Molosse de lave, Pyromancien, Squelette calciné,
    Titan de magma) ;
  - [x] le boss du Volcan, le Roi des cendres : son modèle et ses 4 attaques (étape 239 : Marteau de forge
    et sa fissure de lave, Pluie de météores et ses rochers, Charge du titan qui l'assomme contre un mur,
    Souffle ardent) ;
  - [x] sa seconde phase : 3 attaques de plus (étape 240 : Marée de lave, Geysers en spirale, Cœur en fusion).
  (Étape 16 : 2 nouveaux objets, le mini-boss s'énerve, des emojis pour les sorts et objets.)
- ~~Progression entre les parties : l'Essence (monnaie permanente) et la Collectionneuse (débloquer
  armes, sorts et objets).~~ (étape 15)
- Progression à long terme (« grinding », demande du 02/12/2026) :
  - ~~des améliorations de niveau qui se débloquent pendant la partie (prérequis)~~ (étape 143) ;
  - ~~des exploits, additionnés d'une partie à l'autre, qui révèlent les achats de la
    Collectionneuse~~ (étape 144) ;
  - ~~de nouvelles améliorations générales et élémentaires, compatibles avec toutes les armes~~
    (étapes 145 à 149).
- Sauvegarde, statistiques, équilibrage.
- **C'est fini quand** le jeu est « complet » et donne envie d'y revenir.

## Jalon 6 : Habillage et peaufinage
- Modèles 3D simples (low-poly), animations, effets visuels, sons et musique, menus.
  - [x] Style toon avec contour : héros, ennemis, murs et obstacles (étape 182).
  - [x] Modèle 3D animé du héros (Chevalier KayKit, étape 183).
  - [x] Modèles 3D animés des ennemis humanoïdes (squelettes, barbares, voleur, mage : étape 184).
  - [x] Décor des salles : dalles, murs en pierre, piliers, objets, une allure par monde (étape 185).
  - [x] Ambiance lumineuse des mondes : soleil, ombres colorées, brume, flammes qui brillent et
    éclairent, particules dans l'air, vignette (étape 186).
  - [x] Style « Grimoire » de tous les menus (remplacé par « Verre » à l'étape 494) : thème sombre et doré, polices Cinzel et Alegreya (étape 187).
  - [x] Cartes de choix animées (montée de niveau, trésor, boutique) : médaillon, bandeau de couleur,
    apparition, survol, reflet (étape 188).
  - [x] Collectionneuse, maître d'armes et inventaire du menu Pause en cartes (étape 189).
  - [x] Interface en jeu : médaillon du niveau, barre de vie animée, or et Essence, sort en médaillon
    avec recharge circulaire (étape 190).
  - [x] Effets visuels des sorts : éclat au lancer, traînées, explosion de flammes, éclaboussure,
    traits de vent, aura électrique (étape 191).
  - [ ] Décor du hub et de la salle d'essai.
  - [x] Monde 1 (les Ruines) en plein air : prairie et coins pavés, murs en ruine (colonnes, lierre, pans
    effondrés), forêt derrière les murs, lumière de jour (étape 221, version A).
  - [ ] Modèles des créatures (loups, golem, corbeau, spectre, élémentaires, Vampire...) : Blender.
- **Peaufinage** : on reprend ensemble **tous** les sujets mis de côté dans `docs/PEAUFINAGE.md`
  (réactions entre éléments, équilibrage, ressenti des coups…). On peut avancer cette étape si besoin.
  - ~~Sujets 39 à 53 (ennemis, apparition, calcul de chemin, archer, ressenti des coups, portes)~~
    (étapes 73 à 82, 01/12/2026). Reste : les sujets 1 à 38.
  - [x] Réglages du 04/12/2026 (étape 192) : M le Maudit jamais avec une fontaine, Combat doré ×4,
    Marée haute sur les sorts d'eau, combinaisons au niveau 8, aspiration et lumière plus discrètes,
    vraie roulade avec Souplesse, vagues 10 s plus tard, maisons de monstres 2 fois plus rares,
    salle de la mort dans le tableau de fin.
  - [x] Réglages du 05/12/2026 (étape 193) : combinaisons au niveau 7, salles spéciales 2 fois plus rares,
    ennemis interrompus à chaque coup pendant leur attaque, une salle de plus dans le Glacier, menu Pause
    pendant le choix d'un bonus.
  - [x] Vrais coffres 3D (étape 194) : trésor, statistique et trésor de Midas (grand, doré, sur un socle).
  - [x] Frère de sang = le chevalier du héros repeint en noir, cape rouge (étape 195).
  - [x] Shopper du marché noir : améliorations de niveau à 300 or (étape 196).
  - [x] Modèles 3D du Glacier (étape 197) : loup des glaces, loup alpha, golem de glace, esprit du
    blizzard et Loup-garou (debout, oreilles pointues).
  - [x] Réglages du 05/12/2026 (étape 198) : Torrent 15 dégâts, 5 objets retirables chez le Voyageur,
    expérience × 1,5 au Glacier et × 2 dans la Crypte, 9 salles dans ces deux mondes, 3 améliorations
    du Frère de sang, 3 coffres pour M le Maudit.
  - [x] Objet Larme d'ondine (+50 PV) et améliorations générales Combativité et Focus (étape 199).
  - [x] Salle de la Loterie : le forain et sa grande roue, une fois par monde (étape 200).
  - [x] 10 plans de salle variés (cour, galerie, croix, alcôves, équerre, murets, nef, éboulis, T,
    vestibule) dans les 3 mondes, et 2 nouvelles arènes de boss aérées (étape 201).
  - [x] Hub agrandi et rond : clairière en ruines, statue en or du héros, un décor propre à chaque
    personnage (étape 202).
  - [x] Statue du hub tournée vers la caméra ; panneau en bois des nouveautés devant elle (numéro et
    résumé de chaque mise à jour, `donnees/mises_a_jour.tres`) (étape 222).
  - [x] Élément combiné 🔥⚡ Plasma (Feu 7 + Foudre 7) et sa carte Blaster : charges de plasma, état
    Plasma, rayon d'énergie du 3e coup (étape 223).
  - [x] 4 évolutions de Buddy au niveau neutre 14 (Puissance, Vigueur, Agilité, Concentration), chacune
    avec son modèle et son pouvoir (étape 224).
  - [x] Réglages du 07/12/2026 (étape 225) : roulade à tout moment, Potion 2 min, Combo 3 = Combo 2 +
    niveau 2, orbes d'eau × 3, gouttes × 2, étourdissement 1,5 s, niveau sur les cartes d'élément.
  - [x] Visée automatique des sorts (ennemi le plus en face), option du menu Pause (étape 226).
  - [x] Blaster contre les boss (2 charges, rayon × 2) ; ralentissements du rayon corrigés (traînée d'un
    seul morceau, micro-pause plus douce) ; Buddy vérifié (étape 227).
  - [x] Réglages du 07/12/2026 (3) (étape 228) : Vent arrière (Combo de vent + vent 2, 3 s), Combo de vent 3,
    Tourbillon de vent 3 retiré, Potions niveau 4, Torrent 7 s, PV des ennemis +10 % et des boss +20 %.
  - [x] Njord (étape 229) : Typhon mystique seul au 1er choix, 5 dégâts ; Typhon mystique 2 et 3 ; Source de Njord.
  - [x] Le joueur pousse doucement les ennemis contre lesquels il marche, boss compris (étape 230).
  - [x] Buddy gagne 10 % des caractéristiques du joueur, 25 % une fois évolué (étape 231).
  - [x] Courbe d'expérience : pareille jusqu'au niveau 13, puis +10 % cumulés par niveau (≈ niveau 30 à la fin du
    monde 5) (étape 232).
  - [x] Piliers du Glacier en colonnes gelées plus hautes ; fontaines de soin plus belles (étape 233).
  - [x] Fouet de l'Osa : bonus et soin aussi pour tous les alliés présents (étape 234).
  - [x] 5 nouvelles tenues du héros et onglet « Sapologie » chez Zango pour en changer gratuitement (étape 235).
  - [x] Nuage de Kirin un peu transparent et plus haut ; ses dégâts et ses soins divisés par 2 ; dégâts des
    ennemis +3 % par salle traversée au lieu de +2 % (étape 236).
  - [x] Compteur d'images par seconde (option du menu Pause) pour mesurer la fluidité (étape 301).
  - [x] Réglages du 07/12/2026 (6) (étape 241) : Tourbillon de hache du Boss des Ruines (puis tournis), PV du
    Vampire +30 % et du Roi des cendres +40 %, vie des ennemis × 2 à deux en coop, Surcharge 2 et 3 +15 % / +30 %
    de dégâts, Potion 1 min 30, Allonge (combo 30 % plus loin), carte Buddy proposée d'office au niveau neutre 7.
  - [x] Lot du 08/12/2026 (étape 242) : +5 PV par montée de niveau, spéciale Parchemin explosif de l'arme de
    jet (saut périlleux arrière), projectiles de l'arme de jet redessinés et kunai tenu en main, tenue Ninja de
    l'ombre (masque, longue écharpe qui flotte). 6 nouveaux coups de l'arme de jet proposés (à choisir).
  - [x] Arme de jet (étape 243) : coups Lune revenante (boomerang, rattrapée = attaques plus rapides) et Grues
    de papier (chercheuses), spéciale Danse des ombres (ruée d'ombre, kunai qui explosent ensemble) ; Éventail
    et Salve retirés.
  - [x] Spéciale Substitution de l'arme de jet (étape 244) : 2 s pour esquiver un coup, bûche qui explose à sa
    place, réapparition derrière l'attaquant, Invisible 1,5 s (les ennemis ne visent plus le joueur).
  - [x] Étape 245 : Parchemin explosif (350 utilisations) et Danse des ombres (450) deviennent des coups du
    combo de l'arme de jet (dégâts baissés) ; Pause > Options > Image : curseurs Luminosité et Contraste
    (50 à 150 %) et bouton « Par défaut ».
  - [x] Étape 246 : recharge de la Substitution 15 s (au lieu de 10 s).
  - [x] Étape 247 : bug du Shuriken géant pendant la Surcharge, coups du jet ÷ 2 (grues à 7, plus grandes),
    un seul effet par ennemi pour les coups à plusieurs projectiles, dégâts des monstres plus forts (courbe
    comme l'XP), Buddy plus grand une fois évolué, prudent à vie basse, joyeux en fin de salle.
  - [x] Étape 248 : cérémonie des meilleurs en coop (soutien, sauveteur, chasseur, MVP sur un podium), Fouet de
    l'Osa aux coéquipiers, ennemis d'élite dès le 3e monde, spéciales à tout moment (sauf roulade), visée du
    kunai explosif, Substitution sans invisibilité, Danse des ombres tournée vers sa cible, cartes « Spéciale »
    et « Attaque chargée », Plasma −1/3, traces de feu effacées entre les salles, loup-garou 1 à 3 courses.
  - [x] Étape 249 : l'antichambre avant le donjon (Para, Doxe : 1 objet sur 2 pour 400 💎), barre de vie des
    boss de monde et de M le Maudit, carrés des bonus/malus du héros, 0,5 s de protection après une montée de
    niveau, Fureur 3 au plus pour le héros, Buddy géant avec une aura au niveau 3, personnages du Parieur cachés
    pendant les mini-boss, course « bras en arrière » du Ninja de l'ombre, Plasma ÷ 2, Estoc +17 dégâts et
    +1,4 m, moins de ralentissements (statue, changements de lieu, ombres, éclairs, chiffres de dégâts).
  - [x] Étape 250 : plus de fausse « barre de chargement » (barre des boss sans boss), barre des boss plus haute,
    carrés des bonus/malus à droite de la barre de vie du héros, antichambre plus petite ; 4 idées de second
    boss par monde proposées.
  - [x] Étape 251 : deux boss par monde (tirés au hasard, porte « Le boss ») ; nouveau boss des Ruines, l'Écho des
    Ruines (écho de ses attaques, dalles levées, disque ricochet, statues d'écho ; foudre et vent) ; chaque boss
    essayé automatiquement sur GitHub.
  - [x] Étape 252 : nouveau boss de la Crypte, la Dame aux Cierges (salle sombre, cierges et malus Ténèbres, souffle
    glacé, pluie de cire, danse des flammes ; feu et eau).
  - [x] Étape 253 : nouveau boss du Glacier, la Valseuse de givre (arabesque et murs de glace, verglas où l'on
    glisse, stalactites, miroirs et éclats qui rebondissent, blizzard ; feu et vent).
  - [x] Étape 254 : nouveau boss du Volcan, le Serpent des braises (corps en anneaux qui brûle, plongeon sous la
    lave, anneau de feu, crachats et mares de lave, division en Serpenteau ; eau et foudre).
  - [x] Étape 255 : réglages (Kirin en deux temps, Vent arrière tous les 5 ennemis, Sangsue, Tempête de fuego,
    Tempête de fuego proposée seule, vie des boss de monde +20 %).
  - [x] Étape 256 : cérémonie des meilleurs en 20 s, avec suspense (pseudos qui défilent, « Et le MVP est... »,
    projecteurs qui cherchent), MVP plus loin, bouton « Passer » en haut.
  - [x] Étape 257 : plantages après le monde 3 : traversée des 4 mondes dans la vérification GitHub (mémoire stable,
    pas de fuite), 2e ligne du compteur d'images (nœuds, dessins, mémoire vidéo), lumières de la Dame aux Cierges
    liées à l'option « Lumières des torches ».
  - [x] Étape 258 : contrôle à une main au doigt (toucher, rester appuyé, glisser, balayer) et option pour revenir
    aux boutons.
  - [x] Étape 259 : textes simplifiés (annonce de la maison de monstres, portes, ~50 cartes, messages des
    personnages et du menu Pause).
  - [x] Étape 260 : bonus importants de nouveau écrits au-dessus du héros (Substitution, Plasma, Supersub,
    Surcharge, Fouet de l'Osa).
  - [x] Étape 261 : l'Écho des Ruines frappe 2 fois plus fort ; ses attaques et leurs annonces se voient mieux.
  - [x] Étape 262 : couleur de chaque objet = couleur de son élément (23 objets recolorés).
  - [x] Étape 263 : trésor de Midas présenté en cartes rangées par élément (pastilles pour trier).
  - [x] Étape 264 : Buddy niveau 3 au niveau neutre 28, PV +10 % par niveau, carte « Soins partagés » (25 %).
  - [x] Étape 265 : avec la tenue Ninja, Buddy devient une grenouille (verte, orange + shuriken, rouge + écharpe et katanas).
  - [x] Étape 266 : cartes cumulables sans la phrase « autant de fois », PV de base de Buddy + 20 %, Écho des Ruines dégâts ÷ 2.
  - [x] Étape 267 : Buddy n'arrive plus dans la salle suivante avant le héros.
  - [x] Étape 268 : combat de la Dame aux Cierges plus fluide (2 vraies lampes de cierge au plus, flammes au sol plus légères).
  - [x] Étape 269 : objet neutre Talisman étoilé (+1 % de dégâts par niveau neutre).
  - [x] Étape 270 : carte neutre Complicité (niveau neutre 25) : Buddy +0,5 % d'attaque par niveau neutre.
  - [x] Étape 271 : objet neutre Sablier complice (bonus des sorts neutres et de Buddy + 50 % de durée).
  - [x] Étape 272 : le Voyageur D.D présente ses objets comme le trésor de Midas (cartes par élément, pastilles).
  - [x] Étape 273 : fluidité (roue de la Loterie, retour de Buddy, épée de Damoclès, effets nombreux, ombres).
  - [x] Étape 274 : réglages (Glacier 10 salles, Crypte 9, Substitution +10 PV, Blaster sans bonus contre les boss,
    Buddy 90 % des PV du héros à son dernier niveau).
  - [x] Étape 275 : objet neutre Os du compagnon (invocations + 20 % de PV, dégâts, vitesse, vitesse d'attaque).
  - [x] Étape 276 : carte neutre Épée de Damoclès 2 (+1 % de dégâts des épées par niveau neutre ; niveau neutre 20).
  - [x] Étape 277 : carte neutre Buddy Puissance 2 (dégâts × 2, ruée de 5 m toutes les 20 s : 400 dégâts).
  - [x] Étape 278 : Typhon mystique limité (6 orbes, 12 avec le 2, sans limite avec le 3) ; Bond griffu de Buddy
    lancé de 1,5 fois plus loin (6,75 m).
  - [x] Étape 279 : « Salle parfaite ! » (salle de combat finie sans perdre un PV), avec la série d'affilée.
  - [x] Étape 280 : objets neutres Anneau de Midas (+15 or par salle parfaite) et Anneau du précurseur (+10 % de
    l'expérience de la salle).
  - [x] Étape 281 : Voyageur D.D, bouton « Tout remettre en jeu » (tous les objets retirés reviennent).
  - [x] Étape 282 : sorts « à effet » (`EffetSort`) + sort de feu 🔥 Embrasement (3 niveaux).
  - [x] Étape 283 : sort d'eau 💧 Résurgence (source, Mouillé, orbes d'eau ; 3 niveaux).
  - [x] Étape 284 : sort de foudre ⚡ Paratonnerre (éclairs sur les ennemis proches, à frapper ; 3 niveaux).
  - [x] Étape 285 : sort de vent 💨 Envol (bond intouchable + onde de vent ; héros « piloté » par un sort ; 3 niveaux).
  - [x] Étape 286 : sort de foudre ⚡ Ruée d'orage (ruée de 10 m à travers les ennemis + explosion de foudre ; 3 niveaux).
  - [x] Étape 287 : Boule de feu niveau 3 = vol de 5 s, curseur au sol, 3 tirs du ciel qui passent les murs.
  - [x] Étape 288 : sort de feu ✨ Rouquine (fée de feu qui tire ; champ électrique ; colonnes de feu ; 3 niveaux).
  - [x] Étape 289 : sort neutre 💜 Âme sœur (magicienne alliée, échange de places ; bouclier ; météorite ; 3 niveaux).
  - [x] Étape 290 : marcher pendant une attaque (× 0,5) ; Boule de feu 14 s, niv. 3 : caméra sur le curseur, curseur
    + 50 %, utilisations en plus = tirs et secondes de vol ; Plasma ÷ 2 ; Ruée d'orage 5 m.
  - [x] Étape 291 : Ruée d'orage 7 m (8 m) ; Rouquine 12 dégâts, champ 60, tirs plus fins ; Âme sœur dégâts × 2 ;
    attente de l'échange d'Âme sœur montrée sur le bouton du sort.
  - [x] Étape 292 : Âme sœur tire de loin (elle recule), esquive les attaques, se téléporte à 5 m (toutes les 6 s).
  - [x] Étape 293 : Âme sœur niv. 3 : 2 Sanctuaires (5 m, 8 s, toutes les 20 s) où héros et invocations ne perdent
    pas de vie.
  - [x] Étape 294 : relancer la Rouquine (soin 10 %, +8 s, +15 % de vitesse, +1 niveau de fée) ; niveaux de fée :
    éclairs (2), 10 gouttes (3), 🐸 Métamorphose (4).
  - [x] Étape 295 : attaques de POUSSÉE des ennemis (héros projeté 6 m ; contre un obstacle : chute à plat ventre
    de 0,5 s, étourdi 1 s) ; bouton « Poussée : oui/non » de la salle d'essai. Idées gardées : Porte-dalle
    (ennemis « protégés ») et Phoque-bélier (voir DESIGN.md).
  - [x] Étape 296 : nouveau modèle du Loup-garou, fait dans l'atelier 3D.
  - [x] Étape 297 : le Porte-dalle (Ruines), 1er ennemi « protégé » : dalle cassée par une attaque chargée ou
    spéciale, Groggy 1,5 s, nouvelle dalle 10 s plus tard ; Rempart (mur de 8 s) où se cachent les archers.
  - [x] Étape 298 : le Phoque-bélier (Glacier) : glissade de poussée, 2 rebonds, traînée de verglas, dévié par le vent.
  - [x] Étape 299 : réglages du 18/12 (Blaster +20 %, malus qui durent sans tuer, Ruée d'orage 20 s, courbe d'XP
    ≈ niveau 24, Combat doré +200 or, Volcan plus clair / +20 % de dégâts / boss +50 % de PV, Résurgence +1 m).
  - [x] Étape 300 : éclairs de la Ruée d'orage niv. 2-3, Sol chargé de Kirin 2, objet 💧 Pluie d'orage.
  - [x] Étape 401 : les ennemis accusent les coups (flash, étincelles de l'élément, recul animé, tremblement).
    (Étapes 301 à 400 : réservées à la copie de Nicolas.)
  - [x] Étape 402 : élément 🔥💧 Ébullition (Feu 7 + Eau 7) et carte 🏹 The Lover (Lien d'amour, Flèche du cataclysme).
  - [x] Étape 403 : carte 🛡 The Loved (provocation 8 m, zone de soin 30 PV/s), incompatible avec The Lover.
  - [x] Étape 404 : réglages du 19/12 (Combat doré +100 or, flèche-cœur = 2 × PV max, The Loved sans téléportation,
    Âme sœur 1 seule utilisation, premiers niveaux plus lents ≈ 2 niveaux de moins à la fin du monde 1).
  - [x] Étape 405 : carré coloré + chrono des invocations mortes, à côté des statuts du héros.
  - [x] Étape 406 : ennemis PROJETÉS (Boule de feu 4 m ; Ruée d'orage attrape, traîne et projette 5 m ; boss seulement
    s'ils en meurent).
  - [x] Étape 407 : duel du 🪙 Marché noir après 7 salles parfaites (6000 PV, murs de pierre, pierre traqueuse,
    Ruée d'orage, Boule de feu niv. 3, Kirin 2 canalisé et sa barre de break).
  - [x] Étape 408 : Marché noir plus théâtral (1) : envol 2 fois plus haut, 8 tirs du ciel, hors d'atteinte en l'air.
  - [x] Étape 409 : entrée en scène du Marché noir (tout se fige, zoom, salle assombrie, yeux violets, grand titre).
  - [x] Étape 410 : noms de ses attaques en grand + envol spectaculaire (ombre, cercle de feu, recul de la caméra,
    onde de choc visuelle à l'atterrissage).
  - [x] Étape 411 : BREAK magistral (ralenti, zoom, « BREAK ! » énorme, nuage en gouttes) + Kirin dramatique (noir,
    éclairs, grand compteur).
  - [x] Étape 412 : ses murs de pierre retournés contre lui (attaque chargée ou spéciale).
  - [x] Étape 413 : 🔥 Embrasement niv. 3 = envol, bras levés, soleil qui avale les Brûlures de la salle (50 au plus)
    pendant 3 s, puis tombe sur un cercle dirigé (jusqu'à 300 dégâts sur 5 m).
  - [x] Étape 414 : Marché noir : Ruée d'orage qui atteint toujours le héros et projette à 12 m, boules de feu lancées
    de ses mains toutes les 0,5 s (+30 % de vitesse), traînée de la Pierre traqueuse, Kirin 2 à 100 orbes.
  - [x] Étape 415 : entrée en scène des 8 boss de monde et de M le Maudit (héros figé, zoom, titre et phrase).
  - [x] Étape 416 : cercle magique sous ceux qui canalisent et sous leur cible.
  - [x] Étape 417 : 🥋 nouvelle arme Taijutsu (mains nues), Marque de rappel (spéciale de base), animations à part.
  - [x] Étape 418 : attaque chargée Rafale (planté sur place, orienté au joystick, poings en boucle tant qu'on tient).
  - [x] Étape 419 : coups Double jab, Balayage lunaire, Paume du dragon, Uppercut céleste, Poing-canon,
    Crochet-tornade, Salto fouetté, Retourné acrobatique (statut En l'air, ennemis projetés qui se cognent).
  - [x] Étape 420 : coups Pied volant et Ricochet.
  - [x] Étape 421 : 2e spéciale du Taijutsu, la Prise de lutte.
  - [x] Étape 422 : animations du Taijutsu faites par l'atelier 3D (`modeles/animations/taijutsu.glb`, 17 animations),
    Rafale en boucle.
  - [x] Étape 423 : animation « bras levés » de l'atelier 3D (Embrasement niv. 3, Boule de feu niv. 3, envol du
    Marché noir).
  - [x] Étape 424 : modèle 3D de The Lover (atelier 3D : ange qui vole, arc, 7 animations calées sur ses canalisations).
  - [x] Étape 425 : modèle 3D de The Loved (atelier 3D : gros ours rose de 2,5 m).
  - [x] Étape 426 : souffle de glace du Loup-garou (effet visuel de l'atelier 3D).
  - [x] Étape 427 : Marché noir (0,7 s entre ses boules de feu), duel après 15 salles parfaites.
  - [x] Étape 428 : carte The Loved 2 (zone de soin × 2, canalisation de 3 s qui recharge le sort du héros).
  - [x] Étape 429 : Taijutsu (Rafale à la vitesse d'attaque, rectangle 2 × 1 m, Poing final 40 ; Double jab 2 m ;
    chocs « au billard » de la Prise de lutte).
  - [x] Étape 430 : 3e spéciale du Taijutsu, la Poursuite lunaire.
  - [ ] Arène du Marché noir (bazar de nuit : étals, tapis, lanternes violettes, marchands fantômes) : modèles à faire
    dans l'atelier 3D, puis à intégrer.
  - [x] Effets graphiques des sorts (17 idées retenues le 21/12/2026, commande `docs/EFFETS_SORTS.md`) : faits par
    l'atelier 3D et intégrés (étapes 434 à 438 ; silhouettes de la Surcharge et de la Ruée d'orage : en code).
  - [x] Étape 431 : Ippon de la Prise de lutte et charge animée du Tourbillon (animations de l'atelier).
  - [x] Étape 432 : nouveau coup d'épée, le Saut en vrille (animation de l'atelier).
  - [x] Étape 433 : tenue Boxeur thaï (héros du Taijutsu de l'atelier) chez Zango.
  - [x] Étape 434 : effets de l'atelier pour la Boule de feu (impact, colonne du tir du ciel) et le Torrent (gerbe).
  - [x] Étape 435 : Surcharge (éclair, étincelles des pas, silhouettes) et Ruée d'orage (silhouettes, sillon).
  - [x] Étape 436 : Fouet de l'Osa (claquement, fils vers les alliés) et Embrasement (colonnes, anneau).
  - [x] Étape 437 : tige du Paratonnerre (chute, grésillement) et étoiles de foudre au sol.
  - [x] Étape 438 : Rouquine (couronne, éclat en braises, colonne) et Âme sœur (cercle d'apparition, échange).
  - [x] Étape 439 : Sangsue (1 PV par seconde au plus), Pied volant sans projection.
  - [x] Étape 440 : les boss étourdis peuvent être projetés.
  - [x] Étape 441 : objets Quilles de Borée (Vent), Essence de poursuite (Foudre), Médaille du maître d'armes (Neutre).
  - [x] Étape 442 : cinématique de colère des 8 boss de monde (jeu en pause).
  - [x] Étape 443 : toutes les salles agrandies de 30 % (longueur et largeur).
  - [x] Étape 444 : banc d'essai de l'image sur GitHub (images par seconde, dessins, captures de chaque monde).
  - [x] Étape 445 : réglage de qualité de l'image (Économe / Normale / Belle).
  - [x] Étape 446 : ombres de contact peintes au pied des murs, piliers et objets.
  - [x] Étape 447 : horizon derrière les murs, aurore boréale (Glacier), éruption au loin (Volcan).
  - [x] Étape 448 : une porte par monde.
  - [x] Étape 449 : Ruines (ruisseau, bassin, temple, arbre géant, statues, fresques).
  - [x] Étape 450 : Crypte (vitraux, architecture gothique).
  - [x] Étape 451 : Glacier (neige, traces de pas, créatures dans la glace).
  - [x] Étape 452 : carte postale à l'arrivée dans un monde.
  - [x] Étape 453 : les vrais modèles des décors, livrés par l'atelier 3D (4 kits, 34 pièces).
  - [x] Étape 454 : retouches vues sur les photos (glace plus lisible, lave plus douce, racines écartées).
  - [x] Étape 455 : Glacier (monde 2), un ennemi de moins par vague.
  - [x] Étape 456 : compteur de combo personnel (remis à zéro si touché, ou après 5 s sans dégâts directs).
  - [x] Étape 457 : chute dramatique des ennemis projetés (vrille, impact, rebond, mur).
  - [x] Étape 458 : 17 grands repères d'arrière-plan, différents d'une salle à l'autre.
  - [x] Étape 459 : images de vrais moments du jeu pendant les chargements.
  - [x] Étape 499 : les vrais modèles des repères des Ruines, de la Crypte (6 au lieu de 4) et du Volcan (atelier 3D).
  - [x] Étape 500 : les 18 images de chargement refaites avec ces nouveaux décors (jamais l'Horlogerie ni le Cirque).
  - [x] Étape 501 : dégâts de tous les sorts du héros doublés, à tous les niveaux.
  - [x] Étape 505 : les vrais modèles des 4 repères du Glacier (atelier 3D, 2e commande de `docs/MODELES_DECORS.md`).
  - [x] Étape 460 : l'Horlogerie, un monde à part (décor, ambiance, salles ; visite depuis la salle d'essai).
  - [x] Étape 461 : sa règle, le sol bouge (tapis roulants, grande roue, inversés par la foudre).
  - [x] Étape 462 : les automates à ressort (Soldat à clé, Garde de cuivre, Arbalétrier).
  - [x] Étape 463 : le Remonteur et le Coucou.
  - [x] Étape 464 : le Cirque des cauchemars, un monde à part (décor, ambiance, salles).
  - [x] Étape 465 : sa règle, les projecteurs (+ 30 % de dégâts dans la lumière, pour tous).
  - [x] Étape 466 : Illusionniste, Échassier, Lanceur de couteaux.
  - [x] Étape 467 : Imitateur et Acrobates.
  - [x] Étape 468 : la Tempête de fuego de l'atelier 3D (le cyclone de lave et le sol fendu).
  - [x] Étape 469 : le rayon du Blaster de l'atelier 3D (le rayon torsadé).
  - [x] Étape 470 : le foudroiement de Kirin de l'atelier 3D (le pilier du ciel).
  - [x] Étape 471 : 14 salles parfaites → l'Horlogerie après le boss du monde en cours, puis le Cirque.
  - [x] Étape 472 : portes et murs de l'Horlogerie et du Cirque (atelier 3D, 1re livraison).
  - [x] Étape 473 : le Cirque vaincu, « Partie terminée ».
  - [x] Étape 474 : 3 images de chargement refaites avec les nouveaux effets.
  - [ ] Le reste des modèles 3D de ces deux mondes : autres décors (`docs/MODELES_DECORS.md` 3e commande) et les
    projectiles (`docs/MODELES_ENNEMIS.md`).
  - [x] Étape 475 : le Marché noir, boss du Cirque des cauchemars.
  - [x] Étape 476 : les projecteurs suivent une Vedette tirée au sort toutes les 30 s ; la colère du Marché noir.
  - [x] Étape 477 : le Marché noir seulement au Cirque (duel retiré), 12 000 PV, break à 3000, foudroiement de 300 dégâts.
  - [x] Étape 478 : le Marché noir lance Kirin après 7 actions (4 avant).
  - [x] Étape 479 : 5 nouvelles tenues et les 4 personnages du hub en 3D (modèles de l'atelier).
  - [x] Étape 480 : Soldat à clé, Garde de cuivre, Remonteur et Coucou aux modèles de l'atelier.
  - [x] Étape 481 : le Planétaire remplace l'Arbalétrier (bouclier magique, étoile qui suit, bouclier donné à un allié).
  - [x] Étape 482 : Illusionniste, Échassier, Imitateur, Lanceuse de couteaux et Acrobates aux modèles de l'atelier.
  - [x] Étape 483 : le Diable en boîte, un ennemi du Cirque qui bloque.
  - [x] Étape 484 : le héros touché (bords rouges du côté du coup, étincelles, tremblement).
  - [x] Étape 485 : les chiffres de dégâts éclatent (idée 5).
  - [x] Étape 486 : corps élastiques, le héros et les ennemis (idée 6).
  - [x] Étape 487 : le coup final en noir et blanc (idée 11).
  - [x] Étape 488 : montée de niveau éclatante, l'onde repousse les ennemis (idée 13).
  - [x] Étape 489 : boutons et cartes élastiques, la carte choisie vole vers le héros (idée 16).
  - [x] Étape 490 : barre de vie vivante, l'écran bat sous 25 % de vie (idée 17).
  - [x] Étape 491 : écran discret, l'or et l'Essence seulement quand ils changent.
  - [x] Étape 492 : le personnage qui parle, en 3D et animé, à côté de son texte.
  - [x] Étape 493 : un pan de verre traverse l'écran entre deux salles (idée 18).
  - [x] Étape 494 : le style « Verre » (noir fumé, liseré d'or) sur toute l'interface.
  - [x] Étape 495 : l'écriture choisie, titres « Rempart » et textes « Piazzolla ».
  - [x] Étape 496 : les décors complets de l'Horlogerie (21 pièces) et du Cirque (24 pièces), faits par l'atelier 3D.
  - [x] Étape 497 : les projectiles de ces deux mondes (rouage, carte, balle, couteaux), faits par l'atelier 3D.
  - [x] Étape 498 : plus d'objet du décor qu'on prend pour un tir d'ennemi au milieu du sol.
  - [x] Le boss de l'Horlogerie inventé avec la personne : « Le Banquier du temps » (combat validé, modèles commandés à l'atelier 3D).
  - [x] Étape 502 : le Banquier du temps, son bouclier-banque et son contre parfait (corps provisoire en formes simples).
  - [x] Étape 503 : ses attaques (porte, canne, pièces d'or, midi, Grande aiguille et son abri) et sa colère (pluie de pièces).
  - [x] Étape 504 : sa place dans l'Horlogerie et dans la salle d'essai, un essai automatique de chaque règle.
  - [x] Boss de l'Horlogerie : une nouvelle forme choisie sur 4 créatures, la **Veuve de minuit** (elle remplace le Banquier du temps).
  - [x] Étape 506 : son corps (montre-araignée, 12 pattes qui marchent toutes seules) et le cadran de son dos, au cœur du combat.
  - [x] Étape 507 : ses attaques (patte de l'heure, ronde des heures, rouages, minuit, Grande aiguille) et sa colère (le plafond).
  - [x] Étape 508 : son entrée (l'horloge du mur), un essai automatique de chaque règle, la commande pour l'atelier 3D.
  - [x] Étape 516 : son vrai modèle, fait par l'atelier 3D (10 morceaux ; il remplace le corps provisoire).
  - [ ] D'autres boss pour le Cirque (à inventer avec la personne). Les mini-boss des deux mondes : mis de côté pour le peaufinage (24/12/2026).
  - [x] Étape 509 : un nouveau monde en construction, **l'Échiquier** (arène en ruine, sol en échiquier cassé, 8 salles), à visiter depuis la salle d'essai.
  - [x] Étape 515 : son décor définitif, 39 pièces faites par l'atelier 3D (elles remplacent celles du jeu).
  - [x] Étape 510 : sa règle, « chacun son tour ».
  - [x] Étapes 511 à 514 : ses six ennemis (Pion, Tour, Augure, Destrier, Impératrice, César).
  - [x] Étape 525 : leurs vrais modèles, faits par l'atelier 3D.
  - [x] Étape 526 : son 1er boss, **les Deux Mains** (modèle de l'atelier 3D ; pièces géantes, pouces, plateau qui penche).
  - [x] Étape 527 : son 2e boss, **Gambit, la boîte affamée** (modèle de l'atelier 3D ; gueule, langue, pions crachés, le livre).
  - [x] Étape 528 : sa place dans la partie : le 3e monde est la Crypte ou l'Échiquier, au hasard.
  - [ ] Leur difficulté (à régler en jouant) et la coop.
  - [x] Étapes 529 à 534 : 2e lot du 24/12/2026 : épée (Coup de grâce, harpon, vrille ; Fente et Retraite retirées), Résurgence (eau visible, pendant un
    combo), tapis de la Loterie, niveaux de sort jamais sautés, Fouet de l'Osa niv. 2 et 3, appui long chez le maître d'armes, Toupie céleste.
  - [x] Étapes 535 et 536 : le ruban d'eau du Typhon mystique, et le dragon d'eau du Typhon mystique 3.
  - [x] Étapes 537 à 540 (livraison de l'atelier 3D) : course et bond du Loup-garou, sol « les eaux mortes » de la Crypte, Onde tranchante aux couleurs
    des éléments, animations des 7 coups d'épée.
  - [x] Étape 541 : la scène des combinaisons élémentaires (Kirin, Plasma, Supersub, Typhon, Tempête de fuego, The Lover, The Loved).
  - [x] Étapes 542 à 545 : l'image coupée sur iPhone : mémoire graphique mesurée puis réduite, panneau en français, toujours la bonne version du jeu,
    progression enregistrée à chaque salle.
  - [x] Étape 546 : la vraie animation du Foo fighter (atelier 3D).
  - [x] Étape 547 : épée (Saut en vrille, Harpon, Traversée refaite, Coup de grâce qui aboutit toujours) et PV des boss du 1er monde.
  - [x] Étape 548 : la Jarre des Danaïdes (objet d'eau) et le nouveau prérequis de Kirin 2.
  - [x] Étape 549 : la salle « Repos des Danaïdes ».
  - [x] Étape 550 : l'image coupée sur iPhone : les silhouettes ne relisent plus la puce graphique, rapport à copier après une coupure.
  - [x] Étape 551 : réglages (Fend-terre 62 et tout autour du héros, Toupie céleste à 9 m, mini-boss −30 % de PV, Kirin × 2).
  - [x] Étape 552 : objet neutre « Cendre de grâce ».
  - [x] Étape 553 : le Repos des Danaïdes juste avant chaque boss de monde.
  - [x] Étape 554 : Taijutsu, 3 coups (Poing éclair, Dragon levant, Bicyclette).
  - [x] Étape 555 : Taijutsu, spéciale « Lotus » ; commande des animations et des effets (`docs/ANIMATIONS_TAIJUTSU_2.md`).
  - [x] Étape 556 : l'image coupée sur iPhone : la liste des matières préparées ne grossit plus, moitié moins de programmes, plus de double dessin.
  - [x] Étape 557 : Taijutsu, les 5 animations livrées par l'atelier 3D.
  - [x] Étape 558 : Taijutsu, les 4 effets de l'atelier (éclat du poing, dragon, tourbillon et fleur du Lotus).
  - [x] Étape 559 : un ennemi mis en l'air monte pour de vrai (1 m par coup) et finit à terre ; Fend-terre fait tomber.
  - [x] Étape 560 : réglages des armes (traces bleues, Lotus 115, Coup de grâce 160, 3 coups retirés, nouvel ordre, Poing-canon qui explose).
  - [x] Étape 561 : grands éclairs bleus autour du héros pendant l'état Plasma.
- [x] **Étapes 563 à 566 (25/12/2026)** : Shuriken explosif en deux temps (repousse, puis ramène) ; Lune revenante, Kunai perforant, Double jab éclair
  et Ricochet retirés ; nouveau coup du Taijutsu, **Rush** ; commande d'animations `docs/ANIMATIONS_JET_RUSH.md`.
- [x] **Étape 562 : réglages du 25/12/2026** (titre du Super bingo qui ne reste plus figé, Blaster +50 %, Retourné acrobatique à 6 m, Poing-canon à
  7 m), et banc d'essai des enchaînements de coups.
- [x] **Étapes 567 et 568 (25/12/2026)** : les 4 animations livrées par l'atelier 3D (double lancer, course et coup de pied de Rush, nouveau
  Poing-canon) ; les idées de nouveaux combos sont **abandonnées** (décision de la personne, `docs/IDEES_COUPS.md` ne garde que les mesures).
- [x] **Étapes 569 à 573 (25/12/2026)** : réglages (Poursuite lunaire, explosions du jet à 40, Rush à 40, Foo fighter immobile et protégé), objet
  **Tambour de Raijin**, Rouquine (carré du temps restant, sphères rouges), nouveau coup **Charge du tigre** (`docs/ANIMATIONS_TIGRE.md`) et
  **barre de break** des boss.
- [x] **Étape 574 (25/12/2026)** : le geste de la Charge du tigre et son tigre bleu qui rugit, livrés par l'atelier 3D.
- [x] **Étapes 575 à 583 (28/12/2026)** : scènes des combinaisons qui se voient en partie ; ordre des mondes et passages secrets (boss du 2e monde en
  moins de 90 s, 10 salles parfaites) ; boss plus solides, break plus court ; 2 objets et les objets rares ; Embrasement, Surcharge, Tempête de fuego,
  Résurgence ; Envol refait ; Âme sœur, The Lover, The Loved ; Meurtre de corbeaux, Ten-Chi-Jin ; trois grandes attaques et trois actes pour M le Maudit.
- [ ] **Le Lac noir** : le 4e monde quand le Cirque est le 3e (étape 576 ; idées et choix à faire : `docs/IDEES_MONDES.md`).
- [x] **Étapes 585 à 588 (28/12/2026)** : nouveau menu du maître d'armes : un seul écran, étiquettes d'effet, 6 sets à enregistrer, appui long = le
  héros joue le coup en 3D (choix de la personne : `docs/IDEES_MENU_ARMES.md`).
- [x] **Étape 589 (28/12/2026)** : maître d'armes, un cadre d'or « Combo » autour des 3 coups et des flèches pour leur ordre.
- [x] **Étapes 590 à 594 (28/12/2026)** : effets réparés de l'atelier ; Talon d'Achille, Enclume rare, Coup de grâce seulement à terre ; ennemis
  protégés que rien ne fait tomber ; pylônes, traits de runes et court-circuit de l'Écho des Ruines (commande : `docs/MODELES_ECHO_RUINES.md`) ;
  **énergie** du héros et léthargie.
- [x] **Étapes 595 à 600 (28/12/2026)** : les huit livraisons de l'atelier 3D : une porte par boss, zones au sol en trait de lumière, feux,
  Aspiration, Surcharge, lunes du Taijutsu, cœur de The Loved, coups imprégnés d'un élément, malus visibles sur les ennemis, gestes et modèles des
  corbeaux et du Ten-Chi-Jin, faux de M le Maudit, loups du Glacier ; Cendre de grâce et La buveuse doublées.
- [x] **Étapes 601 et 602 (28/12/2026)** : les pylônes, les runes, le court-circuit et le geste de l'Écho des Ruines ; le nouveau sol du Glacier, « la tanière »
  (atelier 3D).
- [x] **Étape 603 (28/12/2026)** : le sillage des coups élémentaires dès la première carte de combo d'un élément.
- [x] **Étapes 604 à 607 (28/12/2026)** : trace jaune derrière l'énergie dépensée ; chaque coup d'arme coûte ses dégâts en énergie ; environ 60 % des
  sortes d'ennemis dans les 4 premières salles d'un monde ; une scène par combinaison et par salle quand le héros en a plusieurs.
- [x] **Étape 608 (29/12/2026)** : les spéciales coûtent la moitié de leurs dégâts en énergie ; les sorts ne coûtent plus rien.
- [x] **Étapes 609 à 611 (29/12/2026)** : léthargie de 4 s ; coups du combo et attaque chargée à la moitié de leurs dégâts ; Coup de grâce
  remboursé s'il achève sa cible ; objet de foudre « Pile de Volta » (+100 d'énergie maximum).
- [x] **Étapes 612 à 619 (30/12/2026)** : esquive parfaite ; répit de 0,5 s après un coup ; Poursuite lunaire qui rend l'énergie ; cartes précieuses des objets
  rares ; feu au sol à la forme de chaque zone ; malus qui grandissent avec les charges ; Embrasement 3 ; M le Maudit ; place du Shopper avant le boss.
- [x] **Étapes 620 à 630 (30/12/2026)** : parure de toutes les cartes, cartes rares encore plus précieuses ; la flaque de Résurgence mord ; Rafale plantée au
  sol et de plus en plus forte ; bouclier du Coucou ; Onde tranchante ; Écho des Ruines ; Vigueur ; croix rouge du Voyageur ; une vraie scène par combinaison ;
  mémoire du jeu réservée au lancement (page qui se relançait).
- [x] **Étape 631 (30/12/2026)** : la page que l'iPhone fermait : le Lexique écrit seulement quand on l'ouvre, notre propre moteur pour le web, les modèles des anciens
  mondes lâchés ; règles et essais dans `CLAUDE.md` (« Mémoire du jeu sur le téléphone »).
- [x] **Étapes 632 et 633 (30/12/2026)** : livraisons de l'atelier : la flaque qui mord (Résurgence) et le héros projeté (debout ou roulé au sol, poussière).
- [x] **Étape 634 (30/12/2026)** : stabilité (4 tours des 7 mondes sans fuite) et mémoire : Lexique écrit au fil de la lecture, menus vidés quand on les ferme, un
  seul dessin par emoji, lettres rendues entre deux lieux, réserve de la physique, pages des grandes lettres. Ce qui reste possible : `docs/PEAUFINAGE.md`.
- [x] **Étape 635 (30/12/2026)** : travailler plus vite : consignes en fiches, page « Où on en est », vérifications en parallèle, une seule commande, carte du jeu.
- [x] **Étape 636 (30/12/2026)** : la Valseuse de givre s'enferme dans un cercle de glace tous les 30 % de vie perdus ; vaincre ses 4 danseuses miniatures le brise.
- [x] **Étape 637 (31/12/2026)** : le soin se voit sur le héros (source verte, anneaux, croix) et sur sa barre de vie (la part gagnée s'allume en vert).
- [x] **Étape 638 (31/12/2026)** : le Vampire a son modèle 3D (« la bête »), une nuée de 18 chauves-souris en 7 dessins, et une ombre quand il est intangible.
- [x] **Étape 639 (31/12/2026)** : le Parieur a son modèle 3D (« l'as sur son dé géant ») : ses cartes sortent de son éventail pendant la partie.
- [x] **Étape 640 (31/12/2026)** : le Shopper a son modèle 3D (« le manteau-boutique », safran) : il salue, remercie, ou sourit quand même.
- [x] **Étape 641 (31/12/2026)** : la Ronde de glace de la Valseuse a ses modèles 3D : danseuses-toupies, rempart en vague figée, geste d'automate.
- [x] **Étape 642 (31/12/2026)** : quand le Parieur gagne, on voit sa carte sortir de son éventail pendant 1,5 s avant le combat.
- [x] **Étape 643 (31/12/2026)** : la nuée du Vampire passe à travers le héros au lieu de le traîner jusqu'au mur.
- [x] **Étape 644 (31/12/2026)** : les miroirs de la Valseuse ont leur modèle 3D (« l'éclat hanté ») : ils s'illuminent, se fendent à chaque coup, puis éclatent.
- [ ] **Deux salles d'événement de plus** (demande du 28/12/2026) : idées dans `docs/IDEES_SALLES.md`, la personne choisit.
- [ ] **Deux demandes que la personne est en train d'écrire** (28/12/2026) : un **objet actif** (« toutes les 25 secondes », « au-dessus de 100 PV ») et un
  changement pour **Buddy**. Attendre la suite avant de commencer.
  - [x] Étape 517 : l'expérience à la fin de la salle, ralenti final de 1 s, dégâts à la couleur de l'élément, réglages (Aimant brutal, Pied volant, Ruée d'orage...).
  - [x] Étape 524 : le Coup de grâce se recharge en 2 s.
  - [x] Étape 518 : trois objets (Dernière étincelle, La buveuse, Sillage d'écume) et l'Essence de poursuite refaite.
  - [x] Étape 519 : la Loterie devient un spectacle (rideaux, projecteurs, roue dorée).
  - [x] Étape 520 : l'épée refaite (6 nouveaux coups, spéciale Coup de grâce) ; un ennemi étourdi tombe à terre.
  - [x] Étape 521 : le Foo fighter (à la place de la Prise de lutte).
  - [x] Étape 522 : Résurgence, le héros se change en flaque d'eau.
  - [ ] Les 8 animations commandées à l'atelier 3D (`docs/ANIMATIONS_EPEE.md`) : le jeu les prendra tout seul.
  - [ ] Les autres idées de `docs/IDEES_GRAPHIQUES.md` : la personne choisit.
  - [x] Réglages du 05/12/2026 (étape 203) : bouton Pause en haut à droite pendant les choix, Fureur du
    loup-garou divisée par 2, Bourrasque × 2 dégâts, Roulade tempête 1,5 fois plus loin.
  - [x] Aquafulgur réduit à Kirin (orbes noires et plus grosses, proposé seul) et Kirin 2 (les éclairs
    passent par une orbe, puis vers l'ennemi le plus proche) (étape 204).
  - [x] Objet vent Voile du zéphyr : invulnérabilité de la roulade +50 % (étape 205).
  - [x] Collectionneuse rangée en onglets (Armes, Sorts, Objets) et sous-onglets par élément (étape 206).
  - [x] Collectionneuse : onglet « À acheter », Voile du zéphyr et Larme d'ondine à débloquer (étape 207).
  - [x] Dégâts de tous les sorts doublés (étape 208).
  - [x] Surcharge : zone des coups de l'arme 2 fois plus grande, illuminée de petits éclairs (étape 209).
  - [x] 2 salles de plus dans chaque monde : Ruines 8, Glacier 11, Crypte 11 (étape 212).
  - [x] Loterie : 3 nouveaux lots, Super bingo, Choix supplémentaire, Carte de fidélité (étape 213).
  - [x] Maître d'armes : choix de l'attaque spéciale ; nouvelle spéciale de l'épée, la Potion (étape 214).
  - [x] Cartes d'élément de la spéciale adaptées à la Potion : 7 potions élémentaires (étape 215).
  - [ ] Un 2e niveau pour chaque Potion élémentaire (mis de côté le 06/12/2026 : propositions dans PEAUFINAGE.md).
  - [x] Potion : recharge en 50 coups (au lieu de 25). Kirin refait : les orbes d'eau forment un nuage noir
    (pluie qui soigne dès 10 orbes, foudroiements de 200 dégâts à 15, 20, 25, 30, 35 orbes, puis il se
    dissipe ; 30 s d'attente) ; Kirin 2 = nuage de 45 orbes, 300 dégâts, pluie de 10 PV/s (étape 216).
  - [x] Loups des glaces moins pressés : 1,6 s de récupération après le bond au lieu de 0,6 s (étape 217).
  - [x] Image de l'écran « Chargement… » (étape 459 : 9 scènes du jeu).
  - [x] Réglages : Kirin 2 = nuage de 50 orbes ; Maîtrise élémentaire 3 fois au plus ; Cadence après 3 Agilité,
    Élan après 5, Épée de Damoclès après 7 Puissance ; Baguette vorace 10 % ; Lame ardente refaite (Bouclier de
    feu 3 s tous les 6 coups) (étape 218).
  - [x] Élément neutre (ancienne carte « Général », avec son niveau) et sort neutre Fouet de l'Osa (étape 219).
  - [x] Buddy : allié mini-chevalier de l'élément neutre (niveau 7), qui évolue aux niveaux neutres 14 et 21 (étape 220).
- Identité : nom définitif, logo, icône.
- **C'est fini quand** une personne qui découvre le jeu le trouve beau et agréable à manipuler.

## Jalon 6 bis : Coop en ligne (jusqu'à 3 joueurs, décidé le 07/12/2026 : voir DESIGN.md)
- [x] Premier essai : relais sur le PC B (jeu sans écran en serveur WebSocket + Cloudflare Tunnel), section
  « Coop (essai) » du menu Pause, les héros des autres joueurs visibles dans le hub (étape 302).
- [x] Partir ensemble : l'hôte (1er connecté) lance la partie et choisit les portes, tout le monde le suit,
  avec la même graine de hasard (mêmes salles) ; on se voit dans la salle (étape 303).
- [x] Mêmes ennemis pour tous : le serveur les calcule (doublures `JoueurDistant` des joueurs), les
  téléphones montrent des pantins (`EnnemiDistant`) ; fin de salle décidée par le serveur (étape 304).
- [x] Les coups des joueurs touchent les ennemis du serveur (étape 305).
- [x] Partie complète à plusieurs (étape 306) : coups des ennemis renvoyés au téléphone, à terre / relevé,
  défaite d'équipe, expérience et or partagés, zones d'attaque et tirs ennemis visibles, difficulté
  selon le nombre de joueurs.
- [x] Pause partagée (les ennemis s'arrêtent), M le Maudit, ondes de choc et effets de M recréés sur les
  téléphones, gestes d'attaque des pantins (étape 307).
- [x] Tous les bonus du joueur marchent sur les ennemis du serveur : les pantins deviennent de vrais ennemis
  « miroirs » sur chaque téléphone (étape 308).
- [x] Aspiration, attraction du Tourbillon de vent et collisions (Vent arrière, Œil du cyclone) en coop
  (étape 309).
- [x] Après le 1er vrai test : version vérifiée à la connexion, pause qui fige tout le monde, ennemis qui
  visent le joueur le plus proche, gestes et modèle des autres joueurs (étape 310).
- [x] Trésor de Midas sans rien à proposer : vraie raison + Essence, comme le coffre normal (étape 311).
- [x] Sorts des alliés visibles (geste, projectiles, effets), message de pause centré, alerte et journal si un
  téléphone n'a pas la même salle que le serveur (étape 312).
- [x] Souffle de Bourrasque et auras des alliés visibles ; filet de sécurité du serveur pour les ennemis hors
  de la salle (étape 313).
- [x] Bug des ennemis « dehors et invincibles » trouvé et corrigé : les doublures des joueurs déclenchaient
  les portails du serveur (étape 314).
- [x] Le Volcan de Noé en coop : frappes, météores, rochers, fissures, explosions (étape 315).
- [x] Statuts des ennemis communs à tous les joueurs, dégâts des malus comptés une fois (étape 316).
- [x] Seconde phase du Roi des cendres en coop (bouclier, marée de lave, geysers) ; comportements en plus des
  boss coupés sur les miroirs (étape 317).
- [x] Partie complète avec deux robots « réalistes » (marche, coffres, personnages, portails, pause, relève) ;
  correctifs : invocations posées sur le sol, expérience de la loterie partagée (étape 318).
- [x] Après le 3e essai : niveaux gardés à terre, pas de pause pour les coffres et personnages une fois la
  salle finie, portails qui attendent tout le monde (étape 319).
- [x] Deux serveurs (officiel = version de Noé, mis à jour tout seul ; essai = copie de Nicolas) et version
  vérifiée avec le numéro de mise à jour (étape 320).
- [x] Connexion au serveur perdue en pleine partie : on continue seul, normalement (étape 321).
- [x] Ce que crée chaque joueur se voit chez les autres (Buddy, orbes communes, reflets des effets, éclairs) ;
  Bourrasque et Aspiration sur les vrais tirs ennemis ; Fouet de l'Osa pour les coéquipiers (étape 322).
- [x] Parieur en coop : un pari pour l'équipe, mini-boss chez tous, trésors pour chacun ; correction : un
  dialogue ouvert bloquait l'envoi de la position du joueur (étape 324).
- [x] Découper `systemes/reseau/reseau.gd` en 4 étages, et code de la coop sans aucune remarque de gdlint (étape 323).
- [x] Petite barre de vie au-dessus des ennemis touchés ; plantage du 3e monde trouvé (chiffres de dégâts : une
  taille de police par montant = mémoire qui monte sans fin) et corrigé ; essai `--partie-auto` (étape 325).
- [x] Frère de sang : pacte de sang répétable (10 % des PV max, +5 % par pacte) au lieu de 3 améliorations offertes (étape 326).
- [x] Premiers modèles faits avec Blender (étape 327) : boule de feu et explosion (shader de feu), goutte du Torrent,
  orbe d'eau, nuage de Kirin (cornes, foudre bleue), élémentaires, Spectre, arbre de compétence du hub (décor).
- [x] Coups jamais obtenus secrets chez le maître d'armes (« ??? ») ; attaque animée du Spectre (étape 328).
- [ ] Le jeu accepte plusieurs héros (plus de « LE joueur » unique dans le code ; pauses, micro-pauses,
  HUD et caméra propres à chaque joueur), testé sur PC avec plusieurs fenêtres de Godot.
- [ ] Réseau : l'hôte calcule la partie, les autres envoient leurs gestes et reçoivent ce qui se passe.
- [ ] Règles de la coop : XP commune, or séparé, coffres à tour de rôle, boutiques individuelles, vote des
  portes, relever un coéquipier, difficulté selon le nombre de joueurs.
- [ ] Version web : serveur relais (WebSocket/WebRTC, adresse https), code de partie, hub commun.
- **C'est fini quand** Noé, David et Nicolas finissent une partie ensemble, chacun sur son iPhone.

## Jalon 6 ter : Arbre d'avancement (souhait de Noé du 09/12/2026, « à terme »)
Le joueur débloque le contenu du jeu (objets, améliorations, combinaisons) par un arbre d'avancement
permanent, visible dans le jeu, tiré de l'arborescence des cartes. Pistes, conseils et questions à trancher :
`docs/PEAUFINAGE.md` (partie « Essence et Collectionneuse »). À faire quand la liste du contenu sera à peu près
stable.
- [ ] Trancher les questions (ce qui est ouvert au départ, prérequis en partie gardés ou non, rôle de la
  Collectionneuse, coups des armes et tenues à part ou non, affichage sur téléphone).
- [ ] Les données de l'arbre (un nœud = contenus, prix, parents, exploit, place), en gardant les achats déjà faits.
- [ ] L'écran de l'arbre (téléphone debout) et son lieu dans le hub.
- **C'est fini quand** un nouveau joueur voit, dès sa 1re visite, ce qu'il peut débloquer ensuite et pourquoi.

## Jalon 7 : Optimisation et tests
- Performances sur téléphone (fluidité, batterie, chauffe), poids de l'application.
  - [x] Moins d'à-coups : les shaders déjà fabriqués sont gardés (gardien `GardeMateriaux`), et la carte
    de navigation d'un plan de salle n'est calculée qu'une fois (étape 210).
  - [x] Préchauffage à l'entrée d'un monde (écran « Chargement… ») et fondu au noir entre deux salles ;
    les sortes de matériaux vues sont notées pour être préparées dès la partie suivante (étape 211).
- Tests par d'autres joueurs : TestFlight (Apple), test fermé (Google Play).
- Accessibilité : taille du texte, éléments reconnaissables autrement que par la couleur.
- **C'est fini quand** le jeu tourne bien sur un téléphone moyen et que les testeurs n'ont plus de problème bloquant.

## Jalon 8 : Publication
- Comptes : Apple Developer (99 $ par an), Google Play Console (25 $ une fois).
- Fiches des stores : captures, description, classification d'âge, politique de confidentialité.
- App Store (iPhone, iPad, Mac), puis Google Play. Pour un nouveau compte personnel, Google demande
  aujourd'hui un test fermé avec une douzaine de testeurs pendant 14 jours avant la publication
  (règle à revérifier le moment venu).
- **C'est fini quand** le jeu est téléchargeable sur les stores.

---

## Architecture des synergies (aperçu)

Détaillée et discutée ensemble à l'étape 5. L'idée générale :
- **Tags** : de simples étiquettes posées sur les choses (« feu », « mouillé », « herbe », « inflammable »…).
- **Effets** : des fichiers de ressources (`.tres`). Un fichier = un effet (infliger des dégâts, poser un statut, créer une zone…).
- **Réactions** : des règles en données, du style « si une cible porte le tag A et reçoit B, alors déclencher C ».
- Ajouter une nouveauté = ajouter des fichiers de données (et parfois un petit script d'effet), sans toucher au reste.
