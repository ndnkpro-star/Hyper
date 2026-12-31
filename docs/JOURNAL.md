# Journal de bord

Une entrée par étape : ce qu'on a fait, et les notions apprises.

---

## Étape 1 : Installation et création du projet

**Ce qu'on a fait**
- Créé le projet Godot (`project.godot`) avec le moteur de rendu « Mobile », adapté aux
  iPhone, iPad et téléphones Android (il marche aussi sur Mac et PC).
- Créé une salle de test : un sol, une lumière, un ciel, une caméra inclinée et un cube qui tourne.
- Écrit le premier script : `niveaux/cube_tournant.gd` (un cube qui tourne, retiré à l'étape 2).

**Notions apprises**
- **Projet** : un dossier qui contient un fichier `project.godot`. Tous les chemins du projet
  commencent par `res://` (« ressources »), qui désigne ce dossier.
- **Nœud** : la brique de base de Godot. Chaque nœud sait faire une chose
  (`Camera3D` filme, `DirectionalLight3D` éclaire, `MeshInstance3D` affiche une forme…).
- **Scène** : un arbre de nœuds enregistré dans un fichier `.tscn`. Une scène peut en contenir
  d'autres : plus tard, le joueur et les ennemis seront des scènes placées dans la salle.
- **Script** : un fichier `.gd` (GDScript) attaché à un nœud pour lui donner un comportement.
  `extends` indique le type de nœud qu'il complète.
- **`_process(delta)`** : fonction appelée à chaque image ; `delta` est le temps écoulé depuis
  l'image précédente. Multiplier un mouvement par `delta` le rend indépendant de la vitesse de l'ordinateur.
- **`@export`** : rend une variable réglable dans l'Inspecteur, sans toucher au code.
- **Git** : chaque étape qui marche est enregistrée dans un « commit ». On peut toujours revenir
  à une version précédente, donc on peut expérimenter sans peur.

---

## Étape 2 : Un personnage qui se déplace dans une salle

**Ce qu'on a fait**
- Le joueur (`acteurs/joueur/`) : une capsule bleue avec un « nez » jaune qui montre où elle regarde.
  Elle se déplace au clavier ou à la manette et pivote vers sa direction de marche.
- La salle de test : quatre murs et trois piliers, pour tester les collisions.
- Une caméra fixe qui suit le joueur en douceur (`niveaux/commun/camera_suiveuse.gd`).
- Les contrôles : ZQSD (ou WASD sur un clavier QWERTY), les flèches, le stick gauche et la croix d'une manette.

**Notions apprises**
- **`CharacterBody3D`** : un corps physique pour personnage. C'est notre code qui fixe sa vitesse
  (`velocity`), et `move_and_slide()` le déplace en glissant le long des murs.
- **`StaticBody3D` + `CollisionShape3D`** : un objet immobile et solide (mur, sol, pilier).
  La forme visible (`MeshInstance3D`) et la forme de collision sont deux nœuds séparés.
- **`_physics_process(delta)`** : comme `_process`, mais appelée au rythme régulier de la physique
  (60 fois par seconde). On y met les mouvements.
- **Carte des contrôles (Input Map)** : on donne un nom à une action (`deplacement_gauche`) et on y
  associe des touches et des boutons. Le code ne connaît que le nom de l'action, donc changer une touche
  ne demande pas de toucher au code.
- **Instancier une scène** : le joueur est une scène à part (`joueur.tscn`) placée dans la salle.
  On pourra le placer dans n'importe quelle salle.
- **`lerp`** (interpolation) : avancer d'une fraction du chemin restant, pour un mouvement doux
  (caméra qui suit, personnage qui pivote).
- **Interpolation physique** (réglage du projet) : Godot lisse l'affichage entre deux pas de physique,
  ce qui évite les saccades sur les écrans rapides (120 ou 144 Hz).

---

## Étape 3 : L'épée et un ennemi

**Ce qu'on a fait**
- Le socle du combat (`systemes/combat/`) : une **attaque** (`attaque.gd`), une **arme** et son set
  d'attaques (`arme.gd`), le **coup** envoyé à une cible touchée (`coup.gd`), des **points de vie**
  (`points_de_vie.gd`) et l'affichage au sol de la zone touchée (`visuel_arc.gd`).
- L'épée (`donnees/armes/epee.tres`) : combo de 3 coups, attaque chargée, attaque spéciale.
- Le combat du joueur (`acteurs/joueur/combat_joueur.gd`).
- Un ennemi (`acteurs/ennemis/`) qui poursuit, prévient, frappe, et peut mourir.
- Un mannequin d'entraînement (`acteurs/mannequin/`) qui affiche le total des dégâts d'une série.
- Des chiffres de dégâts qui s'envolent (`interface/chiffre_degats.gd`).

**Notions apprises**
- **Ressource personnalisée** (`extends Resource` + `class_name`) : on invente notre propre type de
  données (Attaque, Arme), qu'on enregistre dans un fichier `.tres` et qu'on règle dans l'Inspecteur.
- **`class_name`** : donne un nom à un script pour que les autres puissent l'utiliser comme un type.
- **Machine à états** (`enum` + `match`) : un personnage est toujours dans un seul état
  (préparation, coup actif, récupération…), et des règles disent quand passer au suivant.
- **Composant** : un nœud réutilisable qui ajoute une capacité (`PointsDeVie` sert au joueur ET aux ennemis).
- **Signal** : un nœud annonce un évènement (« mort ») et d'autres s'y branchent avec `connect()`,
  sans que l'émetteur ait besoin de les connaître.
- **Groupes** : une étiquette posée sur des nœuds (« ennemis », « joueur ») pour les retrouver tous
  d'un coup avec `get_tree().get_nodes_in_group()`.
- **Tween** : faire varier une propriété en douceur dans le temps (le chiffre qui monte et s'efface).
- **Fonction `static`** : une fonction qu'on appelle sur la classe elle-même (`ChiffreDegats.afficher(...)`).
- **Lisibilité du combat** : chaque attaque a une préparation (on la voit venir), un moment actif
  (elle touche) et une récupération (on est vulnérable). C'est ce rythme qui rend un combat juste.

---

## Étape 4 : Vie, mort, hub et roulade

**Ce qu'on a fait**
- Un **hub** de départ (`niveaux/hub.tscn`) : le jeu démarre ici, avec le mannequin et un portail.
- Des **portails** (`niveaux/commun/portail.tscn`) : vers la partie, ou retour au hub.
- La salle de combat allume son portail de sortie quand tous les ennemis sont vaincus (`niveaux/commun/salle.gd`).
- Un **HUD** (`interface/hud.tscn`) : barre de vie, aide des commandes, écran « Tu es mort ».
- La **mort** du joueur : il s'effondre, les ennemis arrêtent de le viser, l'écran de mort apparaît.
- La **roulade** (`acteurs/joueur/roulade.gd`) : esquive avec invulnérabilité et temps de recharge.
- Le chef d'orchestre **`Jeu`** (`systemes/jeu.gd`) qui fait passer d'une scène à l'autre.

**Notions apprises**
- **Autoload** : un script chargé automatiquement au lancement, qui existe en permanence et
  qu'on appelle de partout par son nom (`Jeu.aller_au_hub()`). Réglage : Projet > Paramètres du projet > Globals.
- **Changer de scène** : `get_tree().change_scene_to_file(...)` remplace toute la scène actuelle.
- **Scène principale** : celle qui se lance avec F5 (Projet > Paramètres du projet > Application > Exécuter).
- **`Area3D`** : une zone qui détecte ce qui entre (signal `body_entered`), sans bloquer le passage.
- **Interface (Control)** : `ProgressBar` (barre), `Label` (texte), `Button` (bouton) ; les
  conteneurs (`CenterContainer`, `VBoxContainer`) rangent automatiquement leurs enfants.
- **Ancres** : elles accrochent un élément d'interface à un bord de l'écran (la barre en haut à gauche,
  l'aide en bas à gauche), quelle que soit la taille de l'écran.
- **Pause** : `get_tree().paused = true` arrête tout, sauf les nœuds réglés sur « Process > Mode : Always »
  (ici le HUD, pour que le bouton marche).
- **`await`** : attendre un évènement (la fin d'un minuteur) avant de continuer la fonction.
- **Focus** : l'élément d'interface qui reçoit le clavier ou la manette (Entrée / A valide le bouton).
- **Frames d'invulnérabilité** : pendant une esquive, les coups ne comptent pas. C'est un grand
  classique des jeux d'action, qui récompense le bon timing.

---

## Étape 5 : Éléments, expérience et bonus de niveau

**Ce qu'on a fait**
- Le socle des effets (`systemes/effets/`) : un **élément** pose un **statut** ; le composant
  **Statuts** les gère sur chaque ennemi (durée, dégâts dans le temps, cumuls, immobilisation).
- Deux éléments en données : le **feu** (brûlure) et la **foudre** (charges, étourdi à 5).
- L'**expérience** et les **niveaux** du joueur (`systemes/progression/experience.gd`).
- Les **bonus** : à chaque niveau, choisir 1 bonus parmi 3 pour imprégner une partie de l'arme.
- Le HUD affiche la jauge d'expérience et les éléments de l'arme.
- La salle de combat envoie les ennemis par **vagues**.

**Notions apprises**
- **Héritage** : `BonusElement extends Bonus`. La classe « fille » reprend tout ce qu'a la classe
  « mère » (nom, description, couleur) et remplace la fonction `appliquer()` par la sienne.
  Demain, `BonusSoin extends Bonus` pourra s'ajouter sans toucher au reste.
- **Données qui pointent vers d'autres données** : le bonus « Combo de foudre » pointe vers
  l'élément Foudre, qui pointe vers le statut « charge de foudre », qui pointe vers « Étourdi ».
  Changer la durée de l'étourdissement = modifier un seul fichier.
- **Dictionnaire** (`Dictionary`) : une liste rangée par « clé » (`{ tag -> statut actif }`).
- **Classe interne** : une petite classe déclarée dans un script (`StatutActif` dans `statuts.gd`).
- **Copier une ressource** : chaque joueur travaille sur une copie de l'épée (`arme.copier()`),
  sinon les bonus modifieraient le fichier d'origine pour toutes les parties suivantes.
- **Instancier par le code** : `scene_ennemi.instantiate()` fabrique un ennemi, `add_child()`
  le place dans la salle. Les `Marker3D` servent de repères invisibles.
- **`bind()`** : attacher une valeur à une fonction appelée plus tard (chaque carte sait quel
  bonus elle représente).
- **`set_deferred()`** : changer une valeur à la fin de l'image en cours, au bon moment.

---

## Étape 6 (jalon 2) : La boucle roguelike

**Ce qu'on a fait**
- Une scène **Partie** (`niveaux/partie.tscn`) qui garde le joueur, la caméra et le HUD, et change
  seulement le décor d'une salle à l'autre (`niveaux/partie.gd`).
- 5 **plans de salle** (`niveaux/salles/`) : 3 arènes, une salle de fontaine, l'arène du mini-boss.
- Des **types de salle** en données (`donnees/salles/`) : combat, combat difficile, fontaine, mini-boss.
- **2 portes au choix** après chaque salle, une **fontaine de soin**, un **mini-boss** et un écran de victoire.

**Notions apprises**
- **Garder ce qui doit durer, remplacer le reste** : au lieu de changer de scène à chaque salle (ce qui
  recréerait le joueur à zéro), la partie retire l'ancienne salle (`remove_child` + `queue_free`) et
  ajoute la nouvelle. Le joueur, lui, ne bouge pas de l'arbre de la scène.
- **Héritage de script et `super()`** : `Boss extends Ennemi` reprend tout le comportement de l'ennemi.
  Il remplace seulement `_choisir_attaque()`, et dans son `_physics_process()` il appelle `super(delta)`
  pour exécuter aussi la version de l'ennemi.
- **Fonction « à remplacer »** : l'ennemi de base prévoit `_choisir_attaque()` exprès pour que des
  ennemis plus complexes puissent changer ce choix sans réécrire le reste.
- **Hasard pondéré** : `RandomNumberGenerator.rand_weighted()` tire plus souvent ce qui a un poids élevé.
- **Repères (`Marker3D`)** : les plans de salle indiquent où arrive le joueur, où apparaissent les
  ennemis et où s'ouvrent les portes. Le code lit ces repères au lieu de coordonnées écrites en dur.
- **Exporter un nœud** (`@export var joueur: Joueur`) : on relie les nœuds entre eux dans l'Inspecteur.

---

## Étape 7 : Le tableau de statistiques

**Ce qu'on a fait**
- Un second autoload, **`Statistiques`** (`systemes/statistiques.gd`), qui compte tout pendant la partie.
- Les scripts du jeu lui signalent les évènements (coup porté, dégâts subis, brûlure, étourdissement…).
- Un écran de fin unique (mort ou victoire) qui affiche le tableau en deux colonnes.

**Notions apprises**
- **Collecter des informations venues de partout** : au lieu que chaque script garde ses propres
  compteurs, ils appellent tous `Statistiques.noter_...()`. Un seul endroit sait tout, facile à afficher.
- **Paramètre avec valeur par défaut** : `soigner(montant, depuis_fontaine = false)`. Si on ne précise
  rien, c'est `false` ; la fontaine, elle, passe `true`.
- **Construire une interface par le code** : `Label.new()`, `HBoxContainer.new()`, `add_child()`.
  Pratique quand le nombre de lignes change d'une partie à l'autre (éléments, bonus).
- **Formater des nombres** : `"%.1f s"` (un chiffre après la virgule), `"%02d"` (toujours 2 chiffres : 05).

---

## Étape 8 (jalon 3) : L'archer, les élémentaires et le vent

**Ce qu'on a fait**
- L'**archer** (`acteurs/ennemis/archer.gd`) et son **projectile** (`acteurs/projectiles/`).
- L'**élémentaire** (`elementaire.gd`) et ses deux variantes, feu et foudre.
- Le **vent** : un élément sans statut, qui ajoute du recul ; 3 nouveaux bonus (9 au total).
- Les **immunités** des ennemis, et des **statuts sur le joueur**.
- Les types de salle tirent leurs ennemis dans une **liste**.

**Notions apprises**
- **Scène héritée** : `elementaire_feu.tscn` reprend toute la scène `elementaire.tscn` et ne change
  qu'un réglage (l'élément). Créer un élémentaire de vent = un petit fichier de plus.
- **Fonctions « crochets »** : l'ennemi de base prévoit des fonctions faites pour être remplacées
  (`_poursuivre`, `_choisir_attaque`, `_debut_attaque_active`, `_toucher_les_cibles`). L'archer remplace
  celles qui le rendent différent ; tout le reste (statuts, mort, expérience…) est hérité.
- **Projectile** : une `Area3D` qu'on déplace soi-même à chaque pas de physique, et qui réagit à ce
  qu'elle rencontre (`body_entered`).
- **Tirage pondéré par répétition** : dans la liste des ennemis d'une salle, un ennemi présent 3 fois
  sort 3 fois plus souvent qu'un ennemi présent 1 fois.

---

## Étape 9 (jalon 3) : La maîtrise des armes et le maître d'armes

**Ce qu'on a fait**
- L'autoload **`Progression`** (`systemes/progression/progression.gd`) : utilisations de chaque arme,
  coups débloqués, combo choisi, le tout **sauvegardé** sur l'appareil.
- Les coups de l'épée en fichiers séparés (`donnees/armes/epee/`), et la liste des coups déblocables
  dans `epee.tres` (`CoupDeblocable` : un coup + le nombre d'utilisations nécessaires).
- Le **maître d'armes** (`acteurs/pnj/`) et son menu (`interface/menu_armes.tscn`).
- Une annonce à l'écran quand un coup se débloque, et une section « Arme » dans le tableau de fin.

**Notions apprises**
- **Sauvegarder** : `ConfigFile` écrit un petit fichier texte rangé en sections. `user://` est un
  dossier réservé au jeu sur l'appareil (il existe sur PC, Mac, iPhone et Android).
- **Progression permanente ou temporaire** : le niveau et les bonus repartent à zéro à chaque partie
  (dans le joueur), la maîtrise des armes est gardée (dans l'autoload `Progression` et la sauvegarde).
- **Identifier une donnée** : chaque coup est un fichier ; son chemin (`res://donnees/armes/epee/fente.tres`)
  sert d'identifiant dans la sauvegarde.
- **Interagir avec un PNJ** : une `Area3D` détecte le joueur à côté, une action « interagir » ouvre le menu.
- **Menus construits par le code** : on reconstruit les boutons après chaque changement, avec
  `call_deferred` pour ne pas supprimer un bouton pendant qu'il signale un clic.

---

## Étape 10 (jalon 3) : Sorts, objets, or, trésors et Shopper

**Ce qu'on a fait**
- Les **sorts** (`systemes/sorts/`, `donnees/sorts/`) et le **lanceur de sort** du joueur.
- Les **objets** (`systemes/objets/`, `donnees/objets/`) : 5 types d'objets, 7 objets.
- L'**or** lâché par les ennemis (`acteurs/effets/piece_or.gd`), le **Shopper**, la **salle au trésor**
  et son **coffre**.
- Un **point d'interaction** réutilisable (`acteurs/pnj/interaction.tscn`).
- L'onglet **Sorts** du maître d'armes, et le choix du sort de départ.

**Notions apprises**
- **Réutiliser plutôt que réécrire** : un sort est une `Attaque` (déjà capable de toucher en zone ou
  de tirer un projectile) + une recharge. La Bourrasque, c'est un coup d'épée géant avec du vent.
- **Les crochets des objets** : la classe `Objet` prévoit des moments (`modifier_coup`,
  `quand_ennemi_vaincu`, `pendant_roulade`...). Le joueur prévient tous ses objets à ces moments ;
  chaque objet ne réagit qu'à ceux qui le concernent. Un nouvel effet = une petite classe fille.
- **Une fonction qui sert à plusieurs écrans** : l'écran de choix du HUD sert aux niveaux, aux
  trésors et à la boutique, avec une variable « mode » (`enum ModeChoix`) pour les différences.
- **Fonction « anonyme » (lambda)** : `func() -> void: action.call_deferred()` est une petite fonction
  sans nom, écrite directement là où on en a besoin.

---

## Étape 11 (jalon 3) : La salle d'essai

**Ce qu'on a fait**
- Une **salle d'essai** (`niveaux/bac_a_sable.tscn`) reliée au hub, avec trois mannequins.
- Un **pupitre** et son menu d'outils (`interface/menu_outils.gd`) : ennemis, bonus, sorts, objets,
  soin, invincibilité, niveau, or, réinitialisation.

**Notions apprises**
- **Construire un menu à partir des données** : le pupitre lit les catalogues (ennemis, bonus,
  trésors). Un nouvel ennemi, sort ou objet ajouté à ces listes apparaît tout seul dans le menu.
- **Connexion de signal dans une scène** : `[connection signal="interagi" from="Pupitre/Interaction"
  to="MenuOutils" method="ouvrir"]` relie deux nœuds sans écrire de code (onglet Nœud > Signaux).
- **Recharger une scène** : `get_tree().reload_current_scene()` remet tout à zéro.

---

## Étape 12 (jalon 4) : La version web automatique

**Ce qu'on a fait**
- Un **préréglage d'export « Web »** (`export_presets.cfg`).
- Un **workflow GitHub Actions** (`.github/workflows/version_web.yml`) qui exporte le jeu et le publie
  sur **GitHub Pages** à chaque mise à jour.
- La version web utilise le moteur de rendu « Compatibility » (réglage `rendering_method.web`).

**Notions apprises**
- **Exporter** : transformer le projet Godot en jeu autonome (ici une page web : `index.html`,
  `index.wasm`, `index.pck`…). Les « modèles d'export » sont les moteurs déjà compilés pour chaque plateforme.
- **Intégration continue (CI)** : GitHub peut exécuter des tâches automatiquement à chaque envoi de code,
  sur ses propres machines. Ici : lancer Godot sans écran (`--headless`), exporter, publier.
- **Réglage par plateforme** : `renderer/rendering_method.web` ne s'applique qu'à la version web
  (les navigateurs ne savent faire que le rendu « Compatibility »).
- **Pourquoi pas d'application iPhone ?** Construire une application iOS exige un Mac (Xcode).
  La version web permet de tester le tactile sur l'iPhone en attendant.

---

## Étape 13 (jalon 4) : Les commandes tactiles et l'écran vertical

**Ce qu'on a fait**
- Des **commandes tactiles** (`interface/commandes_tactiles.gd`, dans le HUD) :
  - un joystick flottant ;
  - les boutons Attaque, Spéciale, Roulade, Sort et Interagir ;
  - un bouton Pause.
- Un autoload **Ecran** (`systemes/ecran.gd`) qui détecte :
  - le mode tactile ;
  - l'orientation (portrait ou paysage) ;
  - et règle la taille de l'interface.
- L'interface s'adapte aux écrans étroits :
  - vie, expérience et or agrandis ;
  - cartes de bonus et tableau de fin empilés ;
  - menus moins larges et qui défilent ;
  - caméra « portrait ».
- Un **menu Pause** avec une première option, l'**aide à la visée**, sauvegardée par l'autoload
  **Options** (`systemes/options.gd`, fichier `user://options.cfg`).

**Notions apprises**
- **Toucher l'écran** : chaque doigt envoie `InputEventScreenTouch` (posé, levé) et
  `InputEventScreenDrag` (il glisse). Chaque doigt a un numéro (`index`) : on sait ainsi quel doigt
  tient le joystick et quel doigt appuie sur un bouton, même avec deux doigts à la fois.
- **Appuyer sur une action par le code** : `Input.action_press("attaque")` fait comme si on appuyait
  sur la touche. Le reste du jeu (combat, roulade…) ne voit aucune différence avec le clavier.
  `Input.action_press("deplacement_droite", 0.5)` : un appui « à moitié », pour marcher doucement.
- **Faux clics** : Godot transforme chaque toucher en clic de souris (pour les boutons des menus).
  Ils viennent de l'« appareil » n° -1 ; dans la liste des actions (Input Map), les clics de souris
  sont réglés sur l'appareil 0 (la vraie souris) pour que toucher l'écran ne fasse pas attaquer.
- **Dessiner soi-même** : `_draw()` avec `draw_circle()`, `draw_arc()`, `draw_string()`,
  `draw_colored_polygon()` (le « camembert » de recharge du sort). `queue_redraw()` redessine.
- **Taille de l'interface** : `content_scale_size` est la taille d'écran que « voit » l'interface ;
  Godot agrandit le tout pour remplir la vraie fenêtre. Plus elle est petite, plus tout paraît grand.
- **Ancres et décalages** (`set_anchor_and_offset`) : placer un élément par rapport aux bords de l'écran,
  quelle que soit sa taille.
- **Conteneurs qui s'adaptent** : un `BoxContainer` peut passer de « en ligne » à « en colonne »
  (`vertical = true`) ; un `ScrollContainer` fait défiler ce qui est trop grand.
- **Caméra** : `keep_aspect` choisit si l'angle de vue (`fov`) règle la hauteur ou la largeur de l'image.

---

## Étape 13 bis : Retours du premier test sur iPhone

**Ce qu'on a fait**
- Les cartes de choix affichent leur **catégorie** (SORT, OBJET, ÉLÉMENT).
- Correction : le personnage pouvait **partir tout seul dans une direction** après un portail.
- En changeant de salle, une roulade ou une attaque commencée avant la porte s'arrête net.

**Notions apprises**
- **`_exit_tree()`** : appelée quand un nœud quitte le jeu (par exemple quand on change de scène).
  Les appuis faits par le code avec `Input.action_press()` ne s'effacent pas tout seuls : les commandes
  tactiles les relâchent donc en partant. Sinon, la direction tenue en franchissant un portail restait
  « appuyée » dans la scène suivante.
- **Remplacer une fonction dans une classe fille** : `Bonus.categorie()` renvoie « Bonus » ;
  `BonusSort`, `Objet` et `BonusElement` la remplacent par « Sort », « Objet », « Élément ».
  Le HUD appelle `bonus.categorie()` sans savoir de quelle sorte de bonus il s'agit.

---

## Étape 14 (jalon 3) : La deuxième arme, l'arme de jet

**Ce qu'on a fait**
- L'**arme de jet** (`donnees/armes/jet.tres`), une arme à distance :
  - combo : 2 shurikens, 3 kunai, puis un shuriken géant qui traverse les ennemis ;
  - attaque chargée : un kunai explosif ;
  - attaque spéciale : un piège à kunai posé au sol ;
  - 4 coups à débloquer.
- Le **choix de l'arme** chez le maître d'armes (« Partir avec : … »), sauvegardé.
- Des attaques plus riches, sans code propre à l'arme de jet :
  - plusieurs projectiles en éventail ;
  - projectiles qui traversent les cibles ;
  - objet posé au sol.
  Une prochaine arme pourra s'en servir avec de simples fichiers de données.

**Notions apprises**
- **Hériter d'une classe et remplacer ses fonctions** : `Piege extends Projectile`. Le piège reprend
  tout du projectile (explosion, fabrication des coups) et remplace seulement `_physics_process()`
  (il ne vole pas) et `_quand_un_corps_entre()` (il ignore les murs). `super()` appelle la version
  de la classe mère.
- **Callable et bind()** : une fonction rangée dans une variable (`quand_cible_touchee`), que le
  projectile appelle quand il touche. `bind(lancer)` y attache une information en plus.
- **Un dictionnaire partagé** : les projectiles d'un même lancer partagent le même `{"compte": false}` ;
  le premier qui touche le passe à `true`, et l'arme ne compte qu'une utilisation.
- **Groupes et call_group()** : `get_tree().call_group("pieges", "queue_free")` retire d'un coup
  tous les pièges en changeant de salle.
- **Tourner un vecteur** : `rotated(Vector3.UP, angle)` donne les directions de l'éventail.

---

## Étape 15 (jalon 5) : L'Essence et la Collectionneuse

**Ce qu'on a fait**
- **L'Essence**, une monnaie permanente :
  - lâchée par les ennemis en partie ;
  - gardée même en mourant ;
  - une prime de 25 en cas de victoire.
- **La Collectionneuse**, nouveau personnage du hub : on y débloque l'arme de jet, la Bourrasque et les 7 objets.
- Au départ : l'épée, la Boule de feu, aucun objet. Ce qui n'est pas débloqué n'apparaît plus en partie.

**Notions apprises**
- **Une liste de données qui décide de tout** : `donnees/collection/catalogue.tres` liste ce qu'on
  peut débloquer et son prix (une ressource `Deblocage` par ligne). Ce qui n'y est pas est gratuit.
  Ajouter quelque chose à débloquer = une ligne de plus, sans toucher au code.
- **Filtrer au bon endroit** : tous les tirages (coffres, Shopper) passent par `CatalogueBonus.tirer()`.
  On y a ajouté une seule condition (« est-ce débloqué ? »), et tout le jeu en tient compte.
- **Encore l'héritage** : `GoutteEssence extends PieceOr`. La goutte vole comme une pièce ; elle
  remplace seulement `fabriquer_forme()` (une boule bleue) et `encaisser()` (de l'Essence au lieu de l'or).
- **Lire une propriété par son nom** : `contenu.get("nom")` marche pour une arme, un sort ou un objet,
  sans savoir lequel des trois on a.
- **`is`** : `contenu is Arme` vérifie de quelle sorte est une ressource (pour la ranger dans la bonne section).

---

## Étape 16 (jalon 5) : Nouveaux objets, mini-boss énervé, emojis

**Ce qu'on a fait**
- Deux objets :
  - 🦠 **Braise contagieuse** : un ennemi qui meurt passe ses brûlures au plus proche ;
  - ⚡ **Arc électrique** : toucher un ennemi chargé de foudre blesse son voisin, 1 dégât par charge.
  Les deux sont à débloquer chez la Collectionneuse.
- Le **mini-boss s'énerve** à la moitié de sa vie :
  - il devient rouge et plus rapide ;
  - il gagne une **onde de choc** et une **invocation** de 2 créatures.
- Des **emojis** comme images des sorts et des objets, avec une police d'emojis embarquée (pour la version web).

**Notions apprises**
- **Un nouveau « crochet »** : `quand_coup_porte()`. L'ennemi touché prévient le joueur, qui prévient
  ses objets. Un objet n'a qu'à remplacer ce crochet pour réagir à chaque coup.
- **L'ordre compte** : l'ennemi qui meurt prévient maintenant les objets *avant* d'effacer ses statuts,
  sinon la Braise contagieuse n'aurait plus rien à transmettre.
- **Éviter les réactions en chaîne infinies** : l'arc électrique fait des dégâts « de statut »
  (`subir_degats_statut`), qui ne redéclenchent pas les objets.
- **Copier avant de modifier** : le mini-boss énervé accélère des *copies* de ses attaques
  (`Attaque.copier()`), pour ne pas changer les fichiers de données.
- **Compter avec un groupe** : les créatures invoquées sont dans le groupe « invocations ». Un nœud qui
  disparaît quitte ses groupes tout seul : le compte est toujours juste.
- **Police de secours** : quand la police n'a pas un caractère (un emoji), Godot le cherche dans ses
  polices de secours (`fallbacks`). Dans un navigateur, Godot n'a pas accès aux emojis du système :
  on embarque donc une petite police d'emojis.

---

## Étape 16 bis : La recharge de l'attaque spéciale sur le bouton tactile

**Ce qu'on a fait**
- Comme pour le sort, le bouton « Spéciale » montre sa recharge : une part sombre qui diminue, et
  les secondes restantes au milieu (le sort affiche aussi ses secondes).

**Notions apprises**
- **Une fonction pour deux usages** : `_dessiner_recharge(bouton, reste, secondes)` dessine la recharge
  de n'importe quel bouton ; on l'appelle pour la Spéciale et pour le Sort.
- **Arrondir** : `ceili(3.4)` donne 4 (arrondi au-dessus), pour afficher « 4 » tant qu'il reste plus de 3 s.

---

## Étape 17 (jalon 5) : Vendre une amélioration de niveau

**Ce qu'on a fait**
- À la montée de niveau, un bouton « Prendre de l'or à la place (+X or) » : on renonce au bonus et on
  gagne 10 or × le niveau atteint.

**Notions apprises**
- **Ajouter une possibilité sans tout refaire** : un bouton de plus dans la scène (`BoutonVendre`),
  affiché seulement dans le mode « niveau » de l'écran de choix (`visible = mode == ModeChoix.NIVEAU`),
  et une petite fonction qui donne l'or puis ferme l'écran comme après un choix.

---

## Étape 17 bis : L'estoc coupe le combo de l'épée

**Ce qu'on a fait**
- L'attaque spéciale de l'épée (l'estoc) peut maintenant partir pendant ou juste après un coup du combo,
  sans attendre la fin du combo. Réglage par arme : `speciale_coupe_combo` (coché pour l'épée).

**Notions apprises**
- **Mémoriser un appui (« tampon »)** : un appui sur « Spéciale » pendant que le coup frappe est
  retenu (`demande_speciale`), puis exécuté dès que c'est permis (au début de la récupération du coup).
  Le jeu paraît plus réactif, sans couper un coup au milieu.
- **Une règle dans les données** : l'arme dit si sa spéciale peut couper le combo ; le code de combat
  est le même pour toutes les armes.

---

## Étape 17 ter : La brûlure se cumule

**Ce qu'on a fait**
- La brûlure se cumule jusqu'à **10 cumuls**, et ses dégâts sont multipliés par le nombre de cumuls
  (5 dégâts par seconde par cumul).

**Notions apprises**
- **Changer une règle par les données** : deux réglages dans `donnees/statuts/brulure.tres`
  (`cumuls_max = 10`, `degats_par_cumul = true`) ; le code ne fait que multiplier les dégâts par les
  cumuls quand la case est cochée. Un futur statut (poison...) pourra faire pareil.
- **Une exception bien placée** : la résistance du mini-boss (« il faut 4 fois plus de cumuls ») ne vaut
  que pour les statuts qui en déclenchent un autre (foudre → étourdi), sinon il aurait pu cumuler
  40 brûlures.

---

## Étape 18 (jalon 5) : Plume du vent et sort Surcharge

**Ce qu'on a fait**
- 🪶 **Plume du vent** (objet) : une roulade de plus d'affilée. Au tactile, de petits ronds sous le
  bouton Roulade montrent les roulades disponibles.
- 🌩 **Surcharge** (sort de foudre) : +30 % de vitesse de déplacement et d'attaque pendant 10 s,
  recharge 20 s.
- Les deux sont à débloquer chez la Collectionneuse.

**Notions apprises**
- **Des « charges »** : au lieu d'un simple temps d'attente, la roulade a un nombre de charges.
  Chaque roulade en utilise une, et elles reviennent une par une. Un objet n'a qu'à augmenter
  `charges_max`.
- **Un sort qui agit sur soi** : le sort pose un **statut** sur le joueur (comme la brûlure sur un
  ennemi), mais un statut « positif » : sa vitesse est multipliée par 1,3 au lieu d'être réduite.
  Le système de statuts (durée, texte au-dessus de la tête, couleur) sert donc aussi aux bonus.
- **Accélérer le temps d'une action** : les coups vont plus vite en faisant avancer leur chronomètre
  plus vite (`temps_dans_etat += delta × vitesse d'attaque`).

---

## Étape 19 (jalon 5) : La Sangsue

**Ce qu'on a fait**
- 🩸 **Sangsue** (objet, à débloquer chez la Collectionneuse) : chaque malus posé sur un ennemi
  (brûlure, charge de foudre, étourdissement) rend 1 PV.

**Notions apprises**
- **Prévenir au bon endroit** : tous les statuts passent par `Statuts.appliquer()`. C'est donc là
  qu'on prévient les objets du joueur (nouveau crochet `quand_statut_pose`), quelle que soit l'origine
  du malus (coup d'épée, projectile, sort, traînée de feu, braise contagieuse...).
- **`is_instance_valid()`** : vérifie qu'un nœud existe encore avant de s'en servir (le joueur qui a
  posé le statut a pu disparaître entre-temps).

---

## Étape 20 (jalon 5) : Deux mondes, les Ruines et le Glacier

**Ce qu'on a fait**
- Une partie traverse maintenant **deux mondes** : les Ruines (6 salles et le mini-boss), puis le
  **Glacier** (une fontaine, 6 salles et son boss). Le mini-boss vaincu, un portail mène au Glacier.
- Le Glacier a son décor : sol et murs de glace, ciel froid, lumière bleutée.

**Notions apprises**
- **Une ressource qui décrit un monde** (`Monde`) : ses types de salle, son boss, ses couleurs.
  La partie lit ces données ; un 3e monde = un nouveau fichier `.tres` dans `donnees/mondes/`.
- **Réutiliser les plans de salle** : le Glacier utilise les mêmes plans que les Ruines, mais remplace
  leurs matériaux (`material_override`) sur les nœuds Sol, Murs et Obstacles.
- **`find_children()`** : trouver tous les nœuds d'un type sous un nœud (ici, toutes les formes).
- **Changer l'ambiance** : on remplace l'`Environment` du `WorldEnvironment` (le ciel, la lumière
  ambiante) et la couleur du soleil.

---

## Étape 21 (jalon 5) : L'élément Eau

**Ce qu'on a fait**
- L'élément **Eau** et ses 3 bonus de niveau :
  - un coup d'eau rend l'ennemi **Mouillé** (5 cumuls au plus) ;
  - à 5 cumuls, ou à sa mort, il lâche une **goutte par cumul**, qui fonce sur les ennemis proches ;
  - tous les 5 coups d'eau, une **orbe d'eau** apparaît : elle soigne le joueur qui la ramasse, ou
    blesse l'ennemi qui la touche.
- Le sort 💧 **Torrent** (jet d'eau), à débloquer chez la Collectionneuse.

**Notions apprises**
- **Un projectile qui suit sa cible** (`ProjectileChercheur extends Projectile`) : à chaque instant,
  il recalcule sa direction vers la cible (`direction_to`).
- **Trier une liste** avec sa propre règle : `sort_custom()` (les ennemis du plus proche au plus loin).
- **Des données qui décrivent un comportement** : « éclater » est un réglage du statut (scène des
  gouttes, leurs dégâts, le délai) ; « faire des orbes » est un réglage de l'élément. Un futur élément
  pourra les réutiliser sans nouveau code.

---

## Étape 22 (jalon 5) : Les ennemis du Glacier

**Ce qu'on a fait**
- Trois ennemis :
  - le **loup des glaces**, rapide, qui bondit ;
  - le **golem de glace**, lent et solide, qui frappe le sol ;
  - l'**esprit du blizzard**, qui tire des éclats de glace.
- Le **givre**, un élément des ennemis : il pose la **Gelure** sur le joueur (ralenti).
- Ils peuplent les salles du Glacier et sont dans le pupitre de la salle d'essai.

**Notions apprises**
- **Les scènes héritées** : le loup et le golem sont des « copies modifiables » de l'ennemi de base
  (`instance=ExtResource(...)`) ; l'esprit, de l'archer. On ne réécrit que ce qui change : la vitesse,
  l'attaque, la couleur, la forme du corps, les points de vie. Le comportement vient du script parent.
- **Réutiliser les systèmes** : le bond du loup est une attaque avec « avancée » (comme la charge du
  mini-boss) ; la Gelure est un statut qui ralentit (comme ceux du joueur), posé par un élément.

---

## Étape 23 (jalon 5) : Le loup-garou, boss du Glacier

**Ce qu'on a fait**
- Le **loup-garou** : morsure en rectangle, souffle de givre, appel de la meute (2 loups des glaces).
- Les attaques peuvent maintenant toucher une zone **en rectangle** (et l'afficher au sol).

**Notions apprises**
- **Produit scalaire** (`dot`) : pour savoir si une cible est dans le rectangle, on mesure de combien
  elle est « devant » le loup-garou (`vers_cible.dot(devant)`) et « sur le côté »
  (`vers_cible.dot(droite)`). C'est un outil de base des jeux 3D.
- **Hériter d'une scène qui hérite déjà** : le loup-garou reprend le mini-boss (lui-même un ennemi) ;
  seules ses attaques, ses chiffres et son apparence changent.

---

## Étape 24 (jalon 5) : Glacier plus lisible et améliorations de niveau

**Ce qu'on a fait**
- Le Glacier, trop blanc, a de nouvelles couleurs :
  - sol gris-bleu, murs bleu sombre, piliers de glace pâle ;
  - des monstres bien visibles : loup gris clair, golem cyan, esprit mauve.
- Deux **améliorations** sur les cartes de niveau, proposées seulement si on a l'élément :
  - 🌊 **Ressac** (eau) : l'attaque chargée laisse une orbe d'eau par ennemi touché ;
  - ✨ **Pas de l'éclair** (foudre) : roulade 30 % plus rapide, et une charge de foudre sur l'ennemi
    le plus proche à chaque roulade.

**Notions apprises**
- **Le contraste** : pour bien voir un personnage, sa couleur doit trancher avec le sol (clair sur
  sombre, ou saturé sur terne). Un décor tout clair « mange » les monstres clairs.
- **Une condition pour proposer un bonus** : `est_disponible()` d'une amélioration vérifie que
  l'élément demandé est déjà sur l'arme.
- **Étiqueter un coup** : `coup.partie` dit s'il vient du combo, de l'attaque chargée ou de la
  spéciale ; un objet peut alors ne réagir qu'à l'attaque chargée.

---

## Étape 25 (jalon 5) : Le Sablier ensorcelé

**Ce qu'on a fait**
- ⌛ **Sablier ensorcelé** (objet, à débloquer chez la Collectionneuse) : les malus que le joueur pose
  sur les ennemis durent deux fois plus longtemps.

**Notions apprises**
- **Un seul endroit pour une règle commune** : toutes les durées de statuts sont calculées dans
  `Statuts.appliquer()`. On y multiplie la durée par `facteur_duree_statuts` du joueur (1 au départ,
  2 avec le Sablier). Coups, sorts, traînées de feu, éclairs de roulade : tout en profite.

---

## Étape 26 (jalon 5) : Le Torrent a 2 utilisations

**Ce qu'on a fait**
- Un sort peut maintenant avoir **plusieurs utilisations** (`Sort.utilisations`, 1 par défaut).
  On les lance d'affilée, puis elles reviennent **une par une** (une recharge chacune).
- 💧 **Torrent** : 2 utilisations, recharge de 4 s.
- Affichage : « ×2 » à côté du nom du sort (HUD et maître d'armes) ; sur le téléphone, deux petits
  ronds au-dessus du bouton Sort (pleins = prêts). Le bouton ne s'assombrit que quand il n'en reste plus.

**Notions apprises**
- **Réutiliser une idée qui marche** : c'est exactement le système des roulades (Plume du vent).
  Même logique (`charges`, `charges_max`), et le même dessin de petits ronds, rangé dans une seule
  fonction `_dessiner_charges()` utilisée pour les deux boutons.

---

## Étape 27 (jalon 5) : Pas de choix de bonus par erreur

**Ce qu'on a fait**
- Quand l'écran de choix s'ouvre (montée de niveau, coffre, Shopper), on ne peut rien choisir
  pendant **0,7 seconde** : les cartes apparaissent en fondu, puis deviennent utilisables.
  Un appui donné en tapant vite pour attaquer ne prend donc plus une carte par erreur.

**Notions apprises**
- **Un compte à rebours pendant la pause** : le jeu est en pause, mais le HUD continue de tourner
  (réglage « Process > Mode : Always »). Son `_process(delta)` fait donc avancer l'attente.
- **Le focus** : c'est le bouton qui réagit à Espace ou au bouton A. On ne le donne à la première
  carte qu'à la fin de l'attente (`gui_release_focus()` l'enlève à l'ouverture).
- **`modulate.a`** : l'opacité d'un élément d'interface (0 = invisible, 1 = opaque), pratique
  pour un fondu.

---

## Étape 28 (jalon 5) : L'inventaire dans le menu Pause

**Ce qu'on a fait**
- Le menu Pause contient un **inventaire** en deux onglets :
  - **Améliorations** : les éléments de l'arme (combo, attaque chargée, spéciale), puis les
    améliorations choisies en montant de niveau, avec leur description ;
  - **Objets** : les objets trouvés dans les coffres ou achetés au Shopper.
- L'écran de jeu est **allégé** : le texte en haut à gauche (éléments de l'arme, objets) est retiré,
  puisqu'on le retrouve dans l'inventaire.

**Notions apprises**
- **`TabContainer`** : un nœud d'onglets de Godot. Chaque enfant devient un onglet ; on n'en voit
  qu'un à la fois. Le titre d'un onglet est le nom du nœud, sauf si on le change avec
  `set_tab_title()` (ici pour écrire « Améliorations » avec son accent).
- **Une liste qui défile** : chaque onglet est un `ScrollContainer` (hauteur fixe) qui contient
  une `VBoxContainer`. On fait glisser le doigt ou on utilise la molette pour voir la suite.
- **Remplir une liste par le code** : `Label.new()` crée une étiquette, `add_child()` l'ajoute.
  On vide la liste et on la remplit à chaque ouverture : elle est toujours à jour.

---

## Étape 29 (jalon 5) : De l'or au lieu d'un trésor

**Ce qu'on a fait**
- Quand on ouvre un coffre, le bouton « Prendre de l'or à la place » apparaît aussi (comme pour
  les niveaux) : **10 or × le niveau du joueur**, au lieu d'un des 3 trésors.

**Notions apprises**
- **Réutiliser un bouton** : l'écran de choix est le même pour les niveaux, les coffres et la
  boutique. On montre simplement le bouton dans un mode de plus (`visible = ... or ...`), et la
  fonction `_or_de_vente()` choisit le bon réglage selon le mode.

---

## Étape 30 (jalon 5) : La Bourrasque dissipe les projectiles

**Ce qu'on a fait**
- 💨 La **Bourrasque** détruit maintenant les **projectiles ennemis** (flèches de l'archer, éclats
  de l'esprit du blizzard...) qui sont dans son cône de vent au moment où on la lance.
  « Dissipé » s'affiche à leur place.
- C'est un réglage d'attaque, « Annule Projectiles » : on pourra le cocher sur un autre sort ou
  sur un coup d'arme (il marche aussi pour les coups d'arme du joueur).

**Notions apprises**
- **Un groupe pour tout retrouver** : chaque projectile entre dans le groupe « projectiles » dès
  sa création (`add_to_group()` dans son `_ready()`). Les pièges et projectiles chercheurs, qui
  héritent de `Projectile`, y entrent aussi grâce à `super()`.
- **Réutiliser une zone** : on se sert de la même fonction `trouver_cibles()` que pour toucher
  les ennemis, mais sur le groupe des projectiles. On ne garde que ceux qui visent le joueur.

---

## Étape 31 (jalon 5) : Le message du lieu passe dans le menu Pause

**Ce qu'on a fait**
- Le texte en haut de l'écran (« Salle 3 / 6 : Combat (vague 1 / 2) », « Salle terminée ! »,
  l'accueil du hub et de la salle d'essai) n'est **plus affiché en jeu**.
- On le retrouve en haut du **menu Pause**, sous le titre, au-dessus de l'inventaire.

**Notions apprises**
- **Séparer l'information de son affichage** : le Label du message existe toujours et reçoit
  toujours son texte (de l'éditeur ou de `partie.gd`), mais il est caché (`visible = false`).
  Le HUD le retrouve grâce à un groupe (`get_first_node_in_group()`) et recopie son texte
  dans le menu Pause. Ainsi, `partie.gd` n'a pas eu besoin de changer.

---

## Étape 32 (jalon 5) : Les orbes d'eau s'activent après 1 seconde

**Ce qu'on a fait**
- Une orbe d'eau n'est **active qu'une seconde après son apparition** (avant : 0,4 s). Pendant
  cette seconde, elle grossit : petite = pas encore prête. Ensuite, elle soigne le joueur ou
  blesse l'ennemi qui la touche, comme avant.

**Notions apprises**
- **`lerpf(a, b, t)`** : une valeur entre `a` et `b` selon `t` (0 = `a`, 1 = `b`). Ici,
  `t = temps / delai_armement` fait passer la taille de 0,4 à 1 pendant la seconde d'attente.
- **`scale`** : la taille d'un nœud 3D (`Vector3.ONE` = taille normale). On ne grossit que la
  forme visible, pas la zone de contact.

---

## Étape 33 (jalon 5) : Amulette des marées et Parchemin d'écho

**Ce qu'on a fait**
- 🧿 **Amulette des marées** : tes coups d'eau posent **2 cumuls de Mouillé** au lieu d'1. Les
  ennemis atteignent les 5 cumuls (et éclatent en gouttes) deux fois plus vite.
- 📜 **Parchemin d'écho** : tes **sorts offensifs** ont **une utilisation de plus** (le Torrent
  passe à 3, la boule de feu et la bourrasque à 2). Il ne fait rien sur un sort d'amélioration
  (Surcharge), donc il n'est proposé que si ton sort actuel est offensif.
- Les deux sont à débloquer chez la Collectionneuse (30 et 40 Essence), puis apparaissent dans les
  coffres et chez le Shopper (45 or).

**Notions apprises**
- **Data-driven, pour de vrai** : l'Amulette n'a demandé **aucune ligne de code**. C'est un
  `ObjetElementaire` (le même script que le Conducteur) réglé sur l'eau avec « +1 cumul ».
  Un nouveau fichier `.tres`, et c'est tout.
- **Un bonus qui suit le joueur** : le Parchemin ne change pas le fichier du sort. Il ajoute
  `utilisations_en_plus` au lanceur de sorts ; si on change de sort, le bonus vaut aussi pour
  le nouveau (s'il est offensif).

---

## Étape 34 (jalon 5) : La Lentille du mage

**Ce qu'on a fait**
- 🔮 **Lentille du mage** (objet, à débloquer : 35 Essence ; 45 or chez le Shopper) : les
  projectiles des **sorts** (boule de feu, torrent) et des **éléments** (gouttes d'eau du Mouillé)
  font **50 % de dégâts en plus**. Les projectiles de l'arme (shurikens, kunai, pièges de l'arme
  de jet) ne changent pas.

**Notions apprises**
- **Étiqueter un coup** : un `Coup` sait maintenant s'il vient d'un projectile (`par_projectile`,
  rempli par le projectile lui-même). Avec `partie` (-1 = sort ou élément, 0 ou plus = un coup
  de l'arme), l'objet sait exactement quels coups renforcer.
- **Un réglage pour plus tard** : la case « Aussi Ceux De L Arme » permettrait de faire un autre
  objet qui renforce TOUS les projectiles, sans écrire de code.

---

## Étape 35 (jalon 5) : Fiole d'averse et Allonge

**Ce qu'on a fait**
- 🧪 **Fiole d'averse** (objet, à débloquer : 35 Essence ; 45 or) : quand une **attaque ou un
  sort** touche un ennemi **déjà mouillé**, une goutte d'eau jaillit de lui et file vers l'ennemi
  le plus proche (6 dégâts).
- 🎯 **Allonge** (amélioration, sur les cartes de niveau, sans élément demandé) : l'**attaque
  chargée** porte **50 % plus loin** (tourbillon plus large pour l'épée, kunai qui vont plus loin).

**Notions apprises**
- **Éviter une réaction en chaîne sans fin** : la goutte touche un ennemi mouillé... qui ferait
  jaillir une goutte, qui toucherait un ennemi mouillé... Pour l'empêcher, chaque coup dit d'où
  il vient : `partie` (0 ou plus = l'arme) et `par_sort` (un sort). Les gouttes ne sont ni l'un
  ni l'autre : elles ne déclenchent pas la Fiole.
- **« Avant » ou « après » le coup** : quand le coup arrive, l'ennemi note ses statuts AVANT
  qu'on lui en ajoute (`coup.statuts_avant`). Ainsi, le premier coup d'eau (qui le mouille)
  ne compte pas : il faut qu'il soit déjà mouillé.
- **Ne pas recopier du code** : les gouttes de l'éclatement et celles de la Fiole sont créées
  par la même fonction, `Statuts.lancer_eclats()`.

---

## Étape 36 (jalon 5) : Le 3e monde, la Crypte

**Ce qu'on a fait**
- Une partie traverse maintenant **trois mondes** : les Ruines, le Glacier, puis **la Crypte**.
  Le loup-garou vaincu, un portail mène à la Crypte : une fontaine, 6 salles, puis son gardien.
- Le décor de la Crypte : sol de pierre sombre, murs presque noirs, tombeaux de pierre pâle,
  ciel violet avec une brume verte, lumière de lune verdâtre.
- Pour l'instant, ses ennemis et son boss sont **provisoires** (ennemis des deux autres mondes,
  et le loup-garou comme gardien) : les vrais arrivent aux étapes suivantes.

**Notions apprises**
- **La récompense d'une bonne architecture** : ajouter un monde entier n'a demandé **aucune ligne
  de code**. Seulement des fichiers de données : le monde (`donnees/mondes/crypte.tres`), ses types
  de salle (`donnees/salles/crypte/`), et une ligne dans la liste « Mondes » de la partie.

---

## Étape 37 (jalon 5) : La seconde phase du loup-garou

**Ce qu'on a fait**
- À la moitié de sa vie, le **loup-garou s'énerve**, comme le premier boss : son pelage devient
  **noir aux reflets rouges**, il va et frappe 25 % plus vite, rappelle sa meute, et gagne le **Bond**.
- **Le Bond** : un cercle rouge apparaît sous le joueur et se colore ; 1,1 s plus tard, le loup-garou
  saute en arc et retombe dedans (30 dégâts). Il faut sortir du cercle à temps.

**Notions apprises**
- **Réutiliser l'héritage** : le loup-garou est une scène héritée du boss (`boss.tscn`). La colère
  existait déjà ; elle était seulement coupée (seuil à 0). Il a suffi de la régler dans sa scène.
- **Remplacer une fonction et appeler `super()`** : le boss remplace `_changer_etat()` pour savoir
  quand le saut se termine, puis appelle `super()` pour garder le comportement normal.
- **Un mouvement en arc** : `lerp()` fait glisser le boss du départ à l'arrivée, et `sin(PI * t)`
  (0, puis 1 au milieu, puis 0) fait monter puis redescendre son corps.
- **Une lueur** (`emission`) : le matériau « émet » un peu de rouge, même dans l'ombre.

---

## Étape 38 (jalon 5) : La course du loup

**Ce qu'on a fait**
- Le Bond du loup-garou est remplacé par un vrai comportement de loup, dans sa seconde phase :
  - il **court en cercle** autour de l'arène, très vite ;
  - dès que le joueur se trouve sur la ligne qui traverse l'arène (ou au bout de 4 s), il s'arrête,
    la ligne s'affiche au sol, puis il **bondit en ligne droite** jusqu'au côté opposé :
    **45 dégâts** pour qui reste sur la ligne.

**Notions apprises**
- **Enchaîner deux attaques** : la course est une attaque (sans dégâts) dont la phase « active » est
  la course. Quand elle se termine, au lieu de passer en récupération, le boss démarre la ruée
  (on remplace `_changer_etat()` pour ça).
- **Courir en cercle** : un point sur un cercle, c'est `centre + (cos(angle), 0, sin(angle)) × rayon`.
  On augmente l'angle à chaque pas : le point tourne autour du centre.
- **La distance à une ligne** : on « projette » la position du joueur sur la ligne (produit
  scalaire, `dot`) pour trouver le point le plus proche, puis on mesure l'écart.
- **Réutiliser l'affichage des charges** : la ligne au sol est dessinée par le même code que les
  charges des autres boss (le « couloir » d'une attaque qui avance).

---

## Étape 39 (jalon 5) : Réglages (Shopper, loup-garou, ennemis plus solides)

**Ce qu'on a fait**
- **Shopper** : le prix de tous les objets est **doublé** (60 à 100 or).
- **Loup-garou**, seconde phase :
  - sa **ruée** est plus rapide (ligne affichée 0,7 s au lieu de 0,9 ; bond en 0,35 s au lieu de 0,5) ;
  - il fait **demi-tour au hasard** pendant sa course, et court un **temps tiré au hasard** avant de
    bondir : on ne sait plus d'où il va partir ;
  - il est **40 % plus rapide** une fois énervé (au lieu de 25 %), et appelle **3 loups** à la fois.
- **Ennemis plus solides** à partir du 2e monde : PV × 1,5 dans le Glacier, × 2 dans la Crypte
  (pas les boss ; mais les loups invoqués par le loup-garou, oui).

**Notions apprises**
- **Le hasard** : `randf()` donne un nombre entre 0 et 1 (« une chance sur deux » : `randf() < 0.5`),
  `randf_range(a, b)` un nombre entre a et b.
- **Régler avant d'ajouter à la scène** : la salle multiplie le maximum de PV d'un ennemi AVANT de
  l'ajouter (`add_child`). Quand il arrive dans la scène, son composant PointsDeVie se remplit au
  nouveau maximum (dans son `_ready()`).

---

## Étape 40 (jalon 5) : Orbes d'eau moins généreuses

**Ce qu'on a fait**
- Une orbe d'eau ramassée rend **4 PV** au lieu de 8.

**Notions apprises**
- **Une valeur à un seul endroit** : le soin est réglé dans `orbe_eau.gd` (`soin`), et toutes les
  orbes (tous les 5 coups d'eau, Ressac) utilisent la même scène : un seul nombre à changer.

---

## Étape 41 (jalon 5) : Les sorts rangés par élément chez le maître d'armes

**Ce qu'on a fait**
- Dans l'onglet « Sorts » du maître d'armes, les sorts sont rangés sous un titre par élément
  (Feu, Vent, Foudre, Eau), de la couleur de l'élément.
- La Surcharge (qui n'a pas d'attaque) est rangée dans la Foudre grâce à un nouveau réglage du sort,
  « Element ».

**Notions apprises**
- **Regrouper une liste** : on parcourt les sorts ; pour chacun, on cherche le groupe de son élément,
  on le crée s'il n'existe pas encore, puis on y ajoute le sort. Un groupe est un `Dictionary`
  (`{"element": ..., "sorts": [...]}`).
- **Découper une grosse fonction** : la fabrication d'un bouton de sort est maintenant dans sa propre
  fonction (`_creer_bouton_sort`), plus facile à lire.

---

## Étape 42 (jalon 5) : Les Gantelets de force

**Ce qu'on a fait**
- 🧤 **Gantelets de force** (objet, à débloquer : 35 Essence ; 90 or chez le Shopper) : chaque
  roulade donne **1 cumul de Force** (10 au plus ; ils disparaissent 5 s après le dernier gagné).
  La **prochaine attaque ou le prochain sort** les dépense tous : **+30 % de dégâts par cumul**,
  sur tous ses coups (y compris ses projectiles). « Force 3/10 » s'affiche au-dessus du joueur.

**Notions apprises**
- **Un statut « bonus » sur le joueur** : la Force utilise le même système que les malus des
  ennemis (cumuls, durée, texte au-dessus de la tête). Seul son effet est différent.
- **Un nouveau crochet** : `quand_attaque_lancee()` est appelé quand une attaque ou un sort part ;
  il renvoie un multiplicateur de dégâts. Les projectiles le gardent (`multiplicateur_degats`)
  jusqu'à ce qu'ils touchent.
- **Une fonction « static »** : `Objet.multiplicateur_attaque_lancee(joueur)` s'appelle sur la
  classe elle-même, sans avoir besoin d'un objet précis.

---

## Étape 43 (jalon 5) : La Baguette vorace

**Ce qu'on a fait**
- 🪄 **Baguette vorace** (objet, à débloquer : 40 Essence ; 90 or chez le Shopper) : chaque
  ennemi que tu achèves te rend **1 utilisation de ton sort** (sans dépasser le maximum).

**Notions apprises**
- **Brancher un objet sur un crochet existant** : il suffit de remplacer `quand_ennemi_vaincu()`,
  que le joueur appelle déjà pour tous ses objets. Le lanceur de sorts a juste reçu une petite
  fonction, `recuperer_utilisations()`.

---

## Étape 44 (jalon 5) : La maison de monstres

**Ce qu'on a fait**
- Un **événement de salle** : en entrant dans une salle de combat (pas le boss ni la fontaine),
  **1 chance sur 10** de tomber sur une **maison de monstres**, annoncée **en rouge**.
- Chaque vague a **deux fois plus d'ennemis**, puis le **mini-boss du monde** surgit :
  - Ruines : le **Champion des Ruines** (balayage, charge) ;
  - Glacier : le **Loup alpha** (morsure, bond, il appelle 2 loups des glaces) ;
  - Crypte : le **Colosse d'os** (fauchage, charge ; à 50 % : lueur verte et onde maudite).
- Les trois mini-boss sont aussi au pupitre du bac à sable.

**Notions apprises**
- **Un nouveau type de données** (`EvenementSalle`) : la chance, le multiplicateur des vagues, le
  mini-boss... Un autre événement plus tard (une salle piégée, une salle dorée) = un nouveau fichier.
- **Un signal de plus** : la salle prévient la partie quand le mini-boss apparaît
  (`mini_boss_apparu`), et la partie l'annonce. La salle n'a pas besoin de connaître le HUD.
- **Une valeur par défaut** : `annoncer(texte, couleur = jaune)` : on peut donner une couleur, ou
  pas ; sans couleur, c'est le jaune habituel.
- **Tester un événement rare** : dans Godot, ouvre `donnees/evenements/maison_de_monstres.tres`,
  mets « Chance » à 1 (toujours), teste, puis remets 0,1.

---

## Étape 45 (jalon 5) : La Force, seulement pour les attaques

**Ce qu'on a fait**
- Les **Gantelets de force** ne concernent plus que les **attaques de l'arme** (combo, attaque
  chargée, spéciale). Un sort lancé ne dépense plus la Force : elle attend la prochaine attaque.

**Notions apprises**
- **Donner plus d'informations à un crochet** : `quand_attaque_lancee(joueur, par_sort)` dit
  maintenant si c'est un sort. Chaque objet décide quoi en faire ; les Gantelets ont une case
  « Aussi Les Sorts » (décochée) si on veut un jour un objet qui marche avec les deux.

---

## Étape 46 (jalon 5) : Deux coffres après une maison de monstres

**Ce qu'on a fait**
- Si la maison de monstres tombe dans une **salle au trésor**, **deux coffres** apparaissent à la fin
  (côte à côte) : deux trésors à choisir.

**Notions apprises**
- **Placer des objets côte à côte** : le coffre n° i est décalé de `(i - (nombre - 1) / 2) × 3` m :
  pour 2 coffres, -1,5 m et +1,5 m, bien centrés.

---

## Étape 47 (jalon 5) : Pas de Shopper dans la première salle

**Ce qu'on a fait**
- Le Shopper ne vient plus jamais à la fin de la **toute première salle** de la partie (premier monde,
  salle 1) : on n'a pas encore d'or à dépenser.

**Notions apprises**
- **Une condition de plus** : `index_monde == 0 and numero_salle == 1` dit « première salle du premier
  monde » ; on l'ajoute au tirage du Shopper avec `and not premiere_salle`.

---

## Étape 48 (jalon 5) : Monter de niveau en deux étapes

**Ce qu'on a fait**
- Quand tu montes de niveau :
  1. **3 éléments** tirés au hasard te sont proposés (🔥 Feu, ⚡ Foudre, 💨 Vent, 💧 Eau), avec ce
     qu'ils font et le nombre d'améliorations qui restent ;
  2. une fois l'élément choisi, **3 améliorations de cet élément** (combo, attaque chargée, spéciale,
     cartes « Amélioration ») : tu en prends une.
- On peut toujours « Prendre de l'or à la place », aux deux étapes.

**Notions apprises**
- **Un écran en deux temps** : le même écran de choix sert deux fois. Choisir un élément ne ferme pas
  l'écran : il le remplit à nouveau avec d'autres cartes (mode `ELEMENT`, puis mode `NIVEAU`).
- **Trier selon une propriété** : pour chaque bonus, on regarde son élément (`_element_du_bonus`) et
  on ne garde que ceux de l'élément choisi.
- **`slice(0, 3)`** : les 3 premiers éléments d'une liste (après l'avoir mélangée avec `shuffle()`).
- **Ne pas recopier du code** : les deux sortes de cartes (bonus, élément) partagent leur apparence
  grâce à `_styliser_carte()`.

---

## Étape 49 (jalon 5) : Le Corbeau (Crypte)

**Ce qu'on a fait**
- Premier ennemi de la Crypte : le **Corbeau**, violet avec des ailes, qui vole à hauteur de tête.
  Il arrive très vite, **s'immobilise** un instant (son couloir s'affiche au sol), **pique** sur toi,
  puis reste **2 secondes** sans bouger avant de repartir : c'est le moment de le frapper.
- Il est au pupitre du bac à sable.

**Notions apprises**
- **Un nouvel ennemi sans code** : une scène héritée de l'ennemi de base, avec une attaque qui fait
  avancer (« Avancee » = le piqué) et une longue « Duree Recuperation » (les 2 s de repos).
- **Changer la forme dans une scène héritée** : on remplace le maillage du nœud « Corps » et on lui
  ajoute un enfant « Ailes » (une boîte plate).

---

## Étape 50 (jalon 5) : Le Spectre (Crypte)

**Ce qu'on a fait**
- Le **Spectre** : un fantôme bleu pâle et transparent, qui flotte et **traverse les murs et les
  piliers**. Quand il prépare sa griffe, il devient presque invisible et **intangible** : tes coups
  le traversent (« Intangible »). Le bon moment pour frapper : juste après son attaque.
- Il est au pupitre du bac à sable.

**Notions apprises**
- **Les couches de collision** : `collision_mask = 0` veut dire « je ne heurte rien » : le spectre
  passe à travers tout. Sans sol sous lui, on lui retire aussi la gravité.
- **La transparence** : l'alpha d'une couleur (0 = invisible, 1 = opaque) ; le matériau doit
  l'autoriser (`transparency`).
- **Des réglages réutilisables** : « Traverse Les Obstacles », « Intangible Pendant Preparation » et
  « Opacite » sont dans l'ennemi de base : un autre fantôme pourra s'en servir sans code.

---

## Étape 51 (jalon 5) : Le Nécromancien (Crypte)

**Ce qu'on a fait**
- Le **Nécromancien** (robe vert pâle) : il ne frappe pas. Il **garde ses distances** (il recule
  quand tu t'approches) et **relève des squelettes** (un cercle vert s'affiche pendant qu'il les
  appelle), 2 au plus à la fois. Quand il est vaincu, **ses squelettes s'effondrent** : vise-le en premier !
- Le **Squelette** (couleur d'os) : un ennemi simple, à l'épée, relevé par le nécromancien.
- Les deux sont au pupitre du bac à sable.

**Notions apprises**
- **Remplacer `_poursuivre()`** : au lieu de foncer sur le joueur, le nécromancien choisit selon la
  distance : reculer (vecteur opposé, `-vers_cible`), s'approcher, ou rester sur place.
- **Un groupe à son nom** : `get_instance_id()` donne un numéro unique à chaque nœud ; le groupe
  « squelettes_1234 » contient seulement SES squelettes, pour les compter et les faire s'effondrer.
- **Changer le script dans une scène héritée** : `necromancien.tscn` hérite de l'ennemi de base mais
  utilise `necromancien.gd` (qui hérite lui-même d'`Ennemi`).

---

## Étape 52 (jalon 5) : La Crypte a ses propres ennemis

**Ce qu'on a fait**
- Les salles de la Crypte (combat, combat difficile, trésor) n'ont plus les ennemis provisoires :
  on y croise des **corbeaux** (souvent), des **spectres** et, plus rarement, des **nécromanciens**.
- Le boss reste provisoire (le loup-garou) jusqu'à l'arrivée du **Vampire**.

**Notions apprises**
- **La fréquence par répétition** : dans la liste des ennemis d'un type de salle, le corbeau est écrit
  3 fois, le spectre 2 fois, le nécromancien 1 fois : il y a 3 chances sur 6 de tirer un corbeau.

---

## Étape 53 (jalon 5) : 2 éléments à la montée de niveau

**Ce qu'on a fait**
- À la 1re étape de la montée de niveau, le jeu propose maintenant **2 éléments** (au lieu de 3).
  La 2e étape propose toujours 3 améliorations de l'élément choisi.

**Notions apprises**
- **Une constante pour chaque réglage** : `NOMBRE_D_ELEMENTS` (2) est séparée de `NOMBRE_DE_CHOIX` (3) :
  on peut changer l'une sans toucher à l'autre.

---

## Étape 54 (jalon 5) : La Sangsue boit aussi la brûlure

**Ce qu'on a fait**
- La 🩸 **Sangsue** rend toujours 1 PV par malus posé sur un ennemi, et maintenant **aussi 1 PV
  chaque fois qu'un malus lui inflige des dégâts** : chaque seconde de brûlure soigne.

**Notions apprises**
- **Un crochet de plus** : `quand_statut_agit()` est appelé à chaque petit coup d'un malus (la
  brûlure tape une fois par seconde). Le composant Statuts de l'ennemi prévient les objets du joueur
  qui a posé ce malus.
- **Ne pas écrire deux fois la même chose** : les deux crochets de la Sangsue appellent la même
  fonction `_soigner()`.

---

## Étape 55 (jalon 5) : Le Vampire, boss de la Crypte

**Ce qu'on a fait**
- Le **Vampire** (pâle, cape rouge sombre, 1000 PV) remplace le gardien provisoire de la Crypte :
  - **Morsure vampirique** de près : il se soigne des dégâts qu'il t'inflige ;
  - **Orbes de sang** de loin : 3 en éventail, chacune qui te touche le soigne un peu ;
  - **Nuée de chauves-souris** : il disparaît en nuée (intangible), file vers toi, réapparaît derrière
    ou à côté de toi et frappe presque aussitôt.
- **Seconde phase** à 50 % : plus rapide, et il enchaîne **deux nuées de suite**, bien plus souvent.
- Il est au pupitre du bac à sable.

**Notions apprises**
- **Le vol de vie** : un nouveau réglage d'attaque (« Vol De Vie ») ; quand l'attaque touche
  vraiment (pas pendant ta roulade), l'ennemi se rend une part des dégâts. Les projectiles le font
  aussi (les orbes).
- **Hériter d'un héritier** : `Vampire` hérite de `Boss`, qui hérite d'`Ennemi`. Il garde tout
  (colère, morsure, orbes) et n'ajoute que sa nuée.
- **Enchaîner les phases** : comme la course du loup-garou, la nuée remplace la « récupération » par
  la frappe, puis (énervé) la frappe par une deuxième nuée.
- **Cacher un nœud** : `corps.visible = false` fait disparaître le corps pendant la nuée ; on montre à
  la place 7 petites chauves-souris (des boîtes plates) qui tournent.

---

## Étape 56 (jalon 5) : Réglages (Surcharge, orbes d'eau)

**Ce qu'on a fait**
- 🌩 **Surcharge** : recharge de **16 s** (au lieu de 12).
- Les **orbes d'eau** restent **15 s** sur le terrain (au lieu de 10).

**Notions apprises**
- **Régler sans coder** : la recharge est dans le fichier du sort (`donnees/sorts/surcharge.tres`),
  la durée des orbes dans le réglage « Duree De Vie » de leur script.

---

## Étape 57 (jalon 5) : Relancer les cartes

**Ce qu'on a fait**
- Un petit bouton **« Relancer »** sous les cartes, quand tu montes de niveau (aux deux étapes) et quand
  tu ouvres un coffre : il tire de nouvelles cartes, en évitant celles que tu viens de voir.
- **3 relances par partie** : le bouton affiche combien il en reste (« Relancer (2 restantes) »).

**Notions apprises**
- **Retenir ce qui est affiché** : pour relancer, il faut savoir quel élément est choisi
  (`element_choisi`) ou quel coffre est ouvert (`catalogue_tresor_actuel`).
- **Mélanger en évitant** : on mélange (`shuffle()`), puis on range d'abord les cartes « nouvelles »
  et ensuite celles déjà vues : s'il n'y en a pas assez de nouvelles, on complète quand même.
- **`assign()`** : remplir une liste typée (`Array[Bonus]`) avec le contenu d'une autre liste.

---

## Étape 58 (jalon 5) : Les niveaux de sort

**Ce qu'on a fait**
- Aux **niveaux 10 et 20**, la montée de niveau propose l'**amélioration de ton sort** (niveau 2, puis 3)
  à la place du choix d'élément : une seule carte, qui dit ce que le niveau apporte.
- Si tu changes de sort pendant la partie, le nouveau arrive **au même niveau**.
- Au pupitre du bac à sable : « Améliorer le sort », pour tester sans monter jusqu'au niveau 10.
- (Rangement) L'inventaire du menu Pause a maintenant son propre script, `interface/inventaire.gd` :
  le script du HUD devenait trop long (plus de 1000 lignes).

**Notions apprises**
- **Une chaîne de ressources** : chaque niveau d'un sort est un fichier, qui pointe vers le suivant
  (« Niveau Suivant »). Pour trouver le niveau 3, on suit la chaîne : niveau 1 → 2 → 3.
- **Découper un script trop long** : quand un fichier grossit, on range une partie dans un autre script,
  attaché à un nœud de la scène (ici, le nœud des onglets).

---

## Étape 59 (jalon 5) : La Boule de feu, niveaux 2 et 3

**Ce qu'on a fait**
- 🔥 **Niveau 2** : deux boules de feu en plus **tournent autour** de la première.
- 🔥 **Niveau 3** : en plus, l'**explosion est plus grande**, le sol **s'embrase** (une zone de feu de 3 s),
  et chaque boule **se divise en 3 petites boules** qui partent vers l'avant (elles ne se divisent pas).

**Notions apprises**
- **Faire tourner un objet autour d'un autre** : à chaque instant, position = centre + (cos, 0, sin) × rayon,
  avec un angle qui augmente. Quand le centre explose, les satellites continuent tout droit.
- **Ajouter « en différé »** (`add_child.call_deferred`) : pendant qu'une collision est traitée, Godot
  préfère qu'on attende la fin du calcul pour ajouter de nouvelles zones de collision.
- **Des réglages réutilisables** : « Projectiles En Orbite », « Eclats A L Impact », « Scene Zone Impact »
  sont des réglages d'attaque : une arme de jet pourrait s'en servir un jour, sans code.

---

## Étape 60 (jalon 5) : La Surcharge, niveaux 2 et 3

**Ce qu'on a fait**
- 🌩 **Niveau 2** : vitesse d'attaque +40 % (au lieu de 30), et chaque ennemi vaincu pendant l'effet le
  **prolonge de 1 s** (« +1 s » s'affiche).
- 🌩 **Niveau 3** : attaque +50 %, déplacement +40 %, et chaque ennemi vaincu le **prolonge de 2 s**.

**Notions apprises**
- **Un statut par niveau** : `surcharge_2.tres` et `surcharge_3.tres` ont la même étiquette (« tag »
  `surcharge`) mais des vitesses différentes : relancer le sort remplace l'ancien effet.
- **Prolonger un statut** : `Statuts.prolonger()` ajoute du temps à un effet déjà actif.

---

## Étape 61 (jalon 5) : La Bourrasque, niveaux 2 et 3

**Ce qu'on a fait**
- 💨 **Niveau 2** : le vent souffle sur **180°** devant toi avec **200 %** des dégâts ; ensuite, il
  **continue de souffler** devant toi une fois par seconde pendant 2 s (100 % des dégâts).
- 💨 **Niveau 3** : **160°**, **300 %** des dégâts, puis **3 souffles** (200 %).
- Les souffles suivent ta direction : tourne-toi vers les ennemis ! Ils attendent si tu roules.

**Notions apprises**
- **Un compte à rebours qui se répète** : `echos_restants` et `temps_avant_echo` ; à chaque fois que le
  temps tombe à 0, on frappe, on retire un écho et on relance le compte à rebours.
- **Une fonction pour ne pas se répéter** : `_frapper_zone()` sert au sort ET à ses échos.

---

## Étape 62 (jalon 5) : Le Torrent, niveaux 2 et 3

**Ce qu'on a fait**
- 💧 **Niveau 2** : le jet pose **2 cumuls** de Mouillé ; une orbe d'eau apparaît **derrière toi** au
  lancer, et **2 à côté** de l'ennemi touché.
- 💧 **Niveau 3** : **4 cumuls** ; 1 orbe derrière toi, **3 autour** de l'ennemi ; et **3 s après le
  lancer, toutes les orbes d'eau explosent**, chacune en 3 gouttes qui filent vers les ennemis.

**Notions apprises**
- **Prévenir quand un projectile touche** : le projectile appelle la fonction qu'on lui a donnée
  (`quand_cible_touchee`, un `Callable`) ; le lanceur de sorts s'en sert pour poser les orbes.
- **Agir sur tout un groupe** : au bout des 3 s, on prend tous les nœuds du groupe « orbes » et on
  appelle `exploser()` sur chacun.
- **Trier avec sa propre règle** : `sort_custom(_plus_proche)` range les ennemis du plus proche au plus loin.

---

## Étape 63 (jalon 5) : Des sous-onglets par élément chez le maître d'armes

**Ce qu'on a fait**
- Dans l'onglet « Sorts » du maître d'armes, une rangée de **sous-onglets** (🔥 Feu, 💨 Vent,
  ⚡ Foudre, 💧 Eau) : on ne voit que les sorts de l'élément choisi. À l'ouverture, c'est l'onglet de
  ton sort de départ.

**Notions apprises**
- **Un bouton qui reste enfoncé** : `toggle_mode = true` et `button_pressed = true` pour l'onglet ouvert.
- **`HFlowContainer`** : une rangée qui passe à la ligne toute seule quand l'écran est trop étroit
  (pratique sur téléphone).
- **Retenir un choix** : `element_affiche` garde l'onglet ouvert ; quand on choisit un sort, la liste
  est reconstruite et reste sur le même onglet.

---

## Étape 64 (jalon 5) : La Force, un cumul à la fois

**Ce qu'on a fait**
- 🧤 Gantelets de force : chaque attaque ne dépense plus **qu'un seul cumul** de Force (+30 %).
  Avec 3 cumuls, tes 3 attaques suivantes sont renforcées (au lieu d'une seule très forte).

**Notions apprises**
- **Retirer une partie des cumuls** : `Statuts.retirer_cumuls(tag, 1)` enlève un cumul ; le statut ne
  disparaît que quand il n'en reste plus.

---

## Étape 65 (jalon 5) : Pas d'expérience pour les créatures invoquées

**Ce qu'on a fait**
- Les créatures **invoquées** (loups du loup-garou et du Loup alpha, créatures du mini-boss des Ruines,
  squelettes du nécromancien) ne donnent plus **d'expérience** (elles ne donnaient déjà pas d'Essence).
  On ne peut plus monter de niveau en faisant durer un combat de boss.

**Notions apprises**
- **Régler un ennemi au moment de le créer** : avant de l'ajouter à la salle, on change ses réglages
  (`experience_donnee = 0`) : cet exemplaire-là seulement, pas la scène d'origine.

---

## Étape 66 (jalon 5) : Une brûlure moins forte

**Ce qu'on a fait**
- La **brûlure** fait **3 dégâts par seconde et par cumul** (au lieu de 5) : à 10 cumuls, 30 par
  seconde au lieu de 50.

**Notions apprises**
- **Équilibrer avec un seul nombre** : « Degats Par Seconde » du fichier `donnees/statuts/brulure.tres`
  est multiplié par le nombre de cumuls (réglage « Degats Par Cumul »).

---

## Étape 67 (jalon 5) : La difficulté monte pendant la partie

**Ce qu'on a fait**
- À chaque salle traversée, les ennemis deviennent un peu plus solides : **+3 % de PV par salle**
  (en plus du bonus de chaque monde).
- Les vagues grossissent : **un ennemi de plus par vague toutes les 5 salles**.
- Les boss ne changent pas.

**Notions apprises**
- **Un compteur pour toute la partie** : `salles_traversees` compte les salles de tous les mondes ;
  `numero_salle`, lui, repart à 1 dans chaque monde.
- **Arrondir vers le bas** : `floori(7 / 5.0)` donne 1 (une division « à virgule », puis on garde la
  partie entière).

---

## Étape 68 (jalon 5) : Le Tourbillon de feu

**Ce qu'on a fait**
- Quand le **Tourbillon** (l'attaque chargée de l'épée) porte le **feu**, il laisse au sol une **zone de
  feu** (de la taille du tourbillon, pendant 3 s) qui brûle les ennemis qui s'y trouvent.

**Notions apprises**
- **Deux réglages qui se rencontrent** : le feu a une « zone au sol » (`Element.scene_zone`), et le
  Tourbillon est une attaque « qui laisse une zone » (`Attaque.laisse_zone_element`). Ensemble : une zone
  de feu. Avec un autre élément qui aurait une zone (une flaque d'eau ?), ça marcherait tout seul.

---

## Étape 69 (jalon 5) : Deux objets pour les zones de feu

**Ce qu'on a fait**
- 🐉 **Écaille de dragon** : dans une zone de feu, tu regagnes **1 PV toutes les 0,5 s**.
- 🌋 **Cœur de volcan** : dans une zone de feu, tes **coups de feu** font **+20 % de dégâts**.
- Les deux sont à débloquer chez la Collectionneuse (35 Essence), puis 90 or chez le Shopper.

**Notions apprises**
- **Être « dans » un cercle** : la distance (vue de dessus) entre le joueur et le centre de la zone
  est plus petite que son rayon.
- **Empêcher un effet de se répéter trop vite** : `Time.get_ticks_msec()` donne l'heure du jeu en
  millisecondes ; l'Écaille retient l'heure de son dernier soin et attend 0,5 s avant le suivant
  (même si plusieurs zones se chevauchent).

---

## Étape 70 (jalon 5) : Une partie plus difficile, des boss plus coriaces

**Ce qu'on a fait**
- La difficulté monte plus vite : **+5 % de PV par salle** traversée (au lieu de 3 %), et **un ennemi
  de plus par vague toutes les 4 salles** (au lieu de 5).
- Les **boss et mini-boss** ont **50 % de PV en plus** (ex. loup-garou 1350, Vampire 1500) et se
  déplacent **environ 25 % plus vite**.

**Notions apprises**
- **Régler beaucoup de fichiers d'un coup** : la vitesse et les PV de chaque boss sont des réglages de
  leur scène (« Vitesse » du nœud racine, « Maximum » de PointsDeVie).

---

## Étape 71 (jalon 5) : Le Vampire plus rapide, et sa Pluie de sang

**Ce qu'on a fait**
- La **nuée** du Vampire est bien plus rapide (22 m/s au lieu de 14) et part plus vite.
- Une fois énervé, il a une nouvelle attaque, la **Pluie de sang** : de loin, **3 vagues de 5 orbes de
  sang** en éventail, à 0,4 s d'intervalle. Il vise de nouveau à chaque vague, et l'éventail se décale
  une vague sur deux : il faut bouger, ou rouler au bon moment.

**Notions apprises**
- **Plusieurs tirs dans une seule attaque** : la phase « active » dure 1 s ; pendant ce temps, un petit
  compte à rebours lance une vague toutes les 0,4 s (`vagues_tirees`, `temps_avant_vague`).
- **Décaler un éventail** : tourner le boss d'un demi-écart entre deux projectiles (`rotation.y`), une
  vague sur deux, place les orbes dans les trous de la vague précédente.

---

## Étape 72 (jalon 5) : Les bonus simples, toujours disponibles

**Ce qu'on a fait**
- À la montée de niveau, à côté des 2 éléments, une 3e carte **« ⭐ Général »** propose 3 bonus simples,
  tirés parmi 4 : **❤ Vigueur** (+15 PV max et 15 PV soignés), **🗡 Puissance** (+8 % de dégâts à tous
  tes coups), **👢 Agilité** (+6 % de vitesse), **⏳ Concentration** (recharge de la spéciale et du sort
  8 % plus courte).
- Ils sont **cumulables sans limite** : on peut reprendre le même autant de fois qu'on veut. L'inventaire
  (menu Pause) et le tableau de fin de partie les affichent une fois, avec « ×2 », « ×3 »…
- Une longue partie propose donc toujours des cartes. C'était le dernier point du jalon 5 ;
  l'élément Ombre est mis de côté pour le peaufinage.

**Notions apprises**
- **Une nouvelle sorte de bonus = une classe fille** : `BonusGeneral extends Bonus` remplace
  `appliquer()` (ce qu'il fait) et `est_cumulable()` (vrai : il peut revenir). Le catalogue
  (`disponibles_pour`) ne retire plus des tirages un bonus déjà pris s'il est cumulable.
- **Additionner ou multiplier** : les dégâts et la vitesse s'additionnent (+8 %, +16 %…), mais la recharge
  se multiplie (× 0,92 à chaque prise) : ainsi elle diminue de moins en moins et ne tombe jamais à zéro.
- **Un seul endroit pour tous les coups** : le bonus de dégâts est appliqué dans `Joueur.preparer_coup()`,
  par où passent l'épée, les sorts et les projectiles.
- **`Array.count(x)`** : compte combien de fois une valeur est dans une liste (pour afficher « ×3 »).

---

## Étape 73 (jalon 6, peaufinage n° 39) : De vraies chauves-souris pour la nuée du Vampire

**Ce qu'on a fait**
- On commence le **jalon 6** par les sujets de peaufinage 39 à 53. Pour l'équilibrage (Vampire, Crypte,
  Glacier, loup-garou, mini-boss), on **garde les chiffres** : on les reverra après d'autres parties.
- La nuée du Vampire n'est plus un cercle de boîtes : **12 chauves-souris** (un petit corps sombre, deux
  yeux rouges qui brillent, deux ailes qui battent) tournoient autour de lui, à des hauteurs et des
  vitesses différentes, certaines dans l'autre sens.

**Notions apprises**
- **Un pivot pour faire tourner une pièce** : chaque aile est accrochée à un nœud vide placé au bord du
  corps. En tournant ce pivot, l'aile bat comme une charnière (au lieu de tourner sur son milieu).
- **`sin()` pour un mouvement qui va et vient** : `sin(temps × vitesse + décalage)` oscille entre -1 et 1.
  Un décalage différent par chauve-souris évite qu'elles battent toutes des ailes en même temps.
- **Fabriquer une forme par le code** (`MeshInstance3D` + `BoxMesh`) : aucun fichier à importer.

---

## Étape 74 (peaufinage n° 40) : Spectres et corbeaux restent dans la salle

**Ce qu'on a fait**
- Les **spectres** traversent toujours les murs et les piliers, mais ne peuvent plus **sortir de la salle**,
  même repoussés par un coup.
- Le **corbeau** vole vraiment : il passe **au-dessus des piliers** au lieu d'être arrêté par eux,
  et reste lui aussi dans la salle.

**Notions apprises**
- **Borner une valeur** : `clampf(x, minimum, maximum)` ramène x entre les deux bornes. À chaque pas,
  la position de l'ennemi est bornée au rectangle du sol de la salle (moins une marge de 0,6 m).
- **Trouver le sol** : `Salle.limites_du_sol()` remonte les parents de l'ennemi jusqu'à un nœud « Sol »
  et lit la taille de sa forme de collision (`BoxShape3D.size`). Une fonction `static` s'appelle sur la
  classe elle-même (`Salle.limites_du_sol(...)`), sans avoir besoin d'une salle précise.
- **`Rect2`** : un rectangle en 2D (ici x et z vus de dessus) ; `grow(-0.6)` le rétrécit de 0,6 de chaque côté.

---

## Étape 75 (peaufinage n° 41) : Le coffre de statistique

**Ce qu'on a fait**
- À la fin d'une **maison de monstres**, un **coffre de statistique** apparaît (gris, au couvercle doré,
  étiquette « Statistique »). En l'ouvrant, on choisit 1 bonus parmi 3 bonus généraux : Vigueur,
  Puissance, Agilité ou Concentration (ou de l'or, ou une relance).
- Dans une **salle au trésor**, rien ne change : la maison de monstres y donne toujours 2 coffres au trésor.
- Au pupitre du bac à sable : deux boutons « Poser : Coffre » et « Poser : Coffre statistique ».

**Notions apprises**
- **Une scène héritée** : `coffre_statistique.tscn` reprend tout `coffre.tscn` (forme, ouverture,
  interaction) et ne change que quelques réglages : le catalogue, les couleurs, l'étiquette, le titre.
  Si on améliore le coffre, le coffre de statistique en profite aussi.
- **Des paramètres par défaut** : `ouvrir_tresor(catalogue, titre = "Trésor !", ...)` : sans titre
  précisé, l'écran garde « Trésor ! » ; le coffre de statistique donne le sien.

---

## Étape 76 (peaufinage n° 42) : Seuls les gros coups interrompent les ennemis

**Ce qu'on a fait**
- Avant, chaque coup interrompait l'ennemi : en frappant sans arrêt, on pouvait l'empêcher d'attaquer.
- Maintenant, seuls les **gros coups** l'interrompent : l'**attaque chargée**, la **spéciale** et le
  **dernier coup du combo**. Les autres coups (premiers coups du combo, sorts, orbes, gouttes) font leurs
  dégâts, mais l'ennemi continue son attaque : il faut esquiver.

**Notions apprises**
- **Une information de plus dans le message** : le `Coup` porte maintenant `interrompt` (vrai ou faux).
  Le joueur le remplit dans `preparer_coup()` (par où passent tous ses coups), et l'ennemi le lit dans
  `recevoir_coup()`. Les deux scripts ne se connaissent pas : ils se parlent par le coup.

---

## Étape 77 (peaufinage n° 43) : Les ennemis contournent les piliers

**Ce qu'on a fait**
- Avant, les ennemis fonçaient tout droit vers toi et restaient coincés derrière un pilier.
- Maintenant, chaque salle (et le bac à sable) calcule à son arrivée une **carte de navigation** : la
  surface où l'on peut marcher, sans les murs ni les piliers. Les ennemis y cherchent le **chemin le plus
  court** jusqu'à toi et le suivent ; il est recalculé 4 fois par seconde, puisque tu bouges.
- Spectres et corbeaux (qui traversent ou survolent les obstacles) vont toujours tout droit.

**Notions apprises**
- **La navigation de Godot** : une `NavigationRegion3D` contient un `NavigationMesh` (la surface où l'on
  peut marcher). On le « cuit » (bake) à partir des formes de collision des StaticBody3D, en gardant une
  marge de 0,5 m (le rayon d'un ennemi) autour des obstacles.
- **Demander un chemin** : `NavigationServer3D.map_get_path(carte, départ, arrivée, true)` renvoie la liste
  des points à suivre. L'ennemi vise le prochain point ; une fois à moins de 0,4 m, il passe au suivant.
- **Ne pas tout recalculer à chaque image** : le chemin est gardé 0,25 s avant d'être recalculé.

---

## Étape 78 (peaufinage n° 44 et 49) : Les ennemis sortent de terre

**Ce qu'on a fait**
- Avant, les ennemis apparaissaient d'un coup, sans prévenir, parfois juste à côté de toi.
- Maintenant, chaque ennemi **sort de terre** en 0,9 s : un **cercle de sa couleur** se resserre au sol,
  puis son corps grandit avec un petit « pop ». Pendant ce temps, il ne bouge pas, n'attaque pas et ne
  peut pas être touché.
- Les vagues apparaissent aux points d'apparition situés à **au moins 5 m** de toi (s'il y en a).
- Les **créatures invoquées** (loups, squelettes...) et les boss ont le même effet.

**Notions apprises**
- **Un état de plus, sans toucher aux autres** : tant que `temps_apparition` est positif, l'ennemi
  s'arrête au début de `_physics_process()` (« return ») : son comportement habituel ne s'exécute pas.
- **Un Tween** anime une propriété toute seule : ici la taille du corps (`scale`), après une attente
  (`tween_interval`). `TRANS_BACK` fait dépasser un peu la taille finale avant d'y revenir.
- **Un effet qui se détruit tout seul** : le cercle compte son temps et appelle `queue_free()` à la fin.

---

## Étape 79 (peaufinage n° 45 et 46) : Un archer plus malin, une vraie flèche

**Ce qu'on a fait**
- L'archer ne recule plus **dans un mur** : s'il n'a pas de place derrière lui, il part de biais.
  Le nécromancien fuit de la même façon.
- Il ne tire plus **à travers un pilier** : s'il ne te voit pas, il se déplace (en contournant
  l'obstacle) jusqu'à te voir.
- Sa flèche a enfin une **forme de flèche** : une tige en bois, une pointe rouge qui brille, des plumes.

**Notions apprises**
- **Un rayon invisible** (`PhysicsRayQueryParameters3D` + `intersect_ray`) : on demande au moteur
  physique le premier objet rencontré entre deux points. Un StaticBody3D (mur, pilier) = la vue est
  bouchée ; un autre ennemi est ignoré (on relance le rayon en l'excluant).
- **Tester une direction sur la carte de navigation** : `map_get_closest_point()` donne le point
  de la carte le plus proche. S'il est loin du point voulu, c'est qu'il y a un mur ou un pilier.
- **Essayer plusieurs directions dans l'ordre** : tout droit, puis 45°, 90°, 135° d'un côté et de l'autre.

---

## Étape 80 (peaufinage n° 47) : Le loup-garou bondit vraiment

**Ce qu'on a fait**
- Pendant sa course en cercle, le loup-garou court **penché en avant, par petits bonds** (un galop).
- Avant la ruée, il se **ramasse** : tassé et penché, prêt à bondir. Pendant le bond, il s'**étire
  presque à l'horizontale** ; en retombant, il s'**écrase** un instant puis reprend sa forme.
- Les chiffres (vitesse, dégâts, rythme) ne changent pas.

**Notions apprises**
- **Animer avec des formes simples** : sans modèle 3D, on change seulement la capsule du corps :
  son inclinaison (`rotation.x`), sa forme (`scale` : plus large et moins haute = tassée) et sa
  hauteur (`position.y`, avec `absf(sin(...))` pour des petits bonds réguliers).
- **Revenir à la normale une seule fois** : la variable `corps_anime` retient qu'on a changé l'allure
  du corps ; quand la course ou la ruée se termine, `_redresser_corps()` remet tout en place.

---

## Étape 81 (peaufinage n° 51) : Le ressenti des coups

**Ce qu'on a fait**
- **Micro-pause** : à chaque coup qui touche au corps à corps, le jeu se fige une fraction de seconde
  (un peu plus pour un gros coup, et quand tu es touché). Ça donne du poids aux coups.
- **Tremblement de l'écran** : aux gros coups, aux explosions et quand tu es touché. Une case
  « Tremblement de l'écran » dans le menu Pause permet de le couper (le réglage est sauvegardé).
- **Flash blanc** : un ennemi touché devient bien blanc un instant.
- **Ralenti** : quand le dernier ennemi d'une salle tombe (ou un boss), un court ralenti.
- Les mannequins du bac à sable ont aussi la micro-pause, pour tester.

**Notions apprises**
- **`Engine.time_scale`** règle la vitesse de tout le jeu (1 = normal, 0,3 = au ralenti). Un autoload
  (`Ressenti`) décide de cette vitesse à chaque image, d'après la fin prévue de la micro-pause et du
  ralenti, comptée en **temps réel** (`Time.get_ticks_msec()`), sinon le ralenti se ralentirait lui-même.
- **`process_mode = ALWAYS`** : un nœud qui continue de tourner même quand le jeu est en pause.
- **Trembler sans bouger la caméra** : `h_offset` et `v_offset` décalent seulement l'image ; le tremblement
  diminue tout seul et on utilise son carré (doux quand il est petit, net quand il est fort).
- **`material_overlay`** : un second matériau posé par-dessus le premier (ici un voile blanc).

---

## Étape 82 (peaufinage n° 52 et 53) : Des portes plus claires

**Ce qu'on a fait**
- Pendant sa première seconde, une porte reste **terne** (elle ne marche pas encore), puis elle
  **s'illumine** peu à peu : on voit quand elle devient utilisable.
- Si une porte s'ouvre **juste sous toi**, plus besoin d'en sortir et d'y revenir : reste **1 seconde**
  dessus. Un anneau se remplit au sol et la porte affiche « reste dessus ». Si tu en sors, l'attente
  s'annule (et tu pourras y revenir normalement).
- Les sujets 48 (Glacier : chiffres gardés) et 50 (icônes : plus tard, avec le style graphique) sont
  notés dans le peaufinage. Les sujets 39 à 53 sont tous traités.

**Notions apprises**
- **Entrer et sortir d'une zone** : une `Area3D` émet `body_entered` quand un corps y entre, et
  `body_exited` quand il en sort. En écoutant les deux, on sait si le joueur est resté dessus.
- **Un compteur qui se remplit** : `temps_dessus` augmente à chaque pas ; l'anneau grandit avec
  `scale` (de 0 à 1) ; à 1 seconde, la porte s'ouvre.

---

## Étape 83 : Les orbes d'eau soignent deux fois moins

**Ce qu'on a fait**
- Une orbe d'eau ramassée rend maintenant **2 PV** (au lieu de 4).

**Notions apprises**
- **La valeur par défaut d'un script** : la scène de l'orbe ne change pas « Soin » ; c'est donc la valeur
  écrite dans le script (`@export var soin: float = 2.0`) qui compte pour toutes les orbes.

---

## Étape 84 : Des monstres deux fois plus solides

**Ce qu'on a fait**
- Les **points de vie de tous les monstres** sont doublés, boss et mini-boss compris (ex. archer 50,
  golem 240, loup-garou 2700, Vampire 3000). Le reste (multiplicateur du monde, +5 % par salle) s'y ajoute.

**Notions apprises**
- **Les scènes héritées** : l'élémentaire de feu et celui de foudre ne changent pas les PV de
  l'élémentaire de base : en doublant la base (`elementaire.tscn`), on les double aussi.

---

## Étape 85 : L'objet Source vive

**Ce qu'on a fait**
- Nouvel objet **💙 Source vive** (90 or ; 35 Essence chez la Collectionneuse) : chaque fois que tu es
  **soigné**, une **goutte d'eau** jaillit de toi et file vers l'ennemi le plus proche (6 dégâts).
- Pour ne pas créer des dizaines de gouttes (Sangsue...), il faut au moins 0,3 s entre deux gouttes.

**Notions apprises**
- **Un nouveau crochet** : `quand_soigne(joueur, montant)` dans `Objet`. Le joueur l'appelle pour chacun
  de ses objets dans `soigner()` (par où passent tous les soins). Les autres objets n'en font rien.
- **`call_deferred`** : un soin arrive souvent pendant le calcul des collisions (une orbe ramassée) ;
  on lance la goutte juste après, quand Godot permet d'ajouter un objet qui détecte les collisions.

---

## Étape 86 : La Fureur du loup-garou

**Ce qu'on a fait**
- Chaque fois qu'un des loups invoqués par le loup-garou est vaincu, il gagne **1 cumul de Fureur** :
  **+15 % de vitesse de déplacement et d'attaque** par cumul, **10 cumuls au plus** (+150 %),
  jusqu'à la fin du combat. Il prend une teinte rouge et affiche « Fureur ! ».

**Notions apprises**
- **Un statut sur un ennemi, posé par lui-même** : la Fureur est un `Statut` comme la brûlure
  (`donnees/statuts/fureur.tres`), avec 10 cumuls et une très longue durée.
- **Un réglage de plus, utile à tous** : `vitesse_par_cumul` compte les facteurs de vitesse une fois par
  cumul (1 + 0,15 × cumuls). Et les ennemis suivent maintenant `facteur_vitesse_attaque` : leurs phases
  d'attaque (préparation, coup, récupération) passent plus vite.
- **Écouter la mort d'un autre** : en invoquant un loup, le boss branche le signal `mort` des points de
  vie du loup sur sa propre fonction `_quand_invocation_meurt()`.

---

## Étape 87 : Les tireurs se mettent à l'abri

**Ce qu'on a fait**
- Après chaque tir, l'**archer** et l'**esprit du blizzard** courent se cacher derrière le mur ou le pilier
  le plus proche, y restent 2,5 s, puis ressortent pour tirer. Le **nécromancien** fait de même après avoir
  relevé ses squelettes (3 s). S'il n'y a aucun abri près d'eux, ils gardent leurs distances comme avant.
- Rappel : depuis l'étape 77, tous les ennemis qui marchent **contournent les murs et les piliers** pour
  venir t'attaquer (calcul de chemin).
- Le document de design affiche maintenant les PV doublés des ennemis du Glacier et de la Crypte.

**Notions apprises**
- **Chercher un abri** : on essaie 64 points autour de l'ennemi (16 directions × 4 distances). On garde
  ceux qui sont sur la carte de navigation (pas dans un mur), pas trop près du joueur, et d'où un rayon
  invisible vers le joueur est **bouché** par un mur ou un pilier. Le plus proche gagne.
- **Partager une fonction** : `_vue_degagee(départ, arrivée)` sert à la fois à « est-ce que je vois le
  joueur ? » et à « cet endroit est-il caché ? ».

---

## Étape 88 : M le Maudit

**Ce qu'on a fait**
- Une nouvelle **embuscade** : quand tu touches une porte pour quitter une salle (sauf celle du boss), il y a
  **1 chance sur 20** que les portes disparaissent : « **« M le Maudit » vous attaque !** », en grand et en rouge.
- **M le Maudit** est un boss violet sombre qui garde ses distances. Ses trois attaques :
  - des **zones maudites** au sol, qui te **ralentissent** et **explosent** 3 s après leur apparition ;
  - un **rayon** continu pendant 3 s, qui te suit lentement (les piliers l'arrêtent), puis 2 s de repos ;
  - **2 à 5 téléportations** de suite, avec une **boule d'énergie** lancée sur toi à chaque fois.
- Toutes ses attaques posent l'**Anti-soin** : aucun soin pendant 4 s (renouvelé à chaque coup).
- Vaincu, il laisse un **coffre au trésor** et les portes reviennent.

**Notions apprises**
- **Un nouvel effet par les données** : l'Anti-soin est un `Statut` avec une nouvelle case `bloque_soins`.
  Il est porté par un `Element` « Malédiction » : on l'ajoute aux « Elements » de chaque attaque de M, et
  la chaîne habituelle (attaque → coup → statut) fait le reste.
- **Une fonction qui répond** : `Joueur.soigner()` renvoie maintenant vrai ou faux (le soin a-t-il eu lieu ?).
  Les orbes, les objets et la fontaine n'affichent leur « +PV » vert que si c'est vrai.
- **Attendre dans une fonction** : `await get_tree().create_timer(1.0).timeout` met la fonction en pause
  1 seconde (le temps de voir M tomber), puis elle continue : le coffre, puis les portes.
- **Réutiliser plutôt que copier** : l'ouverture des portes est devenue une fonction (`_ouvrir_portes()`),
  appelée à la fin de la salle ET après la victoire contre M.

---

## Étape 89 : Une Boule de feu plus forte, mais plus lente à revenir

**Ce qu'on a fait**
- La **Boule de feu** fait **+50 % de dégâts** (30 au lieu de 20 ; éclats du niveau 3 : 12 au lieu de 8),
  mais sa **recharge passe à 12 s** (au lieu de 4), à ses 3 niveaux.

**Notions apprises**
- **Un fichier par niveau de sort** : il faut changer les trois (`boule_de_feu.tres`, `_2`, `_3`), et la
  description du trésor de sort qui répète les chiffres.

---

## Étape 90 : La Baguette vorace raccourcit la recharge du sort

**Ce qu'on a fait**
- La **Baguette vorace** ne rend plus une utilisation : chaque ennemi que tu achèves retire de l'attente
  de ton sort **30 % de sa recharge** (Boule de feu, 12 s de recharge : 3,6 s de moins par ennemi).

**Notions apprises**
- **Faire évoluer un objet sans tout casser** : le script garde son ancien réglage (`utilisations`, mis à 0)
  et en gagne un nouveau (`reduction_recharge`). Un autre objet pourrait combiner les deux.

---

## Étape 91 : Plus de sorts dans les trésors

**Ce qu'on a fait**
- Les coffres ne proposent plus de **sorts**, seulement des **objets**. Ton sort est celui que tu as choisi
  chez le maître d'armes, pour toute la partie.
- Au pupitre du bac à sable, les 4 sorts restent dans la liste « trésors » pour pouvoir les tester.

**Notions apprises**
- **Un catalogue, c'est une liste** : retirer les sorts du fichier `catalogue_tresor.tres` suffit. Pour le
  bac à sable, un nouveau petit catalogue (`catalogue_sorts.tres`) les regroupe.

---

## Étape 92 : Le Tourbillon de feu ne laisse sa zone que s'il touche

**Ce qu'on a fait**
- Le **Tourbillon de feu** (attaque chargée de l'épée avec le feu) ne laisse plus sa zone de feu à chaque
  fois : seulement s'il **touche au moins un ennemi** (ou un mannequin dans le bac à sable).

**Notions apprises**
- **Déplacer une action au bon moment** : la zone n'est plus posée quand le coup part, mais au moment où
  il touche sa première cible (quand la liste `cibles_touchees` est encore vide).

---

## Étape 93 : Les invocations tombent avec leur boss

**Ce qu'on a fait**
- Quand un boss ou un mini-boss est vaincu, **toutes les créatures qu'il a invoquées s'effondrent** en même
  temps que lui (loups du loup-garou, créatures du mini-boss, corbeaux du Vampire...).

**Notions apprises**
- **Compléter un comportement hérité** : `Boss._mourir()` appelle d'abord `super()` (la mort habituelle d'un
  ennemi), puis fait s'effondrer chaque nœud du groupe « invocations ». Le nécromancien faisait déjà pareil
  avec ses squelettes.

---

## Étape 94 : Le combo du vent attire, puis repousse

**Ce qu'on a fait**
- Avec le **vent sur le combo**, les **deux premiers coups attirent** les ennemis vers toi, et le **troisième
  les repousse** loin (comme avant). On regroupe les ennemis, puis on les chasse d'un coup.

**Notions apprises**
- **Un recul négatif** : le recul pousse l'ennemi dans le sens du coup (du joueur vers lui). Avec une valeur
  négative, il part dans l'autre sens : vers le joueur.
- **Un réglage de l'élément** (`attraction_combo` dans `vent.tres`), lu par le joueur dans `preparer_coup()`,
  APRÈS les objets (pour qu'un objet de vent ne vienne pas l'annuler).

---

## Étape 95 : La Roulade tempête va deux fois plus loin

**Ce qu'on a fait**
- Avec l'objet **Roulade tempête**, la roulade parcourt **8 m au lieu de 4**. Elle dure aussi un peu plus
  longtemps (0,49 s au lieu de 0,35), pour ne pas devenir trop rapide à suivre des yeux.

**Notions apprises**
- **Un objet qui change une caractéristique** : en le prenant (`appliquer()`), il multiplie la `distance` et
  la `duree` du composant Roulade du joueur. Comme le joueur est recréé à chaque partie, l'effet ne dure que
  la partie.

---

## Étape 96 : Deux nouveaux objets, Marteau sonnant et Chandelle infernale

**Ce qu'on a fait**
- **🔨 Marteau sonnant** (90 or ; 35 Essence) : les **étourdissements** que tu poses sur les ennemis durent
  **2 fois plus longtemps** (la foudre : 2 s au lieu de 1).
- **🕯 Chandelle infernale** (90 or ; 35 Essence) : la **brûlure** peut monter jusqu'à **20 cumuls** au lieu
  de 10. L'étiquette au-dessus de l'ennemi affiche « Brûlure 15/20 ».

**Notions apprises**
- **Réutiliser un script d'objet** : le Marteau sonnant est un `ObjetDureeStatuts`, comme le Sablier, avec une
  case de plus (« seulement les étourdissements »).
- **Un dictionnaire** (`multiplicateurs_cumuls`) : il associe une clé (le tag du statut, `&"brulure"`) à une
  valeur (× 2). Le composant Statuts de l'ennemi le lit quand le joueur pose un malus.

---

## Étape 97 : Abandonner la partie

**Ce qu'on a fait**
- Dans le **menu Pause**, pendant une partie, un bouton **« Abandonner la partie »**. Au premier appui, il
  demande de confirmer ; au second, l'écran de fin « **Partie abandonnée** » s'affiche avec les
  statistiques, puis on revient au hub. L'Essence déjà gagnée est gardée.

**Notions apprises**
- **Une confirmation simple** : le texte du bouton change au premier appui ; le second appui (quand le texte
  est celui de la confirmation) déclenche l'abandon. Le texte est remis à zéro à chaque ouverture du menu.
- **Réutiliser l'écran de fin** : `_afficher_fin(titre, couleur)` sert pour la mort, la victoire, et l'abandon.

---

## Étape 98 : Le Vampire appelle ses corbeaux et festoie

**Ce qu'on a fait**
- La **nuée** du Vampire est encore plus rapide (32 m/s au lieu de 22) et part plus vite (0,25 s).
- Une fois énervé, deux nouveaux pouvoirs :
  - l'**Appel des corbeaux** : il devient **intangible 3 s** (presque transparent) et fait venir **5 corbeaux** ;
    il les rappelle quand il n'en reste plus ;
  - le **Festin de sang** : blessé, il se **téléporte à côté d'un de ses corbeaux** et **se régénère de
    20 PV par seconde**, jusqu'à ce que sa vie soit pleine... ou qu'un de tes coups le touche (« Festin
    interrompu ! »).

**Notions apprises**
- **Réutiliser l'invocation des boss** : les corbeaux passent par les réglages « Invocation » du boss
  (créatures, nombre, recharge). Le Vampire remplace seulement `_invoquer()` pour devenir intangible après.
- **Comparer avant et après** : pour savoir si un coup a vraiment blessé le Vampire (et pas traversé un
  corps intangible), on note sa vie avant `super(coup)`, puis on compare.
- **Une attaque « sans fin »** : la durée active du festin est très longue (999 s) ; c'est le code qui
  l'arrête (vie pleine, ou coup reçu) en passant à la récupération.

---

## Étape 99 : La maison de monstres donne un trésor

**Ce qu'on a fait**
- À la fin d'une **maison de monstres** (hors salle au trésor), c'est maintenant un **coffre au trésor** qui
  apparaît, à la place du coffre de statistique. Dans une salle au trésor : toujours 2 coffres au trésor.

**Notions apprises**
- **Changer une récompense sans toucher au code** : il suffit de changer la scène choisie dans le fichier de
  l'événement (`maison_de_monstres.tres`, réglage « Coffre Sans Tresor »).

---

## Étape 100 : L'Allonge rejoint les bonus généraux

**Ce qu'on a fait**
- L'amélioration **🎯 Allonge** (attaque chargée 50 % plus loin) est maintenant proposée derrière la carte
  **« Général »** de la montée de niveau, avec Vigueur, Puissance, Agilité et Concentration. Elle ne se
  prend qu'une fois (elle n'est pas cumulable).

**Notions apprises**
- **Une case pour ranger** : `dans_general`, cochée dans `allonge.tres`, et une fonction `est_general()` que
  le HUD utilise pour trier les bonus (les bonus généraux répondent toujours « oui »).

---

## Étape 101 : La Fureur retombe

**Ce qu'on a fait**
- La **Fureur** (+15 % de vitesse et d'attaque par cumul, 10 au plus) **perd 1 cumul toutes les 3 secondes**.
  Le loup-garou, qui gagne un cumul à chaque loup vaincu, se calme donc peu à peu.

**Notions apprises**
- **Un statut qui s'use** : un nouveau réglage, `perte_cumul_intervalle` (3 s pour la Fureur). Chaque statut
  actif garde son propre compte à rebours ; à zéro cumul, il disparaît.

---

## Étape 102 : La Surcharge électrise les coups

**Ce qu'on a fait**
- Pendant la **Surcharge**, chaque coup (arme, projectile, sort) pose **1 charge de foudre en plus** ; un coup
  qui n'avait pas la foudre la pose (1 charge). À 5 charges, l'ennemi est étourdi.

**Notions apprises**
- **Un statut qui modifie les coups de son porteur** : le statut Surcharge a maintenant un « élément des
  coups » (la foudre). Le joueur demande à ses statuts, dans `preparer_coup()`, quels éléments ajouter.

---

## Étape 103 : Le bonus Maîtrise élémentaire

**Ce qu'on a fait**
- Un 5e bonus simple derrière la carte « Général » (et dans le coffre de statistique) : **🌟 Maîtrise
  élémentaire**, **+15 % de dégâts aux sorts** et aux **effets des éléments** (brûlure, gouttes, orbes,
  éclats...). Cumulable sans limite.
- Les orbes d'eau qui touchent un ennemi passent maintenant par `preparer_coup()` comme les autres coups du
  joueur : les bonus de dégâts s'y appliquent aussi.

**Notions apprises**
- **Où appliquer un bonus** : les coups directs passent par `Joueur.preparer_coup()` (on y reconnaît un sort
  avec `par_sort`, et un effet d'élément avec `partie = -1`) ; les dégâts dans le temps passent par le
  composant Statuts de l'ennemi (`_infliger_degats`).

---

## Étape 104 : Éclat de rage et Aimant brutal

**Ce qu'on a fait**
- **💥 Éclat de rage** (90 or ; 35 Essence) : chaque fois que tu **étourdis** un ennemi, tu gagnes **1 cumul
  de Fureur** (+15 % de vitesse de déplacement et d'attaque par cumul, 10 au plus, -1 toutes les 3 s).
- **🧲 Aimant brutal** (90 or ; 35 Essence) : chaque ennemi que tu **déplaces** (repoussé ou attiré par le
  vent, la Bourrasque, la Roulade tempête, ou un coup très fort) subit **20 dégâts**.

**Notions apprises**
- **Un même statut pour tous** : la Fureur du loup-garou sert aussi au joueur ; le composant Statuts du joueur
  applique déjà les vitesses de ses statuts.
- **Un nouveau crochet** : `quand_ennemi_deplace`. Le coup de 20 dégâts n'a ni recul ni élément : il ne
  « déplace » pas, donc il ne relance pas l'objet (pas de boucle sans fin).

---

## Étape 105 : La mort du boss de monde termine la salle

**Ce qu'on a fait**
- Quand le **boss d'un monde** (loup-garou, Vampire...) tombe, **tous les ennemis encore présents**
  s'effondrent avec lui : la salle est aussitôt terminée (portail vers le monde suivant, ou victoire).
  (Les mini-boss, eux, ne font tomber que leurs propres invocations.)

**Notions apprises**
- **Passer une information de la partie au boss** : la partie dit à la salle « tu es la salle du boss »
  (`salle_du_boss`), et la salle le dit au boss qu'elle fait apparaître (`fin_de_salle_a_sa_mort`).

---

## Étape 106 : Des ralentis selon les dégâts, des gros chiffres pour les gros coups

**Ce qu'on a fait**
- Les **micro-pauses** (le jeu qui se fige un instant) sont plus discrètes : rien pour les petits coups, et
  de plus en plus longues avec les **dégâts du coup** (jusqu'à 0,07 s pour 100 dégâts). Pareil pour les
  coups reçus et pour le tremblement de l'écran.
- Les **chiffres de dégâts** grandissent avec les dégâts : un coup de 150 s'affiche 2,2 fois plus grand.

**Notions apprises**
- **Une règle « proportionnelle »** : `(dégâts - seuil) / (très gros - seuil)`, bornée entre 0 et 1, donne
  une « force » qui multiplie la durée de la pause, le tremblement ou la taille du texte.

---

## Étape 107 : Le Combat doré

**Ce qu'on a fait**
- Un nouveau type de salle dans les 3 mondes : le **Combat doré** (porte dorée). C'est un combat difficile
  (plus d'ennemis, expérience × 1,5), mais ses ennemis lâchent **2 fois plus d'or**.

**Notions apprises**
- **Un type de salle = un fichier** : `combat_dore.tres` est une copie de `combat_difficile.tres` avec un
  réglage de plus, `multiplicateur_or`, appliqué par la salle à chaque ennemi qu'elle fait apparaître. On
  l'ajoute ensuite à la liste « Types Au Choix » de chaque monde.

---

## Étape 108 : Le coffre-fort de Midas

**Ce qu'on a fait**
- Une **salle spéciale** : le **Coffre-fort de Midas** (porte dorée). Une fois sur vingt, elle remplace une
  des portes (jamais celle du boss). Pas de combat : **2 coffres au trésor**, et le **trésor de Midas**, un
  coffre doré qui laisse choisir **n'importe quel objet** des trésors (pas encore possédé), dans une liste.
- Une **boîte de dialogue** réutilisable (titre, message, boutons) : elle sert à cette liste, et servira au
  Parieur.
- Au pupitre du bac à sable : « Poser : Coffre midas ».

**Notions apprises**
- **Une salle spéciale par les données** : la partie a une liste « Types Speciaux » ; chaque type a sa
  « Chance Speciale » (0,05). Après le tirage habituel des portes, chaque salle spéciale tente sa chance.
- **Une scène héritée de plus** : `coffre_midas.tscn` reprend le coffre, avec « Tout Proposer » coché et une
  boîte de dialogue au lieu de l'écran des 3 cartes.

---

## Étape 109 : La salle du Parieur

**Ce qu'on a fait**
- Une nouvelle **salle spéciale** (une fois sur vingt derrière une porte) : **le Parieur** te propose une
  partie de **pierre-feuille-ciseaux**.
  - Tu gagnes : **1 trésor**, ou **quitte ou double** (2 trésors... ou 3 mini-boss).
  - Il gagne : **2 mini-boss** surgissent ; vaincus, il propose une **revanche** (2 trésors ou 3 mini-boss),
    ou tu pars sans rien. Les 3 mini-boss vaincus rapportent aussi 2 trésors.
- Pendant les combats, les portes disparaissent, puis reviennent.

**Notions apprises**
- **Une machine à états** : le Parieur retient où on en est (`Etape` : accueil, combat, revanche, fini) et
  ce qui se joue (`Enjeu` : première manche ou quitte ou double). Chaque bouton de la boîte de dialogue
  appelle la fonction de l'étape suivante.
- **Qui gagne ?** `(joueur - parieur + 3) % 3` vaut 1 quand le joueur gagne : c'est le reste de la division
  (« modulo ») qui fait « tourner » Pierre → Feuille → Ciseaux → Pierre.
- **Compter les vaincus** : chaque mini-boss prévient le Parieur à sa mort (signal `mort`) ; à zéro, les
  portes reviennent.

**Correction (étape 109)** : la version web refusait le script du Parieur : une constante (`const`) ne peut
pas être fabriquée par un appel comme `PackedStringArray([...])`. On écrit maintenant une liste typée,
`const COUPS: Array[String] = ["Pierre", "Feuille", "Ciseaux"]`, convertie au moment de s'en servir.

---

## Étape 110 : M le Maudit, plus généreux et plus insaisissable

**Ce qu'on a fait**
- **M le Maudit** rapporte **2 fois plus d'expérience** (120 au lieu de 60).
- Ses **téléportations** vont maintenant de **2 à 8** de suite (au lieu de 2 à 5).

**Notions apprises**
- **Penser aux durées liées** : 8 téléportations espacées de 0,6 s prennent 4,8 s ; la « durée active » de
  l'attaque passe donc de 4 à 5,5 s pour qu'elles aient toutes le temps de partir.

---

## Étape 111 : Puissance pour l'arme seulement ; des cartes d'éléments plus courtes

**Ce qu'on a fait**
- Le bonus **🗡 Puissance** ne renforce plus que les **coups de l'arme** (corps à corps et arme de jet).
  Les sorts et les effets des éléments ont leur propre bonus : la Maîtrise élémentaire.
- À la montée de niveau, la carte d'un **élément** n'explique plus ce qu'il fait (nom et nombre
  d'améliorations seulement) : l'explication sera dans le **Lexique** du menu Pause.

**Notions apprises**
- **« sinon »** (`else`) : un coup est soit un coup de l'arme (Puissance), soit un sort ou un effet
  d'élément (Maîtrise élémentaire), jamais les deux.

---

## Étape 112 : Un ennemi vaincu emporte ses attaques

**Ce qu'on a fait**
- Quand un ennemi meurt, ses **projectiles encore en vol** (flèches, orbes de sang, boules d'énergie...) et
  ses **effets au sol** (zones maudites, ondes de choc) **disparaissent** aussitôt.

**Notions apprises**
- **Retrouver ce qu'un ennemi a lancé** : chaque projectile ou effet retient sa « source ». À sa mort,
  l'ennemi parcourt les groupes (projectiles, effets des ennemis) et supprime ceux dont il est la source.

---

## Étape 113 : L'Anneau des marées

**Ce qu'on a fait**
- Nouvel objet **💍 Anneau des marées** (90 or ; 35 Essence) : quand le **dernier coup du combo** touche un
  ennemi, **3 gouttes d'eau** jaillissent de lui (pour chaque ennemi touché) et filent vers les ennemis
  les plus proches.

**Notions apprises**
- **Une information de plus sur le coup** : `Coup.numero` (sa place dans le combo), rempli par
  `preparer_coup()`, pour que les objets sachent si c'est le dernier coup.

---

## Étape 114 : Trois nouvelles améliorations d'élément

**Ce qu'on a fait**
- **💎 Marée haute** (eau) : gouttes et orbes d'eau **+20 %** de dégâts.
- **☀ Fournaise** (feu) : brûlure **+20 %**.
- **💜 Haute tension** (foudre) : éclairs de l'Arc électrique **+20 %**.
  Elles apparaissent à la montée de niveau, avec les autres améliorations de leur élément.

**Notions apprises**
- **Étiqueter des attaques** : une « Categorie » sur une Attaque (&"eau" pour l'éclaboussure des gouttes et
  le coup de l'orbe) permet à une amélioration de les reconnaître, sans connaître chaque fichier.
- **Deux dictionnaires chez le joueur** : multiplicateurs par catégorie d'attaque et par statut. Le joueur
  les applique dans `preparer_coup()`, le composant Statuts dans les dégâts dans le temps.

---

## Étape 115 : Le voyageur D.D et Zango le Dozo

**Ce qu'on a fait**
- Deux nouveaux personnages dans le **hub** :
  - **le voyageur D.D** : il liste tous les objets ; tu peux en **retirer jusqu'à 3** de tes parties (on ne
    les trouve plus nulle part). Ta sélection est sauvegardée et tu peux la changer quand tu veux ;
  - **Zango le Dozo** : son **bestiaire** donne les PV et l'expérience de chaque ennemi, classés par monde,
    avec une page « Partout » pour M le Maudit.

**Notions apprises**
- **Sauvegarder une liste** : les chemins des objets retirés sont rangés dans le fichier de progression
  (`ObjetsRetires`, des fonctions `static`). Le catalogue les saute quand il propose des objets.
- **Lire une scène sans l'afficher** : pour connaître les PV d'un ennemi, Zango fabrique l'ennemi
  (`instantiate()`), lit ses réglages, puis le détruit aussitôt (`free()`), sans jamais l'ajouter au jeu.

---

## Étape 116 : Le Lexique

**Ce qu'on a fait**
- Le menu Pause a un 3e onglet, **« Lexique »** : les commandes, les gros coups, les niveaux, l'or, l'Essence,
  la difficulté, les **éléments**, les **statuts**, les **salles**, les **événements**, les **personnages du
  hub**, les **bonus et objets**.
- La description des éléments (enlevée des cartes de la montée de niveau) est maintenant ici.
- Il sera complété à chaque nouveauté du jeu.

**Notions apprises**
- **Des données plutôt que du code** : chaque explication est une petite ressource (`EntreeLexique` :
  catégorie, titre, emoji, texte) rangée dans `donnees/lexique.tres`. L'onglet se construit tout seul
  à partir de cette liste ; ajouter une explication, c'est ajouter une entrée.

**Correction (étape 115)** : la version web refusait le script de Zango : en parcourant une copie de liste
(`duplicate()`), Godot ne sait plus le type des éléments ; on l'écrit donc nous-mêmes
(`for scene: PackedScene in ...`, `var ennemi: Node = ...`).

---

## Étape 117 : Zango répond

**Ce qu'on a fait**
- Zango ne répondait pas : la version web refusait son script (erreur de typage corrigée juste après
  l'étape 116). Sans script, le personnage s'affiche avec son invite, mais rien n'écoute le bouton.
- Il est aussi un peu déplacé : sa zone de discussion touchait celle du maître d'armes, et un appui
  près des deux pouvait les déclencher ensemble.

**Notions apprises**
- **Un script refusé ne fait pas planter la scène** : le nœud est là, ses enfants aussi (l'invite
  « E ou B : parler » s'affiche), mais son code ne tourne pas. Quand un personnage « ne répond pas »,
  il faut d'abord chercher une erreur de script dans le journal (log) du jeu.

---

## Étape 118 : Le Baume du guérisseur

**Ce qu'on a fait**
- Nouvel objet **🩹 Baume du guérisseur** (coffres, Shopper ; 35 Essence chez la Collectionneuse) :
  chaque soin reçu rend **1 PV de plus**. Le « +PV » vert affiche le vrai total.

**Notions apprises**
- **Une fonction qui renvoie plus qu'un oui/non** : `Joueur.soigner()` renvoyait « vrai » si le soin avait
  eu lieu. Elle renvoie maintenant **le nombre de PV rendus** (0 s'il n'a pas eu lieu). Ceux qui soignent
  affichent ce nombre : ils n'ont pas besoin de connaître le Baume pour afficher le bon chiffre.

---

## Étape 119 : La Souplesse

**Ce qu'on a fait**
- Nouveau bonus général **🌿 Souplesse** (carte « Général » et coffre de statistique) : la roulade est
  **20 % plus rapide** : même distance, parcourue en moins de temps. Cumulable (+20 %, +40 %...).

**Notions apprises**
- **Diviser plutôt que modifier** : la roulade garde sa durée de base (`duree`) et une `rapidite`
  (1,2 = 20 % plus vite). Sa vraie durée est `duree / rapidite`. Les objets qui changent la durée
  (Roulade tempête) et ce bonus ne se gênent pas, dans n'importe quel ordre.

---

## Étape 120 : Deux salles au lieu du Combat doré

**Ce qu'on a fait**
- Le Combat doré est séparé en deux salles distinctes, dans les trois mondes :
  - **Combat doré** : les ennemis lâchent **2 fois plus d'or** ;
  - **Combat de sagesse** (porte bleu clair) : ils rapportent **1,5 fois plus d'expérience**.
- Les deux ont autant d'ennemis qu'un combat normal (le Combat difficile reste celui qui en a plus).

**Notions apprises**
- **Une salle = un fichier** : chaque type de salle (`TypeSalle`) est une ressource avec ses réglages
  (vagues, multiplicateurs d'or et d'expérience, poids pour le tirage). Créer une salle, c'est copier
  un fichier, changer quelques nombres, et l'ajouter à la liste `types_au_choix` du monde.

---

## Étape 121 : Des cartes d'élément plus courtes

**Ce qu'on a fait**
- Les 12 bonus d'élément (Combo de feu, Vague chargée, Spéciale d'eau...) n'ont plus qu'une phrase :
  ce qu'ils font. Le détail des statuts (Brûlure, charges de foudre, Mouillé) est dans le **Lexique**.

**Notions apprises**
- **Un texte à un seul endroit** : le détail d'un statut était recopié dans 3 cartes ; s'il changeait,
  il fallait penser à corriger les 3. Maintenant il n'est écrit qu'une fois, dans le Lexique.

---

## Étape 122 : Les familles d'objets

**Ce qu'on a fait**
- Chaque objet appartient à une **famille** : **Feu**, **Eau**, **Vent**, **Foudre** ou **Neutre**.
- Elle est écrite sur sa carte (« OBJET · FEU »), l'onglet « Objets » du menu Pause range les objets par
  famille (un titre par famille), et le voyageur D.D les liste dans cet ordre (« Feu · 👢 Bottes de braise »).

**Notions apprises**
- **Réutiliser une ressource** : la famille d'un objet est simplement l'**élément** (`feu.tres`...) ; son nom
  et son emoji servent au titre. « Neutre » = pas d'élément (la case reste vide).
- **Trier avec sa propre règle** : `sort_custom()` reçoit une petite fonction qui dit si `a` passe avant `b`
  (ici : d'abord le rang de la famille, puis le nom).

---

## Étape 123 : Des ennemis 20 % plus solides

**Ce qu'on a fait**
- Les **points de vie de tous les ennemis** augmentent de **20 %**, boss de monde, mini-boss et M le Maudit
  compris (ex. ennemi de base 96, archer 60, golem 288, loup-garou 3240, Vampire 3600, M le Maudit 1200).
  Le multiplicateur du monde et le +5 % par salle s'y ajoutent toujours. Le bestiaire de Zango suit tout seul.

**Notions apprises**
- **Changer un réglage dans beaucoup de fichiers** : chaque ennemi a ses PV dans sa scène (nœud
  `PointsDeVie`, réglage `maximum`). Un petit programme les a tous multipliés par 1,2 d'un coup ;
  les scènes héritées (élémentaires de feu et de foudre) suivent leur scène de base.

---

## Étape 124 : Des ennemis qui frappent plus fort au fil de la partie

**Ce qu'on a fait**
- Les **dégâts des ennemis** montent de **+2 % par salle traversée** : à peine visible d'une salle à
  l'autre, mais +12 % au premier boss et +40 % vers la 20e salle. Tous les ennemis sont concernés (boss,
  mini-boss, M le Maudit, créatures invoquées), et tous leurs dégâts (coups, flèches, zones, brûlures...).
- Le Lexique (« La difficulté ») et le bestiaire de Zango le disent.

**Notions apprises**
- **Un seul endroit pour appliquer une règle** : chaque ennemi garde son `multiplicateur_degats`, mais c'est
  le **joueur** qui l'applique quand il est touché (`recevoir_coup`). Ainsi, toutes les attaques (épée,
  flèche, onde de choc, zone maudite...) sont concernées sans modifier chacune d'elles.
- **`is_instance_valid()`** : vérifie qu'un nœud existe encore (une brûlure peut durer après la mort de
  l'ennemi qui l'a posée).

---

## Étape 125 : Une récompense après le boss d'un monde

**Ce qu'on a fait**
- Quand le boss d'un monde est vaincu (Ruines, Glacier), un **coffre de statistique** apparaît devant le
  portail : il propose **un bonus général au choix** (Vigueur, Puissance, Souplesse...).

**Notions apprises**
- **Réutiliser une scène** : ce coffre existait déjà (fin d'une maison de monstres). La partie a juste un
  nouveau réglage, `scene_coffre_boss`, rempli dans `partie.tscn` avec cette scène.

---

## Étape 126 : La Fureur retombe moins vite

**Ce qu'on a fait**
- La Fureur perd toujours **1 cumul toutes les 3 s**, mais **chaque cumul gagné relance ces 3 s** : un cumul
  tout juste gagné ne peut plus retomber aussitôt.
- Le **loup-garou** gagne **2 cumuls de Fureur** par loup vaincu (au lieu d'1) : il faut d'autant plus viser
  le boss que ses loups.

**Notions apprises**
- **Un compte à rebours qu'on relance** : chaque statut actif garde son `temps_avant_perte`. Avant, il
  tournait sans s'arrêter : un cumul gagné à 2,9 s pouvait être perdu à 3 s. Maintenant, chaque gain le
  remet à 3 s.
- **Un nouveau réglage plutôt qu'un chiffre écrit dans le code** : `Boss.cumuls_fureur_par_invocation`
  (1 par défaut, 2 dans `loup_garou.tscn`).

---

## Étape 127 : La Surcharge change la vitesse en dégâts

**Ce qu'on a fait**
- Pendant la **Surcharge**, tous tes coups gagnent **10 % de ta vitesse de déplacement en dégâts** :
  à 30 % de vitesse en plus (la Surcharge seule), **+13 % de dégâts** ; avec l'Agilité ou la Fureur, plus.
  Les 3 niveaux du sort en profitent.

**Notions apprises**
- **Calculer une valeur à un seul endroit** : la vitesse de déplacement du joueur (bonus d'Agilité × statuts)
  est maintenant donnée par `_facteur_vitesse_deplacement()`. La marche et le bonus de dégâts l'utilisent
  tous les deux : ils ne peuvent pas « se désaccorder ».

---

## Étape 128 : Trois prises pour Marée haute, Fournaise et Haute tension

**Ce qu'on a fait**
- **Marée haute**, **Fournaise** et **Haute tension** peuvent être choisies **3 fois** chacune à la montée de
  niveau. Chaque prise ajoute **+20 %** (+20 %, puis +40 %, puis +60 %). Après la 3e, elles ne sont plus
  proposées. L'inventaire affiche « ×2 », « ×3 ».

**Notions apprises**
- **Compter dans une liste** : `bonus_obtenus.count(self)` dit combien de fois le joueur a pris ce bonus.
  La fonction `est_disponible()` de ces améliorations le compare à `prises_max` (3).
- **Additionner plutôt que multiplier** : 1,2 × 1,2 × 1,2 donnerait +73 % ; on ajoute +0,2 à chaque prise
  pour arriver à +60 %, plus simple à comprendre.

---

## Étape 129 : L'épée perd le Revers et le Fauchage

**Ce qu'on a fait**
- Les coups **Revers** et **Fauchage** sont supprimés de l'épée.
- Le combo de départ n'a plus que **2 coups : Taille, puis Coup puissant**. Le 3e emplacement se remplit
  chez le **maître d'armes**, avec un coup débloqué (Fente, Moulinet, Écrasement, puis les nouveaux coups
  des étapes suivantes).

**Notions apprises**
- **Supprimer un fichier sans casser la sauvegarde** : le combo choisi est sauvé sous forme de chemins de
  fichiers (`res://donnees/armes/epee/revers.tres`...). Au chargement, `Progression.combo_choisi()` ne garde
  que les chemins qui correspondent à un coup débloqué : un fichier disparu est simplement ignoré. Une
  sauvegarde « Taille, Revers, Coup puissant » devient donc « Taille, Coup puissant ».
- **`git rm`** : supprime un fichier ET dit à git de noter cette suppression dans le prochain commit.

---

## Étape 130 : Nouveau coup d'épée, la Percée

**Ce qu'on a fait**
- **Percée** (débloquée à **320 utilisations**) : un estoc en ligne droite, **4 m de long et 0,8 m de large**,
  qui touche **tous les ennemis alignés**. 11 dégâts, un peu lent à partir.
- Chez le maître d'armes, un coup qui a un effet spécial l'affiche en 3e ligne (« Touche tous les ennemis
  alignés. »), et un coup en ligne affiche « 11 dégâts · ligne de 4 m ».

**Notions apprises**
- **Réutiliser un réglage existant** : la zone en rectangle (`largeur_rectangle`) servait déjà à la morsure
  du loup-garou. La Percée n'a demandé **aucun nouveau code** de combat : juste un fichier
  `donnees/armes/epee/percee.tres` et une ligne dans `epee.tres`. C'est l'intérêt des données (« data-driven »).
- **Un nouveau champ de texte** : `Attaque.description` (vide pour les coups simples).

---

## Étape 131 : Nouveau coup d'épée, la Marque élémentaire

**Ce qu'on a fait**
- **Marque élémentaire** (débloquée à **400 utilisations**) : un coup faible (**5 dégâts**) qui pose
  **2 cumuls de plus** de chaque élément du combo (3 au lieu de 1). La brûlure monte vite, le Mouillé
  éclate plus tôt, les charges de foudre étourdissent plus vite.
- Sans élément sur le combo, il ne pose rien : c'est un vrai choix de le prendre.

**Notions apprises**
- **Encore un coup sans nouveau code** : le réglage `cumuls_en_plus` existait déjà (pour le Torrent niv. 2).
  `Attaque.creer_coup()` le recopie dans le coup, pour chaque élément de l'attaque ; l'ennemi touché
  pose alors 1 + 2 cumuls.

---

## Étape 132 : Nouveau coup d'épée, l'Onde tranchante

**Ce qu'on a fait**
- **Onde tranchante** (débloquée à **500 utilisations**) : la lame lance une **onde** en forme de croissant,
  qui **traverse les ennemis** sur 6 m (7 dégâts chacun). Elle porte les éléments du combo : une épée de feu
  enflamme à distance.
- Nouvelle petite scène : `acteurs/projectiles/onde_tranchante.tscn` (3 plaques claires et transparentes).

**Notions apprises**
- **Une épée qui tire** : un coup d'épée peut lancer un projectile, comme l'arme de jet. Il suffit de
  remplir `scene_projectile` dans le fichier du coup. Le code du combat sait déjà le faire.
- **`Transform3D` dans une scène** : les 9 premiers nombres disent comment l'objet est tourné, les 3
  derniers où il est placé. Les deux « ailes » sont tournées de 25° pour dessiner un croissant.
- **La transparence** : `transparency = 1` (alpha) dans le matériau, et une couleur dont le 4e nombre
  (0,75) dit l'opacité.

---

## Étape 133 : Nouveau coup d'épée, la Double entaille

**Ce qu'on a fait**
- **Double entaille** (débloquée à **600 utilisations**) : **2 frappes** rapides dans le même coup
  (2 × 6 dégâts). La lame fait l'aller, puis le retour. Chaque frappe pose l'élément du combo et réveille
  les objets « à chaque coup » (Fiole d'averse, Arc électrique...).
- Nouveau réglage des coups : **Nombre Frappes** (1 par défaut).

**Notions apprises**
- **Couper un temps en parts égales** : pendant le moment où le coup touche, on calcule
  `progression × nombre de frappes` (de 0 à 2) ; sa partie entière (0 ou 1) dit quelle frappe est en cours.
  Quand elle change, on vide la liste des cibles déjà touchées : chacune peut être touchée une 2e fois.
- **Un drapeau de plus** : avant, « la liste est vide » voulait dire « 1re cible touchée » (pour compter une
  utilisation). Avec 2 frappes, la liste se vide en cours de route : on garde donc à part un booléen
  `attaque_a_touche`, pour ne compter qu'une utilisation par coup.
- **L'opérateur `%` (modulo)** : `frappe % 2 == 0` veut dire « frappe paire » (l'aller), sinon le retour.

---

## Étape 134 : Nouveau coup d'épée, la Retraite tranchante

**Ce qu'on a fait**
- **Retraite tranchante** (débloquée à **700 utilisations**) : une frappe en arc large (140°, 9 dégâts)
  pendant laquelle le personnage **recule de 2,5 m**. On frappe, et on est déjà hors de portée de la riposte.

**Notions apprises**
- **Un nombre négatif pour aller dans l'autre sens** : `avancee` multiplie la direction du regard. Avec
  `-2.5`, la vitesse est tournée vers l'arrière. Le code ne l'acceptait que si elle était plus grande que 0 ;
  il suffisait d'écrire `!= 0.0` (« différent de 0 »).
- **`maxf(a, b)`** : le plus grand des deux nombres. `maxf(avancee, 0.0)` évite de dessiner au sol un
  « couloir de charge » à l'envers.

---

## Étape 135 : Nouveau coup d'épée, le Coup de pommeau

**Ce qu'on a fait**
- **Coup de pommeau** (débloqué à **850 utilisations**) : un tout petit coup (4 dégâts, 1,5 m) qui
  **étourdit 0,6 s**. Les ennemis qui résistent aux interruptions (boss, mini-boss, golem de glace) ne sont
  pas étourdis. L'**Éclat de rage** donne de la Fureur à chaque étourdissement, et le **Marteau sonnant**
  le fait durer 2 fois plus (1,2 s).
- Nouveau réglage des coups : **Statut Pose** (et sa durée). Le Lexique (Étourdi) en parle.

**Notions apprises**
- **Réutiliser un statut** : on n'a pas créé de nouvel « étourdissement ». Le coup pose le statut Étourdi
  déjà utilisé par la foudre (`donnees/statuts/etourdi.tres`). Tout ce qui réagit à l'Étourdi (objets,
  statistiques, étiquette au-dessus de l'ennemi) marche donc tout seul.
- **Éviter de « cacher » une variable** : dans `Ennemi`, une variable s'appelle déjà `attaque` (l'attaque
  de l'ennemi). Dans la nouvelle fonction, on nomme celle du coup `son_attaque`, pour ne pas les confondre.

---

## Étape 136 : Nouveau coup d'épée, la Traversée

**Ce qu'on a fait**
- **Traversée** (débloquée à **1000 utilisations**) : le personnage fait une **roulade invincible** vers
  l'ennemi le plus proche devant lui (jusqu'à 5 m), **passe à travers** et atterrit **dans son dos**. Il se
  retourne aussitôt et frappe (**15 dégâts**, arc de 140°). Sans ennemi devant, il roule de 3 m, puis frappe
  vers l'arrière.
- Les murs arrêtent toujours la roulade (on ne traverse que les ennemis).
- Nouveaux réglages des coups : **Traverse La Cible**, **Portee Traversee**, **Roulade Sans Cible**.

**Notions apprises**
- **Les exceptions de collision** : `add_collision_exception_with(autre)` dit à un corps d'ignorer un autre
  corps. On l'ajoute dans les deux sens (joueur → ennemi et ennemi → joueur), pour chaque ennemi, au
  début de la roulade ; on les retire toutes à la fin du coup (`remove_collision_exception_with`).
- **Toujours « ranger » ce qu'on a changé** : invulnérabilité et exceptions sont retirées à la fin du coup,
  mais aussi si le coup est interrompu (changement de salle, mort). Sinon le joueur pourrait rester
  invincible, ou traverser les ennemis pour toujours.
- **Atterrir derrière un gros ennemi** : on lit le rayon de sa forme de collision (une capsule de 0,9 m
  pour un boss, 0,45 m pour un ennemi normal) pour savoir où se poser.
- **`atan2()` pour se retourner** : regarder dans une direction `d`, c'est `atan2(-d.x, -d.z)` ; regarder
  dans la direction opposée, c'est `atan2(d.x, d.z)`.

---

## Étape 137 : Plus de Combat de sagesse

**Ce qu'on a fait**
- Les salles **Combat de sagesse** (expérience × 1,5) sont supprimées des 3 mondes, et du Lexique.
  Le **Combat doré** (or × 2) reste.

**Notions apprises**
- **Retirer un type de salle** : chaque monde (`donnees/mondes/*.tres`) a une liste `types_au_choix`.
  On enlève la salle de cette liste, puis la ligne `ext_resource` qui la chargeait, et enfin le fichier
  lui-même (`git rm`). Si on oubliait la liste, Godot chercherait un fichier qui n'existe plus.

---

## Étape 138 : Le téléporteur du trésor ne promet plus de sort

**Ce qu'on a fait**
- Au-dessus du téléporteur d'une **salle au trésor**, le texte dit maintenant « Des ennemis gardent un
  trésor (un objet) ». Les trésors ne donnent plus de sorts depuis longtemps : le texte était resté.

**Notions apprises**
- **Un texte dans les données** : la phrase affichée au-dessus d'une porte est la `description` du type de
  salle (`donnees/salles/tresor.tres`, et ses copies du Glacier et de la Crypte). La changer ne demande
  aucun code.

---

## Étape 139 : La zone du Tourbillon de feu brûle 4 fois moins vite

**Ce qu'on a fait**
- La zone de feu laissée par l'**attaque chargée** (Tourbillon de feu) pose un cumul de brûlure
  **toutes les 2 s** au lieu de toutes les 0,5 s. Les autres zones de feu (Boule de feu niv. 3, Bottes de
  braise) ne changent pas.
- L'**Écaille de dragon** soigne toujours toutes les 0,5 s dans cette zone.

**Notions apprises**
- **Une scène héritée pour une variante** : `zone_feu_tourbillon.tscn` reprend `zone_feu_large.tscn`
  (même taille, même durée) et ne change qu'un réglage (`intervalle = 2.0`). L'élément Feu pointe
  maintenant vers cette variante pour le Tourbillon.
- **Deux comptes à rebours au lieu d'un** : la zone avait un seul minuteur, pour brûler les ennemis ET
  prévenir le joueur (soin de l'Écaille). En le ralentissant, on aurait aussi ralenti le soin. On les a
  donc séparés : `intervalle` (ennemis) et `intervalle_joueur` (joueur).

---

## Étape 140 : La brûlure fait 2 fois moins de dégâts

**Ce qu'on a fait**
- La **Brûlure** fait **1,5 dégât par seconde et par cumul** (au lieu de 3) : 15 par seconde à 10 cumuls.
  C'est vrai pour tout le monde : les ennemis que tu brûles, et toi quand un élémentaire de feu te touche.
- Le Lexique donne maintenant le chiffre.

**Notions apprises**
- **Un seul chiffre pour tout le monde** : le statut Brûlure est un seul fichier
  (`donnees/statuts/brulure.tres`), utilisé par l'élément Feu du joueur comme par les ennemis de feu.
  Changer `degats_par_seconde` change donc toutes les brûlures du jeu d'un coup.

---

## Étape 141 : Estoc de foudre et Tourbillon de foudre renforcés

**Ce qu'on a fait**
- **Estoc de foudre** (bonus de la spéciale) : si l'attaque spéciale **achève un ennemi**, elle est
  **prête aussitôt** (« Spéciale prête ! »). On peut enchaîner les estocs tant qu'on achève quelqu'un.
- **Tourbillon de foudre** (bonus de l'attaque chargée) : quand elle part, un **éclair** tombe du ciel sur
  **chaque ennemi déjà chargé de foudre**, même à l'autre bout de la salle, et lui ajoute **1 charge**.
  Avec 4 charges, l'éclair l'étourdit.

**Notions apprises**
- **Un bonus qui règle l'attaque** : un bonus d'élément ajoute déjà l'élément aux attaques d'une partie
  du set. Il peut maintenant aussi allumer des réglages de ces attaques (`recharge_rendue_si_victoire`,
  `element_eclair`). Comme le joueur travaille sur une **copie** de son arme, tout repart de zéro à la
  partie suivante.
- **Savoir si un coup a achevé l'ennemi** : après le coup, on regarde l'état de l'ennemi
  (`ennemi.etat == Ennemi.Etat.MORT`).
- **Chercher dans tout un groupe** : `get_nodes_in_group("ennemis")` donne tous les ennemis de la salle,
  où qu'ils soient ; `statuts.cumuls_de(...)` dit combien de charges de foudre chacun porte.

---

## Étape 142 : Une notification discrète pour les nouveaux coups

**Ce qu'on a fait**
- Quand un coup d'arme se débloque en partie, son nom s'affiche **en haut à droite** (« Nouveau coup :
  Percée ») pendant 3 s, puis s'efface en douceur. Plus de grand message au milieu de l'écran.
- Il reste une **petite icône « ⚔ ! »** dans ce coin, et dans le hub un **« ! » jaune flotte au-dessus du
  maître d'armes**. Les deux disparaissent dès qu'on ouvre son menu, où le nouveau coup est marqué **✨**.
- C'est **sauvegardé** : si tu quittes le jeu avant d'aller voir le maître d'armes, le « ! » est encore là
  la fois suivante.

**Notions apprises**
- **Un nœud qui se débrouille seul** : `notification_nouveaute.gd` se branche lui-même sur les signaux de
  la Progression (`coup_debloque`, `nouveautes_changees`). Le HUD n'a qu'à le contenir : son script
  (près de la limite des 1000 lignes) a même perdu quelques lignes.
- **Un signal pour prévenir tout le monde** : quand la liste des nouveautés change, `nouveautes_changees`
  est émis ; l'icône du HUD et le « ! » du maître d'armes l'écoutent et se mettent à jour.
- **Un Tween** : `create_tween()` enchaîne une attente (3 s), puis un fondu de l'opacité (`modulate:a`
  jusqu'à 0), puis cache le texte.

---

## Étape 143 : Des améliorations qui se débloquent pendant la partie

**Ce qu'on a fait**
- Certaines améliorations ne sont plus proposées dès le niveau 2 : il faut d'abord prendre d'autres bonus
  pendant la partie. Exemples : **Souplesse** n'arrive qu'après **3 Agilité**, **Ressac** qu'après
  **Vague chargée**, **Fournaise** qu'après **2 bonus de feu** (n'importe lesquels).
- Sur la carte d'une amélioration ainsi débloquée, une ligne « ✨ Débloqué par : 👢 Agilité × 3 »
  explique d'où elle vient.

**Notions apprises**
- **Un prérequis décrit par des données** : chaque bonus a un groupe « Prérequis » dans l'Inspecteur
  (`bonus_requis` + `prises_requises`, ou `element_des_bonus_requis` + `nombre_bonus_element_requis`).
  Ajouter une branche à l'arbre = remplir ces cases, sans toucher au code.
- **Compter dans une liste** : `joueur.bonus_obtenus.count(agilite)` dit combien de fois le joueur a pris
  Agilité pendant la partie.
- **Une fonction que chaque classe remplace** : `element_du_bonus()` renvoie `null` dans `Bonus` ;
  `BonusElement` la remplace pour donner l'élément qu'il pose, `Amelioration` celui qu'elle demande. Le HUD
  n'a plus besoin de tester lui-même chaque sorte de bonus.

---

## Étape 144 : Les exploits débloquent les achats de la Collectionneuse

**Ce qu'on a fait**
- La plupart des choses de la Collectionneuse demandent maintenant un **exploit**, réussi en jouant.
  Exemple : **se soigner de 100 PV avec les orbes d'eau** rend **Source vive** achetable.
- Tant que l'exploit n'est pas réussi, la chose est un **mystère** : « 🗝 ??? », avec l'exploit et ta
  progression (« 🏆 Se soigner de 100 PV avec les orbes d'eau : 37 / 100 »).
- Les exploits **s'additionnent d'une partie à l'autre**. Quand l'un d'eux est réussi : un bandeau
  « 🏆 Exploit réussi ! » en haut à droite, un « ! » au-dessus de la Collectionneuse, et la chose révélée
  est marquée ✨ dans son menu. Il faut ensuite l'acheter avec de l'Essence, comme avant.
- 5 objets restent achetables dès le départ (les moins chers). Ce que tu avais déjà acheté reste à toi.

**Notions apprises**
- **Un nouvel autoload, `Exploits`** : il tient des compteurs (« roulades », « soins_orbes_eau »...)
  dans un fichier à part, `user://exploits.cfg`. Pour ne pas écrire sur le téléphone à chaque roulade,
  on ne sauvegarde qu'à chaque salle, en fin de partie, quand un exploit est réussi et quand le jeu se
  ferme.
- **Brancher sans tout réécrire** : la plupart des compteurs avancent depuis les fonctions
  `Statistiques.noter_...()` qui existaient déjà ; quelques autres depuis la roulade, les orbes d'eau,
  les zones de feu et le lanceur de sort.
- **`@export_enum`** : le champ « compteur » d'un exploit est une **liste déroulante** dans l'Inspecteur.
  Impossible de faire une faute de frappe dans son nom.
- **Trier une liste avec sa propre règle** : `sort_custom()` range les choses de la Collectionneuse :
  d'abord celles qu'on peut acheter, puis les mystères, puis celles déjà débloquées.

---

## Étape 145 : Quatre nouveaux bonus généraux

**Ce qu'on a fait**
- Derrière la carte « ⭐ Général », quatre nouveaux bonus, pensés pour toutes les armes (corps à corps ou
  à distance) :
  - **🛡 Peau dure** (après 3 Vigueur) : 8 % de dégâts subis en moins, cumulable ;
  - **🔪 Cadence** (après 2 Puissance) : le combo est 10 % plus rapide, cumulable ;
  - **🧨 Charge rapide** (après 1 Concentration) : l'attaque chargée est prête 25 % plus vite, une fois ;
  - **💰 Avarice** (dès le départ) : +25 % d'or ramassé, une fois.

**Notions apprises**
- **Un réglage « nombre de prises maximum »** : `BonusGeneral.prises_max` (0 = sans limite). Un bonus
  général pouvait jusqu'ici être repris sans fin ; Charge rapide et Avarice ne se prennent qu'une fois.
- **Multiplier ou additionner ?** Les dégâts subis sont **multipliés** à chaque prise (0,92 × 0,92…) :
  on ne peut jamais atteindre 0 dégât. La vitesse du combo est **additionnée** (+10 %, +20 %…).
- **Une fonction pour éviter de se répéter** : `_duree_charge()` calcule le temps de charge avec le bonus ;
  le combat et la couleur de la lame l'utilisent tous les deux.

---

## Étape 146 : Second souffle, Élan et Récupération

**Ce qu'on a fait**
- Trois nouvelles améliorations derrière la carte « ⭐ Général » (une seule fois chacune) :
  - **💚 Second souffle** (après 5 Vigueur) : la première fois, dans chaque salle, que ta vie passe sous
    30 %, tu regagnes 25 PV ;
  - **🏹 Élan** (après 3 Agilité) : après chaque roulade, tu te déplaces 15 % plus vite pendant 2 s ;
  - **🍀 Récupération** (après 5 Concentration) : chaque ennemi achevé raccourcit de 1 s l'attente de
    ta spéciale.

**Notions apprises**
- **Écouter un signal depuis une ressource** : Second souffle se branche sur le signal
  `points_changes` des points de vie du joueur. `bind(joueur)` ajoute le joueur aux valeurs reçues.
- **Ranger un souvenir sur le bon objet** : la ressource d'une amélioration est **partagée** d'une partie
  à l'autre. La salle où Second souffle a servi est donc notée sur le **joueur** (`set_meta`), qui est
  recréé à chaque partie.
- **Un groupe pour retrouver la salle** : chaque salle entre dans le groupe `salle`
  (`Salle.GROUPE`) ; `get_first_node_in_group()` la retrouve de n'importe où.
- **Durée « après » une action** : Élan est posé au début de la roulade, avec la durée de la roulade en
  plus (`duree_en_plus`) : il dure bien 2 s une fois la roulade finie.

---

## Étape 147 : L'Épée de Damoclès

**Ce qu'on a fait**
- Nouvelle amélioration derrière la carte « ⭐ Général », **après 10 Puissance** : au **3e coup de ton
  arme** sur un même ennemi, une épée apparaît au-dessus de lui, pendue à un fil. Elle se balance et
  rougit pendant **3 s**, puis le fil cède : elle tombe et inflige **100 dégâts**.
- Ensuite, le compte repart : 3 nouveaux coups sur lui = une nouvelle épée (une seule à la fois).
- Seuls les coups de l'arme comptent (combo, attaque chargée, spéciale), pas les sorts.

**Notions apprises**
- **Un effet fabriqué en code** : `EpeeDamocles` crée elle-même ses boîtes (lame, garde, poignée, fil)
  dans `_ready()`. Pas besoin de scène `.tscn`.
- **Une fonction « static » qui fabrique** : `EpeeDamocles.suspendre(ennemi, joueur, 100, 3)` crée
  l'épée, la règle et l'ajoute à la salle, en une ligne.
- **Retenir des choses sur un ennemi** : `set_meta()` / `get_meta()` notent sur l'ennemi le nombre de
  coups reçus et son épée. Chaque ennemi a donc son propre compte.
- **Une chute qui accélère** : la position suit `progression²` (au carré) : lente au début, rapide à la fin.

---

## Étape 148 : Combustion, Eau lourde, Réaction en chaîne, Champ électrique

**Ce qu'on a fait**
- Quatre nouvelles améliorations d'élément (cartes « Amélioration »), qui marchent avec n'importe
  quelle arme :
  - **💣 Combustion** (feu, après Combo de feu) : un ennemi qui atteint le maximum de brûlures explose
    (20 dégâts autour de lui) et enflamme ses voisins (3 brûlures). Les voisins peuvent exploser à leur
    tour ;
  - **⚗ Eau lourde** (eau, après Spéciale d'eau) : les ennemis mouillés te font 15 % de dégâts en moins ;
  - **⛓ Réaction en chaîne** (foudre, après Combo de foudre) : quand la foudre étourdit un ennemi,
    2 charges sautent sur son voisin le plus proche ;
  - **🕸 Champ électrique** (foudre, après Tourbillon de foudre) : +3 % de dégâts par charge de foudre
    sur l'ennemi touché.

**Notions apprises**
- **Un nouveau « crochet » d'objet** : `quand_cumuls_max(joueur, ennemi, statut)` est appelé quand un
  malus du joueur **vient d'atteindre** son maximum (10 brûlures, 5 charges de foudre). « Vient
  d'atteindre » : on compare le nombre de cumuls **avant** et **après** la pose.
- **`call_deferred` pour éviter les embouteillages** : l'explosion pose d'autres brûlures, qui peuvent
  faire exploser d'autres ennemis... On attend donc la fin de la pose en cours avant de continuer.
- **Des réglages rangés sur le joueur** : `reductions_selon_statut` (Eau lourde) et
  `bonus_degats_par_cumul` (Champ électrique) sont des dictionnaires : demain, une autre amélioration
  pourra s'en servir pour un autre statut, sans nouveau code.
- **Un dessin réutilisable** : `DisqueExplosion.afficher(...)` dessine un disque qui grandit puis s'efface.

## Étape 149 : Collision, Vent arrière, Coupe-vent

**Ce qu'on a fait**
- Trois améliorations du vent (cartes « Amélioration »), qui jouent toutes sur les ennemis que le joueur
  **déplace** (repoussés ou attirés) :
  - **🪨 Collision** (après Tourbillon de vent) : un ennemi déplacé qui cogne un mur ou un autre ennemi
    subit 10 dégâts (« Collision ! ») ;
  - **💨 Vent arrière** (après Combo de vent) : chaque ennemi déplacé te rend 15 % plus rapide pendant
    2 s (jusqu'à 3 fois) ;
  - **🪓 Coupe-vent** (après Estoc de vent) : un ennemi déplacé est « Fragilisé » 2 s : +20 % de dégâts
    subis.
- Deux nouveaux statuts : « Vent arrière » (sur le joueur) et « Fragilisé » (sur l'ennemi), au Lexique.

**Notions apprises**
- **Les collisions de `move_and_slide()`** : après le déplacement, `get_slide_collision_count()` et
  `get_slide_collision(i)` disent ce que le corps a touché. La **normale** d'une collision est la flèche
  qui sort de la surface touchée : verticale pour le sol (`normale.y` proche de 1), horizontale pour un
  mur ou le flanc d'un autre ennemi.
- **Le produit scalaire (`dot`)** : `normale.dot(sens)` est négatif quand la surface fait face au
  mouvement (on fonce dedans), proche de 0 quand on la longe. Ça évite qu'un ennemi qui frôle un mur
  compte comme une collision.
- **Une classe pour plusieurs améliorations** : `AmeliorationStatutDeplacement` pose un statut sur le
  joueur et/ou sur l'ennemi déplacé. Vent arrière et Coupe-vent sont deux fichiers `.tres` de cette même
  classe, avec des réglages différents.
- **Un nouveau réglage de statut** : `Statut.degats_recus_en_plus`. Tout statut pourra désormais rendre
  son porteur plus fragile, sans nouveau code.

## Étape 150 : Cadence, Souplesse, et un choix « Général » après chaque boss

**Ce qu'on a fait**
- **Cadence** arrive après **5 Agilité** (au lieu de 2 Puissance), donne **+20 %** de vitesse au combo
  et ne se prend **qu'une fois**. **Souplesse** (après 3 Agilité) ne se prend plus qu'une fois.
- Après chaque **boss de monde** (sauf le dernier : c'est la victoire), chaque **mini-boss** de maison de
  monstres et **M le Maudit**, l'écran de choix s'ouvre avec **3 bonus généraux**, comme la carte
  « ⭐ Général » d'une montée de niveau. Si un niveau est gagné en même temps, les deux choix se suivent.
- **Épée de Damoclès** : elle marchait, mais les améliorations n'agissent pas sur les **mannequins** du
  bac à sable (ce ne sont pas des ennemis). Le pupitre le rappelle maintenant.
- Le tableau des statistiques de fin de partie a déménagé dans `interface/tableau_fin.gd` : `hud.gd`
  approchait de la limite de 1000 lignes.

**Notions apprises**
- **Une file d'attente avec un simple compteur** : `generaux_en_attente`, comme `niveaux_en_attente`.
  Quand un choix se ferme, on regarde s'il en reste un à proposer.
- **Des fonctions `static`** : `TableauFin.remplir(...)` s'appelle sur la classe, sans créer d'objet.
  C'est pratique pour ranger des outils dans un fichier à part.
- **Se brancher sur la mort d'un ennemi précis** : `mini_boss.points_de_vie.mort.connect(...)`.

## Étape 151 : niveaux d'élément, et un combo en 3 niveaux

**Ce qu'on a fait**
- **Niveau d'élément** : chaque carte d'un élément prise pendant la partie augmente de 1 son niveau
  (Combo d'eau 1, 2, 3, Vague chargée, Ressac, chaque prise de Marée haute...). On le voit dans le
  **menu Pause**, onglet Améliorations, rubrique « Niveaux d'élément ».
- **Le combo d'eau, de feu et de foudre en 3 niveaux** :
  - niveau 1 : le dernier coup du combo (le 3e à l'épée) pose 1 cumul ;
  - niveau 2 : il en pose 2 ;
  - niveau 3 : chaque coup du combo pose 1 cumul (le dernier toujours 2).
- **Nouvelles conditions** des améliorations :
  - eau : Ressac = Vague chargée + niveau 4, Marée haute = niveau 5, Eau lourde = niveau 8 ;
  - feu : Combustion = Combo de feu 1 + niveau 4, Fournaise = niveau 5 ;
  - foudre : Pas de l'éclair = Estoc de foudre + niveau 4, Haute tension = niveau 5,
    Champ électrique = Tourbillon de foudre + niveau 6, Réaction en chaîne = niveau 8.
  Le vent ne change pas encore.

**Notions apprises**
- **Un niveau = un fichier** : « Combo d'eau 2 » est un nouveau fichier `.tres` qui demande
  « Combo d'eau 1 » (prérequis `bonus_requis`). Pas de nouveau code pour chaque niveau : seulement deux
  réglages de `BonusElement` (`seulement_dernier_coup`, `cumuls_en_plus_dernier_coup`).
- **Un dictionnaire par élément** : `Attaque.cumuls_par_element` dit « pour l'eau, 1 cumul en plus ». Une
  attaque qui porte aussi le feu n'en profite pas pour le feu.
- **`slice()`** : `liste.slice(n)` renvoie la liste à partir de la case n (ici, le dernier coup seul).
- **Corriger une hypothèse cachée** : `Arme.elements_de_la_partie()` ne regardait que le 1er coup.
  Maintenant qu'un élément peut n'être que sur le dernier, elle réunit ceux de tous les coups.

## Étape 152 : orbes d'eau, Ressac 2, Combo 3 et ennemis plus solides

**Ce qu'on a fait**
- Une **orbe d'eau** ramassée soigne maintenant de **1 PV** (2 avant).
- Nouvelle amélioration **🌊 Ressac 2** (après Ressac) : chaque orbe d'eau soigne de **1 PV de plus**.
- Les cartes **Combo d'eau 3, Combo de feu 3 et Combo de foudre 3** demandent aussi le **niveau 5** de
  leur élément.
- Les **points de vie de tous les ennemis** augmentent encore de **20 %** (boss compris).

**Notions apprises**
- **`super()` dans une fonction remplacée** : `AmeliorationSoinOrbes.appliquer()` appelle d'abord
  `super(joueur)` (ce que fait toute amélioration : rejoindre les objets du joueur), puis ajoute son
  effet (`joueur.soin_orbes_en_plus += 1`).
- **Deux prérequis à la fois** : un bonus précis (Combo 2) ET un niveau d'élément (5). Les deux doivent
  être remplis.

## Étape 153 : Voyageur masqué, éclairs, épée de Damoclès et résistance à l'étourdissement

**Ce qu'on a fait**
- **Le voyageur D.D** cache les objets encore à découvrir, comme la Collectionneuse : « 🗝 ??? » tant que
  leur exploit n'est pas réussi (on ne peut pas les retirer). Ceux à acheter montrent leur nom avec
  « (à débloquer chez la Collectionneuse) ».
- **Les éclairs** sont bien plus visibles : un zigzag, un cœur blanc, un halo coloré, un éclat à l'arrivée.
- **L'épée de Damoclès** a un plus joli modèle : pointe, rainure sombre (qui rougit aussi), garde dorée avec
  des boules, gemme rouge, poignée de cuir, pommeau.
- **Résistance à l'étourdissement** : un ennemi qui vient d'être étourdi ne peut plus l'être pendant 10 s
  (« Résiste » s'affiche).

**Notions apprises**
- **Un compte à rebours dans un composant** : `Statuts.temps_resistance_etourdi` diminue de `delta` à
  chaque image ; tant qu'il est au-dessus de 0, `appliquer()` refuse les étourdissements (`return` tout de
  suite, avant même de prévenir les objets).
- **Trier avec plusieurs règles** : le Voyageur range d'abord par « rang » (débloqué, à acheter, mystère),
  puis, à rang égal, par famille et par nom (`Objet.avant`).
- **Un zigzag au hasard** : on coupe la ligne en 7 morceaux et on décale chaque coude avec `randf_range()`
  dans deux directions perpendiculaires à l'éclair (calculées avec `cross()`, le « produit vectoriel »).
- **Le mélange additif** (`BLEND_MODE_ADD`) : la couleur s'AJOUTE à ce qu'il y a derrière, comme une vraie
  lumière ; `no_depth_test` : l'objet se dessine même s'il est caché derrière un autre.
- **`Basis.looking_at()`** : tourne un objet vers une direction ; il faut un « haut » qui ne soit pas dans
  la même direction (pour un éclair vertical, on prend `Vector3.RIGHT`).

## Étape 154 : la salle du Frère de sang

**Ce qu'on a fait**
- Nouvelle **salle spéciale** rare (1 chance sur 20, comme le Parieur) : **le Frère de sang**, un double du
  joueur tout noir avec une cape rouge. Il offre **2 améliorations**, chacune choisie comme une montée de
  niveau (élément ou Général, puis 1 bonus parmi 3), une seule fois.
- On peut le poser dans la salle d'essai (pupitre).

**Notions apprises**
- **Réutiliser plutôt que recopier** : la montée de niveau du HUD a été coupée en deux. `_proposer_niveau()`
  garde ce qui est propre au niveau (le titre « Niveau 12 ! », l'amélioration du sort aux niveaux 10 et 20),
  puis appelle `_proposer_amelioration(titre)`, que le Frère de sang utilise aussi.
- **Une file d'attente** : `cadeaux_en_attente` compte les améliorations offertes pas encore choisies, comme
  `niveaux_en_attente`. Quand un choix se ferme, le HUD propose le suivant.
- **Attendre une image** (`await get_tree().process_frame`) : la boîte de dialogue relance le jeu à la fin
  de l'image ; si on ouvrait l'écran de choix tout de suite, il serait aussitôt « dépausé ». On attend donc
  l'image suivante.
- **Tourner un modèle d'un demi-tour** : le nœud « Modele » a une rotation de 180° (`Transform3D(-1, 0, 0,
  0, 1, 0, 0, 0, -1, ...)`) pour que le Frère de sang regarde l'entrée de la salle.

## Étape 155 : Vent arrière, Œil du cyclone, Bourrasque à tout moment, objets et niveau d'élément

**Ce qu'on a fait**
- **Vent arrière** : pendant son bonus, la roulade est aussi **5 % plus rapide par cumul** (jusqu'à +15 %).
- **Œil du cyclone** : un ennemi que tu déplaces et qui heurte un mur ou un autre ennemi est **Sonné 0,5 s**
  (nouveau statut, à part de l'Étourdi et de sa résistance de 10 s).
- **Bourrasque** : se lance **à tout moment** (en roulade, en attaque, pendant une spéciale), sans rien couper.
- Chaque **objet** possédé compte **+1** dans le niveau de sa famille (Feu, Eau, Vent, Foudre).

**Notions apprises**
- **Un réglage plutôt qu'une règle écrite dans le code** : la résistance de 10 s n'est plus « tout statut
  qui immobilise », mais un réglage de chaque statut (`Statut.resistance_apres`, 10 pour Étourdi, 0 pour
  Sonné). On peut donc avoir deux sortes d'immobilisation qui se comportent différemment.
- **Un dictionnaire de minuteurs** : `Statuts.resistances` = { tag -> secondes restantes }. On parcourt
  `keys()` (une copie) pour pouvoir effacer une case pendant la boucle.
- **`get(nom)`** : `statut.get(&"facteur_vitesse_roulade")` lit une propriété par son nom. Ainsi une seule
  fonction (`Statuts.produit()`) sert pour tous les facteurs, au lieu d'une fonction par facteur.
- **Un paramètre facultatif** : `armer_collision(degats, duree, source, statut = null)`. Les anciens appels
  (Collision) ne changent pas ; l'Œil du cyclone ajoute un statut.
- **`is`** : `objet is Amelioration` vérifie la classe, pour ne pas compter deux fois les améliorations.

## Étape 156 : Doux foyer, Bouclier de feu, Épines et Doux foyer 2

**Ce qu'on a fait**
- **🌞 Doux foyer** (après Tourbillon de feu) : dans un sol enflammé, le joueur a le **Bouclier de feu**
  (dégâts directs reçus ET infligés -30 %). On ne peut pas avoir à la fois Doux foyer et **Combustion**.
- **🪤 Doux foyer 2** : chaque ennemi qui te touche prend feu (1 brûlure par coup, même de loin), et tu gagnes
  **1 Épine** (5 % des dégâts renvoyés par Épine, 10 au plus, 5 s, toutes partent ensemble).

**Notions apprises**
- **Une incompatibilité écrite d'un seul côté** : `Doux foyer.bonus_incompatibles = [Combustion]`. Le code
  vérifie les deux sens (« ce bonus interdit-il celui-là ? » et « celui-là interdit-il ce bonus ? »).
  Écrire la liste des deux côtés ferait que chaque fichier charge l'autre : une boucle que Godot n'aime pas.
- **Un nouveau « crochet » pour les objets** : `quand_joueur_touche(joueur, attaquant, degats)`. Le joueur
  prévient tous ses objets quand un ennemi le frappe ; seul Doux foyer 2 y réagit pour l'instant.
- **Lire une classe interne d'un autre script** : `Statuts.StatutActif` (le petit paquet qui décrit un
  statut actif) sert au joueur pour compter ses Épines.

## Étape 157 : la Tornade de fuego

**Ce qu'on a fait**
- **🌪 Tornade de fuego** (réaction élémentaire, toujours active) : un coup de **vent** sur un ennemi qui a
  **10 Brûlures ou plus** consomme ses Brûlures et fait naître une **tornade de feu** : 0,5 s et
  10 dégâts par seconde **par Brûlure consommée**. Les attaques qui déplacent les ennemis la poussent.
- Les **échos de la Bourrasque** continuent pendant une roulade ou une attaque.

**Notions apprises**
- **Une ressource qui décrit une règle** : `ReactionElementaire` (« tel statut, tant de cumuls → tel
  effet »). La Tornade de fuego est un fichier `.tres` rangé dans la liste `reactions` du vent. Une autre
  réaction (ex. eau + foudre) = un nouveau fichier, et peut-être une nouvelle scène d'effet.
- **`call("preparer", ...)`** : la réaction ne sait pas quelle sorte d'effet elle crée ; elle appelle une
  fonction par son nom. Il suffit que la racine de la scène ait une fonction `preparer`.
- **Un groupe pour être trouvé** : la tornade est dans le groupe `tornades`. Les attaques du joueur cherchent
  déjà leurs cibles dans le groupe `ennemis` avec `trouver_cibles()` : on réutilise la même fonction avec
  le groupe `tornades` pour savoir quelles tornades sont dans la zone d'une attaque.
- **Freiner une vitesse** : `recul.move_toward(Vector3.ZERO, FREINAGE * delta)` rapproche la vitesse de
  zéro un peu à chaque image : la tornade glisse puis s'arrête, comme un ennemi repoussé.
- **`clampf`** : garder une valeur entre deux bornes (ici, la tornade reste sur le sol de la salle).

## Étape 158 : la combinaison élémentaire (Incendie = Feu + Vent)

**Ce qu'on a fait**
- Au **niveau 10 en Feu ET en Vent**, un nouvel élément est débloqué : **🔥💨 Incendie**, aux couleurs du feu
  (cadre) et du vent (texte et lueur). Il est proposé tout de suite à la montée de niveau suivante, avec une
  annonce. Ses 3 cartes (Combo, Tourbillon et Estoc d'incendie) posent le feu ET le vent à la fois.

**Notions apprises**
- **Un élément fait d'autres éléments** : `Element.composants = [feu, vent]`. Les cartes de l'Incendie
  ajoutent ses composants aux coups (`elements_poses()`), pas l'Incendie lui-même : la brûlure, le recul du
  vent et la Tornade de fuego marchent donc sans rien réécrire.
- **Remplacer une fonction et appeler celle du parent** : `BonusElement.texte_prerequis()` commence par
  `super()` (le texte normal), puis ajoute « 🔥 Feu niveau 10, 💨 Vent niveau 10 ».
- **Un paramètre avec une valeur par défaut** : `_styliser_carte(carte, couleur, couleur_bis := ...)` : les
  anciens appels ne changent pas ; seules les cartes d'un élément combiné donnent une 2e couleur.
- **Une lueur avec une ombre** : `StyleBoxFlat.shadow_color` + `shadow_size` dessinent un halo coloré
  autour d'un cadre.

## Étape 159 : Vents ardents, Tempête de fuego 1 et 2

**Ce qu'on a fait**
- L'élément combiné Feu + Vent s'appelle maintenant **🔥💨 Vents ardents** (ses cartes : Combo ardent,
  Tourbillon ardent, Estoc ardent).
- La tornade de feu devient une **carte** des Vents ardents : **🌪 Tempête de fuego**. Sans elle, plus de tornade.
- **🌋 Tempête de fuego 2** (après Tempête de fuego) : la tornade laisse une **traînée de feu** qui reste
  toute sa vie et 2 s après.

**Notions apprises**
- **Renommer un fichier avec git** : `git mv ancien nouveau` garde l'historique du fichier. Godot retrouve
  les fichiers par leur UID (`uid://...`), mais on corrige quand même les chemins écrits dans les autres
  fichiers.
- **Une boucle de fichiers à éviter** : si le vent rangeait la réaction, la réaction sa carte, et la carte
  les Vents ardents (qui contiennent le vent), chaque fichier chargerait l'autre en rond. On a donc mis la
  réaction DANS la carte, et c'est l'ennemi touché qui regarde les cartes du joueur.
- **`as` pour essayer une classe** : `var carte := objet as AmeliorationReaction` donne `null` si l'objet
  n'est pas de cette classe : on le saute.
- **Des scripts qui dépendent les uns des autres en rond** : la construction web signalait des ressources
  « encore utilisées » à la fermeture. On a retiré deux de ces boucles (l'élément ne demande plus rien aux
  bonus ; le script de base des bonus ne nomme plus sa classe fille « Amélioration »).

## Étape 160 : Tourbillon de vent 1, 2 et 3

**Ce qu'on a fait**
- **Tourbillon de vent** : pendant qu'on charge l'attaque chargée, les ennemis proches (6 m) sont attirés.
- **🌀 Tourbillon de vent 2** : les ennemis touchés par l'attaque chargée de vent sont **Sonnés 0,5 s**.
- **💨 Tourbillon de vent 3** : chaque ennemi touché donne **1 Vent arrière** au joueur.

**Notions apprises**
- **Une seule classe pour deux cartes** : `AmeliorationStatutCoup` (« un coup de telle partie, avec tel
  élément, pose tel statut sur l'ennemi et/ou sur le joueur »). Tourbillon de vent 2 et 3 sont deux fichiers
  `.tres` de cette classe, avec des réglages différents.
- **Agir chaque image pendant qu'un bouton est maintenu** : `Input.is_action_pressed("attaque")` est vrai
  tant que le bouton est enfoncé ; on attire les ennemis à chaque image de la charge.
- **Ne pas écraser un mouvement plus fort** : on ne remplace la vitesse de recul d'un ennemi que si elle est
  plus faible que l'attraction (sinon un ennemi qu'on vient de frapper perdrait son recul).

## Étape 161 : PV des ennemis -10 %, Tourbillon de feu sans sol enflammé, Doux foyer au niveau 4

**Ce qu'on a fait**
- **PV de tous les ennemis -10 %**, sauf les **boss de monde** (boss des Ruines, loup-garou, Vampire). Les
  mini-boss et M le Maudit baissent aussi.
- Le **Tourbillon de feu** ne laisse plus de sol enflammé.
- **Doux foyer** demande maintenant le Tourbillon de feu **et** le **niveau 4 en Feu**.

**Notions apprises**
- **Scènes héritées** : l'élémentaire de feu et celui de foudre héritent de `elementaire.tscn` sans changer
  leurs PV : en baissant ceux de l'élémentaire, les deux baissent. Le loup-garou et le Vampire héritent de
  `boss.tscn` mais ont leurs propres PV : on a pu les laisser tels quels.
- **Deux prérequis à la fois** : un bonus peut demander un bonus précis (`bonus_requis`) ET un niveau
  d'élément (`element_des_bonus_requis` + `nombre_bonus_element_requis`) ; il faut les deux.

## Étape 162 : l'avertissement de la version web corrigé

**Ce qu'on a fait**
- Rien ne change dans le jeu. La fabrication de la version web affichait « 2 resources still in use at
  exit » : à la fermeture, Godot n'arrivait pas à libérer `element.gd` et `bonus.gd`.
- La cause : chacun de ces deux scripts contenait une liste de son **propre type** (`Element.composants`
  : une liste d'éléments ; `Bonus.bonus_incompatibles` : une liste de bonus). Ces listes sont maintenant
  des listes de « ressources » (`Array[Resource]`), le type plus général dont Element et Bonus héritent.

**Notions apprises**
- **Un script qui se garde lui-même** : une liste typée (`Array[Element]`) retient le script de son type.
  Si cette liste est DANS ce même script, le script se retient lui-même et ne peut jamais être libéré.
  (Une simple variable `var x: Bonus` dans `bonus.gd` ne pose pas ce problème : Godot la gère à part.)
- **Lire le journal de construction** : le message disait QUELS fichiers restaient en mémoire. Chercher
  ce qu'ils avaient en commun (une liste de leur propre type, et eux seuls) a donné la cause.
- **`as` pour retrouver le vrai type** : dans une `Array[Resource]`, on écrit `composant as Element`
  pour pouvoir utiliser ce qui est propre aux éléments (`nom_avec_icone()`).

## Étape 163 : vagues pressées, ennemis plus forts, M le Maudit plus rapide

**Ce qu'on a fait**
- Une **vague** qui n'est pas vaincue en **7 secondes** est rejointe par la **vague suivante** (s'il en reste).
- **Tous les ennemis font 20 % de dégâts en plus** (boss compris).
- **M le Maudit** se téléporte **2 fois plus vite** (toutes les 0,3 s au lieu de 0,6 s) et ses **dégâts sont
  doublés**.

**Notions apprises**
- **Un minuteur dans `_physics_process(delta)`** : `delta` est le temps écoulé depuis l'image précédente.
  En l'ajoutant à `temps_depuis_vague` à chaque image, on compte les secondes ; on remet le compteur à 0 quand
  une vague arrive.
- **Un réglage par défaut pour tous, changé pour un seul** : `facteur_degats` vaut 1,2 dans le script
  `ennemi.gd`, donc pour tous les ennemis ; la scène de M le Maudit le remplace par 2,4. Dans l'inspecteur
  de Godot, une valeur changée par une scène a une petite flèche « rétablir » à côté.
- **Un seul endroit pour un calcul** : tous les dégâts d'un ennemi sur le joueur (coups, projectiles, zones,
  brûlures) passent par `Joueur._multiplicateur_de()`. En y ajoutant le facteur, on les change tous d'un coup.

## Étape 164 : Œil du cyclone, Chandelle infernale et Fournaise

**Ce qu'on a fait**
- **🌀 Œil du cyclone** : le vent ne repousse plus 50 % plus loin (il garde seulement « Sonné » quand
  l'ennemi déplacé heurte un mur ou un autre ennemi).
- **🕯 Chandelle infernale** : la brûlure monte à **15 cumuls** au lieu de 10 (**+5**, au lieu de × 2).
- **☀ Fournaise** : elle renforce maintenant **tous les dégâts de feu** du joueur (+20 % par prise) : les
  coups qui portent le feu (donc aussi les cartes des Vents ardents), la brûlure, la Combustion et la
  Tempête de fuego.

**Notions apprises**
- **Ajouter au lieu de multiplier** : `maximum += 5` au lieu de `maximum *= 2`. Le dictionnaire du joueur
  `cumuls_max_en_plus` part de 0 (rien en plus) au lieu de 1 (fois 1 = rien de changé).
- **Un crochet de plus sur une classe existante** : `AmeliorationDegats` est déjà un objet du joueur ; en
  lui donnant la fonction `modifier_coup()`, elle agit sur chaque coup avant qu'il parte, sans toucher au
  code du joueur.
- **Compter les prises** : `joueur.bonus_obtenus.count(self)` dit combien de fois la carte a été prise
  (1, 2 ou 3) : +20 % chacune.

## Étape 165 : l'Aspiration, Tourbillon de vent 2 et le Siphon

**Ce qu'on a fait**
- Nouveau statut **Aspiration** (2 s) : le monstre qui la porte attire tout à 5 m autour de lui : les autres
  ennemis, les projectiles des ennemis (déviés vers lui, puis avalés) et les Tempêtes de fuego.
- **🌀 Tourbillon de vent 2** : en plus d'être Sonnés, les ennemis touchés par l'attaque chargée de vent
  reçoivent l'Aspiration (même les boss : elle ne les immobilise pas).
- Nouvel objet **🌑 Siphon** (famille Vent, 35 Essence chez la Collectionneuse, 70 or chez le Shopper) : le
  **3e coup du combo** donne l'Aspiration à l'ennemi touché.

**Notions apprises**
- **Un statut qui transporte un effet** : `Statut.scene_pendant` est une scène que le composant Statuts pose
  sur le porteur quand le statut commence, et retire (`queue_free()`) quand il finit. Tout nouveau statut
  « qui fait quelque chose autour de lui » pourra s'en servir, sans toucher au code des statuts.
- **`top_level = true`** : un nœud enfant qui ne suit plus la rotation ni la taille de son parent. Les anneaux
  de l'Aspiration restent bien à plat sous le monstre, et on les replace nous-mêmes à chaque image.
- **`slerp`** : tourner doucement une direction vers une autre (ici, un projectile ennemi vers le monstre
  aspirant), un peu à chaque image, au lieu de le faire changer de direction d'un coup.
- **Une seule règle pour deux statuts** : un statut qui IMMOBILISE (Sonné) n'est pas posé sur les ennemis
  qui résistent aux interruptions ; un statut qui n'immobilise pas (Aspiration) l'est.

## Étape 166 : des Tempêtes de fuego plus larges, et à la taille des Brûlures

**Ce qu'on a fait**
- La zone où la tornade brûle les ennemis est **50 % plus large** (2,4 m au lieu de 1,6 m).
- Sa **taille** dépend du nombre de **Brûlures consommées** : normale pour 10, 1,5 fois plus grande pour 15
  (avec la Chandelle infernale). Le dessin et la zone grandissent ensemble.

**Notions apprises**
- **`scale`** : la taille d'un nœud 3D et de tous ses enfants. La tornade était déjà animée par sa
  taille (elle grandit en apparaissant, rétrécit en disparaissant) : on multiplie simplement ce nombre par
  sa taille à elle.
- **Le dessin et la zone de dégâts sont deux choses** : le dessin vient des formes (cône, anneaux) ; la
  zone qui brûle est un simple calcul de distance dans `_bruler()`. On peut agrandir l'une sans l'autre.
- **`float(cumuls) / float(...)`** : diviser deux nombres entiers donne un entier (15 / 10 = 1) ; en les
  changeant d'abord en nombres à virgule, on obtient bien 1,5.

## Étape 167 : l'onglet Options et le niveau des éléments en fin de partie

**Ce qu'on a fait**
- Le menu Pause a un 4e onglet, **« Options »**, où sont rangés l'**aide à la visée** et le **tremblement de
  l'écran** (avant, ces cases étaient sous les onglets).
- Le **tableau de statistiques** de fin de partie montre le **niveau de chaque élément** (« Feu · niv. 7 »),
  y compris les éléments venus seulement des améliorations ou de la famille des objets.

**Notions apprises**
- **Un onglet = un enfant du TabContainer** : on a ajouté un nœud « Options » (avec une liste dedans) sous
  « Onglets », puis on y a déplacé les cases en changeant leur `parent=` dans la scène. Le titre affiché
  vient de `set_tab_title(3, "Options")` (le nœud, lui, n'a pas d'accent).
- **Un chemin de nœud change quand on déplace le nœud** : `hud.gd` trouvait les cases par leur chemin
  (`$EcranPause/.../Boite/CaseAideVisee`) ; il a fallu y ajouter `Onglets/Options/Liste/`.

## Étape 168 : la combinaison Njord (Eau + Vent) et le Typhon mystique

**Ce qu'on a fait**
- Une 2e **combinaison élémentaire** : **💧💨 Njord**, débloquée au **niveau 10 en Eau ET en Vent**. Ses
  3 cartes (Combo, Tourbillon et Estoc de Njord) posent l'eau ET le vent à la fois (le dernier coup pose
  2 Mouillé).
- Sa carte d'amélioration **🌀 Typhon mystique** : quand tu lances ton sort et qu'il y a au moins une orbe
  d'eau sur le terrain, toutes les orbes volent vers toi et tournent autour de toi (1 tour par seconde).
  Chacune inflige **20 dégâts par tour** à chaque ennemi touché. Pendant le typhon, elles sont
  **indestructibles** (pas de soin, pas d'évaporation, pas d'explosion). Durée : **3 s + 1 s par Vent
  arrière** sur toi, puis **+1 s à chaque nouveau Vent arrière** reçu.

**Notions apprises**
- **Les signaux, pour écouter sans tout modifier** : le lanceur de sort crie `sort_lance` quand un sort
  part, le composant des statuts crie `statut_applique` quand un statut est posé. Le typhon s'y
  **branche** (`connect`) et réagit, sans que le lanceur ni les statuts aient besoin de le connaître.
- **Un nœud ajouté par une carte** : la carte (`AmeliorationTyphon`) ne contient que les réglages ;
  en la prenant, elle ajoute au joueur un nœud `TyphonMystique` qui fait le travail à chaque image.
- **Un « mode » dans un script** : la variable `capturee` de l'orbe d'eau. Quand elle est vraie, sa
  fonction `_physics_process` s'arrête tout de suite (`return`) : l'orbe ne s'use plus et ne réagit plus,
  c'est le typhon qui la déplace.
- **Les orbes en cercle** : la place de l'orbe n° i est à l'angle `angle + TAU × i / nombre` ; `cos` et
  `sin` de cet angle donnent un point du cercle. `TAU` = un tour complet (2 × pi).
- **Retirer des éléments d'une liste en la parcourant** : on part de la fin (`range(taille - 1, -1, -1)`),
  sinon on sauterait la case qui suit chaque case retirée.

## Étape 169 : Arc électrique, Avarice retirée, pupitre de la salle d'essai, vagues plus patientes

**Ce qu'on a fait**
- **Arc électrique** : quand tu touches un ennemi chargé de foudre, les **2 ennemis les plus proches** de lui
  subissent **5 dégâts** (avant : le plus proche, 1 dégât par charge).
- Le bonus général **Avarice** (+25 % d'or) est **supprimé**.
- Le **pupitre de la salle d'essai** ne sort plus de l'écran : son titre et sa ligne d'aide passent à la ligne.
- La vague suivante arrive au bout de **17 s** au lieu de 7 s (+10 s).

**Notions apprises**
- **Les « N plus proches »** : on cherche le plus proche, on le met de côté, puis on cherche le plus proche
  parmi les autres, et ainsi de suite (`_les_plus_proches()` dans `objet_arc_elementaire.gd`).
- **Pourquoi un texte peut élargir un menu** : un `Label` sans retour à la ligne demande toute la place de
  sa phrase. Dans un conteneur, c'est le plus large des enfants qui décide de la largeur. Avec
  `autowrap_mode` (« retour à la ligne automatique »), le texte s'adapte à la largeur disponible.
- **Supprimer une carte** : on la retire de la liste du catalogue (et le fichier), sans toucher au
  mécanisme (`bonus_or`) qui pourra resservir.

## Étape 170 : deux objets de foudre, la Boucle d'Enel et Mjölnir

**Ce qu'on a fait**
- **📿 Boucle d'Enel** : chaque ennemi que tu étourdis te donne **+10 % de vitesse d'attaque** pendant 5 s
  (jusqu'à 3 fois : +30 % ; chaque étourdissement relance les 5 s).
- **🌩 Mjölnir** : chaque ennemi que tu étourdis reçoit un **éclair** : **30 dégâts et 1 charge de foudre**.
- L'**éclair** est maintenant une chose réutilisable (`Eclair`), qui servira aussi à Kirin.
- Les deux objets sont dans les coffres et chez le Shopper, à débloquer chez la Collectionneuse (35 Essence).

**Notions apprises**
- **Un seul script pour deux objets** : `ObjetStatutPose` dit « quand le joueur pose CE statut, alors… ».
  La Boucle d'Enel et Mjölnir sont deux fichiers `.tres` du même script, réglés différemment (l'un donne
  un statut au joueur, l'autre lance un éclair). C'est l'idée « une nouveauté = de nouveaux fichiers ».
- **`call_deferred`** : « fais-le un peu plus tard, à la fin de l'image ». On l'utilise quand on est au
  milieu d'une opération (ici, la pose de l'étourdissement) qu'il ne faut pas perturber.
- **Une classe de fonctions `static`** : `Eclair` n'est pas un objet posé dans la scène ; on l'appelle
  directement (`Eclair.frapper(...)`), comme une boîte à outils.

## Étape 171 : la combinaison Aquafulgur (Eau + Foudre) et Kirin

**Ce qu'on a fait**
- 3e **combinaison élémentaire** : **💧⚡ Aquafulgur**, débloquée au **niveau 10 en Eau ET en Foudre**. Ses
  3 cartes (Combo, Tourbillon et Estoc d'Aquafulgur) mouillent ET chargent de foudre (2 de chaque au dernier
  coup).
- Sa carte d'amélioration **🐉 Kirin** : les orbes d'eau ont **3 vies**. Chaque contact (toi : soin ; un
  monstre : dégâts) leur enlève 1 vie et leur donne **1 charge de foudre**. Au **3e contact**, l'orbe lance un
  **éclair** sur un ennemi au hasard (30 dégâts, 1 charge de foudre) puis disparaît. Entre deux contacts :
  1 s de pause.

**Notions apprises**
- **Remplacer une action par une fonction** : avant, l'orbe faisait `queue_free()` (« disparais ») après
  un soin ou un coup. Maintenant elle appelle `_apres_contact()`, qui décide : disparaître (sans Kirin),
  ou perdre une vie, gagner une charge, lancer l'éclair...
- **Chercher une carte dans les objets du joueur** : `for objet in joueur.objets: if objet is
  AmeliorationKirin`. Le mot `is` teste « est-ce une chose de ce type ? ».
- **Réutiliser ce qui existe** : l'éclair de Kirin est le même que celui de Mjölnir (`Eclair.frapper`),
  il part juste de l'orbe au lieu du ciel.

## Étape 172 : la combinaison Supersub (Vent + Foudre) et l'état Supersub

**Ce qu'on a fait**
- 4e **combinaison élémentaire** : **💨⚡ Supersub**, débloquée au **niveau 10 en Vent ET en Foudre**. Ses
  3 cartes (Combo, Tourbillon et Estoc Supersub) déplacent ET chargent de foudre (2 charges au dernier coup).
- Sa carte d'amélioration **🌙 Supersub** : chaque ennemi que tu étourdis te donne **1 cumul** de Supersub.
  À **10 cumuls**, tu entres dans l'**état Supersub** : chaque ennemi touché par ton arme reçoit une lame,
  à tour de rôle **d'éclair** (10 dégâts, 1 charge de foudre) et **de vent** (10 dégâts, il est attiré vers
  toi). L'état mange 2 cumuls par seconde (5 s) ; pendant ce temps, tu n'en gagnes pas.

**Notions apprises**
- **Un statut comme compteur** : les cumuls de Supersub sont un simple statut posé sur le joueur (très
  long, 10 cumuls au plus). On profite ainsi de ce qui existe déjà : l'affichage « Supersub 3/10 »
  au-dessus du joueur, et `retirer_cumuls()` pour les consommer.
- **Un booléen qui alterne** : `prochaine_eclair = not prochaine_eclair` (« not » inverse vrai et faux).
  Une fois sur deux, c'est donc une lame d'éclair, l'autre une lame de vent.
- **Éviter les boucles** : les lames sont des coups « partie -1 » (ni l'arme, ni un sort). Comme seuls
  les coups de l'arme lancent une lame, une lame ne peut pas en lancer une autre à l'infini.

## Étape 173 : quatre réglages (Marée haute, Tourbillon de vent, M le Maudit, Boss des Ruines)

**Ce qu'on a fait**
- **💎 Marée haute** est proposée dès le **niveau 3 en Eau** (au lieu de 5).
- **Tourbillon de vent** : l'attaque chargée de vent repousse **2 fois moins loin**.
- **M le Maudit** : il surgit **2 fois moins souvent** (1 fois sur 40 au lieu de 20), et ses
  téléportations sont **2 fois plus lentes** (une toutes les 0,6 s au lieu de 0,3 s).
- **Le Boss des Ruines** (1er monde) invoque ses créatures toutes les **8 s** au lieu de 12 s.

**Notions apprises**
- **Un réglage hérité** : plusieurs boss sont des scènes héritées de `boss.tscn`. Changer un réglage
  dans `boss.tscn` le change aussi pour ceux qui ne le remplacent pas. Ici, aucun autre boss hérité
  n'invoque (ou il a déjà sa propre recharge, 14 s) : seul le Boss des Ruines est touché.
- **Un multiplicateur plutôt qu'un nombre fixe** : la poussée d'un coup = recul de l'attaque + recul
  du vent. Pour la diviser par 2 quelle que soit l'arme, on la multiplie par 0,5 (`facteur_recul`)
  au lieu d'écrire un nouveau chiffre.
- **Deux réglages liés** : les téléportations de M ont lieu pendant la phase « active » de son attaque.
  En les espaçant 2 fois plus, il a fallu allonger cette phase (2,75 s → 5 s), sinon elle se serait
  arrêtée avant la fin des téléportations.

## Étape 174 : six réglages (Aspiration, Combat doré, M le Maudit, Sablier, Boss des Ruines, Éclair)

**Ce qu'on a fait**
- **Aspiration** : anneaux un peu plus transparents, et force divisée par 2 (ennemis attirés à 3 m/s au
  lieu de 6, projectiles déviés 2 fois moins vite).
- **Combat doré** : les ennemis lâchent **3 fois** plus d'or (au lieu de 2).
- **M le Maudit** : encore 2 fois plus rare, **1 fois sur 80**.
- **⌛ Sablier ensorcelé** : il n'allonge plus les **étourdissements** (seul le Marteau sonnant le fait).
- **Boss des Ruines** : **-10 % de PV** (1944 au lieu de 2160).
- **L'Éclair** (Mjölnir, Kirin) fige et secoue un peu moins le jeu quand il frappe (× 0,6).
- L'icône de **Supersub** devient 🌙 : ⭐ était déjà celle des cartes « Général ».

**Notions apprises**
- **Interpolation (`lerpf`)** : `lerpf(a, b, t)` donne un nombre entre `a` (quand `t` = 0) et `b` (quand
  `t` = 1). L'opacité des anneaux de l'Aspiration passe ainsi doucement de 0,4 (au bord) à 0,06 (au centre).
- **Un « return » qui choisit** : dans `_facteur_duree`, un étourdissement renvoie tout de suite le
  facteur du Marteau sonnant ; seuls les autres malus arrivent à la ligne suivante (celle du Sablier).
- **Un réglage par attaque** : `facteur_ressenti` (1 par défaut) permet d'adoucir la micro-pause d'une seule
  attaque (l'Éclair) sans changer celle des autres.

## Étape 175 : l'objet Coup de grâce

**Ce qu'on a fait**
- Nouvel objet **neutre ☠ Coup de grâce** (90 or, 35 Essence chez la Collectionneuse) : tes coups font
  **2 fois plus de dégâts aux ennemis étourdis**.

**Notions apprises**
- **Ranger un réglage chez le joueur, le lire chez l'ennemi** : l'objet écrit `{ "etourdi": 2 }` dans une
  liste du joueur (`multiplicateurs_contre_statut`). Quand un ennemi reçoit un coup, il regarde cette liste
  et, s'il porte le statut, multiplie les dégâts. L'objet n'a donc rien à faire pendant le combat.
- **Un dictionnaire** associe des clés à des valeurs (`{ clé: valeur }`), comme un petit carnet : ici,
  le nom d'un statut → le multiplicateur de dégâts.

## Étape 176 : Pas de l'éclair (15 dégâts) et Pas de l'éclair 2

**Ce qu'on a fait**
- **✨ Pas de l'éclair** : l'éclair lancé par la roulade fait maintenant **15 dégâts** (en plus de la charge
  de foudre).
- Nouvelle carte **✨ Pas de l'éclair 2** (après Pas de l'éclair) : l'éclair touche **les 2 ennemis les plus
  proches**, fait **30 dégâts**, va **2 fois plus loin** (20 m) et **compte comme un projectile** (la
  Lentille du mage le renforce, par exemple).

**Notions apprises**
- **Trier une liste** : `sort_custom(func(a, b): return ...)` range les ennemis du plus proche au plus loin ;
  `slice(0, 2)` garde ensuite les 2 premiers. La petite fonction écrite sur place s'appelle une **lambda**.
- **Une carte qui en renforce une autre** : Pas de l'éclair 2 ne fait rien seule. À chaque roulade, le Pas
  de l'éclair regarde les objets du joueur et additionne ce que ses renforts lui apportent.
- **L'ordre compte** : on marque le coup « projectile » AVANT `preparer_coup`, car c'est là que les objets
  des projectiles (Lentille du mage) regardent s'il en est un.

## Étape 177 : Combo de vent, Combo de vent 2, et les prérequis du Pas de l'éclair

**Ce qu'on a fait**
- **Combo de vent** : les premiers coups attirent toujours l'ennemi, mais le **dernier ne le repousse plus**.
- Nouvelle carte **Combo de vent 2** (après Combo de vent) : le dernier coup **repousse légèrement** (deux
  fois moins loin qu'un coup de vent ordinaire).
- **✨ Pas de l'éclair** : demande l'Estoc de foudre et le **niveau 3** en Foudre (au lieu de 4).
- **✨ Pas de l'éclair 2** : demande Pas de l'éclair et le **niveau 4** en Foudre.

**Notions apprises**
- **Remplacer plutôt que multiplier** : la poussée du dernier coup est REMPLACÉE par chaque carte
  (0, puis 0,5). Si on la multipliait, 0 × 0,5 donnerait encore 0 : le niveau 2 ne changerait rien !
- **-1 pour dire « rien »** : `recul_dernier_coup = -1` veut dire « cette carte ne touche pas à la
  poussée » (une poussée ne peut pas être négative ici, donc -1 ne gêne personne).

## Étape 178 : les boss peuvent être étourdis

**Ce qu'on a fait**
- Le **Coup de pommeau** étourdit maintenant aussi les **boss, mini-boss et M le Maudit** (avant, ils y
  échappaient). Seul le **golem de glace** y reste insensible.
- Un boss étourdi **arrête net son attaque en cours** : le loup-garou retombe de sa ruée, le Vampire
  redevient visible au milieu de sa nuée, le rayon de M le Maudit s'éteint...
- La foudre pouvait déjà les étourdir, mais il leur faut toujours plus de charges (20 pour un boss de
  monde, 10 pour un mini-boss).

**Notions apprises**
- **Séparer deux réglages** : « résister aux interruptions » (les gros coups ne coupent pas son attaque) et
  « être étourdi par un coup » étaient le même réglage. On en a fait deux (`etourdi_par_les_coups`), pour
  qu'un boss résiste aux gros coups mais pas au Coup de pommeau.
- **Un seul endroit qui arrête tout** : chaque attaque spéciale d'un boss vérifie « suis-je en train
  d'attaquer ? » à chaque instant. Passer à l'état ÉTOURDI suffit donc à toutes les arrêter.

## Étape 179 : Soif de sang

**Ce qu'on a fait**
- Nouvelle amélioration générale **🦇 Soif de sang** (carte « Général », proposée après **5 Puissance**) :
  tous les **3 coups de ton arme qui touchent** (combo, attaque chargée, spéciale), tu regagnes **1 % de ta
  vie maximum + 10 % des dégâts du coup** qui déclenche le soin. Le nombre de PV rendus s'affiche en vert.
- Les sorts et les effets des éléments (brûlure, éclairs, orbes...) ne comptent pas. Un coup qui achève un
  ennemi compte.

**Notions apprises**
- **Un compteur rangé sur le joueur** : la carte (la ressource) est partagée d'une partie à l'autre ; on
  range donc le compte des coups sur le joueur avec `set_meta`, qui disparaît avec lui à la fin de la partie.
- **Le pourcentage de la vie max** : `points_de_vie.maximum * 0.01` donne 1 % de la vie maximum du moment
  (elle grandit avec Vigueur : le soin aussi).

## Étape 180 : l'objet Transformateur

**Ce qu'on a fait**
- Nouvel objet de la famille Foudre **⚙ Transformateur** (trésors, Shopper ; 35 Essence chez la
  Collectionneuse) : tu gagnes **10 % de ta vitesse de déplacement actuelle en vitesse d'attaque**.
  À vitesse normale : +10 % ; si tu vas 30 % plus vite (Agilité, Surcharge, Vent arrière...) : +13 %.
- Le nouvel emoji ⚙ a été ajouté à la police des emojis du jeu.

**Notions apprises**
- **Une propriété** : `facteur_vitesse_attaque` se lit comme une variable, mais un petit bout de code
  (`get:`) la recalcule à chaque lecture. Ainsi, la vitesse d'attaque suit la vitesse du moment, sans
  qu'on ait à la mettre à jour nous-mêmes.
- **Un seul endroit pour une règle** : toutes les parties du combat lisent la vitesse d'attaque au même
  endroit. Le jour où un autre objet la change, il suffira de toucher cette propriété.

## Étape 181 : armes plus fortes, premier boss moins solide

**Ce qu'on a fait**
- **Tous les dégâts des armes +30 %** : chaque coup de l'épée et de l'arme de jet (combo, attaques chargées,
  spéciales). Exemples : Taille 10 → 13, Tourbillon 30 → 39, Estoc 25 → 32,5, Piège à kunai 35 → 45,5.
- **Boss des Ruines** (premier boss de monde) : **-20 % de points de vie**, 1944 → 1555.

**Notions apprises**
- **Changer les données, pas le code** : les dégâts de chaque coup sont écrits dans son fichier `.tres`.
  On a multiplié chaque nombre par 1,3 : le jeu ET le menu du maître d'armes utilisent ces nombres.
- **Les nombres à virgule** : un coup peut faire 5,2 dégâts. Le jeu garde la virgule pour ses calculs,
  et arrondit seulement pour l'affichage (5).

## Étape 182 : le style toon (dessin animé)

**Ce qu'on a fait**
- Le jeu passe en **style toon** : la lumière est faite d'**aplats nets** (éclairé / à l'ombre, sans long
  dégradé ni reflet brillant), et un **contour sombre** entoure le héros, les ennemis, le mannequin, les
  murs et les obstacles des salles.
- Un ennemi transparent (spectre, vampire intangible) perd son contour le temps d'être transparent.

**Notions apprises**
- **Le mode de lumière « toon »** : un matériau Godot sait calculer la lumière de plusieurs façons
  (`diffuse_mode`). En mode `DIFFUSE_TOON`, il passe d'un coup de la lumière à l'ombre. La netteté de cette
  limite dépend de la rugosité (`roughness`) : petite = limite nette.
- **La coque inversée** (le contour) : on redessine la forme un peu plus grosse, en noir, en ne gardant que
  ses faces de **derrière** (`cull_mode = CULL_FRONT`). La vraie forme cache presque tout : seul le bord qui
  dépasse se voit, et c'est le contour.
- **`next_pass` et `material_overlay`** : deux façons de dessiner un 2e matériau sur la même forme.
  `next_pass` est attaché au matériau (celui du personnage, rien qu'à lui) ; `material_overlay` est
  attaché à la forme (pratique pour les murs, dont le matériau est partagé).
- **Un shader** (`contour_boite.gdshader`) : un petit programme exécuté par la carte graphique pour chaque
  sommet et chaque pixel. Le nôtre pousse chaque coin d'une boîte vers l'extérieur, pour un contour sans trou.
- **Des fonctions « static »** : `StyleToon.contour()` s'appelle sans créer d'objet StyleToon. Une
  variable `static var` est partagée par tout le jeu : on y garde les matériaux de contour déjà créés.

## Étape 183 : le héros en 3D (le Chevalier)

**Ce qu'on a fait**
- Le héros n'est plus une capsule bleue : c'est un **chevalier animé** (modèle gratuit KayKit, licence
  CC0), en style toon avec contour. Il respire au repos, marche ou court selon sa vitesse, roule, accuse
  les coups, lance ses sorts, et tombe quand il meurt.
- Chaque coup a un **geste** : taille, balayage, estoc (coup droit), tournoiement, lancer, écrasement.
  Par défaut, le jeu le devine d'après la zone du coup (un tour complet = tournoiement...). On peut le
  choisir à la main dans l'Inspecteur (champ « Geste » d'une attaque).
- La lame de couleur (élément du combo, orange pendant la charge) devient une **traînée lumineuse**
  qu'on voit seulement pendant le coup : c'est le chevalier qui tient l'épée.
- Si le modèle ne se charge pas, le héros redevient la capsule : le jeu marche quand même.

**Notions apprises**
- **Un fichier glTF (.glb)** : le format standard des modèles 3D animés (Blender sait l'exporter).
  Il contient les formes, le squelette (les « os » qui font bouger les formes) et les animations.
- **L'importation** : Godot transforme le .glb en scène qu'il sait lire vite, et note ses réglages dans
  un fichier `.import` (à committer avec le modèle).
- **AnimationPlayer** : le lecteur d'animations du modèle. `play(nom, fondu)` passe d'une animation à
  l'autre en douceur ; `speed_scale` la joue plus vite ou plus lentement (pour caler un coup d'épée de
  1 seconde sur une attaque de 0,3 seconde).
- **Une fiche de modèle** (`DescriptionModele`) : le code ne connaît pas les noms des animations ; ils sont
  écrits dans la fiche. Un modèle fait dans Blender aura sa propre fiche, sans changer le code.
- **Les signaux** : le combat annonce « une attaque part » (`attaque_lancee`) ; le joueur l'écoute et
  fait jouer le geste. Le combat n'a pas besoin de savoir qu'il y a un modèle.

## Étape 184 : les ennemis en 3D

**Ce qu'on a fait**
- Les ennemis « humains » ont maintenant un **modèle 3D animé** (KayKit, licence CC0), en style toon :
  barbare (ennemi de base), voleur à l'arbalète (archer), squelettes (squelette, nécromancien, Champion
  des Ruines, Colosse d'os), chef barbare géant (boss des Ruines), mage géant (M le Maudit).
- Ils marchent, courent, attaquent avec un geste (coup de hache, tir d'arbalète, sort, tour sur
  soi-même, coup au sol...), accusent les coups, et tombent quand ils meurent. Les squelettes sortent de
  terre et s'effondrent en tas d'os.
- On les « lit » toujours aussi bien : un **voile rouge** monte pendant qu'ils préparent leur coup, un
  **flash blanc** quand ils sont touchés, la couleur de leurs statuts, et une lueur quand un boss s'énerve.
- Loups, golem, corbeau, spectre, élémentaires, Vampire... gardent leur forme simple (en style toon), en
  attendant leurs modèles faits dans Blender.

**Notions apprises**
- **Un os et un « BoneAttachment3D »** : les armes des squelettes sont des fichiers à part. On les accroche
  à l'os de la main (`handslot.r`) : le BoneAttachment3D suit cet os pendant les animations.
- **Les scènes héritées** : le squelette « hérite » de la scène de l'ennemi de base. Il reprend tout ce
  qu'elle contient, y compris son modèle (le barbare) ! On écrit donc `modele = null` (ou un autre modèle)
  dans chaque scène héritée qui ne doit pas l'avoir.
- **Garder un fichier en mémoire** : Godot oublie un fichier dès que plus rien ne s'en sert. Une
  variable `static var` (partagée par tout le jeu) garde les modèles déjà lus : pas de nouvelle lecture
  (ni d'à-coup) à chaque vague.

## Étape 185 : le décor des salles

**Ce qu'on a fait**
- Les salles ne sont plus de grosses boîtes de couleur : le sol est fait de **dalles de pierre**, les
  murs sont en **pierre taillée** (3 m de haut au fond et sur les côtés), et le mur du bas de l'écran est
  un **muret** bas, pour qu'il ne cache jamais le héros. Les piliers et les murets du plan sont remplacés
  par de vrais piliers et murets en pierre.
- Des **objets** sont posés le long des murs (tonneaux, caisses, tombes, cristaux...) et accrochés aux murs
  (torches, bannières), jamais devant une porte, au point de départ ou au centre de la salle (coffre,
  fontaine, marchand). Leur place change à chaque salle.
- Chaque monde a son allure : **Ruines** (dalles envahies d'herbes et de terre, bannières rouges, tonneaux),
  **Glacier** (pierre de glace bleue, piliers en cristaux, amas de cristaux), **Crypte** (pierre violacée,
  dalles d'ardoise, tombes, cercueils, crânes à bougies, os éparpillés, bannières vertes).
- Le jeu ne change pas : les collisions restent les boîtes du plan de salle (elles sont seulement cachées).
- Pièces 3D : packs **KayKit Dungeon Remastered** et **KayKit Halloween Bits** (licence CC0, Kay Lousberg).

**Notions apprises**
- **Un « kit » de pièces** : un seul fichier .glb qui contient plein de petites pièces (une dalle, un mur,
  un tonneau...), chacune avec son nom. Le jeu le lit une fois, puis pioche les pièces par leur nom.
- **Une palette de couleurs** : les pièces KayKit ne sont pas peintes une par une ; chaque endroit de la
  pièce pointe vers une case d'une petite image de couleurs (la « palette »). Changer la palette change
  les couleurs de toutes les pièces d'un coup : c'est ainsi que les mêmes murs deviennent de la glace
  (Glacier) ou de la pierre violacée (Crypte).
- **MultiMesh** : 100 dalles identiques dessinées en **une seule fois** (une forme, 100 places), au lieu
  de 100 objets. C'est beaucoup plus rapide, surtout sur téléphone.
- **Séparer l'allure et le jeu** : ce qu'on voit (le décor) et ce qui bloque (les boîtes de collision)
  sont deux choses différentes. On peut embellir sans rien casser au jeu.


## Étape 186 : l'ambiance lumineuse des mondes

**Ce qu'on a fait**
- Chaque monde a maintenant sa **lumière** à lui (fichiers `donnees/ambiances/*.tres`) :
  - **Ruines** : un soleil de fin d'après-midi, doré et bas (longues ombres bleutées), une brume chaude
    au loin et de la **poussière dorée** qui flotte dans l'air ;
  - **Glacier** : une lumière froide et claire, des ombres bleues, une brume bleue et de la **neige** qui
    tombe doucement ;
  - **Crypte** : un **clair de lune** violet, une brume basse au ras du sol et des **feux follets** verts.
- Les **flammes brillent** : les torches, les bougies des crânes et de l'autel, les lanternes, et un peu
  les cristaux de glace. Chaque flamme a un **halo** qui vacille, une tache de lumière chaude au sol, et
  les plus proches **éclairent vraiment** les murs et le héros autour d'elles (3 ou 4 par salle au plus).
- Les **bords de l'écran** sont doucement assombris (la « vignette »), d'une couleur propre à chaque monde.
- Nouvelle option dans **Pause → Options** : « Lumières des torches ». Décochée, les flammes brillent
  toujours mais n'éclairent plus autour d'elles (plus léger pour un téléphone qui rame).

**Notions apprises**
- **La lumière ambiante** : ce qui éclaire les zones à l'ombre. En lui donnant une couleur (bleu,
  violet...), on teinte toutes les ombres : c'est ce qui donne le plus de « caractère » à une image.
- **Un soleil bas** fait de longues ombres ; sa couleur (dorée, blanche, bleue) dit l'heure et l'humeur.
- **L'émission** : une partie d'un objet qui brille par elle-même (même dans le noir). Une image en
  noir (« ne brille pas ») avec les flammes en couleur (« brille ») dit au jeu quoi faire briller.
- **Le halo (« glow »)** : ce qui est très lumineux « déborde » un peu autour, comme dans un vrai œil.
- **La brume** : les choses lointaines (ou proches du sol) prennent peu à peu la couleur de la brume.
- **Une vraie lumière (OmniLight3D)** éclaire tout autour d'un point, mais elle coûte cher à dessiner,
  surtout sur téléphone : on en met peu, et une option permet de les couper.
- **Les particules** : beaucoup de petites images qui naissent, bougent et s'effacent (poussière,
  flocons) ; le jeu en met plus dans une grande salle.
- **Un shader** : un petit programme qui dit au téléphone de quelle couleur dessiner chaque point.
  La vignette en est un : plus on va vers les coins, plus c'est sombre.
- **Le « tonemap »** : la façon de ramener les lumières très fortes vers des couleurs affichables
  sans que tout devienne blanc.

## Étape 187 : le style « Grimoire » des menus

**Ce qu'on a fait**
- Trois maquettes de style ont été dessinées (Grimoire, Parchemin, Toon) ; la personne a choisi **Grimoire**.
- Tous les menus du jeu changent d'un coup : montée de niveau, trésors, boutique, menu Pause (et ses
  onglets), Collectionneuse, maître d'armes, pupitre de la salle d'essai, boîtes de dialogue, fin de partie.
  Panneaux sombres à bordure dorée, titres en lettres gravées dorées, texte couleur parchemin, boutons
  à cadre doré, onglets et barres de défilement assortis.
- Deux nouvelles polices (gratuites, licence OFL) : **Cinzel** pour les titres, **Alegreya** pour le texte.

**Notions apprises**
- **Un thème (Theme)** : un fichier qui dit à quoi ressemble chaque sorte de contrôle (bouton, panneau,
  texte, onglet...). On le donne au projet entier (Projet > Paramètres du projet > GUI > Theme > Custom) :
  tous les menus le suivent, sans toucher à chacun.
- **Les « overrides »** (réglages propres à un nœud) passent avant le thème. On a retiré les cadres et
  couleurs posés à la main dans chaque menu, pour que le thème s'applique partout.
- **Une variante de type (theme_type_variation)** : une version d'un contrôle dans le thème, par exemple
  « Titre » = un Label en lettres gravées dorées. On l'écrit sur le nœud (inspecteur : Theme > Type Variation).
- **Une StyleBox** : la « boîte » dessinée derrière un contrôle : couleur de fond, bordure, coins arrondis,
  ombre, marges intérieures. Un bouton en a une par état : normal, survolé, appuyé, désactivé, choisi.
- **Une police de secours (fallback)** : quand une police n'a pas un caractère (un emoji), Godot le cherche
  dans la police de secours.
- **Préparer une police** : on peut n'en garder que les caractères utiles (plus léger pour le web),
  choisir une graisse, et même l'agrandir, avec l'outil `fonttools`.

## Étape 188 : des cartes de choix animées

**Ce qu'on a fait**
- Les cartes de la montée de niveau, des trésors, de la boutique et de l'amélioration du sort sont
  refaites dans le style Grimoire : un bandeau de la couleur de l'élément en haut (deux couleurs pour une
  combinaison), la catégorie en petites capitales, un médaillon rond avec l'emoji, le nom en lettres
  gravées, la description, puis les prérequis, ce que le sort remplace ou le prix.
- Elles apparaissent l'une après l'autre en grandissant, grossissent un peu au survol (ou quand on les
  choisit au clavier / à la manette) avec une lueur de leur couleur, et un reflet de lumière les traverse.
- Sur téléphone, on peut maintenant faire défiler la liste en glissant le doigt sur une carte.

**Notions apprises**
- **Un contrôle fait maison** : `CarteChoix` est un `PanelContainer` (un cadre qui prend la taille de ce
  qu'il contient) avec son propre signal `pressed`, comme un bouton. Un `Button` ne grandit pas avec ce
  qu'on met dedans : d'où ce choix.
- **`_draw()`** : une fonction où l'on dessine soi-même (rectangles, polygones). Le bandeau, le filet doré
  et le reflet sont dessinés ainsi ; `queue_redraw()` demande de redessiner.
- **Un Tween** anime une propriété d'un nœud (transparence, taille) en douceur. `set_delay()` le fait
  attendre, `from()` dit d'où partir, `TRANS_BACK` le fait dépasser un peu puis revenir (effet « ressort »).
  `set_ignore_time_scale(true)` : il avance même quand le jeu est ralenti.
- **Le pivot** (`pivot_offset`) : le point autour duquel un contrôle grossit ou tourne ; au centre de la
  carte, elle grossit « sur place ».
- **Le filtre de souris « Pass »** : la carte reçoit le toucher, puis le laisse aussi à son parent (la
  liste qui défile). On ne choisit la carte que si le doigt n'a presque pas bougé.
- **Le focus caché** : `grab_focus(true)` donne le focus (pour la manette) sans le montrer ; au tactile,
  aucune carte n'est mise en avant avant qu'on la touche.

## Étape 189 : la Collectionneuse, le maître d'armes et le menu Pause en cartes

**Ce qu'on a fait**
- La **Collectionneuse** montre des cartes : la sorte de chose (arme, sort, objet et son élément),
  son emoji, sa description et son prix en 💎 Essence. Ce qui est débloqué est marqué « Débloqué » en
  vert ; ce qu'on vient d'acheter fait une petite fête. Les « ??? » montrent l'exploit à réussir avec
  une barre qui se remplit.
- Chez le **maître d'armes**, les coups et les sorts sont aussi des cartes : ceux du combo et le sort
  de départ brillent, ceux qui sont verrouillés sont grisés.
- Dans le **menu Pause**, les améliorations et les objets sont de petites cartes à lire.

**Notions apprises**
- **Réutiliser un contrôle** : la même `CarteChoix` sert partout. On lui a ajouté des réglages
  (« choisissable », « choisie », version compacte) plutôt que de refaire une carte par menu.
- **Une barre d'avancement (ProgressBar)** : une valeur entre 0 et un maximum, dessinée par le thème.
- **`await`** : « attendre » quelque chose (ici, l'image suivante) au milieu d'une fonction, le temps
  que les cartes soient placées, avant de faire défiler la liste jusqu'à l'une d'elles.

## Étape 190 : l'interface en jeu

**Ce qu'on a fait**
- En haut à gauche, une « plaque » : le niveau dans un médaillon doré, entouré d'un anneau violet qui
  se remplit avec l'expérience ; la barre de vie (avec une traînée claire quand on perd de la vie, une
  lueur verte quand on se soigne, une bordure qui bat quand il reste peu de vie) ; l'or et l'Essence.
- En bas à droite (clavier et manette) : le sort dans un médaillon rond, avec sa recharge en « camembert »,
  ses utilisations et un anneau de lumière quand il est prêt. Au tactile, le bouton du sort a aussi cet
  anneau.

**Notions apprises**
- **Dessiner l'interface soi-même** (`_draw()`) : cercles (`draw_circle`), arcs (`draw_arc` : l'anneau
  d'expérience), boîtes (`draw_style_box`), textes (`draw_string`, avec un contour pour bien les lire).
- **`draw_set_transform()`** : déplacer et agrandir ce qu'on dessine ensuite (le nombre qui « saute »).
- **Une valeur affichée qui rattrape la vraie** : à chaque image, on la rapproche un peu de la vraie
  (`lerpf`, `move_toward`) ; c'est ce qui rend les barres fluides.
- **Le temps réel** : `Time.get_ticks_msec()` avance même quand le jeu est ralenti, contrairement au
  `delta` de `_process()`.

## Étape 191 : les effets visuels des sorts

**Ce qu'on a fait**
- Chaque sort lancé fait un **éclat** de sa couleur aux pieds du héros (anneau qui s'élargit, étincelles).
- La **Boule de feu** a un halo et une traînée de flammes ; son explosion est une boule de flammes avec
  des braises, de la fumée et une onde au sol qui montre jusqu'où elle a touché.
- Le **Torrent** est une goutte allongée qui laisse des gouttelettes et éclabousse en touchant.
- La **Bourrasque** souffle des traits de vent qui filent dans le cône, avec des bouffées de poussière.
- La **Surcharge** entoure le héros de petits éclairs qui crépitent et d'une lueur violette.

**Notions apprises**
- **Les particules (CPUParticles3D)** : un nœud qui fait naître plein de petites images. On règle combien
  (`amount`), combien de temps elles vivent (`lifetime`), d'où elles partent (`emission_shape`), dans
  quelle direction et à quelle vitesse, la pesanteur (`gravity`), le freinage (`damping`), leur taille
  au fil de leur vie (une courbe, `Curve`) et leur couleur (un dégradé, `Gradient`).
- **Une seule fois ou en continu** : `one_shot` pour une explosion (toutes d'un coup grâce à
  `explosiveness`), en continu pour une traînée.
- **Coordonnées du monde** (`local_coords` décoché) : les particules restent là où elles sont nées, même si
  le projectile avance ; c'est ce qui dessine une traînée. Quand le projectile disparaît, on garde sa
  traînée un instant (`reparent()` : changer un nœud de parent sans le recréer).
- **Le mélange additif** (`blend_mode` ADD) : la couleur s'ajoute à ce qu'il y a derrière, comme de la
  lumière ; le noir devient donc invisible.
- **Une image fabriquée en code** (`GradientTexture2D` en cercles) : un rond doux, sans fichier à importer.
- **Un effet réglable dans l'éditeur** : les explosions sont des scènes (`acteurs/effets/sorts/`) dont on
  peut changer les particules à la main ; le script `EffetPonctuel` les lance puis les efface.

## Étape 192 : dix réglages (demande du 04/12/2026)

**Ce qu'on a fait**
- **M le Maudit** ne surgit plus jamais dans une salle où il y a une **fontaine**.
- **Combat doré** : les ennemis lâchent **4 fois** plus d'or (3 avant).
- **Marée haute** renforce aussi les **sorts d'eau** (le Torrent) : +20 % par prise.
- Les **combinaisons élémentaires** (Vents ardents, Njord, Aquafulgur, Supersub) arrivent au **niveau 8**
  dans les deux éléments (10 avant).
- L'**aspiration** (anneaux verts au sol) est encore plus transparente.
- La **lumière** est plus douce : moins de halo, des flammes de torches moins fortes.
- Avec **Souplesse**, le héros esquive d'une **vraie roulade** : un tour complet vers l'avant.
- La vague suivante arrive **10 s plus tard** (27 s au lieu de 17).
- Les **maisons de monstres** sont 2 fois plus rares (une salle sur vingt).
- Le **tableau de fin**, après une mort, dit **dans quelle salle** on est tombé (« Mort dans », « Salle »).

**Notions apprises**
- **Tourner autour d'un point** : pour faire tourner le modèle autour de sa taille (et pas de ses pieds),
  on le ramène au point de rotation, on le tourne, puis on le remet en place : c'est ce que calcule
  `Transform3D(base, pivot - base * pivot)`.
- **Un groupe pour retrouver des nœuds** : chaque fontaine rejoint le groupe « fontaines » ; la partie
  regarde si l'une d'elles est dans la salle (`is_ancestor_of` : « ce nœud est-il à l'intérieur de
  celui-là ? »).
- **Un paramètre facultatif** (`nom_salle: String = ""`) : on ajoute une information à une fonction sans
  changer les endroits qui l'appellent déjà.

## Étape 193 : réglages du 05/12/2026

**Ce qu'on a fait**
- Les **combinaisons élémentaires** demandent maintenant le **niveau 7** dans les deux éléments.
- Le **coffre-fort de Midas**, le **Parieur** et le **Frère de sang** sont 2 fois plus rares (1 porte sur 40).
- **Tout coup du joueur interrompt un ennemi qui attaque** (pas les boss, les mini-boss, M le Maudit ni le
  golem de glace).
- Le **Glacier** a **une salle de plus** avant son boss (7 au lieu de 6).
- On peut ouvrir le **menu Pause pendant le choix d'un bonus** (Échap, Start ou le bouton « Menu Pause »),
  pour regarder son inventaire avant de choisir.

**Notions apprises**
- **Mémoriser d'où l'on vient** : la variable `pause_sur_choix` retient que la pause a été ouverte depuis
  l'écran de choix ; en la fermant, on rouvre ce choix au lieu de relancer le jeu.
- **Une fonction qui répond par vrai ou faux** (`_est_interrompu_par(coup)`) rend une règle à plusieurs
  conditions facile à lire et à changer à un seul endroit.

## Étape 194 : de vrais coffres (05/12/2026)

**Ce qu'on a fait**
- Les coffres sont maintenant de **vrais coffres 3D** (pack KayKit) au lieu de deux boîtes. Le couvercle
  **bascule** quand on l'ouvre, et des **étincelles jaillissent**. Fermé, un coffre a une lueur au sol
  et quelques étincelles qui montent.
- **Trésor** : bois et fer. **Statistique** : argent et bleu nuit. **Trésor de Midas** : bien plus grand,
  or et pourpre, plein de pièces, sur un **socle de marbre**, entouré de **tas de pièces d'or**, sous un
  **rayon de lumière dorée** ; il est au milieu des coffres de la salle.

**Notions apprises**
- **Une palette** : une seule petite image contient toutes les couleurs des pièces KayKit (une case par
  matière). En la repeignant (le fer devient de l'or, le bois devient pourpre), on obtient un autre
  coffre sans toucher à sa forme.
- **Une charnière** : le couvercle est rangé dans un nœud vide placé à l'endroit de la charnière ; il
  suffit de faire tourner ce nœud (`rotation.x`) pour que le couvercle s'ouvre comme un vrai.
- **Un shader** (`rayon_lumiere.gdshader`) : un petit programme qui dit au GPU comment colorier chaque
  point d'une forme ; ici, un cylindre de lumière qui s'efface en montant et sur ses bords.
- **`process_mode = ALWAYS`** : ce nœud continue de bouger même quand le jeu est en pause (les étincelles
  et le couvercle s'animent derrière l'écran de choix).

## Étape 195 : le vrai Frère de sang (05/12/2026)

**Ce qu'on a fait**
- Le **Frère de sang** n'est plus une capsule : c'est **le modèle du héros** (le chevalier), **repeint** :
  armure noire, cape rouge sang, visage blême, épée et bouclier noirs. Une lueur rouge l'entoure au sol,
  et il lève le bras quand on accepte son pacte.

**Notions apprises**
- **Repeindre un modèle sans le refaire** : on garde ses formes et ses animations, on change seulement
  son image des couleurs (sa *texture*). La fiche du modèle (`DescriptionModele`) a maintenant un réglage
  `texture` pour ça : le même chevalier sert au héros et à son double.
- **Un personnage qui ne bouge pas peut quand même être animé** : on appelle `mettre_a_jour(delta, 0.0)`
  à chaque image (vitesse 0 = animation de repos).

## Étape 196 : le Shopper du marché noir (05/12/2026)

**Ce qu'on a fait**
- Un nouveau marchand, **très rare** (3 % des salles terminées, 10 fois moins que le Shopper) : le
  **marché noir**, encapuchonné en violet sombre. Il vend des **améliorations de niveau, 300 or l'une**,
  autant qu'on veut : chacune se choisit comme une montée de niveau, sans gagner de niveau.

**Notions apprises**
- **Réutiliser plutôt que réécrire** : l'écran « montée de niveau sans niveau » existait déjà pour le
  Frère de sang (`Hud.offrir_ameliorations`) ; le marché noir n'a qu'à faire payer, puis l'appeler.
- **Extraire une fonction** (`_placer_marchand`) : le Shopper et le marché noir se posent de la même
  façon ; une seule fonction, deux appels.
- **Vérifier avant de faire payer** : s'il n'y a plus rien à proposer, le marchand ne vend rien (on ne
  paie jamais pour un écran vide).

## Étape 197 : les créatures du Glacier ont leurs modèles (05/12/2026)

**Ce qu'on a fait**
- Les ennemis du 2e monde ne sont plus des capsules :
  - **loup des glaces** : un vrai loup à quatre pattes, gris-bleu glacé, yeux bleus ;
  - **loup alpha** (mini-boss) : le même loup, beaucoup plus grand et plus sombre, yeux ambre ;
  - **golem de glace** : un robot de glace qui saute en arrivant (il garde sa résistance aux coups) ;
  - **esprit du blizzard** : un mage de glace, blanc et bleu ;
  - **Loup-garou** (boss) : une bête debout, fourrure sombre, oreilles pointues, yeux jaunes ; il lève
    les bras pour hurler quand il appelle la meute.
- Le loup vient d'un renard gratuit (exemples glTF de Khronos), le golem d'un robot gratuit (Quaternius) :
  ils sont repeints aux couleurs du Glacier par un petit programme (`outils/modeles/preparer_creatures.py`).

**Notions apprises**
- **Les unités d'un modèle** : le renard était en centimètres (1,5 m de long = 150 unités) et le robot
  cachait une échelle × 100 dans son squelette. On les remet en **mètres**, sans rien changer à leur
  allure : sinon le contour du style toon (épais de quelques centimètres) devient 100 fois trop gros.
- **Les licences** : « CC0 » = libre, sans rien à faire ; « CC BY » = libre **à condition de citer les
  auteurs**. Le squelette du renard est en CC BY : leurs noms sont dans `modeles/creatures/LICENCE_loup.txt`.
- **Accrocher un objet à un os** : les oreilles du Loup-garou sont un petit modèle à part, posé sur l'os
  de la tête (`objet_tete`) : elles suivent la tête dans toutes les animations.
- **Un modèle sans animation d'attaque** : le loup n'en a pas ; il bondit avec son animation de course.
  Et quand le Loup-garou court autour de la salle, on ne joue pas de geste (`anim_estoc` vide) : il garde
  l'animation de course, à la bonne vitesse.

## Étape 198 : réglages du 05/12 (Torrent, Voyageur, mondes, Frère de sang, M le Maudit) (05/12/2026)

**Ce qu'on a fait**
- **Torrent** : 15 dégâts par jet (10 avant), aux trois niveaux du sort.
- **Voyageur D.D** : on peut retirer jusqu'à **5 objets** (3 avant).
- **Expérience** : les ennemis du Glacier en donnent **+50 %**, ceux de la Crypte **+100 %** (boss compris).
- **Plus de salles** : 9 salles avant le boss au Glacier (7 avant) et dans la Crypte (6 avant).
- **Frère de sang** : 3 améliorations au lieu de 2.
- **M le Maudit** vaincu laisse **trois coffres** : le coffre au trésor, un trésor de Midas et un coffre de
  statistique.

**Notions apprises**
- **Un réglage par monde** (`Monde.multiplicateur_experience`) plutôt qu'un réglage par ennemi : on change
  un seul nombre dans `glacier.tres` et tous les ennemis du monde suivent.
- **Passer un réglage de proche en proche** : le monde le donne à la partie, la partie à la salle, la salle à
  chaque ennemi qu'elle fait apparaître (comme les PV et les dégâts).
- **Une boucle pour placer une rangée d'objets** : on calcule l'écart entre deux coffres et le milieu de la
  rangée, puis chaque coffre se place à « milieu − demi-rangée + numéro × écart ».

## Étape 199 : Larme d'ondine, Combativité et Focus (05/12/2026)

**Ce qu'on a fait**
- Un nouvel objet d'eau, **Larme d'ondine** 💧 : +50 PV maximum (dans les coffres et chez le Shopper).
- Deux améliorations générales (carte « Général », une fois chacune) :
  - **Combativité** 🌱, après 2 Vigueur : +30 PV maximum, et +20 PV à la fin de chaque salle ;
  - **Focus** 👁, après 2 Concentration : une utilisation de plus pour le sort (s'il est offensif).

**Notions apprises**
- **Un nouveau « crochet »** : `quand_salle_terminee()` ne fait rien dans `Amelioration` ; Combativité
  le remplace. La partie n'a qu'à prévenir toutes les améliorations du joueur à la fin d'une salle :
  une future amélioration « fin de salle » n'aura rien à changer dans la partie.
- **`is`** (« est-ce un ... ? ») : dans la liste des objets du joueur, on ne prévient que ceux qui sont des
  `Amelioration` (les autres objets n'ont pas ce crochet).
- **Réutiliser une fonction existante** : Focus appelle `ajouter_utilisations()`, déjà écrite pour le
  Parchemin d'écho.

## Étape 200 : la salle de la Loterie (05/12/2026)

**Ce qu'on a fait**
- Une nouvelle salle, **une fois par monde** (toujours avant le boss) : **le forain** (un mage en
  costume rouge et or) et sa **grande roue**. On lui parle : un tirage gratuit. La roue tourne, ralentit
  et s'arrête sur un lot : Vigueur, Puissance, Agilité ou Concentration (1 à 3 fois), 2 niveaux,
  300 pièces d'or ou un trésor de Midas. Puis la roue disparaît.
- La Loterie remplace une porte à un moment tiré au hasard ; si on ne la prend pas, elle revient, et au
  dernier choix avant le boss c'est la seule porte.

**Notions apprises**
- **Construire une forme en code** (`SurfaceTool`) : les parts colorées de la roue sont des triangles
  (le centre + deux points du bord), avec une couleur par sommet.
- **Les angles** : un point du cercle à l'angle θ est en (sin θ, cos θ) × rayon. Pour qu'une part
  s'arrête sous l'aiguille, on calcule l'angle d'arrivée, puis on ajoute plusieurs tours complets.
- **Un Tween qui ralentit** (`EASE_OUT`, `TRANS_QUART`) : rapide au début, très lent à la fin, comme
  une vraie roue de foire.
- **`await`** : « attends ce signal » ; le forain attend que la roue s'arrête (`arretee`) avant de
  donner le lot.

## Étape 201 : 10 plans de salle (05/12/2026)

**Ce qu'on a fait**
- **10 nouveaux plans de salle** pour les combats et les trésors des 3 mondes : la cour, la galerie, la
  croix, les alcôves, l'équerre, les murets, la nef, l'éboulis, le T et le vestibule. Ils restent
  presque carrés ou rectangulaires (des niches, une aile, une entrée), pour garder un bon gameplay.
- Les salles **alternent** : un plan vu dans les 4 dernières salles n'est pas repris tout de suite.
- **2 nouvelles arènes de boss** (la grande cour, la grande croix), très dégagées au milieu.
- Le décor de chaque monde (dalles, murs, torches, objets) habille aussi les salles qui ne sont pas de
  simples rectangles.

**Notions apprises**
- **Générer des fichiers avec un petit programme** : on décrit chaque salle en quelques lignes
  (rectangles du sol, obstacles, repères) dans `outils/salles/generer_plans.py`, et le programme écrit
  les scènes `.tscn`. Il calcule lui-même les murs tout autour du sol, vérifie que rien n'est mal placé
  (repères sur le sol, coffres hors des piliers, centre libre) et dessine un aperçu de chaque plan.
- **Un sol en plusieurs morceaux** : une salle en T = 2 rectangles (« Forme » et « Forme2 »). Le premier
  reste le sol « principal » (son centre = le centre de la salle).
- **« Tâter » de chaque côté** : pour savoir de quel côté un mur regarde, on teste si le point juste devant
  chacune de ses faces est sur le sol. Plus sûr que « vers le centre » quand la salle a des coins rentrants.
- **Éviter les répétitions** : on garde une petite liste des derniers plans tirés ; quand elle dépasse
  4, on retire le plus ancien (`pop_front()`), comme une file d'attente.

## Étape 202 : la clairière du hub (05/12/2026)

**Ce qu'on a fait**
- Le hub devient une **grande clairière ronde en ruines** : herbe, arbres d'automne, rochers, colonnes
  brisées, chemins de pierres et feuilles qui tombent.
- Au centre : une **grande statue en or du héros**, sur un socle de pierre. Elle devient transparente
  quand on passe derrière, pour ne jamais cacher le héros.
- **Chaque personnage a son coin** : armes pour le maître d'armes, étagères de fioles pour la
  Collectionneuse, malles pour le Voyageur, trophées de monstres pour Zango, enclos du mannequin, grande
  arche pour le portail des parties.

**Notions apprises**
- **Construire un décor en code** : au lieu de placer 200 pièces à la main dans l'éditeur, le script
  `clairiere.gd` les pose avec des règles (« un arbre tous les 3 m autour du cercle », « une colonne là où
  il n'y a rien »). Un **nombre de départ** (`graine`) rend le hasard toujours identique : la clairière
  est la même à chaque visite.
- **Réserver des places** : chaque chose posée note sa place et sa taille ; avant de poser autre chose,
  on vérifie que c'est libre (la distance entre deux centres doit dépasser la somme des rayons).
- **Une image créée en code** (`Image`, `ImageTexture`) : l'herbe est dessinée pixel par pixel (trois
  verts en vagues + un peu de hasard + des fleurs), donc pas de fichier image à importer.
- **Figer une animation** : `play()`, puis `seek()` (aller à un instant précis), puis `pause()` : la
  statue garde la pose du héros qui lève son épée.
- **La transparence** d'un matériau (`transparency` + l'alpha de sa couleur) : pour que la statue
  s'efface doucement, on fait varier son opacité un peu à chaque image (`move_toward`).

**Réglage (après essai)** : l'image du hub était un peu floue et trop lumineuse, et des sapins paraissaient
blancs. Dans `donnees/ambiances/hub.tres` : moins de halo (0,5 → 0,25, et seulement sur ce qui brille
beaucoup : seuil 1,25), deux fois moins de brume (0,012 → 0,006, et plus sombre), un soleil un peu plus
doux (1,05 → 0,95) et un peu plus de contraste. Le **halo** (« glow ») fait déborder la lumière des choses
très claires : les sapins jaune pâle, en plein soleil, en étaient délavés.


**Correctif (décor tout blanc)** : sur la version web, les arbres, l'arche, les dalles... étaient tout
blancs. La cause : la lueur des pièces du décor. On voulait « blanc × l'image des lueurs » (noir = ne
brille pas), mais Godot, par défaut, **ajoute** la couleur et l'image (`emission_operator = ADD`) :
blanc + noir = blanc, donc tout le décor brillait en blanc (et le halo débordait sur l'herbe). Une ligne
corrige tout : `emission_operator = EMISSION_OP_MULTIPLY`. Les salles (Ruines, Crypte, Glacier) en
profitent aussi : seules les flammes et les cristaux brillent maintenant.
- **Notion** : lire le code de Godot lui-même (il est public) quand un réglage ne fait pas ce qu'on
  croit : la formule de la lueur y est écrite noir sur blanc.

## Étape 203 : réglages (bouton Pause, Fureur, Bourrasque, Roulade tempête)

**Ce qu'on a fait**
- Pendant une montée de niveau (et tout écran de choix), le bouton du **menu Pause** est maintenant un
  rond « II » **en haut à droite**, à la même place qu'en jeu (avant : un bouton sous les cartes).
- Le **Loup-garou** (boss du Glacier) gagne **1 cumul de Fureur** par loup vaincu, au lieu de 2.
- La **Bourrasque** fait **deux fois plus de dégâts** à tous ses niveaux (16, puis 32 et 48 ; ses
  souffles suivants aussi).
- La **Roulade tempête** va **1,5 fois plus loin** (6 m) au lieu de 2 fois.

**Notions apprises**
- **Les ancres** (`anchor_left`, `anchor_right`...) : elles accrochent un bouton à un bord de l'écran.
  Ancré à droite (1,0) avec des décalages négatifs (`offset_left = -74`), le bouton reste collé au coin
  haut-droit, quelle que soit la largeur de l'écran.
- **Une variante du thème** (`BoutonRond`) : un style de bouton rond (coins arrondis à la moitié de sa
  taille) rangé dans le thème, réutilisable par n'importe quel bouton via `theme_type_variation`.

## Étape 204 : Aquafulgur = Kirin puis Kirin 2

**Ce qu'on a fait**
- **Aquafulgur** (Eau + Foudre) n'a plus que deux cartes : **Kirin** puis **Kirin 2**. Les trois autres
  (Combo, Tourbillon et Estoc d'Aquafulgur) sont retirées. Ces cartes sont **proposées seules** : la
  première fois qu'on choisit Aquafulgur, Kirin est le seul choix.
- **Kirin** rend les orbes d'eau **noires** (avec une lueur violette) et **50 % plus grosses**.
- **Kirin 2** (nouvelle carte) : chaque **éclair** passe d'abord par l'orbe d'eau la plus proche (même
  très loin) et lui donne **1 charge de foudre**, puis file vers l'**ennemi le plus proche du héros**.
  Une orbe à 3 charges lance à son tour un éclair : on peut avoir de belles réactions en chaîne !

**Notions apprises**
- **Un réglage dans les données** (`Element.cartes_seules`) plutôt qu'un « si c'est Aquafulgur » dans le
  code : demain, un autre élément pourra faire pareil en cochant une case.
- **Copier une ressource partagée** (`shape.duplicate()`) : toutes les orbes partagent la même forme de
  collision ; pour en grossir UNE, on lui donne sa propre copie.
- **`call_deferred`** : l'orbe chargée par l'éclair réagit « un peu plus tard » (à la fin de l'image).
  Sinon, un éclair lancerait un éclair qui lancerait un éclair... tous en même temps, les uns dans les
  autres.
- **Une réaction en chaîne qui s'arrête toute seule** : chaque éclair coûte 3 charges et n'en donne
  qu'une ; il y a donc forcément de moins en moins d'éclairs.

## Étape 205 : objet vent « Voile du zéphyr »

**Ce qu'on a fait**
- Nouvel objet de la famille **Vent** : le **Voile du zéphyr** 💨 (90 or chez le Shopper, ou dans les
  coffres). Pendant la roulade, on reste **invulnérable 50 % plus longtemps**.
- Sans lui, on est invulnérable pendant les 80 % du début de la roulade. Avec lui : 120 %, c'est-à-dire
  toute la roulade, et encore un tout petit instant après (le héros reste blanchi pendant ce temps).

**Notions apprises**
- **Un multiplicateur plutôt qu'une valeur** : l'objet multiplie `facteur_invulnerabilite` (× 1,5) au lieu
  de changer la part d'invulnérabilité. Si un autre objet fait pareil un jour, les deux se cumulent.
- **Faire durer un effet après la fin d'une action** : à la fin de la roulade, on calcule ce qui reste
  (`invulnerabilite_apres`) et on le décompte à chaque image, comme un petit chronomètre.

## Étape 206 : la Collectionneuse rangée en onglets

**Ce qu'on a fait**
- Le menu de la Collectionneuse a maintenant **3 onglets** : **Armes**, **Sorts**, **Objets**. Pour les
  sorts et les objets, des **sous-onglets par élément** (🔥 Feu, 💧 Eau, 💨 Vent, ⚡ Foudre, Neutre).
- Chaque onglet dit où on en est : « Objets 12/32 » = 12 débloqués sur 32 (✨ devant s'il y a un exploit
  tout juste réussi dedans).
- Dans chaque sous-onglet, les cartes sont rangées sous trois titres : **À débloquer**, **Exploits à
  réussir**, **Déjà débloqués** (ces dernières en plus petit).
- À l'ouverture, le menu va tout seul là où on peut **acheter quelque chose** avec son Essence.

**Notions apprises**
- **Des onglets faits avec des boutons** : un bouton « à bascule » (`toggle_mode`) reste enfoncé quand on
  appuie dessus ; dans un **`ButtonGroup`**, un seul bouton du groupe peut être enfoncé à la fois (comme
  les boutons d'une vieille radio).
- **`HFlowContainer`** : il range ses enfants en ligne et passe à la ligne suivante quand il n'y a plus de
  place : sur un téléphone étroit, les sous-onglets se mettent sur deux lignes tout seuls.
- **`filter()` avec une petite fonction** (`func(d) -> bool: return ...`) : garder seulement les éléments
  d'une liste qui répondent « vrai » (ex. les objets de la famille Feu).

## Étape 207 : la Collectionneuse, onglet « À acheter » et Voile du zéphyr

**Ce qu'on a fait**
- Le **Voile du zéphyr** 💨 et la **Larme d'ondine** 💧 sont maintenant chez la Collectionneuse
  (35 Essence chacun) : il faut les débloquer avant de les trouver dans les coffres ou chez le Shopper.
- Un nouvel onglet, le premier : **💎 À acheter**. Il réunit tout ce qu'on peut acheter tout de suite
  (armes, sorts et objets mélangés), rangé par sorte, du moins cher au plus cher. Ce qu'on vient
  d'acheter y reste en bas (« Tout juste débloqués ») jusqu'à ce qu'on ferme le menu.
- Sur un téléphone, le nombre de chaque onglet passe sous son titre (« Objets » puis « 12/34 »), pour
  que les 4 onglets tiennent.
- Nouvelle règle : chaque nouvelle arme, chaque nouveau sort et chaque nouvel objet ira chez la
  Collectionneuse. Les onglets se remplissent tout seuls à partir de sa liste.

**Notions apprises**
- **Un retour à la ligne dans un texte** : `"\n"` dans une chaîne de caractères veut dire « passe à la
  ligne ». Un bouton l'affiche sur deux lignes.
- **Trier avec plusieurs critères** : on compare deux petits tableaux `[sorte, prix, nom]` case par case ;
  la 2e case ne compte que si les 1res sont égales (comme l'ordre alphabétique, lettre par lettre).
- **Les données décident** : le menu ne connaît aucun objet par son nom ; il lit la liste de la
  Collectionneuse. Ajouter une ligne à cette liste suffit pour qu'un objet apparaisse dans le bon onglet.

## Étape 208 : les dégâts de tous les sorts doublés

**Ce qu'on a fait**
- **Boule de feu** : 60 dégâts (au lieu de 30), et ses éclats (niveau 3) 24 au lieu de 12.
- **Bourrasque** : 32 dégâts (niveau 2 : 64, puis 32 par souffle ; niveau 3 : 96, puis 64 par souffle).
- **Torrent** : 30 dégâts par jet, à tous les niveaux.
- La Surcharge ne fait pas de dégâts elle-même : rien à doubler. Les gouttes qui jaillissent des orbes
  (Torrent niveau 3) viennent du Mouillé, partagé avec d'autres effets : elles ne changent pas.

**Notions apprises**
- **Les chiffres sont dans les données** : on n'a touché à aucun script, seulement la ligne `degats = ...`
  de chaque fichier de sort (`donnees/sorts/*.tres`). C'est l'intérêt d'une architecture « data-driven ».
- **Une attaque peut en contenir d'autres** : un sort de niveau 3 décrit son coup principal, mais aussi ses
  éclats ou ses souffles d'écho, chacun avec ses propres dégâts : il faut penser à tous les doubler.

## Étape 209 : la Surcharge agrandit la zone des coups

**Ce qu'on a fait**
- Pendant la **Surcharge** (à tous ses niveaux), la **zone touchée par les coups de l'arme est 2 fois
  plus grande** : elle porte 2 fois plus loin, et un coup en rectangle est aussi 2 fois plus large.
  Les projectiles et les pièges de l'arme (jet) sont 2 fois plus gros.
- Quand un coup frappe, la zone dessinée au sol **s'illumine** (couleur violette de la Surcharge, qui
  clignote un peu) et **crépite de petits éclairs**. La lame (ou sa traînée) s'allonge pendant l'attaque.
- Les sorts ne changent pas (seulement les coups de l'arme).

**Notions apprises**
- **Un paramètre facultatif** : `trouver_cibles(lanceur, direction, groupe, echelle := 1.0)`. Si on ne
  donne pas `echelle`, elle vaut 1 : les ennemis, qui utilisent la même fonction, ne changent pas.
- **Agrandir un dessin sans le refaire** : la zone au sol est un `MeshInstance3D` ; changer son `scale`
  (sur X et Z seulement, pour qu'elle reste plate) l'étire, au lieu de fabriquer une nouvelle forme.
- **`to_global()`** : transforme un point « vu depuis la zone » (devant elle, à 1 m) en position dans le
  monde, en tenant compte de sa place, de son orientation et de son échelle. Pratique pour faire
  naître les petits éclairs au hasard DANS la zone.
- **Réutiliser du code** : le dessin en zigzag de l'éclair a été mis à part (`_zigzag`), puis utilisé par
  le grand éclair ET par les petits éclairs, avec d'autres réglages (plus fins, plus brefs).

## Étape 210 : moins d'à-coups (shaders gardés, carte de navigation gardée)

**Ce qu'on a fait**
- Le jeu se figeait un instant à certains moments : Surcharge, nouvelle salle, apparition des ennemis,
  premier boss... La cause la plus probable : la **fabrication des shaders** (voir plus bas).
- Nouveau « gardien » `GardeMateriaux` (autoload) : chaque fois qu'un objet 3D arrive dans le jeu, il
  regarde ses matériaux et garde de côté **une copie de chaque sorte de matériau**, pour toute la séance.
  Ainsi, Godot ne jette plus les shaders : chacun n'est fabriqué **qu'une seule fois**. Avant, le cercle
  d'apparition (ou l'aura de Surcharge) refabriquait son shader à CHAQUE vague (ou activation).
- La **carte de navigation** (le chemin des ennemis) d'un plan de salle n'est plus recalculée à chaque
  fois : elle est gardée et réutilisée la prochaine fois qu'on tombe sur ce plan.
- Rien ne change à l'écran : c'est seulement plus fluide (surtout à partir de la 2e fois).

**Notions apprises**
- **Shader** : le petit programme que la carte graphique exécute pour dessiner un matériau. Godot le
  « compile » (le traduit pour la carte graphique) la première fois qu'il dessine ce matériau. Sur
  téléphone et dans un navigateur (WebGL), ça peut prendre une fraction de seconde : le jeu se fige.
- **Des matériaux partagent un shader** : deux matériaux avec les mêmes cases cochées (transparence,
  « sans lumière »...) mais des couleurs différentes utilisent le même shader ; la couleur lui est
  simplement donnée. Quand plus AUCUN matériau ne s'en sert, Godot le jette pour libérer de la place.
- **Le signal `node_added`** de l'arbre de scène : émis pour chaque nœud qui arrive dans le jeu. Un
  autoload peut l'écouter pour « surveiller » tout ce qui apparaît, sans toucher aux autres scripts.
- **`call_deferred()`** : on attend la fin de l'image pour examiner les objets arrivés, car c'est
  souvent dans leur `_ready()` (juste après leur arrivée) qu'ils reçoivent leurs matériaux.
- **Un cache** (variable `static`) : on garde un résultat long à calculer (la carte de navigation) pour
  le réutiliser au lieu de le recalculer.

## Étape 211 : préchauffage derrière l'écran « Chargement… », fondu entre les salles

**Ce qu'on a fait**
- **Entrée d'un monde** (début de partie, portail) : un écran noir « Chargement… » s'affiche. Derrière, le
  jeu prépare le monde : il charge les **modèles 3D** de tous ses ennemis (boss, mini-boss, M le Maudit,
  créatures invoquées comprises), cherche les matériaux des sorts, objets, projectiles et effets dans les
  fichiers, puis **dessine une fois chaque sorte de matériau** devant la caméra. Les shaders sont donc
  fabriqués pendant l'écran noir, pas en plein combat. Puis l'écran revient en fondu.
- **Changement de salle** : court **fondu au noir**, la salle se construit à l'abri des regards, puis
  l'écran revient. Les ennemis attendent la fin du fondu pour arriver.
- Le gardien note chaque sorte de matériau vue dans un fichier (`user://materiaux_vus.json`) : à la
  partie suivante, même les effets fabriqués en code (éclairs, auras...) sont préparés dès le départ.

**Notions apprises**
- **Préchauffer** : on ne peut pas éviter la fabrication d'un shader, mais on peut choisir QUAND elle a
  lieu : pendant un écran de chargement plutôt qu'en plein jeu.
- **Une scène se lit sans être fabriquée** : `PackedScene.get_state()` donne les réglages écrits dans le
  fichier (`SceneState`), ce qui permet d'y trouver des matériaux sans faire apparaître la scène (un
  projectile fabriqué « pour voir » se mettrait à voler !).
- **Parcourir des données liées** avec une **pile** : on part de quelques ressources (un monde, le
  catalogue des bonus), on lit ce qu'elles citent, qu'on ajoute à la pile, et ainsi de suite. Une liste
  « déjà vues » évite de tourner en rond.
- **Des fonctions qui attendent** (`await`) : `await get_tree().process_frame` attend l'image suivante ;
  une fonction qui contient `await` peut elle-même être attendue (`await rideau.fermer(0.15)`).
- **JSON** : un format de texte simple pour enregistrer des listes et des dictionnaires dans un fichier
  (`JSON.stringify` pour écrire, `JSON.parse_string` pour relire).

## Étape 212 : 2 salles de plus dans chaque monde

**Ce qu'on a fait**
- Chaque monde a **2 salles de plus** avant le boss : les Ruines 8 (au lieu de 6), le Glacier et la
  Crypte 11 (au lieu de 9). La fiche du Lexique sur les boss est à jour.

**Notions apprises**
- **Un seul chiffre à changer** : le nombre de salles est un réglage du fichier de chaque monde
  (`nombre_salles` dans `donnees/mondes/*.tres`). Tout le reste (Loterie tirée parmi les salles,
  compteur « salle / N », porte unique vers le boss) s'adapte tout seul.

## Étape 213 : 3 nouveaux lots à la Loterie

**Ce qu'on a fait**
- La grande roue a maintenant **10 parts** (au lieu de 7) :
  - 🎰 **Super bingo** : 5 améliorations générales, choisies l'une après l'autre (3 cartes à chaque fois) ;
  - 🔄 **Choix supplémentaire** : 3 relances de la boutique du Shopper pour la partie (nouveau bouton
    « 🔄 Relancer » dans la boutique, visible seulement si on a gagné ces relances) ;
  - 🎫 **Carte de fidélité** : les objets du Shopper coûtent 30 % moins cher pour la partie (le sous-titre
    de la boutique le rappelle : « 🎫 Prix -30 % »).
- Les 3 emojis 🎰 🔄 🎫 ont été ajoutés à la police des emojis du jeu.

**Notions apprises**
- **Ranger l'état « de la partie » sur le joueur** : le joueur est recréé à chaque partie. Deux variables
  (`relances_boutique`, `facteur_prix_boutique`) suffisent donc pour un effet qui dure « seulement pour cette
  run » : à la partie suivante, elles repartent à 0 et à 1.
- **Une liste est partagée, pas copiée** : en GDScript, donner un `Array` à une fonction donne la MÊME
  liste. La boutique remplit avec `assign()` la liste du Shopper lui-même : quand on revient lui parler,
  il propose les objets de la relance.
- **Paramètres par défaut** : `offrir_bonus_general(nombre = 1, titre = "Victoire sur le boss !")` garde
  les anciens appels tels quels, et la Loterie peut demander `(5, "🎰 Super bingo !")`.

## Étape 214 : choisir l'attaque spéciale, et la Potion

**Ce qu'on a fait**
- Chez le maître d'armes, une nouvelle section **« Attaque spéciale (une au choix) »** : une carte par
  spéciale de l'arme. Pour l'épée : l'**Estoc** (celle d'avant) ou la **🧪 Potion**. Le choix est sauvegardé.
- La **Potion** ne frappe pas : le héros boit, et regagne **50 PV**. Elle ne se recharge pas avec le temps
  mais avec les **coups** : 25 coups de l'arme qui touchent un ennemi. « Potion prête ! » s'affiche quand
  c'est bon ; au téléphone, le bouton Spéciale montre combien de coups il manque.

**Notions apprises**
- **Une nouvelle sorte de ressource** (`SpecialeArme`) : un « paquet de réglages » (l'attaque, la recharge,
  l'emoji...) qu'on range dans un fichier `.tres`. Ajouter une autre spéciale plus tard = un fichier de plus,
  ajouté à la liste `speciales` de l'arme.
- **Recharge en temps ou en événements** : le temps se compte dans `_physics_process` (on retire `delta`) ;
  les coups se comptent à chaque fois qu'un coup touche (un « crochet » appelé par l'ennemi touché).
- **Sauvegarder un choix par son chemin de fichier** : c'est ce qui reste stable d'une partie à l'autre
  (d'où la règle : ne plus déplacer ce fichier).

## Étape 215 : les potions élémentaires

**Ce qu'on a fait**
- Avec la Potion comme spéciale, les cartes d'élément de la spéciale deviennent des **potions** :
  🔥 zone de feu sous toi (10 s), 💧 Régénération (2 PV/s pendant 10 s), ⚡ Célérité (+20 % de vitesse, 5 s),
  💨 les ennemis autour de toi sont repoussés. Les combinaisons (Njord, Supersub, Vents ardents) font les deux.
- Les cartes de l'Estoc ne sont plus proposées avec la Potion (et inversement). Coupe-vent et Pas de l'éclair,
  qui demandaient un Estoc, acceptent aussi sa Potion.
- Deux nouveaux statuts sur le joueur : **Régénération** (un statut qui soigne, nouveau réglage
  « Soin Par Seconde ») et **Célérité**.

**Notions apprises**
- **Une classe fille qui ajoute des effets** : `BonusPotion extends BonusElement`. `super(joueur)` fait d'abord
  tout ce que fait une carte d'élément (poser l'élément), puis on ajoute les effets de la potion.
- **Remplacer une fonction pour changer un comportement** : `sorte_de_speciale()` renvoie « » pour une carte
  d'Estoc et « potion » pour une carte de potion ; la même règle (« la carte doit être de la même sorte que la
  spéciale équipée ») choisit alors les bonnes cartes, sans liste à tenir à jour.
- **Un « 0 » qu'on n'affiche pas** : la poussée de la Potion de vent est un coup sans dégâts ; l'ennemi
  n'affiche un chiffre que si les dégâts sont plus grands que 0.

## Étape 216 : le nuage de Kirin

**Ce qu'on a fait**
- La Potion se recharge maintenant en **50 coups** qui touchent (au lieu de 25).
- **Kirin** est refait : les orbes d'eau s'envolent et forment au-dessus du héros un **nuage noir** qui le
  suit et grossit avec chaque orbe. Dès 10 orbes, il **pleut** (+5 PV par seconde). À 15, 20, 25, 30 et 35
  orbes, il **foudroie** : un gros éclair bleu de 200 dégâts dans une large zone, là où il y a le plus
  d'ennemis. Après le 5e, il se dissipe, et il faut attendre 30 s pour qu'un nouveau nuage se forme (en
  attendant, les orbes restent au sol, normales).
- **Kirin 2** renforce le nuage : 45 orbes (donc 7 foudroiements), 300 dégâts, pluie de 10 PV par seconde.
  L'ancien Kirin 2 (les éclairs qui passaient par les orbes) est retiré.

**Notions apprises**
- **Une machine à états** : le nuage est toujours dans UN état (prêt, en formation, en train de se dissiper,
  en attente). Chaque image, il fait ce que demande son état ; certains événements le font changer d'état
  (35 orbes et plus de foudre à lancer → dissipation ; fin du délai de 30 s → prêt).
- **Réserver une place** : quand une orbe part vers le nuage, il lui garde une place (`orbes_en_vol`) ; ainsi,
  plusieurs orbes en route ne peuvent pas dépasser le maximum. Si l'orbe disparaît en route (changement de
  salle), `_exit_tree()` (appelée quand un nœud quitte le jeu) rend sa place.
- **`top_level`** : le nuage est un enfant du joueur (il le suit de salle en salle et disparaît avec lui),
  mais il ne bouge pas automatiquement avec lui : il se place lui-même, en retard, pour un mouvement plus doux.
- **Deux cartes, une seule classe** : Kirin et Kirin 2 sont deux fichiers `.tres` de la même classe
  `AmeliorationKirin`, avec des réglages différents. La dernière prise règle le nuage.

## Étape 217 : des loups moins pressés

**Ce qu'on a fait**
- Les loups des glaces (Glacier) attaquaient trop vite : un bond toutes les 1,3 s. Après chaque bond, ils
  reprennent maintenant leur souffle 1,6 s (au lieu de 0,6 s) : un bond toutes les 2,3 s au plus. Les loups
  appelés par le loup alpha et le Loup-garou sont les mêmes : eux aussi sont plus lents.
- L'idée d'une image sur l'écran « Chargement… » est notée dans le fichier de peaufinage (image à choisir).

**Notions apprises**
- **Le rythme d'une attaque** : chaque attaque a 3 phases (préparation : l'ennemi prend son élan ; active :
  le coup part ; récupération : il se remet). Le temps entre deux attaques est la somme des trois. Allonger
  la récupération donne au joueur une ouverture pour contre-attaquer, sans rendre le bond plus facile à voir.
- **Une scène héritée profite du changement** : le loup alpha et le Loup-garou font apparaître la scène du
  loup des glaces ; modifier cette scène change tous les loups qu'ils appellent.

## Étape 218 : réglages de cartes et nouvelle Lame ardente

**Ce qu'on a fait**
- La recharge de la Potion (50 coups) et le nuage de Kirin étaient déjà faits à l'étape 216 : rien n'a changé.
- **Kirin 2** : le nuage peut contenir **50 orbes** (au lieu de 45), donc 8 foudroiements (à 15, 20, ... 50 orbes).
  Les foudroiements restent à 300 dégâts et la pluie à 10 PV par seconde.
- **Maîtrise élémentaire** : on ne peut plus la prendre que **3 fois** (+45 % au plus).
- Prérequis : **Cadence** après 3 Agilité (au lieu de 5), **Élan** après 5 Agilité (au lieu de 3),
  **Épée de Damoclès** après 7 Puissance (au lieu de 10).
- **Baguette vorace** : chaque ennemi achevé retire 10 % de la recharge du sort (au lieu de 30 %).
- **Lame ardente** refaite : tous les 6 coups de ton arme qui touchent un ennemi, tu reçois le **Bouclier de
  feu pendant 3 s** (le même que Doux foyer : dégâts directs reçus ET infligés -30 %).

**Notions apprises**
- **Changer un réglage sans toucher au code** : la plupart de ces changements sont des nombres dans des
  fichiers `.tres` (`prises_requises`, `prises_max`, `reduction_recharge`, `orbes_max`). C'est l'intérêt
  d'une architecture « data-driven » : le code lit ces nombres, on les règle dans l'Inspecteur de Godot.
- **Changer l'effet d'un objet = changer sa classe** : la Lame ardente utilise maintenant une nouvelle
  classe, `ObjetStatutTousLesCoups`. Son fichier garde le même nom et le même UID : la sauvegarde
  (déblocage chez la Collectionneuse) et les catalogues la retrouvent sans rien changer.
- **Réutiliser un statut** : le Bouclier de feu existait déjà (Doux foyer). L'objet le pose avec une durée
  plus longue (`duree_en_plus` de `Statuts.appliquer`) au lieu d'en créer un nouveau.


## Correctif : le hub s'arrêtait au lancement depuis l'éditeur (PC)

**Ce qu'on a vu**
- Sur PC (F5 dans Godot), le hub restait nu : héros en capsule, ni arbres, ni chemins, ni barre de vie.
  Le Débogueur montrait une flèche jaune dans `interface/vignette.gd` : le jeu était **en pause sur une erreur**.
  Sur le téléphone, tout allait bien.

**La cause**
- Godot prépare les nœuds d'une scène **dans l'ordre de l'arbre** (`_ready()` de haut en bas). Dans
  `hub.tscn`, le nœud `Clairiere` est **au-dessus** de `Vignette`. La Clairière demandait donc à la vignette
  de se régler (`regler()`) avant que la vignette ait rempli sa variable `@onready var voile` : elle était
  encore vide (`null`), d'où l'erreur.
- La correction : `regler()` cherche le voile au moment où on l'appelle (`get_node_or_null(^"Voile")`).
  Les enfants d'une scène existent dès sa création ; seules les variables `@onready` attendent le `_ready()`.

**Notions apprises**
- **`@onready` n'est rempli qu'au `_ready()` du nœud.** Une fonction qu'un AUTRE nœud peut appeler tôt ne doit
  pas compter dessus.
- **Version de l'éditeur ≠ version exportée** : lancé depuis l'éditeur, le jeu **s'arrête** à la première
  erreur de script (pour qu'on la voie). La version web, elle, saute la fonction en erreur et continue : c'est
  pour ça que le téléphone ne montrait rien. Le panneau **Débogueur → Erreurs** est le premier endroit où
  regarder quand le jeu se fige.

## Étape 219 : l'élément neutre et le sort Fouet de l'Osa

**Ce qu'on a fait**
- La carte « ⭐ Général » de la montée de niveau s'appelle maintenant **« ⭐ Neutre »** (catégorie « ÉLÉMENT »).
  Elle a un **niveau** comme les autres éléments : le nombre de cartes neutres prises (Vigueur ×3 = 3 niveaux).
  Il est écrit sur la carte, dans le menu Pause (onglet Améliorations) et dans le tableau de fin.
- Une carte peut maintenant demander un niveau neutre (`niveau_neutre_requis`) : ce sera le cas de Buddy (niveau 7).
- Nouveau sort neutre, **🌟 Fouet de l'Osa** : il soigne de 10 % de la vie maximum, puis donne pendant 7 s
  +10 % de vitesse d'attaque, de vitesse de déplacement et de dégâts. Recharge : 30 s. On le débloque chez la
  Collectionneuse (40 Essence, après avoir lancé 60 sorts), puis on le choisit chez le maître d'armes
  (onglet Sorts, sous-onglet « ⭐ Neutre »).

**Notions apprises**
- **Une constante partagée** : le nom « Neutre », son emoji et sa couleur sont écrits UNE fois dans `bonus.gd`
  (`const NOM_NEUTRE`...). Le HUD, l'inventaire et le maître d'armes les lisent : pour renommer plus tard, un
  seul endroit à changer.
- **Une fonction `static`** (`Bonus.niveau_neutre(joueur)`) se lance sans avoir de bonus sous la main : elle
  appartient à la classe, pas à un fichier `.tres` en particulier.
- **Réutiliser un mécanisme** : le Fouet est un « sort d'amélioration » comme la Surcharge (un statut posé sur
  le joueur). Il a suffi d'un nouveau statut (`fouet_de_l_osa.tres`) et d'un réglage en plus pour le soin
  (`Sort.part_soin_lanceur`).

## Étape 220 : Buddy, le compagnon de l'élément neutre

**Ce qu'on a fait**
- Nouvelle carte neutre **🛡 Buddy !** (il faut le niveau neutre 7) : un petit chevalier blanc et or se bat à
  côté du héros. Il le suit, fonce sur les ennemis proches et les attire à lui (les ennemis plus près de lui que
  du héros le prennent pour cible).
- Il **évolue** avec le niveau neutre : au niveau 7 il n'a que le **Bond griffu** ; au niveau 14 il gagne la
  **Toupie** (et plus de vie, de force, de taille) ; au niveau 21 l'**Écrasement** (onde de choc qui étourdit).
- Il a une barre de vie. Vaincu, il revient **30 s plus tard**. Ses victoires rapportent expérience et or au héros.

**Notions apprises**
- **Un allié = un personnage qui n'est ni le joueur ni un ennemi.** Les ennemis ne connaissaient qu'une cible,
  le groupe « joueur ». On a ajouté un 2e groupe, « allies » : l'ennemi choisit, toutes les 0,5 s, le plus proche
  des deux (`Ennemi._choisir_cible()`), et ses coups touchent les deux groupes. Buddy n'a eu qu'à se mettre
  dans ce groupe et à savoir « recevoir un coup » (`recevoir_coup`), comme le joueur.
- **`top_level`** : Buddy est rangé SOUS le joueur (il le suit de salle en salle, comme le nuage de Kirin), mais
  avec `top_level = true` sa position ne suit pas celle du joueur : il se déplace tout seul.
- **Un saut sans physique** : le corps de Buddy reste au sol ; seul son modèle monte et descend (le nœud
  « pivot »), selon une courbe (`sin`) calculée à chaque image. C'est plus simple et plus sûr qu'un vrai saut.
- **Une liste par niveau** (`vie_par_niveau = [80, 120, 160]`) : pour changer l'équilibre, on modifie le
  fichier `donnees/bonus/buddy.tres`, sans toucher au code.

## Étape 221 : les Ruines en plein air (monde 1)

**Ce qu'on a fait**
- Le monde 1 n'est plus un donjon : ce sont des **ruines à ciel ouvert**, en plein jour, « comme le hub ».
  Le décor est posé tout seul sur chaque plan de salle : une **prairie** avec une place pavée au centre et
  quelques coins pavés, des chemins de pierres plates depuis chaque porte, des **murs en ruine** (hauteurs
  inégales, pans effondrés, colonnes, **lierre**), et dehors une **forêt** derrière les murs du fond et des
  côtés. Au sud (vers la caméra), seulement des buissons et des pierres : rien ne cache le héros.
- De nouvelles pièces 3D, faites en code (pas de fichier à dessiner) : **lierre**, **buissons**, **touffes
  d'herbe**, **arbres feuillus**, **sapins verts** (les sapins jaunes du pack, repeints), petit tas de pierres.

**Notions apprises**
- **Une classe qui en prolonge une autre** (`ConstructeurPleinAir extends ConstructeurDecor`) : elle garde
  tout le travail de la classe de départ (lire les kits, poser les pièces, les dessiner d'un coup) et
  **remplace** seulement certaines fonctions (`_habiller_sol()`, `_habiller_murs()`, `construire()`).
  La fiche du monde choisit laquelle utiliser (`DecorMonde.plein_air`).
- **Une forme faite de nombres** : un buisson, c'est quelques « boules à facettes » (un icosaèdre = 20
  triangles) un peu cabossées au hasard. La couleur vient d'une **case de la texture** : on a peint de
  nouveaux verts dans des cases grises inutilisées, et les sapins verts sont les sapins jaunes dont les
  faces vont chercher leur couleur dans une autre case.
- **Penser à la caméra** : elle regarde depuis le sud et d'en haut, donc le haut d'un grand arbre se dessine
  **au nord** de son pied. Un arbre n'est planté que si aucune partie du sol n'est juste au nord de lui
  (`_cacherait_le_sol()`).
- **Une même forme, avec ou sans ombre** : les arbres proches font une ombre, les arbres lointains non
  (elle ne se verrait pas et coûterait cher). Les copies sont rangées par « forme + ombre ».

## Correctif : le décor des salles manquait sur le web

**Ce qui n'allait pas**
- Sur iPhone, le monde 1 montrait des boîtes grises toutes simples : aucun décor. En fait, **aucune salle
  d'aucun monde** n'avait de décor dans la version web (le hub, lui, était bon). Dans l'éditeur, tout allait bien.
- La cause : pour la version web, Godot **transforme les fiches `.tres` (texte) en fichiers binaires**
  (plus petits, plus rapides à lire). Pendant cette transformation, les **listes de mots**
  (`PackedStringArray`, comme la liste des dalles `dalles = ["dalle", "dalle_cassee_a", ...]`) étaient
  perdues. Sans dalle, le constructeur de décor s'arrêtait tout de suite.
- Le correctif : un réglage du projet, `convert_text_resources_to_binary=false` dans `project.godot`
  (« ne pas convertir les ressources texte en binaire à l'export »). Les fiches restent en texte, comme dans l'éditeur.

**Notions apprises**
- **L'éditeur et le jeu exporté ne sont pas identiques** : le jeu exporté utilise une version
  « publiée » (release) de Godot, plus rapide, qui **n'écrit pas les erreurs de script** : une fonction
  qui plante s'arrête sans rien dire. Une erreur peut donc n'exister QUE dans la version exportée.
- **Une vérification automatique** : à chaque construction de la version web, GitHub lance le jeu sans
  écran avec `-- --verifier-decor`. Le jeu ajoute alors un nœud de vérification
  (`systemes/verification/verifier_decor.gd`) qui construit le décor de chaque salle et écrit ce qu'il voit
  dans le journal de GitHub (lignes « VERIF »), une fois avec l'éditeur et une fois avec le jeu exporté.
  C'est en comparant les deux qu'on a vu la liste des dalles vide d'un seul côté.
- **Chercher pas à pas** : on a d'abord regardé si le décor était construit (non), puis chaque étape de la
  construction (la 1re renvoyait « faux »), puis la fiche (listes vides), puis le fichier exporté lui-même
  (le mot « dalle_cassee_a » n'y était plus). Chaque essai élimine une hypothèse.

## Étape 222 : la statue tournée et le panneau des nouveautés (hub)

**Ce qu'on a fait**
- La statue d'or du héros regarde maintenant vers le bas de l'écran (vers toi).
- Devant elle, un **panneau en bois** affiche le numéro de la dernière mise à jour. En s'approchant
  (E ou B), on lit le résumé de tout ce qui a changé, et on peut remonter aux mises à jour d'avant.

**Notions apprises**
- **Tourner un modèle** : un nœud porte le modèle (« Modele ») ; on tourne ce support d'un demi-tour
  (180° autour de l'axe vertical). Dans le fichier de la scène, ça s'écrit avec un `Transform3D` dont
  les nombres `1` de l'axe X et de l'axe Z deviennent `-1`.
- **Des textes rangés dans une fiche** : chaque mise à jour est une petite ressource (`MiseAJour` :
  numéro, date, résumé), et toutes sont dans une liste (`donnees/mises_a_jour.tres`). Pour ajouter une
  mise à jour, on ajoute une entrée à la fiche : le panneau n'a pas besoin d'être modifié.
- **Trier une liste** avec `sort_custom()` : on lui donne une petite fonction qui dit si `a` passe
  avant `b` (ici : le plus grand numéro d'abord).

## Étape 223 : l'élément Plasma et la carte Blaster

**Ce qu'on a fait**
- Un nouvel élément combiné, **🔥⚡ Plasma** (Feu niveau 7 + Foudre niveau 7), sur le modèle d'Aquafulgur :
  une seule carte, **💥 Blaster**, proposée seule.
- Avec Blaster, les coups de l'arme ne brûlent plus. Chaque ennemi étourdi donne une charge de plasma ;
  à 5 charges, l'**état Plasma** (7 s) rend plus rapide et le 3e coup du combo lance un **rayon d'énergie**
  qui traverse toute la salle (200 dégâts, 5 Brûlures, traînée de feu au sol).

**Notions apprises**
- **Retirer quelque chose d'un coup avant qu'il parte** : tous les coups du joueur passent par
  `Joueur.preparer_coup()`. On y a ajouté une liste `elements_retires_de_l_arme` : si le coup vient de
  l'arme (partie 0, 1 ou 2), ces éléments sont enlevés du coup. Les sorts (partie -1) ne sont pas touchés.
- **Un signal pour prévenir « le coup part »** : `CombatJoueur` émet maintenant `frappe_lancee` au début
  de la phase active d'un coup. L'état Plasma l'écoute (`connect`) pour savoir quand le 3e coup part, sans
  que le combat ait besoin de connaître le Plasma.
- **Dessiner un rayon en code** : deux longues boîtes (`BoxMesh`) l'une dans l'autre, la grande rouge et
  transparente, la petite jaune. Un `Tween` les élargit d'un coup, attend, puis les amincit en les effaçant.
- **Savoir si un point est sur le sol** : la carte de navigation (`NavigationServer3D.map_get_closest_point`)
  donne le point de sol le plus proche ; s'il est loin, c'est qu'on est dans un mur : pas de flamme là.

## Étape 224 : les 4 évolutions de Buddy

**Ce qu'on a fait**
- Au **niveau neutre 14**, Buddy propose d'évoluer, selon la carte neutre la plus prise :
  **Puissance** (petit barbare : tournoiement, épées de Damoclès), **Vigueur** (petit paladin : soigne le
  joueur), **Agilité** (petit voleur : Fouet de l'Osa, Fureur), **Concentration** (petit mage : Torrent et
  Boule de feu, Fureur).
- 4 nouveaux modèles : les personnages KayKit en petit, repeints (barbare rouge, chevalier vert, voleur vert
  feuille, mage bleu).

**Notions apprises**
- **Un composant réutilisé** : Buddy a reçu le même composant `Statuts` que le joueur et les ennemis. Sans
  rien réécrire, il peut porter la Fureur et le Fouet de l'Osa, avec leurs textes au-dessus de sa tête.
- **Ranger les pouvoirs à part** : plutôt que de grossir `buddy.gd`, ses pouvoirs sont dans un nœud enfant
  (`PouvoirsBuddy`) qui n'existe qu'une fois Buddy évolué. Buddy lui « passe la main » avec un nouvel état
  (`POUVOIR`) pendant le tournoiement.
- **Une file d'attente** : le HUD garde les choix à faire dans une liste (`cartes_en_attente`) ; s'il y a
  déjà un écran de choix ouvert, l'évolution attend son tour.
- **Le « temps qui passe plus vite »** : pour que la Fureur accélère les coups de Buddy, on multiplie le
  temps écoulé pendant ses attaques par sa vitesse d'attaque.
- **Repeindre une texture** : une texture KayKit est une grille de cases de couleur ; le script
  `outils/modeles/repeindre_textures.py` change la couleur de certaines cases (cape, armure...).

## Étape 225 : réglages du 07/12 (roulade, Potion, combos, eau, étourdissement)

**Ce qu'on a fait**
- La **roulade** part à tout moment, même en pleine frappe : elle coupe l'attaque. Une spéciale coupée
  avant de frapper est rendue.
- La **Potion** se recharge en **2 minutes** (au lieu de 50 coups) ; le bouton tactile écrit « 1:45 ».
- **Combo 3** (feu, eau, foudre) : Combo 2 + niveau 2 de l'élément suffisent.
- **Orbes d'eau** : 36 dégâts (× 3). **Gouttes d'eau** : 12 dégâts (× 2).
- **Étourdissement** : 1,5 s partout (statut Étourdi, Coup de pommeau, Écrasement de Buddy).
- Les cartes d'élément de la montée de niveau affichent leur **niveau**.

**Notions apprises**
- **Une condition qui bloque** : la roulade vérifiait `peut_etre_interrompu()` (« le combat accepte-t-il
  d'être coupé ? »). Enlever cette condition suffit : `_commencer()` appelait déjà `interrompre()`.
- **Rendre ce qu'on a payé** : la recharge de la spéciale est « dépensée » au lancement. Si le coup est
  coupé pendant sa préparation (état `PREPARATION`), on remet la recharge à zéro.
- **Un réglage partagé** : toutes les gouttes d'eau (statut Mouillé, Fiole d'averse, Source vive, Anneau des
  marées) utilisent la même attaque, celle du statut Mouillé : on change un seul chiffre.

## Étape 226 : la visée automatique des sorts

**Ce qu'on a fait**
- Quand on lance un sort qui part devant (Boule de feu, Torrent, Bourrasque...), il vise l'ennemi **le plus
  en face** du personnage (jusqu'à 60° de chaque côté, à 14 m au plus), et le personnage se tourne vers lui.
- Nouvelle case **« Visée automatique des sorts »** dans Pause > Options (cochée au départ), sauvegardée.

**Notions apprises**
- **L'angle entre deux directions** : `regard.angle_to(vers_ennemi)` donne l'écart (en radians) entre là où
  l'on regarde et là où est l'ennemi. On garde l'ennemi qui a le plus petit écart.
- **`deg_to_rad(60)`** : Godot compte les angles en radians (un tour = `TAU`, environ 6,28) ; cette fonction
  convertit des degrés, plus faciles à lire.
- **Une option sauvegardée** : l'autoload `Options` garde le réglage dans `user://options.cfg`
  (`ConfigFile`) ; la case du menu l'appelle quand on la coche (`toggled`).

## Étape 227 : le Blaster contre les boss, et les ralentissements du rayon

**Ce qu'on a fait**
- Un **boss étourdi** (boss de monde, mini-boss, M le Maudit) donne **2 charges de plasma** au lieu d'une.
- Le **rayon d'énergie** fait **2 fois plus de dégâts aux boss** (400 au lieu de 200).
- **Ralentissements** : la cause principale était la traînée de feu du rayon. Chaque rayon posait une petite zone
  ronde tous les 1,6 m, soit près de **20 zones par rayon**, et chacune restait 10 s. Pendant l'état Plasma, on
  tire environ 5 rayons : près de **100 zones** en même temps, chacune avec sa forme de collision, son dessin
  transparent et son calcul à chaque image. Maintenant, chaque rayon laisse **une seule traînée** (`ZoneTrainee`) :
  une longue bande, coupée là où il n'y a pas de sol.
- Le rayon faisait aussi une **micro-pause** (l'image qui se fige un instant, voir le Ressenti) à chaque tir, au
  maximum de sa force car il fait 200 dégâts : elle est 3 fois plus courte (`facteur_ressenti` = 0,3).
- **Buddy** vérifié : ce qu'il calcule à chaque image (chercher un ennemi, son chemin toutes les 0,3 s) est léger ;
  il n'était pas la cause.

**Notions apprises**
- **Le coût d'un nœud** : chaque nœud qui a un `_physics_process`, une forme de collision et un dessin
  transparent coûte un peu à chaque image. Un seul, ça ne se voit pas ; une centaine en même temps, ça ralentit,
  surtout sur téléphone. Mieux vaut un seul nœud plus gros que beaucoup de petits.
- **Un dessin fait en code** (`ArrayMesh`) : on donne une liste de points (`ARRAY_VERTEX`) et, trois par trois,
  les numéros des points de chaque triangle (`ARRAY_INDEX`). Godot montre la face d'un triangle dont les points
  tournent dans le sens des aiguilles d'une montre quand on la regarde.
- **Hériter pour changer une seule chose** : `ZoneTrainee extends ZoneElement` garde tout (élément posé, joueur
  prévenu, disparition) et ne refait que la forme et `contient()`. Le reste du jeu (Écaille de dragon,
  exploits...) la traite comme n'importe quelle zone.
- **Un repère tourné** : `Basis(travers, haut, devant)` donne à la traînée ses propres axes (Z = le long du
  rayon) ; `to_local(point)` dit où est un point dans ce repère.

## Étape 228 : réglages du vent, des potions, du Torrent et des PV des ennemis

**Ce qu'on a fait**
- **Vent arrière** : la carte demande maintenant Combo de vent **et** le niveau 2 de vent ; le bonus dure 3 s.
- **Combo de vent 3** (nouvelle carte, après Combo de vent 2 + vent niveau 2) : tous les 6 coups du combo de vent
  qui touchent, le joueur gagne 1 Vent arrière. **Tourbillon de vent 3** est retiré du jeu.
- **Cartes Potion** élémentaires : elles demandent le niveau 4 de leur élément.
- **Torrent** : 7 s de recharge (4 avant).
- **PV des ennemis** : +10 % pour tous (créatures invoquées comprises), +20 % pour les boss (mini-boss, M le
  Maudit et mini-boss du Parieur compris). Zango les affiche déjà multipliés.

**Notions apprises**
- **Réutiliser une classe avec un réglage de plus** : `AmeliorationStatutCoup` donnait un statut au joueur à
  chaque coup ; avec le nouveau réglage `coups_par_statut_joueur` (1 par défaut, donc rien ne change pour les
  anciennes cartes), la même classe fait aussi « 1 statut tous les 6 coups ». Combo de vent 3 n'est qu'un
  nouveau fichier `.tres`.
- **Un compteur rangé sur le joueur** : `joueur.set_meta(cle, valeur)` / `get_meta(cle, 0)`. La carte (une
  ressource) est partagée entre toutes les parties : si elle gardait le compte elle-même, il continuerait
  d'une partie à l'autre.
- **Une constante de classe** (`const FACTEUR_VIE_BOSS: float = 1.2` dans `salle.gd`) se lit de partout avec
  le nom de la classe : `Salle.FACTEUR_VIE_BOSS` (ainsi Zango, la partie et le Parieur utilisent le même chiffre).

## Étape 229 : Njord (Typhon mystique 2 et 3, Source de Njord)

**Ce qu'on a fait**
- La 1re fois qu'on choisit 💧💨 Njord, **seul Typhon mystique** est proposé : les autres cartes de Njord (Combo,
  Tourbillon, Estoc, Source de Njord, Typhon 2) demandent maintenant Typhon mystique, et Njord a des « cartes
  seules » (pas de cartes sans élément pour compléter, comme Aquafulgur).
- **Typhon mystique** : 5 dégâts par tour (20 avant).
- **Typhon mystique 2** (Njord niveau 3) : les orbes tournent 15 % plus vite par Vent arrière porté.
- **Typhon mystique 3** (après le 2, Njord niveau 5) : les orbes d'eau du joueur sont 50 % plus grosses, et le
  typhon fait 10 dégâts par tour.
- **Source de Njord** (après Typhon mystique) : chaque spéciale fait apparaître 3 orbes d'eau autour du joueur.

**Notions apprises**
- **Une carte « niveau 2 » qui reprend la classe du niveau 1** : Typhon 2 et 3 sont des `AmeliorationTyphon` avec
  des réglages en plus (`acceleration_par_statut`, `taille_orbes`). Le nœud `TyphonMystique` garde la DERNIÈRE
  carte prise ; chaque carte contient donc aussi les effets des cartes d'avant.
- **`scale` d'un nœud** : agrandir l'orbe entière (`scale = Vector3.ONE * 1.5`) agrandit son dessin ET sa zone de
  collision (ses enfants suivent).
- **`signal.connect(fonction.bind(valeur))`** : `bind` ajoute une valeur (ici le joueur) à celles que le signal
  envoie ; la carte (une ressource) sait ainsi quel joueur a lancé sa spéciale.

## Étape 230 : pousser les ennemis

**Ce qu'on a fait**
- En marchant (ou en roulant) contre un ennemi, le joueur le pousse doucement : la moitié de sa vitesse, au plus
  3 m/s. Tous les ennemis, boss compris : encerclé, on n'est plus bloqué.
- L'ennemi poussé cesse d'avancer vers le joueur, mais garde le reste de son mouvement.

**Notions apprises**
- **Les contacts d'un `move_and_slide()`** : après le mouvement, `get_slide_collision_count()` dit combien d'objets
  le corps a touchés, et `get_slide_collision(i)` donne chaque contact : `get_collider()` (l'objet touché) et
  `get_normal()` (la direction du contact, de l'objet touché vers nous).
- **Le produit scalaire `dot()`** : `a.dot(b)` (avec `b` de longueur 1) donne la part de `a` qui va dans le sens
  de `b`. Positif = vers lui, négatif = à l'opposé. Il sert deux fois ici : « le joueur va-t-il vers l'ennemi ? »
  et « l'ennemi avance-t-il contre la poussée ? ».
- **Un corps ne pousse pas un autre corps tout seul** : deux `CharacterBody3D` se bloquent l'un l'autre. Pour une
  poussée, le joueur donne une vitesse à l'ennemi (`poussee_joueur`), que l'ennemi ajoute à la sienne à son
  prochain pas de physique, puis remet à zéro.

## Étape 231 : Buddy suit les caractéristiques du joueur

**Ce qu'on a fait**
- Buddy gagne 10 % des caractéristiques du héros (25 % une fois évolué) : 10 % de ses PV max en plus de sa vie,
  et 10 % de ses bonus de dégâts, de vitesse, de vitesse d'attaque (Cadence) et de protection (Peau dure).
- Quand le héros gagne des PV max, Buddy aussi (et ce gain lui est rendu tout de suite).

**Notions apprises**
- **Calculer plutôt que copier** : Buddy ne garde pas une copie des bonus du joueur ; il les relit au moment où il
  en a besoin (`joueur.facteur_degats` dans `facteur_degats()`, `joueur.bonus_vitesse` dans `_facteur_vitesse()`).
  Ainsi, une nouvelle carte prise par le joueur compte aussitôt, sans rien prévenir.
- **Prendre une part d'un bonus** : un bonus de +40 % s'écrit 1,4 ; la part du bonus est `facteur - 1` (0,4) ;
  10 % de cette part = 0,04, donc Buddy multiplie par `1 + 0,1 × (1,4 - 1)` = 1,04 (+4 %).
- **L'opérateur ternaire** `a if condition else b` : `reglages.part_du_joueur_evolue if evolution != null else
  reglages.part_du_joueur` choisit 25 % une fois évolué, 10 % sinon, en une ligne.

## Étape 232 : une courbe d'expérience plus longue

**Ce qu'on a fait**
- Jusqu'au niveau 13, rien ne change (20 XP × le niveau). Ensuite, chaque niveau coûte 10 % de plus, et ces 10 %
  se cumulent : × 1,1 au niveau 14, × 1,21 au 15, × 1,33 au 16... Le niveau 29 → 30 demande 2665 XP (580 avant).
- Pour choisir le chiffre, on a estimé l'XP gagnée dans chaque monde à partir des données du jeu (salles,
  vagues, ennemis en plus, XP des ennemis et des boss, multiplicateurs des mondes), en supposant les mondes 4 et
  5 semblables à la Crypte (XP × 2,5 et × 3). Résultat : niveau ≈ 9 à la fin des Ruines, 18 au Glacier,
  23 à la Crypte, 27 au monde 4 et 30 au monde 5 (avant : 29 dès la Crypte).
- Le lot « Niveaux » de la Loterie utilise la même courbe.

**Notions apprises**
- **Une croissance « composée »** (comme des intérêts à la banque) : `pow(1.1, n)` multiplie n fois par 1,1. Petite
  au début (+10 %), elle devient grande à la fin (× 4,6 au bout de 16 niveaux) : c'est ce qui rend les derniers
  niveaux « de plus en plus longs ».
- **Une seule fonction pour un calcul** : `Experience.necessaire_au_niveau(n)` est utilisée par la jauge ET par la
  Loterie. Avant, la Loterie recopiait la formule : en changeant la courbe, elle se serait trompée.
- **Estimer avant de régler** : un petit programme (Python, hors du jeu : `outils/equilibrage/estimer_experience.py`) a simulé une partie « moyenne » pour
  trouver le taux qui donne le niveau 30 à la fin du monde 5 (recherche par dichotomie : on coupe l'intervalle
  en deux jusqu'à tomber sur le bon chiffre, ici 0,103, arrondi à 0,1).

## Étape 233 : piliers du Glacier et fontaines

**Ce qu'on a fait**
- **Glacier** : chaque obstacle carré est maintenant une colonne gelée pleine (la colonne du kit, aux couleurs de
  la glace), 1,4 fois plus haute (3,5 m), avec des cristaux autour de son pied. Avant, un simple amas de
  cristaux, qu'on prenait pour du décor.
- **Fontaine de soin** : socle et bassin de pierre à 8 côtés, rebord, eau verte qui brille doucement, jet d'eau
  au centre, étincelles qui montent, lueur verte au sol.

**Notions apprises**
- **Ce qu'on voit et ce qui bloque sont deux choses différentes** : la boîte de collision du pilier (dans le plan
  de salle) ne change pas ; seule la pièce de décor posée dessus est plus haute. On peut donc rendre un obstacle
  plus imposant sans changer le jeu.
- **Poser deux pièces au même endroit** : la colonne (étirée à la taille de la boîte) puis les cristaux (un peu
  plus larges, tournés d'un demi-tour une fois sur deux), pour un pilier qui a l'air « habillé ».
- **Construire en code** (`TorusMesh`, `CylinderMesh` à 8 côtés, `CPUParticles3D`) : pas de fichier à importer.
  Un `CPUParticles3D` fait jaillir de petites formes (gouttes, étincelles) ; la gravité les fait retomber.
- **Éviter une recompilation** : pour « éteindre » l'eau, on met sa lumière au noir (`emission = Color.BLACK`)
  plutôt que de couper `emission_enabled`, qui changerait le shader du matériau (à-coup sur le web).

## Étape 234 : le Fouet de l'Osa pour tous les alliés

**Ce qu'on a fait**
- Quand tu lances le **Fouet de l'Osa**, tous tes alliés présents (aujourd'hui : Buddy, s'il n'est pas K.O.)
  reçoivent le même bonus de 7 s et sont soignés de 10 % de **leur** vie maximum.
- Quand **Buddy Agilité** le lance, il te soigne aussi de 10 % de ta vie maximum (avant : seulement le bonus).

**Notions apprises**
- **Un réglage plutôt qu'un cas particulier** : on n'écrit pas « si le sort s'appelle Fouet de l'Osa » dans le
  code. On ajoute une case à cocher au sort (`aux_allies`), cochée dans son fichier `.tres`. Un futur sort pourra
  faire pareil sans toucher au code.
- **Parcourir un groupe** : `get_tree().get_nodes_in_group(&"allies")` donne tous les alliés présents ;
  `as Buddy` vérifie que c'est bien un Buddy (sinon on obtient `null` et on passe au suivant).

## Étape 235 : 5 tenues et la Sapologie de Zango

**Ce qu'on a fait**
- **5 nouvelles tenues** pour le héros (le même chevalier, avec ses animations et son épée) : ✨ Paladin
  d'ivoire, 🪓 Chef de clan, 🪶 Nomade des sables, ⚔ Légionnaire de bronze, 🌙 Prince de la nuit. Chacune a ses
  couleurs, et son armure change : casque ou tête nue, cape ou non, forme du bouclier, et un ornement sur la tête
  (auréole, cornes, plume, crête, couronne).
- **Zango le Dozo** a deux onglets : 📜 Bestiaire (comme avant) et ✨ **Sapologie**, où l'on change de tenue
  gratuitement. Le choix est sauvegardé et gardé en partie.

**Notions apprises**
- **Repeindre une texture** : l'image des couleurs du chevalier est une grille de 8 × 4 cases, une couleur par
  case (armure, cape, cuir...). Un petit programme remplace la couleur de certaines cases en gardant le dégradé
  (les reliefs) : même modèle, autre allure, sans toucher au modèle 3D.
- **Cacher des morceaux d'un modèle** : le fichier du chevalier contient plusieurs boucliers, un casque et une
  cape. La fiche du modèle (`objets_caches`) dit lesquels cacher : tête nue = cacher le casque.
- **Fabriquer une forme en code** : les cornes, la plume ou l'auréole sont des « tubes » qui suivent un chemin de
  points, avec un rayon qui diminue jusqu'à la pointe. On les « accroche » à l'os de la tête (`BoneAttachment3D`) :
  elles suivent la tête quand le chevalier bouge.
- **Un signal pour prévenir** : quand on choisit une tenue, les réglages (`Options`) envoient le signal
  `tenue_changee` ; le joueur l'écoute et refait son modèle. Zango n'a pas besoin de connaître le joueur.
- **Faire d'abord, défaire ensuite** : le nouveau modèle est créé AVANT de jeter l'ancien ; si le nouveau ne se
  charge pas, on garde l'ancien (rien ne casse).

## Étape 236 : le nuage de Kirin plus discret, des ennemis qui frappent plus fort

**Ce qu'on a fait**
- Le **nuage de Kirin** est un peu **transparent** : on voit le terrain à travers. Il flotte **plus haut**
  (8 m au lieu de 5,5 m sur un téléphone debout, et un peu plus vers le haut de l'écran ; 6 m sur un écran large).
- Ses **dégâts et ses soins sont divisés par 2** : foudroiements de 100 dégâts (150 avec Kirin 2) ; la pluie
  soigne 5 PV toutes les 2 secondes (10 PV avec Kirin 2).
- Les **dégâts de tous les ennemis** montent de **3 % par salle traversée** (au lieu de 2 %) : rien ne change au
  début, mais l'écart grandit à mesure qu'on avance (20e salle : +60 % au lieu de +40 %).

**Notions apprises**
- **La transparence** : la 4e valeur d'une couleur (`Color(r, g, b, a)`), « alpha », dit à quel point elle
  cache ce qui est derrière (1 = opaque, 0 = invisible). Il faut aussi dire au matériau de la prendre en compte
  (`transparency = TRANSPARENCY_ALPHA`).
- **Pourquoi enlever le contour** : le contour du style toon est une coque noire un peu plus grosse, dessinée
  derrière la forme. À travers un nuage transparent, on verrait cette coque noire : on la retire pour ce nuage.
- **Où est-ce que ça tombe à l'écran ?** Téléphone debout, la caméra regarde plus vers le bas et voit bien plus
  haut que sur un écran large. Une même hauteur ne donne donc pas la même place à l'écran : le nuage a deux
  places (`DECALAGE` et `DECALAGE_PORTRAIT`), choisies avec `Ecran.portrait`.
- **Afficher un nombre rond** : 2,5 PV par seconde s'afficherait « 3 ». On soigne plutôt 5 PV toutes les
  2 secondes (`soin_pluie` + `intervalle_pluie`) : même total, chiffre juste.

## Étape 237 : le 4e monde, le Volcan

**Ce qu'on a fait**
- Après le Vampire, un portail mène maintenant au **Volcan** : une fontaine, 11 salles, puis son gardien.
  C'est le nouveau dernier monde : la victoire arrive quand son gardien tombe.
- Son décor : basalte sombre, **dalles fissurées de lave** qui brillent, cristaux de magma (aussi au pied des
  piliers), flaques de lave, rochers, braseros allumés, fumerolles, cristaux d'obsidienne ; ciel rouge sombre,
  lumière orangée, brume rouge et **braises** qui montent dans l'air.
- Ses ennemis ont **2,5 fois** leurs PV de base et rapportent **2,5 fois** plus d'expérience.
- Pour l'instant, ses ennemis, son mini-boss et son gardien sont **provisoires** (ceux de la Crypte) :
  les vrais arrivent aux étapes suivantes.

**Notions apprises**
- **Un monde = des fichiers de données** : le monde (`donnees/mondes/volcan.tres`), ses types de salle
  (`donnees/salles/volcan/`), son décor (`donnees/decors/volcan.tres`) et son ambiance
  (`donnees/ambiances/volcan.tres`), plus une ligne dans la liste « Mondes » de la partie (et de Zango).
- **Fabriquer des pièces de décor en code** : un petit programme Python (`outils/decor/construire_volcan.py`)
  assemble des formes simples (cristaux à 6 faces, boules cabossées, prismes) et les range dans un seul
  fichier `.glb`, avec une petite image de couleurs (une grille de 8 × 4 cases). Chaque face prend sa couleur
  dans une case : changer la case, c'est changer la couleur.
- **Ce qui brille** : une 2e image (« lueurs »), noire partout sauf là où ça brille (lave, magma, flammes).
  Le jeu s'en sert comme lumière émise par le matériau : la lave luit même dans l'ombre.
- **Repeindre sans redessiner** : les murs et les dalles sont les mêmes pièces que dans la Crypte, avec
  une autre palette (`palette_volcan.png`) : du basalte au lieu de la pierre grise.

## Étape 238 : les ennemis du Volcan et son mini-boss

**Ce qu'on a fait**
- Le Volcan a maintenant ses propres ennemis (à la place de ceux de la Crypte), et leurs coups brûlent tous :
  - le **Molosse de lave** : un loup de basalte au poitrail de lave, rapide, qui bondit et mord ;
  - le **Pyromancien** : un mage en robe de cendre qui lance des **boules de lave** lentes ; elles
    **explosent** en touchant le joueur ou un mur (se cacher juste derrière un mur ne suffit pas toujours) ;
  - le **Squelette calciné** : à sa mort, un **disque orange** se remplit au sol pendant un peu plus d'une
    seconde, puis il **explose**. L'explosion blesse le joueur (sauf en roulade)... mais aussi **les autres
    ennemis** : l'achever au milieu de ses amis est une bonne idée (et un autre squelette calciné touché
    explose à son tour : réaction en chaîne).
- Le mini-boss du Volcan : le **Titan de magma**, un géant de basalte aux articulations de lave qui brillent.
  Poing de magma (tout autour de lui), Ruée de lave ; énervé, **Séisme de magma** (onde de choc) et **Appel des
  cendres** : des Squelettes calcinés... dont l'explosion le blesse aussi.
- Les 4 nouveaux ennemis sont dans le pupitre de la salle d'essai.

**Notions apprises**
- **Réutiliser plutôt que tout refaire** : le molosse est le loup des glaces avec une autre image de couleurs,
  le pyromancien est le mage, le squelette calciné est le squelette, le Titan est le golem. Seules les couleurs
  changent (`outils/modeles/preparer_volcan.py` et `repeindre_textures.py`).
- **Un matériau qui brille tout seul** : dans un fichier `.glb`, chaque matériau peut avoir une couleur
  d'« émission » (`emissiveFactor`). Les pièces de lave du Titan brillent donc même dans l'ombre.
- **Un effet qui survit à son lanceur** : les effets d'un ennemi (ondes, zones) disparaissent normalement avec
  lui. L'explosion du squelette, elle, est posée dans la salle et n'est pas rangée avec ses effets : elle
  arrive APRÈS sa mort. Elle garde ce qu'il lui faut (dégâts, difficulté, qui l'a vaincu) au moment où il meurt.
- **`call_deferred`** : la mort peut arriver au milieu d'un calcul de la physique ; on ajoute alors le nouvel
  objet « un tout petit peu plus tard », quand Godot a fini ce calcul.

**Comment tester (éditeur Godot)**
1. Lancer le jeu (F5), aller à la **salle d'essai**, ouvrir le **pupitre**.
2. Faire apparaître « Squelette calcine » 2 ou 3 fois près de « Molosse lave », les grouper, puis vaincre un
   squelette : un disque orange se remplit, puis explosion (flammes) ; le joueur dessus perd des PV et brûle,
   les ennemis dessus aussi (chiffres de dégâts sur eux).
3. Rouler pendant l'explosion : pas de dégât.
4. « Pyromancien » : il garde ses distances et lance des boules de lave ; une boule qui frappe un mur près de
   toi explose quand même.
5. « Titan magma » : le frapper jusqu'à la moitié de ses PV : « Le Titan de magma s'énerve ! », il brille,
   fait des ondes et appelle 2 squelettes calcinés.
6. Chez **Zango**, onglet Bestiaire : le Volcan montre ses nouveaux ennemis.

## Étape 239 : le boss du Volcan, le Roi des cendres (ses 4 premières attaques)

**Ce qu'on a fait**
- Le gardien provisoire du Volcan (une copie du Vampire) est remplacé par le **Roi des cendres** : le barbare
  en géant, repeint en obsidienne et lave (barbe de flammes, yeux de braise), avec un **marteau de forge** fait
  en code (manche de bois brûlé, tête d'obsidienne cerclée de lave qui brille).
- Ses 4 attaques (sa seconde phase viendra à l'étape suivante) :
  - **Marteau de forge** (de près) : il frappe le sol devant lui ; une **fissure de lave** reste 6 s et pose des
    Brûlures à qui marche dessus (on peut la franchir en roulant) ;
  - **Pluie de météores** : 5 cercles rouges au sol, dont un sous le joueur ; les météores tombent 1,5 s plus
    tard et laissent des **rochers** pendant 8 s. Ce sont de vrais murs : on s'y cogne, les projectiles s'y
    écrasent... et la charge du Roi aussi ;
  - **Charge du titan** (de loin) : il fonce en ligne droite ; s'il heurte un mur ou un rocher de face, il est
    **sonné 2 s** : c'est le moment de frapper. Astuce : se mettre devant un rocher ;
  - **Souffle ardent** : un cône de flammes devant lui, qui pose 5 Brûlures d'un coup.
- L'explosion du Squelette calciné et les météores partagent maintenant le même code : la **frappe au sol**
  (`FrappeAuSol`), un disque qui se remplit puis frappe.

**Notions apprises**
- **L'héritage pour partager** : `ExplosionCalcinee` et `MeteoreVolcan` « héritent » de `FrappeAuSol`. Le disque,
  son remplissage et les dégâts sont écrits une seule fois ; chacun ajoute seulement ce qui lui est propre
  (les dégâts aux autres ennemis pour l'explosion, la boule qui tombe et le rocher pour le météore).
- **Un « crochet » vide** : `FrappeAuSol._pendant_l_annonce()` ne fait rien ; le météore la remplace pour faire
  tomber sa boule pendant l'annonce. C'est la même idée que les crochets des ennemis (`_choisir_attaque()`...).
- **Un obstacle qui apparaît pendant le combat** : le rocher est un `StaticBody3D` (comme les murs) avec une
  forme de collision (un cylindre). On ne déforme pas le corps physique lui-même (Godot n'aime pas ça) : on
  anime seulement son dessin, rangé dans un nœud à part.
- **Savoir ce qu'on a heurté** : après `move_and_slide()`, Godot donne la liste des chocs
  (`get_slide_collision()`), avec ce qu'on a touché et la « normale » (la direction de la surface). Si la
  surface est presque verticale et nous fait face, c'est un mur : le Roi est sonné.
- **Une scène « héritée »** : `souffle_feu.tscn` reprend `souffle_vent.tscn` (la Bourrasque) en changeant
  seulement ses couleurs et sa taille.

**Comment tester (éditeur Godot)**
1. Fermer Godot avant de récupérer la mise à jour (nouveaux `class_name`), puis le rouvrir.
2. Lancer le jeu (F5), aller à la **salle d'essai**, ouvrir le **pupitre**, faire apparaître « Roi cendres ».
3. Rester près de lui : une bande s'allume devant lui, il frappe le sol ; une fissure rouge reste 6 s. Marcher
   dessus : des Brûlures apparaissent. La traverser en roulant : rien.
4. Attendre la **Pluie de météores** (son texte s'affiche) : 5 cercles rouges, un sous toi ; s'écarter avant
   la chute. Des colonnes de basalte restent 8 s : on ne peut pas les traverser.
5. S'éloigner de lui (plus de 5 m) : il prépare sa **charge** (un couloir s'allume au sol). Se placer devant un
   rocher ou un mur puis s'écarter au dernier moment : il s'écrase dessus, « Assommé ! » puis « Sonné ».
6. À moyenne distance : le **Souffle ardent** (un cône orange au sol, puis des flammes) ; touché, tu as
   5 Brûlures.
7. Le frapper jusqu'à la moitié de ses PV : « Le Roi des cendres s'énerve ! », il brille et va plus vite.

## Étape 240 : la seconde phase du Roi des cendres (3 attaques de plus)

**Ce qu'on a fait**
- À la moitié de sa vie, le Roi des cendres s'énerve et gagne 3 attaques (le « Choc thermique » n'a pas été fait,
  comme demandé) :
  - **Marée de lave** : la salle est coupée en deux ; la moitié où tu te tiens **clignote en rouge 2 s**, puis se
    couvre de **lave pendant 6 s** (dégâts et Brûlures toutes les 0,5 s). Il faut changer de côté ;
  - **Geysers en spirale** : 16 petits cercles s'allument l'un après l'autre en **spirale** autour de lui, et une
    **colonne de feu** jaillit de chacun. Il faut lire la spirale pour passer entre les geysers ;
  - **Cœur en fusion** : il se couvre d'un **bouclier de basalte** (il ne subit presque plus de dégâts et ne
    bouge plus) et appelle **3 Squelettes calcinés**. Seule l'**explosion d'un Squelette calciné** près de lui
    brise le bouclier : il est alors **sonné 2 s**. S'il n'y a plus de squelette pendant 3 s, il en rappelle ;
    le bouclier se fissure tout seul après 25 s (au cas où).
- Ses « grandes » attaques (météores, marée, geysers, cœur) ont au moins 3 s entre elles, pour souffler.

**Notions apprises**
- **Réutiliser une classe** : chaque geyser est une `FrappeAuSol` (comme les météores) ; il ajoute seulement sa
  colonne de feu, grâce à un nouveau crochet vide, `_pendant_l_effacement()`.
- **Un rectangle vu de dessus** (`Rect2`) : la zone du sol de la salle ; on le coupe en deux en divisant sa
  largeur (ou sa profondeur) par 2, et `has_point()` dit si quelqu'un est dedans.
- **Une spirale** : un angle qui augmente (`cos` et `sin` donnent la direction) et une distance qui augmente
  en même temps.
- **Remplacer une fonction du parent pour un cas précis** : pendant le bouclier, le Roi remplace
  `_multiplicateur_degats_recus()` (× 0,1) et `_poursuivre()` (vitesse nulle), puis appelle `super()` pour
  garder tout le reste.
- **« Demander » si une méthode existe** (`has_method("briser_bouclier")`) : l'explosion du squelette n'a pas
  besoin de connaître le Roi ; tout ennemi qui aurait un bouclier à briser serait traité pareil.

**Comment tester (éditeur Godot)**
1. Fermer Godot avant de récupérer la mise à jour (nouveaux `class_name` : `GeyserFeu`, `MareeLave`), puis le
   rouvrir.
2. Lancer le jeu (F5), aller à la **salle d'essai**, ouvrir le **pupitre**, faire apparaître « Roi cendres ».
3. Le frapper jusqu'à la moitié de ses PV : « ÉNERVÉ ! », puis presque tout de suite **« Cœur en fusion ! »** :
   une coque sombre et orange l'entoure, « Bouclier de basalte » s'affiche, 3 Squelettes calcinés arrivent.
4. Le frapper : « Protégé » et de tout petits dégâts. Il ne se déplace plus.
5. Attirer un squelette tout près de lui et l'achever là : un disque orange, puis l'explosion :
   **« Bouclier brisé ! »**, la coque disparaît et il est sonné. Le frapper : les dégâts sont normaux.
6. Attendre la **Marée de lave** : la moitié de la salle où tu es clignote en rouge ; passer de l'autre côté
   avant qu'elle devienne orange. Rester dedans : des dégâts et des Brûlures.
7. Attendre les **Geysers en spirale** : des cercles s'allument en spirale autour de lui, puis des colonnes
   de feu ; un geyser touché = dégâts + Brûlure.
## Étape 301 : le compteur d'images par seconde

**Ce qu'on a fait** : une option « Images par seconde » dans Pause > Options. Cochée, elle affiche en haut à
gauche le nombre d'images dessinées par seconde et la plus longue image des dernières 0,5 s. Avant
d'optimiser, on mesure : sinon on risque de passer du temps sur ce qui ne ralentit rien.

**Notions apprises**
- **Images par seconde et durée d'une image** : à 60 images/s, chaque image dure environ 16 ms. La moyenne
  peut sembler bonne alors qu'UNE image a duré 100 ms : c'est cet à-coup qu'on sent. Le compteur montre donc
  aussi la « pire » image (jaune au-dessus de 25 ms, rouge au-dessus de 50 ms).
- **Temps réel ou temps du jeu** : le `delta` de `_process` ralentit quand `Engine.time_scale` change (les
  micro-pauses de `Ressenti`). Pour mesurer, on lit l'horloge réelle : `Time.get_ticks_usec()`.
- **Une option de plus** : une variable dans l'autoload `Options`, sauvée dans `user://options.cfg`, une case
  `CheckButton` dans le menu Pause, et le signal `options_changees` pour que le compteur s'affiche ou se cache.

## Étape 302 : premier essai de coop en ligne (se voir dans le hub)

**Ce qu'on a fait** : le PC B fait tourner le jeu SANS ÉCRAN en « serveur » ; un tunnel Cloudflare lui donne
une adresse https. Chaque téléphone s'y connecte (Pause > Options > Coop) et envoie 15 fois par seconde la
position de son héros ; le serveur la renvoie aux autres, qui affichent un `Coequipier` à cet endroit.

**Notions apprises**
- **Client et serveur** : le serveur est le point de rendez-vous ; les clients (les téléphones) s'y
  connectent. Un jeu dans Safari ne peut être que client : c'est pour ça qu'il faut le PC B.
- **WebSocket** : une connexion qui reste ouverte entre la page web et le serveur, pour s'envoyer des
  messages dans les deux sens. En https, l'adresse commence par `wss://`.
- **RPC** (« appel à distance ») : une fonction marquée `@rpc` peut être appelée sur les AUTRES appareils
  avec `.rpc(...)`. `unreliable_ordered` = rapide, sans renvoi si un message se perd (une position perdue
  n'est pas grave : la suivante arrive aussitôt).
- **Lisser** : les positions arrivent 15 fois par seconde, l'écran en dessine 30 à 60 ; le coéquipier glisse
  donc vers la dernière position reçue (`lerp`) au lieu de sauter.
- **Un tunnel** : `cloudflared` relie le PC B à Cloudflare, qui donne une adresse https publique sans
  ouvrir de porte sur la box internet.

## Étape 303 : partir ensemble en salle (coop)

**Ce qu'on a fait** : le premier joueur connecté est l'HÔTE. Quand il prend le portail du hub, le serveur
dit à tout le monde de lancer la partie ; quand il franchit une porte, tout le monde le suit. Pour que
chacun ait LA MÊME salle, l'hôte envoie aussi une « graine » de hasard.

**Notions apprises**
- **La graine du hasard** : un `RandomNumberGenerator` à qui on donne la même graine (`seed`) sort
  exactement les mêmes nombres, dans le même ordre. Chaque téléphone tire donc le même plan de salle
  sans qu'on ait à l'envoyer. On renvoie une nouvelle graine à chaque porte : même si un joueur a
  tiré d'autres nombres entre-temps, tout le monde repart du même point.
- **Qui décide** : le serveur vérifie que le message « on part » vient bien de l'hôte avant de le
  renvoyer à tous (`get_remote_sender_id()`).
- **Un objet effacé** : un ennemi peut disparaître (changement de salle) alors qu'un statut se souvient
  encore de lui. Le passer à une fonction qui attend un `Node3D` fait planter le script : on vérifie
  avec `is_instance_valid()` (ou on ne type pas ce paramètre).

## Étape 304 : les mêmes ennemis pour tous (coop)

**Ce qu'on a fait** : en coop, le PC B joue la salle sans écran : lui seul fait apparaître les ennemis et
les fait réfléchir. Il place une « doublure » invisible de chaque joueur (là où son téléphone dit qu'il
est) : les ennemis la poursuivent. 15 fois par seconde, il envoie à chaque téléphone où sont les ennemis ;
le téléphone montre des « pantins » qui imitent les vrais.

**Notions apprises**
- **Serveur qui fait autorité** : un seul appareil décide (ici le PC B). Les autres affichent ce qu'il
  dit. C'est ce qui garantit que tout le monde voit la même chose.
- **Un pantin** : une copie qui ne réfléchit pas, elle suit seulement les positions reçues. On fabrique
  son allure à partir de la scène du vrai ennemi (`instantiate()` sans `add_child` : son script ne
  démarre pas), puis on la jette (`free()`).
- **Un numéro par ennemi** : pour savoir quel pantin bouger, chaque ennemi reçoit un numéro réseau
  (`set_meta`). Un ennemi qui n'est plus envoyé a été vaincu : son pantin disparaît.

## Étape 305 : nos coups touchent les ennemis du serveur (coop)

**Ce qu'on a fait** : le pantin d'un ennemi est maintenant « solide » et dans le groupe `ennemis`, comme le
mannequin du hub : l'épée, les sorts et les projectiles le trouvent. Quand il reçoit un coup, il affiche
le chiffre de dégâts tout de suite, puis envoie le coup au serveur ; le serveur le rejoue sur le vrai
ennemi. Quand il n'y a plus d'ennemis, la salle se termine chez tout le monde.

**Notions apprises**
- **Réutiliser un modèle qui marche** : le mannequin du hub prouvait déjà qu'une cible qui n'est pas un
  `Ennemi` peut être frappée, si elle a `recevoir_coup()`. Le pantin fait pareil.
- **Envoyer une ressource par le réseau** : on n'envoie pas l'objet `Element` lui-même, mais le chemin de
  son fichier (`resource_path`) ; le serveur le recharge avec `load()`.
- **Réponse immédiate** : le chiffre de dégâts s'affiche sans attendre le serveur, pour que le jeu reste
  vif même avec un peu de délai sur internet.

## Étape 306 : une partie complète à plusieurs (coop)

**Ce qu'on a fait** : quand un ennemi du serveur frappe la doublure d'un joueur, le coup est renvoyé à son
téléphone, qui l'applique au vrai héros (avec ses défenses et sa roulade). À 0 PV, on tombe à terre ; un
allié qui reste 3 s à côté nous relève. Toute l'équipe à terre : partie perdue. Chaque ennemi vaincu donne
son expérience et son or à tous. Les téléphones montrent aussi la zone d'attaque des ennemis et leurs tirs.
Test automatique : deux « robots » ont traversé 9 salles ensemble (combats, fontaine, trésor, loterie,
mini-boss), avec le même niveau et le même or ; un robot à terre a été relevé par l'autre ; les deux à
terre ont vu « Tu es mort » en même temps. Puis une partie ENTIÈRE à deux robots : les 3 mondes (34 salles,
boss du 1er monde, Loup-garou, Vampire) jusqu'à « Victoire ! » chez les deux, au niveau 28 avec le même
or (3873). Ce long test a aussi trouvé un bug ancien du Marché noir (corrigé).

**Notions apprises**
- **Qui décide quoi** : le serveur décide QUI est touché (il connaît les ennemis), le téléphone décide
  COMBIEN ça fait (il connaît les défenses du héros et sait s'il roule).
- **Un robot de test** : un petit script qui joue tout seul (se place devant un ennemi, appuie sur
  « attaque », choisit une carte, prend la porte). On le lance avec le serveur et deux joueurs, sans
  écran, pour vérifier une partie entière sans téléphone.
- **Un piège classique** : un héros à terre quitte le groupe « joueur ». Si on le cherche par ce groupe,
  on ne le trouve plus... et on arrête d'envoyer sa position. On le cherche donc par son nom de nœud.

## Étape 307 : pause partagée, M le Maudit, ondes de choc et gestes (coop)

**Ce qu'on a fait** : quand un joueur ouvre le menu ou choisit une carte, le serveur met ses ennemis en pause.
M le Maudit peut surgir (même hasard pour tous) ; le serveur prévient quand il est vaincu. Les effets posés
par les ennemis (onde de choc des boss, zones et éclairs de M) sont recréés sur chaque téléphone, qui
calcule leurs coups sur son propre héros. Les pantins font leurs gestes d'attaque et tombent quand ils sont
vaincus. Testé avec les robots : M à chaque porte sur 4 salles, ses 36 zones et 52 éclairs identiques chez
les deux joueurs, ondes de choc reçues et encaissées, ennemis immobiles pendant la pause.

**Notions apprises**
- **Être prévenu quand un nœud apparaît** : le signal `node_added` de l'arbre de scène dit chaque nœud
  ajouté. Le serveur s'en sert pour repérer les effets des ennemis, sans toucher au code des boss.
- **Charger une ressource « intérieure »** : une attaque écrite DANS une scène a un chemin du genre
  `res://boss.tscn::Resource_onde` ; `load()` sait la retrouver.

## Étape 308 : les ennemis « miroirs » (coop) : tous les bonus marchent

**Ce qu'on a fait** : sur chaque téléphone, les pantins sont remplacés par de VRAIS ennemis (la même scène
qu'en solo) en mode « miroir » : ils ne pensent pas, ils suivent la position, la vie et l'état envoyés par
le serveur. Comme ce sont de vrais ennemis, tout le code des bonus du joueur marche dessus sans rien
changer. Ce qu'ils subissent part au serveur : les dégâts (déjà calculés avec les bonus), les statuts qui
changent leur comportement (étourdi, ralenti), les étourdissements et les reculs. Test : deux robots avec
le Combo de feu et le Combo de foudre ; brûlures et charges de foudre posées, 53 étourdissements arrivés
sur les vrais ennemis du serveur, 6 salles traversées.

**Notions apprises**
- **Un « mode » plutôt qu'une copie** : au lieu de réécrire un faux ennemi qui imite le vrai, on ajoute au
  vrai un réglage (`miroir`) qui coupe son « cerveau ». Tout le reste (look, zones, statuts, bonus) marche
  tout seul.
- **Un relais** : le composant `PointsDeVie` peut confier ses dégâts à une fonction (`relais`, un
  `Callable`) au lieu de les retirer lui-même.
- **Qui compte quoi** : les dégâts des brûlures sont comptés par le téléphone de celui qui les a posées ;
  le serveur, lui, ne les compte plus (sinon ils seraient comptés deux fois).

## Étape 309 : aspirer, attirer et cogner les murs (coop)

**Ce qu'on a fait** : l'Aspiration et l'attraction du Tourbillon de vent tirent les ennemis par leur
« recul », qui est déjà envoyé au serveur. La collision contre un mur (Vent arrière, Œil du cyclone) est
partagée : le téléphone « arme » la collision, le serveur (qui calcule les vrais déplacements) voit le
choc et prévient ce téléphone, qui fait l'effet (dégâts, Sonné) sur son miroir, avec ses bonus.
Test : 4 collisions sur 4 (25 dégâts chacune), attraction reçue par le serveur pendant l'Aspiration.

**Notion apprise**
- **Partager le travail** : chacun fait ce qu'il sait faire. Le serveur sait OÙ sont les ennemis (il voit
  le mur), le téléphone sait COMBIEN ça fait (il connaît les bonus du joueur).

## Étape 310 : corrections après le premier vrai test (coop)

**Ce qu'on a corrigé** :
- Ennemis figés et invincibles en salle 5 : un appareil avait gardé l'ANCIENNE version du jeu (mémoire du
  navigateur). Ses messages arrivaient décalés au serveur (une position comprise comme autre chose). Le jeu
  vérifie maintenant sa version à la connexion.
- Un joueur en pause fige maintenant tout le monde.
- Les ennemis visaient toujours le premier joueur de la liste (l'hôte) : ils visent le plus proche.
- On voit les attaques, roulades et sorts des autres joueurs.

**Notions apprises**
- **Les numéros des messages** : Godot ne transmet pas le nom d'une fonction `@rpc`, mais son NUMÉRO dans la
  liste. Si deux versions n'ont pas la même liste, les numéros se décalent : d'où la vérification de
  version, faite AVANT tout message (`auth_callback`, une « poignée de main » prévue par Godot).
- **Une copie n'a pas de fichier** : les attaques du héros sont des copies (`Arme.copier()`) ; leur
  `resource_path` est vide. Pour dire au réseau quelle attaque part, on envoie son geste et sa durée.

## Étape 311 : le trésor de Midas vide

**Ce qu'on a corrigé** : les trésors des coffres sont tous des objets à débloquer chez la Collectionneuse.
Sans objet débloqué, le coffre normal donnait déjà de l'Essence en l'expliquant, mais le trésor de Midas
disait « Tu as déjà tous les trésors ! » et ne donnait rien. Il fait maintenant comme le coffre normal, en
disant la vraie raison.

**Notion apprise**
- **Un message doit dire la vraie cause** : « tu as tout » et « tu n'as rien débloqué » donnent la même
  liste vide, mais pas du tout la même chose à faire pour le joueur. On compte donc les objets débloqués
  pour choisir le bon message.

## Étape 312 : les sorts des alliés et la chasse au bug de la salle 4 (coop)

**Ce qu'on a fait** : on voit les projectiles et les effets des sorts des autres joueurs ; le message de
pause est centré. Pour le bug « ennemis dehors et invincibles » (pas reproduit avec les robots sur 15
salles), chaque téléphone envoie maintenant le plan exact de sa salle : s'il n'a pas le même que le
serveur, il le dit à l'écran et le serveur l'écrit dans son journal.

**Notion apprise**
- **Instrumenter avant de corriger** : quand on ne sait pas reproduire un bug, on ajoute de quoi le
  repérer et le décrire la prochaine fois qu'il arrive (ici, le plan de chacun), plutôt que de deviner.

## Étape 313 : un filet de sécurité pour les ennemis hors de la salle (coop)

**Ce qu'on a fait** : le bug des ennemis « dehors et invincibles » est revenu, sans désynchro de salle. Comme
on ne trouve pas encore sa cause, le serveur surveille chaque seconde que les ennemis sont au-dessus du sol ;
un ennemi dehors depuis 2 s est ramené au point d'apparition le plus proche, et le journal le note avec
sa position, son état et sa poussée. On voit aussi le souffle de la Bourrasque et les auras des alliés.
Les essais avec les robots utilisent maintenant un autre port (8911), pour ne pas déranger une vraie
partie en cours.

**Notion apprise**
- **Un filet de sécurité** : quand un bug rare bloque le jeu, on peut d'abord en réparer l'effet (ramener
  l'ennemi) tout en notant de quoi trouver la cause. Le joueur n'est plus bloqué pendant qu'on cherche.

## Étape 314 : le bug des ennemis « dehors » enfin trouvé (coop)

**Ce qu'on a trouvé** (grâce à l'indice de Nicolas : « on était tous les deux sur le portail ») : sur le
serveur, les doublures des joueurs sont dans le groupe « joueur ». Le portail réagissait donc aussi à elles :
le serveur changeait de salle TOUT SEUL (avec son propre tirage), puis une 2e fois sur l'ordre de l'hôte.
Il n'était plus dans la même salle que les téléphones. Reproduit avec deux robots qui marchent dans le
portail (le serveur sautait de la salle 2 à la salle 4), puis corrigé : le portail ignore les doublures.
Vérifié sur 7 salles.

**Notions apprises**
- **Un indice du terrain** : les robots appelaient directement « franchir la porte » sans marcher dessus ;
  ils ne pouvaient donc pas voir ce bug. Un test doit imiter ce que font VRAIMENT les joueurs.
- **Reproduire avant de corriger** : on a d'abord fait apparaître le bug exprès, puis vérifié qu'il
  disparaissait avec la correction.

## Étapes 315 et 316 : le Volcan en coop, et des statuts communs

**Ce qu'on a fait** : les nouveaux effets du Volcan (frappes au sol, météores et leurs rochers, fissures de
lave, explosion des squelettes calcinés) sont recopiés sur les téléphones. Et les statuts des ennemis sont
maintenant communs : chaque statut posé par un joueur part au serveur, qui additionne les cumuls de tout le
monde et les renvoie à tous ; les dégâts des Brûlures ne sont comptés qu'une fois, par le serveur. Test :
A puis B posent chacun 1 Brûlure sur le même ennemi : 2 Brûlures sur le serveur et chez les deux joueurs.

**Notion apprise**
- **Une seule source de vérité** : quand plusieurs appareils modifient la même chose (les statuts d'un
  ennemi), un seul (le serveur) fait le compte et dit aux autres le résultat. Sinon chacun a sa version.

## Étape 317 : la seconde phase du Roi des cendres en coop

**Ce qu'on a fait** : le bouclier du Roi est envoyé aux téléphones (ils calculent les dégâts : sans le savoir,
ils auraient frappé à pleine force) ; la marée de lave et les geysers sont recopiés. Et les boss qui ont leur
propre « cerveau » en plus (Maudit, Vampire, Loup-garou, Roi) ne le font plus tourner sur les miroirs : sinon
un miroir aurait pu invoquer, téléporter ou lancer des rayons en double. Test : un coup de 1000 sur le Roi
protégé ne retire que 100 PV ; aucun ennemi en double sur les téléphones.

**Notion apprise**
- **`super()` et l'héritage** : un boss « hérite » de l'ennemi de base et ajoute du comportement après
  `super(delta)`. Couper le cerveau du miroir dans l'ennemi de base ne suffit donc pas : chaque boss doit
  aussi s'arrêter là s'il est un miroir.

## Étape 318 : une partie « comme de vrais joueurs » avec deux robots

**Ce qu'on a fait** : deux robots qui jouent comme des joueurs : ils marchent avec les commandes (et
contournent les obstacles), frappent, roulent, lancent leur sort, ouvrent les coffres, parlent aux
personnages, choisissent leurs cartes, marchent ensemble dans les portails (vers des types de salles pas
encore vus), se mettent en pause, et l'un relève l'autre. 39 salles sur 4 mondes. Deux bugs trouvés et
corrigés : les squelettes invoqués près d'un mur tombaient sous la salle (même en solo : salle bloquée), et
le lot « niveaux » de la loterie ne faisait monter que celui qui tournait la roue.

**Notions apprises**
- **La carte de navigation** sait où est le sol : `map_get_closest_point()` donne le point du sol le plus
  proche. Pratique pour poser une créature sans qu'elle naisse dans un mur.
- **Un robot plus réaliste trouve plus de bugs** : les robots qui se téléportaient ne voyaient ni les
  portails, ni les obstacles, ni les invocations près des murs.

## Étape 319 : choisir sans tout arrêter, et des portails qui attendent (coop)

**Ce qu'on a fait** : un joueur à terre gardait mal les niveaux de l'équipe (il ne pouvait pas choisir) : ils
sont maintenant gardés et proposés quand il est relevé. Une fois la salle finie, ouvrir un coffre ou parler
à un personnage ne met plus tout le monde en pause. En échange, les portails restent éteints tant qu'un
joueur n'a pas ouvert ses coffres ou a un menu ouvert, et ils disent qui on attend. Testé avec deux robots :
le portail de A affiche « on attend : B » pendant que B ouvre son coffre, puis s'allume ; B, à terre, garde
ses 2 niveaux et les choisit une fois relevé.

**Notion apprise**
- **Un mouchard pour comprendre un test** : quand un résultat surprend, on ajoute un message au moment exact
  où la chose arrive (ici : « niveau gagné, à terre ? »). Il a montré que le jeu faisait bien son travail et
  que c'était le test qui regardait trop tard.

## Étape 320 : deux serveurs, et une version vérifiée plus strictement (coop)

**Ce qu'on a fait** : le PC B fait tourner deux serveurs. L'OFFICIEL suit la version de Noé : toutes les 5
minutes, il regarde GitHub ; si Noé a publié, il attend que personne ne joue, installe la nouvelle version et
redémarre. Celui d'ESSAI suit la copie de Nicolas, pour tester les nouveautés sans gêner les parties sur le
site de Noé. Chaque site web lit l'adresse de « son » serveur. Et la version vérifiée à la connexion contient
maintenant le numéro de la dernière mise à jour du panneau : un serveur en retard est refusé avec un message
clair, au lieu de jouer une partie un peu différente des téléphones.

**Notions apprises**
- **Un service qui se met à jour tout seul** : une boucle qui compare la version installée (`git rev-parse
  HEAD`) à celle de GitHub (`origin/main`) et n'agit que quand c'est sans danger (aucun joueur connecté,
  compté avec `ss`).
- **`--import`** : la commande de Godot qui prépare les fichiers d'un projet (images, modèles) sans ouvrir
  l'éditeur.

## Étape 241 : le Tourbillon du Boss des Ruines, et 7 réglages

**Ce qu'on a fait**
- **Boss des Ruines : Tourbillon de hache** (dès le début du combat, toutes les 12 s). Il se ramasse (zone
  rouge autour de lui), puis tourne sur lui-même 3 s en avançant vers toi : sa zone touche toutes les 0,5 s.
  Il va moins vite que toi (3,5 m/s contre 6) : on le fuit, ou on roule à travers. Ensuite il a le **tournis**
  2 s : il titube sur place et prend **50 % de dégâts en plus**. Le boss devient plus dangereux, mais il offre
  un moment pour le punir.
- PV : **Vampire 4 320 → 5 616** (+30 %), **Roi des cendres 4 800 → 6 720** (+40 %).
- Coop : chaque joueur en plus donne aux ennemis **+100 % de vie** (× 2 à deux) au lieu de +50 %.
- **Surcharge** niveau 2 : **+15 % de dégâts** ; niveau 3 : **+30 %**.
- **Potion** : recharge de **1 min 30** (le texte affiche « Recharge : 1 min 30 s »).
- **Allonge** : en plus de l'attaque chargée (+50 %), les **coups du combo portent 30 % plus loin**.
- **Buddy** : vérifié, ce n'était PAS garanti (la carte était tirée au hasard parmi les cartes neutres). Maintenant,
  la première fois qu'elle peut sortir (niveau neutre 7), elle est forcément parmi les 3 cartes neutres ; si
  on ne la prend pas, elle revient au hasard comme les autres.

**Notions apprises**
- **Une scène héritée pour un seul boss** : `boss.tscn` sert de base à 8 autres boss. Pour donner le Tourbillon
  au Boss des Ruines seulement, on crée `boss_ruines.tscn`, héritée de `boss.tscn`, qui ajoute l'attaque ; la
  salle du boss des Ruines utilise cette nouvelle scène.
- **Réutiliser la phase « active » de l'ennemi de base** : pendant la toupie, l'ennemi avance tout droit devant
  lui (son « avancée ») ; on le tourne simplement peu à peu vers le joueur, et on vide la liste des cibles déjà
  touchées toutes les 0,5 s pour qu'elles puissent l'être de nouveau.
- **Une case à cocher dans une ressource** (`Bonus.propose_d_office`) plutôt qu'un cas écrit pour Buddy dans le
  code : n'importe quelle carte pourra être « proposée d'office » plus tard.
- **Le reste d'une division entière** (`%`) : 90 s = 1 min (90 / 60) et 30 s (90 % 60).

**Comment tester (éditeur Godot)**
1. Récupérer la mise à jour (Pull dans GitHub Desktop), ouvrir le projet.
2. **Tourbillon** : lancer le jeu (F5) → aller dans la salle d'essai → menu des outils → faire apparaître
   « Le Boss des Ruines ». Rester à 5-8 m : il se ramasse puis tourne en te poursuivant (zone rouge au sol).
   Courir : il ne te rattrape pas. Après, « Tournis ! » : il titube 2 s ; tes coups font des chiffres plus gros.
3. **Potion** : chez le maître d'armes, choisir la spéciale Potion : sa fiche indique « Recharge : 1 min 30 s ».
4. **Surcharge** : au maître d'armes, la fiche de la Surcharge 2 / 3 parle des dégâts en plus ; dans la salle
   d'essai, avec Surcharge niveau 2, les chiffres de dégâts pendant l'effet sont 15 % plus gros.
5. **Allonge** : dans la salle d'essai, prendre Allonge : la zone rouge des coups du combo est plus grande.
6. **Buddy** : en partie, une fois le niveau neutre 7 atteint, choisir « ⭐ Neutre » : la carte « Buddy ! » est
   dans les 3 cartes. Ne pas la prendre : au choix neutre suivant, elle peut revenir ou non (hasard).
7. **PV des boss** : dans la salle d'essai, faire apparaître le Vampire (5 616 PV) et le Roi des cendres (6 720).

## Étape 321 : continuer seul si le serveur disparaît (coop)

**Ce qu'on a fait** : si la connexion au serveur se coupe en pleine partie (PC B éteint, internet coupé), chaque
joueur continue en solo. Les miroirs redeviennent de vrais ennemis (il suffit de leur rendre leur
« cerveau » : `miroir` = faux), la salle se termine quand ils sont vaincus, puis tout se joue normalement.
Testé en coupant exprès le serveur d'essai au milieu d'une salle : les deux joueurs finissent la salle et
passent seuls à la suivante.

**Notion apprise**
- **Prévoir la panne** : un jeu en réseau doit dire quoi faire quand le réseau tombe. Ici, c'est simple
  parce que les miroirs étaient déjà de vrais ennemis : on n'a rien à reconstruire.

## Étape 322 : tout ce que crée un joueur se voit chez les autres (coop)

**Ce qu'on a fait** : le Buddy de chacun se voit chez tous et les ennemis peuvent le frapper ; les orbes d'eau
sont communes (le premier qui touche l'orbe la ramasse, le serveur arbitre) ; les effets durables (nuage de
Kirin, Typhon, épée de Damoclès, tornades, zones, rayons...) ont des « reflets » chez les autres ; les éclairs
sont retracés ; la Bourrasque et l'Aspiration agissent sur les vrais tirs ennemis du serveur ; le Fouet de
l'Osa profite aux coéquipiers.

**Notions apprises**
- **Un reflet** : plutôt que de recopier chaque effet un par un, on décrit ses formes 3D simples (une sphère
  de tel rayon, de telle couleur) et leurs positions. Les autres reconstruisent la même image, sans le
  comportement : c'est une copie « pour les yeux ».
- **Un arbitre** : quand deux joueurs touchent la même orbe en même temps, le serveur dit qui l'a eue
  (le premier message arrivé), pour qu'elle ne soigne pas deux fois.

## Étape 323 : ranger le code de la coop (gdlint)

**Ce qu'on a fait** : installé `gdlint` sur le PC B (l'outil de vérification que demandent les consignes du
projet) et corrigé toutes ses remarques sur le code de la coop : lignes trop longues (plus de 100 caractères),
variables déclarées au milieu des fonctions dans `coequipier.gd`, une fonction en trop dans `statuts.gd`
(devenue `static`), et surtout `reseau.gd` (1 840 lignes, limite 1 000) découpé en 4 fichiers. Rien ne change
dans le jeu : les tests des robots (Buddy, orbes, reflets, Fouet, tirs, coupure) donnent les mêmes résultats.

**Notions apprises**
- **Un « linter »** (gdlint) : un programme qui relit le code sans le lancer et signale ce qui ne respecte pas
  les règles de style (longueur des lignes, ordre des déclarations, taille des fichiers). Ça garde le code
  lisible quand il grossit.
- **Découper par héritage** : `reseau.gd` « hérite » de `reseau_allies.gd`, qui hérite de `reseau_ennemis.gd`,
  qui hérite de `reseau_base.gd`. Comme des étages : chaque étage voit tout ce qu'il y a en dessous, mais pas
  au-dessus. Au final, c'est toujours un seul objet `Reseau` : rien à changer ailleurs dans le jeu.
- **Une fonction `static`** appartient à la classe, pas à un objet : on lui passe l'objet en paramètre
  (`Statuts.synchroniser(miroir.statuts, etat)`).

## Étape 324 : le Parieur en coop

**Ce qu'on a fait** : avant, les mini-boss du Parieur n'apparaissaient que chez le joueur qui avait parié. Maintenant,
c'est un pari pour toute l'équipe : le premier qui parle au Parieur le « réserve » (les autres voient « joue avec
... ») ; s'il perd, les mini-boss surgissent sur le serveur, donc chez tout le monde, et on les combat ensemble ;
chaque trésor gagné est donné à chaque joueur. En passant, un vrai bug corrigé : dès qu'un joueur avait ouvert un
dialogue (Parieur, Loterie, Frère de sang, Marché noir), une ligne du code réseau plantait à chaque image et son
téléphone arrêtait d'envoyer sa position.

**Notions apprises**
- **Un verrou** : quand une seule personne à la fois doit faire quelque chose (parler au Parieur), on demande au
  serveur, qui est le seul à décider : il répond à tout le monde « c'est X qui joue ». Comme ça, deux joueurs qui
  arrivent en même temps ne peuvent pas parier tous les deux.
- **`as` qui rate** : `boite as CanvasItem` donne « rien » (null) si la boîte n'est pas un CanvasItem (c'est un
  CanvasLayer) ; lire `.visible` sur « rien » plante. Le bon type était `CanvasLayer`.

**Comment tester** : à deux en coop, aller dans la salle du Parieur (rare). Le premier lui parle : l'autre voit
« joue avec ... ». S'il perd, les mini-boss apparaissent chez les deux et les portes disparaissent ; une fois
vaincus, la revanche peut être prise par n'importe qui. Trésors gagnés : chacun voit apparaître ses coffres.

## Étape 325 : petite barre de vie des ennemis, et la vraie cause des plantages du 3e monde

**Ce qu'on a fait**
- Une **petite barre de vie rouge** au-dessus de chaque ennemi, fine (70 cm de large), montrée seulement une fois
  l'ennemi touché : à pleine vie, rien. Pas de petite barre pour les boss qui ont déjà la grande barre en haut.
- **Plantages (la page se rechargeait vers le 3e monde)** : un nouvel essai, `outils/essais/partie_auto.gd`
  (`godot --headless --fixed-fps 60 -- --partie-auto`), joue une VRAIE partie des 4 mondes tout seul (le héros fonce,
  frappe, prend des cartes et des trésors) en notant la mémoire à chaque salle. Résultat : pendant les combats, la
  mémoire montait sans jamais redescendre (209 → 289 Mo). La cause : les **chiffres de dégâts**. Leur police
  grandissait avec les dégâts (une taille par montant) et Godot garde pour toujours les lettres de chaque taille de
  police utilisée. Plus on frappe fort (3e monde...), plus il y a de tailles. Maintenant : une seule taille de police,
  et le chiffre est agrandi comme un dessin. Même partie : 240 Mo à la fin, presque tout étant le chargement des mondes.
- L'essai a aussi trouvé une erreur répétée plus de 1 000 fois : Buddy regardait un ennemi déjà disparu. Corrigé.

**Notions apprises**
- **Le cache des polices** : pour écrire vite, Godot dessine chaque lettre une fois par taille et garde ce dessin.
  C'est très bien pour 3 ou 4 tailles, mais c'est une fuite si la taille change sans arrêt.
- **Reproduire un bug** : la première vérification ne se battait pas, donc elle ne voyait rien. Il faut refaire ce
  que fait le joueur (ici, frapper beaucoup) pour faire apparaître le problème.
- **Une comparaison A/B** : on change UNE chose (une seule taille de police) et on refait la même partie. Si le
  résultat change, on tient la cause.

**Comment tester**
1. Lancer une partie : frapper un ennemi. Une petite barre rouge apparaît au-dessus de lui et se vide à gauche.
   Un ennemi pas encore touché n'a pas de barre. Le boss d'un monde n'a que la grande barre en haut.
2. Les chiffres de dégâts ont la même taille qu'avant (petits pour les petits coups, gros pour les gros).
3. Sur iPhone : faire une partie jusqu'au 4e monde, la page ne devrait plus se recharger.

## Étape 326 : le pacte de sang du Frère de sang

**Ce qu'on a fait** : le Frère de sang n'offre plus 3 améliorations gratuites. Il propose un pacte : une
amélioration contre une part de ta vie, 10 % de tes PV max la première fois, puis 15 %, 20 %... Tu peux recommencer
autant de fois que tu veux, tant qu'il te reste au moins 1 PV après avoir payé.

**Notions apprises**
- **Un prix qui monte** : on compte les pactes déjà faits (`pactes`) et on calcule le prix à partir de ce compteur
  (10 % + 5 % × pactes). Pas besoin de garder une liste des prix.
- **Payer en vie sans être « touché »** : on retire les PV directement (`points_de_vie.subir_degats`), sans passer par
  `recevoir_coup` (qui compterait la protection, la roulade, les objets qui réagissent aux coups).

**Comment tester** : bac à sable, pupitre → « Poser : Frere De Sang ». Lui parler : « Accepter (-X PV) » coûte 10 % des
PV max, puis on choisit l'amélioration. Lui reparler : le prix est à 15 %, puis 20 %... À vie basse, il refuse.

## Étape 242 : +5 PV par niveau, Parchemin explosif, arme de jet redessinée, tenue Ninja

**Ce qu'on a fait**
- **Montée de niveau** : à chaque niveau, le héros gagne **+5 PV maximum** et récupère ces 5 PV.
- **Parchemin explosif**, nouvelle spéciale de l'arme de jet (au choix chez le maître d'armes, à la place du
  Piège) : le héros lance un parchemin devant lui et fait **en même temps un saut périlleux arrière**. Le
  parchemin s'accroche au **premier ennemi** touché, ou tombe **au sol au bout de 5 m**. Un cercle au sol se
  remplit pendant **2 secondes**, puis tout explose (rayon **1,5 m**, 91 dégâts). Recharge : **10 s**.
- **Arme de jet redessinée** : shurikens à 4 lames, kunai avec poignée enroulée et anneau, shuriken géant à
  anneau rouge, kunai explosif avec un papier-sceau, traînées d'air ou d'étincelles, piège = kunai planté dans
  un cercle. Le héros tient maintenant un **kunai** dans la main.
- **Tenue « Ninja de l'ombre »** chez Zango (Sapologie) : le voleur à capuche du kit, repeint en bleu nuit, avec
  un **masque sur la bouche** et une **longue écharpe rouge** à deux pans qui **flotte** derrière lui (1,5 fois
  la longueur des capes des autres modèles).

**Notions apprises**
- **L'héritage** : `ParcheminExplosif extends Projectile` reprend tout ce que sait un projectile (voler, toucher,
  exploser, disparaître) et ne change que ce qui est nouveau : s'accrocher puis attendre 2 s.
- **Un ruban simulé** : l'écharpe est une chaîne de 12 morceaux. À chaque image, chaque morceau se rapproche
  de la place qu'il « voudrait » (derrière le morceau d'avant, un peu vers le bas, avec une ondulation), sans
  changer de longueur. Comme ces places sont calculées dans le monde, l'écharpe traîne quand le héros court.
  On la dessine avec un `ImmediateMesh` (des triangles refaits à chaque image).
- **Lancer des rayons** pour fabriquer le masque : depuis l'intérieur de la tête, le script lance des rayons
  vers l'avant et regarde où ils sortent du visage ; le masque suit ainsi exactement la forme du visage, avec
  un petit écart.
- **Un angle négatif** : la roulade fait tourner le modèle vers l'avant (angle positif) ; le saut périlleux
  utilise la même fonction avec un angle négatif (vers l'arrière), plus une petite levée (un arc de sinus).
- **Un chemin de scène dans une fiche** : `objets_des_armes` pouvait seulement montrer/cacher un objet du
  modèle ; il accepte maintenant aussi le chemin d'une scène (`res://...`), accrochée à la main au besoin.

**Comment tester (éditeur Godot)**
1. **Fermer Godot**, faire le Pull dans GitHub Desktop, puis rouvrir le projet (deux nouvelles classes :
   `ParcheminExplosif`, `EcharpeFlottante`). Laisser Godot importer les nouveaux fichiers.
2. **Tenue Ninja** : lancer le jeu (F5), aller voir **Zango** → **✨ Sapologie** → choisir **🌑 Ninja de
   l'ombre**. Le héros a une capuche, un masque et une écharpe rouge. Courir : l'écharpe flotte derrière lui.
3. **Kunai en main** : chez le **maître d'armes**, choisir l'**arme de jet** : le héros tient un kunai.
4. **Parchemin explosif** : chez le maître d'armes (arme de jet), choisir la spéciale **📜 Parchemin
   explosif**. Aller dans la **salle d'essai** (ou une partie), viser un ennemi et appuyer sur Spéciale : le
   héros fait un saut périlleux arrière, le parchemin se colle à l'ennemi, le cercle se remplit et clignote,
   puis explosion 2 s plus tard. Sans ennemi devant : le parchemin tombe au sol à 5 m et explose aussi.
5. **+5 PV** : en partie, monter d'un niveau : le maximum de la barre de vie gagne 5 (100 → 105).
6. **Lexique** (menu Pause) : nouvelle entrée « L'arme de jet » ; « Niveaux » parle des +5 PV.

---

## Étape 243 : Lune revenante, Grues de papier, Danse des ombres (arme de jet)

**Ce qu'on a fait**
- **Lune revenante** (nouveau coup du combo, débloqué après **30 utilisations** de l'arme de jet, à la place
  d'Éventail) : un grand shuriken en croissant de lune qui part à 9 m en ralentissant, puis **revient comme un
  boomerang**. Il touche chaque ennemi à l'aller ET au retour. Si le héros le **rattrape**, il gagne « **Lune
  rattrapée** » : ses attaques vont **50 % plus vite pendant 2,5 s**.
- **Grues de papier** (nouveau coup, débloqué après **150 utilisations**, à la place de Salve) : trois
  talismans qui filent tout droit, puis **se plient en grues de papier** et **chassent** chacune un ennemi
  (en virant peu à peu vers lui, par-dessus les murs).
- **Danse des ombres** (3e spéciale au choix, recharge **12 s**, disponible tout de suite) : le héros devient
  une **ombre**, fonce tout droit sur **6 m**, invincible, à travers les ennemis, et plante un **kunai d'ombre**
  dans chacun ; tous explosent **ensemble 1 s après**.
- **Éventail et Salve sont retirés.** Un combo sauvegardé qui en contenait un revient au combo de départ.
- La vérification automatique de GitHub crée maintenant chaque scène des coups de chaque arme et signale celle
  dont le script ne marche pas (lignes « VERIF arme ... »).

**Notions apprises**
- **Un projectile en deux phases** : la Lune revenante a une variable `revient` (faux à l'aller, vrai au
  retour). Sa fonction `_physics_process` choisit quoi faire selon cette variable : `_partir()` ou `_revenir()`.
  C'est une petite « machine à états », comme les ennemis (PREPARATION, ACTIVE...).
- **`get_overlapping_bodies()`** : une `Area3D` sait quels corps sont DÉJÀ dedans. Au demi-tour, le shuriken
  touche ainsi un ennemi sur lequel il se trouve (le signal `body_entered` ne prévient qu'à l'entrée).
- **Viser en tournant peu à peu** : une grue ne se tourne pas d'un coup vers sa cible. À chaque image, elle
  calcule l'angle qui manque (`angle_to`) et n'en fait qu'une partie (`slerp` = un mélange de deux directions,
  ici limité à 320° par seconde). C'est ce qui donne la jolie courbe des missiles « à tête chercheuse ».
- **Une animation de pliage avec un `Tween`** : au pliage, la grue apparaît toute petite et grandit en 0,15 s ;
  `TRANS_BACK` la fait un peu dépasser sa taille avant de revenir (effet « pop »).
- **Réutiliser plutôt que réécrire** : la Danse des ombres reprend la Traversée (déjà là pour l'épée :
  invincibilité, ennemis qu'on traverse) avec un nouveau réglage `traverse_tout`, et ses kunai d'ombre sont des
  `ParcheminExplosif` (étape 242) plantés tout de suite par une nouvelle fonction `planter()`.
- **Une sauvegarde qui reste valable** : le combo choisi est sauvé avec les chemins des fichiers des coups. Un
  fichier supprimé (Éventail, Salve) ne se charge plus ; `combo_choisi()` voit qu'il manque un coup et reprend
  le combo de départ, au lieu de laisser un combo troué.

**Comment tester (éditeur Godot)**
1. **Fermer Godot**, faire le Pull dans GitHub Desktop, puis rouvrir le projet (deux nouvelles classes :
   `ShurikenRevenant`, `GruePapier`).
2. **Danse des ombres** : lancer le jeu (F5), aller voir le **maître d'armes**, choisir l'**arme de jet**, puis la
   spéciale **🌑 Danse des ombres**. Aller dans la **salle d'essai** (ou une partie), se placer face à 2 ou 3
   ennemis et appuyer sur Spéciale : le héros devient sombre, fonce à travers eux en laissant une fumée
   violette, un kunai reste planté dans chacun et ils explosent tous ensemble 1 s plus tard.
3. **Les deux coups** se débloquent après 30 et 150 utilisations de l'arme de jet. Pour les essayer tout de
   suite : dans le panneau FileSystem, double-cliquer `donnees/armes/jet.tres` ; dans l'Inspecteur, ouvrir
   **Coups**, puis le coup « Lune revenante » et mettre **Utilisations Requises** à 0 (pareil pour « Grues de
   papier »). Chez le maître d'armes, les mettre dans le combo. **Après l'essai**, remettre 30 et 150 (ou, dans
   GitHub Desktop, clic droit sur `jet.tres` → « Discard changes »).
4. **Lune revenante** : en salle d'essai, la lancer vers un ennemi : elle le traverse, ralentit, revient et le
   touche encore. Rester sur place pour la rattraper : « Rattrapée ! » s'affiche et les coups suivants partent
   plus vite. En se déplaçant, elle suit le héros.
5. **Grues de papier** : les lancer à côté des ennemis (pas droit dessus) : les talismans tournoient, se plient
   en grues qui battent des ailes, puis virent chacune vers un ennemi différent.
6. **Lexique** (menu Pause) : « L'arme de jet » parle des nouveaux coups et des trois spéciales ; « Le maître
   d'armes » cite la Danse des ombres. Le **panneau en bois** devant la statue montre la mise à jour n° 33.

---

## Étape 244 : la Substitution (arme de jet)

**Ce qu'on a fait**
- **Substitution**, 4e attaque spéciale de l'arme de jet (au choix chez le maître d'armes, recharge **10 s**) :
  le héros fait un signe et des **feuilles tourbillonnent** autour de lui pendant **2 s**. Le **premier coup**
  reçu pendant ce temps ne lui fait **rien** : une **bûche piégée** apparaît à sa place dans un nuage de fumée
  et **explose** (50 dégâts, rayon 2 m), et le héros **réapparaît derrière l'ennemi** qui l'a frappé, tourné
  vers lui.
- Après la substitution, le héros est **Invisible pendant 1,5 s** : il devient pâle comme de la fumée et **les
  ennemis ne le visent plus** (ils oublient leur cible ; Buddy peut être visé à sa place).
- Lexique : fiches « Lune rattrapée », « Substitution » et « Invisible » (onglet Statuts).

**Notions apprises**
- **Intercepter un évènement** : quand un coup arrive, `Joueur.recevoir_coup()` demande d'abord à la
  Substitution « veux-tu ce coup ? ». Si oui (`tenter()` renvoie vrai), la fonction s'arrête tout de suite avec
  `return` : le reste (perdre des PV, reculer...) n'est jamais fait.
- **Une classe sans nœud** : `Substitution extends RefCounted` ne contient que des fonctions `static`. On ne la
  place nulle part dans une scène : on l'appelle directement par son nom (`Substitution.tenter(...)`), depuis
  le joueur comme depuis les ennemis (`Substitution.est_cache(...)`).
- **Un statut comme « fenêtre de temps »** : plutôt que de compter 2 s nous-mêmes, on pose un statut de 2 s sur
  le joueur. Tant qu'il l'a, la substitution est prête ; le composant `Statuts` le retire tout seul à la fin
  (et retire l'aura de feuilles avec lui).
- **Un réglage partagé par tous les ennemis** : l'invisibilité est une simple case à cocher du `Statut`
  (`invisible`). La fonction des ennemis qui choisit leur cible saute les joueurs qui ont ce statut : TOUS les
  ennemis (et les boss) en profitent sans rien changer à chacun d'eux.
- **Se téléporter sans tomber dans un mur** : le point « derrière l'ennemi » peut être dans un mur ou un
  pilier. On demande à la carte de navigation le point marchable le plus proche
  (`NavigationServer3D.map_get_closest_point`), comme pour les créatures invoquées.

**Comment tester (éditeur Godot)**
1. **Fermer Godot**, faire le Pull dans GitHub Desktop, puis rouvrir le projet (nouvelle classe :
   `Substitution`).
2. Lancer le jeu (F5), aller voir le **maître d'armes**, choisir l'**arme de jet**, puis la spéciale
   **💨 Substitution**.
3. Aller dans la **salle d'essai**, faire apparaître un ennemi qui frappe au corps à corps (ex. un
   squelette), s'en approcher et appuyer sur **Spéciale** : des feuilles tournent autour du héros
   (« Substitution » s'écrit au-dessus de lui).
4. Se laisser frapper dans les 2 s : « Substitution ! » s'affiche, aucun PV n'est perdu, une bûche apparaît dans
   la fumée là où le héros était, puis explose (cercle orange au sol). Le héros est **derrière l'ennemi**,
   tourné vers lui, tout pâle.
5. Pendant 1,5 s, l'ennemi ne le poursuit plus (il s'arrête ou attaque ailleurs). Ensuite, il le vise de
   nouveau.
6. Essayer aussi avec un **archer** (tir de loin) : le héros réapparaît derrière l'archer.
7. **Lexique** (menu Pause) : « L'arme de jet » parle des quatre spéciales ; onglet **Statuts** : nouvelles
   fiches. Le **panneau en bois** du hub montre la mise à jour n° 34.

## Étape 245 : Parchemin explosif et Danse des ombres deviennent des coups ; luminosité et contraste

**Ce qu'on a fait** (demande du 08/12/2026)
- Arme de jet : le **📜 Parchemin explosif** et la **🌑 Danse des ombres** ne sont plus des attaques
  spéciales mais des **coups du combo**, à débloquer en jouant puis à placer chez le maître d'armes :
  - Parchemin explosif : **350 utilisations**, **26 dégâts** (91 en spéciale), recul 8 ; toujours collé au
    premier ennemi, explosion 2 s après (1,5 m) et saut périlleux arrière ;
  - Danse des ombres : **450 utilisations**, **15,6 dégâts par kunai** (39 en spéciale) ; toujours une ruée
    invincible de 6 m, kunai qui explosent ensemble 1 s après.
  Les dégâts sont baissés car un coup du combo n'a pas de recharge : on peut le relancer à chaque tour de
  combo (un même coup ne peut être qu'une fois dans le combo).
- Les spéciales de l'arme de jet sont maintenant le Piège à kunai et la Substitution. Si le Parchemin ou la
  Danse était la spéciale choisie, le jeu reprend le Piège (rien à faire : `Arme.speciale_choisie()` ne
  trouve plus le fichier dans la liste des spéciales).
- Chez le maître d'armes, la carte de la Danse des ombres dit « 16 dégâts · ruée 6 m · explosion 1,2 m ».
- Menu Pause > **Options** : nouvelle section **Image**, avec deux curseurs, **Luminosité** et **Contraste**
  (de 50 % à 150 %), et un bouton **« Par défaut »** qui remet les deux à 100 %. Les réglages sont sauvegardés.
- Les curseurs ont le style du thème Grimoire (glissière sombre bordée d'or, partie remplie dorée).

**Notions apprises**
- **Changer le type d'un fichier sans changer son chemin** : `parchemin_explosif.tres` était une
  `SpecialeArme` (une attaque + une recharge) ; il devient une simple `Attaque`. On garde le même chemin et
  le même UID : le combo est sauvegardé par chemin de fichier, et l'arme (`jet.tres`) y fait déjà référence.
- **Les « réglages de couleurs » d'un Environment** (`adjustment_brightness`, `adjustment_contrast`) : Godot
  les applique à toute l'image 3D, après le calcul de la lumière, presque sans coût. Les menus (dessinés
  par-dessus) ne changent pas.
- **Étendre un nœud de Godot avec un script** : `EnvironnementReglable extends WorldEnvironment` garde tout ce
  que fait un WorldEnvironment et ajoute notre réglage. On a seulement mis ce script sur le nœud
  « Environnement » du hub, de la partie et du bac à sable.
- **Régler une copie** : si on modifiait l'Environment de la scène, il resterait modifié en mémoire et serait
  assombri encore une fois à chaque retour au hub. On travaille donc sur une copie (`duplicate()`).
- **Repérer un changement** : la partie remplace l'Environment à chaque nouveau monde. Chaque image,
  `_process` compare l'Environment actuel avec celui qu'on a réglé ; s'ils sont différents, on règle le nouveau.
- **Ne pas écrire le fichier à chaque petit pas** : en faisant glisser un curseur, la valeur change des dizaines
  de fois. L'autoload Options attend 0,5 s (un minuteur qui marche même en pause) avant de sauvegarder.

**Comment tester (éditeur Godot)**
1. **Fermer Godot**, faire le Pull dans GitHub Desktop, puis rouvrir le projet (nouvelle classe :
   `EnvironnementReglable`).
2. Lancer le jeu (F5). Ouvrir le **menu Pause** (Échap), onglet **Options** : sous « Images par seconde »,
   la section **Image** montre Luminosité 100 % et Contraste 100 %.
3. Faire glisser **Luminosité** vers la gauche : le hub derrière le menu s'assombrit, le pourcentage baisse.
   Même chose avec **Contraste** : les couleurs deviennent plus grises.
4. Fermer le menu, entrer dans une partie : l'image reste réglée (dans chaque monde). Quitter le jeu et le
   relancer : les réglages sont gardés.
5. Appuyer sur **Par défaut** : les deux curseurs reviennent à 100 % et l'image redevient normale.
6. **Maître d'armes**, arme de jet : il n'y a plus que deux spéciales (Piège à kunai, Substitution). Dans les
   coups, **Parchemin explosif** (« Débloqué à 350 utilisations ») et **Danse des ombres** (450).
7. Pour les essayer tout de suite : dans le panneau FileSystem, double-cliquer `donnees/armes/jet.tres` ;
   dans l'Inspecteur, ouvrir **Coups**, puis « Parchemin explosif » et « Danse des ombres », et mettre
   **Utilisations Requises** à 0. Chez le maître d'armes, les mettre dans le combo, puis frapper en salle
   d'essai : le 📜 parchemin se colle et explose 2 s après (26 dégâts), la 🌑 Danse traverse les ennemis
   (16 dégâts par kunai). **Après l'essai**, remettre 350 et 450 (ou, dans GitHub Desktop, clic droit sur
   `jet.tres` → « Discard changes »).
8. Le **panneau en bois** du hub montre la mise à jour n° 35.

## Étape 246 : la Substitution se recharge en 15 s

**Ce qu'on a fait** (demande du 08/12/2026)
- La recharge de la 💨 Substitution (spéciale de l'arme de jet) passe de 10 s à **15 s** (réglage
  « Recharge » du fichier `donnees/armes/jet/substitution.tres`). Lexique et mise à jour n° 36 à jour.

**Notions apprises**
- **Régler sans toucher au code** : la recharge d'une spéciale est une donnée de sa fiche (`SpecialeArme`).
  Changer un nombre dans le fichier suffit ; le maître d'armes et le bouton Spéciale lisent cette valeur.

**Comment tester (éditeur Godot)**
1. Faire le Pull dans GitHub Desktop (pas besoin de fermer Godot : aucune nouvelle classe).
2. **Maître d'armes**, arme de jet : la carte de la Substitution indique une recharge de **15 s**.
3. En salle d'essai, lancer la Substitution : le bouton Spéciale redevient prêt 15 s plus tard (et non 10 s).
4. Le **panneau en bois** du hub montre la mise à jour n° 36.

## Étape 247 : Shuriken géant et Surcharge, arme de jet rééquilibrée, monstres plus forts, Buddy plus malin

**Ce qu'on a fait** (demande du 08/12/2026, 8 points)
- **Bug** : pendant la Surcharge, le **Shuriken géant** ne partait pas. La Surcharge rend les projectiles 2 fois
  plus gros ; sa sphère de collision (0,75 m de rayon → 1,5 m), lancée à 1,1 m de haut, **touchait le sol** dès le
  départ. Or le projectile prenait tout `StaticBody3D` pour un mur : il disparaissait aussitôt. Le sol (nœud
  « Sol ») n'est plus un obstacle (`Projectile.est_un_obstacle()`).
- **Arme de jet** : dégâts des **coups du combo ÷ 2** (pas l'attaque chargée ni les spéciales) ; **Grues de papier
  à 7** dégâts et **2,4 fois plus grandes** (l'animation du pliage remettait leur taille à 1).
- **Coup à plusieurs projectiles** : un ennemi touché par plusieurs projectiles du même lancer prend tous les
  dégâts, mais ne reçoit **qu'une fois** les effets (statuts, cumuls, objets, compteurs).
- **Monstres** : +4 % de dégâts par salle, puis la hausse accélère après 13 salles (× 2,2 après 20 salles,
  × 5,8 après 40), comme la courbe d'expérience.
- **Buddy** : il grandit en évoluant (un peu plus petit que le héros) ; **prudent** sous 35 % de vie (il s'écarte
  des ennemis qui vont frapper, recule après son combo, achève les blessés) ; **saute de joie** à la fin de
  chaque salle (« Youpi ! »). Salle d'essai : nouveau bouton **Finir la salle**.

**Notions apprises**
- **Formes de collision et échelle** : agrandir un nœud (`scale`) agrandit aussi sa forme de collision ; un objet
  agrandi peut donc toucher des choses qu'il ne touchait pas (ici le sol).
- **Une donnée partagée** : un même dictionnaire (`lancer`) donné à plusieurs projectiles est le MÊME objet pour
  tous ; ce que l'un y écrit (« j'ai touché cet ennemi »), les autres le lisent.
- **Courbe qui accélère** : `pow(1.03, n)` multiplie n fois par 1,03 : +3 % qui se cumulent (intérêts composés).
- **Hystérésis** : deux seuils différents (35 % pour devenir prudent, 55 % pour redevenir hardi), pour que Buddy
  ne change pas d'avis à chaque petit coup.
- **Découper un script trop long** : la prudence et la fête de Buddy sont dans deux petits scripts à part
  (`RefCounted` : de simples objets de données), car `buddy.gd` approchait les 1000 lignes.

**Comment tester (éditeur Godot)**
1. **Fermer Godot** avant le Pull dans GitHub Desktop (deux nouvelles classes : `PrudenceBuddy`, `FeteBuddy`),
   puis le rouvrir.
2. **Shuriken géant** : chez le maître d'armes, prendre l'arme de jet ; entrer dans la **salle d'essai** ; dans le
   menu des outils, se donner la **Surcharge** et faire apparaître un ennemi. Lancer la Surcharge, puis faire le
   combo : au 3e coup, un **très gros** shuriken part, traverse l'ennemi et le blesse.
3. **Dégâts** : chez le maître d'armes, les cartes des coups montrent « 2 × 4 dégâts » (Deux shurikens),
   « 3 × 3 dégâts » (Trois kunai), « 12 dégâts » (Shuriken géant) ; les Grues « 3 × 7 dégâts ».
   Pour voir les grues : dans `donnees/armes/jet.tres`, Inspecteur → **Coups** → « Grues de papier » →
   **Utilisations Requises** à 0, les mettre dans le combo et frapper : de grandes grues blanches chassent les
   ennemis. **Après l'essai**, remettre 150 (ou « Discard changes » dans GitHub Desktop).
4. **Un seul effet par ennemi** : en salle d'essai, se donner une carte de **feu** pour le combo, se coller à un
   ennemi et lancer **Trois kunai** : même si les 3 kunai le touchent, il ne prend **qu'une** Brûlure par lancer
   (3 chiffres de dégâts, 1 cumul).
5. **Monstres** : chez **Zango**, le bestiaire d'un monde dit maintenant « +4 % par salle traversée, puis de plus
   en plus vite après 13 salles ». En partie, les coups font mal plus vite au fil des salles.
6. **Buddy** : en salle d'essai, se donner la carte **Buddy !**, puis une évolution (ex. **Buddy Vigueur**) : il
   grandit d'un coup jusqu'à presque ta taille, barre de vie au-dessus de sa tête. Faire apparaître plusieurs
   ennemis et le laisser se faire taper : sous 35 % de vie, « **Prudence !** » s'affiche ; il recule quand un
   ennemi prépare son coup, puis revient frapper. Enfin, bouton **Finir la salle** du menu des outils, puis fermer
   le menu : Buddy se tourne vers toi et **saute deux fois de joie** (« Youpi ! »). En partie, il le fait à la fin
   de chaque salle.
7. Le **panneau en bois** du hub montre la mise à jour n° 37.

## Étape 248 : cérémonie des meilleurs (coop), ennemis d'élite, spéciales à tout moment, Plasma −1/3

**Ce qu'on a fait** (demande du 09/12/2026, 14 points ; 4 choix posés à Noé, réponses : les options conseillées)
- **Cérémonie des meilleurs** (coop) : après l'écran de fin d'une partie à plusieurs, le bouton « **La cérémonie !** »
  lance 10 s de remise des prix : 💚 soutien (PV soignés + 20 points par bonus donné), 🩹 sauveteur (alliés
  relevés), 💀 chasseur (ennemis vaincus), puis le ⭐ **MVP** (le plus de dégâts) : son héros monte sur un podium en
  tournant, sous trois projecteurs, avec des confettis, et fête sa victoire. Bouton « Passer ».
- **Fouet de l'Osa** : en coop, il soigne et renforce aussi les coéquipiers à moins de 10 m (sinon, le prix du
  soutien n'aurait presque rien à compter).
- **Ennemis d'élite** (« trop d'ennemis à partir du monde 3 ») : dès la Crypte, 3 ennemis ajoutés par la
  difficulté deviennent UN élite (plus grand, doré, anneau d'or) : PV × 3, coups +30 %, expérience et or × 3.
- **Spéciales** : elles partent à tout moment dès qu'elles sont prêtes (combo, attaque chargée, geste d'un sort),
  sauf pendant une roulade.
- **Arme de jet** : le kunai explosif (attaque chargée) profite de l'aide à la visée ; la Substitution ne rend plus
  invisible ; la Danse des ombres tourne le héros vers sa cible avant ET après la ruée.
- **Textes** : cartes « Estoc de ... » → « Spéciale de ... », « Tourbillon de ... » → « Attaque chargée de ... ».
- **Plasma** : rayon 133 dégâts (au lieu de 200), 178 sur un boss (au lieu de 400).
- **Bug** : des traces de feu au sol restaient d'une salle à l'autre (elles appartenaient à la partie, pas à la
  salle) : elles sont maintenant effacées à chaque changement de salle.
- **Loup-garou** : une fois énervé, il enchaîne course + ruée 1 à 3 fois de suite.
- Salle d'essai : boutons « **Élite : oui/non** » et « **Cérémonie (essai)** ».

**Notions apprises**
- **SubViewport** : une « fenêtre » qui dessine sa propre scène 3D (ici avec son PROPRE monde, `own_world_3d`) ;
  un `SubViewportContainer` l'affiche comme un élément d'interface. La cérémonie a ainsi son podium, sa caméra
  et ses lumières, sans rien voir de la salle derrière.
- **Message réseau d'un joueur à un autre** : `rpc_id(numero, ...)` envoie un message à UN joueur ; le serveur le
  fait passer (relais), et `get_remote_sender_id()` dit qui l'a envoyé (ici : « merci, ton Fouet m'a soigné de
  37 PV » revient vers celui qui l'a lancé, qui compte ses points de soutien).
- **Données de jeu en « dictionnaire »** : le bilan de chaque joueur est un `Dictionary` (« pseudo », « dégâts »...),
  facile à envoyer par le réseau et à comparer.
- **Un nœud qui appartient à qui ?** Les traces de feu étaient ajoutées à la partie (qui dure toute la run) et pas
  à la salle (remplacée à chaque porte) : il fallait donc les effacer nous-mêmes, comme les pièges et les orbes.
- **Égalité** : pour trouver « le meilleur », on garde la liste de TOUS ceux qui ont le record.

**Comment tester (éditeur Godot)**
1. **Fermer Godot** avant le Pull dans GitHub Desktop (nouvelles classes : `Elite`, `BilanCoop`, `Ceremonie`),
   puis le rouvrir.
2. **Cérémonie** : entrer dans la **salle d'essai**, ouvrir le menu des outils, bouton **Cérémonie (essai)** (dans
   « Joueur »). On doit voir : le titre « 🏆 Cérémonie des meilleurs », puis l'un après l'autre « Le plus grand
   soutien : Léa », « Le sauveteur : Tom », « Le chasseur : Léa » ; vers 4,5 s, « ⭐ MVP de la partie : Toi » :
   les projecteurs s'allument, ton héros (avec ta tenue et ton arme) sort du podium en tournant, les confettis
   jaillissent, il fait un geste de joie. Vers 9 s l'écran s'assombrit, puis retour au hub. Recommencer et appuyer
   sur **Passer** : retour au hub tout de suite. Essayer aussi avec la fenêtre en largeur et en hauteur.
3. **Élites** : menu des outils, **Élite : non** → il passe à « oui » ; faire apparaître un ennemi : il est plus
   grand, brille en doré, avec un anneau d'or à ses pieds, et a 3 fois plus de vie. En partie, c'est à partir de
   la Crypte (3e monde), quand la difficulté ajoute 3 ennemis ou plus à une vague.
4. **Spéciales** : en salle d'essai, faire le combo et appuyer sur la spéciale au milieu d'un coup : elle part
   aussitôt (avant, il fallait attendre que le coup ait frappé). Pendant une roulade : elle ne part pas.
5. **Substitution** (arme de jet) : lancer la Substitution, se faire frapper : la bûche explose, tu réapparais
   derrière l'ennemi, tourné vers lui, et les ennemis te visent tout de suite (plus de silhouette pâle).
6. **Danse des ombres** : mettre le coup dans le combo (dans `donnees/armes/jet.tres`, Utilisations Requises à 0
   pour l'essai, puis remettre 450) : le héros se tourne vers l'ennemi, fonce à travers lui, puis se retourne
   vers lui.
7. **Cartes** : menu des outils, onglet des éléments : les cartes « Spéciale de feu », « Attaque chargée de
   foudre »... (plus de « Estoc » ni de « Tourbillon »).
8. **Plasma** : se donner Feu 7 + Foudre 7 puis le **Blaster** : la carte dit « 133 dégâts (178 sur un boss) ».
9. **Loup-garou** : en salle d'essai, faire apparaître le loup-garou et le descendre sous la moitié de sa vie : il
   tourne autour de la salle puis bondit, et parfois recommence tout de suite (jusqu'à 3 fois).
10. **Traces de feu** : en partie, avec l'attaque chargée de feu (ou le rayon du Plasma), laisser du feu au sol
    et passer une porte juste après : dans la salle suivante, plus aucune trace.
11. **Kunai explosif visé** : sur le téléphone (version web), arme de jet, sans diriger le héros, maintenir puis
    lâcher l'attaque : le kunai part vers l'ennemi le plus proche.
12. **Coop** (2 téléphones) : le Fouet de l'Osa de l'un soigne l'autre s'il est à moins de 10 m (« +N PV » vert) ;
    à la fin de la partie, le bouton dit « La cérémonie ! ».
13. Le **panneau en bois** du hub montre la mise à jour n° 38.

## Étape 249 : l'antichambre (Para et Doxe), barre de vie des boss, carrés des statuts, Buddy géant, moins de ralentissements

**Ce qu'on a fait** (demande du 10/12/2026, 14 points ; 3 choix posés à Noé : Doxe montre 2 objets à 400 💎 Essence ;
ralentissements dans les salles pleines, les effets et sorts, les changements de lieu et derrière la statue du hub ;
barre des boss en haut de l'écran)
- **L'antichambre** : après le portail du hub, une salle sans ennemis (elle ne compte pas dans les salles du monde),
  avec **Para** (héraut en bleu nuit et argent : il présentera bientôt les nouveaux boss) et **Doxe** (marchand en
  bleu Essence : 2 objets débloqués au choix, UN seul acheté, 400 💎, tout de suite dans le sac). Une seule porte,
  « Vers le donjon ».
- **Barre de vie des boss** (boss de monde et M le Maudit) en haut de l'écran : nom, vie avec la traînée des dégâts,
  pourcentage ; rouge vif et battante en colère.
- **Bonus et malus du héros** : petits carrés de couleur sous la ligne des images par seconde (1re ligne : bonus,
  2e : malus), qui se vident avec le temps, clignotent à la fin et montrent leurs cumuls. Plus de textes au-dessus du
  héros.
- **Après une montée de niveau** : 0,5 s sans dégâts une fois l'amélioration choisie.
- **Fureur** : 3 cumuls au plus pour le héros (10 pour le loup-garou et Buddy).
- **Buddy niveau 3** (niveau neutre 21) : géant (1,5 fois le héros) et une aura selon son évolution ; son 3e coup
  (l'Écrasement) venait déjà avec ce niveau.
- **Parieur** : pendant le combat des mini-boss, les personnages de la salle disparaissent dans un nuage, puis
  reviennent.
- **Ninja de l'ombre** : il court penché en avant, les bras tendus vers l'arrière.
- **Plasma** ÷ 2 (66,5 dégâts, 89 sur un boss). **Estoc** : 49,5 dégâts, portée 3 m.
- **Ralentissements** : statue du hub (matériaux transparents préparés à l'avance), écran « Chargement… » pendant la
  construction du hub et de la partie, ombres du soleil en une seule passe (au lieu de 4), éclairs et cercles
  d'apparition qui partagent leurs formes, 24 chiffres de dégâts au plus, textes des statuts des ennemis mis à jour
  seulement quand ils changent, ennemis qui ne renvoient plus leurs couleurs à la carte graphique à chaque image.

**Notions apprises**
- **Modificateur de squelette** (`SkeletonModifier3D`) : un nœud placé sous le squelette, qui passe JUSTE APRÈS
  l'animation, à chaque image, et peut changer la pose des os. Sa force (`influence`, de 0 à 1) mélange sa pose avec
  celle de l'animation : on s'en sert pour un fondu doux entre la course normale et la course « bras en arrière ».
- **Repère d'un os** : un os est toujours posé par rapport à son parent. Pour le tourner « dans le monde », on calcule
  l'orientation voulue, puis on la ramène dans le repère du parent (`parent.inverse() * voulue`).
- **Pourquoi un jeu se fige** : la carte graphique a besoin d'un petit programme (shader) par sorte de matériau ; en
  changer un réglage comme la transparence en fabrique un nouveau. Mieux vaut préparer les deux versions à l'avance
  et les échanger.
- **Partager une forme** : 100 éclairs peuvent utiliser la MÊME boîte de 1 m, chacun étirée à sa taille (`scale`) et
  avec son propre matériau (`material_override`), au lieu de fabriquer 100 formes.
- **Ombres en « morceaux »** : le soleil découpe la vue en 4 parties pour ses ombres (4 dessins de chaque objet) ; avec
  notre caméra fixe et proche, une seule partie suffit.
- **Monnaie qu'on dépense** : `Progression.ajouter_essence(-400)` retire de l'Essence (jamais sous 0), puis on
  sauvegarde.

**Comment tester (éditeur Godot)**
1. **Fermer Godot** avant le Pull dans GitHub Desktop (nouvelles classes : `AuraBuddy`, `BarreBoss`,
   `StatutsHeros`, `CourseBrasEnArriere`, `PersonnageAntichambre`), puis le rouvrir. Deux nouvelles images
   (`mage_para_texture.png`, `voleur_doxe_texture.png`) ont leur `.import` déjà écrit : si Godot en modifie un,
   committer le changement.
2. **Antichambre** : depuis le hub, prendre le portail de la partie : on arrive dans « L'antichambre, avant Ruines »,
   sans ennemis, avec Para (à gauche) et Doxe (à droite). Parler à Para (E ou B) : il annonce de nouveaux boss.
   Parler à Doxe : 2 objets avec leur effet et leur prix (400 💎). Sans assez d'Essence : « Il te manque N 💎 ». Avec
   assez : l'objet choisi est dans le sac (Pause > Objets), l'Essence baisse de 400, Doxe devient « Doxe (vendu) ».
   La porte « Vers le donjon » mène à la salle 1 / 8 des Ruines.
3. **Barre des boss** : salle d'essai, faire apparaître un boss : sa barre apparaît en haut (nom, vie, %). Le
   descendre sous 50 % : elle devient rouge vif et bat. En partie : au boss de chaque monde et contre M le Maudit.
4. **Carrés des statuts** : salle d'essai, se donner un sort qui pose un bonus (Fouet de l'Osa, Surcharge) : un
   carré de sa couleur apparaît sous les images par seconde, se vide, clignote, disparaît. Se faire brûler par un
   ennemi de feu : un carré sur la 2e ligne.
5. **Protection** : salle d'essai, menu des outils, « Gagner un niveau », choisir : pendant 0,5 s, les coups ne font
   rien (le héros a un léger voile).
6. **Fureur** : avec l'Éclat de rage, les cumuls de Fureur s'arrêtent à 3 (carré « 3 »).
7. **Buddy** : se donner Buddy puis monter le niveau neutre jusqu'à 21 (cartes neutres) : il devient plus grand que
   le héros, avec une aura (dorée sans évolution ; flammes, bulles, vent ou arcanes s'il a évolué au niveau 14).
8. **Parieur** : en partie, perdre au pierre-feuille-ciseaux : le Parieur disparaît dans un nuage pendant le combat
   des mini-boss, puis revient.
9. **Ninja de l'ombre** : chez Zango, Sapologie, prendre la tenue ; courir dans le hub : buste penché, bras tendus
   vers l'arrière ; en marchant, attaquant ou roulant, les bras reprennent leurs gestes habituels.
10. **Plasma / Estoc** : carte Blaster « 66,5 dégâts (89 sur un boss) » ; l'Estoc va plus loin (3 m) et frappe plus
    fort.
11. **Ralentissements** : passer derrière la statue du hub (plus d'arrêt) ; prendre le portail : écran
    « Chargement… » au lieu d'une image figée ; dans une salle pleine avec des éclairs, comparer le compteur
    d'images par seconde.
12. Le **panneau en bois** du hub montre la mise à jour n° 39.

## Étape 250 : la fausse barre de chargement, la place des barres en haut de l'écran, une antichambre plus petite

**Ce qu'on a fait**
- La « grosse barre de chargement » qu'on voyait au lancement du jeu et au début d'une partie était en fait la
  **barre de vie des boss** (étape 249) : elle commençait PLEINE alors qu'il n'y avait pas de boss, s'affichait, puis
  se vidait toute seule. Elle commence maintenant VIDE et ne se montre qu'avec un vrai boss.
- La barre des boss est **plus haute** : sur téléphone (écran étroit), juste sous la plaque du héros ; sur grand
  écran, toujours tout en haut, un peu décalée vers la droite pour laisser la place aux carrés des statuts.
- Les **carrés des bonus et malus** sont **à droite de la barre de vie** du héros (1re ligne les bonus, 2e les malus).
  S'il y en a trop, une ligne de plus se forme en dessous, sans passer sous le bouton Pause ni sous la barre des boss.
- **L'antichambre** a son propre petit plan : 12 m sur 10 (au lieu de l'arène de 18 sur 18), ajouté au générateur de
  plans `outils/salles/generer_plans.py`.

**Notions apprises**
- **Une valeur de départ compte** : `var _part_vie: float = 1.0` suffisait à faire croire au script qu'il y avait une
  barre à montrer. Quand on écrit une interface qui « apparaît quand il se passe quelque chose », il faut vérifier
  ce qu'elle fait au tout premier instant, quand rien ne s'est encore passé.
- **Placer en code plutôt qu'avec des ancres** : la barre et les carrés se placent dans `_se_placer()`, appelée à
  chaque changement d'écran (`Ecran.disposition_changee`, en différé avec `CONNECT_DEFERRED` pour que la nouvelle
  taille soit connue). Les carrés se règlent sur la plaque du héros (constantes `GAUCHE`, `HAUT`).
- **Générer un plan de salle** : on décrit le sol, les obstacles et les repères dans le script Python ; il calcule les
  murs et écrit la scène `.tscn` (en gardant les UID des plans qui existent déjà).

**Comment tester (éditeur Godot)**
1. Lancer le jeu (F5) : plus de barre qui apparaît puis se vide au hub. Prendre le portail : pas de barre non plus.
2. **Antichambre** : elle est nettement plus petite ; Para et Doxe au milieu, la porte « Vers le donjon » juste derrière.
3. **Carrés** : dans la salle d'essai, lancer la Surcharge ou le Fouet de l'Osa : le carré apparaît juste à droite de la
   barre de vie (1re ligne) ; se faire brûler : un carré sur la 2e ligne.
4. **Barre des boss** : dans la salle d'essai, faire apparaître un boss : sur grand écran, la barre est en haut, à droite
   des carrés ; en fenêtre étroite (rétrécir la fenêtre en largeur), elle est juste sous la plaque du héros.
5. Le **panneau en bois** du hub montre la mise à jour n° 40.

## Étape 251 : deux boss par monde, et l'Écho des Ruines (10/12/2026)

**Ce qu'on a fait**
- **Deux boss par monde** : la salle du boss tire son boss au hasard dans sa liste d'ennemis (comme une salle normale
  tire ses ennemis). La porte n'en dit plus le nom : « Le boss — Qui garde la sortie ? ».
- **L'Écho des Ruines**, le second boss des Ruines : un mage de pierre qui combat de loin. Son **écho** rejoue chacune
  de ses attaques 1,5 s plus tard au même endroit. Il lève des **dalles** en ligne, lance un **disque qui ricoche**
  sur les murs, et pose des **statues** (3 coups chacune) d'où partent aussi ses attaques.
- **Synergies** : la foudre saute de statue en statue jusqu'à lui ; la Bourrasque lui renvoie son disque.
- **Essai automatique des boss** : sur GitHub, chaque boss est posé quelques secondes dans une vraie salle, ses
  attaques prêtes, puis énervé : une erreur dans son script apparaît dans le journal (lignes « VERIF boss »).
- **Coop** : une frappe au sol (dalle, météore...) est recopiée sur les téléphones avec SA classe exacte
  (`Reseau._nouvelle_frappe`) : les dalles y sont de vraies dalles, pas un simple disque.

**Notions apprises**
- **Un « écho » = une liste de choses à refaire plus tard** : à chaque attaque, on note `{temps, sorte, départ,
  direction}` dans un tableau ; à chaque pas de physique, on retire du temps à chacune, et celles arrivées à 0 sont
  rejouées puis retirées (on parcourt le tableau à l'envers pour pouvoir retirer sans se tromper d'indice).
- **Faire rebondir un objet** : un « rayon de test » (`intersect_ray`) regarde s'il va toucher un mur pendant ce
  pas ; s'il en touche un, `direction.bounce(normale)` donne la nouvelle direction, comme une balle (la normale = la
  direction perpendiculaire au mur).
- **Compter les coups au lieu des dégâts** : la statue multiplie chaque coup par `1 / dégâts` : il ne lui retire
  donc qu'un point, et elle a 3 points de vie.
- **Une classe recréée depuis son chemin** : `load(chemin).new()` fabrique un objet du même script ; c'est ainsi que
  la coop recopie n'importe quelle frappe au sol sans devoir les connaître toutes.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull** (nouvelles classes : `EchoRuines`, `StatueEcho`, `DalleLevee`, `DisqueRicochet`), puis
   le rouvrir. Il importera la nouvelle texture `mage_pierre_texture.png` : committer le `.import` s'il change.
2. Salle d'essai (bouton du hub, ou `Jeu.aller_au_bac_a_sable()`) : menu des outils > « Echo ruines ». Il apparaît,
   recule si tu t'approches, puis lance ses dalles (cercles gris en ligne vers toi, puis dalles de pierre) ; 1,5 s
   après, les mêmes dalles en bleu pâle au même endroit (une silhouette bleue y attend).
3. Son disque : il rebondit 3 fois sur les murs. Avec la Bourrasque (sort de vent), lance-la quand le disque arrive :
   « Renvoyé ! », il repart vers l'Écho et le frappe fort.
4. Ses statues (3, autour de lui) : chacune se brise en 3 coups. Tant qu'il en reste, ses dalles partent aussi d'elles.
   Avec une arme de foudre : frappe une statue, un éclair saute vers les autres et vers lui.
5. Enlève-lui la moitié de sa vie : « L'Écho des Ruines s'énerve ! », « Double écho ! » (deux échos par attaque) ;
   frappe-le très vite : « Caché ! », il prend la place d'une statue.
6. Une partie : à la fin des Ruines, la porte dit « Le boss — Qui garde la sortie ? » ; c'est l'un ou l'autre des deux
   boss (plusieurs parties pour voir les deux).
7. Le **panneau en bois** du hub montre la mise à jour n° 41.

## Étape 252 : la Dame aux Cierges, second boss de la Crypte (10/12/2026)

**Ce qu'on a fait**
- **La Dame aux Cierges** : quand elle arrive, la salle s'assombrit. Six grands cierges font des cercles de lumière
  au sol ; dans le noir, le héros reçoit le malus **Ténèbres** (des dégâts tant qu'il y reste).
- Ses attaques : **Souffle glacé** (il éteint les cierges), **Pluie de cire** (des flaques qui collent aux pieds),
  **Danse des flammes** (elle file de cierge en cierge en flamme, avec une traînée de feu), **Coup de chandelier**.
- **Énervée** : tous les cierges s'éteignent ; il ne reste que sa lueur autour d'elle.
- **Synergies** : le feu rallume un cierge ; l'eau éteint sa cire et ses flammes, et la sonne si elle danse.
- **Coop** : un boss peut maintenant envoyer aux téléphones un petit nombre qui résume son état (`etat_special()` /
  `recevoir_etat_special()`) : ici, quels cierges sont allumés.

**Notions apprises**
- **Assombrir une scène** : la lumière d'une scène 3D vient du soleil (`DirectionalLight3D.light_energy`) et de
  l'environnement (`Environment.ambient_light_energy`). On les baisse avec un `Tween`, après avoir noté leur valeur
  d'avant (`set_meta`) pour pouvoir la remettre.
- **Une lumière ponctuelle** (`OmniLight3D`) éclaire autour d'elle, comme une bougie (`omni_range` = sa portée).
- **Ranger plusieurs vrai/faux dans un seul nombre** (« bits ») : le cierge n° 3 allumé = le bit 3 vaut 1
  (`code |= 1 << 3`) ; pour le relire : `(code & (1 << 3)) != 0`. Pratique pour envoyer beaucoup d'informations en
  une seule valeur sur le réseau.
- **Écouter un signal** : `statuts.statut_applique.connect(...)` : la Dame est prévenue chaque fois qu'un statut lui
  est posé (une Brûlure = un coup de feu, Mouillé = de l'eau).
- **Passer à travers quelqu'un** : `add_collision_exception_with(corps)` fait que deux corps ne se bloquent plus
  (pendant la danse), `remove_collision_exception_with()` remet tout comme avant.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull** (nouvelles classes : `DameCierges`, `CiergeDame`, `CireAuSol`, `ObscuriteSalle`),
   puis le rouvrir. Il importera la nouvelle texture `mage_cierges_texture.png` : committer le `.import` s'il change.
2. Salle d'essai : menu des outils > « Dame cierges ». La salle devient sombre, six cierges s'allument en cercle.
   Sors des cercles : un carré violet « Ténèbres » apparaît à droite de ta barre de vie, et tu perds de la vie.
3. Approche-toi : son Souffle glacé (cône bleu) éteint les cierges devant elle (petite fumée).
4. Pluie de cire : des cercles pâles au sol, des gouttes tombent du plafond ; marche dans une flaque : tu es ralenti
   (carré « Cire collante »).
5. Danse des flammes : elle disparaît dans une grande flamme, file de cierge en cierge (ils se rallument) en laissant
   une traînée de feu (Brûlures si tu marches dedans).
6. Avec un coup de feu (Tourbillon de feu...) : « Rallumé ! » sur un cierge éteint. Avec de l'eau pendant sa danse :
   « Éteinte ! », elle est sonnée et ses flammes disparaissent en vapeur.
7. Enlève-lui la moitié de sa vie : tous les cierges s'éteignent, un cercle bleu pâle l'entoure : c'est la seule
   lumière. À sa mort, la lumière revient.
8. Une partie : à la fin de la Crypte, c'est le Vampire OU la Dame (plusieurs parties pour voir les deux). Le panneau
   du hub montre la mise à jour n° 42.

## Étape 253 : la Valseuse de givre, second boss du Glacier (10/12/2026)

**Ce qu'on a fait**
- **La Valseuse de givre** : une patineuse de glace, qui alterne au hasard avec le Loup-garou à la fin du Glacier.
- Ses attaques : **Arabesque** (elle patine un grand 8 et laisse des murs de glace), **Verglas** (des plaques où
  l'on glisse), **Pluie de stalactites**, **Galerie des glaces** (des miroirs où rebondissent ses éclats ; chaque
  miroir brisé la fait tomber), **Pirouette** de près.
- **Énervée** : le **blizzard** souffle et pousse le héros (une flèche annonce d'où vient le vent).
- **Synergies** : le feu fait fondre sa glace autour du héros ; le vent la fait tomber quand elle patine.
- Nouveau réglage des statuts : **l'adhérence** (`Statut.adherence`). En dessous de 1, le héros glisse : il met du
  temps à démarrer et à s'arrêter. Le malus **Verglas** l'utilise ; un futur sol glissant pourra le réutiliser.

**Notions apprises**
- **L'inertie (glisser)** : au lieu de donner tout de suite au héros la vitesse voulue, on la fait approcher peu à
  peu avec `move_toward(voulue, pas)` : `pas` = accélération × délai d'une image. Plus `pas` est petit, plus on
  glisse.
- **Un chemin en forme de 8** (une « lemniscate ») : `x = A × sin(t)` et `z = B × sin(2t)`. Quand `t` va de 0 à
  2π (`TAU`), le point dessine un 8 complet. Pour avancer à vitesse constante, on avance `t` d'un pas = distance /
  longueur de la dérivée.
- **Créer un mur en code** : un `StaticBody3D` avec une `CollisionShape3D` (une `BoxShape3D`) bloque les corps.
  `add_collision_exception_with()` laisse passer un corps précis (la Valseuse traverse ses propres murs).
- **Un projectile qui rebondit** : il vise d'abord un miroir ; arrivé tout près, il change de direction vers le
  héros le plus proche et remet sa distance parcourue à 0.
- **Ranger plusieurs informations dans un nombre (bits)** : la phase du blizzard (2 bits), sa direction (2 bits) et
  « elle patine » (1 bit) partent en un seul nombre vers les téléphones.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull** (nouvelles classes : `ValseuseGivre`, `MurGlace`, `PlaqueVerglas`,
   `StalactiteGivre`, `BlizzardValseuse`, `MiroirGivre`, `EclatGivre`), puis le rouvrir. Il importera la nouvelle
   texture `voleur_givre_texture.png` : committer le `.import` s'il change.
2. Salle d'essai : menu des outils > « Valseuse Givre ». Une patineuse blanche et bleue arrive.
3. Arabesque : elle file au centre puis patine en grand 8 ; des murs de glace se dressent derrière elle. Frappe un
   mur 3 fois : il se fend puis se brise.
4. Verglas : des cercles bleus au sol, puis des plaques de glace. Marche dessus : tu glisses (carré « Verglas » à
   droite de ta barre de vie), tu as du mal à t'arrêter.
5. Stalactites : des ombres au sol, un pic tremble au-dessus puis tombe.
6. Galerie des glaces : 3 miroirs sortent du sol ; ses éclats foncent vers un miroir, brillent, puis repartent vers
   toi. Brise un miroir (3 coups) : « Reflet brisé ! », elle tombe, sonnée.
7. Avec un coup de feu sur elle : « Fondu ! », les murs et le verglas près de toi fondent. Avec un coup de vent
   pendant son arabesque : « Déséquilibrée ! », elle tombe.
8. Enlève-lui la moitié de sa vie : « Le blizzard se lève ! ». Une flèche « Blizzard → » annonce le vent, puis la
   neige file et te pousse.
9. Une partie : à la fin du Glacier, c'est le Loup-garou OU la Valseuse (plusieurs parties pour voir les deux). Le
   panneau du hub montre la mise à jour n° 43.

## Étape 254 : le Serpent des braises, second boss du Volcan (11/12/2026)

**Ce qu'on a fait**
- **Le Serpent des braises** : un long serpent de roche et de lave, qui alterne au hasard avec le Roi des cendres à
  la fin du Volcan. Les quatre mondes ont maintenant chacun **deux boss**.
- Sa **tête** prend double dégâts ; son **corps** (10 anneaux) en prend moitié moins, et brûle au contact.
- Ses attaques : **Plongeon** (il nage sous la lave et jaillit sous le héros), **Anneau de feu** (il s'enroule autour
  du héros, puis l'intérieur s'embrase), **Crachats de magma** (des mares de lave), **Morsure** de près.
- **Énervé**, il **se divise** : l'arrière de son corps devient un **Serpenteau**.
- **Synergies** : l'**eau** durcit la lave (il se cogne s'il jaillit d'une mare durcie) ; la **foudre** court le
  long de tous ses anneaux.
- Les coups du joueur peuvent maintenant toucher des **effets au sol** (groupe `frappables_au_sol`) : les murs de
  glace de la Valseuse et les mares du Serpent.

**Notions apprises**
- **Un corps qui suit comme un train** : la tête note ses positions (une « trace ») ; chaque anneau est posé sur
  cette trace, à 1 m du précédent, en mesurant la distance LE LONG de la trace. Les anneaux passent donc exactement
  par où la tête est passée, même dans les virages.
- **Plonger sous le sol** : la tête ne s'enfonce pas vraiment (sa collision reste au sol) ; on note une trace SOUS le
  sol, et seuls son dessin et ses anneaux descendent. Un anneau plus bas que le sol est caché et ne peut être touché.
- **Les exceptions de collision** : `add_collision_exception_with(corps)` laisse deux corps se traverser (le héros
  et les anneaux, la tête et son propre corps).
- **Des fonctions `static`** partagées par deux classes (le boss et le Serpenteau) : `CorpsSerpent.accepter_coup()`,
  `faire_courir_la_foudre()`... écrites une seule fois.
- **Ranger plusieurs informations dans un nombre (bits)** : un anneau envoie aux téléphones « sous terre » (1 bit),
  « du Serpenteau » (1 bit) et sa taille (4 bits) en un seul nombre.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull** (nouvelles classes : `SerpentBraises`, `AnneauSerpent`, `CorpsSerpent`,
   `SerpenteauBraises`, `MareSerpent`), puis le rouvrir.
2. Salle d'essai : menu des outils > « Serpent Braises ». Une tête ronde à cornes arrive, suivie de 10 anneaux.
3. Frappe la tête : gros chiffres. Frappe le corps : chiffres plus petits. Marche dans le corps : tu brûles ; roule
   à travers : rien.
4. Plongeon : il pique du nez et disparaît dans une mare ; un cercle bouillonne sous toi : écarte-toi, il jaillit !
   Marche dans une mare de lave : Brûlures.
5. Anneau de feu : « Anneau de feu ! », il tourne autour de toi et le cercle se remplit : sors avant qu'il se
   referme (ou roule par-dessus son corps).
6. Crachats : il se dresse et crache 3 boules qui retombent en mares.
7. Avec un coup d'eau sur une mare : « Durcie ! », elle devient noire. S'il jaillit dessus : « Il se cogne ! », il est
   sonné. Avec un coup de foudre : un éclair court le long de ses anneaux, « Court-circuit ! ».
8. Enlève-lui la moitié de sa vie : « Il se divise ! », un Serpenteau part de l'arrière de son corps.
9. Une partie : à la fin du Volcan, c'est le Roi des cendres OU le Serpent (plusieurs parties pour voir les deux). Le
   panneau du hub montre la mise à jour n° 44.

## Étape 255 : réglages de Kirin, Vent arrière, Sangsue, Tempête de fuego et des boss (11/12/2026)

**Ce qu'on a fait**
- 🐉 **Kirin** en deux temps : le nuage se **charge** (pas de pluie ; un éclair toutes les 5 orbes), puis, **plein**,
  il **pleut** 35 s (50 s avec Kirin 2) en soignant et en foudroyant toutes les 5 s.
- 💨 **Vent arrière** : 1 cumul tous les 5 ennemis déplacés.
- 🩸 **Sangsue** : plus de soin quand une brûlure fait ses dégâts, ni quand une zone au sol pose un malus.
- 🌪 **Tempête de fuego** : −20 % de dégâts, et 10 s avant que le même ennemi puisse en refaire naître une.
- 🔥💨 **Vents ardents** : la 1re fois, la carte Tempête de fuego est proposée seule (Njord le faisait déjà avec
  Typhon mystique).
- **Boss de monde** : +20 % de vie.

**Notions apprises**
- **Un état de plus dans une « machine à états »** : le nuage avait PRET / FORMATION / DISSIPATION / ATTENTE ; on
  ajoute PLUIE. Chaque état dit ce que le nuage fait à chaque image (`match etat`), et on passe de l'un à l'autre à
  un moment précis (nuage plein → PLUIE ; temps écoulé → DISSIPATION).
- **Le reste d'une division (`%`)** : `orbes % 5 == 0` est vrai à 5, 10, 15... orbes : un éclair toutes les 5 orbes.
- **Une variable `static var`** partagée par toutes les zones : `ZoneElement.pose_en_cours` vaut vrai PENDANT qu'une
  zone pose son élément ; la Sangsue la lit pour savoir que le malus ne vient pas d'un coup.
- **Une « meta » avec une date** : l'ennemi note jusqu'à quand il ne peut plus déclencher la tempête
  (`set_meta` + `Time.get_ticks_msec()`, des millisecondes).
- **Surcharger une valeur dans une scène héritée** : `boss_ruines.tscn` hérite de `boss.tscn` (partagé par d'autres
  boss) ; on écrit sa vie dans SA scène plutôt que de changer la scène de base.

**Comment tester (éditeur Godot)**
1. Salle d'essai, menu des outils : prends **Kirin**. Fais tomber des orbes d'eau (coups d'eau) : le nuage grossit
   sans pleuvoir ; à 5, 10, 15... orbes, un éclair tombe sur l'ennemi le plus proche. À 35 : « Pluie de Kirin », il
   pleut, le nuage affiche les secondes qui restent (35), soin toutes les 2 s, gros éclair bleu toutes les 5 s.
   Avec Kirin 2 : 50 orbes, 50 s.
2. **Vent arrière** : repousse des ennemis : le carré « Vent arrière » n'apparaît qu'au 5e ennemi déplacé.
3. **Sangsue** (objet) : un coup de feu → +1 PV ; la brûlure qui tique ensuite ne soigne plus ; marcher les ennemis
   dans une zone de feu ne soigne pas.
4. **Tempête de fuego** : 10 Brûlures sur un ennemi puis un coup de vent : tornade. Remets-lui 10 Brûlures et frappe
   de vent tout de suite : pas de tornade (ses Brûlures restent) ; 10 s plus tard, ça marche.
5. Une partie avec Feu 7 + Vent 7 : en choisissant **Vents ardents** la 1re fois, une seule carte : Tempête de fuego.
6. Un boss de monde (menu des outils) : sa barre de vie est 20 % plus longue (ex. Roi des cendres 8 064 PV).
7. Le panneau du hub montre la mise à jour n° 45.

## Étape 256 : une cérémonie plus longue et pleine de suspense (11/12/2026)

**Ce qu'on a fait**
- La cérémonie des meilleurs dure **20 s** (au lieu de 10).
- **Suspense** : pour chaque prix, les pseudos **défilent** comme une machine à sous, de plus en plus lentement,
  puis le gagnant tombe et son chiffre monte. Avant le MVP : « **Et le MVP est...** », le titre bat comme un cœur, les
  **projecteurs cherchent** dans le noir puis se posent sur le podium ; à l'arrivée du héros, un éclair blanc et
  les confettis.
- La caméra recule : le héros du MVP est plus loin.
- Le bouton **« Passer »** est en haut à droite dès le début ; il ne ramène au hub que ce joueur.

**Notions apprises**
- **Une frise du temps** : tout est réglé par des moments (constantes en secondes) comparés au temps écoulé ; changer
  la mise en scène = changer ces chiffres.
- **Ralentir un défilement** : le temps entre deux pseudos va de 0,05 s à 0,32 s avec `lerpf(rapide, lent, avancée²)`
  (au carré : il ralentit surtout à la fin, comme une roue qui s'arrête).
- **`tween_method`** : une animation qui appelle une fonction avec un nombre qui change (le compteur qui monte de 0
  au score) ; `bind()` lui donne en plus l'étiquette à écrire.
- **Orienter une lumière vers un point** : `Basis.looking_at(direction, haut)` (avec un autre « haut » si la
  direction est presque verticale, sinon le calcul échoue).

**Comment tester (éditeur Godot)**
1. Salle d'essai, menu des outils : « Cérémonie (essai) ».
2. Trois prix arrivent l'un après l'autre : « ? », puis les noms défilent et ralentissent, puis le gagnant (le
   panneau saute, son chiffre monte).
3. « Et le MVP est... » : les points arrivent un à un, le titre bat ; les projecteurs se baladent sur le sol, puis
   se posent tous sur le podium. Le héros monte en tournant (plus petit qu'avant : la caméra a reculé) ; à son
   arrivée : son nom, un flash blanc, les confettis.
4. Le bouton « Passer » (en haut à droite) ramène au hub tout de suite. Sans le toucher, retour au hub après 20 s.
5. Le panneau du hub montre la mise à jour n° 46.

## Étape 257 : chercher la cause des plantages (11/12/2026)

**Ce qu'on a fait**
- La vérification automatique de GitHub **traverse les 4 mondes** comme en jouant (héros invincible) : l'entrée,
  3 salles et la salle du boss de chaque monde. À chaque salle, elle écrit une ligne « VERIF mémoire » : objets,
  nœuds, ressources, mémoire, ennemis, et les sortes de nœuds les plus nombreuses.
- Résultat : **pas de fuite**. Dans une salle vide, on retrouve ~520 nœuds et ~5 400 objets, du monde 1 au monde 4 ;
  la mémoire passe de 198 à 203 Mo (les modèles des nouveaux mondes), sans monter de salle en salle.
- Le compteur d'images (Pause > Options) a une **2e ligne** : nœuds, dessins par image, mémoire vidéo.
- Les lumières de la Dame aux Cierges suivent l'option « Lumières des torches ».

**Notions apprises**
- **Une fuite de mémoire** : des objets créés et jamais libérés. Elle se voit comme un nombre qui **monte sans jamais
  redescendre** quand on refait la même chose (ici : changer de salle).
- **`Performance.get_monitor()`** : les compteurs du moteur (objets, nœuds, ressources, mémoire, dessins par image,
  mémoire vidéo). La version publiée ne compte pas la mémoire (elle affiche 0).
- **Un nœud orphelin** : un nœud créé mais jamais ajouté à l'arbre (ni libéré) : il reste en mémoire pour rien.
  Ici : 0.
- **« draw call » (dessin)** : chaque objet visible demande au moins un dessin à la carte graphique ; sur téléphone,
  c'est souvent ce nombre qui fait ramer.

**Comment tester (éditeur Godot)**
1. Pause > Options : cocher « Images par seconde ». En haut à gauche : la ligne habituelle, puis « … nœuds · …
   dessins · … Mo vidéo ».
2. Changer plusieurs fois de salle : le nombre de nœuds monte pendant les combats puis redescend.
3. Sur le téléphone, si le jeu plante : refaire la partie avec le compteur affiché, et faire une capture d'écran
   peu avant (surtout pendant un boss).
4. Le panneau du hub montre la mise à jour n° 47.

## Étape 258 : jouer d'une seule main (11/12/2026)

**Ce qu'on a fait**
- Au doigt, un seul doigt fait tout, n'importe où sur l'écran : **glisser** pour marcher (le joystick apparaît sous
  le doigt), **toucher** pour attaquer, **rester appuyé** pour l'attaque chargée (on peut marcher pendant qu'elle se
  charge), **balayer** vite pour une roulade dans ce sens.
- Les boutons Attaque et Roulade disparaissent ; Spéciale et Sort restent, à droite.
- Une case « Contrôle à une main (tactile) » dans Pause > Options pour revenir aux anciens boutons.

**Notions apprises**
- **Reconnaître un geste** : on note où et quand le doigt se pose, puis on regarde ce qu'il fait. Il bouge peu et se
  lève vite : un toucher. Il ne bouge pas pendant 0,25 s : un appui long. Il bouge beaucoup : un glissement. Il bouge
  beaucoup ET se lève vite : un balayage.
- **Un appui bref** : le jeu lit ses commandes à chaque image de physique ; un appui fait puis relâché dans la même
  image serait invisible. On garde donc l'action appuyée 2 images de physique (`Engine.get_physics_frames()`).
- **Une classe à l'intérieur d'une autre** (`class Geste`) : une petite fiche par doigt posé.
- **`static var`** : une variable partagée par tout le jeu, qui garde sa valeur d'une scène à l'autre (l'aide en bas
  de l'écran ne revient pas après le premier geste).
- **Une case à cocher réutilisable** (`CaseOption`) : elle lit et écrit seule son réglage d'après son nom
  (`Options.get(nom)` / `set(nom, valeur)`), sans rien ajouter dans `hud.gd`.

**Comment tester (éditeur Godot)**
1. Le plus simple : sur le téléphone (version web). Lancer une partie : l'aide « Glisse : marcher • Touche :
   attaquer • Balaie : esquiver » est en bas de l'écran, jusqu'au premier geste.
2. Glisser le doigt : le joystick apparaît sous le doigt et le héros marche. Un toucher court : un coup du combo.
3. Rester appuyé sans bouger : l'attaque chargée se prépare ; glisser en gardant appuyé : le héros marche ; lâcher :
   l'attaque chargée part.
4. Glisser vite et lâcher aussitôt : une roulade dans ce sens.
5. Pause > Options : décocher « Contrôle à une main (tactile) » : les boutons Attaque et Roulade reviennent, avec le
   joystick à gauche.
6. Le panneau du hub montre la mise à jour n° 48.

## Étape 259 : des textes plus courts (11/12/2026)

**Ce qu'on a fait**
- L'annonce de la maison de monstres dit seulement « MAISON DE MONSTRES ! ».
- Les portes montrent le nom de la salle et, dessous, l'essentiel en quelques mots (rien pour un simple combat).
- Une cinquantaine de descriptions de cartes (plus de 150 caractères) réécrites en une ou deux phrases.
- Les messages des personnages (Loterie, marché noir, Doxe, Frère de sang, Voyageur) et ceux du menu Pause
  sont plus courts.

**Notions apprises**
- **Les textes sont des données** : presque tous les textes des cartes et des portes sont dans des fichiers `.tres`
  (champ `description`), pas dans le code. On peut donc les réécrire sans toucher au moindre script.
- **Un texte vide** : `if not texte.is_empty()` évite d'écrire une ligne vide sous le nom d'une porte.
- **Écrire pour un joueur** : l'effet d'abord, puis les chiffres qui comptent ; le détail des règles va dans le
  Lexique, où on a le temps de lire.

**Comment tester (éditeur Godot)**
1. Lancer une partie et finir la 1re salle : les portes montrent « Combat difficile / XP × 1,5 », « Combat doré /
   Or × 4 », « Salle au trésor / Un objet »... et « Combat » tout seul.
2. Bac à sable (salle d'essai) : prendre Buddy, Kirin ou Blaster dans le menu des outils, puis ouvrir Pause >
   Améliorations : leurs textes tiennent en deux phrases.
3. Dans une maison de monstres (rare), l'annonce rouge dit seulement « MAISON DE MONSTRES ! ».
4. Le panneau du hub montre la mise à jour n° 49.

## Étape 260 : les bonus importants au-dessus du héros (11/12/2026)

**Ce qu'on a fait**
- Substitution, Plasma (charges puis état), Supersub, Surcharge et Fouet de l'Osa s'écrivent de nouveau au-dessus
  de la tête du héros, avec leurs cumuls (ex. « Plasma 3/5 »). Les autres restent en petits carrés.

**Notions apprises**
- **Une case à cocher dans une ressource** : `Statut.montre_sur_le_heros` (vrai/faux). Chaque fichier de statut dit
  lui-même s'il doit être écrit : pour en ajouter un, on coche la case dans l'Inspecteur, sans toucher au code.
- **Garder un script lisible** : l'outil `gdlint` limite un script à 20 fonctions publiques. On a remplacé
  `facteur_vitesse()` par `produit(&"facteur_vitesse")`, qui faisait déjà le même calcul.

**Comment tester (éditeur Godot)**
1. Salle d'essai : menu des outils, prendre le sort Surcharge, le lancer : « Surcharge » s'écrit au-dessus du héros.
2. Prendre la carte Blaster (Plasma) et étourdir des ennemis : « Plasma 1/5 », « 2/5 »... puis « État plasma ».
3. Arme de jet avec la spéciale Substitution : la lancer ; « Substitution » s'écrit au-dessus du héros.
4. Les autres bonus (ex. Célérité) restent seulement dans les petits carrés à côté de la barre de vie.
5. Le panneau du hub montre la mise à jour n° 50.

## Étape 261 : l'Écho des Ruines, plus fort et plus lisible (11/12/2026)

**Ce qu'on a fait**
- Ses dégâts sont doublés (réglage « Facteur dégâts » de sa scène : 2,4 au lieu de 1,2).
- Les Dalles levées : toute la ligne de cercles apparaît d'un coup, en orange, avec un bord lumineux ; chaque cercle
  se remplit ensuite à son tour, puis la dalle jaillit.
- Pendant qu'il prépare ses dalles ou son disque, un trait clignotant au sol montre la direction (de lui, et de
  chacune de ses statues).
- Le disque est plus gros, laisse une traînée et a une marque au sol sous lui (plus facile à suivre vu de haut).
- La silhouette de l'écho est plus visible, et un cercle grandit à ses pieds jusqu'au moment où l'écho rejoue.

**Notions apprises**
- **Un réglage hérité** : `facteur_degats` est défini dans `Ennemi` ; chaque scène d'ennemi peut le changer pour
  elle seule (comme M le Maudit à 2,4).
- **Une variable `static` partagée** (`DalleLevee._formes_bord`) : une seule forme d'anneau pour toutes les dalles de
  même taille, au lieu d'une par dalle (moins de travail pour le téléphone).
- **`look_at()` et l'échelle** : on tourne une bande vers le héros avec `look_at`, puis on l'allonge avec son échelle
  en Z (sa longueur).

**Comment tester (éditeur Godot)**
1. Salle d'essai : menu des outils, faire apparaître « L'Écho des Ruines ».
2. Pendant qu'il lève le bras : un trait orange clignote au sol vers le héros ; puis toute une ligne de cercles orange
   apparaît, qui se remplissent l'un après l'autre.
3. Son disque : plus gros, avec une traînée bleue et une tache bleue au sol sous lui.
4. Après chaque attaque, sa silhouette bleue reste sur place, avec un cercle qui grandit à ses pieds : quand il est
   plein, l'écho rejoue l'attaque.
5. Ses coups font 2 fois plus mal qu'avant. Le panneau du hub montre la mise à jour n° 51.

## Étape 262 : les objets aux couleurs de leur élément (11/12/2026)

**Ce qu'on a fait**
- 23 objets avaient une couleur à eux (rose, violet, gris...). Maintenant, chaque objet prend la couleur de son
  élément (sa « famille ») ; les objets sans élément ont le doré pâle de l'élément neutre.

**Notions apprises**
- **Une règle vérifiée par un petit programme** : un script Python a lu la famille de chaque objet, la couleur de cet
  élément, et corrigé les 23 fichiers qui ne suivaient pas la règle (plutôt que de les ouvrir un par un).

**Comment tester (éditeur Godot)**
1. Chez la Collectionneuse, onglet Objets : les cartes de chaque sous-onglet (Feu, Eau, Vent, Foudre, Neutre) ont
   toutes la même couleur.
2. En partie, un coffre au trésor : la couleur de la carte dit l'élément de l'objet.
3. Le panneau du hub montre la mise à jour n° 52.

## Étape 263 : un plus bel écran pour le trésor de Midas (11/12/2026)

**Ce qu'on a fait**
- Avant : une longue liste de boutons de texte. Maintenant : un écran à lui (`interface/liste_midas.gd`) avec les
  mêmes cartes que chez la Collectionneuse, rangées par élément sous un titre de la couleur de l'élément, et des
  pastilles en haut (« Tous », « 🔥 Feu 5 »...) pour n'afficher qu'un élément.
- On touche une carte pour la choisir, puis « Prendre » : en faisant défiler la liste du doigt, on ne prend plus
  un objet par erreur.

**Notions apprises**
- **Un écran construit en code** : `ListeMidas.new()` crée tout (fond, panneau, pastilles, liste qui défile,
  boutons) dans `_init()`, sans fichier de scène.
- **GridContainer** : range ses enfants en colonnes (`columns = 2` sur un grand écran, 1 sur un téléphone).
- **Un rappel qui reçoit un objet** : `montrer(..., rappel)` ; la liste appelle `rappel` avec l'objet pris, ou
  `null` pour « Plus tard ».

**Comment tester (éditeur Godot)**
1. Salle d'essai : poser un trésor de Midas (menu des outils) ou entrer dans un coffre-fort de Midas en partie.
2. Ouvrir le coffre (E ou B) : les objets sont des cartes groupées par élément ; toucher la pastille « 💧 Eau »
   ne montre que les objets d'eau.
3. Toucher une carte : cadre lumineux, le bouton devient « Prendre ... ». Le toucher : l'objet est à toi.
4. « Plus tard » (ou Échap) : la liste se ferme, le coffre reste fermé, on peut revenir.
5. Le panneau du hub montre la mise à jour n° 53.

## Étape 264 : Buddy plus solide, et des soins partagés (11/12/2026)

**Ce qu'on a fait**
- Le 3e niveau de Buddy (2e évolution : géant, aura, Écrasement) arrive au niveau neutre **28** au lieu de 21
  (un seul chiffre à changer dans `donnees/bonus/buddy.tres` : `paliers`).
- Ses PV : la part des PV max du héros grandit de **10 % à chaque niveau** (10 %, puis 20 % ou 35 % s'il a évolué,
  puis 30 % ou 45 %). Nouveau réglage `part_vie_en_plus_par_niveau` et petite fonction `part_de_vie()`.
- Nouvelle carte neutre **💚 Soins partagés** (il faut avoir Buddy) : à chaque soin du héros, Buddy reçoit 25 %
  de ce soin.

**Notions apprises**
- **Un crochet déjà prêt** : `Joueur.soigner()` appelle `quand_soigne()` sur chaque objet du joueur. La nouvelle
  carte n'a qu'à remplir ce crochet (3 lignes) : aucune autre partie du jeu n'a changé.
- **Prérequis dans les données** : `bonus_requis = buddy.tres` dans la fiche de la carte suffit pour qu'elle ne
  sorte qu'une fois Buddy pris.

**Comment tester (éditeur Godot)**
1. Salle d'essai : prendre la carte « Buddy ! » (menu des outils), puis « Soins partagés ».
2. Se faire un peu toucher, puis se soigner (orbe d'eau, Fouet de l'Osa...) : « +N PV » en vert au-dessus de Buddy.
3. Monter le niveau neutre à 14 : la barre de vie de Buddy est plus longue qu'avant (35 % de tes PV max s'il évolue).
4. Il ne devient géant qu'au niveau neutre 28.
5. Le panneau du hub montre la mise à jour n° 54.

## Étape 265 : Buddy en grenouille avec la tenue Ninja (11/12/2026)

**Ce qu'on a fait**
- 3 nouveaux modèles 3D : une grenouille **verte** toute simple, une **orange** avec un shuriken dans le dos, une
  **rouge** avec une écharpe bleue et 2 katanas croisés dans le dos (`modeles/creatures/grenouille_*.glb`).
- Avec la tenue 🌑 Ninja de l'ombre, Buddy prend la grenouille de son niveau : verte (niveau 1), orange (niveau
  neutre 14), rouge (niveau neutre 28). Elle remplace le modèle de son évolution ; ses pouvoirs ne changent pas.
- Correction (avant cette étape) : `trait` est un mot réservé de Godot 4.7 ; deux scripts l'utilisaient comme nom
  de variable (Écho des Ruines, liste de Midas) et ne se chargeaient plus. Renommés.

**Notions apprises**
- **Un modèle fait par un programme** : `outils/modeles/construire_grenouilles.py` reprend le squelette et les
  animations du chevalier, enlève ses formes, et pose à la place des formes simples (sphères étirées, tubes,
  disques). Chaque forme est « collée » à un os (la tête à l'os `head`, la main à `hand.l`...) : quand l'os bouge
  dans une animation, la forme suit. C'est le **skinning** (poids des os sur chaque point).
- **Une donnée dans la tenue** : la liste `modeles_buddy` de la fiche de la tenue Ninja suffit ; une autre tenue
  pourrait un jour changer Buddy autrement, sans toucher au code.
- **Le fichier `.import`** : Godot en crée un pour chaque modèle ; il est déjà écrit pour les grenouilles.

**Comment tester (éditeur Godot)**
1. Fermer Godot, faire le Pull, rouvrir Godot (nouvelles classes) : il importe les 3 grenouilles.
2. Au hub, chez Zango le Dozo, onglet Sapologie : choisir 🌑 Ninja de l'ombre.
3. Salle d'essai : se donner Buddy (menu des outils) : c'est une petite grenouille verte qui court et frappe.
4. Monter le niveau neutre à 14 (cartes neutres) : elle devient orange, avec un shuriken dans le dos ; choisir une
   évolution : elle reste orange (les pouvoirs de l'évolution marchent).
5. Monter le niveau neutre à 28 : grenouille rouge géante, écharpe bleue et 2 katanas, avec l'aura.
6. Reprendre une autre tenue : Buddy redevient le petit chevalier (à la partie suivante).
7. Le panneau du hub montre la mise à jour n° 55.

## Étape 266 : trois petits réglages (11/12/2026)

**Ce qu'on a fait**
- Les cartes Vigueur, Puissance, Agilité, Concentration et Peau dure ne disent plus « Cumulable : tu peux le reprendre
  autant de fois que tu veux » (textes plus courts).
- Buddy a 20 % de PV de base en plus : 96, 144 et 192 selon son niveau (au lieu de 80, 120 et 160).
- L'Écho des Ruines fait de nouveau 2 fois moins de dégâts (réglage « Facteur dégâts » de sa scène : 1,2).

**Notions apprises**
- **Des réglages dans les données** : aucun de ces changements ne touche au code ; seulement des nombres et des
  textes dans des fichiers `.tres` / `.tscn` (ce qu'on voit dans l'Inspecteur de Godot).

**Comment tester (éditeur Godot)**
1. En partie, choisir l'élément neutre ⭐ : la carte Vigueur s'arrête à « (et 15 PV soignés tout de suite) ».
2. Salle d'essai : se donner Buddy : sa barre affiche 96 PV de base (plus sa part de tes PV max).
3. Faire apparaître l'Écho des Ruines : ses coups font 2 fois moins mal qu'à la mise à jour n° 51.

## Étape 267 : Buddy arrive APRÈS le héros (11/12/2026)

**Le problème**
Buddy suit le héros, mais il ne fait pas partie de la salle (il est rangé sous le héros, en `top_level`). Au
changement de salle, l'ancienne salle disparaît et la nouvelle est construite au même endroit du monde 3D. Le héros
est posé tout de suite à l'entrée ; Buddy, lui, attendait 0,3 s à sa place d'avant… qui, dans la nouvelle salle,
tombe souvent près des portes. Quand l'écran se rallumait vite, on le voyait donc dans la salle avant le héros,
puis il sautait à côté de lui.

**Ce qu'on a fait**
- Nouveau petit script `acteurs/allies/arrivee_buddy.gd` (`ArriveeBuddy`) : dès que la salle change, Buddy est
  caché (`visible = false`, lui et tout ce qu'il porte) ;
- il attend tant que la partie dit `changement_en_cours` (fondu au noir, construction, préparation des dessins) ;
- puis il réapparaît à côté du héros, avec son cercle doré, au moment où l'écran se rallume.
- Revenu d'un K.O. pendant un changement de salle : il ne réapparaît plus deux fois.

**Notions apprises**
- **`visible` d'un nœud 3D** : le mettre à `false` cache aussi tous ses enfants (modèle, barre de vie, nom).
- **Lire une variable d'un autre script sans le connaître** : `partie.get(&"changement_en_cours")` demande la
  valeur par son nom (ici, la partie est trouvée par son groupe `partie`).

**Comment tester (éditeur Godot)**
1. Lancer une partie, prendre la carte Buddy (élément neutre ⭐, niveau 7).
2. Finir une salle et passer une porte en regardant bien l'écran qui se rallume.
3. Attendu : le héros est seul à l'entrée, puis Buddy apparaît à côté de lui (cercle doré). Il n'est plus jamais
   vu près des portes de la nouvelle salle.
4. Le panneau du hub montre la mise à jour n° 57.

## Étape 268 : la Dame aux Cierges sans chute d'images (11/12/2026)

**Le problème**
Pendant ce combat, le jeu ramait. Trois causes, trouvées en lisant le code :
1. **Trop de vraies lampes** : chaque cierge avait sa lampe (`OmniLight3D`), en plus des 4 torches du décor, du
   chandelier de la Dame et de sa flamme : jusqu'à 12 lampes. La carte graphique calcule, pour CHAQUE point du sol,
   l'effet de chaque lampe proche (8 au plus par objet) : c'est le plus cher.
2. **Des formes fabriquées à chaque flamme** : chaque flamme de la traînée (une tous les 1,1 m, une douzaine par
   seconde pendant la Danse) fabriquait 2 disques et une flaque tout neufs.
3. **Des matériaux retouchés à chaque image** : chaque flamme (une trentaine) et chaque cierge changeaient la
   transparence de leurs matériaux 60 fois par seconde, même quand rien ne changeait.

**Ce qu'on a fait**
- Seuls les **2 cierges allumés les plus proches du héros** gardent leur vraie lampe (choix refait 3 fois par
  seconde, la lampe s'allume et s'éteint en douceur). Les autres gardent leur cercle de lumière au sol.
- Les disques des frappes au sol (`FrappeAuSol`, utilisés par tous les boss qui frappent le sol) et les flaques de
  cire sont **partagés** : une seule forme par taille, pour toutes.
- Un matériau n'est plus retouché que s'il change vraiment (fondu de la fin, cierge qui s'allume ou s'éteint).
- La traînée de feu pose une flamme tous les **1,5 m** (au lieu de 1,1) : les flammes se touchent encore.

**Notions apprises**
- **Le coût d'une lampe** : une vraie lumière coûte pour tout ce qu'elle éclaire, à chaque image. Un cercle lumineux
  peint au sol (un matériau « unshaded », sans calcul de lumière) donne presque le même effet pour presque rien.
- **Partager une ressource** : une forme (`Mesh`) peut servir à des centaines de nœuds `MeshInstance3D` à la fois ; on
  la garde dans une variable `static` (une seule pour toute la classe), rangée dans un dictionnaire par taille.
- **Ne rien faire quand rien ne change** : tester avant d'écrire (`if reste < FONDU:`) évite du travail à chaque image.

**Comment tester (éditeur Godot)**
1. Salle d'essai (bac à sable) : menu des outils, faire apparaître **La Dame aux Cierges**.
2. Se promener entre les cierges : la lumière suit le héros (les 2 cierges les plus proches éclairent le héros et le
   sol autour ; les autres ont leur cercle au sol, toujours bien visible). Les Ténèbres marchent comme avant.
3. Attendre sa **Danse des flammes** : la traînée de feu est continue, et le jeu ne ralentit plus.
4. En haut de l'écran, la ligne des IPS (images par seconde) doit rester stable pendant tout le combat.
5. Le panneau du hub montre la mise à jour n° 58.

## Étape 269 : l'objet Talisman étoilé (11/12/2026)

**Ce qu'on a fait**
- Nouvel objet NEUTRE 🌟 **Talisman étoilé** (`donnees/objets/talisman_etoile.tres`) : tes coups font **+1 % de
  dégâts par niveau neutre** ⭐ (niveau 20 = +20 %).
- Son script `systemes/objets/objet_degats_niveau_neutre.gd` (`ObjetDegatsNiveauNeutre`) remplace le crochet
  `modifier_coup` : le joueur l'appelle pour CHAQUE coup (épée, sort, projectile), juste avant qu'il parte.
- Il est dans les trésors, les boutiques (Shopper, Doxe) et chez la Collectionneuse (35 Essence, dès le départ),
  et a son entrée dans le Lexique.

**Notions apprises**
- **Un crochet** (« hook ») : une fonction vide de la classe de base (`Objet.modifier_coup`) que chaque objet peut
  remplacer. Le joueur appelle la fonction de tous ses objets sans savoir ce qu'ils font.
- **Calculer au moment voulu** : le bonus n'est pas stocké, il est recalculé à chaque coup avec
  `Bonus.niveau_neutre(joueur)` : il suit donc tout seul les cartes neutres prises plus tard.

**Comment tester (éditeur Godot)**
1. Salle d'essai : menu des outils, prendre l'objet **Talisman étoilé**, puis quelques cartes neutres (Vigueur...).
2. Frapper le mannequin : sans carte neutre, les dégâts ne changent pas ; avec 10 cartes neutres, +10 %.
3. Hub : la Collectionneuse le propose (onglet Objets, Neutre) pour 35 Essence.
4. Le panneau du hub montre la mise à jour n° 59.

## Étape 270 : la carte Complicité (11/12/2026)

**Ce qu'on a fait**
- Nouvelle carte NEUTRE ⚔ **Complicité** (`donnees/bonus/complicite.tres`) : Buddy gagne **+0,5 % d'attaque par
  niveau neutre** ⭐ du héros. Elle n'est proposée qu'à partir du **niveau neutre 25**, et seulement si on a Buddy
  (deux prérequis écrits dans la fiche : `niveau_neutre_requis = 25`, `bonus_requis` = la carte Buddy).
- Son script `systemes/objets/amelioration_force_buddy.gd` (`AmeliorationForceBuddy`) a une fonction `static`
  `facteur(joueur)` ; Buddy la multiplie dans `facteur_degats()` (ses coups, ses sorts, ses pouvoirs).
- Entrée du Lexique ajoutée. (Une carte de montée de niveau ne passe pas par la Collectionneuse.)

**Notions apprises**
- **Les prérequis dans les données** : on ne code pas « niveau 25 » dans le script ; c'est un réglage de la fiche
  `.tres`, vérifié pour toutes les cartes par `Bonus.prerequis_remplis()`.
- **Un fichier presque plein** : `buddy.gd` est à 999 lignes (la limite est 1000). Au lieu d'ajouter une fonction, on
  a seulement allongé une ligne existante, et le calcul vit dans le script de la carte.

**Comment tester (éditeur Godot)**
1. Salle d'essai : menu des outils, prendre « Buddy ! », puis des cartes neutres jusqu'au niveau neutre 25.
2. Avant 25, la carte Complicité n'est jamais proposée ; à partir de 25, elle peut sortir (ou la prendre dans le menu).
3. Comparer les chiffres de dégâts de Buddy sur le mannequin avant/après : au niveau neutre 30, +15 %.
4. Le panneau du hub montre la mise à jour n° 60.

## Étape 271 : l'objet Sablier complice (11/12/2026)

**Ce qu'on a fait**
- Nouvel objet NEUTRE ⌛ **Sablier complice** (`donnees/objets/sablier_complice.tres`) : les bonus des **sorts
  neutres** (Fouet de l'Osa, sur toi et sur Buddy) et des **sorts de Buddy** durent **50 % plus longtemps**.
- Son script `systemes/objets/objet_duree_bonus_sorts.gd` (`ObjetDureeBonusSorts`) donne, avec une fonction `static`,
  le temps à ajouter ; le lanceur de sorts du joueur (`LanceurSort`) et les pouvoirs de Buddy (`PouvoirsBuddy`) le
  passent à `Statuts.appliquer(..., duree_en_plus)`, un réglage qui existait déjà.
- Trésors, boutiques, Collectionneuse (35 Essence, dès le départ), Lexique.

**Notions apprises**
- **Les paramètres par défaut** : `appliquer(statut, source, element = null, nombre_cumuls = 1, duree_en_plus = 0.0)`.
  Pour donner le 5e, il faut aussi écrire les 3e et 4e (`null, 1`), même s'ils gardent leur valeur habituelle.
- **Un sort « neutre »** : un sort sans élément (`element_du_sort()` renvoie `null`).

**Comment tester (éditeur Godot)**
1. Salle d'essai : choisir le sort **Fouet de l'Osa** chez le maître d'armes (ou dans le menu des outils).
2. Le lancer : le carré du bonus (à droite de ta barre de vie) dure 7 s.
3. Prendre l'objet **Sablier complice** dans le menu des outils, relancer le sort : 10,5 s, pour toi et pour Buddy.
4. Avec Buddy évolué en Agilité (il lance aussi le Fouet), son bonus dure aussi 50 % de plus.
5. Le panneau du hub montre la mise à jour n° 61.

## Étape 272 : le Voyageur D.D présenté comme le trésor de Midas (11/12/2026)

**Ce qu'on a fait**
- Le Voyageur D.D n'utilise plus une boîte de dialogue avec une longue liste de boutons : il ouvre une
  **ListeVoyageur** (`interface/liste_voyageur.gd`), la même présentation que le trésor de Midas : cartes rangées par
  élément, pastilles en haut pour filtrer, objets encore mystérieux à part, à la fin (« 🗝 Mystères »).
- Toucher une carte **retire** l'objet (cadre lumineux, « ✖ RETIRÉ ») ; la toucher encore le **remet**. Sous le
  titre : « Retirés : n / 5 ». Bouton « Terminé » (ou Échap) pour fermer.
- `ListeMidas` a reçu deux petits « crochets » (`_avant_dans_la_liste`, `_texte_du_sous_titre`) pour que
  `ListeVoyageur` puisse changer l'ordre et le texte sans recopier le reste.

**Notions apprises**
- **L'héritage pour réutiliser un écran** : `class_name ListeVoyageur extends ListeMidas`. La classe fille garde tout
  (panneau, pastilles, défilement) et ne **remplace** que quelques fonctions (`_creer_carte`, `_famille_de`...).
  Dans une fonction remplacée, `super(...)` appelle la version de la classe mère.
- **Un écran fait en code** : `ListeVoyageur.new()` puis `add_child()` : pas besoin de scène `.tscn`.

**Comment tester (éditeur Godot)**
1. Lancer le jeu (hub), aller voir le **Voyageur D.D** (sac à dos), appuyer sur E (ou B).
2. Une grande liste s'ouvre, comme celle du coffre de Midas : objets rangés par élément, pastilles en haut.
3. Toucher un objet : il passe en « ✖ RETIRÉ » avec un cadre lumineux, le compte devient « Retirés : 1 / 5 ».
4. Le toucher encore : il est remis. Au 6e objet : message « remets-en un d'abord ».
5. Un objet « 🗝 ??? » (exploit pas réussi) ne peut pas être retiré.
6. « Terminé » ferme la liste ; la sélection est gardée (rouvrir pour vérifier).
7. Le panneau du hub montre la mise à jour n° 62.

## Étape 273 : un jeu plus fluide (11/12/2026)

**Ce qu'on a fait**
- **Roue de la Loterie** : avant, chaque part, chaque séparation et chaque texte (avec son contour) était un objet
  dessiné à part (une cinquantaine de « dessins »). Maintenant la face de la roue est **une seule image**, peinte une
  fois au début (`FaceRoue`), et les 14 ampoules sont 2 groupes (`MultiMeshInstance3D`).
- **Retour de Buddy** : après un K.O., le jeu recréait tout son modèle 3D (chargement + copie des matériaux), d'où
  l'à-coup de 150 ms au « Buddy est de retour ! ». Maintenant il **relève le même modèle** (`ModeleAnime.ranimer`).
- **Épée de Damoclès** : chaque épée fabriquait 10 formes et 5 matériaux. Maintenant les formes sont faites **une
  seule fois** et partagées par toutes les épées (6 dessins au lieu de 10).
- **Beaucoup d'effets en même temps** : au plus **14 effets de sort** à l'écran ; au-delà, l'effet en plus n'est pas
  montré (les dégâts, eux, sont toujours faits). Le flash, l'onde et la lueur des effets partagent leurs formes.
- **Ombres** : les particules et les textes 3D ne font plus d'ombre ; au hub, les ombres s'arrêtent à 40 m
  (comme en partie).

**Notions apprises**
- **Un « dessin » (draw call)** : chaque objet visible demande au processeur graphique un travail à part. Sur
  téléphone, c'est souvent le nombre de dessins qui ralentit, plus que la taille des objets. Le compteur d'images
  affiche ce nombre (« dessins »).
- **Peindre une image une seule fois** : un `SubViewport` en mode `UPDATE_ONCE` dessine son contenu (ici avec
  `_draw()`, des polygones et du texte) puis garde le résultat comme une texture, qu'on colle sur un disque.
- **MultiMesh** : beaucoup de copies d'une même forme en un seul dessin.
- **`static var`** : une variable partagée par toutes les instances d'un script (les formes de l'épée).

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull**, puis le rouvrir (nouvelle classe `FaceRoue`).
2. Afficher le compteur d'images (s'il n'est pas affiché : menu Pause > Options).
3. **Loterie** : en partie, aller jusqu'à la salle de la Loterie (dernière porte avant le boss) ; la roue doit
   montrer les mêmes parts, emojis et noms qu'avant, les ampoules clignoter, et la roue tourner. Comparer les
   « dessins » et les images par seconde avec la photo d'avant (23 images/s, 366 dessins).
4. **Buddy** : avec Buddy, le laisser tomber K.O. ; à son retour, il se relève sans figer le jeu.
5. **Damoclès** : prendre l'Épée de Damoclès (salle d'essai, menu des outils) : les épées tombent comme avant.
6. **Effets** : dans la salle d'essai, lancer beaucoup de sorts sur un groupe d'ennemis : le jeu doit moins ramer.
7. Le panneau du hub montre la mise à jour n° 63.

## Étape 274 : réglages (11/12/2026)

**Ce qu'on a fait**
- **Moins de salles** : le Glacier (monde 2) passe de 11 à **10 salles**, la Crypte (monde 3) de 11 à **9 salles**
  (`nombre_salles` dans `donnees/mondes/glacier.tres` et `crypte.tres`).
- **Substitution** : quand elle évite un coup, le héros **récupère 10 PV** (nouveau réglage « Soin Substitution »
  de l'attaque, dans `donnees/armes/jet/substitution.tres`).
- **Blaster** : le rayon fait les **mêmes dégâts** sur un boss que sur un autre ennemi (« Facteur Degats Boss » = 1).
  Un boss étourdi donne toujours 2 charges.
- **Buddy** : à son **dernier niveau** (niveau 3, niveau neutre 28), il gagne **90 %** des PV max du héros (45 %
  avant s'il avait évolué).

**Notions apprises**
- **Un réglage dans les données** : plutôt qu'écrire « 10 » dans le code, on ajoute une variable exportée
  (`soin_substitution`) à l'attaque. On peut ensuite la changer dans l'Inspecteur de Godot, sans toucher au code.
- **`maxf(a, b)`** : garde le plus grand des deux nombres (Buddy n'a jamais moins de 90 % à son dernier niveau).

**Comment tester (éditeur Godot)**
1. **Substitution** : chez le maître d'armes, arme de jet, spéciale « Substitution ». En partie (ou salle d'essai),
   perdre quelques PV, lancer la spéciale et se faire frapper : bûche, réapparition derrière l'ennemi et un
   chiffre vert **+10** (rien si la vie est pleine).
2. **Salles** : dans une partie, le Glacier affiche « Salle … / 10 » et la Crypte « … / 9 ».
3. **Blaster** : salle d'essai, menu des outils, prendre Blaster, étourdir des ennemis jusqu'à 5 charges, puis
   tirer le rayon sur un boss : 66,5 dégâts (avant : 89).
4. **Buddy** : salle d'essai, prendre Buddy et monter le niveau neutre à 28 : sa vie doit beaucoup grandir.
5. Le panneau du hub montre la mise à jour n° 64.

## Étape 275 : l'objet Os du compagnon (11/12/2026)

**Ce qu'on a fait**
- Nouvel objet NEUTRE 🦴 **Os du compagnon** (`donnees/objets/os_du_compagnon.tres`) : tes invocations (Buddy) ont
  **+20 %** de PV max, de dégâts, de vitesse de déplacement et de vitesse d'attaque.
- Son script `systemes/objets/objet_renfort_invocations.gd` (`ObjetRenfortInvocations`) donne le multiplicateur
  (× 1,2) avec une fonction `static`. Buddy le lit à travers ses réglages (`AmeliorationBuddy.renfort()`, `force()`,
  `vitesse()`), car son propre script est presque plein (près de 1 000 lignes).
- Trésors, boutiques, Collectionneuse (35 Essence, dès le départ), Lexique.

**Notions apprises**
- **Passer par un intermédiaire** : quand un fichier est trop long, on met le calcul ailleurs (ici dans les réglages
  de Buddy) et on ne change qu'un mot dans le fichier plein (`reglages.renfort(joueur)`).
- **Multiplier plutôt qu'additionner** : (PV de base + part du héros) × 1,2 : le bonus s'applique à tout le total.

**Comment tester (éditeur Godot)**
1. Salle d'essai : prendre **Buddy** dans le menu des outils, regarder sa barre de vie.
2. Prendre l'objet **Os du compagnon** : sa vie max grandit de 20 % (sa barre se remplit d'autant), il court et
   frappe un peu plus vite, et ses chiffres de dégâts sont 20 % plus grands.
3. Le panneau du hub montre la mise à jour n° 65.

## Étape 276 : la carte Épée de Damoclès 2 (11/12/2026)

**Ce qu'on a fait**
- Nouvelle carte NEUTRE ⚔ **Épée de Damoclès 2** (`donnees/bonus/epee_de_damocles_2.tres`, dans
  `donnees/bonus/catalogue.tres`) : les épées de Damoclès font **+1 % de dégâts par niveau neutre** ⭐.
- Elle n'est proposée qu'avec la carte **Épée de Damoclès** ET le **niveau neutre 20** (les « prérequis » de la fiche :
  `bonus_requis` et `niveau_neutre_requis`).
- Son script `AmeliorationForceDamocles` donne le multiplicateur ; l'épée le lit au moment où elle apparaît
  (`EpeeDamocles.suspendre`). Comme les épées de Buddy (évolution Puissance) passent par là aussi, elles en profitent.

**Notions apprises**
- **Les prérequis d'une carte** : rien à coder, ce sont des réglages de la fiche (la carte demandée, le niveau neutre).
  Le jeu les vérifie avant de la proposer et les écrit sur la carte (« ✨ Débloqué par »).
- **Un seul endroit pour un calcul** : comme toutes les épées naissent dans `suspendre()`, un seul changement suffit
  pour celles du héros et celles de Buddy.

**Comment tester (éditeur Godot)**
1. Salle d'essai, menu des outils : prendre **Épée de Damoclès** puis **Épée de Damoclès 2**.
2. Frapper 3 fois un mannequin : l'épée tombe et fait 100 dégâts + 1 % par niveau neutre (ex. niveau neutre 10 :
   110). Prendre des cartes neutres pour monter le niveau : les épées suivantes frappent plus fort.
3. En partie, la carte n'apparaît qu'au niveau neutre 20 avec l'Épée de Damoclès.
4. Le panneau du hub montre la mise à jour n° 66.

## Étape 277 : la carte Buddy Puissance 2 (11/12/2026)

**Ce qu'on a fait**
- Nouvelle carte NEUTRE 🪓 **Buddy Puissance 2** (`donnees/bonus/buddy_puissance_2.tres`) : proposée au **niveau
  neutre 28** (le dernier niveau de Buddy), seulement si Buddy a évolué en **Puissance**.
- Buddy fait **2 fois plus de dégâts** : ses coups, son tournoiement et ses épées de Damoclès. (Les cartes Complicité
  et l'objet Os du compagnon renforcent maintenant aussi son tournoiement et ses épées.)
- **La Ruée** (`acteurs/allies/ruee_buddy.gd`, `RueeBuddy`) : toutes les 20 s, quand un ennemi est à moins de 5 m,
  Buddy crie « Ruée ! » et fonce tout droit sur 5 m en 0,3 s. Il **traverse** les ennemis (on retire un moment les
  collisions entre eux) et inflige **400 dégâts** à chacun quand il passe. Il s'arrête avant un mur.

**Notions apprises**
- **Un rayon (raycast)** : `intersect_ray` demande au moteur physique « qu'est-ce qui est touché entre ces deux
  points ? ». On s'en sert pour arrêter la ruée avant un mur.
- **Les exceptions de collision** : `add_collision_exception_with(ennemi)` laisse deux corps se traverser, puis
  `remove_collision_exception_with` les rend solides à nouveau.
- **Le produit scalaire** (`dot`) : il dit « de combien un point est devant moi » le long d'une direction. On l'utilise
  pour savoir si un ennemi est dans le couloir de la ruée, et s'il est déjà dépassé.
- **`RefCounted`** : un petit objet en mémoire, sans nœud dans la scène, gardé par `PouvoirsBuddy`.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull**, puis le rouvrir (nouvelles classes).
2. Salle d'essai, menu des outils : prendre **Buddy !**, puis **Buddy Puissance**, puis **Buddy Puissance 2**
   (monter le niveau neutre à 28 avec des cartes neutres pour voir son 3e coup).
3. Faire apparaître des ennemis : quand l'un d'eux est près de Buddy, il crie « Ruée ! », fonce et traverse ceux qui
   sont devant lui (chiffres de 400). Pas d'autre ruée pendant 20 s.
4. Près d'un mur : il s'arrête avant le mur, sans le traverser.
5. Les chiffres de ses coups et de son tournoiement sont 2 fois plus grands qu'avant la carte.
6. Le panneau du hub montre la mise à jour n° 67.

## Étape 327 : les premiers modèles faits avec Blender

**Ce qu'on a fait**
- Blender (logiciel libre de modélisation 3D) est installé sur le PC. On a d'abord fait des **images d'aperçu** de
  plusieurs idées, puis Nicolas a choisi (version A pour les orbes, les gouttes et les fantômes).
- Le script `outils/modeles/construire_effets.py` fabrique dans Blender les formes du jeu et les écrit en `.obj`
  dans `modeles/effets/` (des formes seules, sans couleurs : le jeu leur met ses matériaux).
- **Boule de feu** : une comète de feu (tête ronde et flammes qui ondulent derrière), et une **explosion** en gerbe
  de feu qui gonfle puis se résorbe (`BouleExplosion`). Les deux utilisent le shader `systemes/visuel/feu.gdshader`.
- **Torrent** : une goutte d'eau (avant rond, pointe fine) avec un reflet. **Orbe d'eau** : une bulle avec un
  tourbillon qui tourne dedans, un reflet et trois gouttelettes autour (`TourneSurPlace`).
- **Nuage de Kirin** : bleu-gris clair, deux cornes d'éclair bleu, et même ses petits éclairs sont bleus.
- **Élémentaires** : un corps de roche qui flotte, une queue d'énergie, un cœur et des yeux lumineux, une chevelure
  de flammes (feu) ou d'éclairs (foudre), et deux poings qui reculent puis frappent quand il attaque.
- **Spectre** : une robe à capuche avec de longs bras griffus, un visage sombre aux yeux lumineux, une chaîne brisée.
- **Arbre de compétence** dans le hub (à l'est, entre Zango et le mannequin) : décor pour l'instant.

**Notions apprises**
- **Un shader** : un petit programme exécuté par la carte graphique pour chaque point d'une forme. Le nôtre colore le
  feu selon l'angle avec la caméra (centre tourné vers nous = jaune presque blanc, bords = rouge) et fait bouger les
  sommets avec le temps (`TIME`) : les flammes dansent sans aucune animation à faire à la main.
- **Le format `.obj`** : un fichier texte qui décrit une forme (des points et des triangles). Godot l'importe
  directement comme une forme (`Mesh`) qu'on donne à un `MeshInstance3D`.
- **Lisser une forme** : la « subdivision » coupe chaque face en plus petites pour arrondir, et l'« ombrage doux »
  cache les arêtes. Attention : sur un cône, la subdivision écrase la pointe.
- **Animer en code sans squelette** : les poings de l'élémentaire suivent son état (préparation, coup) en glissant vers
  une place voulue (`lerp`), comme une petite marionnette.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull**, puis le rouvrir (nouvelles classes et nouveaux fichiers à importer).
2. Hub : l'arbre de compétence est à droite, entre Zango et le mannequin ; ses orbes flottent doucement.
3. Salle d'essai, menu des outils : prendre le sort **Boule de feu**, la lancer : une comète de feu qui explose en gerbe.
   Le **Torrent** lance des gouttes. Une carte qui donne des orbes d'eau : bulles avec tourbillon. La carte **Kirin**
   (Aquafulgur) : nuage clair à cornes, foudre bleue.
4. Faire apparaître un **élémentaire de feu** et **de foudre** : il flotte, ses poings frappent ; un **Spectre** :
   robe à capuche.
5. Le panneau du hub montre la mise à jour n° 75.

## Étape 328 : des coups secrets, et un Spectre qui attaque vraiment

**Ce qu'on a fait**
- Chez le **maître d'armes**, un coup pas encore débloqué ne montre plus son nom : sa carte dit « VERROUILLÉ — ??? »
  et à combien d'utilisations il arrive (l'en-tête aussi : « Prochain coup : ???, à 300 utilisations »). On sait qu'il
  existe, mais c'est une surprise (constante `COUP_SECRET` de `interface/menu_armes.gd`).
- Le **Spectre** a son script (`acteurs/ennemis/spectre.gd`, `Spectre extends Ennemi`) : il flotte en ondulant, se
  **cabre** quand il prépare son coup (il monte et se penche en arrière) et **plonge** en avant quand il frappe.
  Les élémentaires frappaient déjà avec leurs poings (étape 327).

**Notions apprises**
- **Animer selon l'état** : chaque image, on calcule la « pose voulue » d'après l'état de l'ennemi (poursuite,
  préparation, coup) et le corps la rejoint en douceur (`lerp`). Pas besoin de squelette ni de fichier d'animation.
- **`rotation.x`** : tourner autour de l'axe X penche le corps en avant ou en arrière.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull**, puis le rouvrir (nouvelle classe `Spectre`).
2. Maître d'armes : les coups verrouillés affichent « ??? » (plus leur nom).
3. Salle d'essai : faire apparaître un Spectre et le laisser attaquer : il se cabre puis plonge.
4. Le panneau du hub montre la mise à jour n° 76.

## Étape 278 : un Typhon limité, et Buddy qui bondit de plus loin (14/12/2026)

**Ce qu'on a fait**
- **Typhon mystique** : il ne capture plus TOUTES les orbes d'eau. Nouveau réglage `orbes_max` dans
  `AmeliorationTyphon` : **6** avec Typhon mystique, **12** avec Typhon mystique 2, **0 = sans limite** avec
  Typhon mystique 3 (votre choix). Les orbes les plus proches du héros sont prises d'abord ; les autres restent au sol.
- **Buddy** : son Bond griffu part de **6,75 m** au lieu de 4,5 m (× 1,5) : il saute sur les ennemis de plus loin.
  C'est la constante `DISTANCES_COUPS` de `acteurs/allies/buddy.gd` (la 1re valeur = le bond).

**Notions apprises**
- **Trier une liste avec sa propre règle** : `sort_custom(func(a, b): return ...)` range les orbes de la plus proche
  à la plus lointaine (on compare `distance_squared_to`, la distance au carré : même ordre, calcul plus rapide).
- **`slice(0, n)`** : les `n` premiers éléments d'une liste.
- **Une valeur « 0 = pas de limite »** : pratique pour garder l'ancien comportement sur une carte (Typhon 3).

**Comment tester (éditeur Godot)**
1. Salle d'essai, menu des outils : prendre le combo d'eau et beaucoup de cartes qui donnent des orbes, puis
   **Typhon mystique**. Laisser plus de 6 orbes au sol, lancer son sort : 6 orbes tournent, les autres restent.
2. Prendre **Typhon mystique 2** : jusqu'à 12 ; puis **Typhon mystique 3** : toutes.
3. Prendre **Buddy !** : il bondit sur un ennemi qui est encore à 6 m de lui.
4. Le panneau du hub montre la mise à jour n° 77.

## Étape 279 : « Salle parfaite ! » (14/12/2026)

**Ce qu'on a fait**
- Quand le héros finit une salle de combat **sans perdre un seul PV**, une annonce dorée dit **« Salle parfaite ! »**.
  S'il en enchaîne plusieurs : **« Salle parfaite ! (3 d'affilée) »**.
- Nouveau script `niveaux/commun/salles_parfaites.gd` (`SallesParfaites`) : la partie en garde un, l'appelle quand le
  héros entre dans une salle (`commencer`) et quand la salle est finie (`terminer`).
- Pour savoir s'il a été touché, on n'a rien ajouté au héros : on relit `Statistiques.degats_subis`, le total des
  dégâts reçus pendant la partie (déjà compté pour le tableau de fin). S'il a monté depuis l'entrée dans la salle,
  elle n'est pas parfaite.
- Les salles sans ennemis (fontaine, coffre-fort, Parieur, Loterie, antichambre) ne comptent pas et ne cassent pas la
  série. Une salle de combat où l'on est touché la remet à zéro.

**Notions apprises**
- **Comparer « avant / après »** : plutôt que d'écouter chaque coup reçu, on note un compteur à l'entrée et on le
  compare à la sortie. Simple, et ça marche pour tous les dégâts (coups, brûlures, explosions...).
- **`RefCounted`** : `SallesParfaites` n'est pas un nœud (rien à afficher), juste un petit objet gardé par la partie.
- **Le `%d` d'un texte** : `"(%d d'affilée)" % 3` remplace `%d` par le nombre.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull**, puis le rouvrir (nouvelle classe `SallesParfaites`).
2. Lancer une partie. Finir la 1re salle sans être touché (rouler, garder ses distances) : « Salle parfaite ! » en haut.
3. Finir la salle suivante sans être touché : « Salle parfaite ! (2 d'affilée) ».
4. Se faire toucher dans une salle : pas d'annonce, et la série repart de zéro.
5. Le panneau du hub montre la mise à jour n° 78.

## Étape 280 : l'Anneau de Midas et l'Anneau du précurseur (14/12/2026)

**Ce qu'on a fait**
- Deux nouveaux objets NEUTRES, de la même classe `ObjetSalleParfaite` (`systemes/objets/objet_salle_parfaite.gd`) :
  - 💍 **Anneau de Midas** (`donnees/objets/anneau_de_midas.tres`, réglage `or_par_salle = 15`) : +15 pièces d'or à
    chaque salle parfaite ;
  - 💍 **Anneau du précurseur** (`anneau_du_precurseur.tres`, réglage `part_experience = 0.1`) : +10 % de
    l'expérience gagnée dans la salle (votre choix).
- Ils sont dans les trésors et la boutique, et chez la Collectionneuse (35 Essence, règle du 05/12).
- Pour connaître « l'expérience gagnée dans la salle », `SallesParfaites` note l'expérience TOTALE du héros à
  l'entrée (celle des niveaux passés + la jauge), et la compare à la fin : `experience_totale()`.

**Notions apprises**
- **Une classe, plusieurs objets** : les deux anneaux ont le même script ; seuls leurs réglages (`@export`)
  changent dans leur fichier `.tres`. Une nouveauté = un nouveau fichier de données.
- **Une fonction `static`** (`ObjetSalleParfaite.recompenser`) : on l'appelle sur la classe, elle parcourt les objets
  du joueur et additionne ce que donnent ses anneaux.
- **Une boucle sur des niveaux** : `for niveau_passe in range(1, niveau)` additionne l'expérience de chaque niveau déjà
  passé.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant le Pull**, puis le rouvrir (nouvelle classe `ObjetSalleParfaite`).
2. Chez la Collectionneuse, onglet Objets, ⭐ Neutre : les deux anneaux (35 Essence chacun). Les acheter.
3. Lancer une partie ; quand un anneau sort d'un trésor, le prendre. Finir une salle sans être touché :
   « Salle parfaite ! », puis « +15 or » (Midas) et/ou « +N XP » (précurseur) au-dessus du héros.
4. Le panneau du hub montre la mise à jour n° 79.

## Étape 281 : « Tout remettre en jeu » chez le Voyageur D.D (14/12/2026)

**Ce qu'on a fait**
- Dans la liste du Voyageur, à côté de « Terminé », un bouton **« Tout remettre en jeu »** : tous les objets retirés
  reviennent dans les parties d'un coup. Il est éteint (grisé) quand aucun objet n'est retiré.
- `ObjetsRetires.tout_remettre()` (`systemes/progression/objets_retires.gd`) vide la liste sauvegardée.
- `ListeVoyageur` réutilise le bouton « Prendre » de la liste de Midas, qu'elle cachait jusque-là : elle change son
  texte (`_mettre_a_jour_bouton()`) et ce qu'il fait (`_prendre()`).

**Notions apprises**
- **Remplacer une fonction héritée** : `ListeVoyageur extends ListeMidas` ; en réécrivant `_prendre()` avec le même nom,
  c'est la version du Voyageur qui est appelée quand on touche le bouton. Le bouton, lui, est fait par `ListeMidas`.
- **`disabled`** : un bouton éteint ne réagit plus au toucher (et il est dessiné grisé par le thème).

**Comment tester (éditeur Godot)**
1. Lancer le jeu (hub), parler au Voyageur D.D (E ou B).
2. Le bouton « Tout remettre en jeu » est grisé si aucun objet n'est retiré. Toucher 2 ou 3 objets : ils passent
   « ✖ RETIRÉ » et le bouton s'allume.
3. Toucher « Tout remettre en jeu » : toutes les cartes redeviennent normales, « Retirés : 0 / 5 », message « Tous les
   objets sont de nouveau en jeu. », et le bouton se regrise.
4. Fermer, relancer le jeu : la liste est toujours vide (c'est sauvegardé).
5. Le panneau du hub montre la mise à jour n° 80.

## Étape 282 : les sorts « à effet » et le sort Embrasement (16/12/2026)

**Ce qu'on a fait**
- Jusqu'ici, un sort était une ATTAQUE : une zone devant soi (Bourrasque) ou un projectile (Boule de feu). Les
  nouveaux sorts demandés font des choses plus variées (une source qui reste au sol, un paratonnerre, un saut, une
  ruée, un vol...). On a donc ajouté les **sorts à effet** : le sort pose une **scène** qui fait tout le travail.
- `Sort.scene_effet` (nouveau réglage du sort) : la scène à poser. Sa racine utilise un script qui hérite
  d'**`EffetSort`** (`acteurs/sorts/effet_sort.gd`). Le `LanceurSort` la crée, lui donne le joueur, le sort, la
  direction et la force des objets, la pose dans la salle, puis appelle `commencer()`.
- `EffetSort` offre des outils communs : `ennemis_autour(centre, rayon)` et `frapper_ennemi(cible, attaque, depuis)`
  (un vrai coup de sort : les objets et bonus du joueur comptent, comme pour la Boule de feu).
- Premier sort à effet : **🔥 Embrasement** (`acteurs/sorts/embrasement.gd`, données `donnees/sorts/embrasement*.tres`).
  Les Brûlures des ennemis proches s'embrasent : 20 dégâts + 6 par Brûlure, puis 2 Brûlures neuves.
  Niveaux 2 et 3 inventés : plus loin et plus fort, puis des explosions en chaîne sans éteindre les Brûlures.
- Le sort est à débloquer chez la Collectionneuse (40 Essence, après 1 500 dégâts de brûlure), et il est au pupitre
  de la salle d'essai.

**Notions apprises**
- **Héritage de scripts** : `class_name Embrasement extends EffetSort`. Embrasement « est » un EffetSort : il a tout
  ce qu'EffetSort a (les outils), et il remplace la fonction `commencer()` par la sienne. Le LanceurSort, lui, ne
  connaît qu'EffetSort : il marchera aussi avec tous les sorts à effet à venir, sans changer.
- **Un fichier de scène par niveau** : `embrasement.tscn`, `embrasement_2.tscn`, `embrasement_3.tscn` utilisent le même
  script, avec des réglages différents (rayon, dégâts par Brûlure...).

**Comment tester (éditeur Godot)**
1. Lancer la salle d'essai (bac à sable). Au pupitre, choisir le sort « Sort : Embrasement ».
2. Poser des Brûlures sur des mannequins/ennemis (coups de feu, Boule de feu...), puis lancer le sort (L, molette ou
   RB) près d'eux : une onde orange au sol (7 m), une flamme sur chaque ennemi qui brûlait, et des dégâts plus gros
   sur ceux qui avaient beaucoup de Brûlures. Leur compteur de Brûlures repart à 2.
3. « Améliorer le sort » au pupitre : niveau 2 (onde plus grande, 3 Brûlures), puis niveau 3 : un instant après,
   chaque ennemi qui brûlait explose sur ses voisins ; les Brûlures ne s'éteignent plus.
4. Chez la Collectionneuse, onglet Sorts > 🔥 Feu : « Embrasement » (??? tant que l'exploit n'est pas fait).
5. Le panneau du hub montre la mise à jour n° 81.

## Étape 283 : le sort Résurgence (16/12/2026)

**Ce qu'on a fait**
- 2e sort à effet : **💧 Résurgence** (`acteurs/sorts/resurgence.gd`, données `donnees/sorts/resurgence*.tres`).
  Une source reste 8 s au sol : 1 Mouillé par seconde aux ennemis dans son eau, et une orbe d'eau toutes les 2 s.
- Niveaux inventés : niveau 2 = 10 s, 4 m, une orbe toutes les 1,5 s ; niveau 3 = un jaillissement final (40 dégâts
  et 3 Mouillé).
- `EffetSort` a deux nouveaux outils : `au_sol(point)` (le point du sol où l'on peut marcher le plus proche, pour
  ne pas poser d'orbe dans un pilier) et `ajouter_forme(forme, couleur)` (une forme simple qui brille).
- La source est dessinée en code : une flaque (cylindre très plat et transparent), une colonne d'eau qui ondule et
  « crache », et une bulle qui danse au-dessus.

**Notions apprises**
- **`_physics_process` dans un effet** : la source compte son temps elle-même (8 s), et deux compteurs (`avant_mouille`,
  `avant_orbe`) déclenchent ses actions à intervalles réguliers. En pause, rien ne bouge (le jeu ne l'appelle plus).
- **Transparence animée** : on change le « a » (alpha) de la couleur du matériau à chaque image pour faire apparaître
  et disparaître la flaque en douceur.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Résurgence ». Lancer le sort près des mannequins/ennemis.
2. Une flaque bleue de 3 m apparaît avec une colonne d'eau ; chaque seconde une petite onde, et les ennemis dans l'eau
   gagnent du Mouillé (à 5, les gouttes jaillissent). Toutes les 2 s, une orbe tombe dans la flaque : la ramasser soigne.
3. Après 8 s, la flaque s'efface. « Améliorer le sort » : niveau 2 (10 s, 4 m), niveau 3 (à la fin, un gros
   jaillissement qui fait 40 dégâts).
4. Le panneau du hub montre la mise à jour n° 82.

## Étape 284 : le sort Paratonnerre (16/12/2026)

**Ce qu'on a fait**
- 3e sort à effet : **⚡ Paratonnerre** (`acteurs/sorts/paratonnerre.gd`, données `donnees/sorts/paratonnerre*.tres`).
  Une tige de 8 s : chaque seconde, un éclair tombe dessus et saute sur les 3 ennemis les plus proches (7 m).
- Le paratonnerre se **frappe avec l'arme** : il est dans le même groupe que les murs de glace de la Valseuse
  (`FrappeAuSol.GROUPE_FRAPPABLES`) ; le combat du joueur appelle alors sa fonction `frapper(attaque)`, qui fait
  tomber un éclair de plus.
- Pour éviter la confusion avec ce `frapper(attaque)`, l'outil d'`EffetSort` qui frappe un ennemi s'appelle
  maintenant `frapper_ennemi(...)`.
- Niveaux inventés : niveau 2 = 10 s, 4 ennemis, 14 dégâts ; niveau 3 = un éclair toutes les 0,75 s sur 5 ennemis.

**Notions apprises**
- **Trier une liste** : `liste.sort_custom(func(a, b) -> bool: return ...)` range les ennemis du plus proche au plus
  loin (la petite fonction dit si `a` passe avant `b`) ; puis on enlève ceux en trop avec `pop_back()`.
- **Les groupes comme « contrat »** : le combat du joueur ne connaît pas le paratonnerre ; il frappe tout ce qui est
  dans le groupe des effets frappables et qui a une fonction `frapper`. Un nouveau venu dans le groupe marche donc
  tout seul.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Paratonnerre ». Le lancer au milieu des ennemis/mannequins.
2. Une tige sort du sol, avec un cercle violet de 7 m. Chaque seconde, un éclair tombe sur la pointe, puis sur les 3
   ennemis les plus proches (petits disques violets à leurs pieds, charges de foudre ; à 5 : étourdis).
3. Frapper la tige à l'épée : un éclair part tout de suite (pas plus d'un tous les 0,3 s).
4. « Améliorer le sort » : niveau 2 (4 ennemis, 10 s), niveau 3 (plus rapide, 5 ennemis).
5. Le panneau du hub montre la mise à jour n° 83.

## Étape 285 : le sort Envol, et le héros « piloté » (16/12/2026)

**Ce qu'on a fait**
- 4e sort à effet : **💨 Envol** (`acteurs/sorts/envol.gd`, données `donnees/sorts/envol*.tres`). Le héros bondit de
  8 m par-dessus ennemis et obstacles, intouchable ; à l'atterrissage, une onde de vent repousse tout autour.
- Pour ça, le héros peut maintenant être **piloté par un sort** : `Joueur.pilote`. Tant qu'un effet le pilote, le
  héros ne marche plus lui-même, ne tombe plus, ne peut ni attaquer, ni rouler, ni lancer de sort, et rien ne le
  touche. C'est l'effet qui le place, image par image. Ça servira aussi à la Ruée d'orage et au vol de la Boule de
  feu niveau 3.
- Le modèle du héros est soulevé pendant le saut (`hauteur_du_heros()` de l'effet) ; son vrai corps reste au niveau du
  sol (la caméra ne saute pas).
- Point d'arrivée : le sol où l'on peut marcher le plus proche du point visé (la carte de navigation de la salle) :
  on ne retombe jamais dans un mur ni dans un pilier. Au hub (sans carte), on s'arrête avant le premier mur.
- Niveaux inventés : niveau 2 = 10 m, onde de 5 m, 30 dégâts ; niveau 3 = deux bonds d'affilée.

**Notions apprises**
- **`lerp`** (interpolation) : `depart.lerp(arrivee, avancee)` donne le point à « avancee » du chemin (0 = départ,
  0,5 = milieu, 1 = arrivée). Et `sin(PI × avancee)` fait une bosse : 0 au départ, 1 au milieu, 0 à l'arrivée : la
  hauteur du saut.
- **`_exit_tree()`** : appelée quand le nœud quitte la scène, quelle que soit la raison (fin du saut, changement de
  salle...). On y rend le héros : il ne peut pas rester « piloté » par un effet disparu.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Envol ». Se tourner vers un groupe d'ennemis et lancer le sort.
2. Le héros bondit (8 m) par-dessus les ennemis et les piliers ; pendant le saut, aucun coup ni projectile ne le
   touche. À l'atterrissage : un cercle vert clair, et les ennemis autour sont repoussés (20 dégâts).
3. Viser un mur proche : le héros retombe au bord du sol, jamais dans le mur.
4. « Améliorer le sort » : niveau 2 (plus loin, plus fort), niveau 3 (2 bonds d'affilée).
5. Le panneau du hub montre la mise à jour n° 84.

## Étape 286 : le sort Ruée d'orage (16/12/2026)

**Ce qu'on a fait**
- 5e sort à effet : **⚡ Ruée d'orage** (`acteurs/sorts/ruee_orage.gd`, données `donnees/sorts/ruee_orage*.tres`).
  Le héros fonce tout droit sur 10 m en 0,25 s, intouchable (il est « piloté », comme pour l'Envol), et traverse les
  ennemis : chacun prend 90 dégâts, une seule fois. À l'arrivée, une explosion de foudre de 3 m : encore 90 dégâts.
- Recharge 12 s. Niveau 2 : 12 m, 120 + 120, explosion de 4 m. Niveau 3 : les ennemis traversés sont aussi étourdis.

**Notions apprises**
- **Lancer un rayon en ignorant certaines choses** : `intersect_ray` s'arrête sur le premier objet solide. Pour ne
  garder que les murs (pas les ennemis, pas le sol), on relance le rayon en ajoutant ce qu'il vient de toucher à la
  liste `exclude`, jusqu'à trouver un mur (ou rien).
- **Exceptions de collision** : `add_collision_exception_with()` laisse deux corps se traverser (le héros et les
  ennemis pendant la ruée, comme pour la Traversée de l'épée) ; on les retire à la fin.
- **Une seule fois par ennemi** : un dictionnaire `deja_touches` dont les clés sont les numéros des ennemis
  (`get_instance_id()`).

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Ruée d'orage ». Placer des ennemis en ligne, se tourner vers eux, lancer le sort.
2. Le héros file à travers eux (une boule violette l'entoure) : chacun prend 90. À l'arrivée, un éclair tombe du ciel,
   un cercle violet s'ouvre (3 m) et les ennemis autour prennent encore 90. Un trait de foudre reste sur le chemin.
3. Viser un mur proche : le héros s'arrête juste avant, jamais dedans.
4. Pendant la ruée, aucun coup ni projectile ne le touche.
5. « Améliorer le sort » : niveau 2 (12 m, 120 + 120), niveau 3 (les ennemis traversés sont étourdis : étoiles).
6. Le panneau du hub montre la mise à jour n° 85.

## Étape 287 : la Boule de feu niveau 3 devient un vol (16/12/2026)

**Ce qu'on a fait**
- Le niveau 3 de la Boule de feu est maintenant un **sort à effet** (`acteurs/sorts/vol_de_feu.gd`, classe `VolDeFeu`) :
  le héros s'envole 5 s, intouchable (il est « piloté », comme pour l'Envol et la Ruée d'orage).
- Pendant le vol, les commandes de déplacement (clavier, manette, joystick du téléphone) ne bougent plus le héros mais
  un **curseur** au sol (un cercle de la taille de l'explosion). Le héros regarde toujours le curseur.
- Le bouton du sort **tire** l'attaque de la Boule de feu 3 (la grande boule, ses 2 boules en orbite, la grande
  explosion, le sol en feu, les 3 éclats) du ciel vers le curseur. 3 tirs au plus (on les voit tourner au-dessus de la
  tête du héros). Après le dernier tir ou au bout des 5 s, il retombe ; la recharge de 12 s démarre à l'atterrissage.
- Les projectiles ont 3 nouveaux réglages : `traverse_les_murs` (les murs et piliers ne les arrêtent plus),
  `portee_imposee` (ils vont jusqu'au point visé) et `explose_en_fin_de_course` (ils explosent en y arrivant au lieu
  de disparaître). Les éclats partent toujours à plat (sinon, venus d'un tir qui descend, ils s'enfonceraient dans le sol).
- Pendant le vol, le bouton du sort ne montre pas de recharge (on peut tirer) : `EffetSort.bouton_pris()`.

**Notions apprises**
- **Un vecteur en 3D pour viser du haut vers le bas** : `cible - depart` donne la flèche qui va du héros (en l'air) au
  curseur (au sol) ; `.normalized()` la ramène à une longueur de 1 (la direction), `.length()` donne la distance.
- **`limit_length(max)`** : raccourcit un vecteur trop long, sans changer sa direction (le curseur ne s'éloigne pas à
  plus de 11 m).
- **`top_level`** : un nœud enfant qui ne suit plus son parent (le curseur est un enfant de l'effet, mais il se
  déplace tout seul).

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Boule de feu », puis « Améliorer le sort » deux fois (niveau 3).
2. Lancer le sort : le héros s'élève et flotte ; un cercle orange apparaît devant lui au sol, et 3 petites boules
   tournent au-dessus de sa tête.
3. Bouger (ZQSD / flèches / joystick) : le héros reste en l'air, c'est le cercle qui bouge (pas sous ses pieds, pas à
   plus de 11 m).
4. Appuyer sur le bouton du sort : une boule de feu (avec ses 2 boules en orbite) part du héros et descend sur le
   cercle, même s'il y a un pilier ou un mur entre les deux : grande explosion, sol en feu, 3 éclats. Une boule de
   moins au-dessus de la tête.
5. Après le 3e tir, le héros retombe ; sans tirer, il retombe au bout de 5 s. La recharge (12 s) commence seulement à
   ce moment-là. Pendant le vol, aucun ennemi ne peut le toucher.
6. Le panneau du hub montre la mise à jour n° 86.

## Étape 288 : le sort Rouquine (16/12/2026)

**Ce qu'on a fait**
- Nouveau sort de feu **✨ Rouquine** (`acteurs/sorts/rouquine.gd`, données `donnees/sorts/rouquine*.tres`) : une petite
  fée de feu aux cheveux roux vole près de l'épaule du héros 8 s et tire chaque seconde une petite boule de feu
  (8 dégâts) sur l'ennemi le plus proche. Recharge 20 s, qui démarre quand la fée disparaît.
- Si le héros est touché, la fée disparaît. Pour le savoir, le héros a un nouveau **signal** `coup_recu`, émis quand
  il encaisse vraiment un coup (pas pendant une roulade ou une protection).
- C'est une invocation : l'Os du compagnon la renforce (dégâts et rythme × 1,2).
- Niveau 2 : 12 s, et toutes les 4 s un champ électrique autour d'elle (30 dégâts, Sonné, 3 charges de foudre).
- Niveau 3 : 16 s, un tir toutes les 0,5 s, champ de 60 dégâts et 5 charges, et toutes les 8 s une colonne de feu
  (300 dégâts) sous chaque ennemi à moins de 6 m du héros.

**Notions apprises**
- **Un signal à soi** : `signal coup_recu(coup: Coup)` déclare un « message » que le héros envoie avec
  `coup_recu.emit(coup)`. La fée s'y abonne avec `connect()` et se désabonne (`disconnect()`) en partant : le héros
  n'a pas besoin de savoir qu'une fée existe.
- **Suivre en douceur** : `global_position.lerp(voulu, 6 × delta)` rapproche la fée de sa place un peu à chaque image,
  ce qui donne un mouvement souple (elle « rattrape » le héros).
- **Une boucle « tant que »** (`while`) pour les événements réguliers : si une image dure longtemps, aucun champ ni
  aucune colonne prévus n'est sauté.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Rouquine ». Lancer le sort : une petite fée orange apparaît près de l'épaule du
   héros et le suit.
2. Faire apparaître des ennemis : elle tire une petite boule de feu chaque seconde sur le plus proche (8 dégâts).
3. Se laisser toucher par un ennemi : la fée disparaît dans une gerbe d'étincelles, et la recharge (20 s) commence.
   Une roulade qui esquive le coup ne la fait pas disparaître.
4. « Améliorer le sort » : niveau 2 (toutes les 4 s, un cercle violet et des petits éclairs : 30 dégâts, les ennemis
   sont sonnés et prennent 3 charges de foudre). Niveau 3 : tirs 2 fois plus rapides, champ de 60, et à 8 s puis
   16 s, des colonnes de feu jaillissent sous les ennemis proches (300 dégâts).
5. Le panneau du hub montre la mise à jour n° 87.

## Étape 289 : le sort Âme sœur (16/12/2026)

**Ce qu'on a fait**
- Nouveau sort **neutre** **💜 Âme sœur** (`acteurs/sorts/invocation_ame_soeur.gd`, données `donnees/sorts/ame_soeur*.tres`) :
  il invoque **Âme sœur** (`acteurs/allies/ame_soeur.gd`), une magicienne alliée (le modèle du mage, repeint en lilas
  et or : `mage_ame_soeur_texture.png`) qui reste **jusqu'à sa mort** et suit le héros de salle en salle.
- Elle a la moitié des PV max du héros et suit sa vitesse d'attaque. Elle tire un combo de 4 coups à distance
  (`donnees/allies/ame_soeur/`) : 2 coups au niveau 1, 3 au niveau 2, 4 au niveau 3.
- Tant qu'elle est là, le bouton du sort **échange les places** du héros et d'Âme sœur (toutes les 10 s) : une
  explosion de 50 éclate là où était le héros. La recharge du sort (30 s) ne démarre qu'à sa mort.
- Niveau 2 : explosion 2 fois plus grande ; **Bouclier** (`BouclierAme`) qui bloque le premier coup reçu, posé sur
  elle et sur le héros quand l'un des deux passe à 50 % de PV (au plus toutes les 20 s).
- Niveau 3 : explosion de 100 ; **Météorite** (`MeteoriteAme`, 250 dégâts) toutes les 15 s.
- Un ennemi vaincu par un allié compte maintenant pour le héros de façon générale (`Ennemi._joueur_vainqueur()` lit
  la variable `joueur` de l'allié).

**Notions apprises**
- **Un nœud qui survit au changement de salle** : les effets des sorts sont dans le groupe « pieges », vidé à chaque
  nouvelle salle. L'invocation d'Âme sœur s'en retire (`remove_from_group`) pour rester ; l'alliée elle-même est un
  enfant du héros (comme Buddy), donc elle voyage avec lui.
- **`top_level = true`** : un nœud enfant qui ne suit PAS les mouvements de son parent (Âme sœur est rangée sous le
  héros mais marche seule).
- **Une fonction `static`** (`BouclierAme.absorber(...)`) : on l'appelle sans créer d'objet ; pratique pour partager
  la même règle entre le héros et Âme sœur.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre : « Sort : Âme sœur ». Lancer le sort : une magicienne lilas apparaît à côté du héros, avec
   une barre de vie et son nom au-dessus de la tête.
2. Faire apparaître des ennemis : elle s'approche à portée et tire des traits lilas (2 coups puis une petite pause).
3. Relancer le sort : le héros et Âme sœur échangent leurs places (un trait de lumière les relie) et une explosion
   (50) éclate là où était le héros. Relancer tout de suite : « Échange dans … s ».
4. Laisser les ennemis la vaincre : « Âme sœur est tombée », puis la recharge de 30 s démarre sur l'icône du sort.
5. « Améliorer le sort » pendant qu'elle est là : « Âme sœur niv. 2 ! », elle gagne son 3e coup (un éventail) ;
   descendre sous la moitié des PV : une bulle lilas (Bouclier) apparaît sur vous deux, et le prochain coup reçu est
   « Bloqué ! ». Niveau 3 : 4e coup (une grosse orbe qui explose) et une Météorite toutes les 15 s (un cercle lilas au
   sol, puis la pierre tombe : 250 dégâts).
6. Passer une porte : elle disparaît pendant le fondu puis réapparaît à côté du héros dans la nouvelle salle.
7. Le panneau du hub montre la mise à jour n° 88.

## Étape 290 : marcher en attaquant, réglages de sorts (16/12/2026)

**Ce qu'on a fait**
- **Marcher pendant une attaque** : pendant un coup, le héros avance encore, à la moitié de sa vitesse
  (`CombatJoueur.DEPLACEMENT_EN_ATTAQUE` = 0,5, `_facteur_deplacement()`). Avant, il était presque immobile.
  Ce ralentissement passe par `Joueur.facteur_vitesse`, que le Transformateur et la Surcharge ne lisent pas : leurs
  bonus restent entiers.
- **Boule de feu** : recharge 14 s au lieu de 12 (les 3 niveaux).
- **Boule de feu niveau 3** : la caméra suit le curseur pendant le vol (`CameraSuiveuse.suivre_un_point()`), le
  curseur va 50 % plus vite, et chaque utilisation en plus du sort (objets, cartes) devient 1 tir et 1 s de vol en
  plus, à chaque lancer (nouveau réglage `Sort.utilisations_dans_l_effet`).
- **Plasma** : le rayon fait 33,25 dégâts au lieu de 66,5.
- **Ruée d'orage** : 5 m au lieu de 10 (6 m au lieu de 12 au niveau 2 et 3).

**Notions apprises**
- **Un réglage « case à cocher »** (`@export var ... : bool`) dans une ressource : on change le comportement d'UN
  sort précis (ici la Boule de feu niv. 3) sans toucher aux autres, en cochant la case dans son fichier `.tres`.
- **Une fonction `static` qui trouve la caméra** : `get_viewport().get_camera_3d()` donne la caméra qui filme ; avec
  `as CameraSuiveuse`, on vérifie que c'est bien la nôtre avant de lui dire quoi suivre.
- **`maxf(a, b)`** : garde la plus grande des deux valeurs (un coup qui permettait déjà d'aller plus vite garde
  sa vitesse).

**Comment tester (éditeur Godot)**
1. Salle d'essai : marcher (flèches / joystick) en enchaînant les coups du combo : le héros continue d'avancer,
   plus lentement. Faire pareil avec la spéciale et l'attaque chargée.
2. Pupitre : « Sort : Boule de feu », lancer : l'icône montre 14 s de recharge.
3. Pupitre : « Améliorer le sort » deux fois (niveau 3), lancer : pendant le vol, la caméra suit le cercle au sol,
   qui va plus vite qu'avant ; à l'atterrissage, la caméra revient sur le héros.
4. Prendre une ou deux fois Focus (ou l'objet d'utilisation du sort), relancer : une boule de réserve en plus par
   prise au-dessus du héros, et 1 s de vol en plus ; l'icône du sort reste à 1 utilisation.
5. Plasma (cartes Feu 7 + Foudre 7 puis Blaster) : le rayon fait 33 dégâts. Ruée d'orage : la ruée est 2 fois
   plus courte.

## Étape 291 : réglages de sorts, attente de l'échange affichée (17/12/2026)

**Ce qu'on a fait**
- **Ruée d'orage** : 7 m au lieu de 5 (8 m au lieu de 6 aux niveaux 2 et 3).
- **Rouquine** : ses boules de feu font 12 dégâts (au lieu de 8), son champ électrique 60 (au lieu de 30 au
  niveau 2). Ses tirs sont plus fins : boule plus petite (× 0,3 au lieu de × 0,45), traînée et éclat d'impact
  réduits (nouveau réglage `Projectile.taille_impact`).
- **Âme sœur** : tous ses coups font 2 fois plus de dégâts (traits 28, éventail 3 × 20, orbe 80, Météorite 500).
- **Attente de l'échange** : tant qu'Âme sœur est là, le bouton du sort sert à échanger les places, une fois toutes
  les 10 s. Cette attente s'affiche maintenant sur l'icône du sort (part sombre + secondes), comme une recharge.
  Un nouveau crochet `EffetSort.attente_du_bouton()` la donne ; `LanceurSort.attente_affichee()` choisit quoi
  montrer (l'attente de l'effet, ou la vraie recharge) pour l'icône ET le bouton tactile.

**Notions apprises**
- **`Vector2` pour rendre deux nombres d'un coup** : `attente_du_bouton()` rend (secondes restantes, durée
  entière) ; on lit `attente.x` et `attente.y`. `Vector2.ZERO` veut dire « rien à montrer ».
- **Une seule fonction pour deux affichages** : l'icône (ordinateur) et le bouton tactile (téléphone) demandent
  tous les deux à `LanceurSort.attente_affichee()` : on ne recopie pas la même logique à deux endroits.
- **Les particules ne suivent pas la taille de leur parent** : la traînée d'un projectile rapetissé garde sa taille ;
  on réduit donc à la main `scale_amount_min` / `scale_amount_max` de son `CPUParticles3D`.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre « Sort : Ruée d'orage » : la ruée va un peu plus loin (7 m).
2. Pupitre « Sort : Rouquine » : les tirs de la fée sont plus fins ; les chiffres affichent 12. Monter le sort au
   niveau 2 (« Améliorer le sort ») : le champ électrique fait 60.
3. Pupitre « Sort : Âme sœur », lancer : ses traits font 28. Relancer le sort (échange de places) : l'icône du sort
   (en bas à droite, ou le bouton Sort au tactile) s'assombrit et compte 10 s ; quand elle se rallume, un nouvel
   échange est possible.

## Étape 292 : Âme sœur tire de loin, esquive et se téléporte (17/12/2026)

**Ce qu'on a fait**
- **Elle garde ses distances** : quand un ennemi est à moins de 4 m d'elle, elle recule (vers le héros si elle
  s'en est trop éloignée) avant de tirer ; si elle est coincée (mur), elle tire quand même au bout de 1,5 s.
- **Elle esquive** : un nouveau petit script, `EsquiveAme`, regarde à chaque image ce qui la menace :
  un tir ennemi qui fonce sur elle, un cercle de boss annoncé sous ses pieds (`FrappeAuSol`), un ennemi tout près
  qui prépare un coup qui peut l'atteindre, un tireur qui la vise. Il rend la direction où fuir.
- **Sort de déplacement** : si c'est prêt (toutes les 6 s), elle se **téléporte à 5 m** dans cette direction
  (éclat lilas au départ, trait de lumière, cercle à l'arrivée). Sinon, elle court de côté un court instant.
  La téléportation sert aussi quand un ennemi se colle à elle.

**Notions apprises**
- **Séparer « décider » et « agir »** : `EsquiveAme` ne bouge rien, il répond à une question (« où fuir ? ») ;
  `AmeSoeur` fait le mouvement. Chaque script reste court et facile à relire.
- **Le produit scalaire `dot()`** : `vers_elle.dot(sens_tir)` dit si le tir vient vers elle (positif) ou
  s'éloigne (négatif) ; et ce qui reste après avoir retiré cette part donne l'écart entre elle et la ligne du tir.
- **`map_get_closest_point()`** : le point du sol navigable le plus proche ; s'il est loin du point voulu, c'est
  qu'un mur est là : on essaie un autre angle (liste `ANGLES_SAUT`).

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre « Sort : Âme sœur », lancer, puis faire apparaître quelques ennemis (menu des outils).
2. Regarder Âme sœur : quand un ennemi s'approche d'elle, elle recule, puis tire.
3. Quand un ennemi au corps à corps prend son élan près d'elle, ou qu'un archer tire vers elle : elle disparaît
   dans un éclat lilas et réapparaît 5 m plus loin (un trait relie les deux places). Juste après (moins de 6 s),
   elle s'écarte en courant au lieu de se téléporter.
4. Essayer contre un boss (menu des outils) : elle sort des cercles annoncés au sol.

## Étape 293 : les Sanctuaires d'Âme sœur (17/12/2026)

**Ce qu'on a fait**
- Le sort Âme sœur passe au **niveau 3 au niveau 20 du héros** (le jeu propose seulement « Améliorer le sort »).
  À ce niveau, Âme sœur a un nouveau sort : les **Sanctuaires**.
- Pendant un combat (un ennemi près du héros), toutes les 20 s au plus, elle pose **2 zones rondes de 5 m de large**
  (rayon 2,5 m) : une sous le héros, une sous elle (au moins 4,5 m plus loin si elle est collée au héros).
  Elles durent **8 s**.
- Dedans, le **héros**, **Buddy** et **Âme sœur** ne perdent pas de vie : `SanctuaireAme.protege(corps)` est
  demandé au tout début de `recevoir_coup` et de `subir_degats_statut`. Le bord de la zone brille quand elle
  protège quelqu'un.

**Notions apprises**
- **Un groupe pour retrouver des nœuds** : chaque sanctuaire s'ajoute au groupe `sanctuaires_ame` ;
  `protege()` les parcourt avec `get_nodes_in_group()` sans avoir à les garder dans une liste.
- **Deux groupes à la fois** : il est aussi dans `pieges`, que la partie vide à chaque changement de salle.
- **Un cylindre « ouvert »** (`cap_top = false`, `cap_bottom = false`) avec `CULL_DISABLED` : un voile de lumière vu
  de l'intérieur comme de l'extérieur.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre « Sort : Âme sœur », puis « Améliorer le sort » deux fois (niveau 3). Lancer le sort.
2. Faire apparaître des ennemis : Âme sœur crie « Sanctuaires ! », deux cercles lilas et dorés s'ouvrent au sol.
3. Rester dans un cercle et se laisser frapper : la barre de vie ne bouge pas, le bord du cercle brille. Sortir du
   cercle : les coups font de nouveau perdre des PV. Les cercles disparaissent au bout de 8 s, et reviennent 20 s
   après la pose précédente (s'il y a encore des ennemis).

## Étape 294 : la Rouquine relancée et ses niveaux de fée (17/12/2026)

**Ce qu'on a fait**
- Quand le sort Rouquine a **plusieurs utilisations** (objets, cartes), appuyer sur le bouton du sort pendant que la
  fée est là la **relance** : le héros regagne **10 % de ses PV max**, la fée reste **8 s de plus**, attaque
  **15 % plus vite** et gagne **un niveau de fée** (4 au plus ; elle grandit un peu à chaque niveau).
- Niveau de fée 2 : **éclairs** sur les ennemis proches toutes les 2 s. Niveau 3 : **10 gouttes** d'eau toutes les
  5 s. Niveau 4 : **🐸 Métamorphose** toutes les 8 s : un ennemi (jamais un boss) devient une grenouille 4 s ; il
  n'attaque plus et prend deux fois plus de dégâts.
- `LanceurSort.depenser_une_utilisation()` : ce qui se passe quand une utilisation part (compteur, signal pour le
  Typhon et le Focus, éclat, recharge). `lancer()` l'appelle, et la Rouquine aussi pour sa relance.

**Notions apprises**
- **Découper un script** : les pouvoirs des niveaux de fée sont dans `PouvoirsRouquine`, un simple objet
  (`RefCounted`) gardé par la Rouquine, qui lui passe à chaque image le temps écoulé (« pas »).
- **Un compte à rebours plutôt qu'une date fixe** : avant, le champ électrique partait à 4 s, 8 s, 12 s… du début.
  Maintenant, `avant_champ` diminue de `pas` à chaque image : si la fée attaque plus vite, le compte à rebours
  descend plus vite. La petite marge `TOLERANCE` évite qu'un calcul arrondi fasse rater le dernier champ.
- **Un effet qui accompagne un statut** (`Statut.scene_pendant`) : la grenouille est une scène posée sur l'ennemi
  tant que le statut dure ; quand elle s'en va (`_exit_tree`), elle remet le corps de l'ennemi visible.
- **Trier une liste avec une fonction** : `sort_custom(func(a, b): return ...)` range les ennemis du plus proche au
  plus loin.

**Comment tester (éditeur Godot)**
1. Salle d'essai, pupitre « Sort : Rouquine ». Prendre un objet qui donne des utilisations en plus du sort (ou
   « Améliorer le sort » puis l'objet), et faire apparaître des ennemis.
2. Lancer le sort : la fée apparaît. Appuyer de nouveau sur le bouton du sort : « +N PV » sur le héros,
   « Rouquine niv. 2 ! » sur la fée, qui grandit un peu. Des éclairs tombent sur les ennemis proches toutes les 2 s.
3. Relancer encore (niveau 3) : toutes les 5 s, 10 gouttes d'eau tournent autour d'elle puis filent vers les ennemis.
4. Relancer encore (niveau 4) : toutes les 8 s, « Pouf ! » : un ennemi devient une grenouille verte qui sautille ;
   il ne frappe plus et perd ses PV deux fois plus vite. 4 s plus tard, second « pouf » : il reprend sa forme.
5. Si plus aucune utilisation n'est prête, le bouton montre la recharge (elle démarre quand la fée part).

## Étape 295 : les attaques de poussée (18/12/2026)

**Ce qu'on a fait**
- Une nouvelle **catégorie d'attaques des ennemis** : la case « Poussee » d'une `Attaque` (groupe « Dégâts »). Le coup
  qu'elle fabrique la recopie (`Coup.poussee`).
- Un héros touché par un tel coup est **projeté 6 m en arrière**. Sans obstacle, il glisse et se rattrape. Contre un
  obstacle (tout sauf un ennemi), il s'écrase dos au mur, tombe à plat ventre en **exactement 0,5 s**, reste un
  instant au sol et se relève : **étourdi 1 s** en tout. Il est intouchable jusqu'à ce qu'il soit relevé.
- Tout est dans `acteurs/joueur/projection_joueur.gd` (`ProjectionJoueur`) : la vitesse du vol, la détection du mur,
  les phases (VOL, CHOC, AU_SOL, RELEVE) et la pose du modèle. Le héros en garde un dans `Joueur.projection`
  (null = pas projeté), et chaque endroit qui refuse d'agir (marche, attaque, roulade, sort) le vérifie.
- `ModeleAnime.pivoter_en_avant(..., en_boule = false)` : faire basculer le modèle sans le rapetisser (la roulade,
  elle, le met en boule) ; `ModeleAnime.figer(nom, part, duree)` : montrer une image précise d'une animation.
- En coop : le coup de poussée passe par le serveur (`_etre_blesse` reçoit `poussee`), et le signal
  `Joueur.projete(phase)` est envoyé aux coéquipiers, qui rejouent la même pose (`Coequipier`).
- Salle d'essai : bouton **« Poussée : oui/non »** (menu des outils, avec les ennemis).
- Gardés en tête, pas encore faits (voir DESIGN.md) : les ennemis **« protégés »** (bouclier cassé seulement par une
  attaque chargée ou spéciale, puis « groggy » 1,5 s) avec le **Porte-dalle** et son Rempart, et le
  **Phoque-bélier**, qui aura des attaques de poussée.

**Notions apprises**
- **Les contacts d'un déplacement** : après `move_and_slide()`, `get_slide_collision_count()` et
  `get_slide_collision(i)` donnent chaque chose touchée pendant ce pas. `get_collider()` dit QUI (un ennemi ? un
  mur ?), `get_normal()` dit dans quel sens est la surface touchée (une flèche qui sort de la surface).
- **Le produit scalaire** (`dot`) compare deux directions : 1 = même sens, 0 = à angle droit, -1 = face à face.
  Si la normale du mur et le sens du vol sont presque face à face (moins de -0,3), on fonce DANS le mur ; sinon, on
  ne fait que le frôler de côté. Et une normale qui monte (`y` > 0,5), c'est le sol.
- **Une distance exacte avec une vitesse qui baisse** : partir à `2 × 6 / 0,7` ≈ 17 m/s et ralentir régulièrement
  jusqu'à 0 en 0,7 s fait parcourir exactement 6 m (l'aire d'un triangle : base × hauteur ÷ 2). On prend la vitesse
  au MILIEU de chaque pas pour que le compte tombe juste.
- **Vérifier une pose sans lancer le jeu** : avec Blender (l'outil de l'atelier 3D), on a posé le chevalier comme le
  jeu le fait, à plusieurs instants, et mesuré son point le plus bas. Couché à 90°, sa grosse tête passait 60 cm
  sous le sol : d'où l'inclinaison de 72° et les bras tendus (image « Cheer » de ses animations).

**Comment tester (éditeur Godot)**
1. Ouvrir la salle d'essai, ouvrir le menu des outils et cliquer **« Poussée : non »** : il devient
   **« Poussée : oui »** (« Tous les coups des ennemis poussent le héros. »). Garder « Invincible : non ».
2. Faire apparaître un ennemi (ex. l'ennemi de base), fermer le menu, et le laisser frapper **loin des murs** : le
   héros part 6 m en arrière, penché, puis se rattrape sur ses pieds, sans tomber. Il peut rejouer tout de suite.
3. Se mettre **dos à un mur ou à un pilier**, l'ennemi devant : le héros s'écrase contre le mur (l'écran tremble,
   poussière, « Étourdi ! »), tombe en avant à plat ventre, puis se relève. Pendant ce temps, rien ne le touche et
   les boutons ne font rien ; 1 s après le choc, il reprend la main.
4. Se mettre entre deux ennemis : un ennemi dans le dos ne fait PAS tomber le héros (il glisse contre lui).
5. Recliquer « Poussée : oui » pour revenir aux coups normaux.

## Étapes 296 à 298 : les premiers modèles de l'atelier 3D dans le jeu (18/12/2026)

**Ce qu'on a fait**
- **Étape 296** : le Loup-garou a son propre modèle (une vraie tête de loup), fait dans l'atelier 3D
  (`modeles/creatures/loup_garou.glb`). Ses yeux brillent dans le fichier : quand le boss s'énerve et brille, ses
  yeux gardent leur propre lueur (`ModeleAnime.materiaux_lumineux`).
- **Étape 297 : le Porte-dalle** (Ruines, monde 1), le premier ennemi **« protégé »**. Sa dalle de pierre bloque
  tous les coups (« Bloqué »), de tous les côtés ; seule une **attaque chargée ou spéciale** la casse : il est alors
  **Groggy 1,5 s** (un statut à lui, ce n'est pas l'Étourdi), puis se bat sans dalle et en reprend une 10 s plus tard.
  **Rempart** : s'il y a des archers, il plante sa dalle comme un mur de 8 s ; les archers courent se cacher derrière,
  et lui aussi. Une attaque chargée ou spéciale casse le mur, un coup de vent le renverse.
- **Étape 298 : le Phoque-bélier** (Glacier, monde 2). Il se jette sur le ventre et **glisse** à 10 m/s (3 s au
  plus) : c'est une **attaque de poussée** (étape 295). Il **rebondit 2 fois** sur les murs puis s'arrête, laisse
  une **traînée de verglas** (4 s), et un **coup de vent le dévie**.
- Les modèles du Porte-dalle et du Phoque-bélier ont été construits à partir des scripts de l'atelier 3D
  (`construire.py` de chaque créature) : ils n'étaient pas encore marqués « validé » là-bas.

**Notions apprises**
- **Un objet accroché à un os** : la dalle est un fichier à part (`porte_dalle_dalle.glb`) accroché à l'os « dalle »
  du squelette par un `BoneAttachment3D` : elle suit les animations (le coup, le Rempart). Pour la « lâcher », on
  cache simplement ce nœud, et le mur planté est une autre copie de la même dalle.
- **Un statut qui sert de message** : en coop, un statut posé sur la copie d'un ennemi (le « miroir » du téléphone)
  est envoyé au serveur. Le statut « Sans dalle » (invisible, 0,1 s) ne fait rien d'autre que dire au serveur « sa
  dalle est perdue » ; « Dévié » dit « un coup de vent l'a dévié ».
- **Le rebond d'une bille** : `sens.bounce(normale)` renvoie la direction après un rebond sur une surface (comme une
  balle de billard) ; la normale vient des contacts du `move_and_slide()` (voir l'étape 295).
- **Une sous-classe pour changer un détail** : `TraineeVerglas` hérite de `PlaqueVerglas` (la glace de la Valseuse)
  et ne change que deux choses (pas d'annonce, pas d'effet d'impact) : tout le reste (le héros qui glisse, le feu
  qui fait fondre, la copie en coop) est repris sans rien réécrire.

**Comment tester (éditeur Godot)**
1. Fermer Godot avant de récupérer la mise à jour (de nouvelles classes : `PorteDalle`, `RempartDalle`,
   `PhoqueBelier`, `TraineeVerglas`), puis le rouvrir.
2. Salle d'essai, menu des outils : faire apparaître un **Porte-dalle**. Le frapper avec les coups normaux :
   « Bloqué », aucun dégât. Faire une **attaque chargée** (ou la spéciale) : « Dalle brisée ! », il titube (Groggy)
   1,5 s ; le frapper normalement : les coups passent. 10 s plus tard : « Nouvelle dalle ».
3. Faire apparaître **un ou deux archers** puis un Porte-dalle, et se tenir à 5-10 m : il plante sa dalle (un mur),
   les archers viennent se cacher derrière. Frapper le mur : « Bloqué » ; attaque chargée : « Brisé ! » ; un coup ou
   un sort de vent (Bourrasque) : « Renversé ! », le mur tombe à plat.
4. Faire apparaître un **Phoque-bélier** et s'éloigner à 6-10 m : un couloir apparaît au sol, il se jette sur le
   ventre et glisse ; touché, le héros est projeté (et tombe s'il heurte un mur). Il rebondit sur les murs (2 fois)
   puis s'arrête, et laisse des plaques de glace où le héros glisse. Un coup de vent pendant la glissade : « Dévié ! ».
5. Le Loup-garou (boss du Glacier) : son nouveau modèle, debout, avec sa tête de loup.

## Étapes 299, 300 et 401 à 403 : le lot du 18/12/2026

**Ce qu'on a fait**
- **Étape 299 (réglages)** : Blaster +20 % ; un malus qui dure (brûlure, poison...) laisse toujours 1 PV au héros ;
  Ruée d'orage : recharge 20 s ; courbe d'expérience plus raide (fin de partie vers le niveau 24) ; Combat doré :
  +200 or à la fin au lieu de l'or × 4 ; Volcan plus clair, ennemis +20 % de dégâts, boss +50 % de PV ; Résurgence :
  flaque +1 m de diamètre aux niveaux 2 et 3.
- **Étape 300 (foudre)** : la Ruée d'orage niv. 2-3 foudroie les ennemis frôlés (1 m) ; Kirin 2 laisse un **Sol
  chargé** tous les 2 foudroiements (+20 % de dégâts de foudre dedans) ; nouvel objet **💧 Pluie d'orage** (une orbe
  d'eau tous les 10 éclairs).
- **Étape 401** : les ennemis **accusent les coups** : flash blanc plus court, étincelles à la couleur de l'élément,
  recul animé (pour tous les ennemis, avec ou sans modèle) et tremblement.
- **Étapes 402-403** : l'élément **🔥💧 Ébullition** (Feu 7 + Eau 7) et ses deux cartes, **une seule à choisir** :
  **🏹 The Lover** (appelé par le sort : il se met à l'abri, crée un Lien d'amour qui soigne et renforce, ou tire la
  Flèche du cataclysme) et **🛡 The Loved** (il provoque les ennemis proches puis pose une zone de soin, toutes les 15 s).
- **Numérotation** : les étapes 301 à 400 sont réservées à la copie de Nicolas ; on continue donc à **401**.

**Notions apprises**
- **Un statut qui ne vaut que pour un élément** : `Statut.element_des_degats_recus` : le « +20 % de dégâts subis »
  du Sol chargé ne compte que si le coup porte la foudre. Le composant `Statuts` reçoit les éléments du coup.
- **Une animation « par-dessus »** : le recul des ennemis ne touche que la position du modèle 3D (ou un petit
  décalage du corps), jamais le déplacement de l'ennemi : il s'ajoute à ce que font déjà les autres animations,
  sans les gêner. C'est un « ressort » : l'écart revient tout seul à 0.
- **Une classe de base et des « crochets »** : `CompagnonAmour` fait tout ce qui est commun (vie, barre, coups reçus,
  mort, suivre le héros, changer de salle) ; The Lover et The Loved ne remplacent que quelques fonctions (`_agir()`,
  `_construire_corps()`, `_degats_recus()`...). Comme les ennemis avec `Ennemi`.
- **Une machine à états** : The Lover passe d'un état à l'autre (ABRI → CANALISE_LIEN → LIEN → REPOS → ABRI...),
  avec un compteur de temps remis à 0 à chaque changement. Chaque état dit ce qu'il fait et quand il s'arrête.
- **Des cartes incompatibles** : `bonus_incompatibles` n'est écrit que dans `the_loved.tres` ; le jeu vérifie dans
  les deux sens.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant de récupérer la mise à jour** (beaucoup de nouvelles classes : `SolCharge`, `ObjetOrbeEclairs`,
   `ReactionCoup`, `SoinAllies`, `CompagnonAmour`, `TheLover`, `TheLoved`, `FlecheCataclysme`, `AppelCompagnon`,
   `Provocation`, `ZoneSoinAmour`...), puis le rouvrir.
2. Salle d'essai : frapper un ennemi avec l'épée, puis avec un coup de feu ou de foudre : il flashe en blanc, des
   étincelles de la couleur de l'élément jaillissent, il se penche en arrière et tremble.
3. Menu des outils : prendre la carte **The Lover** (catégorie Ébullition), puis lancer son sort : l'ange rose arrive.
   Se faire toucher : il s'éloigne des ennemis, canalise 2 s (une boule rose grossit) et un lien rose le relie au héros
   (+10 PV par seconde, « Lien d'amour » au-dessus du héros). Avec tous ses PV : il canalise 3 s (boule dorée) et tire
   une grande flèche rose vers l'ennemi le plus solide.
4. Prendre plutôt **The Loved** (dans une nouvelle salle d'essai) : il arrive tout de suite. Faire apparaître des
   ennemis : « Provocation ! », une onde rouge, un « ! » sur chaque ennemi, qui ne vise plus que lui (bulle rose) ;
   4 s plus tard, un disque rose de soin au sol pendant 6 s.
5. Dans une vraie partie : un Combat doré donne « +200 🪙 » à la fin ; au Volcan, la salle est plus claire.

## Étapes 404 à 407 : le lot du 19/12/2026

**Ce qu'on a fait**
- **Étape 404 (réglages)** : Combat doré = +100 or ; la flèche-cœur de The Lover fait 2 fois les PV max du héros ;
  The Loved ne se téléporte plus quand le héros s'éloigne ; l'Âme sœur n'a qu'une seule utilisation ; les premiers
  niveaux demandent un peu plus d'XP (≈ 2 niveaux de moins à la fin du 1er monde).
- **Étape 405** : une invocation morte (Buddy, The Lover / The Loved, Âme sœur) laisse un **carré de sa couleur** avec
  le chrono de son retour, à côté des carrés des statuts du héros.
- **Étape 406** : les ennemis peuvent être **projetés** : la Boule de feu les envoie à 4 m ; la Ruée d'orage attrape
  le 1er ennemi, le traîne jusqu'au bout et le projette à 5 m. Pas les boss, sauf si le coup les achève.
- **Étape 407** : le **duel du 🪙 Marché noir**, proposé comme seule porte après 7 salles parfaites : un vrai boss
  (6000 PV) qui pare les sorts avec des murs de pierre, lance une pierre traqueuse qui pétrifie, utilise la Ruée
  d'orage et la Boule de feu niv. 3, et canalise Kirin 2 (50 orbes = foudroiement, sauf si on le « break » avec 2000
  dégâts). Butin comme M le Maudit.

**Notions apprises**
- **Un « crochet » qu'on remplace pour changer un comportement** : `CompagnonAmour._se_teleporte_si_trop_loin()`
  renvoie vrai ; The Loved le remplace par une fonction qui renvoie faux. Une seule ligne, sans toucher au reste.
- **Demander plutôt que prévenir** : `RetoursInvocations.du_heros()` regarde à chaque image qui est mort et combien de
  temps il reste (Buddy, compagnon, Âme sœur). Pas besoin que chaque invocation « prévienne » l'interface.
- **Un petit nœud ajouté à la demande** : `ProjectionEnnemi` n'existe sur un ennemi que la 1re fois qu'il est projeté,
  puis il est réutilisé. Le vol utilise la physique du recul (`Ennemi.repousser`) : les murs l'arrêtent tout seuls.
  Une formule de physique : pour parcourir d m en freinant de f, il faut partir à la vitesse √(2 × f × d).
- **Un coup « imparable »** : `Attaque.imparable` → `Coup.imparable` ; le héros ne tente alors ni la Substitution ni
  le Bouclier d'âme. Un réglage dans la donnée plutôt qu'un cas particulier dans le code.
- **Une file d'actions avec un compteur** : le Marché noir tire une action au hasard (jamais 2 fois la même), compte
  ses actions, et au bout de 4 lance Kirin. Un combo de 3 coups compte pour UNE action.
- **Des fonctions qu'on passe en paramètre (Callable)** : la pierre traqueuse et le Kirin du boss reçoivent
  `quand_touche`, `quand_finie`, `quand_brise` : ils ne connaissent pas le boss, ils l'appellent quand il le faut.
- **Remplacer les portes** : `partie._ouvrir_les_portes_suivantes()` choisit les portes normales, puis
  `_proposer_duel()` peut les remplacer toutes par la seule porte du duel.

**Comment tester (éditeur Godot)**
1. **Fermer Godot avant de récupérer la mise à jour** (nouvelles classes : `RetoursInvocations`, `ProjectionEnnemi`,
   `MurPierre`, `PierreTraqueuse`, `KirinMarcheNoir`, `MarcheNoirBoss`, `MarcheNoirDuel`), puis le rouvrir.
2. Salle d'essai, menu des outils : prendre la **Boule de feu** et la lancer sur un ennemi : il s'envole en arrière
   (« Projeté »). Prendre la **Ruée d'orage** : le 1er ennemi touché est poussé devant le héros, puis lancé au bout.
3. Prendre **Buddy**, le laisser se faire battre : un carré de sa couleur avec un chrono apparaît à droite de la barre
   de vie. Pareil avec The Lover / The Loved et l'Âme sœur.
4. Menu des outils : **« Poser : Marche Noir Duel »** pose le PNJ ; lui parler (E ou B) : « … », « … », « !!! »,
   puis le combat commence. On peut aussi poser directement le boss (« Marche Noir Boss » dans la liste des ennemis).
   Lancer un sort à projectile : un mur de pierre se dresse. Esquiver la pierre à lueur violette qui te suit (si elle touche :
   Pétrifié puis Ruée d'orage). Après 4 actions : Kirin, orbes rouges, barre violette sous lui : frapper fort
   (2000 dégâts) pour « BREAK ! ».
5. Dans une vraie partie : après 7 salles parfaites, la seule porte proposée est « Le Marché noir ».

## Étape 408 : le Marché noir plus théâtral (1), l'envol (19/12/2026)

**Ce qu'on a fait**
- Pour sa Boule de feu niv. 3, le Marché noir s'élève **2 fois plus haut** (3,2 m) et fait tomber **8 boules de feu**
  au lieu de 3. Il ne se pose que quand la dernière est tombée.
- **En l'air, il est hors d'atteinte** : les coups, les tirs et les sorts du héros passent sous lui (« Hors d'atteinte »).

**Notions apprises**
- **Remplacer une « question » de la classe de base** : les attaques et projectiles du héros demandent à chaque ennemi
  `peut_etre_touche()`. Le Marché noir la remplace : `return super() and not en_l_air()` = « oui comme d'habitude, sauf
  en l'air ». `super()` appelle la version de la classe parente, puis on ajoute notre condition.
- **Un filet de sécurité** : certains coups touchent sans demander (explosions...). `recevoir_coup` est donc aussi
  remplacé : en l'air, le coup est ignoré.
- **Une phase sans durée fixe** : la phase active de l'envol dure « jusqu'à ce que le dernier tir soit tombé ». La durée
  écrite dans la scène (20 s) n'est plus qu'une sécurité ; c'est le code qui dit quand il redescend.
- **Les textes suivent le corps** : le nœud `Statuts` (noms des brûlures, etc.) est monté avec lui.

**Comment tester (éditeur Godot)**
1. Salle d'essai, menu des outils : « Marche Noir Boss » (ou poser le PNJ « Marche Noir Duel » et lui parler).
2. Dès le début, il s'envole bien plus haut et 8 cercles rouges tombent l'un après l'autre sur toi.
3. Le frapper pendant qu'il est en l'air : « Hors d'atteinte », aucun dégât. Une fois posé, il reprend les coups.

## Étapes 409 à 412 : le Marché noir plus théâtral (2), mise en scène et murs retournés (19/12/2026)

**Ce qu'on a fait**
- **Entrée en scène** (étape 409) : quand le combat commence, tout se fige 2,6 s. La caméra s'approche du Marché noir,
  la salle s'assombrit, ses yeux s'allument en violet, et un grand titre traverse l'écran : « LE MARCHÉ NOIR — Tout a
  un prix », avec des bandes noires de cinéma. Puis la Boule de feu d'ouverture part.
- **Noms des attaques** (étape 410) : le nom de chaque action s'écrit en grand au-dessus de lui (« Pluie de feu ! »,
  « Coupe-bourse ! »...).
- **Envol spectaculaire** (étape 410) : une ombre au sol, un cercle magique de feu qui tourne sous lui, la caméra qui
  recule pendant la pluie de feu, et une onde de choc (sans dégâts) quand il se pose.
- **BREAK magistral et Kirin dramatique** (étape 411) : pendant Kirin, la salle plonge dans le noir, des éclairs
  l'illuminent, et un grand compteur « 23 / 50 » s'affiche. Au BREAK : ralenti, zoom, écran qui tremble, « BREAK ! »
  énorme, et le nuage éclate en gouttes.
- **Retour à l'envoyeur** (étape 412) : une attaque chargée ou la spéciale sur un de ses murs de pierre envoie les
  pierres vers LUI.
- L'arène à lui (bazar de nuit) attend des modèles de l'atelier 3D.

**Notions apprises**
- **Un nœud « metteur en scène »** : tout ce qui se VOIT est dans un script à part (`MiseEnSceneMarcheNoir`), enfant du
  boss. Les règles du combat restent dans `marche_noir_boss.gd` : chaque script garde un seul rôle, et reste lisible.
- **Figer un nœud** : `process_mode = PROCESS_MODE_DISABLED` arrête le héros ET tous ses enfants (son modèle, ses sorts,
  Buddy...). `PROCESS_MODE_INHERIT` le remet en marche.
- **Un CanvasLayer** dessine par-dessus la 3D, à l'écran (titres, compteur, flash). Plus son `layer` est grand, plus il
  est au-dessus (HUD 1, nos textes 5, boîtes de dialogue 6, rideau 90).
- **Le temps réel** : `create_tween().set_ignore_time_scale(true)` : l'animation ne ralentit pas pendant le ralenti du
  break (`Engine.time_scale`). Les gouttes du nuage, elles, tombent au ralenti, exprès.
- **Accrocher un objet à un os** : `BoneAttachment3D` (avec le nom de l'os) suit la tête dans toutes ses animations ;
  les yeux sont ses enfants. Leur place a été mesurée dans le fichier `.glb` du modèle (hauteur du visage, avant de la
  capuche).
- **Un zoom de caméra** : la caméra garde sa direction ; on multiplie seulement sa distance au point suivi (`zoom`).
- **Toujours tout remettre** : `_exit_tree()` (appelée quand un nœud quitte la scène, quelle qu'en soit la raison) rend
  la lumière, la caméra et le héros, même si le boss disparaît au milieu d'un effet.

**Comment tester (éditeur Godot)**
1. FERME Godot avant le Pull, puis rouvre-le (nouvelles classes : `TexteEcran`, `MiseEnSceneMarcheNoir`).
2. Salle d'essai, menu des outils : « Marche Noir Boss » (ou poser le PNJ « Marche Noir Duel » et lui parler).
3. Entrée en scène : le héros ne bouge plus, la caméra s'approche, la salle s'assombrit, ses yeux violets s'allument,
   le titre traverse l'écran ; au bout de 2,6 s tout reprend et « Pluie de feu ! » s'écrit au-dessus de lui.
4. Pendant l'envol : ombre ronde sous lui, cercle de feu qui tourne, la caméra recule ; quand il se pose, l'onde et
   l'écran qui tremble (aucun dégât).
5. Lancer un sort à projectile : « Mur de pierre ! ». Frapper ce mur avec une attaque CHARGÉE (garder le bouton) ou la
   spéciale : « Retour à l'envoyeur ! », les pierres partent vers lui et le blessent. Un coup normal : « Bloqué ».
6. Après 4 actions, « Kirin 2 ! » : salle dans le noir, éclairs, grand compteur en haut. Lui faire 2000 dégâts :
   ralenti, zoom, « BREAK ! » énorme, le nuage éclate en gouttes, il est étourdi 3 s.

## Étapes 413 à 416 : Embrasement niv. 3, Marché noir, entrée des boss, cercles magiques (20/12/2026)

**Ce qu'on a fait**
- **Embrasement niveau 3** (étape 413) : le héros s'envole, les bras levés (pose provisoire : une image figée de
  l'animation « Cheer », en attendant la vraie animation de l'atelier 3D). Un soleil de feu se forme au-dessus de sa
  tête pendant 3 s et avale les Brûlures de toute la salle (50 au plus) : petites flammes qui volent des ennemis vers
  lui, compte affiché. Plus il en avale, plus il grossit (sa taille = la zone qu'il frappera, jusqu'à 5 m) et plus il
  frappe fort (30 à 300 dégâts). Le joystick dirige un cercle au sol ; le bouton du sort le lance plus tôt.
- **Marché noir** (étape 414) : sa Ruée d'orage va toujours jusqu'au héros (à travers ses murs et les piliers) et le
  projette 2 fois plus loin (12 m) ; ses boules de feu partent de lui (plus du ciel), une toutes les 0,5 s, 30 % plus
  vite ; la Pierre traqueuse laisse une traînée de poussière et d'éclats ; Kirin 2 demande 100 orbes, et le
  foudroiement reste mortel.
- **Entrée en scène des boss** (étape 415) : les 8 boss de monde et M le Maudit arrivent comme le Marché noir : héros
  figé, caméra qui s'approche, salle assombrie, onde au sol, titre avec le nom du boss et une phrase à lui.
- **Cercles magiques** (étape 416) : un cercle qui tourne au sol sous ceux qui canalisent (The Lover, le Marché noir
  pendant Kirin et la Pierre traqueuse, le héros pendant le soleil et le vol de la Boule de feu niv. 3), et un plus
  petit sous leur cible.

**Notions apprises**
- **Une valeur entre deux valeurs** : `lerp(a, b, part)` donne `a` quand `part` = 0, `b` quand `part` = 1, et entre
  les deux sinon. Le soleil s'en sert : `part` = Brûlures avalées / 50, pour ses dégâts comme pour sa taille.
- **Faire attendre un ennemi sans toucher à son code** : tant que son `temps_apparition` est plus grand que 0, un
  ennemi « apparaît » encore (il ne bouge pas, ne frappe pas, ne peut pas être touché). L'entrée des boss lui ajoute
  2,8 s, puis remet 0 : une seule ligne pour tous les boss.
- **Une fonction `static` qui « s'invite »** : `EntreeBoss.preparer(boss)` décide toute seule si ce boss a droit à une
  entrée (boss de monde ou Maudit, pas en coop, phrase remplie), et s'ajoute à lui. `boss.gd` n'a qu'une ligne en plus.
- **Passer à travers un mur sans tomber du sol** : au lieu de couper toutes les collisions (le boss tomberait à travers
  le sol), on dit « ignore CE corps-là » (`add_collision_exception_with`) pour chaque obstacle sur sa route, et on
  rend les collisions ensuite.
- **Formes et matériaux partagés** : les cercles magiques et les grains de poussière utilisent une seule forme
  (`static var`) et un matériau par couleur : 50 cercles ne coûtent presque rien de plus qu'un seul.
- **Une traînée qui reste après le projectile** : des particules en `local_coords = false` restent où elles sont
  nées ; à la fin, on les confie à la salle et on arrête d'en créer, puis elles s'effacent toutes seules.

**Comment tester (éditeur Godot)**
1. FERME Godot avant le Pull, puis rouvre-le (nouvelles classes : `SoleilEmbrasement`, `EntreeBoss`,
   `CercleCanalisation`).
2. **Embrasement niv. 3** : salle d'essai, pupitre → donner le sort Embrasement, puis « Améliorer le sort » 2 fois.
   Poser quelques ennemis et les brûler (sort Boule de feu ou cartes de feu). Lancer le sort : le héros s'envole bras
   levés, un cercle magique sous lui, les flammes volent vers le soleil qui grossit ; bouger le joystick (ou ZQSD) :
   le cercle rouge au sol bouge. Au bout de 3 s (ou en appuyant de nouveau sur le sort), le soleil tombe et explose.
3. **Marché noir** : menu des outils → « Marche Noir Boss ». Les boules de feu partent de lui en l'air ; sa Pierre
   traqueuse laisse une traînée, avec un cercle violet sous lui et sous le héros tant qu'elle chasse ; se laisser toucher : la Ruée
   d'orage arrive toujours, même de loin, et projette loin. Kirin : compteur « N / 100 ».
4. **Entrée des boss** : menu des outils → poser un boss (« Roi Cendres », « Vampire »...) ou « Maudit » : le héros
   est figé, la caméra s'approche, onde au sol, grand titre avec sa phrase ; 2,6 s après, tout reprend. Un mini-boss
   (« Titan Magma ») n'en a pas.
5. **Cercles** : The Lover (carte d'Ébullition) : cercle rose sous lui et sous l'allié lié pendant le Lien, cercle
   doré sous l'ennemi visé pendant la Flèche.

## Étapes 417 à 421 : le Taijutsu, une arme à mains nues (20/12/2026)

**Ce qu'on a fait**
- **Nouvelle arme : le Taijutsu** 🥋 (étape 417) : le héros se bat à mains nues (bouclier et épée cachés). À débloquer
  chez la Collectionneuse (80 Essence, après avoir vaincu 150 ennemis), puis à choisir chez le maître d'armes.
- **Rafale** (étape 418, attaque chargée) : tant qu'on garde le bouton appuyé, le héros reste planté sur place, le
  joystick le tourne seulement, et il enchaîne les coups de poing sans s'arrêter.
- **10 coups** (étapes 419 et 420) : Double jab éclair, Balayage lunaire (sans la chute) et Paume du dragon (le combo
  de départ), puis à débloquer : Uppercut céleste (ennemi En l'air), Poing-canon (poing d'énergie qui traverse),
  Crochet-tornade (attire puis frappe autour), Salto fouetté, Retourné acrobatique (« la retournette » : ciseau
  retourné comme au foot, projette à 9 m), Pied volant (bond de 5 m) et Ricochet (rebondit sur 3 ennemis).
- **Spéciales** (étapes 417 et 421) : la **Marque de rappel** (1er appui : une marque au sol ; 2e appui : téléporté
  dessus) et, au choix chez le maître d'armes, la **Prise de lutte** (saisir un ennemi et le lancer sur un autre).
- **Animations** : chaque coup a déjà son nom d'animation (« Taijutsu_Uppercut »...). L'atelier 3D les fera toutes dans
  un seul fichier, `modeles/animations/taijutsu.glb` (commande : `docs/ANIMATIONS_TAIJUTSU.md`) ; en attendant, le
  héros fait un geste de secours.

**Notions apprises**
- **Une scène qui « s'accroche » à un coup** : un coup du Taijutsu peut avoir une `scene_technique`. Quand le coup part,
  le jeu crée cette scène sur le héros ; quand il finit, il la retire. Chaque technique (`TechniqueCoup`) ne remplace
  que les « crochets » qui l'intéressent (`frapper()`, `terminer()`...), comme les ennemis avec `_poursuivre()`. Ainsi,
  un coup spécial = un petit script à part, sans toucher au gros script du combat.
- **Rendre ce qu'on a changé** : une technique peut être coupée à tout moment (roulade, changement de salle...). Tout ce
  qu'elle change (héros invulnérable, collisions retirées, ennemi tenu) est rendu dans `terminer()`, appelé dans tous
  les cas.
- **Une boucle tant qu'un bouton est tenu** : à la fin de chaque frappe de la Rafale, on regarde si le bouton est encore
  appuyé ; si oui, on remet le chrono de la frappe à 0 au lieu de finir le coup.
- **Des animations rangées à part** : un fichier `.glb` peut ne contenir QUE des animations. Le jeu les ajoute à celles
  du modèle (`animations_en_plus`), à condition que le squelette ait les mêmes noms d'os.
- **Un nœud qui suit un ennemi** : `ChuteLutte` est ajouté comme enfant de l'ennemi lancé ; il passe donc juste après
  lui à chaque image et voit s'il a heurté quelque chose (`get_slide_collision`), puis se retire tout seul.

**Comment tester (éditeur Godot)**
1. FERME Godot avant le Pull, puis rouvre-le (nouvelles classes : `TechniqueCoup`, `TechniqueRappel`, `MarqueRappel`,
   `EnLAir`, `TechniqueEnLAir`, `TechniqueProjection`, `ChocTaijutsu`, `TechniqueCrochet`, `TechniquePiedVolant`,
   `TechniqueRicochet`, `TechniquePrise`, `ChuteLutte`).
2. **Débloquer l'arme** : au hub, chez la Collectionneuse, onglet Armes : « Taijutsu » (80 Essence ; « ??? » tant que
   150 ennemis n'ont pas été vaincus). Puis chez le maître d'armes : choisir « Taijutsu ».
3. **Combo** : salle d'essai, poser quelques ennemis (menu des outils). Taper : jab, balayage tout autour, paume qui
   projette (si l'ennemi projeté en heurte un autre : chiffres + Sonné).
4. **Rafale** : garder l'attaque appuyée : le héros ne marche plus, le joystick (ou ZQSD) le tourne, les poings partent
   en boucle jusqu'à ce qu'on lâche.
5. **Marque de rappel** : spéciale une 1re fois (cercle bleu au sol), s'éloigner, spéciale une 2e fois : fumée, et le
   héros revient sur la marque.
6. **Prise de lutte** : chez le maître d'armes, choisir la spéciale « Prise de lutte ». Près de deux ennemis : le héros
   saisit le plus proche et le lance sur l'autre (chiffres + Sonné autour). Contre un boss : un gros chiffre, pas de
   lancer. Sans personne autour : « Personne à saisir », la spéciale reste prête.
7. **Les coups à débloquer** (30 à 600 utilisations) : pour les essayer tout de suite, ouvre
   `donnees/armes/taijutsu.tres` dans l'Inspecteur, section Coups, et mets « Utilisations Requises » à 0 pour le coup
   voulu ; le choisir chez le maître d'armes. **Ne sauvegarde pas ce changement** (ou annule-le avant le prochain
   commit) : ce sont les vrais seuils du jeu.

## Étapes 422 et 423 : les animations de l'atelier 3D dans le jeu (21/12/2026)

**Ce qu'on a fait**
- **Étape 422** : les 17 animations du Taijutsu faites dans l'atelier 3D (`modeles/animations/taijutsu.glb`) sont
  copiées dans le jeu avec leur petite texture et leurs fichiers d'import. Chaque coup joue maintenant son vrai geste.
  La **Rafale** tourne **en boucle** : à chaque nouvelle frappe, l'animation continue au lieu de repartir du début
  (chez les coéquipiers aussi). Le **Salto** et le **Retourné** font toute leur figure dans l'animation (le jeu ne
  fait plus tourner le héros). Les gestes de secours « coup de poing » et « coup de pied » des fiches du héros sont
  maintenant `Taijutsu_Poing` et `Taijutsu_Pied`.
- **Étape 423** : l'animation **« bras levés »** (`modeles/animations/bras_leves.glb`) : le héros lève les bras
  pendant le vol de la **Boule de feu niv. 3** et pendant que le soleil de l'**Embrasement niv. 3** se forme (avant :
  une image figée de « Cheer »). Le **Marché noir** (même squelette que le héros) lève aussi les bras pendant son envol.
- La vérification automatique (GitHub) écrit le nombre d'animations en plus de chaque tenue (« VERIF tenue ... ,
  animations en plus 18 »).

**Notions apprises**
- **Un même squelette, des animations partagées** : une animation ne bouge que des os, désignés par leur NOM. Si deux
  modèles ont les mêmes noms d'os (le chevalier, le voleur, le Marché noir...), une animation faite pour l'un marche
  sur l'autre.
- **Animation en boucle** (`Animation.LOOP_LINEAR`) : à la fin, elle repart du début toute seule, sans à-coup. On ne
  la relance pas à chaque frappe : on allonge seulement le temps pendant lequel elle doit tourner.
- **Une texture à côté** : un `.glb` peut contenir son image, ou seulement son NOM (« taijutsu_texture.png ») ; il
  faut alors mettre cette image juste à côté, sinon Godot ne la trouve pas.
- **Un plan B** : si un modèle n'a pas l'animation « bras levés », le jeu prend une image figée de « Cheer » à la
  place (`ModeleAnime.lever_les_bras`). Rien ne casse si un fichier manque.

**Comment tester (éditeur Godot)**
1. FERME Godot avant le Pull, puis rouvre-le : Godot va **importer** les nouveaux fichiers de `modeles/animations/`
   (quelques secondes). S'il modifie des fichiers `.import`, committe-les.
2. **Taijutsu** : au hub, chez le maître d'armes, choisis « Taijutsu » (s'il est débloqué), puis va dans la salle
   d'essai (menu des outils) et pose quelques ennemis. Le combo de départ doit montrer 3 gestes différents (double jab,
   balayage au ras du sol, paume poussée).
3. **Rafale** : garde l'attaque appuyée : les poings doivent s'enchaîner en continu, sans « sauter » toutes les
   frappes ; lâche le bouton : le héros reprend sa pose normale juste après.
4. **Bras levés** : dans le menu des outils, section des trésors, prends la carte du sort **Boule de feu**, puis
   clique deux fois sur « Améliorer le sort » (niveau 3). Lance-le : le héros s'envole bras levés pendant tout le vol,
   puis les baisse pour redescendre. Même chose avec l'**Embrasement** niveau 3 (bras levés pendant que le soleil
   grossit).
5. **Marché noir** : dans le menu des outils, section des ennemis, bouton « Marche Noir Boss » : quand il s'envole
   pour tirer ses boules de feu, il lève les bras.

## Étapes 424 à 426 : The Lover, The Loved et le souffle du Loup-garou (atelier 3D, 21/12/2026)

**Ce qu'on a fait**
- **Étape 424** : The Lover a son vrai modèle, fait dans l'atelier 3D : un petit ange blanc qui vole (ailes qui battent,
  auréole et arc dorés). Ses animations sont **calées** sur ses canalisations : il bande son arc pendant les 3 s de la
  Flèche du cataclysme et la lâche pile quand elle part ; il pose la main sur son cœur puis la tend pendant le Lien
  d'amour, et la garde tendue tant que le lien dure. La flèche part de son arc.
- **Étape 425** : The Loved devient un gros ours rose de 2,5 m (cœur rouge sur le ventre, petites ailes, auréole). Il
  lève les bras quand il provoque, et lance un sort quand il pose sa zone de soin. Sa bulle et sa barre de vie sont
  agrandies à sa taille.
- **Étape 426** : le Loup-garou a un vrai **souffle de glace** : pendant qu'il prépare son Souffle de givre, des flocons
  tournent autour de sa tête et une boule de givre grossit dans sa gueule ; quand le coup part, un nuage de neige jaillit
  et s'étale jusqu'au sol, puis fond. L'effet suit le rythme de ses attaques (plus rapide avec la Fureur) et s'arrête net
  s'il est étourdi ou vaincu.
- **Coop** : les coéquipiers voient les vrais modèles des compagnons (les « reflets » savent maintenant recopier un
  modèle animé : quelle animation, à quel moment) ; le souffle se joue aussi chez eux.
- La vérification automatique (GitHub) fait venir chaque compagnon, le touche et le fait tomber (« VERIF compagnon ... »),
  et charge le souffle (« VERIF souffle du loup-garou ... »).

**Notions apprises**
- **Caler une animation sur le jeu** : The Lover lâche sa flèche à 3,0 s de son animation « Tir », mais sa canalisation
  dure 3 s… ou moins si on la change. On règle donc la **vitesse de lecture** pour que l'instant du tir tombe juste.
- **Un effet visuel sans squelette** : le souffle est fait de 83 petites formes animées une par une. Hors animation,
  elles sont minuscules (0,001), donc invisibles. Si on coupe l'animation au milieu, il faut aussi **cacher** l'effet,
  sinon des bouffées restent figées en l'air.
- **Un enfant qui tourne avec son parent** : le souffle est posé sur le Loup-garou lui-même (pas sur son modèle, agrandi
  1,57 fois) : il se tourne avec lui vers sa cible sans grandir.

**Comment tester (éditeur Godot)**
1. FERME Godot avant le Pull, puis rouvre-le : Godot va **importer** les nouveaux fichiers de `modeles/allies/` et
   `modeles/effets/souffle_glace.glb`. S'il modifie des fichiers `.import`, committe-les.
2. **The Lover / The Loved** : salle d'essai (menu des outils), section des cartes : prends « The Lover » (ou « The Loved »).
   The Lover apparaît quand tu lances ton sort ; The Loved tout de suite. Blesse-toi un peu (pose un ennemi) : The Lover
   doit tendre la main (Lien d'amour), puis, une fois soignés, bander son arc 3 s et tirer. The Loved lève les bras pour
   provoquer, puis lance un sort pour sa zone de soin.
3. **Souffle** : menu des outils, section des ennemis, bouton du Loup-garou. Éloigne-toi un peu (plus de 3,5 m) : quand
   il prépare son Souffle de givre, des flocons tournent autour de sa tête ; puis le nuage de neige part vers toi.

## Étapes 427 à 430 : tes notes (The Loved 2, Marché noir, Taijutsu) (21/12/2026)

**Ce qu'on a fait**
- **Étape 427** : le Marché noir laisse **0,2 s de plus** entre ses boules de feu (une toutes les 0,7 s au lieu de 0,5) ;
  la salle du **duel du Marché noir** n'apparaît plus qu'après **15 salles parfaites** dans la partie (7 avant).
- **Étape 428** : nouvelle carte **The Loved 2** (après The Loved + Feu **ou** Eau niveau 10). C'est le même ours, mieux
  réglé : sa **zone de soin est 2 fois plus grande** (6 m), et quand il a **encaissé 200 dégâts**, il se plante et lance
  une **canalisation de 3 s** vers le héros (cercles magiques, rayon rose), que rien n'interrompt : à la fin, **ton sort
  est rechargé** d'un coup.
- **Étape 429** : Taijutsu.
  - La **Rafale** suit toute ta **vitesse d'attaque** (Cadence comprise) ; sa zone est un **rectangle de 2 m sur 1 m** ;
    quand tu **lâches** le bouton, elle finit par un **Poing final** (40 dégâts, projette à 5 m).
  - Le **Double jab** fonce de **2 m** (au lieu de 1).
  - La **Prise de lutte** joue au **billard** : si l'ennemi lancé en heurte un autre, **dégâts × 2**, et **les deux
    continuent de voler** (le plus lourd bouge moins ; un boss ne bouge pas).
- **Étape 430** : 3e spéciale du Taijutsu, la **Poursuite lunaire** 🌙 (recharge 4 s) : téléportation **derrière le
  dernier ennemi que tu as projeté** (d'abord un ennemi projeté par un coup du combo), il **s'arrête net**, et tu
  enchaînes un **Balayage lunaire × 3** (36 dégâts tout autour).

**Notions apprises**
- **Une petite physique de billard** : quand deux boules se cognent, on garde la **quantité de mouvement** (masse ×
  vitesse) : le choc se calcule seulement le long de la ligne qui relie les deux centres. Avec un **coefficient de
  rebond** (0 = elles restent collées, 1 = rebond parfait ; ici 0,3), la boule lourde bouge peu, la légère part loin.
  Un boss a une masse « infinie » : c'est un mur qui renvoie le lancé.
- **D'une vitesse à une distance** : un ennemi projeté freine de 20 m/s chaque seconde ; il parcourt donc
  vitesse² ÷ (2 × 20) mètres. C'est ce qui permet de transformer la vitesse d'après le choc en « distance de vol ».
- **Retenir qui a fait quoi** : pour savoir quel ennemi poursuivre, chaque ennemi projeté garde une petite fiche (qui l'a
  projeté, à quelle heure, par quel coup). La spéciale lit ces fiches et choisit.
- **Une carte « 2 » qui améliore sans remplacer** : The Loved 2 garde le même ours (place, PV, chrono de retour) et
  change seulement ses **réglages**.

**Comment tester (éditeur Godot)**
1. FERME Godot avant le Pull, puis rouvre-le (nouvelles classes : `CanalisationLoved`, `ChocsPhysiques`,
   `TechniquePoursuite`).
2. **The Loved 2** : salle d'essai, menu des outils, section des cartes : prends « The Loved » puis « The Loved 2 » (la
   salle d'essai ne demande pas le niveau 10 ; si elle refuse la carte, prends d'abord des cartes de Feu et d'Eau :
   l'Ébullition demande Feu 7 + Eau 7). Pose quelques ennemis : quand l'ours a pris 200 dégâts, il s'arrête, un
   rayon rose va de lui à toi avec deux cercles magiques ; 3 s plus tard : « Sort rechargé ! » (lance ton sort avant pour
   le voir). Sa zone de soin doit être 2 fois plus large qu'avant.
3. **Taijutsu** : au hub, maître d'armes, choisis « Taijutsu », puis va dans la salle d'essai.
   - **Rafale** : tiens le bouton d'attaque : poings en boucle, puis lâche : un gros **Poing final** qui projette.
     Prends la carte **Cadence** : les poings vont plus vite.
   - **Double jab** : le 2e jab te fait avancer de 2 m.
   - **Prise de lutte** (maître d'armes) : pose 3 ou 4 ennemis en ligne ; lance-en un sur les autres : « Choc ×2 ! », et
     ceux qui sont heurtés volent à leur tour.
   - **Poursuite lunaire** (maître d'armes) : projette un ennemi (Paume du dragon, Poing final…), puis appuie aussitôt
     sur la spéciale : tu apparais derrière lui, il s'arrête net et prend le balayage. Sans ennemi projeté : « Aucun
     ennemi projeté » et la spéciale reste prête.
4. **Marché noir** : menu des outils, liste des ennemis, le boss « Marché noir » : pendant son envol, ses boules partent une par
   une, un peu plus espacées.

## Étapes 431 à 438 : ce que l'atelier 3D a livré, dans le jeu (21/12/2026)

**Ce qu'on a fait**
- **Étape 431** : nouvelles animations de l'atelier. **Prise de lutte** du Taijutsu : un vrai **ippon** (l'ennemi est
  amené dans ton dos, chargé sur l'épaule puis jeté devant toi). **Tourbillon** de l'épée : le héros se prépare
  pendant la charge, garde la pose (en boucle) tant que tu tiens, puis fait son tour quand tu lâches.
- **Étape 432** : nouveau coup d'épée, le **Saut en vrille** (maître d'armes, 1 100 utilisations) : bond de 4 m couché
  à l'horizontale, 2 tours l'épée tendue, 2 frappes de 18 tout autour.
- **Étape 433** : nouvelle tenue **Boxeur thaï** chez Zango (Sapologie) : le héros du Taijutsu de l'atelier (torse nu,
  short rouge, gants noirs). Il marche avec toutes les armes.
- **Étapes 434 à 438** : les **17 effets de sorts** commandés à l'atelier (`docs/EFFETS_SORTS.md`) sont dans le jeu :
  Boule de feu (impact, trace noircie, colonnes du niv. 3), Torrent (gerbe, flaque), Surcharge (éclair au lancer,
  étincelles à chaque pas, silhouettes), Ruée d'orage (silhouettes, sillon brûlé), Fouet de l'Osa (claquement doré,
  fils vers les alliés), Embrasement (colonnes, anneau), Paratonnerre (tige qui tombe et grésille, étoiles de foudre),
  Rouquine (couronne de flammes, éclat en braises, colonne de feu), Âme sœur (cercle d'apparition, flash et traits de
  l'échange).

**Notions apprises**
- **Un « effet » fabriqué ailleurs** : l'atelier livre un fichier `.glb` (formes + animation). Le jeu le charge, le
  pose, joue son animation puis l'efface. Une seule classe (`EffetAtelier`) sert pour TOUS ces effets : chaque effet
  n'est qu'une petite scène qui dit quel fichier et quelle animation jouer. Une nouveauté = un nouveau fichier.
- **Étirer un effet** : un effet fait pour 1 m de long peut couvrir n'importe quelle distance en multipliant sa
  **base** (son repère) dans une seule direction. C'est ainsi que le sillon de la Ruée d'orage va pile du départ à
  l'arrivée, et que la colonne de l'Embrasement grandit avec les Brûlures.
- **Une silhouette « cuite »** : pour laisser une image du héros derrière lui, on demande à Godot la forme du corps
  **dans la pose de l'instant** (`bake_mesh_from_current_skeleton_pose`), puis on la peint d'une couleur transparente
  qui pâlit. Le héros continue de bouger, la silhouette reste figée.
- **Vitesse et boucle d'une animation** : on peut rejouer une animation en boucle (le grésillement de la tige) et
  changer sa vitesse en cours de route (plus vite après chaque éclair).
- **Des traces qui fondent** : certaines parties d'un effet (la trace noircie, l'étoile de foudre) restent au sol puis
  disparaissent doucement, quand l'animation est finie.
- **Toujours un plan B** : si un fichier de l'atelier manque, chaque sort garde son ancien effet fait en code. Le jeu
  ne casse jamais.
- **En coop**, l'orientation et l'étirement d'un effet sont envoyés avec lui, pour que les coéquipiers le voient
  pareil.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le (nouvelles classes : `GesteCharge`, `ModeleEffet`, `EffetAtelier`,
   `SilhouetteRemanente`). Laisse-le finir d'importer les nouveaux fichiers (`modeles/effets/sorts/`,
   `modeles/heros/`), puis **committe les `.import`** que l'éditeur aurait créés.
2. **Tenue** : au hub, Zango, onglet Sapologie : choisis « Boxeur thaï ». Essaie l'épée, puis le Taijutsu (mains nues).
3. **Épée** : maître d'armes, épée : le **Saut en vrille** apparaît dans les coups (« ??? » tant qu'il est verrouillé).
   Charge l'attaque (Tourbillon) : le héros se prépare, garde la pose, puis tourne quand tu lâches.
4. **Taijutsu** : la **Prise de lutte** sur un ennemi : il passe par-dessus ton épaule.
5. **Sorts** (salle d'essai, menu des outils, choisis le sort et son niveau, pose quelques ennemis) :
   - **Boule de feu** : explosion avec onde et braises, trace noire au sol qui fond. Niv. 3 : une colonne de lumière
     annonce chaque tir du ciel.
   - **Torrent** : gerbe d'eau puis flaque à l'impact.
   - **Surcharge** : un éclair tombe sur toi ; cours : étincelles à chaque pas et silhouettes violettes derrière toi.
   - **Ruée d'orage** : silhouettes tout le long du chemin, sillon brûlé qui grésille du départ à l'arrivée.
   - **Fouet de l'Osa** : ruban doré qui claque devant toi ; avec Buddy, un fil de lumière va jusqu'à lui.
   - **Embrasement** : colonne de flammes sur chaque ennemi touché (plus haute s'il a des Brûlures), anneau de chaleur.
   - **Paratonnerre** : la tige tombe et se plante (l'écran tremble), grésille de plus en plus vite ; une étoile noire
     et violette reste sous chaque ennemi foudroyé.
   - **Rouquine** : relance le sort pendant qu'elle est là : couronne de flammes autour d'elle ; fais-toi toucher :
     elle part dans un éclat de braises. Niv. 3 : grandes colonnes de feu.
   - **Âme sœur** : cercle magique, elle sort du sol ; appuie sur le bouton du sort : flash aux deux places et deux
     traits qui se croisent.

## Étapes 439 à 443 : boss projetés, 3 objets, colère des boss, salles + 30 % (22/12/2026)

**Ce qu'on a fait**
- **Étape 439** : la Sangsue rend 1 PV par seconde au maximum ; le Pied volant ne projette plus.
- **Étape 440** : un boss **étourdi** peut être projeté, traîné et attrapé, comme les autres ennemis.
- **Étape 441** : 3 objets : 🎳 Quilles de Borée (Vent), 🌙 Essence de poursuite (Foudre), 🏅 Médaille du maître d'armes
  (Neutre).
- **Étape 442** : une cinématique quand un boss de monde s'énerve, avec tout le jeu en pause.
- **Étape 443** : toutes les salles sont 30 % plus longues et 30 % plus larges.
- **Idées** : 34 idées pour des mondes plus beaux dans `docs/IDEES_GRAPHIQUES.md`.

**Notions apprises**
- **La pause et ses exceptions** : `get_tree().paused = true` arrête TOUS les nœuds d'un coup (ennemis, tirs, zones,
  recharges). Un nœud réglé sur `PROCESS_MODE_ALWAYS` continue quand même. Pour la cinématique, on a donc tout arrêté,
  puis « rallumé » seulement la caméra, le modèle du boss et le titre. C'est plus sûr que d'arrêter les choses une par
  une : on ne peut rien oublier.
- **Toujours rendre ce qu'on a pris** : la cinématique change la caméra, la lumière et la pause. Si le boss disparaît en
  plein milieu (on quitte la partie), `_exit_tree()` remet tout en place : sinon le jeu resterait figé pour toujours.
- **Limiter une fréquence** : pour « 1 PV par seconde au plus », on retient l'heure du prochain soin permis. Trop tôt ?
  On ne soigne pas.
- **Une réaction en chaîne qui s'arrête** : avec les Quilles de Borée, un ennemi projeté en projette un autre, qui en
  projette un autre... On garde la liste de ceux déjà heurtés par ce lancer : chacun ne compte qu'une fois.
- **Un seul nombre pour toutes les salles** : les plans sont décrits dans un petit programme (`generer_plans.py`) qui
  écrit les 16 fichiers. Agrandir toutes les salles = changer `AGRANDISSEMENT = 1.3`. À la main, il aurait fallu
  modifier des centaines de positions.
- **Surface et longueur** : 1,3 fois plus long ET 1,3 fois plus large, cela fait 1,3 × 1,3 = 1,69 fois plus de sol.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le (nouvelles classes : `ColereBoss`, `ObjetProjectionEnChaine`,
   `ObjetEssencePoursuite`, `PoursuiteImposee`, `ObjetSpecialeRenforcee`).
2. **Colère** : salle d'essai (hub → salle d'essai, menu des outils), pose un boss (ex. « Vampire ») et descends-le à la
   moitié de sa barre. Le jeu se fige, il rugit, puis tout repart. Essaie de bouger ou de frapper : rien ne doit se passer.
3. **Boss projeté** : pose le Boss des Ruines, étourdis-le (5 charges de foudre), puis lance une Boule de feu : il vole.
   Sans étourdissement, il ne bouge pas.
4. **Quilles de Borée** : ajoute l'objet avec le menu des outils, pose 5 ou 6 ennemis serrés, lance une Boule de feu :
   ceux qui en touchent d'autres leur font 50 dégâts.
5. **Essence de poursuite** : étourdis un ennemi puis projette-le : le héros se téléporte derrière lui et frappe.
6. **Médaille du maître d'armes** : fais 3 combos complets qui touchent : un carré « Spéciale renforcée » s'allume ; la
   spéciale suivante fait 30 % de dégâts en plus.
7. **Sangsue** : avec beaucoup de brûlures, les « +1 » verts n'arrivent plus qu'une fois par seconde.
8. **Salles** : lance une partie et fais 3 ou 4 salles, puis un boss. Dis-moi si c'est trop grand ou trop vide.

## Étapes 444 à 452 : des mondes plus beaux (22/12/2026)

**Ce qu'on a fait**
- **Étape 444** : un **banc d'essai** sur GitHub : il joue chaque monde, mesure les images par seconde et prend des photos.
- **Étape 445** : le réglage **Qualité de l'image** (Économe / Normale / Belle) dans Pause > Options.
- **Étape 446** : des **ombres de contact** peintes au pied des murs, des piliers et des objets.
- **Étape 447** : un **horizon** derrière les murs, une **aurore boréale** (Glacier), une **éruption** au loin (Volcan).
- **Étape 448** : une **porte par monde**.
- **Étape 449** (Ruines) : ruisseau, bassin, temple effondré, aqueduc, arbre géant, statues, fresques.
- **Étape 450** (Crypte) : vitraux et leur lumière au sol, arcs, voûtes, gargouilles, colonnes torsadées.
- **Étape 451** (Glacier) : neige, traces de pas, mammouth, navire et guerriers pris dans la glace.
- **Étape 452** : une **carte postale** à l'arrivée dans un monde.
- **Commande à l'atelier 3D** : `docs/MODELES_DECORS.md` (les pièces actuelles sont provisoires, faites en code).

**Notions apprises**
- **Un « dessin » (draw call)** : à chaque image, le jeu dit au téléphone « dessine cette forme avec cette matière ». Ce sont
  ces ordres qui coûtent cher, plus que le nombre de triangles. On a donc **collé ensemble** ce qui ne bouge pas : toutes
  les ombres d'une salle, toutes les montagnes de l'horizon ne font qu'un dessin chacune.
- **`MultiMesh`** : une forme répétée beaucoup de fois (44 empreintes de pas, 60 dalles) = un seul dessin.
- **Et les pièces posées une seule fois ?** Un `MultiMesh` ne les aide pas : un exemplaire = un dessin. Dans la Crypte, les
  arcs, gargouilles et vitraux avaient presque doublé le nombre de dessins. `FusionDecor` les colle tous dans une seule forme.
- **Un nœud orphelin** : un objet créé (`.new()`) mais jamais rangé dans un autre nœud ne disparaît pas tout seul : il reste en
  mémoire. On le range donc dès sa création (`add_child` dans `_init`), pas « plus tard ».
- **Un shader** : un petit programme qui tourne sur la carte graphique, pour chaque point de l'image. L'eau, l'aurore et la
  neige sont des shaders : ils bougent sans que le jeu calcule rien. La neige regarde simplement si la surface est tournée
  vers le ciel : si oui, elle blanchit.
- **La parallaxe** : ce qui est loin semble bouger moins vite. En posant de vraies silhouettes loin derrière les murs, on
  l'obtient gratuitement quand la caméra suit le héros.
- **Mesurer avant et après** : « ça a l'air fluide » ne suffit pas. On mesure les mêmes salles (même graine de hasard)
  avant et après, et on compare.
- **Une version provisoire** : le jeu demande une pièce par son nom (« porte_glacier »). Si le fichier de l'atelier n'est pas
  là, il prend une version simple. Le jour où il arrive, rien d'autre n'est à changer.

**Ce que disent les mesures** (la même salle, sur la même machine, avec et sans les grands décors)
- Temps pour dessiner une image : **Normale** de - 5 % à + 7 % (à peu près comme avant), **Économe** de - 24 % à - 33 % (plus
  fluide qu'avant), **Belle** de + 63 % à + 99 % (seulement pour un appareil puissant).
- Mémoire vidéo : + 1 Mo au plus en Normale, + 8 à 9 Mo en Belle.
- Limite : les machines de GitHub dessinent avec un processeur, sans carte graphique. Ces nombres servent à **comparer**, pas à
  prédire les images par seconde d'un téléphone.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le (beaucoup de nouvelles classes et 6 nouvelles images).
2. **Carte postale** : lance une partie. La caméra part de l'horizon et revient au-dessus du héros. Recommence et touche
   l'écran pendant le survol : il se termine tout de suite.
3. **Portes** : termine une salle : deux portes sortent du sol, leur voile s'allume au bout d'une seconde.
4. **Glacier** : marche dans la neige : tes pas restent 9 s. Regarde l'aurore derrière le mur du fond.
5. **Crypte** : va près d'un vitrail : ses couleurs sont dessinées sur le sol.
6. **Volcan** : attends 5 à 10 s près du mur du fond : le volcan entre en éruption.
7. **Qualité** : Pause > Options > Qualité de l'image : passe d'Économe à Belle. Le décor change tout de suite.
8. **Fluidité** : sur ton téléphone, regarde la ligne des images par seconde dans chaque monde, en Normale puis en Économe.
   Dis-moi les nombres : c'est la seule vraie mesure pour ton appareil.

## Étapes 453 et 454 : les décors de l'atelier 3D entrent dans le jeu (22/12/2026)

**Ce qu'on a fait**
- Récupéré les **4 kits** livrés par l'atelier 3D (34 pièces et 3 images de vitraux) et rangé les fichiers dans `modeles/decors/`.
  Ils remplacent les versions simples faites en code : portes, temple, chêne géant, gardiens, vitraux, corbeaux de pierre,
  mammouth, drakkar, volcan...
- La **herse** de la Crypte rentre dans la pierre quand elle se lève (avant, ses barreaux auraient dépassé au-dessus de l'arche).
- Le bord du **bassin** des Ruines est fait de pierres posées bout à bout, sans les étirer.
- **Étape 454**, après avoir regardé les photos du banc d'essai : une **glace** plus lisible (bleue de face, blanche sur les
  arêtes ; la porte du Glacier disparaissait sur le mur clair), une **lave** moins criarde, les deux grosses **racines** des Ruines
  écartées l'une de l'autre, et pas de corbeau aux ailes ouvertes contre un arc de porte.

**Notions apprises**
- **Un kit** : un seul fichier `.glb` qui contient beaucoup d'objets. Chacun a un nom, et le jeu demande « donne-moi
  `porte_glacier` ». Changer le fichier change le décor sans toucher au code.
- **Une palette** : toutes les pièces d'un kit prennent leurs couleurs dans la même petite image (256 × 256). Une seule image =
  une seule matière = le jeu peut tout coller ensemble et dessiner d'un coup.
- **Couleur sur les sommets** : la glace et la lave n'ont pas d'image ; leur couleur est écrite sur chaque point de la forme. C'est
  un shader (un petit programme de la carte graphique) qui la rend transparente ou brillante.
- **L'effet de Fresnel** : une vitre regardée bien en face est transparente ; regardée de côté, elle devient presque un miroir. Le
  shader de la glace imite cela avec un seul calcul : l'angle entre la face et le regard.
- **Un contrôle automatique** : à chaque construction de la version web, le jeu écrit la liste des pièces lues dans chaque kit.
  Si un nom changeait par erreur, on le verrait tout de suite.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le : il importe les 4 kits (une barre de chargement de quelques secondes).
2. **Ruines** : lance une partie, regarde derrière le mur du fond : le temple et le vieux chêne. Finis une salle : l'arche
   moussue sort du sol.
3. **Glacier** : le mammouth et le drakkar sont pris dans la glace derrière le mur ; des guerriers gelés sont contre les murs.
4. **Crypte** : les vitraux (calice, lune, rose) dessinent leurs couleurs au sol ; la herse de la porte se lève.
5. **Volcan** : le grand cône et ses trois rivières de lave sont à l'horizon.
6. Si une pièce te gêne ou cache le combat, dis-moi laquelle : on la déplace ou on la retire.

## Étapes 455 à 459 : combo, chutes, arrière-plans et images de chargement (22/12/2026)

**Ce qu'on a fait**
- **455** : dans le Glacier (monde 2), **un ennemi de moins** à chaque vague.
- **456** : le **compteur de combo**, à droite de l'écran. Il compte tes coups d'affilée ; il tombe si tu es touché ou après
  5 s sans dégâts directs. En coop, chacun a le sien.
- **457** : la **chute des ennemis projetés** : ils tournoient en l'air, s'écrasent dans un nuage de poussière qui fissure le
  sol, rebondissent, puis se relèvent. Contre un mur, ils s'y plaquent puis glissent en bas.
- **458** : de **grands bâtiments derrière les murs**, différents d'une salle à l'autre (tour de guet, moulin, amphithéâtre,
  colosse, phare gelé, village d'igloos, palais de glace, dragon gelé, cathédrale, clocher, faucheuse, forge, crâne de dragon...).
- **459** : pendant « Chargement… », une **image d'un vrai moment du jeu**, avec son nom et un conseil.
- Un défaut corrigé, vu sur les photos : la tache noire de la Boule de feu flottait à un mètre du sol.

**Notions apprises**
- **Un signal** : quand le héros porte un coup, le jeu crie « coup porté ! ». Le compteur de combo écoute ce cri. Celui qui
  frappe ne sait même pas que le compteur existe : on a pu l'ajouter sans toucher aux armes ni aux sorts.
- **Une machine à états** : la chute d'un ennemi est une suite de moments (vol, impact, rebond, au sol, se relève). À chaque
  instant il est dans UN seul état, et chaque état dit quel est le suivant.
- **Un sac mélangé** : pour ne pas revoir deux fois de suite le même bâtiment (ou la même image), on met tout dans un sac, on
  pioche sans remettre, et on ne remplit le sac que lorsqu'il est vide.
- **Un photographe automatique** : un petit programme place le héros et les ennemis, lance l'attaque, met le jeu en pause au
  bon instant et prend la photo. Pour refaire une image plus tard, il suffit de le relancer.
- **Charger au bon moment** : une seule image est en mémoire à la fois, lue quand l'écran devient noir et oubliée quand il
  s'ouvre.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le (nouvelles classes, nouvelles images à importer).
2. **Images** : lance le jeu (F5) et entre dans le portail du hub : l'image apparaît à la place de l'écran noir. Elle change à
   chaque chargement.
3. **Combo** : tape des ennemis : un nombre et « COMBO » montent à droite. Arrête-toi 5 s : la barre se vide et le nombre tombe. Recommence et
   laisse-toi toucher : il tombe tout de suite.
4. **Chutes** : salle d'essai, sort Boule de feu, sur un groupe d'ennemis : ils s'envolent, s'écrasent et se relèvent. Essaie
   aussi dos à un mur.
5. **Arrière-plans** : monte vers le mur du fond de chaque salle et regarde derrière.
6. **Glacier** : compte les ennemis de la 1re vague : 1 ou 2 au lieu de 2 ou 3.

## Étapes 460 à 467 : deux nouveaux mondes, l'Horlogerie et le Cirque des cauchemars (22/12/2026)

**Ce qu'on a fait**
- **460-461, l'Horlogerie** : une usine de cuivre et de rouages. Des **tapis roulants** et une **grande roue** transportent tout ce qui est
  dessus ; la foudre inverse leur sens.
- **462-463, ses 5 ennemis** : le Soldat à clé, le Garde de cuivre et l'Arbalétrier ont une **clé dans le dos** ; quand elle s'arrête, c'est
  le moment de frapper. Le Remonteur court les remonter. Le Coucou n'est touchable que quand son oiseau est dehors.
- **464-465, le Cirque des cauchemars** : un chapiteau la nuit. Des **projecteurs** se promènent ; dans la lumière, tout le monde fait
  30 % de dégâts en plus.
- **466-467, ses 5 ennemis** : Illusionniste (trouve le vrai), Échassier (fais-le tomber), Imitateur (il copie ton sort), Lanceur de
  couteaux (quitte ta silhouette), Acrobates (sépare-les).
- Pas de boss, et pas de portail : on les visite depuis la salle d'essai.
- Deux **listes pour l'atelier 3D** : `docs/MODELES_DECORS.md` (3e commande) et `docs/MODELES_ENNEMIS.md`.

**Notions apprises**
- **Un composant** : le ressort est UN petit morceau de code (`Ressort`) posé sur trois ennemis. Chacun n'a que ses réglages (durée,
  dégâts reçus quand il est vide...). Pour un 4e automate : pas de code, juste le même composant avec d'autres nombres.
- **Une règle de monde** : chaque monde peut avoir une « règle » qu'il ajoute à ses salles (tapis, projecteurs). La salle ne sait pas
  laquelle c'est : elle dit seulement « installe-toi ».
- **Le hasard avec une graine** : les tapis et les projecteurs sont placés « au hasard », mais à partir d'un nombre de départ (la
  graine). La même graine redonne toujours la même salle : pratique pour retrouver un défaut.
- **Écouter un signal** : l'Imitateur écoute le signal « le héros a lancé un sort ». Il n'espionne pas le héros en permanence : on le
  prévient.
- **Tricher honnêtement** : les faux Illusionnistes sont de vrais ennemis, sauf qu'ils n'ont pas d'ombre. Un bon tour donne toujours au
  joueur un moyen de deviner.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le (beaucoup de nouvelles classes).
2. Lance le jeu (F5), va dans la **salle d'essai**, parle au **pupitre** : en haut, « **Visiter un monde à part** » → « L'Horlogerie ».
3. **Tapis** : reste immobile sur les flèches : tu avances tout seul. Avec un sort de foudre, touche un ennemi dessus : les flèches
   changent de sens.
4. **Soldat à clé** : recule 6 s et regarde sa clé ralentir. « À l'arrêt ! » : frappe, les nombres doublent.
5. **Garde de cuivre** : tes coups font « Bloqué ». Une attaque chargée use vite son ressort. « Vulnérable ! » : à toi.
6. Reviens au pupitre → « Le Cirque des cauchemars ». Entre dans un rond de lumière : « Vedette » s'écrit au-dessus de toi.
7. **Illusionniste** : « Vrai ou faux ? » : cherche celui qui a une ombre au sol.
8. **Imitateur** : lance un sort devant lui et regarde son miroir changer de couleur. Frappe-le avant qu'il réponde.
9. Pour voir un seul ennemi : pupitre → « Ennemis » : les 10 nouveaux sont dans la liste.

## Étapes 468 à 472 : trois effets de l'atelier, et le chemin vers les mondes à part (22/12/2026)

**Ce qu'on a fait**
- **468, Tempête de fuego** : « le cyclone de lave ». Il naît, tourne, puis s'effondre. Le sol se fend là où il est né et refroidit
  quand il disparaît, même si le vent a poussé la tornade plus loin.
- **469, Blaster** : « le rayon torsadé ». Deux rubans de feu se vissent autour d'un cœur blanc.
- **470, Kirin** : « le pilier du ciel ». La foudre tombe du nuage et laisse des fissures qui s'éteignent.
- **471, l'enchaînement** : avec **14 salles parfaites**, le portail du boss mène à l'Horlogerie, puis au Cirque. Après, la partie
  reprend là où elle en était.
- **472** : les portes et les murs de ces deux mondes, faits par l'atelier (un engrenage géant, une tête de clown).

**Notions apprises**
- **Modifier une copie** : la liste des mondes est écrite dans la scène de la partie, et Godot la partage entre toutes les parties.
  Si on y glissait l'Horlogerie directement, elle serait encore là à la partie suivante ! On fait donc une copie de la liste,
  et on ne change que la copie.
- **Insérer dans une liste** : « après le monde n° 2 » = `insert(3, ...)`. Tout ce qui suit se décale tout seul : le jeu
  n'a pas besoin de savoir qu'il y a un détour, il passe juste au suivant.
- **Un plan B** : chaque effet garde son ancien dessin. Si le fichier 3D manque, le jeu montre l'ancien au lieu de planter.
- **Ne pas dessiner l'invisible** : dans ces effets, des dizaines de petites formes attendent leur tour, minuscules. L'ordinateur les
  dessinait quand même. On les cache tant qu'on ne les voit pas : presque deux fois moins de travail.

**Comment tester (éditeur Godot)**
1. **FERME Godot avant le Pull**, puis rouvre-le (nouveaux modèles à importer).
2. **Effets** : salle d'essai, pupitre : prends « Tempête de fuego », « Blaster » ou « Kirin » et joue-les sur des ennemis.
3. **Le passage, vite** : ouvre `niveaux/partie.tscn`, clique sur le nœud **Partie**, et dans l'Inspecteur mets **Salles Parfaites Pour
   Mondes A Part** à **1**. Lance une partie : finis UNE salle sans être touché, puis bats le boss.
   Résultat attendu : « Un passage secret s'ouvrira après le boss... », puis un portail violet « Passage secret, L'Horlogerie ».
4. **Remets 14** ensuite.
5. Menu Pause : le compte « Salles parfaites : x / 14 » est écrit en haut.
6. **Portes et murs** : pupitre → « Visiter un monde à part ».

---

## Étapes 473 et 474 : la fin de la partie au Cirque, et trois images refaites (22/12/2026)

**Ce qu'on a fait**
- **473** : une fois le Cirque des cauchemars vaincu, l'écran **« Partie terminée »** s'affiche, avec les statistiques et la prime.
  Avant, la partie reprenait avec les mondes qui restaient.
- **474** : les images de chargement de la Tempête de fuego, du Blaster et de Kirin montrent leurs nouveaux modèles.

**Notions apprises**
- **Couper une liste** : `mondes.slice(0, 2)` garde les deux premiers mondes. On ajoute ensuite l'Horlogerie et le Cirque derrière.
  Le Cirque devient le dernier de la liste, et le jeu sait déjà que « le dernier monde fini » veut dire « fin de la partie » :
  presque rien d'autre à écrire.
- **Une valeur par défaut** : `afficher_victoire(titre = "Victoire !")`. Sans rien préciser, le titre est « Victoire ! » ; après le
  Cirque, on donne « Partie terminée ». Une seule fonction pour les deux écrans.

**Comment tester (éditeur Godot)**
1. Ferme Godot, fais le Pull, rouvre Godot.
2. `niveaux/partie.tscn`, nœud **Partie** : mets **Salles Parfaites Pour Mondes A Part** à **1**. Une salle sans être touché, le boss,
   l'Horlogerie (8 salles), le Cirque (8 salles) : après le dernier combat, « Partie terminée ».
3. **Remets 14** ensuite.

---

## Étape 475 : le Marché noir, boss du Cirque des cauchemars (23/12/2026)

**Ce qu'on a fait**
- Le Cirque a maintenant une salle de boss, après ses 8 salles : on y combat **le Marché noir**. Le vaincre affiche « Partie terminée ».
- En **visite** (pupitre de la salle d'essai), le boss vaincu ouvre une porte vers le hub, sans écran de fin.

**Notions apprises**
- **Réutiliser une scène** : le Marché noir est une scène (`marche_noir_boss.tscn`). Le duel et le Cirque posent la même : si on règle
  une de ses attaques, elle change aux deux endroits. Il a suffi d'un petit fichier de plus, `donnees/salles/cirque/boss.tres`, qui
  dit « dans cette salle, ce boss ».
- **Penser aux détours** : le jeu disait « le boss du dernier monde est vaincu, donc la partie est gagnée ». Or, dans une visite, il n'y
  a qu'un monde : on aurait reçu la prime de victoire à chaque visite. Quand on ajoute quelque chose, il faut se demander par quels
  autres chemins le joueur peut y arriver.
- **Un objet perdu en mémoire** : à l'entrée d'un monde, le jeu fabrique chaque ennemi un instant, juste pour lire ses réglages, puis
  le détruit. Le Marché noir fabriquait sa mise en scène tout de suite, sans la ranger « sous » lui : elle n'était jamais détruite.
  Elle est maintenant créée dans `_ready()`, c'est-à-dire quand il entre vraiment dans le jeu. C'est la vérification automatique
  qui l'a trouvé, en comptant les objets.

**Comment tester (éditeur Godot)**
1. Ferme Godot, fais le Pull, rouvre Godot.
2. Ouvre `donnees/mondes/cirque.tres` et mets **Nombre Salles** à **1**.
3. Lance le jeu : hub → salle d'essai → pupitre → « Visiter un monde à part » → le Cirque. Finis la 1re salle, prends la porte
   « Le boss » : le Marché noir fait son entrée, et sa barre de vie s'affiche.
4. Une fois vaincu, une porte « Fin de la visite » ramène au hub.
5. **Remets 8** ensuite.

---

## Étape 476 : les projecteurs du Cirque choisissent une Vedette (23/12/2026)

**Ce qu'on a fait**
- Toutes les 30 s, le jeu tire au sort quelqu'un dans la salle : toi, un allié ou un ennemi. Les trois projecteurs le suivent, et il fait
  30 % de dégâts en plus jusqu'au tirage suivant.
- Contre le Marché noir (au Cirque), la lumière est toujours pour toi. À la moitié de ses PV, il s'énerve et la garde pour lui.

**Notions apprises**
- **Un tirage à parts égales** : on met tout le monde dans une liste, puis on tire un numéro entre 0 et la dernière place
  (`randi_range(0, liste.size() - 1)`). Chacun a la même chance. La vérification automatique fait 1200 tirages d'un coup et
  compte combien de fois chacun sort.
- **Séparer celui qui décide de celui qui montre** : avant, chaque projecteur regardait qui était dans sa lumière et donnait le bonus.
  Maintenant, un seul nœud (`TirageVedette`) choisit et donne le bonus ; les projecteurs ne font que suivre. Trois lumières ne peuvent
  donc plus donner trois réponses différentes.
- **Chercher la cause d'un bug** : pendant une vérification, un projecteur était à 9 m de sa vedette. Trois étapes : 1. écrire dans le
  journal ce qui se passe (un Acrobate tombait hors de la salle) ; 2. trouver pourquoi (les partenaires arrivaient tous au même
  point, car la carte du sol n'était pas encore prête) ; 3. mesurer chaque idée. Une de nos idées était fausse (« ils se
  transportent comme des plateformes ») : la mesure l'a montré, et on a retiré ce réglage au lieu de le garder « au cas où ».
- **Un filet de sécurité** (`FiletDeSecurite`) : même quand la cause est corrigée, on garde une protection, car une salle attend que
  TOUS ses ennemis soient vaincus. Il écarte deux ennemis posés au même point et ramène celui qui tomberait.
- **Une scène héritée** : `marche_noir_cirque.tscn` reprend tout le Marché noir du duel et ne change que 4 réglages (sa colère). Si on
  règle une attaque du duel, elle change aussi au Cirque, mais le duel, lui, reste sans colère.

**Comment tester (éditeur Godot)**
1. Ferme Godot, fais le Pull, rouvre Godot.
2. Ouvre `donnees/mondes/cirque.tres` et mets **Nombre Salles** à **1**.
3. Lance le jeu : hub → salle d'essai → pupitre → « Visiter un monde à part » → le Cirque.
4. Résultat attendu : une seconde après l'arrivée des ennemis, les trois lumières filent vers l'un d'eux (ou vers toi), et « Vedette »
   s'écrit au-dessus de lui. Quand c'est toi, un carré doré se vide en 30 s à droite de ta barre de vie.
5. Porte « Le boss » : les lumières te suivent. À la moitié de ses PV, le Marché noir rugit et elles passent sur lui.
6. Pour voir plusieurs tirages vite : `donnees/mondes/regle_projecteurs.tres`, **Duree Vedette** à **5**. **Remets 30** (et 8 salles).

---

## Étape 477 : le Marché noir, seulement au Cirque (23/12/2026)

**Ce qu'on a fait**
- Le duel du Marché noir est retiré : on ne le combat plus qu'à la fin du Cirque des cauchemars.
- Il a 12 000 PV. Son Kirin fait 300 dégâts au lieu de tuer, et il faut 3000 dégâts pour l'interrompre.

**Notions apprises**
- **Retirer, c'est aussi du travail** : le duel était cité à une vingtaine d'endroits (la partie, le menu des outils, le bestiaire, le
  Lexique...). On cherche son nom dans tout le projet, on enlève chaque mention, puis on cherche encore pour vérifier qu'il n'en reste
  aucune. Un bout oublié, c'est une erreur à l'ouverture du jeu.
- **Deux versions n'en font plus qu'une** : la scène du Cirque (`marche_noir_cirque.tscn`) n'existait que pour être différente du duel.
  Sans duel, elle ne sert plus : ses 4 réglages sont passés dans `marche_noir_boss.tscn`.
- **Remplacer une fonction** : la salle donne 20 % de PV en plus à tous les boss, avec `renforcer_vie()`. Le Marché noir a sa propre
  version de cette fonction, qui ne fait rien (`pass`) : ses PV restent exactement ceux de sa fiche. Le bestiaire de Zango appelle
  maintenant la même fonction : il affiche toujours le vrai nombre.
- **Une constante** : `DEGATS_FOUDROIEMENT = 300.0` et `SEUIL_BREAK = 3000.0` sont écrits une seule fois, en haut de
  `kirin_marche_noir.gd`. Pour les régler, on change ce seul endroit.

**Comment tester (éditeur Godot)**
1. Ferme Godot, fais le Pull, rouvre Godot.
2. Le plus rapide : hub → salle d'essai → pupitre → « Marche Noir Boss » dans la liste des ennemis. Après 7 actions, il lance Kirin.
3. Laisse-le finir : « Foudroiement ! 300 ». Dans la salle d'essai, donne-toi d'abord des bonus de vie (Vigueur) pour y survivre.
4. Le vrai combat : `donnees/mondes/cirque.tres`, **Nombre Salles** à **1**, puis pupitre → « Visiter un monde à part » → le Cirque.
   **Remets 8** ensuite.

---

## Étape 478 : Kirin après 7 actions (23/12/2026)

**Ce qu'on a fait**
- Le Marché noir fait 7 actions avant de lancer Kirin, au lieu de 4. Le foudroiement reste à 300 dégâts.

**Notions apprises**
- **Un compteur** : `actions_faites` monte de 1 à chaque action. Arrivé à `ACTIONS_AVANT_KIRIN` (7), il repart de 0 et Kirin est lancé.
  Un seul nombre à changer, en haut de `marche_noir_boss.gd`, pour régler le rythme du combat.

**Comment tester (éditeur Godot)**
1. Ferme Godot, fais le Pull, rouvre Godot.
2. Hub → salle d'essai → pupitre → « Marche Noir Boss ». Compte ses attaques (leur nom s'écrit au-dessus de lui ; le combo entier
   compte pour une) : « Kirin 2 ! » vient après la 7e.

---

## Étapes 479 à 483 : les modèles de l'atelier 3D (23/12/2026)

**Ce qu'on a fait**
- **5 nouvelles tenues** chez Zango : Zango le Dozo, L'Illusionniste, Le Voyageur D.D, Maître d'armes, Rônin de braise. Au hub, les
  4 personnages ont pris leur vrai visage.
- **Tous les ennemis de l'Horlogerie et du Cirque** ont leur modèle et leurs animations.
- **Le Planétaire** remplace l'Arbalétrier : un bouclier, une étoile qui te suit, et un sort de 2 s qui protège un allié.
- **Le Diable en boîte**, un nouvel ennemi : fermé, il bloque ; il surgit pour frapper.

**Notions apprises**
- **Une posture et un geste** : un ennemi a une animation de fond qui tourne en boucle (repos, marche, assis par terre...) et, par-dessus,
  des gestes joués une fois (frapper, tomber). `changer_de_posture()` règle le fond, `jouer_action()` lance un geste.
- **Un automate à états** : le Diable est toujours dans UN état (fermé, s'ouvre, ouvert, se ferme, brisé). Chaque état dit ce qu'il peut faire et
  vers lequel il passe ensuite. C'est l'`enum Boite`, en haut de `diable_en_boite.gd`.
- **Une copie de la fiche** : tous les Échassiers partagent la même fiche de modèle. Pour que l'un d'eux tombe sans changer les autres, il
  travaille sur sa copie (`duplicate()`).
- **Caler une animation sur le jeu** : l'animation dit « l'échasse touche le sol à 0,95 s ». Le jeu règle sa vitesse pour que cet instant tombe
  pile quand le cercle rouge frappe (`moment_du_coup` dans la fiche).
- **Du code en moins** : les corps faits en code (3 fichiers) ne servaient qu'en attendant les vrais modèles. On les a supprimés.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (il importe les nouveaux modèles : attends la fin de la barre).
2. F5 → hub → Zango → onglet **Sapologie** : essaie les 5 nouvelles tenues, puis regarde les 4 personnages du hub.
3. Hub → salle d'essai → pupitre → liste des ennemis :
   - **Planetaire** : frappe-le (« Bloqué »), puis fais une attaque chargée (« Bouclier brisé »). Laisse venir l'étoile et roule au dernier moment ;
   - **Planetaire + Soldat Cle** : un cercle s'allume sous les deux ; au bout de 2 s, le soldat a un bouclier. Recommence, et frappe le
     Planétaire avant la fin (après avoir brisé son bouclier) ;
   - **Diable En Boite** : approche-toi, il surgit ; frappe-le ouvert ; ou brise sa boîte avec une attaque chargée ;
   - **Echassier** : 3 coups, il tombe assis, puis se redresse ; **Acrobate** : attends 8 s, l'un saute sur l'autre.
4. Pour les voir chez eux : pupitre → « Visiter un monde à part » → l'Horlogerie ou le Cirque.

---

## Étape 484 : le héros touché (23/12/2026)

**Ce qu'on a fait** : quand un coup t'atteint, les bords de l'écran rougissent du côté du frappeur, des étincelles jaillissent, l'écran tremble.

**Notions apprises**
- **Un shader d'écran** : un petit programme qui choisit la couleur de chaque point de l'écran. Ici : transparent au centre, rouge près des
  bords, et plus rouge du côté du coup (`interface/effet_touche.gdshader`).
- **Du monde 3D à l'écran** : `camera.unproject_position(point)` dit où un point du monde est dessiné sur l'écran. On compare le héros et un
  point situé vers le frappeur : on obtient le côté à rougir.
- **Un signal, plusieurs réactions** : `coup_recu` servait déjà au compteur de combo. L'effet s'y branche aussi, sans toucher au code du
  joueur.

**Comment tester (éditeur Godot)**
1. Hub → salle d'essai → pupitre → un **Squelette** (ou tout autre ennemi). Laisse-le te frapper : le bord rougit de son côté.
2. Tourne autour de lui et recommence : le rouge change de côté. Essaie un ennemi qui frappe fort : c'est plus rouge.
3. Pause → Options → décoche le tremblement : l'écran ne tremble plus, le rouge reste.

---

## Étapes 485 à 493 : un jeu plus « juteux » (23/12/2026)

**Ce qu'on a fait** : tes 7 idées (chiffres qui éclatent, corps élastiques, coup final, montée de niveau, boutons et cartes, barre de vie,
passage entre les salles), l'écran discret, et les personnages en 3D dans les dialogues.

**Notions apprises**
- **« Juteux »** : le jeu répond à chaque geste par quelque chose de visible. Rien ne change dans les règles, mais tout paraît plus vivant.
- **Écraser et étirer** : un vieux principe du dessin animé. Un corps rapide s'allonge, un corps qui reçoit un choc s'aplatit. On change
  `scale`, en gardant le même volume : plus haut = plus mince (`corps_elastique.gd`).
- **Un ressort** : pour qu'un bouton rebondisse, on lui donne une vitesse, une raideur (qui le ramène) et un frein (qui le calme). C'est tout ce
  qu'il faut (`BoutonTactile.animer()`).
- **Un monde dans le monde** : le personnage du dialogue vit dans un `SubViewport`, une petite scène 3D à part avec sa caméra et sa lumière,
  dont l'image est affichée comme une photo (`portrait_dialogue.gd`).
- **Un seul nombre pour toute une animation** : `avancee` va de 0 à 2, et le pan de verre se dessine d'après lui (`pan_de_verre.gd`).
- **Le temps réel** : quand le jeu ralentit ou se fige, l'interface doit continuer. Elle regarde l'horloge (`Time.get_ticks_msec()`).

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot.
2. F5 → hub → parle à **Zango** : il est à gauche du texte, il bouge pendant qu'il parle.
3. Lance une partie. Dans l'antichambre, parle à **Para** et **Doxe**. Prends la porte : le pan de verre traverse l'écran.
4. Frappe : les chiffres sautent, les ennemis s'écrasent. Fais une roulade : le héros s'étire. L'or n'apparaît que quand tu en ramasses.
5. Bats le **dernier ennemi** de la salle : l'image se fige en noir et blanc.
6. **Monte de niveau** au milieu des ennemis : la colonne, l'onde qui les repousse, puis les cartes. Garde le doigt sur une carte (elle
   s'écrase), relâche : elle vole vers le héros.
7. Laisse-toi blesser jusqu'à moins d'un quart de ta vie : la barre et les bords de l'écran battent.

---

## Étape 494 : l'interface en verre fumé (23/12/2026)

**Ce qu'on a fait** : ton style « Verre » (noir fumé, liseré d'or) dans tout le jeu : combat, dialogues, cartes, menus, écran de fin.
L'écriture est provisoire, en attendant ton choix.

**Notions apprises**
- **Un seul endroit pour les couleurs** : `style_verre.gd` contient l'or, le verre, la nuit... Avant, chaque écran avait son propre doré.
  Changer un nombre là-bas change tout le jeu.
- **Une `StyleBox`** : l'objet que Godot appelle pour dessiner le fond d'un panneau. On a fabriqué la nôtre (`boite_verre.gd`) : elle dessine
  un dégradé, un reflet et un bord d'or. Tous les panneaux du jeu la reçoivent d'un coup, au démarrage.
- **Un dégradé avec des triangles** : la carte graphique mélange les couleurs entre les coins d'un triangle. Haut clair, bas sombre : le verre
  est fait, sans aucune image.
- **Le BBCode** : des balises dans un texte (`[b]...[/b]`) pour en colorer une partie. Une « expression régulière » trouve les nombres d'une
  description et les met en or.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (il y a de nouvelles classes).
2. F5 → hub → parle à **Zango** : la boîte est en bas, il dépasse au-dessus. Ouvre la **Collectionneuse** et le **maître d'armes**.
3. Lance une partie : regarde le disque du niveau, la barre de vie, les boutons. Monte de niveau : les nombres des cartes sont en or.
4. **Pause** : les quatre onglets. Puis abandonne la partie : l'écran de fin.

---

## Étape 495 : l'écriture du jeu (23/12/2026)

**Ce qu'on a fait** : les titres et les boutons sont en « Rempart », les textes en « Piazzolla », dans tout le jeu. Dans une description,
« 1re » et « 3e » sont maintenant en or en entier (avant, seul le chiffre l'était).

**Notions apprises**
- **Une police variable** : un seul fichier qui contient toutes les épaisseurs de lettres. On en tire trois petits fichiers : titres, texte,
  texte en gras.
- **La taille optique** : une même lettre se dessine autrement en petit et en grand. En petit, elle est plus large et plus solide. On a pris
  le dessin prévu pour les petites tailles, car le jeu se lit sur un téléphone.
- **La hauteur d'une ligne** est écrite dans la police. On donne la même à toutes les écritures : on peut en changer sans déplacer un menu.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (il réimporte les polices tout seul).
2. F5 → parle à **Zango**, ouvre la **Collectionneuse** : les textes sont dans une écriture de livre, les titres plus serrés et plus droits.
3. Lance une partie et monte de niveau : lis les cartes à la distance où tu tiens ton téléphone.

---

## Étapes 496 et 497 : la livraison de l'atelier 3D (23/12/2026)

**Ce qu'on a fait** : l'Horlogerie et le Cirque ont leurs vrais décors (37 nouvelles pièces : horloges, chaudières, cages, manège, grande
roue...). Le rouage du Coucou, la carte de l'Illusionniste, la balle des Acrobates et les couteaux de la Lanceuse sont aussi de vrais modèles.

**Notions apprises**
- **Un nom commun plutôt qu'une adresse** : le jeu demande « `manege` » au kit du monde. Tant que la pièce n'existait pas, il fabriquait
  une version simple. Le jour où l'atelier livre une pièce du même nom, elle prend sa place, sans changer une ligne de code.
- **Garder les proportions** : pour faire tenir une guirlande prévue pour un mur de 4 m sur un mur de 3 m, on multiplie ses trois
  dimensions par le même nombre (0,75). Si on n'écrasait que la hauteur, un masque rond deviendrait ovale.
- **Coller plusieurs copies** : les neuf couteaux plantés ne font qu'une seule forme. La carte graphique les dessine d'un coup.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (il importe les nouveaux modèles tout seul, attends la fin de la barre).
2. F5 → hub → **salle d'essai** → pupitre → « Visiter un monde à part » → **l'Horlogerie**, puis **le Cirque des cauchemars**.
3. Regarde les murs, les objets, et ce qu'il y a derrière le mur du fond : il change d'une salle à l'autre.
4. Laisse tirer le **Coucou**, l'**Illusionniste**, les **Acrobates** et la **Lanceuse de couteaux** : tu dois reconnaître leurs projectiles.

**Étape 498, un détail vu sur les photos** : les petits rouages perdus au milieu du sol ressemblaient à ceux que tire le Coucou. On les a
mis le long des murs, comme la balle de jonglage du Cirque. Un joueur ne doit jamais esquiver un simple décor.

## Étape 499 : les grands décors du fond des Ruines, de la Crypte et du Volcan (23/12/2026)

**Ce qu'on a fait** : l'atelier 3D a livré 15 nouvelles pièces, celles qu'on voit au loin derrière le mur du fond : la tour éventrée, le
moulin et sa roue qui tourne, le théâtre, le colosse ; la cathédrale, deux clochers, deux collines de tombes, la faucheuse ; le four-ogre,
le dragon vaincu, le heaume du démon et l'escalier des géants. Elles remplacent les versions simples.

**Notions apprises**
- **Ajouter sans programmer** : la Crypte a deux décors de plus. Il a suffi d'écrire leurs noms dans une liste de sa fiche
  (`grand_decor_crypte.tres`). C'est l'intérêt de ranger les choix dans des fiches, à part du code.
- **Un sac de billes** : chaque salle pioche un décor dans un sac, et on ne remet les billes que quand il est vide. Deux salles de suite n'ont
  donc jamais le même. Plus il y a de billes, plus les parties sont variées.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation des modèles).
2. F5 → lance une partie : dans chaque salle des **Ruines**, regarde derrière le mur du fond. Le décor change à chaque salle.
3. Même chose dans la **Crypte** et le **Volcan**, plus loin dans la partie.

## Étape 500 : les images de chargement avec les nouveaux décors (23/12/2026)

**Ce qu'on a fait** : les 9 scènes montrées pendant les chargements ont été photographiées à nouveau (chacune debout et couchée, donc 18
images). On y voit les nouveaux décors du fond, et la Crypte est plus claire. L'Horlogerie et le Cirque n'y apparaissent pas : c'est voulu.

**Notion apprise**
- **Remplacer un fichier sans rien casser** : les nouvelles images portent exactement le même nom que les anciennes, au même endroit. Le code
  ne connaît que ce nom, il n'y a donc rien d'autre à changer.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation des images).
2. F5 → lance une partie : l'image apparaît sous « Chargement… ». Reviens au hub et recommence, elle change à chaque fois.

## Étape 501 : les dégâts de tous les sorts doublés (23/12/2026)

**Ce qu'on a fait** : chaque sort du héros frappe deux fois plus fort, à ses trois niveaux. Exemples : Boule de feu 60 → 120, Torrent 30 → 60,
Ruée d'orage 90 → 180, Embrasement niveau 3 jusqu'à 600. La fée Rouquine et Âme sœur sont doublées aussi. La Brûlure, les gouttes et les
orbes d'eau ne changent pas : ce sont des effets des éléments, pas des sorts. Les sorts des ennemis ne changent pas non plus.

**Notion apprise**
- **Une fiche partagée** : l'éclair de la Ruée d'orage était la même fiche que celui de l'objet Mjölnir. Changer la fiche aurait renforcé les
  deux. On a donc fait une copie pour les sorts (`eclair_sort.tres`). Avant de changer un nombre, il faut regarder qui d'autre s'en sert.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot.
2. F5 → va à la **salle d'essai**, prends un sort au pupitre et lance-le sur le mannequin : la Boule de feu affiche environ 120 (plus avec tes bonus).
3. Au hub, chez le **maître d'armes**, onglet Sorts : les chiffres écrits sur les cartes sont les nouveaux.

## Étapes 502 à 504 : le Banquier du temps, le boss de l'Horlogerie (23/12/2026)

**Ce qu'on a fait** : le combat qu'on a inventé ensemble est programmé en entier. Le boss a un **corps provisoire** (des boules, des boîtes et
des cylindres), que l'atelier 3D remplacera. Il est dans la salle d'essai et à la fin de l'Horlogerie.

**Notions apprises**
- **Une machine à états** : sa porte est toujours dans UN état parmi quatre (en main, plantée, au sol, en train de revenir). Chaque règle demande
  d'abord « dans quel état est la porte ? ». On évite ainsi les cas impossibles, comme une porte brisée deux fois.
- **Séparer les règles et l'image** : un script tient les règles du combat (`banquier_temps.gd`), un autre dessine le corps
  (`corps_banquier.gd`). Quand le vrai modèle arrivera, on changera le deuxième sans toucher au premier.
- **Un essai automatique** : à chaque envoi, GitHub joue chaque règle du combat tout seul (trois coups bloqués, un contre parfait, l'abri...) et écrit
  le résultat. Si un changement futur casse une règle, on le saura tout de suite.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot.
2. F5 → hub → **salle d'essai** → pupitre → ennemis → **Le Banquier du temps**.
3. Frappe-le avec tes coups normaux : « Bloqué », et l'aiguille avance (sur sa porte et au sol autour de lui).
4. Attends que l'aiguille soit dans le **rouge** (après 9 h), puis lance une attaque **chargée** : tout explose, il tombe assis. Frappe son ventre, de face.
5. Quand sa porte revient dans sa main avec un éclat, lance une chargée : **contre parfait**.
6. Pendant la **Grande aiguille**, cours dans la zone **bleue**, entre lui et sa porte.
7. Pour le voir à sa vraie place : pupitre → « Visiter un monde à part » → l'Horlogerie (8 salles, puis lui).

## Étape 505 : les grands décors du fond du Glacier (23/12/2026)

**Ce qu'on a fait** : l'atelier 3D a livré les 4 derniers grands décors du fond, ceux du Glacier : le phare devant une vague gelée, le village
d'igloos sur ses piliers, le palais de glace et son flocon géant, le dragon enroulé autour de son œuf. Ils remplacent les versions
simples. Tous les mondes ont maintenant leurs vrais grands décors.
Trois images de chargement ont été refaites pour les montrer.

**Notion apprise**
- **Un seul nombre peut régler un problème** : dans la salle la plus étroite, deux de ces décors se touchaient. L'atelier avait calculé la bonne
  distance : on les a écartés de 50 cm, et leur rocher de glace a été élargi pour les porter en entier.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation des modèles).
2. F5 → lance une partie et va jusqu'au **Glacier** (monde 2). Derrière le mur du fond de chaque salle, il y a **deux** grands décors, différents
   d'une salle à l'autre.

## Étapes 506 à 508 : la Veuve de minuit, le nouveau boss de l'Horlogerie (23/12/2026)

**Ce qu'on a fait** : le Banquier du temps laisse sa place à une **araignée-montre géante**. Elle a 12 pattes, une par heure, et un **cadran sur le dos** qui
commande tout le combat : son aiguille te vise, tes coups avancent l'heure, et dans le quart rouge on peut le faire sauter. Son corps est
**provisoire** (des formes simples) en attendant l'atelier 3D.

**Notions apprises**
- **Faire marcher un personnage sans animation** : chaque pied reste planté dans le sol pendant que le corps avance. Quand il est trop loin de sa
  place, la patte fait un pas. Le jeu connaît la hanche et le pied : il calcule où mettre le genou, comme le 3e sommet d'un triangle dont on
  connaît les trois côtés. On appelle ça la **cinématique inverse**. Avantage : elle marche bien dans tous les sens, même poussée, et enjambe les piliers.
- **Une forme peut porter les règles** : avant, la jauge du boss était un cadran posé sur un bouclier. Maintenant le cadran EST le boss : il montre qui est
  visé, il protège, il compte les coups, il cache le point faible. Moins de choses à expliquer, plus de choses à voir.
- **Garder ce qui marche** : les règles du Banquier avaient chacune leur essai automatique. On a changé la forme et gardé ces essais : on sait tout de suite si
  une règle s'est cassée en route.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot.
2. F5 → hub → **salle d'essai** → pupitre → ennemis → **La Veuve de minuit**.
3. Regarde l'aiguille sur son dos : elle pointe vers toi. Quand une patte se lève, frappe le corps avec tes coups normaux : l'aiguille tourne, la patte
   qui frappe n'est plus la même, le coup passe à côté.
4. Continue jusqu'au **rouge** (après 9 h), puis lance une attaque **chargée** : le cadran saute, elle s'effondre. Frappe le sablier rouge.
5. Quand le cadran se referme (éclat bleu), lance une chargée : **contre parfait**.
6. Pendant la **Grande aiguille**, cours dans la zone **bleue**, derrière elle, sous son cadran levé.
7. À la moitié de sa vie, elle saute au plafond : sors de son **ombre** avant que l'aiguille arrive à minuit.
8. Pour voir son entrée à sa vraie place : pupitre → « Visiter un monde à part » → l'Horlogerie (8 salles, puis elle).

## Étape 516 : le vrai modèle de la Veuve de minuit (24/12/2026)

**Ce qu'on a fait** : l'atelier 3D a livré la Veuve de minuit. Ses 10 morceaux (boîtier, cadran, aiguille, mécanisme, sablier, tête, yeux, cuisse,
patte et Grande aiguille) remplacent les formes simples faites en code. Son combat n'a pas changé d'un chiffre.

**Notions apprises**
- **Séparer les règles et l'image** : le combat est dans un script, le corps dans un autre. On a donc pu changer tout le corps sans toucher au combat.
- **Pas besoin d'animation** : le fichier ne contient que des morceaux immobiles. Le jeu les fait marcher, s'ouvrir et tourner, comme avant.
- **Tout ce qui grandit ne grandit pas pareil** : en s'étirant seulement en longueur, le moyeu rond de la Grande aiguille devenait un ovale plat. Elle grandit
  maintenant dans tous les sens à la fois.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation du modèle).
2. F5 → hub → **salle d'essai** → pupitre → ennemis → **La Veuve de minuit**. Même combat qu'avant, avec son vrai corps.
3. Fais sauter son cadran : dessous, on voit les rouages et le sablier rouge.

## Étapes 509 et 515 : l'Échiquier, un nouveau monde en construction (24/12/2026)

**Ce qu'on a fait** : un nouveau monde, tout en noir et blanc : une arène de gladiateurs en ruine où deux armées d'échecs se sont battues. Le sol est
un échiquier cassé, avec des chemins de terre et des trous d'obus, différents dans chaque salle. Derrière le mur, une pièce géante : un cavalier, un
Roi renversé, une main qui tient un pion...
L'atelier 3D a livré les **39 pièces** du décor. On les a comparées aux nôtres, une par une : mêmes noms, mêmes tailles, mais plus belles et un peu plus
légères. On garde les siennes, et on retire les nôtres. Les ennemis de ce monde ne sont pas encore là : des Porte-dalles les remplacent.

**Notions apprises**
- **Un nom bien choisi évite du travail** : le jeu demande une pièce par son nom (« rempart_damier »). Comme l'atelier a gardé les mêmes noms, il a suffi de
  remplacer deux fichiers. Aucune ligne de code à changer.
- **Une première version sert à avancer** : nos pièces simples ont permis de régler la lumière, le sol et les salles sans attendre. Quand la vraie version
  arrive, on jette l'ancienne sans regret.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre → **visiter un monde** → **l'Échiquier**.
3. Première salle : le grand Cavalier est derrière le mur du fond. Change de salle : le grand décor change à chaque fois.
4. Regarde le sol : des dalles fendues, un chemin de terre, un trou d'obus. On marche dessus normalement, rien n'est solide.

## Étapes 510 à 514 : l'Échiquier, sa règle et ses six ennemis (24/12/2026)

**Ce qu'on a fait** : l'Échiquier se joue. Toutes les 8 s, c'est au tour d'un camp, les blancs ou les noirs ; l'autre attend sans bouger et reçoit 30 % de
dégâts en plus. Un grand sablier en haut de l'écran montre à qui c'est. Ses six ennemis sont là, avec des modèles provisoires animés par le jeu :
le Pion gladiateur, la Tour en char, l'Augure, le Destrier, César et l'Impératrice (mini-boss).

**Notions apprises**
- **Une base commune** : les six ennemis partagent le même script de base (`piece_echecs.gd`) : leur couleur, l'attente de leur tour, l'animation « sonné ».
  Chaque ennemi n'écrit que ce qu'il a de différent. C'est l'**héritage**.
- **Un arbitre à part** : aucun ennemi ne compte les 8 secondes. Un seul nœud, `TourDeJeu`, donne le tour et pose un statut sur ceux qui attendent. Les
  ennemis regardent juste s'ils portent ce statut.
- **Deviner un tir** : pour sauter devant un allié, le Pion prolonge la route de chaque projectile et regarde s'il passe à moins de 45 cm de quelqu'un.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre → **visiter un monde** → **l'Échiquier**.
3. Regarde le sablier en haut : frappe les pièces qui ont un petit sablier au-dessus de la tête, esquive les autres.
4. **Pion** : tes coups sont « Bloqués ». Une attaque chargée brise son bouclier. Lance un sort sur un autre ennemi : le Pion saute devant.
5. **Tour en char** : reste en face d'elle, dos à un mur éloigné, puis écarte-toi de la bande rouge : elle s'écrase et reste sonnée.
6. Au pupitre, choisis **César** : vaincs ses deux porteurs, puis lui. Ajoute d'autres pièces de sa couleur avant, pour voir l'échec et mat.
7. Au pupitre, choisis **l'Impératrice** : place-toi entre deux lances, puis frappe pendant ses 3 s sans défense.

## Étapes 517 à 522 : l'épée refaite, le Foo fighter, la flaque et la Loterie en spectacle (24/12/2026)

**Ce qu'on a fait**
- **Règles** : l'expérience arrive à la fin de la salle ; le ralenti du dernier coup dure 1 s entière ; les dégâts ont la couleur de leur élément.
- **Épée** : 8 anciens coups et l'Estoc retirés ; 6 nouveaux coups (Coup bondissant, X, Demi-lune, Harpon de lame, Fend-terre, Assaut aérien) et une
  spéciale, le Coup de grâce, qui achève un ennemi à terre. Un ennemi étourdi tombe maintenant à terre.
- **Taijutsu** : le Foo fighter remplace la Prise de lutte (17 coups de poing, puis × 4, × 16, × 42).
- **Résurgence** : dans l'eau, garde le bouton du sort appuyé pour devenir une flaque.
- **Objets** : Dernière étincelle, La buveuse, Sillage d'écume ; l'Essence de poursuite offre une spéciale gratuite.
- **Loterie** : une scène, des rideaux, des projecteurs, une roue dorée.

**Notions apprises**
- **Une technique = un petit script posé sur le coup** : le Coup bondissant, le Harpon, le Foo fighter... Chacun a son script, créé quand le coup part et
  retiré à la fin. Règle d'or : **tout ce qu'il change sur le héros** (invulnérable, collisions, caméra), **il le rend** dans `terminer()`.
- **Garder un nom de fichier** : la Prise de lutte a changé de nom et de coups, mais son fichier s'appelle toujours `prise_de_lutte.tres`. La sauvegarde du
  joueur retient ce chemin : si on le changeait, son choix serait perdu.
- **Dessiner par-dessus** (étape 523) : la carte graphique cache ce qui est derrière un objet (le « test de profondeur »). Une trace de lame juste devant
  le héros était donc cachée par lui et par l'ennemi ; `depth_test_disabled` dans son shader la dessine toujours au-dessus.
- **« Appuyé » ou « vient d'appuyer »** : `is_action_just_pressed` répond oui une seule fois, au moment de l'appui ; `is_action_pressed` répond oui tant
  que le doigt reste dessus. La flaque commence avec le premier et dure grâce au second.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **maître d'armes** : l'épée a sa nouvelle liste de coups. Mets la Demi-lune en 3e coup si elle est débloquée.
3. **Salle d'essai**, avec des squelettes : Coup bondissant, X, puis un coup qui projette ; dès que l'ennemi est à terre, appuie sur la **spéciale**.
4. Choisis le **Taijutsu** et le Foo fighter chez le maître d'armes ; en salle d'essai, colle-toi à un squelette et appuie sur la spéciale.
5. Pupitre → sort **Résurgence** : lance-le, puis **garde le bouton appuyé** sans sortir de l'eau. Glisse sous un ennemi, puis relâche.
6. Pupitre → « Poser : **Loterie** » : approche-toi, les rideaux s'ouvrent ; parle au forain.
7. En partie : bats tous les ennemis d'une salle. L'arc pâle autour de ton niveau se remplit pendant le combat ; les cartes arrivent à la fin.

## Étapes 524 et 525 : le Coup de grâce en 2 s, et les vrais ennemis de l'Échiquier (24/12/2026)

**Ce qu'on a fait** : la spéciale de l'épée revient en 2 s. Les six ennemis de l'Échiquier ont leurs modèles définitifs, faits par l'atelier 3D ; ils
remplacent mes marionnettes. Leurs animations montrent ce qu'ils perdent : le bouclier arraché, l'étendard planté, la litière cassée.

**Notions apprises**
- **Garder les mêmes noms** : les fichiers de l'atelier portent les noms de mes modèles provisoires. Il a suffi de les remplacer, sans toucher aux scènes.
- **La vitesse des pieds** : une animation de marche est faite pour une vitesse (ici 1,5 m/s). Si l'ennemi va plus vite, le jeu accélère l'animation
  d'autant, sinon ses pieds glissent. C'est le réglage `vitesse_marche` de la fiche du modèle.
- **Caler deux personnages** : les porteurs de César copient à chaque image l'instant de SON animation. Sans cela, ils finiraient par marcher à contretemps.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre → **visiter un monde** → **l'Échiquier**.
3. Frappe un Pion avec une attaque **chargée** : son bouclier s'envole et tombe derrière lui.
4. Avec l'épée, étourdis ou projette un ennemi, puis enchaîne deux **Coups de grâce** : le bouton revient en 2 s.

## Étapes 526 à 528 : les deux boss de l'Échiquier, et sa place dans la partie (24/12/2026)

**Ce qu'on a fait** : l'atelier 3D a livré les deux boss ; les voici avec leur combat. Les **Deux Mains** jouent aux échecs avec des pièces géantes ;
**Gambit** est une boîte d'échecs vivante qui a mangé le Roi. L'Échiquier est maintenant un vrai monde de la partie : le 3e monde est la Crypte
ou l'Échiquier, tiré au hasard à chaque partie.

**Notions apprises**
- **Un chef invisible** : les Deux Mains, c'est trois personnages. Un « chef » qu'on ne voit pas porte la vie et décide ; chaque main lui transmet
  les coups qu'elle reçoit (`points_de_vie.relais`). On évite ainsi deux barres de vie à tenir d'accord.
- **Une main gauche faite avec la droite** : le modèle n'existe qu'une fois. L'échelle -1 sur un axe le retourne, comme dans un miroir.
- **Séparer les règles et l'image** : `gambit.gd` sait qui a mal et quand ; `corps_gambit.gd` ouvre la gueule, tord la langue et plie les pattes. On
  peut changer l'un sans casser l'autre.
- **Un monde « jumeau »** : la fiche de la Crypte cite celle de l'Échiquier (`Monde.jumeau`). La partie tire à pile ou face au départ. C'est
  un **chemin** écrit en texte et non une fiche : le jeu ne charge l'Échiquier que s'il est tiré.
- **Un très grand ennemi cache le héros** : quand il passe devant la caméra, il devient transparent (`CorpsTransparent`).

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre → liste des ennemis → **Les Deux Mains**, puis **Gambit, la boîte affamée**. (« Invincible : oui » aide.)
3. Les Deux Mains : attends qu'une main **tienne une pièce**, et donne-lui une attaque **chargée** : elle la lâche et s'ouvre, sonnée 3 s.
4. Fais descendre leur vie à la moitié : elles se rassemblent, puis soulèvent la salle. Tout glisse ! Une attaque chargée sur une main arrête tout.
5. Gambit : fermée, tes coups font « Bloqué ». Une **chargée** la force. Ouverte, frappe-la **de face** : les dégâts doublent (« Le Roi ! »).
6. Mets un pion entre elle et toi quand sa langue part : c'est lui qu'elle avale.
7. À la moitié de sa vie, elle devient un **livre** : va du côté qui n'est pas rouge, puis change de côté.
8. En partie : lance plusieurs parties. Après le Glacier, tu arrives tantôt dans la Crypte, tantôt à l'Échiquier.

## Étapes 529 à 534 : l'épée plus vive, une eau vivante et la Toupie céleste (24/12/2026)

**Ce qu'on a fait** : le Coup de grâce, le harpon et le Saut en vrille sont refaits ; la Résurgence a une vraie eau et se lance au milieu d'un combo ;
le maître d'armes montre les niveaux 2 et 3 d'un sort quand on reste appuyé dessus ; l'arme de jet a un nouveau coup, la Toupie céleste.

**Notions apprises**
- **Un bug caché par un autre changement** : l'amélioration du sort était proposée « quand le niveau EST 10 ». Depuis que l'expérience arrive d'un bloc à la
  fin de la salle, on peut passer de 9 à 11 : le 10 n'est jamais vu. La règle est devenue « quand le niveau est AU MOINS 10 et que le sort n'a pas
  encore son niveau 2 ». Comparer avec `>=` résiste mieux aux sauts qu'une égalité.
- **Hériter pour n'écrire que la différence** : la Toupie céleste `extends ShurikenRevenant` (la Lune revenante). Elle sait déjà partir et revenir ; on n'a
  écrit que l'arrêt au milieu. `super._faire_demi_tour()` appelle la version du parent quand c'est l'heure de rentrer.
- **L'appui long** : quand le doigt se pose, on lance un petit compte à rebours (0,42 s). S'il est toujours là, au même endroit, c'est un appui long ;
  s'il a bougé, il fait défiler la liste ; s'il est parti avant, c'est un choix.
- **Deux surfaces au même endroit clignotent** : le tapis de la Loterie et les dalles étaient presque à la même hauteur ; la carte graphique ne savait pas
  laquelle dessiner devant (« z-fighting »). Le tapis est maintenant épais et passe nettement au-dessus.
- **Une eau faite de formules** : le dessin de la source est un petit programme (shader) qui mélange des vagues rondes et des reflets qui bougent. Aucune
  image, une seule forme : ce n'est presque rien pour le téléphone.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **maître d'armes** → onglet **Sorts** : reste appuyé (ou clic droit) sur un sort. Les niveaux jamais obtenus affichent « ??? ».
3. **Salle d'essai**, épée : mets le Harpon après un coup qui projette ; il va chercher l'ennemi projeté. Puis la spéciale sur un ennemi à terre.
4. Pupitre → sort **Résurgence** : lance-le au milieu d'un combo. Dans l'eau, garde le bouton appuyé ; change son niveau avec le pupitre (5 m, 7 m).
5. Arme de jet : la **Toupie céleste** se débloque après 200 utilisations (3 m, 1 s sur place, puis elle revient).
6. En partie : finis une salle en gagnant deux niveaux ; les choix s'enchaînent vite, et aux niveaux 10 et 20 ton sort s'améliore toujours.

## Étapes 535 et 536 : un ruban d'eau et un dragon pour le Typhon mystique (24/12/2026)

**Ce qu'on a fait** : pendant le typhon, les orbes laissent une traînée d'eau qui se referme en anneau (Typhon 1 et 2). Avec Typhon mystique 3, elles
deviennent un dragon d'eau enroulé autour du héros. Seulement du dessin : aucune règle ne change.

**Notions apprises**
- **Déformer une forme avec la carte graphique** : le fichier du dragon le contient tout droit, comme un crayon. À chaque image, le shader
  (`dragon_typhon.gdshader`) demande pour chaque point « à combien de mètres derrière le cou es-tu ? » et le pose à cet endroit du cercle. Ni squelette,
  ni animation : une formule. C'est la fonction `vertex()` qui déplace les points, et `fragment()` qui les colore (écailles, éclats de lumière).
- **Des nombres cachés dans la forme** : chaque point d'un modèle a des coordonnées en plus (UV, UV2). On y a écrit « où ta pièce est accrochée » et
  « es-tu souple ? » : les cornes restent rigides, la crinière et les moustaches flottent.
- **Un modèle fabriqué par un programme** : `outils/modeles/construire_typhon.py` écrit le fichier `.glb` lui-même. Pour un dragon plus gros ou d'autres
  cornes, on change un nombre et on relance.
- **Séparer la règle du dessin** : `TyphonMystique` décide (qui est touché, combien de temps), `EauTyphon` dessine. On a pu tout changer à l'écran sans
  toucher une ligne des dégâts.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre : prends **Typhon mystique** et une carte qui crée des orbes d'eau (**Source de Njord** : la spéciale en pose 3).
3. Pose quelques orbes, puis lance ton sort : le ruban apparaît. Avec beaucoup d'orbes, il devient un anneau.
4. Prends **Typhon mystique 2**, puis **3**, et recommence : cette fois, c'est le dragon. Avec 1 ou 2 orbes il est petit ; avec 9, il fait tout le tour.

## Étapes 537 à 541 : la livraison de l'atelier 3D et la scène des combinaisons (24/12/2026)

**Ce qu'on a fait** : le Loup-garou court et bondit avec ses nouvelles animations ; la Crypte a son sol « les eaux mortes » ; l'Onde tranchante est une
bourrasque à la couleur de l'élément ; sept coups d'épée ont leur vraie animation ; et quand une combinaison élémentaire se déclenche, le jeu se fige et
le héros fait un grand geste.

**Notions apprises**
- **Arrêter le jeu sans tout arrêter** : `get_tree().paused = true` fige tout, sauf les nœuds en `PROCESS_MODE_ALWAYS`. Pour la scène, seuls la caméra,
  le modèle du héros et la scène elle-même continuent.
- **Tout rendre, quoi qu'il arrive** : la scène emprunte la caméra, la lumière, les armes du héros. Une seule fonction (`_liberer()`) rend tout ; elle est
  aussi appelée si la scène disparaît en route (changement de salle). Sans ça, un oubli laisserait la caméra de travers pour toute la partie.
- **Une case à cocher plutôt qu'un nombre dans le code** : « à chaque fois » ou « une fois par salle » se règle dans une fiche
  (`donnees/combinaisons/*.tres`), sans toucher un script.
- **Caler une animation sur la règle** : l'attaque dure ce que dit sa fiche ; l'animation est jouée plus ou moins vite pour que sa lame touche au bon moment.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre : prends la carte **Kirin** et une carte qui crée des orbes d'eau, puis remplis le nuage : la scène se joue.
3. Prends **The Lover** et lance ton sort : une scène à chaque flèche. **Trop souvent ?** Ouvre `donnees/combinaisons/the_lover.tres` et décoche
   « A Chaque Fois » : une scène par salle, puis le geste seul.
4. Épée : essaie l'**Onde tranchante** sans élément, puis avec du feu, de l'eau, du vent, de la foudre.

## Étapes 542 à 545 : l'image qui se coupe et la vieille version (24/12/2026)

**Le bug** : sur iPhone, l'écran devient noir avec « WebGL context lost », puis le jeu repart sur une version vieille de plusieurs jours.

**Ce qu'on a trouvé**
- **La vieille version** : le navigateur garde une copie de la page. Après la coupure, il ressortait cette copie sans demander au site s'il y avait du
  nouveau. La page compare maintenant son numéro à celui du site (`version.txt`), et va chercher la bonne.
- **La coupure** : une carte graphique a sa propre mémoire. Quand un jeu en prend beaucoup, le téléphone peut la reprendre d'un coup. On l'a mesurée dans
  un vrai navigateur (étape 542), puis on a enlevé ce qui ne se voyait pas (étape 544).

**Notions apprises**
- **Mesurer avant de corriger** : on ne devine pas ce qui prend de la place, on le compte. Les images prenaient environ 190 Mo à la taille d'un iPhone,
  dont la moitié pour des choses qu'on ne voyait pas.
- **Deux fois plus fin = quatre fois plus lourd** : une image a une largeur ET une hauteur. L'ombre du soleil passe de 4096 à 2048 points de côté : quatre
  fois moins de mémoire, et de travail à chaque image.
- **La finesse d'un écran** : un iPhone a 3 points par côté là où le jeu en compte 1, donc 9 en tout. À 2 par côté (4 en tout), l'œil ne voit presque pas
  la différence, et tout l'écran pèse deux fois moins.
- **Ranger des images dans une image** : Godot range les lettres dans des carrés de 256 points. Un emoji en faisait 136 : un seul par carré, le reste
  était perdu. Réduit à 116, il en tient quatre.
- **Réserver à la bonne taille** (étape 545) : un moteur réserve de la place d'avance, pour les plus gros jeux. Le nôtre gardait 21 réserves de 2 Mo rien
  que pour dessiner ses menus : elles passent à 256 Ko, et Godot en ajoute une s'il en manque. Pareil pour les calculs de la physique (32 Mo → 8 Mo).
- **Prévoir l'échec** : on ne peut pas empêcher un téléphone de reprendre sa mémoire. Alors la page l'explique, note où c'est arrivé, et la sauvegarde se
  fait à chaque salle.

**Comment tester**
1. Sur ton téléphone, ouvre le jeu et recharge la page **une fois** (la première fois seulement).
2. Au hub, lis le panneau devant la statue : il doit dire « Mise à jour n° 139 » (ou plus).
3. Joue une partie. Puis Pause > Options > Image : si le téléphone a coupé l'image, le nombre de fois et l'endroit y sont écrits.
4. Compare les qualités **Normale** et **Belle** : si tu préfères la finesse de Belle et que rien ne se coupe, garde-la.

## Étapes 546 à 549 : l'épée, la Jarre et le Repos des Danaïdes (24/12/2026)

**Ce qu'on a fait** : le Foo fighter a sa vraie animation ; le Saut en vrille et le Harpon vont plus vite et plus loin ; la Traversée amène le héros
devant sa cible ; le Coup de grâce touche toujours ; un objet d'eau fait tomber les ennemis ; et une nouvelle salle vend des soins.

**Notions apprises**
- **Le bug du Coup de grâce** : la règle demandait « est-il à terre ? » au départ, mais l'ennemi continuait de se relever pendant le saut. Le héros
  arrivait sur un ennemi debout. Une action qui dure doit **tenir** sa cible dans l'état dont elle a besoin, pas seulement la vérifier au début.
- **Une petite tolérance** : un ennemi debout depuis moins de 0,35 s compte encore comme « à terre ». Le joueur a appuyé au bon moment, à un clin d'œil
  près : le jeu lui donne raison. Presque tous les jeux d'action font ça.
- **Un objet qui compte** : la Jarre n'a pas de code à elle dans chaque sort d'eau. Toutes les gouttes sont le même projectile (`ProjectileChercheur`) :
  il la prévient quand il part et quand il touche. Une seule porte d'entrée, et les prochaines gouttes compteront toutes seules.
- **Les comptes sont notés sur celui qu'ils concernent** : les gouttes lancées sur le héros, les gouttes reçues sur chaque boss (`set_meta`). Le fichier
  de l'objet, lui, est partagé : y écrire un nombre le changerait pour tout le monde.
- **Un prix qui se multiplie** : 20 × 2,7 × 2,7... = `premier * pow(2.7, achats)`. Après 5 achats, il est 143 fois plus cher : le jeu n'a pas besoin de
  limiter le nombre d'achats, le prix s'en charge.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre : « Poser : Repos Danaides », puis « + 100 or » plusieurs fois. Fais-toi blesser, et parle à The Lover (E).
3. Pupitre : prends la **Jarre des Danaïdes** et des cartes d'eau (Combo d'eau, Fiole d'averse). Frappe : après 20 gouttes, la grosse fait tomber.
4. Épée : fais tomber un ennemi (Demi-lune), attends qu'il **commence à se relever**, puis lance le Coup de grâce : il touche.
5. Maître d'armes : mets la **Traversée** dans ton combo : tu dois te relever devant l'ennemi, sans avoir été touché.

## Étape 550 : l'image coupée sur iPhone, la suite (25/12/2026)

**Le bug** : une partie sur trois environ, l'image se fige une seconde et demie, puis le panneau « L'image du jeu s'est coupée » apparaît.

**L'enquête**
- La mémoire n'était plus en cause : 145 Mo au moment de la coupure, c'est peu. Et une coupure est arrivée au bout d'une minute.
- On a comparé les heures : les coupures commencent juste après la version où le **Coup de grâce** laisse des silhouettes dorées derrière le héros.
- Pour figer une silhouette, Godot allait **relire** la forme du héros dans la mémoire de la puce graphique : une trentaine de lectures par silhouette,
  22 silhouettes par seconde.

**Notions apprises**
- **La puce graphique est une autre pièce de la maison** : le jeu lui passe ses commandes par la porte, sans attendre. Lui demander « rends-moi cette
  forme » oblige tout le monde à s'arrêter jusqu'à sa réponse. Une fois, ça ne se voit pas ; des centaines de fois par seconde, le téléphone craque.
- **Copier la pose plutôt que la forme** : la silhouette montre le même modèle que le héros, avec une copie de la position de ses os. Les os sont dans
  la mémoire du jeu : personne n'attend.
- **Resservir plutôt que refabriquer** : dix silhouettes suffisent. Quand l'une s'éteint, elle sert à la suivante.
- **Une boîte noire** : comme dans un avion, la page garde les dernières secondes. Si l'image se coupe encore, le bouton « Copier le rapport » dit ce qui
  se passait juste avant : on n'a plus à deviner.

**Comment tester**
1. Sur ton iPhone, recharge la page une fois. Au hub, le panneau devant la statue doit dire « Mise à jour n° 141 ».
2. Joue à l'épée avec le **Coup de grâce** : les silhouettes dorées doivent être toujours là, pareilles.
3. Si l'image se coupe encore : appuie sur **Copier le rapport** et colle-le dans la conversation (il reste aussi dans Pause > Options > Image).

## Étapes 551 à 555 : trois coups, le Lotus et une cendre (25/12/2026)

**Ce qu'on a fait** : le Taijutsu gagne trois coups qui mettent l'ennemi en l'air et une spéciale qui l'écrase au sol la tête la première ; un objet fait
grandir la spéciale à chaque victoire ; la salle de soins attend toujours avant le boss ; et quatre réglages (Fend-terre, Toupie, mini-boss, Kirin).

**Notions apprises**
- **Un coup qui ouvre, une spéciale qui ferme** : les trois coups posent le même état, « En l'air », et le Lotus cherche cet état. Il ne connaît pas les
  coups. Le jour où un autre coup, une arme ou un sort mettra en l'air, le Lotus marchera avec, sans rien changer.
- **Deux corps, un seul mouvement** : pendant le Lotus, c'est le héros qui commande. À chaque image, il calcule sa hauteur et son tour, et dit à
  l'ennemi « mets-toi là, dans ce sens ». Si chacun calculait le sien, ils se sépareraient.
- **Toujours prévoir la sortie** : une action longue peut finir de cinq façons (elle touche, l'ennemi disparaît, il meurt en vol, le joueur fait une
  roulade, on change de salle). Une seule fonction, `terminer()`, rend tout ce qui a été changé. On l'écrit en premier.
- **Avant le boss, une porte imposée** : la partie demande « reste-t-il des salles ? Non : a-t-on déjà vu le Repos ? Non : une seule porte, vers lui ».
  Le Repos est une salle en plus : s'il comptait, les ennemis suivants seraient plus forts et le monde plus court.
- **S'inspirer sans copier** : les gestes viennent de Tekken, Street Fighter, Mortal Kombat et Naruto, mais les noms, les couleurs et les formes sont à
  nous.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre : arme **Taijutsu**. Ses trois nouveaux coups se débloquent en jouant (750, 900 et 1 100 utilisations).
3. Maître d'armes → Taijutsu → spéciale **Lotus**. Frappe avec l'Uppercut céleste (ou un nouveau coup), puis lance la spéciale : l'ennemi s'écrase la
   tête la première et l'onde repousse les autres. Sans ennemi en l'air : « Personne en l'air », et la spéciale reste prête.
4. Épée, **Fend-terre** : laisse un ennemi venir derrière toi, il est touché aussi.
5. Une vraie partie : après la dernière salle d'un monde, une seule porte : le **Repos des Danaïdes**, puis le boss.

## Étape 556 : l'image coupée sur iPhone, la vraie cause (25/12/2026)

**Le bug** : cinq parties sur six coupées, souvent après une minute. Les trois rapports copiés après les coupures ont donné la piste.

**L'enquête**
- Les rapports disaient tous « environ 570 programmes » sur la puce graphique. Nos essais, eux, en comptaient 340 au même endroit.
- La différence : nos essais partent d'un appareil **neuf**. Le téléphone de la personne, lui, joue depuis des semaines.
- Pour éviter les à-coups, le jeu notait dans un fichier chaque sorte de matière déjà vue, et les préparait toutes au chargement. Ce fichier
  ne perdait jamais rien : tous les mondes, toutes les versions du jeu. Chaque jour, un peu plus lourd.
- En lisant le code de Godot, on a trouvé deux autres gaspillages : quatre programmes par matière qui ne dessinent jamais, et tout le décor dessiné
  deux fois (Godot évite ce double dessin sur les puces de téléphone, mais Safari lui cache le nom de la puce).

**Les mesures** (Chrome, monde 1, après une première séance dans tous les mondes)

| | Programmes sur la puce | Textes gardés en mémoire |
|---|---|---|
| Avant | 498 à 512, et ça montait encore | 57 Mo |
| Liste rangée par monde | 335 à 368 | 0 |
| Et programmes inutiles vidés | 302 à 325, dont environ la moitié sont vides | 0 |

Aucun Mac n'était libre chez GitHub : pas de mesure dans un vrai Safari. C'est le téléphone de la personne qui dira si les coupures ont disparu.

**Notions apprises**
- **Un programme (shader)** est une recette que la puce graphique suit pour colorier une matière. Elle doit la traduire et la garder : cela prend
  du temps et de la place.
- **Une liste qui ne fait que grandir est une bombe lente**. Tout ce qu'on garde « pour aller plus vite » doit avoir une limite et une date de fin.
- **Tester comme un vrai joueur** : un appareil neuf ne montre pas les défauts de l'usure. L'essai automatique joue maintenant une première
  séance dans tous les mondes avant de commencer.
- **Un bon rapport vaut mieux que dix suppositions** : c'est le nombre écrit dans le rapport qui a trahi le coupable.

**Comment tester**
1. Sur ton iPhone, recharge la page une fois. Au hub, le panneau devant la statue doit dire « Mise à jour n° 143 ».
2. Joue plusieurs parties, comme d'habitude, avec la Loterie et le Frère de sang si tu les croises.
3. Le premier passage dans chaque monde peut avoir de tout petits à-coups : la liste repart de zéro.
4. Si l'image se coupe encore : **Copier le rapport**, et colle-le dans la conversation.

## Étapes 557 à 561 : la livraison du Taijutsu et la vraie mise en l'air (25/12/2026)

**Ce qu'on a fait** : les 5 animations et les 4 effets de l'atelier 3D sont dans le jeu. Un ennemi mis en l'air monte d'un mètre par coup, retombe et
finit à terre. Les armes sont réglées comme demandé, et l'état Plasma a ses grands éclairs.

**Notions apprises**
- **Montrer n'est pas déplacer** : quand l'ennemi monte, seul son **modèle** monte. Son corps invisible (celui qui sert aux coups) reste au sol. C'est
  pour cela qu'une épée le touche encore à 3 m de haut, et qu'il ne peut pas passer par-dessus un mur.
- **L'ombre dit la hauteur** : sans ombre au sol, l'œil croit que l'ennemi s'est éloigné. Une ombre plus petite et plus pâle quand il monte suffit à
  comprendre.
- **Une seule porte d'entrée** : tous les coups qui mettent en l'air passent par la même fonction. La règle « 1 m par coup » est écrite une fois ; les
  coups anciens et futurs la suivent sans rien faire.
- **Le combo se construit tout seul** : en l'air → à terre → Coup de grâce. Chaque règle est simple, et c'est leur enchaînement qui fait le jeu.
- **Un éclair n'a pas besoin de transparence** : ceux du Plasma ont un cœur blanc et un bord bleu dont on ne voit que l'arrière. Ils se voient sur
  un sol clair comme sur un sol sombre, et la puce graphique travaille moins.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → **salle d'essai** → pupitre : arme **Taijutsu**. Le combo : balayage, retourné, puis le poing-canon qui explose.
3. Maître d'armes : mets **Uppercut céleste**, **Poing éclair** et **Dragon levant** dans le combo (s'ils sont débloqués). L'ennemi monte de plus en
   plus haut, puis s'écrase et reste un instant à terre.
4. Arme **épée** : Fend-terre, puis tout de suite la spéciale **Coup de grâce** sur un ennemi tombé.
5. Pupitre : carte **Blaster**, étourdis 5 ennemis : les éclairs apparaissent autour de toi pendant 7 s.

## Étape 562 : le titre figé du Super bingo, et trois réglages (25/12/2026)

**Ce qu'on a fait** : le grand titre « SUPER BINGO » ne reste plus affiché par-dessus le choix des améliorations. Le Blaster fait 60 dégâts (+50 %),
le Retourné acrobatique projette à 6 m (−3 m), le Poing-canon porte à 7 m (+1 m). Un nouvel essai automatique joue des enchaînements de trois coups
et note ce qui arrive à l'ennemi.

**Notions apprises**
- **La pause fige tout** : quand une fenêtre de choix s'ouvre, le jeu entier s'arrête, même les animations de l'interface. Le titre mettait 2,3 s à
  traverser l'écran et la fenêtre s'ouvrait après 2 s : il lui manquait 0,3 s pour finir, il restait donc là.
- **Attendre un évènement, pas une durée** : avant, la Loterie comptait « 2 secondes ». Maintenant, elle attend que le titre soit vraiment parti. Si on
  change la durée du titre un jour, rien ne se casse.
- **Une règle générale en plus** : tout grand titre se cache pendant une pause et revient après. Le même défaut ne peut donc plus arriver ailleurs.
- **Viser où l'ennemi est, pas où il était** : le Pied volant calculait son saut une seule fois, au départ. Un ennemi projeté continuait de voler, et le
  héros s'arrêtait trop tôt. Maintenant, il refait le calcul à chaque image. C'est l'essai automatique qui a montré ce défaut (0 dégât).
- **Mesurer un combo** : l'essai compte la part du temps où l'ennemi ne peut rien faire (en l'air, projeté ou à terre). C'est ce qui donne la sensation
  de le « malmener ».

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot.
2. F5 → hub → **salle d'essai** → pupitre : arme **Taijutsu**. 2e coup du combo : l'ennemi part à 6 m. 3e coup : le poing va 1 m plus loin.
3. Le Super bingo est au hasard dans la roue de la Loterie : le grand titre passe, disparaît, puis le choix s'ouvre sans rien par-dessus.

## Étapes 563 à 566 : le Shuriken explosif en deux temps, le coup Rush, quatre coups retirés (25/12/2026)

**Ce qu'on a fait** : le Shuriken explosif lance maintenant deux shurikens. Le premier explose sur l'ennemi et l'envoie en arrière ; le second se
plante derrière lui et son explosion, 0,3 s plus tard, le ramène vers le héros. Le Taijutsu gagne **Rush** : une course très rapide sur un ennemi
(d'abord celui qu'on vient de projeter), puis un coup de pied retourné qui le met à terre (70 dégâts). Lune revenante, Kunai perforant, Double jab
éclair et Ricochet sont retirés.

**Notions apprises**
- **Viser l'avenir** : quand le second shuriken part, l'ennemi est encore en train de voler. Le jeu connaît sa vitesse, donc il calcule où il sera dans
  0,3 s et plante le shuriken derrière ce point-là. Sans ce calcul, il se planterait trop près et l'explosion pousserait l'ennemi du mauvais côté.
- **Une seule horloge** : les deux explosions doivent être séparées de 0,3 s, même si le premier shuriken touche plus tôt ou plus tard. C'est donc le
  moment de la **première explosion** qui déclenche le compte à rebours de la seconde, pas le moment du lancer.
- **Régler l'arrivée plutôt que la force** : au lieu de dire « pousse de 4 m vers le héros », on dit « arrive devant le héros », et le jeu en déduit la
  distance. L'ennemi finit au bon endroit de près comme de loin.
- **Retirer un coup proprement** : on enlève ses fichiers, mais aussi tout ce qui ne servait qu'à lui (son statut, sa fiche du Lexique). Un joueur qui
  l'avait dans son combo retrouve le combo de départ, sans plantage.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → maître d'armes : mets **Shuriken explosif** dans le combo de l'arme de jet, et **Rush** dans celui du Taijutsu (s'ils sont débloqués :
   250 et 600 utilisations).
3. Lance le Shuriken explosif sur un ennemi seul : il part en arrière, puis revient juste devant toi.
4. Taijutsu : Retourné acrobatique (l'ennemi part au loin), puis Rush : le héros court derrière lui et le couche d'un coup de pied.

## Étapes 567 et 568 : les animations du double lancer, de Rush et du Poing-canon (25/12/2026)

**Ce qu'on a fait** : les quatre animations livrées par l'atelier 3D sont dans le jeu. Le second shuriken part maintenant de la main gauche du héros.
Les idées de nouveaux combos sont abandonnées : elles sont retirées des documents, on ne garde que les mesures.

**Notions apprises**
- **Un nom peut servir à deux endroits** : l'atelier a remplacé l'animation « Poing-canon », mais le dernier coup de poing de la Rafale jouait la même.
  Sans rien faire, il aurait changé lui aussi. L'ancien geste a donc été gardé sous un nouveau nom, et la Rafale utilise ce nom-là.
- **Mesurer au lieu de deviner** : l'essai automatique écrit où sont les deux mains du héros à l'instant où chaque projectile part. On voit tout de
  suite si le shuriken sort bien de la main, sans regarder les images une par une.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation des nouvelles animations).
2. F5 → hub → **salle d'essai** → arme de jet, avec **Shuriken explosif** dans le combo : un lancer à droite, un tour, un lancer à gauche.
3. Arme **Taijutsu** : avec **Rush** dans le combo, il court les bras en arrière puis fauche ; au **Poing-canon**, il saute en frappant.
4. Garde le bouton d'attaque appuyé (la Rafale) puis lâche : le dernier coup de poing garde son geste d'avant.

## Étapes 569 à 573 : réglages, Tambour de Raijin, Charge du tigre et barre de break des boss (25/12/2026)

**Ce qu'on a fait** : la Poursuite lunaire revient en 3 s et frappe × 4 ; toutes les explosions de l'arme de jet font 40 dégâts ; Rush passe à 40 ;
pendant le Foo fighter, rien ne déplace ni ne blesse le héros. Un nouvel objet de foudre, le **Tambour de Raijin**, avance la spéciale de 1 s à chaque
3e coup du combo. La **Rouquine** a un carré qui montre son temps restant, et des sphères rouges dès le niveau 2. Le Taijutsu gagne la **Charge du
tigre** (course, glissade de 2 m, deux poings qui projettent). Les boss ont une **barre de break** : vide, ils tombent par terre 5 s.

**Notions apprises**
- **Un même coup, deux compteurs** : la vie et la barre de break reçoivent le même coup, mais pas avec la même force. Au lieu de compter deux fois,
  la vie annonce « j'ai perdu 40, et ce coup compte double pour le break » ; la barre écoute cette annonce (un **signal**) et fait son calcul à elle.
- **Demander avant d'agir** : la barre ne dit pas « tombe ! » à n'importe quel moment. Elle demande d'abord au boss « peux-tu tomber ? ». La Veuve au
  plafond répond non, et la barre attend. Chaque boss a sa réponse, sans que la barre connaisse les règles de chacun.
- **Deux grands moments ne se jouent pas ensemble** : si le même coup vide la barre et fait passer le boss sous la moitié de ses PV, sa colère attend
  qu'il se relève. Sinon les deux scènes se battraient pour la caméra.
- **Glisser, c'est freiner** : la Charge du tigre ne s'arrête pas net. Sa vitesse baisse jusqu'à zéro, calculée pour parcourir exactement 2 m en 0,3 s.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot.
2. F5 → hub → **salle d'essai** → pupitre : fais apparaître un boss. Sous sa barre de vie, la barre violette « Break » : une attaque **chargée** la
   vide deux fois plus qu'un coup normal. Vide : il tombe, et elle se remplit pendant qu'il est à terre.
3. Arme **Taijutsu**, avec **Charge du tigre** dans le combo (700 utilisations) : le héros court, glisse, et l'ennemi s'envole.
4. Sort **Rouquine** : un carré orange avec un compte à rebours apparaît près de ta barre de vie. Avec une utilisation en plus, relance-la : le carré
   se remplit et des sphères rouges tournent autour d'elle.

## Étape 574 : le geste et le tigre bleu de la Charge du tigre (25/12/2026)

**Ce qu'on a fait** : l'atelier 3D a livré le vrai geste de la **Charge du tigre** (le héros glisse de profil, puis frappe un poing au-dessus de
l'autre, comme une mâchoire) et la tête d'un **tigre bleu qui rugit**, qui jaillit de ses poings à l'instant où ils touchent.

**Notions apprises**
- **Prévoir la place d'une livraison** : le jeu demandait déjà l'animation par son nom, avec un geste de secours. Il a suffi de remplacer le fichier :
  le geste de secours s'efface tout seul, sans toucher au code du coup.
- **Vérifier ce qu'on remplace** : le fichier livré contient aussi les 27 anciennes animations. On les a comparées nombre par nombre avec les nôtres
  avant de l'installer : aucune n'a changé.
- **Un effet doit dire la vérité** : la gueule du tigre s'arrête là où le coup s'arrête. Si la zone du coup grandit (Surcharge), le tigre grandit
  aussi : le joueur voit toujours ce qui est touché.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → maître d'armes : arme **Taijutsu**, avec **Charge du tigre** dans le combo.
3. Salle d'essai : lance ce coup sur un ennemi à quelques mètres. Le héros court, glisse de côté, et le tigre bleu rugit quand ses poings touchent.

## Étapes 575 à 584 : le grand lot du 28/12/2026

**Ce qu'on a fait**
- **575 et 584** : les scènes des combinaisons élémentaires se jouent vraiment en plein combat, avec les trois armes.
- **576** : une partie = 4 mondes (Ruines, Glacier, Crypte ou Échiquier, Volcan). Boss du 2e monde battu en moins de 90 s : l'Horlogerie. 10 salles
  parfaites : le Cirque.
- **577** : boss de monde + 30 % de PV, barre de break à 40 %, 4 s à terre (+ 0,1 s par coup reçu), projetés 2 fois plus loin. M le Maudit + 50 % de PV.
- **578** : Agilité, Charge rapide, objets rares, deux nouveaux objets, Shopper et Midas plus rares, prix des Danaïdes, lot de 300 Essence, « Bloqué ».
- **579 et 580** : Embrasement, Surcharge, Tempête de fuego, Résurgence ; Envol entièrement refait.
- **581** : Âme sœur indépendante, la flèche de The Lover a un prix, The Loved charme et explose, les compagnons viennent aussi quand on relance un sort.
- **582** : deux coups pour l'arme de jet (Meurtre de corbeaux, Ten-Chi-Jin), Shuriken géant retiré, Poing-canon chargé 0,5 s.
- **583** : M le Maudit a trois grandes attaques (le Festin, le Bal des faux, l'Éclipse) et un combat en trois actes.

**Notions apprises**
- **Tirer au sort avec des tickets** : pour qu'un objet rare sorte 4 fois moins, on donne 1 ticket à chaque objet et un quart de ticket à un rare, puis on
  tire un ticket au hasard. Pas besoin de liste à part.
- **Attendre le bon moment, mais pas pour toujours** : une scène attendait que rien d'autre ne se passe. En plein combat, ce moment n'arrivait
  jamais. Maintenant elle attend 1,2 s, puis se contente d'un moment « assez bon ».
- **Un nom déjà pris** : une fonction ajoutée au modèle de tous les sorts portait le même nom qu'une variable de la Ruée d'orage. Godot refusait alors de
  charger ce sort. Un script « enfant » ne peut pas réutiliser un nom de son « parent » : c'est vérifié automatiquement depuis.
- **Annoncer avant de frapper** : les attaques du Maudit font très mal, mais chacune se voit venir (un trou au sol, un couloir qui s'allume, une
  lumière qui vacille). Difficile et juste : si on est touché, on sait pourquoi.
- **Le silence compte** : le sabre géant assombrit l'image et fige tout un instant AVANT que le coup tombe. C'est cette pause qui le rend tranchant.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → maître d'armes : arme **de jet**, mets **Grues de papier**, puis (400 et 500 utilisations) **Meurtre de corbeaux** et **Ten-Chi-Jin**.
3. Hub → **salle d'essai** → pupitre : fais apparaître **M le Maudit**. « À table ! » : attire la dernière gueule sur lui. « Dansez ! » : sors des
   couloirs. « Que la nuit tombe ! » : va dans le dernier rond de lumière.
4. Au pupitre, prends le sort **Envol** : il passe par-dessus les murs. Avec **Résurgence**, rappuie dans l'eau : la flaque passe SOUS les murs.
5. Une vraie partie : le menu Pause compte tes salles parfaites (sur 10) et, dans le 2e monde, rappelle le défi du boss (moins de 90 s).

## Étapes 585 à 588 : le nouveau menu du maître d'armes (28/12/2026)

**Ce qu'on a fait** (idées 1, 2, 3, 4, 11 et 12 choisies par la personne, plus les sets)
- **585** : chaque coup porte des étiquettes (À terre, En l'air, Projette, Attire, De loin, Brise).
- **586** : un seul écran. L'équipement reste en haut, la liste défile dessous ; téléphone couché, ils sont côte à côte.
- **587** : six sets à enregistrer et à porter : arme, combo, spéciale et sort d'un coup.
- **588** : reste appuyé sur un coup, et le héros le joue en 3D sur un squelette.

**Notions apprises**
- **Des cases à cocher dans un seul nombre** : « À terre » vaut 1, « En l'air » 2, « Projette » 4, puis 8, 16, 32 (chaque fois le double). En les
  additionnant, un seul nombre dit exactement lesquelles sont cochées : 5 = 4 + 1 = « Projette » et « À terre ». L'éditeur Godot montre des cases.
- **Ranger une adresse, pas une copie** : un set ne garde pas les coups, seulement le chemin de leurs fichiers. Si on règle les dégâts d'un coup
  demain, tous les sets en profitent. Et si un coup disparaît du jeu, le set reprend celui de base au lieu de planter.
- **Un théâtre dans une boîte** : la petite scène 3D est un monde à part (`SubViewport`), avec sa lumière et sa caméra, dont l'image est collée dans le
  menu. Aucune règle du jeu n'y tourne : une « partition » (`ScenesDesCoups`) dit qui bouge, et à quel moment.
- **« Sûr ? » dans le bouton lui-même** : pour effacer, le bouton change de texte et attend un 2e toucher. Plus rapide qu'une fenêtre, et le doigt est
  déjà au bon endroit.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub → maître d'armes. Touche un coup dans la liste : il va dans la case en or, et la case suivante s'allume. Touche deux fois une case : vide.
3. Reste appuyé une demi-seconde sur un coup (clic droit à la souris) : la petite scène s'ouvre.
4. « Mes sets » → touche « SET 1 » (vide) : il garde ton équipement. Change d'arme, reviens dans « Mes sets », touche « SET 1 » : tout revient.

## Étape 589 : le cadre d'or du combo (28/12/2026)

Demande : « ajoute un indicateur visuel pour le combo de coup sélectionné ». Les trois coups sont maintenant réunis par un seul cadre d'or, avec le mot
« Combo » dans son trait, et de petites flèches montrent leur ordre.

**Notions apprises**
- **Regrouper plutôt que répéter** : trois cases encadrées une par une feraient trois objets à lire. Un seul cadre autour des trois dit tout de suite
  « ces trois-là vont ensemble », avec trois fois moins de traits.
- **Dessiner derrière ses enfants** : ce qu'un nœud d'interface dessine dans `_draw()` passe sous les boutons qu'il contient. Le cadre se glisse donc
  dans l'espace entre les rangées, sans rien déplacer ni gêner le doigt.

**Comment tester (éditeur Godot)** : ferme Godot, fais le Pull, rouvre-le. F5 → hub → maître d'armes : le cadre entoure les coups 1, 2 et 3. Vide le
coup 3 (touche deux fois sa case) : la flèche qui y mène s'éteint.

## Étapes 590 à 594 : pylônes, énergie et ennemis bien protégés (28/12/2026)

**Ce qu'on a fait**
- **590** : les 21 effets de sorts réparés par l'atelier 3D remplacent les anciens.
- **591** : l'objet « Talon d'Achille » (+50 % contre un ennemi à terre), l'Enclume d'Héphaïstos devient rare, et le Coup de grâce attend que l'ennemi ait
  touché le sol.
- **592** : tant qu'un ennemi est protégé par un bouclier, rien ne le fait tomber, ne le projette ni ne le met en l'air.
- **593** : l'Écho des Ruines : pylônes écartés, un trait de runes entre chacun et lui, et un court-circuit quand on en brise un.
- **594** : la barre d'énergie (300) et la léthargie.

**Notions apprises**
- **Une seule question, un seul endroit** : « cet ennemi est-il protégé ? » était écrit dans quatre fichiers, avec quatre réponses un peu différentes.
  Maintenant un seul script répond (`ProtectionEnnemi`), et tout le monde l'interroge. Un nouvel ennemi à bouclier se règle à un seul endroit.
- **Un composant** : l'énergie n'est pas dans le script du héros, mais dans un petit nœud à part (`Endurance`), comme ses points de vie. La roulade et le
  sort lui demandent « j'ai le droit ? », puis « enlève tant ».
- **Un prix calculé** : le coût d'un sort n'est écrit nulle part ; le jeu lit ses dégâts. Si on change les dégâts d'un sort, son prix suit tout seul.
- **Un shader qui écrit** : les runes du trait ne sont pas une image. Pour chaque case, un calcul tire au hasard 1 à 5 petits segments et éclaire les points
  du sol qui en sont tout près. Le hasard dépend du numéro de la case : la rune garde donc la même forme pendant qu'elle avance.
- **Essayer plusieurs places et garder la meilleure** : pour écarter les pylônes, le boss imagine 8 dispositions et choisit celle où les deux plus proches
  sont le plus loin possible.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot (attends la fin de l'importation).
2. F5 → hub : roule 6 fois de suite. La barre verte se vide, « Léthargie ! » s'écrit, et plus rien ne roule pendant environ 8 s.
3. Hub → **salle d'essai** → pupitre : fais apparaître **L'Écho des Ruines**. Attends ses pylônes, brise-en un (3 coups) pendant qu'il prépare une attaque.
4. Prends la **Plume du vent** au pupitre : 12 roulades au lieu de 6. Prends le **Talon d'Achille**, fais tomber un ennemi, frappe-le.
5. Avec l'épée, projette un ennemi et appuie tout de suite sur la spéciale : « Pas encore à terre ». Attends qu'il retombe : elle part.

## Étapes 595 à 600 : les huit livraisons de l'atelier 3D (28/12/2026)

**Ce qu'on a fait**
- **595** : une porte pour chaque boss. **596** : les zones au sol en trait de lumière. **597** : feux, Aspiration, Surcharge, Balayage et Poursuite
  lunaires, cœur de The Loved. **598** : les coups qui montrent leur élément, et les ennemis qui montrent leurs malus. **599** : gestes et modèles des
  corbeaux et du Ten-Chi-Jin, faux de M le Maudit, loups du Glacier. **600** : Cendre de grâce et La buveuse doublées.

**Notions apprises**
- **Dire la vérité au bon moment** : avant, le boss était tiré au hasard en entrant dans sa salle, donc trop tard pour que la porte le montre. On a
  déplacé le tirage à l'ouverture de la porte, et la salle reçoit le nom du boss. Changer QUAND on décide suffit parfois.
- **Dessiner une forme avec un calcul** : avant, chaque zone au sol était un petit modèle (un disque, un triangle...). Maintenant c'est toujours la même
  plaque carrée : un shader calcule, pour chaque point, s'il est dans la zone, à quelle distance du bord, et si le front de lumière l'a déjà dépassé.
- **Une réserve et une limite** : un feu au sol est plus lourd à dessiner qu'un disque. Le jeu compte donc ceux qui brûlent et n'en montre jamais plus de
  26 à la fois. Les suivants brûlent toujours (la zone fait ses dégâts), mais avec l'ancien dessin.
- **Un nœud qui se débrouille seul** : l'effet des malus est un enfant de l'ennemi qui regarde ses statuts à chaque image. L'ennemi ne sait rien de lui :
  une seule ligne l'ajoute, et on pourrait l'enlever sans rien casser.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot et attends la fin de l'importation (beaucoup de nouveaux modèles). Si quelque chose est tout blanc, ferme et
   rouvre une fois.
2. F5 → hub → **salle d'essai** → pupitre : prends des cartes de feu, d'eau ou de foudre et frappe : l'élément s'enroule autour de ta lame, puis couvre
   l'ennemi. Prends **Maîtrise élémentaire** : chaque coup laisse un sillage.
3. Pupitre → arme **Taijutsu**, coup **Balayage lunaire** ; puis le sort **Surcharge** en courant.
4. Joue une partie jusqu'au premier boss : la porte après le Repos des Danaïdes montre lequel t'attend.

## Étapes 601 et 602 : les pylônes de l'Écho et le sol du Glacier (28/12/2026)

**Ce qu'on a fait**
- **601** : les vrais pylônes de l'atelier 3D remplacent nos formes simples (un fût, une boule, deux yeux), avec les runes gravées du trait, les anneaux du
  court-circuit et le geste du boss.
- **602** : le Glacier a un nouveau sol, sombre, et des restes éparpillés par terre.

**Notions apprises**
- **Écouter un changement au lieu de le guetter** : le pylône ne vérifie pas sa vie à chaque image. Ses points de vie envoient un message (un *signal*) quand
  ils changent, et le pylône joue la bonne fissure à ce moment-là. En coop, la vie recopiée envoie le même message : ça marche sans rien ajouter.
- **L'ordre des transformations** : tourner puis étirer n'est pas la même chose qu'étirer puis tourner. Une plaque de sol étirée d'abord, tournée ensuite, était
  allongée du mauvais côté et laissait un trou. On la tourne d'abord : même calcul, autre ordre.
- **Le contraste** : pour qu'une attaque se voie, on peut changer sa couleur... ou celle du sol. Le rouge se détache environ deux fois mieux sur la
  roche sombre que sur la glace claire.
- **Les mipmaps** : des copies de plus en plus petites d'une image, pour la regarder de loin. Sans elles, des traits fins comme les runes scintillent.

**Comment tester (éditeur Godot)**
1. **Ferme Godot**, fais le Pull, rouvre Godot et attends la fin de l'importation.
2. F5 → hub → **salle d'essai** → pupitre : fais apparaître **L'Écho des Ruines**. Quand il pose ses pylônes, frappe-en un : il penche au 1er coup, penche encore au
   2e, éclate au 3e. Regarde le boss : les anneaux se referment sur lui.
3. Joue une partie jusqu'au **Glacier** (2e monde) : le sol est sombre, avec des plaques de glace et des restes. Les cercles des loups et du golem se voient tout
   de suite.

## Étape 603 : le sillage vient avec le combo (28/12/2026)

**Ce qu'on a fait** : le sillage des coups élémentaires (feu, eau, foudre, vent) s'allume dès la première carte d'élément du **combo**. Avant, il fallait la carte
Maîtrise élémentaire. Les textes comme « Brûlure 4/10 » restent au-dessus des ennemis.

**Notion apprise**
- **Mettre une règle au bon endroit** : « prendre une carte de combo » se passe dans une seule fonction, celle qui applique une carte d'élément. En écrivant la règle
  là, elle vaut pour toutes les cartes de combo d'un coup (feu, eau, foudre, vent, et les combinaisons), et pour celles qu'on inventera.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → pupitre : prends **Combo de feu 1**.
2. Fais un combo complet : au 3e coup, les flammes entourent la lame et laissent un sillage derrière elle.
3. Avec **Combo de feu 3** (après le 2), les trois coups laissent leur sillage.

## Étapes 604 à 607 : l'énergie des coups, les ennemis qui arrivent tard (28/12/2026)

**Ce qu'on a fait**
- **604** : ce que tu dépenses d'énergie reste en jaune derrière la barre, puis descend.
- **605** : chaque coup d'arme coûte en énergie les dégâts qu'il fait.
- **606** : dans les 4 premières salles d'un monde, environ 60 % de ses sortes d'ennemis ; toutes à partir de la 5e.
- **607** : avec plusieurs combinaisons élémentaires, chacune ne joue sa scène qu'une fois par salle.

**Notions apprises**
- **Calculer plutôt que recopier** : le prix d'un coup n'est pas écrit à la main une quarantaine de fois. Le jeu multiplie ses dégâts par ses frappes et ses projectiles. Change les
  dégâts d'un coup dans l'Inspecteur : son prix suit tout seul. Seuls 5 coups spéciaux, dont les dégâts viennent d'un script, ont leur prix écrit.
- **Payer au bon moment** : on paie quand le coup frappe, pas quand on appuie. Un coup annulé par une roulade ne coûte donc rien.
- **Une liste de ceux qui manquent** : pour les premières salles, on n'a pas refait les listes d'ennemis de chaque monde. On a seulement noté lesquels arrivent
  tard, et la salle les saute. Les listes d'avant servent toujours à partir de la 5e salle.
- **Se souvenir du lieu** : pour jouer une scène « une fois par salle », le héros porte une étiquette avec le numéro de la salle où elle a été jouée. Nouvelle
  salle, nouveau numéro : l'étiquette ne correspond plus, et rien n'est à effacer.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** : frappe un mannequin sans t'arrêter et regarde la barre verte sous ta vie : le jaune montre ce que tu viens de dépenser. À zéro :
   « Léthargie », le héros ne frappe plus et ne roule plus. Arrête-toi un peu avant : elle remonte.
2. Chez le **maître d'armes** (hub), ouvre un coup : son prix en énergie est écrit après ses dégâts.
3. Joue une partie : dans les Ruines, pas de Porte-dalle ni d'Élémentaire de foudre avant la 5e salle.
4. Au pupitre de la salle d'essai, prends **Kirin** et **Blaster**, et déclenche-les deux fois : une seule scène chacun.

## Étape 608 : spéciales à moitié prix, sorts gratuits (29/12/2026)

**Ce qu'on a fait** : une attaque spéciale coûte la moitié de ses dégâts en énergie, et un sort ne coûte plus rien. Il part donc même en léthargie.

**Notions apprises**
- **Un seul endroit pour un réglage** : la moitié est écrite une seule fois, `PART_SPECIALE = 0.5`, tout en haut de `acteurs/joueur/endurance.gd`. Le combat, le bouton du téléphone et les
  textes du maître d'armes posent tous la même question : « combien coûte ce coup ? ». Change ce nombre, et tout suit.
- **Retirer, c'est aussi programmer** : pour les sorts, on n'a pas mis leur prix à 0, on a enlevé le calcul. Moins de lignes, moins d'endroits où un défaut peut se cacher. Git
  garde l'ancienne version si on change d'avis.

**Comment tester (éditeur Godot)**
1. F5 → hub → **maître d'armes** → spéciale : le Coup de grâce écrit « 80 d'énergie », le Foo fighter « 178 ». Les sorts n'écrivent plus d'énergie.
2. **Salle d'essai** : lance ton sort. La barre verte ne bouge pas.
3. Frappe sans t'arrêter jusqu'à la léthargie, puis lance ton sort : il part quand même.

## Étapes 609 à 611 : une énergie plus généreuse (29/12/2026)

**Ce qu'on a fait**
- Étape 609 : la léthargie dure 4 secondes (8 avant), et les coups du combo et l'attaque chargée coûtent la moitié de leurs dégâts.
- Étape 610 : le Coup de grâce qui achève sa cible ne coûte rien.
- Étape 611 : un nouvel objet de foudre, la **Pile de Volta** : +100 d'énergie maximum.

**Notions apprises**
- **Régler ce qu'on veut vraiment** : avant, la durée de la léthargie n'était écrite nulle part, elle découlait de la taille de la barre et de sa vitesse. Maintenant
  c'est elle qu'on écrit (`duree_lethargie = 4`), et le jeu calcule la vitesse. Avec la Pile de Volta, la barre est plus grande et la léthargie dure toujours 4 s.
- **L'ordre des choses** : le Coup de grâce frappe, PUIS on paie. Au moment de payer, on sait déjà si l'ennemi est vaincu : il suffit de ne rien demander. À deux en
  ligne, la nouvelle arrive un peu plus tard par le réseau : là, on a déjà payé, et on rend.
- **Une case à cocher plutôt qu'un cas particulier** : le code ne dit pas « si c'est le Coup de grâce ». Il lit une case de l'attaque, « Energie Rendue Si Victoire ».
  Coche-la sur une autre spéciale dans l'Inspecteur, et elle sera remboursée aussi.

**Comment tester (éditeur Godot)**
1. F5 → hub → **maître d'armes** : les coups du combo coûtent 2 fois moins qu'avant, et le Coup de grâce écrit « 80 d'énergie, rendue s'il achève ».
2. **Salle d'essai** : frappe sans t'arrêter jusqu'à la léthargie : la barre violette se remplit en 4 secondes.
3. Fais apparaître un squelette, fais-le tomber (Demi-lune), puis Coup de grâce : s'il meurt, « Énergie rendue » s'écrit et la barre ne bouge pas.
4. Au pupitre, prends la **Pile de Volta** (Foudre) : la barre passe à 400.

## Étapes 612 à 619 : esquive parfaite, répit et cartes précieuses (30/12/2026)

**Ce qu'on a fait**
- Étape 612 : la Poursuite lunaire qui achève un ennemi rend son énergie, + 80.
- Étape 613 : le Shopper du Repos des Danaïdes est à gauche de la porte du boss.
- Étape 614 : les malus dessinés sur les ennemis grandissent et deviennent nets avec les charges.
- Étape 615 : le feu au sol a la forme exacte de la zone qui brûle.
- Étape 616 : les objets rares ont une carte précieuse.
- Étape 617 : invulnérable 0,5 s après un coup, et l'esquive parfaite.
- Étape 618 : M le Maudit deux fois plus rare, son rayon deux fois plus long.
- Étape 619 : l'Embrasement 3 rend les Brûlures avalées, et en permet 5 de plus.

**Notions apprises**
- **Un leurre plutôt que mille questions** : comment savoir qu'un coup « aurait touché » le héros ? On pourrait le demander à chaque attaque du jeu. À la
  place, la roulade laisse un **leurre invisible** à son point de départ pendant 0,2 s. Les attaques le frappent comme un héros ; s'il est touché, l'esquive est parfaite.
- **Une seule valeur, deux effets** : pour les malus, le nombre de charges devient un nombre entre 0 et 1. Ce même nombre règle la taille ET l'opacité,
  avec `mix(petit, grand, charge)` : à 0 on a le petit, à 1 le grand, à 0,5 le milieu.
- **Décrire une forme, pas la dessiner** : une zone de feu donne la liste de ses rectangles et de ses ronds ; `FeuAuSol` sème les flammes dedans. Une nouvelle
  zone n'a rien à dessiner : elle dit sa forme, et le feu la remplit.
- **Découper un sol en plaques** : pour la croûte craquelée du feu, on sème des points au hasard ; chaque plaque est « tout ce qui est plus près de MON
  point que des autres ». C'est le dessin d'une boue séchée ou du pelage d'une girafe (un diagramme de Voronoï). On rétrécit chaque plaque : la lave se voit dans les fissures.
- **La même carte, habillée autrement** : une carte précieuse est la carte normale avec une case cochée (`precieuse`). Le dessin en plus est dans un fichier à part
  (`parure_precieuse.gd`), donc tous les écrans qui montrent des cartes l'ont eu d'un coup.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → un squelette. Attends qu'il lève son arme, et roule au dernier moment : ralenti, « Esquive parfaite », et la barre verte remonte.
2. Laisse-toi toucher par trois squelettes à la fois : un seul coup passe, puis 0,5 s de répit.
3. Au pupitre, prends **Blaster** (Plasma) et tire le rayon : la traînée brûle en rectangle, avec un liseré orange.
4. Pose des Brûlures sur un ennemi : les flammes sont petites et pâles, puis grandissent.
5. Chez le **Voyageur D.D** ou dans un coffre de Midas : la Sangsue, la Dernière étincelle et l'Enclume d'Héphaïstos ont leur carte dorée.
6. Taijutsu, spéciale **Poursuite lunaire** : projette un ennemi presque mort, puis lance-la : « +80 d'énergie ».

## Étapes 620 à 630 : la parure des cartes, la morsure et la mémoire du jeu (30/12/2026)

**Ce qu'on a fait**
- Étape 620 : toutes les cartes ont une parure ; les objets rares ont un vrai tableau dans un cadre d'or.
- Étape 621 : un pylône de l'Écho brisé vide 3 % de sa barre de break, et n'abîme plus les autres.
- Étape 622 : l'effet d'élément des projectiles est 2 fois plus petit.
- Étape 623 : la flaque mord.
- Étape 624 : Vigueur donne aussi 5 d'énergie maximum.
- Étape 625 : le jeu réserve sa mémoire au lancement.
- Étape 626 : la Rafale plante le héros au sol et devient plus forte avec le temps.
- Étape 627 : le Coucou caché a un bouclier.
- Étape 628 : une croix rouge sur les objets retirés chez le Voyageur.
- Étape 629 : une Onde tranchante plus large, plus longue, plus forte.
- Étape 630 : chaque combinaison a sa propre scène.

**Notions apprises**
- **La mémoire, c'est une boîte** : un jeu range tout ce qu'il utilise (cartes, monstres, sons) dans une boîte. Quand elle est pleine, il en demande une plus grande, et il faut
  un instant pour tout y mettre. Sur un ordinateur, on ne voit rien. Sur un téléphone, demander plus de place en pleine partie peut suffire pour que le téléphone ferme la page.
  On demande donc la grande boîte dès le début, pendant le chargement, quand il n'y a encore rien à perdre.
- **Mesurer avant de réparer** : on a noté la taille de la boîte pendant une partie de 7 mondes. Elle ne grandit qu'une fois, au milieu du jeu, puis plus jamais : ce n'est donc pas
  une « fuite » (une boîte qui se remplit sans fin). Sans cette mesure, on aurait cherché au mauvais endroit.
- **Un défaut caché dans une bonne idée** : « un coup de foudre saute d'un pylône à l'autre » avait l'air d'un bonus. Mais avec une arme de foudre, CHAQUE coup sautait :
  les trois pylônes tombaient ensemble, et le court-circuit ne servait plus à rien.
- **Trop de lumière cache tout** : les gestes des combinaisons étaient différents, mais un grand éclair blanc couvrait le plus beau moment. On a baissé l'éclair, et chaque
  geste s'est mis à se voir. Avant d'ajouter, regarder ce qui cache.
- **Une file d'attente** : deux scènes demandées en même temps ? La 2e attend son tour dans une file, comme à la boulangerie, au lieu d'être jetée.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → pupitre : regarde les cartes, puis cherche la **Sangsue** (objet rare).
2. Sort **Résurgence** au niveau 2 (pupitre) : lance-la près d'un squelette, garde le bouton du sort appuyé et passe sous lui : il se fait mordre.
3. **Taijutsu**, garde l'attaque appuyée : « +20 % », « +40 % »... Fais apparaître un boss qui pousse (bouton « Poussée ») : tu ne bouges pas.
4. Menu des outils → **L'Écho des Ruines** : avec une carte de foudre, brise un pylône : les deux autres restent entiers, et la barre blanche sous sa vie baisse.
5. Hub → **Voyageur D.D** : retire un objet : une croix rouge barre sa carte.
6. Pupitre : prends les cartes de deux combinaisons (par exemple Blaster et Tempête de fuego) : leurs scènes ne se ressemblent plus.

## Étape 631 : la page que l'iPhone fermait (30/12/2026)

**Le problème** : le rapport du téléphone montre un jeu fluide (60 images par seconde), puis plus rien : la page a été fermée après 25 minutes. La mémoire du jeu
était montée à 413 Mo. Un iPhone ferme une page qui prend trop de place, sans prévenir.

**Ce qu'on a trouvé, du plus gros au plus petit**
- **Le Lexique** (menu Pause) : ses 200 fiches étaient écrites au chargement de chaque lieu, dans un menu fermé. Un menu fermé n'a pas de largeur : chaque texte était donc
  coupé lettre par lettre, une lettre par ligne. 127 Mo au hub, pour des textes que personne ne regardait !
- **Les brouillons des scripts** : pour lire un script, Godot en fait d'abord un brouillon. Comme nos scripts parlent tous les uns des autres, aucun brouillon n'était jeté : 35 Mo.
- **Les modèles des mondes déjà traversés** : ils restaient en mémoire jusqu'à la fermeture du jeu.
- **Le moteur lui-même** : Godot sait faire beaucoup de choses dont le jeu ne se sert pas (réalité virtuelle, vidéo...).

**Ce qu'on a fait**
- Le Lexique ne s'écrit que quand on ouvre son onglet, et s'efface quand on ferme le menu.
- GitHub fabrique maintenant **notre propre version de Godot** pour la page web : 31 Mo au lieu de 39, et elle sait jeter les brouillons.
- En changeant de monde, le jeu lâche les modèles et les décors de l'ancien.
- Le rapport d'erreur dit maintenant si la page était devant toi ou cachée, et combien de mémoire sert vraiment.

**Les chiffres** (même essai avant et après, dans Chrome : le hub, tous les sorts, les 7 mondes et leurs boss, deux fois de suite)

| | Avant | Après |
|---|---|---|
| Le jeu, au hub (avant et après la correction du Lexique seule) | 210 Mo | 83 Mo |
| Mémoire prise par le jeu à la fin | 412 Mo | 199 Mo |
| Images et formes 3D à la fin | 109 Mo | 72 Mo |
| Entre la fin du 1er et du 2e tour | + 7 Mo | moins de 1 Mo |
| La page entière dans Safari (Mac), après 7 minutes | 1 002 Mo | 789 Mo |

**Notions apprises**
- **Mesurer morceau par morceau** : la première idée (les brouillons) était bonne, mais ce n'était pas le plus gros. En ouvrant les menus un par un pendant la mesure, on a vu 77 Mo
  disparaître d'un coup en touchant l'onglet « Lexique ». Une bonne question (« quand est-ce que ça baisse ? ») vaut mieux qu'une longue réflexion.
- **Ce qui est caché existe quand même** : `visible = false` cache un menu, mais tout ce qu'il contient reste en mémoire. Pour une longue liste, mieux vaut la créer quand on l'ouvre.
- **Un cache, ça se vide** : garder un fichier déjà lu fait gagner du temps ; le garder pour toujours remplit la mémoire. Il faut décider quand on le lâche.

**Comment tester**
1. Éditeur Godot : F5, puis Échap → onglet **Lexique** : les fiches apparaissent comme avant. Ferme le menu, rouvre-le : pareil.
2. Sur l'iPhone : une longue partie (plus de 25 minutes). Si la page se relance encore : Pause > Options > Image > « Copier le rapport ».

## Étapes 632 à 634 : la flaque qui mord, le héros projeté, et la chasse aux mégaoctets (30/12/2026)

**Ce qu'on a fait**
- Étape 632 (atelier 3D) : dans la Résurgence, c'est maintenant **la flaque elle-même qui mord** : elle se ramasse en goutte, saute, ouvre une gueule énorme et avale la tête de
  l'ennemi. 20 dégâts au niveau 2, 40 au niveau 3.
- Étape 633 (atelier 3D) : quand un ennemi te projette, tu **glisses debout**, ou tu **roules au sol** si c'est une grosse charge (Destrier, Tour en char, Deux Mains, Ruée d'orage
  du Marché noir). De la poussière montre d'où tu viens.
- Étape 634 : on a vérifié que le jeu tient longtemps, et on a continué à l'alléger.

**L'essai de longue durée** : 4 fois de suite les 7 mondes, tous les sorts, tous les boss, le menu Pause. Aucune erreur, et la mémoire ne monte plus que de **0,3 Mo par tour** :
il n'y a pas de fuite.

**Ce qu'on a allégé**
- **Les emojis** : Godot gardait un dessin de chaque emoji pour CHAQUE taille d'écriture (jusqu'à 11 Mo par taille). Maintenant, un seul dessin, agrandi ou rétréci.
- **Les lettres** : tous les dessins de lettres sont rendus en changeant de lieu, derrière l'écran de chargement. Avant, chaque menu ouvert en ajoutait pour toujours.
- **Le Lexique** : seules les fiches que tu vois sont écrites. Les 200 ensemble prenaient 48 Mo.
- **Les menus fermés** (Collectionneuse, maître d'armes, Voyageur, Midas) ne gardent plus leurs cartes.
- **Les réserves** : la physique et le dessin des menus réservaient deux fois trop de place.
- **Notre moteur** : les grandes lettres des titres sont rangées sur des pages plus petites.

**Un défaut trouvé en regardant les photos** : la Collectionneuse s'ouvrait au milieu de sa liste quand tu n'avais pas assez d'Essence pour acheter (le jeu allait chercher le
bouton « Fermer », tout en bas). Elle s'ouvre maintenant toujours en haut.

**Les chiffres** (même essai avant et après, dans Chrome)

| Mémoire du jeu | Avant (MAJ 163) | Après (MAJ 164) |
|---|---|---|
| Le hub, en arrivant | 83 Mo | 70 Mo |
| Le Lexique ouvert | 134 Mo | 78 Mo |
| Le maître d'armes, tout regardé | 101 Mo | 77 Mo |
| La Collectionneuse ouverte | 114 Mo | 84 Mo |
| La liste du Voyageur ouverte | 129 Mo | 88 Mo |
| Tous les menus refermés | 120 Mo | 79 Mo |
| **Deux tours des 7 mondes** : le hub au retour | 111 Mo | 75 Mo |
| … le menu Pause au deuxième tour | 149 Mo | 84 Mo |
| … le plus haut | 179 Mo | 127 Mo |
| … la place totale prise par le jeu | 199 Mo | 138 Mo |
| … les images sur la puce graphique, au retour | 47 Mo | 27 Mo |

**Notions apprises**
- **Une page à moitié vide pèse autant qu'une page pleine** : Godot range les lettres sur des pages, comme des autocollants. Un seul « ! » écrit en très grand demandait une page
  entière, 4 Mo à lui tout seul, contour compris. On l'écrit deux fois plus petit, puis on l'agrandit : même image, page 4 fois plus petite.
- **Montrer seulement ce qu'on regarde** : une longue liste n'a besoin d'écrire que les lignes visibles. Les autres gardent leur place, vides. Tous les téléphones font comme ça.
- **Une fuite ou un plafond ?** Si la mémoire monte à chaque tour, c'est une fuite. Si elle monte une fois puis reste, c'est un plafond. Il faut donc plusieurs tours pour savoir.
- **Vérifier son remède** : le premier réglage des emojis marchait, mais il réservait 8 Mo d'un coup, même pour 4 emojis. C'est la mesure d'après qui l'a montré.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → pupitre : prends la **Résurgence** au niveau 2, lance-la, garde le bouton du sort appuyé et passe sous un squelette : la flaque saute et mord.
2. Menu des outils → **« Poussée : debout »** : laisse un ennemi te frapper, tu glisses debout. Puis **« Poussée : roulé »** : tu roules et tu te relèves un poing au sol.
3. Échap → **Lexique** : fais défiler toute la liste, vite puis lentement : aucune fiche ne doit être vide.
4. Ouvre et ferme plusieurs fois la Collectionneuse et le maître d'armes : leurs cartes sont toujours là, avec leurs emojis.

---

## Étape 635 : Travailler plus vite sans rien perdre (30/12/2026)

**Pourquoi** : à chaque petite demande, Claude relisait 1 571 lignes de consignes, fouillait tout le code, et la moitié du temps passait à attendre GitHub.

**Ce qu'on a fait** (le jeu lui-même ne change pas)
- **A. Les consignes en fiches** : `CLAUDE.md` passe de 1 571 à une centaine de lignes. Les 1 470 autres sont rangées dans 16 fiches (`.claude/rules/`), par thème. Une fiche s'ouvre toute
  seule quand Claude lit un fichier de son thème. Un petit programme a compté les mots avant et après : aucun mot perdu.
- **B. La page « Où on en est »** (`EN_COURS.md`) : le travail commencé, les questions en attente, ce qui est refusé. Grâce à elle, on peut vider la conversation (`/clear`) entre deux
  grands sujets.
- **C. La mise en ligne** : les vérifications, coupées en quatre, tournent sur quatre machines en même temps au lieu de se suivre. Exactement les mêmes essais.
- **D. Une seule commande** (`outils/claude/github.py`) vérifie, enregistre, envoie, attend et lit les erreurs ; une autre écrit les mises à jour et le Lexique.
- **E. La carte du jeu** (`CARTE.md`) : chaque chose et les fichiers qui la font, refaite toute seule à chaque envoi.

**Notions apprises**
- **Travailler en même temps plutôt qu'à la suite** : quatre machines qui font chacune un quart du travail finissent bien plus tôt, et rien n'est sauté.
- **Ranger, ce n'est pas jeter** : pour être sûr de ne rien perdre en rangeant, on compte avant et après.

---

## Étape 636 : La Ronde de glace de la Valseuse de givre (30/12/2026)

**Pourquoi** : la personne voulait que ce boss ait, comme l'Écho des Ruines, un moment où il faut faire autre chose que taper. L'idée est la sienne.

**Ce qu'on a fait**
- Tous les 30 % de vie perdus, la Valseuse **patine un cercle** : la glace sort de terre derrière elle, et elle s'y enferme. Plus rien ne la touche.
- **Quatre danseuses miniatures** sortent alors de la glace. Elles dansent en rond autour du héros et le traversent d'une glissade, chacune son tour.
- Chaque danseuse vaincue **fissure un quart** du cercle. La dernière le fait voler en éclats : le combat reprend.

**Essayé en vrai sur GitHub** (nuit du 30 au 31/12/2026)
- À 29 % de vie perdue, rien ; à 31 %, la ronde part, et le cercle est fermé 1,4 s plus tard. Enfermée, elle ne perd aucun PV.
- Un combat de 86 s : trois rondes, à 70, 40 et 10 %. Un héros pris dans le cercle en est poussé dehors avant qu'il se ferme.
- Pendant un break, la ronde attend qu'elle se relève. Vaincue dans son cercle, elle emporte le cercle et ses danseuses.
- Dans les trois arènes, le cercle a trouvé une place libre 40 fois sur 40.

**Notions apprises**
- **Un chef d'orchestre à part** : la ronde a son propre script. Quand elle commence, elle prend le boss par la main ; quand elle finit, elle le rend. Le reste du boss n'a pas changé.
- **Danser ensemble sans se parler** : les danseuses lisent toutes la même horloge. Chacune calcule sa place d'après l'heure et son rang : elles restent à égale distance.
- **Dessiner 49 blocs d'un coup** : la puce graphique reçoit deux formes (un bloc, un cristal) et la liste des endroits où les poser. C'est bien plus léger que 49 objets.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → menu des outils → **La Valseuse de givre**.
2. Fais-lui perdre un tiers de sa vie : elle file patiner un cercle, la glace monte derrière elle.
3. Frappe le cercle : « Bloqué ». Frappe les quatre danseuses : le cercle s'affaisse d'un quart à chaque fois, puis vole en éclats.
4. Recommence : la ronde revient à 40 %, puis à 10 % de sa vie.

---

## Étapes 637 à 640 : Quatre livraisons de l'atelier 3D (31/12/2026)

**Pourquoi** : la personne a demandé d'ajouter tout ce que l'atelier 3D a livré. Toutes les livraisons ont été comparées avec le jeu : quatre n'y étaient pas encore.

**Ce qu'on a fait**
- **637, le soin** : un gros soin ouvre une source verte aux pieds du héros, des anneaux et des croix montent autour de lui ; un petit soin fait trois petites croix. Sur la barre de vie,
  la part gagnée s'allume en vert, puis le rouge la remplit, et le nombre de points s'écrit à côté.
- **638, le Vampire** : la capsule du boss de la Crypte devient une grande chauve-souris violette, avec un geste pour chaque attaque. Sa nuée a maintenant 18 chauves-souris et coûte pourtant
  12 fois moins de dessins. Quand il appelle ses corbeaux, il devient une ombre : on comprend enfin pourquoi les coups ne lui font rien.
- **639, le Parieur** : assis sur son dé d'or géant. Pendant la partie, la carte qu'il joue sort de son éventail.
- **640, le Shopper** : il ouvre son manteau plein de marchandises, et s'incline quand on lui achète quelque chose. Il apparaît en plein jeu : son modèle est donc préparé à l'entrée du
  monde, derrière l'écran de chargement, pour ne pas faire d'à-coup.
- Les règles, les prix et les points de vie n'ont pas changé.

**Essayé en vrai** (Godot 4.7.2, 31/12/2026)
- Les six attaques du Vampire jouent chacune leur geste ; il reste une ombre 3,0 s après son appel, puis redevient solide ; vaincu, il disparaît.
- Soins : un gros, un petit, dix de suite (un seul effet à la fois), et rien à pleine vie. Une partie gagnée contre le Parieur. Un achat (il s'incline) et un refus (tant pis) chez le Shopper.
- La grande vérification des 7 mondes va au bout, sans erreur.

**Notions apprises**
- **Tourner en rond** : pour lire la fiche du Shopper, Godot avait besoin d'un script, et ce script demandait... la fiche du Shopper. Comme deux personnes devant une porte qui se disent
  « après vous ». Tout le jeu refusait de démarrer. On demande maintenant la fiche plus tard, quand le script est déjà prêt.
- **Dessiner en groupe** : 18 chauves-souris dessinées une par une, c'est 18 voyages vers la puce graphique. En donnant un seul modèle et 18 places, c'est un seul voyage.
- **Échanger plutôt que transformer** : rendre un corps transparent en plein combat oblige le téléphone à refabriquer son dessin (un à-coup). On prépare donc le corps « ombre » d'avance, et
  on échange les deux comme deux costumes.

**Comment tester (éditeur Godot)** — FERMER Godot avant le Pull, et le rouvrir après.
1. F5 → hub → **salle d'essai** → menu des outils → **Le Vampire** : laisse-le t'attaquer de près et de loin, puis fais-lui perdre la moitié de sa vie : il appelle ses corbeaux et
   devient une ombre aux yeux rouges.
2. Laisse-toi blesser, puis menu des outils → **« Soigner »** : source verte à tes pieds, barre de vie qui s'allume en vert.
3. Menu des outils → **« Poser : Parieur »** : approche-toi, il soulève son chapeau. Joue : regarde la carte sortir de son éventail.
4. Menu des outils → **« +100 or »** quelques fois, puis **« Poser : Shopper »** (nouveau) : achète un objet, ferme la boutique, il s'incline. Reviens et pars sans rien prendre : tant pis.

---

## Étape 641 : La Ronde de glace de l'atelier 3D (31/12/2026)

**Pourquoi** : l'atelier l'a livrée pendant que les quatre autres partaient en ligne. Elle remplace les blocs simples et la petite Valseuse de l'étape 636.

**Ce qu'on a fait**
- **La danseuse** est une toupie de glace : une vis pour jambe, une jupe de huit lames, un cœur qui brille. Avant sa glissade, elle se ramasse et tourne de plus en plus vite.
- **Le rempart** est une vague de glace figée derrière les patins. Danseuse vaincue : un quart tremble, blanchit et s'affaisse. La dernière : tout vole en éclats.
- **Enfermée, la Valseuse** danse comme l'automate d'une boîte à musique, cran par cran.
- Les règles et les chiffres de la ronde n'ont pas changé.
- En plus de la livraison : les danseuses et le rempart sont préparés à l'entrée du Glacier, derrière l'écran de chargement, puis rendus à la mémoire quand on quitte ce monde.

**Essayé en vrai** (Godot 4.7.2, au Glacier, 31/12/2026) : un combat entier de 88 s avec ses trois rondes ; rien ne touche la Valseuse enfermée ; le cercle est tracé, fissuré, puis brisé ;
vaincue dans son cercle, elle ne laisse rien derrière elle. Aucune erreur, et la vérification des mondes 1 à 3 non plus.

**Notions apprises**
- **Préparer à l'avance** : la première fois que le téléphone dessine quelque chose de nouveau, il s'arrête un court instant pour apprendre à le dessiner. Au milieu d'un combat, ça se
  sent. On lui fait donc tout dessiner une fois derrière l'écran « Chargement… ».
- **Un miroir pour l'autre sens** : la Valseuse patine parfois dans un sens, parfois dans l'autre. Pas besoin de deux modèles : une taille de « -1 » retourne le même, comme dans une glace.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → menu des outils → **La Valseuse de givre**.
2. Fais-lui perdre un tiers de sa vie : la vague de glace monte derrière ses patins, puis elle danse au milieu, par à-coups, comme une boîte à musique.
3. Bats les quatre toupies : le rempart s'affaisse quart par quart, puis vole en éclats.

---

## Étape 642 : On voit la carte gagnante du Parieur (31/12/2026)

**Pourquoi** : quand on perdait, le dialogue se fermait aussitôt et le combat commençait. La carte du Parieur ne se voyait jamais (« Oui pour les 2 »).

**Ce qu'on a fait**
- Perdu : la boîte affiche « Perdu ! » et ce que chacun a joué, sans bouton. Le Parieur sort sa carte de son éventail. Après 1,5 s, tout se ferme et les mini-boss surgissent.
- La boîte de dialogue sait maintenant montrer un message un moment, puis se fermer toute seule (`montrer_un_moment`) : elle pourra servir à d'autres.

**Essayé en vrai** : les trois cartes (Pierre, Feuille, Ciseaux) ; combat 1,53 s après le choix, 2 mini-boss, le jeu reprend bien.

**Notions apprises**
- **Un minuteur qui ignore la pause** : pendant un dialogue, le jeu est arrêté. Le minuteur `create_timer()`, lui, continue : c'est ce qui permet de fermer la boîte tout seul.

**Comment tester (éditeur Godot)** : F5 → hub → salle d'essai → menu des outils → « Poser : Parieur » → jouer jusqu'à perdre. Sa carte sort, on la voit un peu plus d'une seconde, puis le combat commence.

---

## Étape 643 : La nuée du Vampire passe à travers le héros (31/12/2026)

**Pourquoi** : un défaut ancien. Quand elle visait pile derrière le héros, la nuée le percutait et le traînait jusqu'au mur (presque 16 m).

**Ce qu'on a fait**
- Pendant son vol, le Vampire ne touche plus aucun personnage : le héros, ses alliés, les corbeaux (un corbeau sur le passage la bloquait aussi). Les murs l'arrêtent toujours.
- Trouvé en essayant : si le héros est dos au mur, le Vampire visait DANS le mur, tournait 2 s, puis se reformait sur lui. Il choisit maintenant le côté libre le plus proche.
- À plusieurs, la copie du Vampire sur chaque téléphone suit la même règle.

| Mesuré (héros à 4,6 m) | Avant | Après |
|---|---|---|
| Visé pile derrière | vol 2,02 s, poussé de 15,8 m | vol 0,23 s, poussé de 0 m |
| Dos au mur | vol 1,15 s, poussé de 7,1 m | vol 0,13 s, poussé de 0 m |
| Dans un coin | vol 2,02 s, poussé de 1,2 m | vol 0,13 s, poussé de 0 m |
| Un corbeau sur le passage | vol 1,57 s, poussé de 0,8 m | vol 0,23 s, poussé de 0 m |
| La copie en coop (simulée) | poussé de 3,1 m | poussé de 0 m |

**Pas essayé** : deux vrais appareils ensemble.

**Notions apprises**
- **Une exception de collision** : on peut dire à deux corps précis de s'ignorer, sans toucher aux autres. Les murs restent solides, et on remet tout en place à la fin du vol.
- **Mesurer avant de corriger** : avec les mêmes chiffres avant et après, on sait que c'est réparé, et on trouve les cas voisins (le mur, le corbeau).

**Comment tester (éditeur Godot)** : F5 → hub → salle d'essai → menu des outils → « Le Vampire ». Reste à plus de 4 m de lui, sans bouger : il éclate en chauves-souris, te traverse,
et se reforme près de toi. Tu ne glisses plus. Recommence dos à un mur.

---

## Étape 644 : Le Miroir de givre de l'atelier 3D, « l'éclat hanté » (31/12/2026)

**Pourquoi** : les trois miroirs de la « Galerie des glaces » (la Valseuse de givre) étaient encore des blocs simples. L'atelier a livré le modèle choisi par la personne.

**Ce qu'on a fait**
- Chaque miroir est un grand éclat de glace qui jaillit du sol. Une danseuse est prisonnière de son reflet, et elle tourne comme sur une boîte à musique.
- Un éclat rebondit : la glace s'illumine et la danseuse devient sombre.
- 1er coup : un coin saute, elle tourne par à-coups. 2e coup : la pointe tombe, elle vous fixe en tremblant. 3e coup : tout éclate.
- Les règles n'ont pas changé : trois coups, mêmes dégâts, et la Valseuse tombe quand un miroir se brise.
- En plus de la livraison : le modèle est préparé derrière l'écran « Chargement… » du Glacier. Sans cela, le premier miroir aurait fait un petit arrêt en plein combat.

**Essayé en vrai** (Godot 4.7.2, au Glacier) : modèle prêt avant le combat ; trois miroirs posés ; les trois s'illuminent à la volée d'éclats ; trois vrais coups ; Valseuse sonnée ;
rien ne reste quand elle est vaincue ; la copie d'un coéquipier se fend aussi. **Pas essayé** : deux vrais appareils ensemble.

**Notions apprises**
- **Écouter un signal** : le miroir ne demande pas sans arrêt « combien de vie me reste-t-il ? ». Ses points de vie préviennent quand ils changent, et il montre alors la bonne fissure.
  Chez un coéquipier, la vie est recopiée : la fissure se montre donc toute seule.
- **Le fondu entre deux animations** : d'habitude, Godot mélange un court instant l'ancienne et la nouvelle, c'est plus doux. Ici, un morceau caché sous le sol l'aurait traversé : pas de fondu.

**Comment tester (éditeur Godot)**
1. F5 → hub → **salle d'essai** → menu des outils → **La Valseuse de givre**.
2. Attends sa « Galerie des glaces » : trois éclats de glace jaillissent autour de la salle, une danseuse dans chacun.
3. Regarde-les s'illuminer quand ses éclats rebondissent, puis frappe un miroir trois fois : il se fend, se fend encore, puis éclate, et la Valseuse tombe.
