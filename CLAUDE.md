# Consignes pour Claude

## Au début de chaque conversation
1. Lire `docs/EN_COURS.md` : où on en est, les questions qui attendent une réponse, les prochains numéros (étape, mise à jour, Lexique).
2. Chercher les fichiers utiles dans `docs/CARTE.md` (un `grep` du nom de la chose), au lieu de fouiller tout le code.
3. Les règles techniques sont rangées PAR THÈME dans `.claude/rules/*.md`. Une fiche s'ouvre toute seule quand on LIT (Read, `cat`, `head`) ou modifie (Edit, Write) un
   fichier de son thème ; PAS quand on le change par `sed -i` ou par un script Python : toujours lire le fichier avant. Pour un nouveau fichier, ouvrir la fiche soi-même.

| Fiche | Elle parle de |
|---|---|
| `partie` | la partie, les mondes, les salles, le hub, les personnages, la Loterie |
| `ennemis` | les ennemis, les boucliers, la chute, la projection, la mise en l'air |
| `boss` | tous les boss, entrée, colère, barre de break, M le Maudit, le Marché noir |
| `echiquier` | le monde de l'Échiquier et ses deux boss |
| `heros` | le héros, les armes, les coups, les techniques, l'énergie, les projectiles |
| `sorts` · `invocations` | les sorts · Buddy, Âme sœur, la Rouquine, The Lover, The Loved |
| `cartes` | cartes, objets, éléments, statuts, expérience, Essence, exploits |
| `combinaisons` | Typhon, Kirin, Supersub, Plasma, éclairs, et leurs scènes |
| `interface` | menus, HUD, cartes à l'écran, dialogues, tactile, options, Lexique |
| `visuel` · `decors` | modèles, effets, zones au sol, tenues · décor des mondes, ambiances, qualité d'image |
| `coop` | le jeu à deux en ligne |
| `fluidite` · `web` | ne pas ralentir ni remplir le téléphone · la page web, le moteur, les rapports d'iPhone |
| `essais` | les essais en vrai et les photos sur GitHub |

**Une nouvelle règle s'écrit dans la fiche de son thème, jamais ici.** Ce fichier reste sous 200 lignes (vérifié par `outils/claude/verif.py`).

## Le projet
**Hyper** (nom provisoire) : roguelike 3D fantasy (Godot 4.7, GDScript), cœur du jeu = synergies entre éléments, sorts, objets, ennemis et terrain.
Cibles : iPhone, iPad, Mac, puis Android. La personne joue à la version web sur son iPhone. Plan : `docs/PLAN.md`.
Décisions de design (à respecter, et à compléter à chaque décision) : `docs/DESIGN.md`.
Sujets de peaufinage : `docs/PEAUFINAGE.md`. **Y ajouter chaque sujet mis de côté « pour le peaufinage »** (par la personne, ou défaut connu qu'on laisse pour
plus tard). Quand on arrive à l'étape de peaufinage, ou quand la personne en parle, **rappeler TOUS les sujets de ce fichier** pour décider ensemble.
Travail de Claude (rapidité, `/clear`) : `docs/OPTIMISATION.md`. Rien de tout cela ne doit entraver la qualité du jeu (demande du 30/12/2026).

## La personne avec qui tu travailles
Aucune expérience en programmation : le projet sert aussi à apprendre. Donc :
- Avancer par **petites étapes testables**. À chaque étape : expliquer ce qu'on fait, pourquoi, et **comment tester** (gestes précis, résultat attendu).
- **Poser les questions avant toute décision de design importante** (gameplay, architecture visible).
- Formes simples (cubes, capsules) tant que le gameplay n'est pas validé.
- Un commit git par étape fonctionnelle, message en français. Entrée dans `docs/JOURNAL.md`, avancement dans `docs/PLAN.md`.
- Ses goûts : Hades 2, Dragon Quest 11 ; rien de « trop enfantin » ni de « trop chargé » ; des boss pas trop humanoïdes.
- Quand une question attend sa réponse, la reposer en entier à la fin de la réponse suivante, et la garder dans `docs/EN_COURS.md`.

## À la fin de CHAQUE demande traitée (la version web ne part que si tout est fait)
1. `python3 outils/claude/verif.py` : aucun « KO ».
2. Une `MiseAJour` dans `donnees/mises_a_jour.tres` (règle du 07/12/2026 : numéro suivant, date, résumé « • ... » de TOUT ce qui a été fait ; elle s'affiche sur le
   panneau en bois du hub, et le jeu en ligne à deux compare ce numéro) : `python3 outils/claude/ajouter.py maj ...`.
3. Le **Lexique** (`donnees/lexique.tres`, demande du 02/12/2026) : à chaque nouveauté visible par le joueur, ajouter ou mettre à jour son entrée :
   `python3 outils/claude/ajouter.py lexique ...` (un nouvel élément du joueur va aussi dans sa liste `elements`).
4. `docs/JOURNAL.md`, `docs/PLAN.md`, `docs/DESIGN.md` (décisions), la fiche du thème, `docs/EN_COURS.md`.
5. `bash outils/claude/publier.sh "<message>"` : commit, envoi, attente de la construction web, lecture des erreurs.
6. Une nouveauté est essayée EN VRAI sur GitHub (essai ou photos, fiche `essais`) avant de dire qu'elle marche.

- **Textes courts (étape 259, demande du 11/12/2026)** : description d'une carte ≈ 150 caractères au plus (l'effet + les chiffres utiles ; le détail dans le Lexique) ;
  `TypeSalle.description` = UNE ligne courte (vide pour un simple combat) ; annonce d'un événement = son nom seul ; dialogues en deux lignes.
- **RÈGLE (demande du 05/12/2026)** : CHAQUE nouvelle arme, nouveau sort, nouvel objet → un `Deblocage` dans `donnees/collection/catalogue.tres` (35 Essence par défaut pour
  un objet), pour que les onglets de la Collectionneuse restent complets.
- **ABANDONNÉ (la personne, 25/12/2026) : les idées de nouveaux combos** (spéciale au milieu du combo, « le combo se souvient »...) : ne plus les proposer.

## Conventions de code
- Commentaires **en français**, simples, lisibles par un débutant.
- Nos noms (variables, fonctions, fichiers, dossiers, nœuds) en **français sans accents** : `snake_case` pour variables/fonctions/fichiers, `PascalCase` pour les
  nœuds et les `class_name`. Les noms de Godot restent en anglais (c'est ainsi qu'on les distingue).
- Typage statique partout (`var vitesse: float = 5.0`, `-> void`). Indentation par tabulations. Lignes de 100 caractères au plus.
- Un script : 1000 lignes et 20 fonctions publiques au plus. PLEINS (nouveau comportement dans un script à part) : `hud.gd`, `buddy.gd`, `ennemi.gd`,
  `combat_joueur.gd` ; `joueur.gd` est à 20 fonctions publiques.
- Architecture data-driven pour les synergies : tags + effets décrits dans des ressources `.tres` (dossiers `systemes/` et `donnees/`). Une nouveauté = de nouveaux
  fichiers, pas de réécriture.
- Numérotation des étapes : 301 à 400 sont réservées à la copie de Nicolas (fork Niicis/Hyper, coop) ; Noé continue après 401 : ne jamais réutiliser un numéro de
  301 à 400 dans cette copie.

## Pièges qui cassent le jeu (toujours vrais)
- `trait` est un MOT RÉSERVÉ de Godot 4.7 : jamais comme nom de variable (gdparse ne le voit pas ; erreur « Expected loop variable name » / « Could not parse global class »).
- Jamais de liste de son PROPRE type dans un script (`Array[Element]` dans `element.gd`) : Godot ne peut plus libérer ce script. Écrire `Array[Resource]` et convertir
  avec `as` (voir `Element.composants`). Un simple `var x: Bonus` dans `bonus.gd` ne pose pas de problème.
- Un script ne redéclare JAMAIS une variable, une constante ou un signal de son parent : Godot refuse alors le script (remplacer une fonction, avec les mêmes paramètres, va bien).
- Jamais de nœud créé dans une variable (`var x := UnNoeud.new()`) : seulement dans `_ready()`, sinon il reste perdu en mémoire.
- Une cible gardée en variable peut être libérée : paramètre `Variant` + `is_instance_valid` avant `as`.
- Les ressources (attaques, armes) sont PARTAGÉES : travailler sur une copie (`copier()`, `duplicate()`) avant de changer un réglage en jeu.
- Ne jamais renommer `Arme.identifiant` ni déplacer les fichiers de coups, d'objets, de sorts ou de spéciales : la sauvegarde des joueurs les retrouve par leur chemin.
- Ne JAMAIS relire la mémoire de la puce graphique pendant le jeu (`get_image()`, `surface_get_arrays()`...) : l'image est coupée sur iPhone (fiche `fluidite`).
- Rien de ce qu'on garde dans `user://` ne doit grossir sans fin. Jamais de taille de police qui varie avec un nombre (agrandir par `scale` ou `pixel_size`).
- Un `Label` qui va à la ligne reçoit `size.x` AVANT son texte, et une longue liste ne se crée que quand on la regarde.
- `project.godot` : garder `editor/export/convert_text_resources_to_binary=false`, sinon plus aucun décor sur le web.
- `export_presets.cfg` est versionné : n'y mettre JAMAIS de mot de passe (signature Android/iOS) ; utiliser les secrets GitHub ou les réglages locaux de l'éditeur.
- JAMAIS d'image de l'Horlogerie ni du Cirque dans les écrans de chargement (demande du 23/12/2026).
- Groupes : `joueur` (cible des ennemis, retiré à la mort), `ennemis` (cibles du joueur ; une salle est terminée quand ce groupe est vide), `allies`, `invocations`.

## Fichiers générés par Godot
Godot n'est pas installé dans le conteneur cloud (il s'y télécharge pour un essai : fiche `essais`). Pour que l'éditeur, de l'autre côté, ne crée pas de fichiers en plus :
- chaque script `.gd` a son fichier `.gd.uid`, chaque scène et ressource un `uid="uid://..."` dans son en-tête, réutilisé dans les `ext_resource` :
  `python3 outils/claude/uid.py <fichiers>` écrit les `.gd.uid` manquants, et `uid.py -n 3` donne des UID neufs (base 34 : `a`-`y` puis `0`-`8`) ;
- images, sons, modèles : écrire leur `.import` à la main (copier celui d'un fichier du même genre) ;
- après une grosse mise à jour (beaucoup de nouveaux `class_name`), rappeler de FERMER Godot avant le Pull et de le rouvrir après.

## Publier
- `main` du dépôt `ndnkpro-star/hyper` seulement ; pas de pull request sans demande. Le dépôt est PUBLIC : ni lien privé, ni adresse e-mail, ni nom de modèle de Claude dedans.
- Un envoi sur `main` arrête la construction web en cours et la recommence. Un changement de documents seulement : ajouter `[skip ci]` au message.
- Le dépôt de l'atelier 3D (`hyper-atelier-3d`) se lit seulement : les commandes passent par la personne.
