# Consignes pour Claude

## Le projet
**Hyper** (nom provisoire) : roguelike 3D fantasy (Godot 4.7, GDScript), cœur du jeu = synergies entre éléments, sorts, objets,
ennemis et terrain. Cibles : iPhone, iPad, Mac, puis Android. Plan : `docs/PLAN.md`.
Décisions de design (à respecter, et à compléter à chaque décision) : `docs/DESIGN.md`.
Sujets de peaufinage : `docs/PEAUFINAGE.md`. **Y ajouter chaque sujet mis de côté « pour le peaufinage »**
(par la personne, ou défaut connu qu'on laisse pour plus tard). Quand on arrive à l'étape de peaufinage,
ou quand la personne en parle, **rappeler TOUS les sujets de ce fichier** pour décider ensemble quoi faire de chacun.

## La personne avec qui tu travailles
Aucune expérience en programmation : le projet sert aussi à apprendre. Donc :
- Avancer par **petites étapes testables**. À chaque étape : expliquer ce qu'on fait, pourquoi,
  et **comment tester dans l'éditeur Godot** (clics précis, résultat attendu).
- **Poser les questions avant toute décision de design importante** (gameplay, architecture visible).
- Formes simples (cubes, capsules) tant que le gameplay n'est pas validé.
- Ajouter une entrée dans `docs/JOURNAL.md` (notions apprises) et cocher l'avancement dans `docs/PLAN.md`.
- Un commit git par étape fonctionnelle, message en français.

## Le Lexique du jeu (à tenir à jour)
- Le menu Pause a un onglet **« Lexique »** (`donnees/lexique.tres`, classes `Lexique` / `EntreeLexique`).
  **À chaque nouveauté visible par le joueur** (élément, statut, salle, événement, personnage, type de bonus...),
  **ajouter ou mettre à jour son entrée** dans `donnees/lexique.tres` (et un nouvel élément du joueur dans
  sa liste `elements`). La personne l'a demandé le 02/12/2026.
- **Textes courts (étape 259, demande du 11/12/2026)** : description d'une carte ≈ 150 caractères au plus (l'effet
  + les chiffres utiles ; le détail dans le Lexique) ; `TypeSalle.description` = UNE ligne courte sous le nom
  de la porte (vide pour un simple combat) ; annonce d'un événement = son nom seul ; dialogues en deux lignes.

## Conventions de code
- Commentaires **en français**, simples, lisibles par un débutant.
- Nos noms (variables, fonctions, fichiers, dossiers, nœuds) en **français sans accents** :
  `snake_case` pour variables/fonctions/fichiers, `PascalCase` pour les nœuds et les `class_name`.
  Les noms de Godot restent en anglais (c'est ainsi qu'on les distingue).
- Typage statique partout (`var vitesse: float = 5.0`, `-> void`).
- Indentation par tabulations (standard Godot).
- Architecture data-driven pour les synergies : tags + effets décrits dans des ressources `.tres`
  (dossiers `systemes/` et `donnees/`). Une nouveauté = de nouveaux fichiers, pas de réécriture.

## Fichiers générés par Godot
Godot n'est pas exécutable dans le conteneur cloud. Pour que l'éditeur Godot, de l'autre côté, ne crée pas
de fichiers en plus à l'ouverture (et donc pas de conflits git) :
- chaque script `.gd` a son fichier `.gd.uid` (une ligne `uid://...`) ;
- chaque scène `.tscn` a un `uid="uid://..."` dans son en-tête, réutilisé dans les `ext_resource` ;
- générer les UID au format Godot : base 34, chiffres `a`-`y` puis `0`-`8`, à partir d'un entier aléatoire sur 63 bits.
- éviter les fichiers à importer (images, sons) tant que possible ; s'il y en a, prévenir qu'il faudra
  committer les `.import` créés par l'éditeur.

## Points d'attention techniques
- Scène principale : `niveaux/hub.tscn`. L'autoload `Jeu` (`systemes/jeu.gd`) passe du hub à la partie.
- Une partie = `niveaux/partie.tscn` (garde Joueur, Camera, Hud) ; `partie.gd` remplace le plan de salle
  enfant de `SalleActuelle`. Elle enchaîne des MONDES (`Monde`, `donnees/mondes/*.tres` : salles, boss,
  matériaux appliqués aux nœuds Sol/Murs/Obstacles des plans, ciel, lumière, `multiplicateur_vie_ennemis`
  appliqué par la salle via `Ennemi.renforcer_vie()` avant `add_child`, sauf aux boss ; `Monde.multiplicateur_experience`
  → `Salle.multiplicateur_experience` (× `experience_donnee` de chaque ennemi, boss et Maudit compris) ; difficulté qui monte
  à chaque salle : `Partie.bonus_vie_par_salle`, `bonus_degats_par_salle` (+ `croissance_degats_par_salle` après
  `salle_debut_croissance_degats`, étape 247 : courbe comme l'XP, `partie._multiplicateur_degats_apres()`) → `Salle.multiplicateur_degats` →
  `Ennemi.multiplicateur_degats` (à transmettre à tout ennemi qu'on fait apparaître ; appliqué dans
  `Joueur.recevoir_coup` / `subir_degats_statut`, fois `Ennemi.facteur_degats` = 1,2 par défaut, M le Maudit 2,4,
  via `Joueur._multiplicateur_de()`), `salles_par_ennemi_en_plus` → `Salle.ennemis_en_plus_par_vague`).
  Vague suivante au plus tard `Salle.DELAI_VAGUE_SUIVANTE` (27 s) après la précédente. PV en partie (étape 228) :
  × `Salle.FACTEUR_VIE_ENNEMIS` (1,1, invocations comprises) ou × `Salle.FACTEUR_VIE_BOSS` (1,2 : boss, mini-boss,
  Maudit, mini-boss du Parieur) ; tout nouvel ennemi qu'on fait apparaître en partie doit les recevoir. Plans de salle : `niveaux/salles/*.tscn` (racine `salle.gd`, repères
  PointDepart / PointsApparition / PointsPortes). Types de salle : `donnees/salles/*.tres` (`TypeSalle`).
  Événements de salle : `EvenementSalle` (`donnees/evenements/`, liste `evenements` de la partie), tirés
  par `partie._tirer_evenement()` ; `EvenementSalle.coffre_sans_tresor` (coffre de statistique,
  `niveaux/commun/coffre_statistique.tscn` = coffre hérité, catalogue `catalogue_statistique.tres`,
  `titre`/`sous_titre` passés à `Hud.ouvrir_tresor`) ; `Salle.evenement` (vagues × n), `Salle.mini_boss` = `Monde.mini_boss`
  après la dernière vague (signal `mini_boss_apparu`). `Hud.annoncer(texte, couleur, taille)`.
  Plans de salle générés (étape 201) : `outils/salles/generer_plans.py <projet> [--apercu <dossier>]`
  (10 plans `salle_*.tscn` + `arene_boss_cour` / `arene_boss_croix` ; murs calculés autour du sol, garde les
  UID) ; sol en plusieurs boîtes `Sol/Forme`, `Forme2`... (+ `Collision2`...), `Salle.limites_du_sol()` =
  la boîte principale seulement ; `ConstructeurDecor` pave toutes les `Forme*` (`sols`, `_sur_le_sol()`,
  normale d'un mur = côté où il y a du sol). `partie._tirer_plan()` évite les `PLANS_A_EVITER` derniers plans.
  M le Maudit : `partie._le_maudit_surgit()` au contact d'une porte (`chance_maudit`, `scene_maudit`),
  butin = rangée de coffres (`scene_coffre`, `scene_coffre_midas`, `scene_coffre_boss`) dans `_quand_maudit_vaincu()`,
  `_ouvrir_portes()` / `types_portes` pour les rouvrir ; `Maudit extends Boss` (`acteurs/ennemis/maudit.gd`),
  `ZoneMaudite`, élément `malediction.tres` → statut `anti_soin.tres` (`Statut.bloque_soins`,
  `Statuts.bloque_les_soins()`) ; `Joueur.soigner()` renvoie les PV rendus (0 si pas de soin ; afficher
  ce nombre, il compte `Joueur.soin_en_plus`) ; `Salle.point_loin_de()`. Jamais dans une salle avec une
  fontaine (groupe `&"fontaines"`, `partie._salle_a_une_fontaine()`). Salle parfaite (étape 279) : `Partie.salles_parfaites`
  (`SallesParfaites`, `niveaux/commun/salles_parfaites.gd` : `commencer(salle)` dans `_entrer_dans_salle`, `terminer(joueur, hud)`
  dans `_quand_salle_terminee` ; touché = `Statistiques.degats_subis` a monté ; salles sans `vagues` ignorées ; `serie`).
  Récompenses (étape 280) : `ObjetSalleParfaite.recompenser(joueur, experience_de_la_salle)` (static ; `or_par_salle`,
  `part_experience` ; Anneau de Midas, Anneau du précurseur), XP de la salle = `SallesParfaites.experience_totale()` fin − entrée.
  Tableau de fin : `Statistiques.noter_salle(
  numero, est_boss, nom_salle)` → `nom_salle_atteinte` (« Mort dans » / « Salle » si le joueur est mort).
- Hub = clairière ronde (étape 202) : `niveaux/hub/clairiere.gd` (`Clairiere`, construit tout en code au
  `_ready` : herbe en `Image`, bordure invisible à `rayon` + 0,6, place pavée, chemins, colonnes, forêt,
  décor de chaque PNJ PLACÉ D'APRÈS LEUR POSITION (exports), `graine` fixe ; `places_prises` évite les
  chevauchements ; RIEN DE HAUT AU SUD, côté caméra, `_au_sud()`), fiches `donnees/decors/hub.tres` et
  `donnees/ambiances/hub.tres` (feuilles `niveaux/ambiances/feuilles.tscn`). Pièces posées à la main via
  `ConstructeurDecor.poser(nom, place, contour, ombre)` / `boite_de(nom)` / `terminer()`. Statue au centre :
  `niveaux/hub/statue_heros.tscn` (`StatueHeros`, fiche `statue_heros.tres` = chevalier + `chevalier_or_texture.png`,
  pose figée, transparente si le héros est derrière). Nouveau PNJ du hub : lui ajouter un export et un décor.
- **RÈGLE (demande du 07/12/2026) : à CHAQUE mise à jour (chaque demande de la personne traitée), ajouter une
  `MiseAJour` (numéro suivant, date, résumé « • ... » de TOUT ce qui a été fait) dans `donnees/mises_a_jour.tres`**
  (`NotesMisesAJour`). Elle s'affiche sur le panneau en bois devant la statue du hub (`niveaux/hub/panneau_nouveautes.tscn`,
  `PanneauNouveautes`, E ou B pour lire, boutons « d'avant » / « suivante »). La statue regarde la caméra (support
  `Modele` tourné d'un demi-tour dans `statue_heros.tscn`).
- Hub : Voyageur D.D (`acteurs/pnj/voyageur.gd`, objets retirés : `ObjetsRetires` (`tout_remettre()`, bouton « Tout
  remettre en jeu » de la liste, étape 281), filtrés dans
  `CatalogueBonus.disponibles_pour` ; liste = `ListeVoyageur extends ListeMidas`, `interface/liste_voyageur.gd`,
  étape 272 : crochets `_avant_dans_la_liste`, `_texte_du_sous_titre`, `_famille_de`, `_creer_carte`...) ; Zango le Dozo (onglets Bestiaire / Sapologie ; bestiaire lu dans les
  `Monde` ; chaque ennemi a un `nom_bestiaire` : le remplir pour tout nouvel ennemi).
  Tenues du héros (étape 235) : `Tenue` (`systemes/visuel/tenue.gd`, `donnees/tenues/*.tres` : `modele` =
  fiche `donnees/modeles/chevalier_*.tres`), `CatalogueTenues` (`donnees/tenues/catalogue.tres`, `portee()`),
  choix sauvé dans `Options.tenue` (chemin ; signal `Options.tenue_changee` → `Joueur._changer_de_tenue()`,
  `Joueur.modele_de_base`). Ornements : `outils/modeles/construire_tenues.py` → `modeles/tenues/*.glb`
  (repère de l'os `head`) ; couleurs : `repeindre_textures.py`. Vérifiées par `verifier_decor.gd`.
  Tenue Ninja (étape 242) : `donnees/modeles/ninja.tres` = voleur à capuche (`voleur_capuche.glb`, même squelette),
  `objet_tete` = `modeles/tenues/ninja.tscn` (masque `masque_ninja()` de `construire_tenues.py`, fait par lancer de
  rayons sur la tête du voleur, + 2 `EcharpeFlottante` = ruban simulé en code, `systemes/visuel/echarpe_flottante.gd`). `Attaque.categorie` (ex. &"eau") et
  `Joueur.multiplicateurs_categories` / `multiplicateurs_statuts` (`AmeliorationDegats`) ; `Coup.numero`.
- Salles spéciales : `TypeSalle.chance_speciale` + liste `Partie.types_speciaux` (`_ajouter_salles_speciales`) :
  coffre-fort de Midas (`nombre_coffres`, `coffre_en_plus` = `coffre_midas.tscn`, coffre avec `tout_proposer`
  → `ListeMidas` (`interface/liste_midas.gd`, étape 263 : cartes par élément, pastilles, « Prendre »)),
  Parieur (`scene_pnj` posé au centre du sol ; `acteurs/pnj/parieur.gd`), Frère de sang (`frere_de_sang.gd` :
  `Hud.offrir_ameliorations(nombre, titre)` = montées de niveau sans niveau ni sort, file `cadeaux_en_attente`).
  Loterie (étape 200) : `Partie.type_loterie` (`donnees/salles/loterie.tres`), `salle_loterie` / `loterie_visitee`,
  `partie._proposer_loterie()` (dernière porte, seule porte au dernier choix avant le boss) ; stand
  `acteurs/pnj/loterie.tscn` (`loterie.gd` : lots, forain = `donnees/modeles/forain.tres`) + `RoueLoterie`
  (`roue_loterie.gd`, construite en code : `remplir(lots)`, `tourner(index)` → signal `arretee`, `disparaitre()`).
  Étape 273 : face de la roue = UNE image (`FaceRoue extends Control`, `acteurs/pnj/face_roue.gd`, `FaceRoue.creer(disque,
  lots, rayon)` : SubViewport `UPDATE_ONCE` dessiné par `_draw()`, posé sur un disque) ; ampoules = 2 MultiMesh.
  Lots de l'étape 213 : Super bingo (`Hud.offrir_bonus_general(nombre, titre)`), boutique pour la partie
  (`Joueur.relances_boutique`, `Joueur.facteur_prix_boutique`, prix via `Hud._prix_boutique()`,
  `Hud.ouvrir_boutique(offres, catalogue)` : la relance remplit la liste du marchand).
  Marché noir (`acteurs/pnj/marche_noir.gd`, étape 196) : `Partie.scene_marche_noir` / `chance_marche_noir`
  (0,03), posé par `partie._placer_marchand()` comme le Shopper (`a_quelque_chose_a_vendre(joueur)`) ;
  `prix` (300) puis `Hud.offrir_ameliorations(1, ...)`.
  `TypeSalle.multiplicateur_or`
  (Combat doré). Partie dans le groupe `partie` : `retirer_portes()` / `ouvrir_portes()`.
  Boîte de dialogue réutilisable : `interface/boite_dialogue.tscn` (`BoiteDialogue.montrer(titre, message,
  choix, rappel)`). `Salle.points_loin_de(position, nombre)`.
- Calcul de chemin : `CarteNavigation extends NavigationRegion3D` (`niveaux/commun/`), ajoutée par
  `Salle._ready()` (et posée dans le bac à sable), calculée depuis les StaticBody3D du lieu (gardée par plan
  dans `CarteNavigation.cartes_calculees` : rien de solide ne doit être ajouté au plan avant son `add_child`) ;
  `Ennemi.direction_vers(point, delta)` (à utiliser pour tout déplacement vers un point) ;
  `_direction_de_fuite()`, `_voit_la_cible()` / `_vue_degagee()` ; abri des tireurs : `Ennemi.duree_abri`,
  `_commencer_abri()` (à appeler quand le tir part), `_vitesse_vers_abri()`, `temps_a_l_abri`.
- Les ennemis héritent de `Ennemi` et remplacent ses « crochets » : `_poursuivre()`, `_choisir_attaque()`,
  `_debut_attaque_active()`, `_toucher_les_cibles()`. Variantes d'un même ennemi = scènes héritées
  (ex. `elementaire_feu.tscn`). `TypeSalle.ennemis` : liste tirée au hasard (répéter = plus fréquent).
  Ennemi « fantôme » : `traverse_les_obstacles`, `intangible_pendant_preparation`, `opacite` (Spectre) ;
  `Ennemi.peut_etre_touche()`, `s_effondrer()`, `multiplicateur_vie_invocations` (boss et `Necromancien`).
  Interruption (`Ennemi._est_interrompu_par(coup)`) : tout coup du joueur pendant PREPARATION/ACTIVE, ou un gros
  coup (`Coup.interrompt`), si `interrompu_par_les_coups` (faux : boss, mini-boss, Maudit, golem de glace).
- Objets (`Objet extends Bonus`) : FAMILLE `Objet.famille` (un `Element` ; vide = Neutre), à remplir pour
  tout nouvel objet, et sa `couleur` = celle de cet élément (neutre : `Bonus.COULEUR_NEUTRE`, étape 262) ;
  `nom_famille()`, `titre_famille()`, tri `Objet.avant(a, b)`. Crochets `modifier_coup`, `quand_ennemi_vaincu`, `debut_roulade`,
  `pendant_roulade` ; le joueur les appelle (`Joueur.preparer_coup()` pour TOUT coup du joueur : épée,
  sort, projectile). Sorts (`Sort` = Attaque + recharge) lancés par `LanceurSort` ; trésor de sort =
  `BonusSort`. `Bonus.est_disponible(joueur)` filtre les tirages. Or : `Joueur.gagner_or()`, pièces
  `PieceOr`. Écran de choix du HUD (groupe `hud`) : `ModeChoix` NIVEAU / TRESOR / BOUTIQUE / ELEMENT (montée de
  niveau : élément d'abord, `Element.icone`/`description`, puis ses bonus ; `CatalogueBonus.disponibles_pour()`).
  Interactions (E ou B) : scène `acteurs/pnj/interaction.tscn` (signal `interagi`).
- Salle d'essai : `niveaux/bac_a_sable.tscn` (`Jeu.aller_au_bac_a_sable()`), menu `interface/menu_outils.gd`
  construit depuis les catalogues. Pratique pour faire tester une nouveauté.
- Le joueur a aussi un composant `Statuts` ; il implémente `recevoir_coup`, `subir_degats_statut`,
  `peut_etre_touche` (faux en roulade : les projectiles le traversent).
  Roulade à tout moment (étape 225) : `Roulade.peut_rouler()` ne demande plus `peut_etre_interrompu()` ;
  `CombatJoueur.interrompre()` rend une spéciale coupée pendant sa PREPARATION.
  Marche pendant une attaque (étape 290) : `CombatJoueur._facteur_deplacement(attaque)` = au moins
  `DEPLACEMENT_EN_ATTAQUE` (0,5) dans `Joueur.facteur_vitesse` (sauf Traversée) ; ce facteur n'entre pas dans
  `Joueur._facteur_vitesse_deplacement()` (Transformateur, Surcharge) : ne pas l'y mettre.
  Poussée (étape 230) : `Joueur._pousser_les_ennemis()` (contacts du `move_and_slide`) → `Ennemi.poussee_joueur`
  (`PART_POUSSEE` 0,5, `POUSSEE_MAX` 3 m/s ; `Ennemi._ceder_a_la_poussee()`), tous les ennemis.
  Attaques de POUSSÉE des ennemis (étape 295, règles dans DESIGN.md) : `Attaque.poussee` → `Coup.poussee` →
  `Joueur.recevoir_coup` → `Joueur.projection` = `ProjectionJoueur` (`acteurs/joueur/projection_joueur.gd`,
  RefCounted : phases VOL 6 m / CHOC 0,5 s / AU_SOL / RELEVE, étourdi 1 s après le choc ; obstacle = collision
  de `move_and_slide` de face, sauf sol et `Ennemi` ; `poser(anime)` = `ModeleAnime.figer(nom, part, duree)` +
  `pivoter_en_avant(..., en_boule = false)`), signal `Joueur.projete(phase)` (coop : `_action` « projection » →
  `Coequipier`). Tout nouveau « le héros peut-il agir / rouler / lancer / être touché ? » doit tester
  `joueur.projection`. Essai : meta `ProjectionJoueur.META_ESSAI` (bouton « Poussée » du menu des outils).
  `_etre_blesse` transmet `poussee` (coup reçu par la doublure du serveur).
  Étape 633 : `Attaque.poussee_au_sol` (→ `Coup.poussee_au_sol`) = le héros ROULE au sol au lieu de rester debout (phases ROULE / SE_RELEVE / ROULE_LOIN) : à
  cocher pour toute grosse charge ; animations `modeles/animations/projections.glb`, poussière `PoussiereProjection`. Essai : `-- --photos --reglages --projete`.
  Ennemis « protégés » (étape 297, règles dans DESIGN.md) : Porte-dalle = `PorteDalle extends Ennemi`
  (`acteurs/ennemis/porte_dalle.gd`, `dalle` EN_MAIN / PLANTEE / SANS ; `recevoir_coup` ne laisse passer que
  `Coup.partie` CHARGEE ou SPECIALE, qui casse la dalle) ; statut `groggy.tres` (immobilise, tag `groggy` : PAS
  l'Étourdi) posé avec une source nulle ; `dalle_perdue.tres` = statut « message » (alpha 0, 0,1 s) qui dit « dalle
  perdue » au serveur en coop (un statut posé sur un miroir lui est envoyé) ; `etat_special()` = la dalle. Modèle :
  la dalle = `objet_main_gauche` sur l'os `dalle` (BoneAttachment3D cachée sans dalle). Rempart = `RempartDalle
  extends FrappeAuSol` (`acteurs/effets/rempart_dalle.gd`, StaticBody3D 8 s, groupe `RempartDalle.GROUPE` +
  `FrappeAuSol.GROUPE_FRAPPABLES`, `point_derriere(danger, distance, decalage)` = abri des archers (`Ennemi.abri`),
  `casser()`, `renverser()`, `retirer()`). Les effets frappables reçoivent `frapper(attaque, partie)` (partie -1 par
  défaut : tout nouvel effet frappable doit accepter ce 2e argument) ; `RempartDalle.ebrecher(corps, attaque,
  partie)` (projectiles du joueur), `RempartDalle.souffler(joueur, attaque, direction)` (sorts de zone :
  `LanceurSort._frapper_zone`).
  Phoque-bélier (étape 298) = `PhoqueBelier extends Ennemi` (`acteurs/ennemis/phoque_belier.gd`) : `attaque_glissade`
  (poussée, `avancee` 30 m en 3 s), `en_glissade()`, rebonds sur `Projectile.est_un_obstacle()` (contacts du
  `move_and_slide`, `rebonds_max`), traînée `TraineeVerglas extends PlaqueVerglas` (`acteurs/effets/trainee_verglas.gd`,
  sans annonce ni impact) ; un coup de vent pose `devie.tres` (comme `dalle_perdue`, passe au serveur) et le dévie ;
  couloir annoncé = copie raccourcie (`annonce_glissade`, `LONGUEUR_ANNONCE`). Modèles de l'atelier 3D :
  `modeles/LISEZMOI.md`.
- Autoload `Progression` : maîtrise des armes, SAUVEGARDÉE dans `user://progression.cfg` (section =
  `Arme.identifiant`, combo = chemins des fichiers d'attaque). Une utilisation = une attaque qui touche un
  `Ennemi` pendant une partie (`Jeu.en_partie`). `CombatJoueur.charger_arme()` applique le combo choisi.
  Ne jamais renommer `Arme.identifiant` ni déplacer les fichiers de coups sans prévoir la sauvegarde.
- Essence (monnaie PERMANENTE) : `Progression.essence()`, `ajouter_essence()`, signal `essence_changee` ;
  gagnée via `Joueur.gagner_essence()` (gouttes `GoutteEssence extends PieceOr`, seulement si
  `Jeu.en_partie`). Exploits : autoload `Exploits` (`systemes/progression/exploits.gd`, compteurs
  permanents dans `user://exploits.cfg`, `Exploits.ajouter(compteur, montant)` seulement en partie,
  `cle("poses_", element)`, `est_reussi()`, `nouveaux(marquer_vus)`, signaux `exploit_reussi` /
  `nouveautes_changees`) ; `Exploit` (`donnees/exploits/*.tres`, `@export_enum` des compteurs : un
  nouveau compteur = l'ajouter à cette liste ET l'appeler dans le jeu) ; `Deblocage.exploit` (vide =
  achetable dès le départ ; sinon « ??? » chez la Collectionneuse). Déblocages chez la Collectionneuse : `donnees/collection/catalogue.tres`
  (`Deblocage` = contenu + prix ; absent = gratuit), `Progression.est_debloque_contenu()` (sauvé par
  chemin du fichier : ne pas déplacer ces fichiers), filtré dans `CatalogueBonus.tirer()` via
  `Bonus.contenu_a_debloquer()`, et dans `arme_choisie()` / `sort_de_depart()`.
  **RÈGLE (demande du 05/12/2026)** : CHAQUE nouvelle arme, nouveau sort, nouvel objet → un `Deblocage`
  dans `donnees/collection/catalogue.tres` (35 Essence par défaut pour un objet), pour que les onglets de
  la Collectionneuse (À acheter / Armes / Sorts / Objets, sous-onglets par élément = famille de l'objet,
  élément du sort) restent complets ; ils se remplissent tout seuls depuis ce catalogue.
- Courbe d'expérience (étape 232) : `Experience.necessaire_au_niveau(n)` (20 × n, puis × (1 + `croissance_par_niveau`)
  par niveau après `niveau_debut_croissance` = 13) ; ne jamais recopier la formule ailleurs (Loterie : lot Niveaux).
- Autoload `Statistiques` : tout nouvel évènement à compter passe par `Statistiques.noter_...()`
  (sans effet hors partie ; `statistiques.gd` est à 20 fonctions publiques : nouvelles fonctions privées ou
  ailleurs ; les compteurs de l'ÉQUIPE en coop passent par `Reseau.bilan.noter_...()`, voir étape 248). Tout soin du joueur passe par `Joueur.soigner(montant, depuis_fontaine)`.
- Groupes utilisés : `joueur` (cible des ennemis, retiré à la mort), `ennemis` (cibles du joueur ;
  une salle est terminée quand ce groupe est vide).
- Armes : `donnees/armes/*.tres` + leurs coups dans `donnees/armes/<arme>/` + `donnees/armes/catalogue.tres`.
  Arme choisie chez le maître d'armes : `Progression.arme_choisie(catalogue)` (sauvée par `identifiant`),
  `CombatJoueur.equiper_arme()`. Une `Attaque` frappe au corps à corps, OU lance `scene_projectile`
  (`nombre_projectiles`, `ecart_projectiles`, `perforant`, `rayon_explosion`), OU pose `scene_posee`
  (ex. `Piege extends Projectile`, groupe `pieges`, retiré au changement de salle). `Attaque.description` :
  effet spécial d'un coup, affiché chez le maître d'armes. `Attaque.nombre_frappes` (joueur) : la phase
  active est coupée en frappes, `cibles_touchees` vidée à chaque frappe (`attaque_a_touche` pour la 1re).
  `Attaque.statut_pose` / `duree_statut_pose` : statut posé par le coup,
  via `Ennemi._poser_statut_du_coup()`, sauf si `Ennemi.etourdi_par_les_coups` est faux (golem de glace ;
  les boss sont étourdis, leur attaque en cours est coupée par `_changer_etat(Etat.ETOURDI)`).
  Ruée à travers les ennemis (Danse des ombres : `Attaque.traverse_tout`) : `combat_joueur._commencer_traversee()`,
  `joueur.invulnerable`, exceptions de collision joueur/ennemis retirées par `_finir_traversee()`. La Traversée de l'épée n'en est
  plus une (étape 547) : c'est une technique, `TechniqueTraversee` (`Attaque.traverse_la_cible` RETIRÉ).
  Bonus d'élément à effets en plus (`BonusElement.recharge_rendue_si_victoire`, `eclair_sur_les_ennemis_marques`)
  → réglages de l'attaque copiée (`Attaque.recharge_rendue_si_victoire` via `CombatJoueur.quand_coup_porte()`,
  `Attaque.element_eclair` via `_frapper_les_ennemis_marques()` ; `BonusElement.facteur_recul` →
  `Attaque.facteur_recul`, × la poussée dans `creer_coup`, ex. Tourbillon de vent 0,5). Tous les projectiles
  sont dans le groupe `Projectile.GROUPE` ; `Attaque.annule_projectiles` (Bourrasque) les dissipe. `Arme.taille_lame`
  et `couleur_lame` règlent l'arme tenue en main. Obstacle d'un projectile : `Projectile.est_un_obstacle(corps)`
  (StaticBody3D SAUF le sol, nœud `Projectile.NOM_SOL` = « Sol » ; étape 247 : un gros shuriken agrandi par la
  Surcharge touchait le sol) : toute nouvelle collision de projectile doit l'utiliser. Lancer partagé de l'arme
  (étape 247) : `Projectile.lancer` (dictionnaire de `CombatJoueur._lancer_projectiles`, copié par
  `_copier_reglages`) → `_noter_la_cible_du_lancer()` → `Coup.effets_deja_poses` (2e projectile du lancer sur la même
  cible) : `Ennemi.recevoir_coup` ne fait alors que les dégâts (ni statut, ni réaction, ni objet, ni compteur).
- Spéciale au choix (étape 214) : `SpecialeArme` (`systemes/combat/speciale_arme.gd` : `attaque`, `recharge`,
  `coups_pour_recharge` (recharge en COUPS qui touchent, 0 = en secondes), `sorte` (&"potion"),
  `icone`, `description`), liste `Arme.speciales` (la spéciale de base reste dans l'arme : `speciale_de_base()`),
  `speciales_possibles()`, `speciale_choisie()` / `choisir_speciale()` (sauvée par chemin de fichier, clé
  `speciale` de la section de l'arme : ne pas déplacer `donnees/armes/epee/potion.tres`), `equiper_speciale()`
  sur la copie (`Arme.coups_recharge_speciale`, `Arme.sorte_speciale`), appelé par `CombatJoueur.charger_arme()`.
  `CombatJoueur.coups_avant_speciale`, `compter_coup_pour_la_speciale(coup)` (aussi par le mannequin).
  Effets sur le lanceur d'une attaque (Potion) : `Attaque.soin_lanceur`, `statuts_lanceur`, `duree_zone_lanceur`
  (`CombatJoueur._effets_sur_le_lanceur()`, quand le coup part) ; une attaque de portée 0 ne frappe personne.
  Cartes de la spéciale selon sa sorte (étape 215) : `BonusElement.sorte_de_speciale()` (vide) doit valoir
  `Arme.sorte_speciale` (filtré dans `BonusElement.est_disponible`) ; `BonusPotion extends BonusElement`
  (`remplace` = la carte de l'Estoc, `statut_joueur`, `duree_zone`, `rayon_poussee` ; « potion »).
  Prérequis : `Bonus._prises_de()` compte aussi `bonus_remplace()` ; texte via `nom_dans_prerequis()`.
  `Statut.soin_par_seconde` (Régénération, soin par `Statuts._soigner_porteur()`) ; Célérité = `facteur_vitesse`.
  Parchemin explosif (étape 242 ; COUP du combo depuis l'étape 245, 350 utilisations, `donnees/armes/jet/parchemin_explosif.tres` = une `Attaque`) :
  `ParcheminExplosif extends Projectile` (`acteurs/projectiles/parchemin_explosif.gd`, groupe `pieges` : s'accroche
  au 1er ennemi ou tombe au sol en fin de portée, explose après `delai_explosion`) ; saut périlleux arrière =
  `Attaque.saut_perilleux` → `CombatJoueur.avancee_saut_perilleux()` (-1 si aucun) → `Joueur._animer_modele()` →
  `ModeleAnime.pivoter_en_avant(-TAU * avancee, hauteur, levee)` (pas montré aux coéquipiers en coop).
  Étape 243 (Éventail et Salve RETIRÉS, puis Lune revenante et Kunai perforant à l'étape 564 ; `Progression.combo_choisi()` reprend
  `Arme.combo` si un coup sauvé ne se charge plus) : `ShurikenRevenant extends Projectile` (`acteurs/projectiles/shuriken_revenant.gd`,
  aller puis `revient`) = la base de la Toupie céleste ; Grues de papier = `GruePapier
  extends Projectile` (`grue_papier.gd` : talisman puis grue qui vire vers `cible`, nœud `Forme/Grue` caché DANS la
  scène pour la copie coop) ; Danse des ombres (COUP du combo depuis l'étape 245, 450 utilisations, `danse_des_ombres.tres` = une `Attaque`) = Traversée avec
  `Attaque.traverse_tout` (ruée de `roulade_sans_cible` m, ni culbute ni demi-tour), `scene_marque` (un
  `ParcheminExplosif` planté par `ParcheminExplosif.planter(corps, delai)` dans chaque ennemi frôlé, explosion
  `delai_marques` s après la ruée), `scene_trainee` (fumée, `CombatJoueur._allumer_la_trainee_de_traversee()`) ;
  `CombatJoueur.en_ombre` → voile `Joueur.COULEUR_OMBRE`. `verifier_decor.gd` crée les scènes des coups de chaque arme.
  Substitution (étape 244, 2e spéciale du jet avec le Piège, `substitution.tres`) : `Attaque.statut_substitution` (posé par
  `CombatJoueur._effets_sur_le_lanceur()`, qui garde `attaque_substitution` / `multiplicateur_substitution`),
  `statut_apres_substitution` (vide depuis l'étape 248 : plus d'invisibilité), `scene_fumee` (EffetPonctuel) ; bûche = `scene_marque` (ParcheminExplosif planté,
  `delai_marques`). Logique : `Substitution` (`acteurs/joueur/substitution.gd`, static) : `tenter(joueur, coup)`
  appelé au début de `Joueur.recevoir_coup` (pas par `subir_degats_statut`) ; `est_cache(noeud)` = un statut
  `Statut.invisible` (lu par `Ennemi._est_visable()` et `_choisir_cible()`, et le voile `Joueur.COULEUR_CACHE`).
  Tout nouveau choix de cible d'un ennemi doit ignorer un joueur `Substitution.est_cache()`.
  Montée de niveau : `Experience.vie_par_niveau` (+5 PV max et rendus, `_gagner_la_vie_du_niveau()`).
  Un coup à 0 dégât n'affiche pas de chiffre (`Ennemi.recevoir_coup`).
- Les ressources (`epee.tres`, attaques des ennemis) sont partagées entre toutes les instances :
  le joueur travaille sur une copie de son arme (`Arme.copier()`, appelée dans `combat_joueur.gd`).
- Chaîne des synergies : `Attaque.elements` -> `Coup.elements` -> la cible (composant `Statuts`)
  applique `Element.statut`. Un statut peut en déclencher un autre au maximum de cumuls.
  Nouvel élément = `donnees/elements/*.tres` + son statut + ses bonus ajoutés à `donnees/bonus/catalogue.tres`.
- Éclatement : `Statut.scene_eclatement` (+ `attaque_eclatement`, `delai_eclatement`) : au max de cumuls
  ou à la mort (`Statuts.eclater_tout()`), un `ProjectileChercheur` par cumul. Orbes : `Element.scene_orbe`
  + `coups_par_orbe`, comptés par `Joueur.noter_coup_element()` (groupe `orbes`, retiré au changement de salle).
- Dégâts dans le temps : le porteur du composant `Statuts` doit avoir `subir_degats_statut(montant, statut, source)`.
- Version web : `export_presets.cfg` (préréglage « Web », sans threads) + workflow
  `.github/workflows/version_web.yml` (image `barichello/godot-ci:4.7.2`, GitHub Pages). Le web utilise le
  rendu Compatibility : éviter les effets propres à Forward+/Mobile. Pas de Mac : pas de build iOS natif.
  `export_presets.cfg` est versionné : n'y mettre JAMAIS de mot de passe (signature Android/iOS) ;
  utiliser les secrets GitHub ou les réglages locaux de l'éditeur.
  `project.godot` : `editor/export/convert_text_resources_to_binary=false` À GARDER : la conversion des
  `.tres` en binaire à l'export vidait les `PackedStringArray` (`DecorMonde.dalles`...) → aucun décor de
  salle sur le web. Vérification automatique à chaque construction : `-- --verifier-decor` (lu par
  `Jeu._ready()`) ajoute `systemes/verification/verifier_decor.gd` (lignes « VERIF » du journal GitHub),
  lancée avec l'éditeur PUIS avec la version publiée de Godot sur le `.pck` exporté. La version publiée
  n'écrit PAS les erreurs de script (la fonction s'arrête et renvoie null) ; `outils/` n'est pas exporté.
  Étape 257 : `_traverser_les_mondes()` (entrée + `SALLES_PAR_MONDE` salles de chaque monde, via `partie._entrer_dans_monde`
  / `_changer_de_salle`) écrit des lignes « VERIF mémoire » (objets, nœuds, orphelins, ressources, groupes, classes
  les plus nombreuses) : une fuite = un nombre qui monte de salle en salle. `CompteurImages` : 2e ligne (nœuds,
  dessins, mémoire vidéo).
- Téléphone tenu DEBOUT (portrait). Autoload `Ecran` (`systemes/ecran.gd`) : `Ecran.tactile`,
  `Ecran.portrait`, `Ecran.est_etroit()`, `Ecran.largeur()`, signal `disposition_changee`. Il règle
  `content_scale_size` (540 au tactile, 720 sinon, sur le petit côté). Tout menu doit tenir sur un écran
  d'environ 500 px de large : largeur adaptée à `Ecran.largeur()` + `ScrollContainer` « Defilement »
  autour du `CenterContainer` (modèle : `menu_armes.tscn`), `BoxContainer.vertical` si écran étroit.
- Commandes tactiles : `interface/commandes_tactiles.gd` (nœud du HUD), via `Input.action_press`.
  Une nouvelle chose avec laquelle on interagit : groupe `interactifs` + `peut_interagir()` +
  `texte_action()` (déjà fourni par `Interactif`). Aide à la visée : `Joueur.viser_ennemi_proche()`.
  Contrôle à une main (étape 258, `Options.controle_une_main`, vrai par défaut) : `GestesUneMain`
  (`interface/gestes_une_main.gd`, un `Geste` par doigt : toucher = appui bref d'`attaque`, appui long = `attaque`
  tenue, glisser = `CommandesTactiles.prendre_joystick()` / `bouger_pouce()`, balayage = `diriger()` + appui bref
  d'`esquive`) ; boutons Attaque et Roulade cachés. Cases d'options sans code dans `hud.gd` : `CaseOption`
  (`interface/case_option.gd`, export `reglage` = nom de la variable d'`Options`, `Options.definir_option()`).
  Visée automatique des sorts (étape 226) : `Options.visee_auto_sorts` (case `CaseViseeSorts` du menu Pause),
  `LanceurSort._direction_du_sort()` (ennemi le plus en face, 60°, 14 m ; tourne le joueur si `peut_tourner`).
- Les clics de souris des actions (Input Map) sont sur l'appareil 0 (`"device":0`) : les touchers créent
  de faux clics (appareil -1) qui ne doivent pas attaquer. Garder ce réglage pour tout nouveau clic.
- Action `pause` (Échap, Start) : menu Pause du HUD, avec l'inventaire (`TabContainer` « Onglets » :
  Améliorations / Objets / Lexique / Options, script `Inventaire`, `remplir(joueur)` ; un nouveau réglage
  va dans `Onglets/Options/Liste`, branché par `hud.gd`) et le message du lieu (`MessageLieu`,
  caché en jeu, lu via le groupe `MessageLieu.GROUPE`). Section « Image » (étape 245, `interface/reglages_image.gd`,
  construite en code comme `panneau_coop.gd`) : `Options.luminosite` / `contraste` (0,5 à 1,5), signal `image_changee`,
  `remettre_image_par_defaut()` ; appliqués par `EnvironnementReglable extends WorldEnvironment`
  (`systemes/visuel/environnement_reglable.gd`, script du nœud « Environnement » du hub, de la partie et du bac à sable :
  règle une COPIE de l'Environment, × les réglages de couleurs du lieu, suit le changement d'Environment de la partie) ;
  tout nouveau lieu 3D doit mettre ce script sur son WorldEnvironment. Curseurs du thème : `HSlider/styles/*`. Réglages joueur : autoload `Options`
  (`user://options.cfg`).
- Emojis (images des sorts et objets) : `Bonus.icone` / `Sort.icone`, affichés via `nom_avec_icone()`.
  La police `interface/polices/emoji.ttf` (ajoutée en secours par `Ecran`) n'en contient qu'une sélection :
  un nouvel emoji doit y être ajouté (voir `interface/polices/LISEZMOI.md`). Jamais de U+FE0F.
  (Étape 294 : 🐸 ajouté, refaite avec `pyftsubset` depuis Noto Color Emoji.)
  Le `.ttf.import` créé par l'éditeur doit être committé.
- Élément NEUTRE (étape 219) = l'ancienne carte « Général » (pas un fichier `Element`) : `Bonus.NOM_NEUTRE`,
  `ICONE_NEUTRE`, `COULEUR_NEUTRE` ; niveau neutre = `Bonus.niveau_neutre(joueur)` (cartes `est_general()` prises),
  prérequis `Bonus.niveau_neutre_requis`. Sort neutre = `Sort.element` vide (Fouet de l'Osa, `Sort.part_soin_lanceur` ;
  `Sort.aux_allies` : statut + soin aussi aux alliés, `LanceurSort._donner_aux_allies()`, étape 234).
  Renfort des invocations (étape 275) : objet Os du compagnon = `ObjetRenfortInvocations.facteur(joueur)` (static, × 1,2),
  lu par Buddy via `AmeliorationBuddy.renfort()` (PV max, rythme), `force()` (dégâts), `vitesse(joueur, part)`.
  Durée des bonus (étape 271) : objet Sablier complice = `ObjetDureeBonusSorts.duree_en_plus(joueur, statut)` (static),
  passé en `duree_en_plus` de `Statuts.appliquer` par `LanceurSort._duree_en_plus_du_bonus()` (sorts sans élément) et
  `PouvoirsBuddy._lancer()` (tous les sorts de Buddy) ; pas pour les coéquipiers en coop.
- Allié Buddy (étape 220) : carte `AmeliorationBuddy` (`donnees/bonus/buddy.tres` : `modele`, `combo` =
  `donnees/allies/buddy/*.tres`, listes `*_par_niveau`, `paliers` de niveau neutre, `niveau_pour(joueur)`),
  `appliquer()` ajoute au joueur le nœud `Buddy` (`acteurs/allies/buddy.gd`, `CharacterBody3D` `top_level`,
  `Buddy.de(joueur)`, modèle sous `pivot` = sauts et taille, `recevoir_coup` / `subir_degats_statut` /
  `peut_etre_touche`, K.O. puis retour après `duree_retour`). Groupe des alliés `Ennemi.GROUPE_ALLIES` (&"allies") :
  l'ennemi vise le plus proche (`Ennemi._choisir_cible()`, toutes les 0,5 s ; `_est_visable()`), son
  `_toucher_les_cibles()` de base frappe aussi les alliés, et les projectiles visant le joueur touchent aussi
  les alliés (`Projectile._cibles_possibles()`). Victoire d'un allié = victoire du joueur
  (`Ennemi._joueur_vainqueur()`). Toute nouvelle façon pour un ennemi de frapper doit penser aux alliés.
  Carte « proposée d'office » (étape 241) : `Bonus.propose_d_office` (Buddy) : la 1re fois qu'elle peut sortir, le HUD la
  place parmi les 3 cartes (`Hud._placer_les_cartes_d_office()`, notée dans `cartes_d_office_vues` par `_afficher_choix`).
  Évolutions (étape 224) : `AmeliorationEvolutionBuddy` (`donnees/bonus/buddy_*.tres`, dans le catalogue pour le
  bac à sable mais `prerequis_remplis()` = faux : jamais tirées), `AmeliorationBuddy.evolutions` /
  `niveau_evolution` ; `Buddy._verifier_evolution()` → `Hud.offrir_cartes(offres, titre, sous_titre)` (file
  `cartes_en_attente`, `cartes_imposees` : ni or ni relance) ; `Buddy.evoluer(carte)` (modèle `_fiche_modele()`,
  `_coups_debloques()`), nœud `PouvoirsBuddy` (`acteurs/allies/pouvoirs_buddy.gd` : tournoiement en état
  `Buddy.Etat.POUVOIR`, soin, sorts en projectiles `source = buddy`, Fureur / Damoclès par coups portés) ;
  Buddy a un composant `Statuts` (`facteur_vitesse`, `_rythme()` = vitesse d'attaque, `facteur_degats()`).
  Modèles `donnees/modeles/buddy_{puissance,vigueur,agilite,concentration}.tres`.
  Part des caractéristiques du joueur (étape 231) : `AmeliorationBuddy.part_du_joueur` (0,1) / `part_du_joueur_evolue`
  (0,25) : `Buddy._vie_max_voulue()` (+ part de `points_de_vie.maximum`, suivie par `_suivre_la_vie_du_joueur()`),
  `facteur_degats()`, `_facteur_vitesse()`, `_rythme()` (Cadence), `_subir()` (protection).
  Étape 264 : paliers 7 / 14 / 28 ; PV seulement : `AmeliorationBuddy.part_de_vie(part, niveau)` (+
  `part_vie_en_plus_par_niveau` 0,1 par niveau au-dessus du 1er) ; carte « Soins partagés » =
  `AmeliorationSoinBuddy` (`donnees/bonus/soins_partages.tres`, crochet `quand_soigne` → `Buddy.soigner()`, 25 %).
  Étape 270 : carte « Complicité » = `AmeliorationForceBuddy` (`donnees/bonus/complicite.tres`, niveau neutre 25,
  static `facteur(joueur)` = 1 + 0,5 % × niveau neutre), lue par `Buddy.facteur_degats()` via `AmeliorationBuddy.force()`.
  Étape 277 : carte « Buddy Puissance 2 » = `AmeliorationRueeBuddy` (`donnees/bonus/buddy_puissance_2.tres`, après
  `buddy_puissance.tres` + niveau neutre 28 ; static `de(joueur)`, `facteur(joueur)` = × 2 dans `force()`) ; ruée =
  `RueeBuddy` (`acteurs/allies/ruee_buddy.gd`, RefCounted gardé par `PouvoirsBuddy.ruee` : `peut_foncer()`, `commencer()`
  → état POUVOIR, `avancer()` appelé par `PouvoirsBuddy.tournoyer()`, exceptions de collision, `annuler()` si l'état change).
  `AmeliorationBuddy.force()` (Complicité × Os du compagnon × Puissance 2) s'applique aussi au tournoiement et aux épées
  de Damoclès de Buddy (`PouvoirsBuddy`).
  Étape 265 : modèle de Buddy selon la tenue : `Tenue.modeles_buddy` (un par niveau de Buddy, vide = normal ; Ninja =
  3 grenouilles `donnees/modeles/grenouille_{verte,orange,rouge}.tres`, faites par `outils/modeles/construire_grenouilles.py`
  sur le squelette du chevalier) ; `TenueBuddy` (`acteurs/allies/tenue_buddy.gd`, static : `fiche(buddy)` passe avant
  l'évolution dans `Buddy._fiche_modele()`, `remplacer_modele(buddy)` dans `_changer_niveau()`). Étape 267 : changement de salle = `ArriveeBuddy`
  (`acteurs/allies/arrivee_buddy.gd`, static : `cacher(buddy)` dès que la salle change, puis attente tant que
  `Partie.changement_en_cours`, réapparition dans `_rejoindre()`). buddy.gd : 999 lignes (PLEIN).
  Étape 247 : évolué, `Buddy._taille()` = 1 (la fiche `buddy_*.tres` règle sa taille, ≈ 0,72 contre 0,82 pour le
  héros), `_grandir_depuis()`, `_s_adapter_a_sa_taille()` (barre, collision) ; prudence à vie basse = `PrudenceBuddy`
  (`acteurs/allies/prudence_buddy.gd` : `active`, `menace()`, `point_d_abri()`, `score_cible()`) ; joie de fin de
  salle = `FeteBuddy` (`fete_buddy.gd`), via `Buddy.feter()` appelé par `AmeliorationBuddy.quand_salle_terminee()`.
  `buddy.gd` approche 1000 lignes : mettre tout nouveau comportement dans un script à part comme ceux-là.
- Bonus généraux : `BonusGeneral extends Bonus` (`vie_max`, `degats`, `vitesse`, `recharge`, `protection`,
  `vitesse_combo`, `rapidite_charge`, `bonus_or`, `prises_max` : 0 = sans limite), carte « Général » de
  la montée de niveau ; `Bonus.est_cumulable()` (repris sans limite) ; côté joueur
  `facteur_degats` (dans `preparer_coup`), `bonus_vitesse`, `facteur_recharge` (spéciale et sort),
  `facteur_degats_subis`, `bonus_vitesse_combo`, `facteur_charge` (`CombatJoueur._duree_charge()`),
  `facteur_or` (pièces ramassées).
- Prérequis des bonus de niveau : groupe « Prérequis » de `Bonus` (`bonus_requis` + `prises_requises`,
  `element_des_bonus_requis` + `nombre_bonus_element_requis`), vérifié par `Bonus.prerequis_remplis()`
  dans `CatalogueBonus.disponibles_pour()` ; `Bonus.element_du_bonus()` (remplacée par `BonusElement`,
  `Amelioration`), `texte_prerequis()` (ligne « ✨ Débloqué par » des cartes). NIVEAU D'ÉLÉMENT =
  `Bonus.niveau_element(joueur, element)` (static : cartes de l'élément prises), demandé par
  `element_des_bonus_requis` + `nombre_bonus_element_requis`, affiché par `Inventaire`. Combo en 3 niveaux
  (eau, feu, foudre : `*_combo.tres`, `_2`, `_3`) : `BonusElement.seulement_dernier_coup`,
  `cumuls_en_plus_dernier_coup` → `Attaque.cumuls_par_element` (copié par `Attaque.copier()`).
  `Arme.elements_de_la_partie()` = éléments de TOUS les coups de la partie.
- Améliorations générales à effet (cochées `dans_general`, une fois) : `AmeliorationSecondSouffle`
  (signal `points_changes`, salle notée par `set_meta` sur le joueur ; groupe `Salle.GROUPE`),
  `AmeliorationStatutRoulade` (Élan : statut après la roulade), `AmeliorationRechargeVictoire`,
  `AmeliorationSoinFinSalle` (Combativité : crochet `Amelioration.quand_salle_terminee()`, appelé par
  `partie._quand_salle_terminee()` via le static `Amelioration.notifier_salle_terminee(joueur)`),
  `AmeliorationUtilisationSort` (Focus), objet `ObjetVieMax` (Larme d'ondine),
  `AmeliorationSoifDeSang` (coups de l'arme comptés par `set_meta` sur le joueur, soin tous les 3),
  `AmeliorationDamocles` (compte les coups de l'arme par ennemi via `set_meta`, pose `EpeeDamocles`,
  effet fait en code dans `acteurs/effets/epee_damocles.gd`, coup à partie -1 ; étape 273 : formes `static`
  `_formes` / `_materiaux` partagées par toutes les épées, 6 dessins par épée ; étape 276 : carte Épée de Damoclès 2 =
  `AmeliorationForceDamocles.facteur(joueur)` (static, +1 % par niveau neutre), lu par `EpeeDamocles.suspendre()`,
  donc aussi pour les épées de Buddy).
- Crochet `quand_cumuls_max(joueur, ennemi, statut)` (appelé par `Statuts.appliquer` quand un malus du
  joueur VIENT d'atteindre son maximum ; poser d'autres statuts via `call_deferred`) : `AmeliorationCombustion`,
  `AmeliorationReactionChaine`. Réaction : `ReactionElementaire.delai_par_ennemi` (Tempête de fuego 10 s, meta sur l'ennemi).
  Malus posé par une zone : `ZoneElement.pose_en_cours` (vrai pendant `_appliquer_aux_ennemis`, la Sangsue l'ignore).
  `AmeliorationStatutDeplacement.deplacements_par_statut_joueur` (Vent arrière : 5). `AmeliorationDegats.element_des_coups` (Fournaise : coups de feu, via `modifier_coup`) et `element_des_sorts` (Marée haute : coups des sorts d'eau, `Coup.par_sort`) ; la brûlure de
  `TornadeFeu` et de `AmeliorationCombustion` suit aussi `Joueur.multiplicateurs_statuts`. Chandelle :
  `Joueur.cumuls_max_en_plus` (+5). `Joueur.reductions_selon_statut` (tag -> part en moins, Eau lourde,
  `_reduction_contre()`), `Joueur.bonus_degats_par_cumul` (Statut -> bonus, Champ électrique, lu par
  `Ennemi._multiplicateur_degats_recus()`, qui compte aussi `Statuts.facteur_degats_recus()` =
  `Statut.degats_recus_en_plus`, ex. Fragilisé). Ennemi déplacé : `AmeliorationStatutDeplacement`
  (Vent arrière, Coupe-vent), `Ennemi.armer_collision()` (Collision, vérifiée après `move_and_slide`). Dessin d'explosion : `DisqueExplosion.afficher()`.
  Éclair : `TraitLumineux.eclair(parent, depart, arrivee, couleur)` (zigzag ; `tracer()` = trait simple).
  Étourdi : un ennemi résiste 10 s après (`Statut.resistance_apres`, `Statuts.resistances`, `_resiste()`) ;
  Sonné (`sonne.tres`, Œil du cyclone via `ObjetElementaire.statut_collision` → `Ennemi.armer_collision(..., statut)`)
  n'a pas de résistance. `Statuts.produit(&"facteur_...")` = produit d'un facteur des statuts (ex.
  `facteur_vitesse_roulade`, lu par `Roulade.duree_reelle()` ; `duree_en_cours`). `Sort.lancable_a_tout_moment`
  (Bourrasque : pendant roulade/attaque, sans `interrompre()`). Niveau d'élément : + objets de la famille.
  `Bonus.bonus_incompatibles` (écrit d'UN seul côté, vérifié dans les 2 sens ; Doux foyer ↔ Combustion).
  Combinaison élémentaire : `Element.composants` (+ `niveau_requis_composants`, `couleur_secondaire` ;
  éléments posés : `BonusElement._elements_poses()`), débloquée si `Bonus.combinaison_debloquee(joueur, element)` (static ; ne pas faire
  dépendre `element.gd` de `Bonus`/`Joueur`), cartes = `BonusElement` (filtrées par `est_disponible`) et
  `Amelioration` (`a_l_element_requis`), annoncée par `Hud._mettre_en_avant_les_combinaisons()` ; ex.
  `vents_ardents.tres` (Feu + Vent), `njord.tres` (Eau + Vent), `aquafulgur.tres` (Eau + Foudre). Réactions élémentaires : `ReactionElementaire` (`donnees/reactions/`,
  `element_declencheur` ; `preparer(joueur, duree, degats, statut, taille)` de l'effet, taille = cumuls /
  `cumuls_requis`), données par une carte `AmeliorationReaction`, essayées par
  `Ennemi._declencher_reactions()` avant les dégâts ; Tempête de fuego = `TornadeFeu` (`acteurs/effets/`,
  traînée si le joueur a `AmeliorationTraineeTornade`,
  groupe `TornadeFeu.GROUPE`, `pousser()` appelé par `combat_joueur._toucher_les_cibles()` et
  `lanceur_sort._frapper_zone()` : toute nouvelle façon de frapper une zone doit l'appeler aussi).
  Crochet `quand_joueur_touche(joueur, attaquant, degats)` (via `Objet.notifier_joueur_touche()`, appelé par
  `Joueur.recevoir_coup` si la source est un `Ennemi`) ; `AmeliorationStatutZone` (Doux foyer → Bouclier de feu),
  `AmeliorationRiposte` (Doux foyer 2). `AmeliorationStatutCoup` (statut sur l'ennemi/le joueur à chaque coup
  d'une partie portant un élément : Tourbillon de vent 2, Combo de vent 3 = 1 Vent arrière tous les
  `coups_par_statut_joueur` (6) coups ; `statut_ennemi_en_plus`, un statut qui
  immobilise épargne ceux qui ne sont pas `interrompu_par_les_coups`) ; `Statut.scene_pendant` (scène posée
  sur le porteur tant que le statut dure, `StatutActif.effet`) : Aspiration (`acteurs/effets/aspiration.gd`,
  attire ennemis, projectiles ennemis = `groupe_cibles == &"joueur"`, et `TornadeFeu`) ; `ObjetStatutCombo`
  (Siphon : statut au 3e coup du combo, `Coup.numero` commence à 1) ; `ObjetStatutTousLesCoups` (Lame ardente,
  étape 218 : statut sur le JOUEUR tous les N coups de l'arme qui touchent, compte en `set_meta` par objet) ; `Attaque.attraction_pendant_charge`
  (Tourbillon de vent, `CombatJoueur._attirer_pendant_charge()`). `Statut.facteur_degats_infliges` (coups du joueur, `preparer_coup`),
  `degats_recus_en_plus` compté aussi pour le joueur (coups reçus), `renvoi_degats_par_cumul` (Épines,
  `Joueur._renvoyer_degats()`). `objet.gd` est à 20 fonctions publiques : ajouter des fonctions `static`.
- Améliorations de niveau : `Amelioration extends Objet` (carte « Amélioration », `element_requis`,
  `a_l_element_requis()` ; `AmeliorationDegats.prises_max` = 3 prises, +20 % chacune, additionnés),
  dans `donnees/bonus/catalogue.tres` ; ex. `AmeliorationOrbeCoup`, `AmeliorationRoulade`. `Coup.partie`
  (rempli par `Joueur.preparer_coup`) dit de quelle partie du set vient un coup du joueur.
- Niveaux de sort : `Sort.niveau` / `niveau_suivant` (un fichier par niveau, ex. `boule_de_feu_2.tres`),
  `LanceurSort.sort_de_base`, `niveau_sort` (gardé au changement de sort), `ameliorer()`, `peut_ameliorer()` ;
  proposés par le HUD aux niveaux 10 et 20 (`ModeChoix.SORT`). Réglages des niveaux : `Attaque.projectiles_en_orbite`,
  `eclats_a_l_impact`/`attaque_eclats`, `scene_zone_impact` ; `echos`/`attaque_echo`. Inventaire du menu Pause : `interface/inventaire.gd`.
- Sorts À EFFET (étape 282) : `Sort.scene_effet` = une scène dont la racine hérite d'`EffetSort` (`acteurs/sorts/effet_sort.gd` :
  `lanceur`, `joueur`, `sort`, `direction`, `multiplicateur` remplis par `LanceurSort._poser_effet()`, crochets `commencer()`,
  `prend_le_bouton()` / `bouton_sort()`, `retient_la_recharge()` ; outils `ennemis_autour()`, `frapper_ennemi()` (coup de sort, objets
  compris), `lieu_des_effets()` ; groupe `pieges`) ; `LanceurSort.effet_en_cours`. Un fichier de scène par niveau
  (`acteurs/sorts/<sort>.tscn`, `_2`, `_3`). L'attaque du sort donne dégâts et éléments. Embrasement = `Embrasement`,
  Résurgence = `Resurgence` (étape 283 : orbes = `Sort.scene_orbe`), Paratonnerre = `Paratonnerre` (étape 284 : groupe
  `FrappeAuSol.GROUPE_FRAPPABLES`, `frapper(attaque)` = coup d'arme reçu ; d'où le nom `frapper_ennemi()` de l'outil).
  Héros PILOTÉ (étape 285) : `Joueur.pilote` (un `EffetSort`, posé par `piloter_le_heros()`, rendu par `lacher_le_heros()`
  et `EffetSort._exit_tree()`) : plus de marche ni de gravité ni de `move_and_slide` (l'effet place le héros), `peut_agir()`,
  `peut_etre_touche()`, `recevoir_coup`, `subir_degats_statut` et `Roulade.peut_rouler()` le refusent ; modèle soulevé de
  `EffetSort.hauteur_du_heros()`. Envol = `Envol` (saut vers le sol navigable le plus proche du point visé).
  Ruée d'orage = `RueeOrage` (étape 286 : ruée pilotée, arrêtée avant un mur par un rayon qui ne garde que
  `Projectile.est_un_obstacle()`, exceptions de collision avec le groupe `ennemis` comme la Traversée, `statut_traversee`).
  Boule de feu niv. 3 (étape 287) = `VolDeFeu` (`vol_de_feu.tscn`, `scene_effet` de `boule_de_feu_3.tres`) : vol 5 s, curseur
  bougé par `Joueur.direction_commandes()`, `prend_le_bouton()` → tirs du ciel (`Projectile.traverse_les_murs`,
  `portee_imposee`, `explose_en_fin_de_course` ; éclats toujours à plat) ; `EffetSort.bouton_pris(lanceur)` (static) :
  le bouton du sort (tactile, `IconeSort`) ne montre pas la recharge pendant le vol.
  Étape 290 : `Sort.utilisations_dans_l_effet` (Boule de feu niv. 3) : `LanceurSort.charges_max()` ignore
  `utilisations_en_plus`, que `VolDeFeu.commencer()` change en tirs (+1) et en secondes de vol (+1) ; la caméra suit le
  curseur : `CameraSuiveuse.point_suivi` / `CameraSuiveuse.suivre_un_point(noeud, point)` (static ; null = retour au héros).
  Étape 291 : crochet `EffetSort.attente_du_bouton()` (Vector2 : secondes restantes, durée ; échange d'Âme sœur) →
  `LanceurSort.attente_affichee()` (part sombre, secondes) et `bouton_pret()`, lus par `IconeSort` et `CommandesTactiles`.
  `Projectile.taille_impact` (-1 = normale) : taille de l'effet d'impact d'un tir sans explosion.
  Rouquine (feu, étape 288) = `Rouquine` (fée = formes d'`ajouter_forme`, suit le héros ; tirs = `boule_de_feu.tscn` × 0,3,
  `attaque_champ` (Sonné + `cumuls_en_plus`), `attaque_colonne` ; invocation : × `ObjetRenfortInvocations.facteur`) ;
  disparaît au signal `Joueur.coup_recu(coup)` (émis par `recevoir_coup` quand un coup est vraiment encaissé).
  Étape 294 : RELANCE de la Rouquine (`prend_le_bouton()` tant qu'elle est là et qu'il reste une utilisation ;
  `LanceurSort.depenser_une_utilisation()` = charges, signal `sort_lance`, éclat, recharge) : soin 10 %, +8 s,
  `vitesse` +15 % (`_rythme()` = renfort × vitesse, compte à rebours `avant_champ` / `avant_colonnes`), `niveau_fee` +1
  (4 au plus) → `PouvoirsRouquine` (`acteurs/sorts/pouvoirs_rouquine.gd`, RefCounted : éclairs niv. 2, 10 gouttes
  `goutte_rouquine.tres` niv. 3, Métamorphose niv. 4). Statut `metamorphose.tres` (immobilise, dégâts reçus × 2,
  `scene_pendant` = `Metamorphose`, `acteurs/effets/metamorphose.gd` : cache corps et modèle, grenouille qui saute ;
  `Metamorphose.peut_transformer(ennemi)` (static) : pas les boss ni les morceaux de boss).
  Âme sœur (neutre, étape 289) = `InvocationAmeSoeur` (sort à effet qui quitte le groupe `pieges` : reste jusqu'à la mort
  de l'alliée ; réglages lus par elle : `combo`, `coups_debloques`, `statut_bouclier`, `attaque_meteorite` ; montée de
  niveau en cours de route = `_prendre_le_nouveau_niveau()` ; bouton = échange de places + explosion de `sort.attaque`)
  → alliée `AmeSoeur` (`acteurs/allies/ame_soeur.gd`, CharacterBody3D `top_level` enfant du joueur, groupe des alliés,
  50 % des PV max du héros, rythme = `Joueur.facteur_vitesse_attaque`, × `ObjetRenfortInvocations.facteur`) ;
  `BouclierAme.absorber(porteur, statuts)` (static, statut `bouclier_ame.tres`, appelé au début de `Joueur.recevoir_coup`
  et d'`AmeSoeur.recevoir_coup`) ; `MeteoriteAme.lancer(...)`. Étape 292 : `EsquiveAme` (`acteurs/allies/esquive_ame.gd`,
  static : `sens_d_esquive(ame)` = tirs ennemis, `FrappeAuSol` du groupe `Ennemi.GROUPE_EFFETS`, coups qui se préparent ;
  `ennemi_trop_pres()`, `point_de_recul()`) → `AmeSoeur._esquiver()` / `_se_teleporter(sens)` (5 m, toutes les 6 s).
  Étape 293 (niv. 3) : 2 Sanctuaires `SanctuaireAme` (`acteurs/allies/sanctuaire_ame.gd`, groupe `SanctuaireAme.GROUPE` +
  `pieges`, `poser_les_deux(joueur, place_ame, rayon, duree)`) ; `SanctuaireAme.protege(corps)` (static) au début de
  `recevoir_coup` / `subir_degats_statut` du Joueur, de Buddy et d'AmeSoeur : tout nouvel allié qui a des PV doit
  l'appeler aussi. Réglages `InvocationAmeSoeur.rayon_sanctuaires` / `duree_sanctuaires` (0 = aucun) / `recharge_sanctuaires`. `Ennemi._joueur_vainqueur()` lit `dernier_attaquant.joueur`
  (tout allié qui frappe doit avoir une variable `joueur`).
  Outils d'`EffetSort` : `au_sol(point)` (carte de
  navigation), `ajouter_forme(forme, couleur)` (forme simple unshaded, recopiée en coop par les reflets).
  Nouveau sort : l'ajouter à `donnees/sorts/catalogue.tres`, + une carte `BonusSort` (`donnees/bonus/sort_<sort>.tres`)
  dans `donnees/bonus/catalogue_sorts.tres` (pupitre), + un `Deblocage` et son exploit.
- Typhon mystique (Njord) : `AmeliorationTyphon` (réglages ; `appliquer()` ajoute au joueur le nœud
  `TyphonMystique`, `acteurs/effets/typhon_mystique.gd`, `TyphonMystique.de(noeud)` ; Typhon 2 et 3 = même classe,
  la dernière carte prise règle : `acceleration_par_statut`, `taille_orbes` lu par `OrbeEau._ready()`, `orbes_max` (9, 18,
  0 = sans limite ; les plus proches d'abord)), branché sur les signaux `LanceurSort.sort_lance`
  (tout sort lancé) et `Statuts.statut_applique` (Vent arrière reçu = +1 s). Orbe capturée :
  `OrbeEau.capturer()` / `liberer()` / `capturee` (ni usure, ni soin, ni coup, ni `exploser`).
  Dessin (étapes 535 et 536) : `EauTyphon` (`acteurs/effets/eau_typhon.gd`, `TyphonMystique.eau`, un seul dessin, aucune règle) = ruban
  (`ruban_typhon.gdshader`) ou dragon si `AmeliorationTyphon.dragon` (`dragon_typhon.gdshader` : la forme droite est enroulée par le shader ;
  `recouvre(i)` = l'orbe est dans son corps, sa `forme` est cachée, rendue par `OrbeEau.liberer()`). Formes `modeles/effets/typhon_eau.glb`, écrites
  par `outils/modeles/construire_typhon.py` (UV2 = ancre et souplesse : importer sans LOD ni compression). Coop : recréé par `RefletsReseau`
  (`etat()` / `suivre_a_distance()`). Essai en vrai : `-- --photos --reglages --typhon` (`EssaiTyphon`).
- Éclair (30 dégâts + 1 charge de foudre, `donnees/attaques/eclair.tres` ; celui des SORTS, étape 501 : `eclair_sort.tres`, 60) : `Eclair.frapper(joueur, cible,
  attaque, depart)`, `Eclair.depuis_le_ciel()` (`acteurs/effets/eclair.gd`). `Element.cartes_seules` (Aquafulgur, Njord) :
  à la montée de niveau, pas de cartes sans élément pour compléter (`Hud._bonus_de_l_element`).
  `ObjetStatutPose` (quand le joueur pose un statut, ex. Étourdi : statut sur le joueur et/ou éclair,
  via `call_deferred`) : Boucle d'Enel, Mjölnir.
- Kirin (refait à l'étape 216) : `AmeliorationKirin` (réglages seuls ; Kirin 2 = même classe aux réglages plus
  forts : la DERNIÈRE carte prise règle le nuage), `appliquer()` ajoute au joueur le nœud `NuageKirin`
  (`acteurs/effets/nuage_kirin.gd`, `top_level`, `NuageKirin.de(joueur)`, états PRET / FORMATION / DISSIPATION /
  ATTENTE + PLUIE (étape 255) ; étape 236 : transparent sans contour, `DECALAGE_PORTRAIT` si `Ecran.portrait`).
  Étape 255 : FORMATION = un éclair (`attaque_eclair`, `Eclair.frapper`) toutes les `orbes_par_eclair` orbes, sans pluie ;
  plein (`orbes_max`) → PLUIE pendant `duree_pluie` s : soin `soin_pluie` toutes les `intervalle_pluie` s et foudroiement
  toutes les `intervalle_foudroiements` s. Une `OrbeEau` demande `accueillir_orbe()` dans son `_ready()` (place gardée : `orbes_en_vol`), vole
  (`OrbeEau.nuage` non nul), puis `recevoir_orbe()` (ou `orbe_perdue()` si elle disparaît en route) ; une orbe
  en vol n'est ni ramassée, ni capturée (Typhon), ni explosée. Foudroiement : `donnees/attaques/foudroiement.tres`
  (dégâts remplacés par `degats_foudroiement`), sur l'ennemi qui a le plus de voisins dans `rayon_foudroiement`.
- Supersub (Vent + Foudre) : `AmeliorationSupersub` (réglages + crochets `quand_statut_pose` / `quand_coup_porte`,
  `appliquer()` ajoute au joueur le nœud `EtatSupersub`, `acteurs/effets/etat_supersub.gd`, `EtatSupersub.de(joueur)`) ;
  cumuls = statut `supersub.tres` sur le joueur ; lames = `lame_eclair.tres` / `lame_vent.tres` (coups à partie -1).
- Plasma (Feu + Foudre, étape 223) : `AmeliorationBlaster` (réglages + crochet `quand_statut_pose`),
  `appliquer()` met `element_retire` (feu) dans `Joueur.elements_retires_de_l_arme` (retirés des coups de
  partie >= 0 par `preparer_coup`, et des zones de `CombatJoueur._laisser_zones`) et ajoute le nœud
  `EtatPlasma` (`acteurs/effets/etat_plasma.gd`, `EtatPlasma.de(joueur)`) ; charges = statut `charge_plasma.tres`,
  état = statut `plasma.tres` (aura `aura_plasma.tscn`) ; signal `CombatJoueur.frappe_lancee(attaque, partie,
  numero)` (début de la phase active) → rayon `RayonPlasma.creer()` (`acteurs/effets/rayon_plasma.gd`, en code),
  coups de `rayon_plasma.tres` (partie -1, × `facteur_degats_boss` sur un `Boss`), traînée `zone_feu_rayon.tscn`
  = UNE `ZoneTrainee` par rayon (`acteurs/effets/zone_trainee.gd`, `extends ZoneElement` : `largeur`, `troncons`
  de sol navigable, `contient()` refait ; étape 227 : 20 zones rondes par rayon ralentissaient) ;
  `EtatPlasma.gagner_charge(nombre)` (`charges_si_boss` = 2). Beaucoup de zones qui durent = lent : préférer une seule.
- Dégâts selon le niveau neutre (étape 269) : `ObjetDegatsNiveauNeutre` (Talisman étoilé, `part_par_niveau` 0,01 ×
  `Bonus.niveau_neutre(joueur)`, dans `modifier_coup`).
- Dégâts contre un statut : `ObjetDegatsContreStatut` (Coup de grâce, × 2 sur les étourdis) →
  `Joueur.multiplicateurs_contre_statut` (tag -> facteur), lu par `Ennemi._multiplicateur_degats_recus()`.
  Micro-pause plus douce pour une attaque : `Attaque.facteur_ressenti` (Éclair 0,6), lu par `Ressenti`.
- Pas de l'éclair : `AmeliorationRoulade.attaque_charge` (`charge_eclair.tres`, 15 dégâts) ; carte de renfort
  `AmeliorationRouladeRenfort` (`renforce` = la carte renforcée : cibles, dégâts, portée, `comme_projectile`),
  lue dans `joueur.objets` à chaque roulade (Pas de l'éclair 2).
- Sort à plusieurs utilisations : `Sort.utilisations` (`LanceurSort.charges` / `charges_max()`) ; objets :
  `LanceurSort.ajouter_utilisations()` (seulement si `Sort.est_offensif()`, ex. `ObjetUtilisationSort`).
- Vitesse d'attaque du joueur : lire la propriété `Joueur.facteur_vitesse_attaque` (statuts × objet
  Transformateur `ObjetVitesseAttaque`, `Joueur.part_vitesse_en_vitesse_attaque` × vitesse de déplacement).
- Sort d'amélioration : `Sort.statut_lanceur` (attaque vide), posé sur le joueur. `Statut.facteur_vitesse`
  peut dépasser 1 ; `Statut.facteur_vitesse_attaque` accélère les phases des coups du joueur.
  Roulade : `cout` × `facteur_cout` = son énergie (étape 594, objet `ObjetCoutRoulade`), `avancee()` (0 à 1),
  `facteur_invulnerabilite` (objet `ObjetInvulnerabiliteRoulade`, Voile du zéphyr ; au-delà de la roulade,
  `invulnerabilite_apres`) ; vraie roulade du
  modèle si `Roulade.roulade_complete` (`BonusGeneral.roulade_complete`, Souplesse) : `ModeleAnime.pivoter_en_avant(angle,
  hauteur)` (tourne le .glb autour d'un point, `TAU` = un tour ; 0 = remis droit), appelé par `Joueur._animer_modele()`.
- Objets : crochet `quand_ennemi_deplace(joueur, ennemi)` (via `Objet.notifier_ennemi_deplace()`, appelé par
  `Ennemi.recevoir_coup` si le coup déplace, et par `Ennemi.repousser(vitesse, source)`) ; `quand_soigne`.
  Statuts : `Statut.element_des_coups` (Surcharge → foudre, lu par `Joueur.preparer_coup`),
  `Statut.degats_selon_vitesse` (Surcharge : 10 % de `Joueur._facteur_vitesse_deplacement()` en dégâts),
  `perte_cumul_intervalle` (Fureur), `Joueur.facteur_degats_indirects` (sorts, partie -1, dégâts dans le temps).
  Zone des coups (étape 209) : `Statut.facteur_zone_coups` (Surcharge 2, lu par `CombatJoueur._echelle_zone()`
  = `statuts.produit`) → `Attaque.trouver_cibles(..., echelle)` / `annuler_projectiles(..., echelle)` (portée et
  largeur × echelle), `VisuelArc.montrer(..., echelle)` (scale X/Z), `projectile.scale` dans `_preparer_projectile`,
  lame (`pivot_epee.scale`) ; `Statut.eclairs_zone_coups` → `VisuelArc.electrifier(couleur)` (avant `montrer`,
  `Color.TRANSPARENT` = rien ; petits éclairs `TraitLumineux.petit_eclair()`, dans `current_scene`).
- Objets : crochets `quand_coup_porte(joueur, ennemi, coup)` (après un coup du joueur sur un ennemi vivant)
  et `quand_statut_pose(joueur, ennemi, statut)` (appelé par `Statuts.appliquer`), `quand_statut_agit(joueur,
  ennemi, statut, degats)` (chaque dégât d'un malus du joueur, via `Objet.notifier_statut_agit()`) ;
  `quand_ennemi_vaincu` est appelé AVANT que les statuts de l'ennemi soient effacés. Outil
  `Objet.ennemi_le_plus_proche()`. Zones au sol : `ZoneElement` (groupe `ZoneElement.GROUPE`, `contient()`,
  `joueur_dans_zone()`), crochet `quand_dans_une_zone(joueur, element)` ; `Element.scene_zone` +
  `Attaque.laisse_zone_element` (Tourbillon de feu). Crochet `quand_attaque_lancee(joueur, par_sort) -> float` (multiplicateur de dégâts
  de toute l'attaque ou du sort qui part, via `Objet.multiplicateur_attaque_lancee()`, transmis aux
  projectiles par `Projectile.multiplicateur_degats` ; ex. `ObjetForce`). `Coup.par_projectile` : le coup vient d'un projectile (partie -1 =
  sort ou élément, sinon arme ; ex. `ObjetDegatsProjectiles`). `Coup.par_sort` (sort du joueur),
  `Coup.statuts_avant` (tags des statuts de l'ennemi avant le coup) ; `Statuts.lancer_eclats()` fait
  jaillir des projectiles d'un statut (ex. `ObjetEclatsSurCoup`). Portée d'une partie du set :
  `AmeliorationPortee` (+ `multiplicateur_autres_attaques` = le combo : Allonge 1,3). Mini-boss : `Boss` (colère à 50 % = seconde phase, `nom_annonce`, `lueur_colere` ; onde de choc =
  `scene_posee` `OndeDeChoc`, invocations dans le groupe `invocations`, `invocation_des_le_debut` ; course du loup
  `attaque_course` (cercle autour du centre de la salle) enchaînée avec `attaque_ruee` (bond en ligne
  droite, via `_changer_etat`)). Loup-garou =
  `loup_garou.tscn` (scène héritée de `boss.tscn`) ; `Boss.statut_fureur` (1 cumul par invocation vaincue,
  `donnees/statuts/fureur.tres`, `Statut.vitesse_par_cumul`) ; les phases d'attaque des ennemis suivent
  `Statuts.facteur_vitesse_attaque()` (`Ennemi._rythme_attaque()`). Vampire = `vampire.gd extends Boss` (nuée : `attaque_nuee`
  enchaînée avec `attaque_frappe` via `_changer_etat`). Un boss tire des projectiles en éventail si son
  attaque a `scene_projectile` ; `Attaque.vol_de_vie` + `Ennemi.voler_vie()` (aussi par les projectiles). Zone en rectangle : `Attaque.largeur_rectangle`. `Hud.annoncer(texte)` pour un message.
  Boss des Ruines = `acteurs/ennemis/boss_ruines.tscn` (héritée de `boss.tscn`, qui sert de BASE à 8 autres boss :
  ne rien ajouter à `boss.tscn` qui ne vaille que pour lui) ; Tourbillon de hache (étape 241) : `Boss.attaque_tourbillon`
  (phase active = toupie qui avance, `_guider_le_tourbillon()` vide `cibles_touchees` toutes les `intervalle_tourbillon` ;
  récupération = tournis, `_a_le_tournis()` → × `facteur_degats_tournis` ; visuel dans `_montrer_le_tourbillon()`, joué
  aussi par les miroirs ; pas accéléré par la colère : une copie n'a pas de chemin de fichier, la coop la reconnaît par lui).
- Fluidité (étape 210) : autoload `GardeMateriaux` (`systemes/visuel/garde_materiaux.gd`) garde une copie de
  chaque sorte de matériau 3D (signal `node_added`) pour que Godot ne jette pas son shader (sinon il le
  recompile, à-coup sur WebGL). Un matériau posé PLUS TARD sur un objet (overlay de flash, voile...) :
  appeler `GardeMateriaux.garder(materiau)` à sa création. Étape 211 : recettes notées dans un fichier
  (étape 556 : `user://materiaux_par_lieu.json`, PAR MONDE, vidé à chaque mise à jour du jeu ; `changer_de_lieu(nom)`
  lâche les matériaux de l'ancien lieu, appelé par la partie et par `Jeu`) ;
  `GardeMateriaux.prechauffer(camera, modeles, sources)` (await) dessine
  chaque sorte pas encore dessinée devant la caméra (groupe avec/sans lampe, forme simple et/ou MultiMesh selon `Usage`),
  `garder_depuis(sources)` lit les ressources et scènes citées (SceneState, sans instancier).
  `partie._entrer_dans_monde()` (écran « Chargement… ») et `_changer_de_salle()` (fondu) passent par le
  `Rideau` (`interface/rideau.gd`, CanvasLayer 90 fait en code) et `_finir_le_changement()` ;
  `Salle.en_attente` retient les vagues ; `changement_en_cours` évite de partir deux fois.
- Numérotation : les étapes faites dans la copie de Nicolas (fork Niicis/Hyper, coop...) sont numérotées à
  partir de 301, pour ne pas croiser celles de Noé.
  Les étapes de Noé reprennent donc à **401** après la 300 (étape 401 = lot du 18/12/2026) : ne jamais réutiliser
  un numéro de 301 à 400 dans cette copie.
- Coop en ligne (étape 302, décisions dans DESIGN.md) : autoload `Reseau` (`systemes/reseau/reseau.gd`) :
  le PC B lance le jeu sans écran avec `-- --serveur` (WebSocket, port `Reseau.PORT` 8910, derrière un
  Cloudflare Tunnel https) ; les clients `Reseau.rejoindre(adresse, pseudo)` (wss ; adresse vide = lue dans `Reseau._adresse_du_serveur()`,
  fichier `relais.txt` de la branche `relais` du fork Niicis/Hyper, publié par le PC B ; pseudo dans `user://coop.cfg`), section
  « Coop (essai) » de Pause > Options (`interface/panneau_coop.gd`). Messages = `@rpc` de l'autoload (le
  serveur les renvoie aux autres) ; héros distants = `Coequipier` (`acteurs/joueur/coequipier.gd`), montrés si même `Reseau._lieu()` (hub ou
  salle). Étape 303 : hôte = 1er connecté (`Reseau.est_hote()`) ; `Jeu.commencer_partie()` passe par
  `Reseau.demander_depart()` (graine → `Reseau.graine`, lue par `Partie._ready()` pour `hasard`), portes par
  `Reseau.demander_porte(chemin_type)` → `Partie.suivre_porte(chemin_type, graine)` chez tous (vide = monde
  suivant). Tout tirage de salle doit passer par `Partie.hasard` pour rester le même chez tous.
  Étape 304 : en coop, seul le SERVEUR fait apparaître les ennemis (`Salle._physics_process` s'arrête si
  `Reseau.ennemis_du_serveur()`) ; son héros est retiré du groupe `joueur` et désactivé ; il vise des
  doublures `JoueurDistant` (`acteurs/joueur/joueur_distant.gd`, groupe `joueur`, placées par les positions
  reçues) ; `Reseau._serveur_envoyer_ennemis()` envoie 15×/s [id, scène, position, angle, vitesse, part de vie]
  → miroirs (étape 308, voir plus bas) ; fin de salle :
  `Reseau.serveur_salle_terminee()` → `Salle.terminer_a_distance()`. M le Maudit coupé en coop
  (`Reseau.en_coop()`).
  Étape 306 : `JoueurDistant.recevoir_coup` / `subir_degats_statut` → `Reseau.serveur_blesser*` → le téléphone
  applique au vrai `Joueur` ; positions envoyées avec `peut_etre_touche()` et `est_mort` (à terre) ; HUD :
  `_quand_joueur_meurt` ne montre l'écran de mort en coop que si `Reseau.partie_perdue` ; relève dans
  `Reseau._relever_les_allies` (DISTANCE/DUREE_RELEVE) → `_etre_releve` ; `Ennemi._mourir` appelle
  `Reseau.serveur_ennemi_vaincu` (xp/or/Essence à tous) ; `Reseau.serveur_renforcer_salle` (difficulté : `VIE_PAR_JOUEUR_EN_PLUS` = 1,0, × 2 à deux) ;
  tirs = `ProjectileDistant`.
  Étape 307 : pause partagée (positions envoyées avec `get_tree().paused` ; le serveur se met en pause si un
  joueur l'est, `Reseau.joueurs_en_pause`) ; effets posés par les ennemis (`OndeDeChoc`, `ZoneMaudite`,
  `CercleApparition` hors ennemi) repérés par `node_added` sur le serveur → `_effet_pose` les recrée sur les
  téléphones avec `_attaque_renforcee()` (l'onde du serveur ne touche personne) : tout NOUVEL effet d'ennemi
  qui touche le joueur doit être ajouté là ; M le Maudit : `Partie.recompenser_maudit(lieu)` (serveur →
  `Reseau.serveur_maudit_vaincu`).
  Étape 308 : MIROIRS. Sur un téléphone, chaque ennemi du serveur est un VRAI `Ennemi` de la même scène avec
  `Ennemi.miroir` = vrai (`Reseau.miroirs`, `_creer_miroir`, `_mettre_a_jour_miroir` : position, vitesse, vie,
  état et attaque en cours) : `_physics_process` → `_suivre_le_serveur()` (pas d'IA) ; ses dégâts passent par
  `PointsDeVie.relais` → `Reseau.envoyer_degats` (déjà multipliés par les bonus du joueur ; le serveur les
  retire tels quels) ; un statut qui change le comportement (immobilise, facteur_vitesse,
  facteur_vitesse_attaque) → `Reseau.envoyer_statut` (fin de `Statuts.appliquer`) ; `_changer_etat(ETOURDI)`
  → `envoyer_etourdissement` ; reculs et poussées → `envoyer_recul`. Sur le serveur, les malus ne font pas de
  dégâts (`Statuts._infliger_degats` : les téléphones les comptent). Vaincu : `_ennemi_vaincu` (xp/or à tous,
  `notifier_ennemi_vaincu` chez celui qui l'a vaincu, puis `mort` du miroir ; `Ennemi._mourir` ne donne pas
  de récompense à un miroir). Ainsi les bonus du joueur marchent comme en solo.
  Étape 309 : collisions (Vent arrière, Œil du cyclone) : `Ennemi.armer_collision` sur un miroir →
  `Reseau.envoyer_collision` ; le vrai ennemi du serveur surveille le choc et `serveur_signaler_collision`
  prévient le téléphone, qui joue `Ennemi._subir_collision()` sur son miroir. Aspiration et attraction passent
  par `recul` (envoyé au serveur).
  Étape 310 : version vérifiée à la connexion par `SceneMultiplayer.auth_callback` (`Reseau._verifier_version`,
  `_version()` = `VERSION_COOP` + empreinte de la liste des @rpc : deux versions différentes décaleraient les
  messages) ; un joueur en pause fige les AUTRES téléphones (`_pause_equipe`, `pause_imposee`, message
  « En pause : ... » ; la pause envoyée au serveur exclut la pause imposée) ; `Ennemi._choisir_cible()` prend le
  joueur le plus PROCHE du groupe `joueur` ; gestes des coéquipiers : `_action` (attaque = numéro du geste +
  durée, les attaques du héros étant des copies sans fichier ; roulade ; sort) et `_apparence` (fiche du modèle,
  arme) → `Coequipier.jouer()` / `habiller()`.
  Étape 312 : tirs des alliés (`_tirs_allies`, images `ProjectileDistant`) et effets ponctuels (`_effet_allie`,
  repérés par `node_added`, copie marquée `copie`) ; `Reseau._lieu()` contient le PLAN de la salle
  (« partie:monde:salle:plan ») : un plan différent du serveur → ligne « SERVEUR DÉSYNCHRO » dans son journal
  (`journalctl --user -u hyper-relais`) et message sur le téléphone.
  Étape 313 : souffle de la Bourrasque (`_souffle_allie`) et auras des statuts `scene_pendant` des alliés
  (`_auras` → `Coequipier.montrer_auras`, force d'Aspiration mise à 0 sur la copie) ; filet de sécurité du
  serveur `_serveur_surveiller_le_sol()` (ennemi hors des boîtes `Sol` depuis 2 s → ramené au point
  d'apparition le plus proche, ligne « SERVEUR HORS DU SOL » dans le journal). ESSAIS : `-- --serveur --port 8911`
  (et `Reseau.rejoindre("localhost:8911", ...)`) pour ne pas prendre le port du vrai serveur (8910).
  Étape 314 : les doublures (`JoueurDistant`) sont dans le groupe `joueur` sur le serveur : tout ce qui réagit
  à un corps du groupe `joueur` doit les ignorer (`Portail` le fait ; fontaines et interactifs testent
  `is Joueur`), sinon le serveur agit de lui-même (il changeait de salle tout seul).
  Étape 315 : effets du Volcan : `FrappeAuSol` (et `MeteoreVolcan`, `ExplosionCalcinee`) recopiés SANS attaque sur
  les téléphones (le serveur calcule les coups sur les doublures) ; `FissureLave` recopiée avec son élément (le
  téléphone pose les Brûlures sur son héros) ; un miroir de `SqueletteCalcine` n'explose pas (`miroir`).
  Étape 316 : statuts des ennemis COMMUNS : `Statuts.appliquer` sur un miroir envoie TOUT statut au serveur
  (`Reseau.envoyer_statut`, avec la durée et la force `facteur_source` du joueur) ; le serveur additionne, compte
  les dégâts des malus (`Statuts._degats_en_coop`) et n'éclate pas (le téléphone qui pose le dernier cumul le
  fait) ; l'état des statuts part avec l'état des ennemis → `Statuts.synchroniser()` sur chaque miroir.
  Étape 317 : un `_physics_process` d'ennemi qui ajoute du comportement (boss, Maudit, Vampire, Roi) commence par
  `if miroir: super(delta); return` (à faire pour TOUT nouvel ennemi qui en a un) ; bouclier du Roi envoyé avec
  l'état des ennemis (`bouclier_actif`) ; `MareeLave` (copie sans dégâts : Brûlures seulement) et `GeyserFeu`
  recopiés.
  Étape 318 : `Ennemi._au_sol_le_plus_proche(point)` (carte de navigation) pour poser une créature invoquée
  (Nécromancien, boss) : sans lui, elle pouvait naître dans un mur et tomber (salle bloquée, même en solo) ;
  `Reseau.partager_experience(montant)` pour toute expérience gagnée par un seul joueur (lot de la loterie).
  Étape 319 : `Reseau.choix_sans_pause()` (coop + salle finie) : `Hud._afficher_choix` et `BoiteDialogue.montrer`
  ne mettent alors pas en pause ; `Reseau._appliquer_attente()` immobilise le héros (process DISABLED) pendant
  un tel choix et éteint les `Portail` de la salle tant que le serveur signale des joueurs occupés
  (`_suis_occupe()` : menu ouvert ou coffre du groupe `coffres` pas `ouvert` ; envoyé avec la position ;
  `_attente_portails`). À terre, `Hud._quand_niveau_gagne` garde le niveau (`niveaux_en_attente`), proposé par
  `Reseau._etre_releve`.
  Étape 320 : DEUX serveurs sur le PC B : OFFICIEL (version de Noé, copie `~/projects/Hyper-officiel`, port 8912,
  mis à jour tout seul par le service `hyper-maj-officiel` quand `main` de Noé change et que personne ne joue) et
  ESSAI (copie de Nicolas, `~/projects/Hyper-serveur`, port 8910). Le site niicis.github.io lit l'adresse
  `relais.txt`, tous les autres `officiel.txt` (branche `relais` du fork, `Reseau._adresse_du_serveur()`). Version
  vérifiée = numéro de la DERNIÈRE MiseAJour + liste des @rpc : tout changement du jeu doit ajouter une MiseAJour
  (règle déjà en place), sinon un serveur pas à jour serait accepté.
  Étape 321 : connexion perdue en pleine partie → `Reseau._continuer_seul()` : miroirs → vrais ennemis
  (`miroir` = faux, `relais` vidé, `_changer_etat(POURSUITE)`), vagues marquées faites s'il en reste, Maudit
  rebranché sur `Partie._quand_maudit_vaincu`, boss `fin_de_salle_a_sa_mort`, pause coop levée ; à terre = fin.
  Étape 322 : Buddy (`_etat_buddy` → copie `Coequipier` ; doublure `JoueurDistant` avec `est_buddy`, groupe
  `allies`, coups → `_buddy_blesse`) ; orbes partagées (`_envoyer_orbes` / `OrbeDistante` (acteurs/effets) /
  `_serveur_ramasser_orbe` : premier arrivé, `_orbe_prise` soigne le preneur) ; REFLETS (`systemes/reseau/reflets.gd`,
  nœud `/root/Reseau/Reflets`) : effets durables d'un joueur décrits (maillages simples + couleurs) puis
  positionnés 15×/s chez les autres, sans effet de jeu (liste dans `RefletsReseau._est_un_effet` : tout nouvel
  effet visuel d'un joueur doit y être ajouté) ; éclairs `TraitLumineux.*` partagés (`partager_trait`) ;
  `Attaque.annuler_projectiles` envoie sa zone au serveur (`_serveur_dissiper`) ; l'Aspiration du joueur est
  recopiée sur sa doublure (force 0) pour avaler les vrais tirs ; sorts `aux_allies` → `_sort_allie`.
  Étape 323 : `Reseau` découpé en 4 ÉTAGES qui héritent les uns des autres (un seul nœud : @rpc et appels
  `Reseau.…` inchangés) : `ReseauBase` (`reseau_base.gd` : constantes, variables, petites questions `en_coop()`...)
  → `ReseauEnnemis` (`reseau_ennemis.gd` : doublures, état des ennemis, miroirs, effets des ennemis, coups reçus,
  pause) → `ReseauAllies` (`reseau_allies.gd` : gestes, tirs, effets, Buddy, orbes, sorts des alliés) → `reseau.gd`
  (connexion, version, hôte, positions, relève, continuer seul). Un étage n'appelle QUE des fonctions de son étage
  ou d'en dessous (sinon Godot refuse de compiler : « Could not resolve class ReseauAllies ») ; chaque fichier
  reste sous 1000 lignes et 20 fonctions publiques.
  Étape 324 : Parieur (`class_name Parieur`, groupe `parieurs`) en coop = un pari pour l'équipe : `_parler()` demande
  d'abord `Reseau.reserver_parieur(true)` (serveur : `parieur_pris` par lieu) → `Parieur.quand_reserve()` chez tous ;
  résultats partagés par `Reseau.partager_parieur(sorte, nombre, annonce, fin)` → `Parieur.appliquer_resultat()`
  chez les autres ; « combat » : le SERVEUR fait surgir les mini-boss (`Parieur.faire_surgir(nombre, depart)`) et
  dit quand ils sont vaincus (`_parieur_combat_fini` → `Parieur.combat_fini()`). Trésors donnés à chaque joueur.
  `BoiteDialogue` est un `CanvasLayer` (pas un `CanvasItem`) : tester `(boite as CanvasLayer).visible`.
- Étape 248 (lot du 09/12/2026) :
  Cérémonie des meilleurs (coop) : `BilanCoop` (`systemes/reseau/bilan_coop.gd`, nœud enfant de l'autoload :
  `Reseau.bilan`, ses @rpc ne sont pas dans l'empreinte de version). Compteurs de CE joueur `noter_vaincu()`
  (`Reseau._ennemi_vaincu`, si `tueur` = soi), `noter_releve()` (`_relever_les_allies`), `noter_soutien(points)`
  (PV soignés + `POINTS_PAR_BONUS` par bonus donné), remis à 0 à chaque nouvelle graine. Le Fouet de l'Osa atteint
  les coéquipiers : `LanceurSort._donner_aux_allies()` → `Reseau.bilan.donner_soutien()` (`PORTEE_SOUTIEN` 10 m).
  Fin : `Hud._afficher_fin` → `envoyer_mon_bilan(joueur)` (dégâts = `Statistiques.degats_infliges`, fiche de la
  tenue, arme) et bouton « La cérémonie ! » → `Ceremonie.lancer(parent, bilans_de_la_partie())`
  (`interface/ceremonie.gd`, CanvasLayer 95 fait en code : SubViewport `own_world_3d`, podium, projecteurs,
  confettis, `ModeleAnime` du MVP ; 20 s en temps réel depuis l'étape 256 (frise : `MOMENTS_PRIX`, `MOMENT_ANNONCE_MVP`,
  `MOMENT_MVP` ; tirage des pseudos `_avancer_les_tirages()`, projecteurs `_balayer()` / `_orienter_projecteur()`),
  puis `Jeu.aller_au_hub()` ; « Passer » = ce joueur seulement). Essai : bouton « Cérémonie
  (essai) » du menu des outils de la salle d'essai.
  Élites : `Elite` (`acteurs/ennemis/elite.gd`, static : `rendre_elite()` AVANT `add_child` (PV × 3, dégâts × 1,3,
  XP et or × 3, meta `Elite.META`), `habiller()` appelé par `Ennemi._ready()`), `Salle.ennemis_par_elite` (réglé par
  `Partie.monde_debut_elites` / `ennemis_par_elite`), envoyé aux miroirs (index 11 de l'état des ennemis). Bouton
  « Élite : oui/non » du menu des outils. `ennemi.gd` est à 994 lignes : tout nouveau comportement d'ennemi dans
  un script à part (comme `Elite`).
  Spéciale à tout moment (sauf en roulade) : `CombatJoueur._lire_commandes()` la lance dès `_speciale_prete()`
  (`_lancer_speciale()` finit d'abord une Traversée) ; `Arme.speciale_coupe_combo` / `SpecialeArme.coupe_combo`
  RETIRÉS. Visée de l'attaque chargée à projectile : `CombatJoueur._viser_pour_la_chargee()`. Danse des ombres
  (`traverse_tout`) : `cible_traversee` (avant, cône puis tout autour) → `_retourner_apres_traversee()`.
  Traces au sol : `partie._entrer_dans_salle()` libère les groupes `ZoneElement.GROUPE` et `TornadeFeu.GROUPE`
  (comme pièges et orbes) : tout effet qui dure au sol doit être dans un de ces groupes (ou `pieges`).
  Loup-garou : `Boss.courses_min` / `courses_max` (1 à 3 courses + ruées d'affilée, `courses_restantes`).
- Étape 249 (lot du 10/12/2026) :
  Antichambre : `Partie.type_antichambre` (`donnees/salles/antichambre.tres`, scène `acteurs/pnj/antichambre.tscn` =
  Para + Doxe) : 1re salle du 1er monde, ne compte pas (`_entrer_dans_salle` : ni `numero_salle`, ni
  `salles_traversees`, ni `Statistiques.noter_salle`), une seule porte vers `monde.type_premiere_salle`, jamais de
  Maudit ; petit plan `niveaux/salles/antichambre.tscn` (12 × 10 m, dans `outils/salles/generer_plans.py`).
  Para (`para.gd`) / Doxe (`doxe.gd` : `catalogue` = celui du Shopper, `nombre_offres` 2, `prix_essence` 400,
  un achat) ; modèle posé par `PersonnageAntichambre.habiller()`. `Progression.ajouter_essence(montant)` accepte un
  montant NÉGATIF (jamais sous 0) : sauvegarder après.
  Barre des boss : `BarreBoss` (`interface/barre_boss.gd`, nœud du HUD) : boss de monde (salle du boss), M le Maudit,
  ou tout ennemi du groupe `BarreBoss.GROUPE` (salle d'essai) ; jamais sans boss (`_part_vie`/`_part_trainee` à 0
  au départ, étape 250) ; portrait : sous la plaque (`HAUT_ETROIT`), grand écran : à droite de `GAUCHE_MIN_LARGE`.
  Carrés des statuts du héros : `StatutsHeros` (`interface/statuts_heros.gd`, À DROITE DE LA BARRE DE VIE de
  `PlaqueJoueur` depuis l'étape 250 : `GAUCHE`/`HAUT` suivent `PlaqueJoueur.CADRE_VIE`, s'arrêtent avant le bouton
  Pause tactile et la barre des boss, `_fin_de_ligne()`) ; malus = `Statut.est_un_malus()` ; le composant `Statuts`
  du joueur a `textes_au_dessus = false` (sauf les statuts `Statut.montre_sur_le_heros`, étape 260 : Substitution,
  Plasma, Supersub, Surcharge, Fouet de l'Osa ; `Statuts.facteur_vitesse()` remplacé par `produit(&"facteur_vitesse")`). `Statut.cumuls_max_joueur` (Fureur : 3) lu par `Statuts.cumuls_max_de()`.
  Protection après une montée de niveau : `Joueur.protection_restante` (`PROTECTION_APRES_NIVEAU` 0,5 s, posée par
  `Hud._fermer_choix()`). Buddy niveau 3 : `AuraBuddy` (`acteurs/allies/aura_buddy.gd` : `verifier()`,
  `taille_voulue()`, `rapport_de_taille()`) ; `AmeliorationEvolutionBuddy.style_aura` / `couleur_aura`.
  Parieur : `parieur.gd._cacher_les_personnages(cacher)`. Course « bras en arrière » : `DescriptionModele.course_bras_en_arriere`
  → `CourseBrasEnArriere extends SkeletonModifier3D` (`systemes/visuel/course_bras_en_arriere.gd`, sous le squelette,
  `suivre(delta, en_course)` appelé par `ModeleAnime.mettre_a_jour`).
  Fluidité : `Jeu._changer_de_scene()` ferme son `Rideau` (« Chargement… ») 2 images avant de changer de scène et le
  rouvre 3 images après (le changement est donc différé : `Jeu.changement_en_cours`) ; soleils en
  `directional_shadow_mode = 0` (une passe) ; formes partagées dans `TraitLumineux` et `CercleApparition` (préférer
  `material_override` + une forme `static` pour tout effet fréquent) ; `ChiffreDegats.NOMBRE_MAX` (24) ; statue du
  hub : copies transparentes préparées et échangées (ne jamais changer `transparency` d'un matériau en jeu) ;
  `Statuts` ne refait ses textes que quand ils changent. `ennemi.gd` est à 998 lignes (limite 1000).
- Étape 251+ (lot du 10/12/2026) : DEUX boss par monde : `Monde.type_boss.ennemis` en contient deux (tirage
  `pick_random()` de `Salle._lancer_vague`) ; les `TypeSalle` des boss s'appellent « Le boss » (ne jamais y remettre
  le nom d'un boss). Tout nouveau boss : l'ajouter à cette liste ET au menu des outils (`menu_outils.tscn`).
  `verifier_decor.gd._essayer_les_boss()` pose chaque boss de chaque monde 3 × 1,6 s dans la 1re salle (recharges
  `temps_avant_*` à 0, puis `_s_enerver()`) : lignes « VERIF boss » (nommer les recharges `temps_avant_...`).
  `FrappeAuSol.scene_impact` (null = rien, réglé dans `_init()`), `_teinte_impact()`, `reglages_coop()` /
  `appliquer_reglages_coop()` : la coop recrée la MÊME classe (`Reseau._nouvelle_frappe`, chemin du script).
  L'Écho des Ruines (`EchoRuines extends Boss`, `echo_ruines.gd`) : `echos` (à rejouer), `_jouer(sorte, depart,
  direction, spectrale)`, `_poser_fantome()` ; `DalleLevee extends FrappeAuSol` (`spectrale`) ; `DisqueRicochet extends
  Projectile` (`rebonds` par `intersect_ray` + `bounce`, `dissiper()` = renvoi) ; `StatueEcho extends Ennemi` (3 coups :
  `_multiplicateur_degats_recus` = 1 / dégâts ; foudre → `_relayer_la_foudre`, `fissurer()`).
  Étape 261 : `facteur_degats` 2,4 (redescendu à 1,2 à l'étape 266) ; `FrappeAuSol.visible_pendant_attente` (ligne de dalles annoncée d'un coup), bord
  des dalles = forme partagée `DalleLevee._formes_bord` ; traits de visée `EchoRuines._montrer_les_visees()`.
  La Dame aux Cierges (étape 252, `DameCierges extends Boss`) : `CiergeDame` (Node3D, pas un ennemi, `eclaire()`,
  `allumer()` / `eteindre()`), `est_eclaire(point)`, malus `tenebres.tres` posé par CHAQUE appareil sur son héros
  (aussi par un miroir), `CireAuSol extends FrappeAuSol` (groupe `CireAuSol.GROUPE`, `enflammee`, `eteindre()`),
  synergies via `statuts.statut_applique`. `ObscuriteSalle` (static) : `assombrir(noeud, part, duree)` /
  `eclaircir()` (soleil + lumière ambiante, valeurs d'avant en meta). Coop : un ennemi peut avoir `etat_special()`
  (int, envoyé en index 12 de l'état des ennemis) et `recevoir_etat_special(code)` sur le miroir.
  Étape 268 (fluidité) : vraie lumière seulement pour `DameCierges.LUMIERES_MAX` (2) cierges allumés proches du héros
  (`_choisir_les_lumieres()`, `CiergeDame.lumiere_permise` / `force_lumiere`) : jamais plus de 8 OmniLight3D dans une
  salle (torches du décor comprises) ; formes des disques de `FrappeAuSol` partagées par rayon (`_formes_disques`,
  flaques de `CireAuSol` : `_formes_flaques`), matériau retouché seulement s'il change (disque caché = rien).
  La Valseuse de givre (étape 253, `ValseuseGivre extends Boss`, `est_une_valseuse()`) : `MurGlace extends FrappeAuSol`
  (groupe `MurGlace.GROUPE`, StaticBody3D fait en code, `frapper(attaque)` appelé par `CombatJoueur._toucher_les_cibles()`,
  `MurGlace.ebrecher(corps, attaque)` par `Projectile` (obstacle touché par un tir du joueur), `fondre()`) ;
  `PlaqueVerglas extends FrappeAuSol` (statut `verglas.tres`, `feu_tout_pres(noeud, distance)`, `sur_la_glace()`) ;
  `StalactiteGivre extends FrappeAuSol` ; `BlizzardValseuse` (Node3D enfant du boss : `changer(phase, sens)`,
  `pousser(delta)` = `recul` du héros LOCAL) ; `MiroirGivre extends Ennemi` (3 coups, `miroir_brise()` du boss) ;
  `EclatGivre extends Projectile` (rebond sur un miroir). Glisser : `Statut.adherence` (< 1 = malus) →
  `Joueur._glisser()` (`marche_glissee`, `ACCELERATION_GLISSADE`). Synergie vent : `coup.elements` dans
  `recevoir_coup` (l'élément Vent n'a pas de statut).
  Le Serpent des braises (étape 254, `SerpentBraises extends Boss`) : corps = `CorpsSerpent` (RefCounted : `creer()`,
  `suivre(point)` = trace de la tête, `bruler_au_contact()`, `couper()`, `effondrer()` ; static `accepter_coup()`,
  `anneaux_de()`, `faire_courir_la_foudre()`) qui pose des `AnneauSerpent extends Ennemi` (sans IA, groupe `invocations`,
  coups transmis à `recevoir_coup_du_corps(coup)` de la tête, `est_petit()` pour reconnaître sa tête sur un téléphone,
  `etat_special` = sous terre / petit / taille) ; `SerpenteauBraises extends Ennemi` (la division) ; `MareSerpent extends
  FrappeAuSol` (groupe `MareSerpent.GROUPE`, `poser()`, `durcir()`, `durcie_sous()`, `durcir_autour()`). Effets au sol
  frappables par le joueur : groupe `FrappeAuSol.GROUPE_FRAPPABLES` + `frapper(attaque)`, appelé par
  `CombatJoueur._toucher_les_cibles()` (murs de glace et mares de lave).
- Ressenti des coups : autoload `Ressenti` (`micro_pause`, `ralenti`, `secouer`, `quand_coup_porte(coup)`,
  `quand_joueur_touche()`, `quand_explosion()`, `ralenti_final()`) via `Engine.time_scale` (temps réel) ;
  tremblement = `CameraSuiveuse.secouer()` (h_offset/v_offset), option `Options.tremblement_ecran`.
  Flash blanc des ennemis : `corps.material_overlay`. Apparition : `Ennemi.duree_apparition` (cercle
  `CercleApparition`), `Ennemi.echelle_corps` = taille normale du corps.
- Style toon : `StyleToon` (`systemes/visuel/style_toon.gd`, tout en `static`) : `rendre_toon(materiau)`
  (DIFFUSE_TOON, `roughness` = netteté, sans reflet), `habiller(materiau)` (+ contour en `next_pass`),
  `contour()` (coque inversée, `grow`), `contour_boite()` (`contour_boite.gdshader`), `contourer(noeud)`
  (`material_overlay` sur les formes, appelé par `Monde.habiller()` pour Murs/Obstacles). Tout nouveau
  personnage ou ennemi doit être en style toon. Le contour d'un ennemi suit sa transparence
  (`Ennemi._mettre_a_jour_visuel()`).
- Modèles 3D animés : dossier `modeles/` (`LISEZMOI.md` ; `.glb` + texture `.png` séparée, `.import`
  pré-écrits : texture sans compression VRAM, `detect_3d/compress_to=0`). Fiche `DescriptionModele`
  (`systemes/visuel/description_modele.gd`, `donnees/modeles/*.tres` : `fichier` = chemin TEXTE chargé
  pendant le jeu, `echelle`, `objets_caches`, `objets_des_armes`, noms d'animations, `moment_du_coup`).
  `ModeleAnime.creer(parent, fiche)` (null si pas de fichier : garder la capsule) : `mettre_a_jour(delta,
  vitesse)`, `jouer_action(nom, duree, prioritaire)`, `jouer_attaque(attaque, vitesse_attaque)`,
  `mourir()`, `voiler(couleur)` (material_overlay), `montrer_objets(identifiant_arme)`, `ranimer(fiche)` (étape 273 :
  relève le MÊME modèle au lieu d'en recréer un, faux = fiche différente, modèle libéré ; retour de Buddy).
  `objets_des_armes` accepte aussi un chemin de scène `res://...` (étape 242 : `modeles/armes/kunai_en_main.tscn`),
  accrochée à la main droite au 1er besoin par `ModeleAnime._montrer_objet_en_main()` (`objets_en_main`).
  `DescriptionModele.texture` : autre image des couleurs (modèle repeint, ex. Frère de sang =
  `chevalier_noir_texture.png`, `outils/modeles/repeindre_textures.py`) ; PNJ animé : `ModeleAnime.creer()`
  + `mettre_a_jour(delta, 0.0)` dans `_process` (`frere_de_sang.gd`). Geste d'un coup :
  `Attaque.geste` / `geste_reel()` (AUTOMATIQUE = d'après la zone). Joueur : export `modele`,
  `_creer_modele()` cache `Corps`, signaux `CombatJoueur.attaque_lancee` / `arme_chargee`,
  `CombatJoueur.passer_lame_en_trainee()`. `joueur.gd` est à 20 fonctions publiques : fonctions privées.
  Ennemis : export `Ennemi.modele` (pas si `opacite < 1` ou intangible), `modele_anime` ; animé par
  `Ennemi._animer_modele()` (appelé par `_mettre_a_jour_visuel()` : geste au début de PREPARATION, réaction
  en ETOURDI, voiles), `apparaitre()`, `mourir()` + rétrécissement après 0,7 s, `faire_briller()` (boss
  énervé). Scènes héritées sans modèle : `modele = null` (corbeau, spectre, Vampire) : tout nouvel ennemi
  hérité doit dire s'il garde le modèle de sa scène de base. Glacier (étape 197) : fiches `loup_glaces`,
  `loup_alpha` (`modeles/creatures/loup.glb`, renard repeint, sans animation d'attaque : gestes = « Run »),
  `golem_glace` (`golem.glb`, robot repeint, couleurs dans les matériaux), `esprit_blizzard` (mage repeint),
  `loup_garou` (étape 296 : `modeles/creatures/loup_garou.glb` fait dans l'atelier 3D, squelette KayKit, × 1,57 ;
  `anim_estoc` vide : la course et la ruée gardent les animations de déplacement ; ses yeux brillent dans le fichier :
  `ModeleAnime.materiaux_lumineux`, gardés par `faire_briller()`), faits par `outils/modeles/preparer_creatures.py`
  (un modèle doit être en MÈTRES et sans échelle cachée dans son squelette, sinon le contour toon grossit).
  `Geste.INVOCATION` / `ECRASEMENT` posés à la main (`geste = 7` / `6`) sur les invocations et ondes.
  Armes à part : `DescriptionModele.objet_main_droite` / `objet_main_gauche` (BoneAttachment3D sur
  `os_main_*`), `objet_tete` (sur `os_tete`). Les fichiers chargés sont gardés dans `ModeleAnime._scenes_chargees`.
- 4e monde, le Volcan (étape 237) : `donnees/mondes/volcan.tres`, salles `donnees/salles/volcan/`, décor
  `donnees/decors/volcan.tres` (palette `palette_volcan.png` + kit en plus `modeles/kaykit/volcan/pieces_volcan.glb`,
  texture `texture_volcan.png`, faits par `outils/decor/construire_volcan.py`), ambiance `volcan.tres` (braises
  `niveaux/ambiances/braises.tscn`). Dernier monde de la partie (`partie.tscn`, liste aussi chez Zango et dans
  `verifier_decor.gd`). Ennemis (étape 238) : `molosse_lave.tscn`, `pyromancien.tscn` (projectile `boule_de_feu.tscn`
  + `rayon_explosion`), `squelette_calcine.tscn` (`SqueletteCalcine` : `_mourir()` pose une `ExplosionCalcinee`,
  `acteurs/effets/explosion_calcinee.gd`, hors du groupe des effets, qui touche joueur, alliés ET ennemis ; rien si
  `s_effondrer()`), mini-boss `titan_magma.tscn` ; modèles par `outils/modeles/preparer_volcan.py`
  (`loup_lave_texture.png`, `golem_magma.glb`) et `repeindre_textures.py` (`mage_feu`, `squelette_calcine`).
  Boss (étape 239) : `roi_cendres.tscn` (`RoiDesCendres extends Boss`, `acteurs/ennemis/roi_cendres.gd`, son propre
  `_choisir_attaque()` ; marteau = `attaque_balayage` + `FissureLave`, charge = `attaque_charge` → `statut_sonne`
  (Sonné prolongé) si `_heurte_un_mur()` (StaticBody3D de face, après `move_and_slide`), `attaque_meteores` →
  `MeteoreVolcan` + `RocherMeteore` (StaticBody3D 8 s, groupe des effets), `attaque_souffle` + `scene_souffle`
  (`souffle_feu.tscn`, héritée de `souffle_vent.tscn`) et `cumuls_en_plus` posés à la main (le joueur les ignore)).
  Frappe annoncée au sol : `FrappeAuSol` (`acteurs/effets/frappe_au_sol.gd` : `attaque`, `source` → groupe des
  effets, sinon `multiplicateur`, `attente`, crochet `_pendant_l_annonce()`), base d'`ExplosionCalcinee` et de
  `MeteoreVolcan`. Modèle `donnees/modeles/roi_cendres.tres` (barbare × 1,75, `barbare_cendres_texture.png`,
  marteau `modeles/creatures/marteau_forge.glb` fait par `preparer_volcan.py`, `ecrire_objet()` avec émission).
  Seconde phase du Roi (étape 240, dans `_choisir_grande_attaque()`, espacées de `pause_grandes_attaques`) :
  `attaque_maree` → `MareeLave` (`acteurs/effets/maree_lave.gd` : moitié du sol où est le joueur, annonce rouge
  puis lave, `subir_degats_statut` + Brûlure), `attaque_geysers` → spirale de `GeyserFeu extends FrappeAuSol`
  (colonne via le crochet `_pendant_l_effacement(fin)`, `duree_effacement`), Cœur en fusion = `attaque_invocation`
  (`_invoquer()` + bouclier : dégâts × `facteur_degats_bouclier`, immobile, rappel des squelettes) ; brisé par
  `briser_bouclier()` (public), appelé par `ExplosionCalcinee` (portée `MARGE_GRAND_CORPS` pour ce qui l'a).
- Décor des salles : `Monde.decor` (`DecorMonde`, `systemes/visuel/decor_monde.gd`, fiches `donnees/decors/*.tres`)
  → `ConstructeurDecor` (`constructeur_decor.gd`), appelé à la fin de `Monde.habiller()` avant `add_child` :
  pièces des kits (`modeles/kaykit/donjon/pieces_donjon.glb`, `cimetiere/pieces_cimetiere.glb` : un nœud racine
  par pièce, nom en français), posées en `MultiMeshInstance3D` (nœud `Decor` de la salle) par-dessus les
  boîtes `Sol/Forme`, `Murs/*/Forme`, `Obstacles/*/Forme` (cachées, collisions gardées). Mur du bas de
  l'écran (normale vers -Z) = muret bas. `DecorMonde.palette` remplace la texture des pièces du kit principal.
  Objets jamais près de `PointsPortes`, `PointDepart` ni du centre. Kits refaits par `outils/decor/construire_kits.py`
  (dalles : dessus à y = 0 ; pièces accrochées : dos à z min, hauteur prévue pour un mur de 4 m ;
  `mur_ruine`, `muret_ruine`, `eboulis` partent de leur origine vers +x ; arbres, `arche`, `chemin_*`,
  `poteau_lanterne` (bras vers +z), étagères, fioles, malles... ajoutés à l'étape 202 pour le hub).
- Coffres 3D (étape 194) : nœud `Modele` (`ModeleCoffre`, `systemes/visuel/modele_coffre.gd`) de `coffre.tscn`,
  pièces du kit `modeles/kaykit/donjon/coffres.glb` (`outils/decor/construire_coffres.py` ; couvercle dans le
  repère de sa charnière, `ModeleCoffre.CHARNIERE`), `palette` par coffre (`palette_midas.png`,
  `palette_statistique.png`), `echelle`, `piece_socle`/`hauteur_socle`, `nombre_tas` ; enfants animés s'ils
  existent : `Lueur`, `Etincelles`, `Jaillissement` (au `ouvrir()`), `Rayon` (`rayon_lumiere.gdshader`).
  `process_mode` ALWAYS. Boîtes `Caisse`/`Couvercle` cachées si `construit` (sinon gardées). Le coffre spécial
  d'une salle (`coffre_en_plus`) est au milieu de la rangée (`partie._placer_tresor_et_boutique`).
- Ambiance lumineuse : `Monde.ambiance` (`AmbianceMonde`, `systemes/visuel/ambiance_monde.gd`, fiches
  `donnees/ambiances/*.tres`) : `appliquer(environnement, soleil, vignette)` dans `partie._entrer_dans_monde`
  (copie de l'Environment : lumière ambiante en couleur, brume, glow, tonemap Filmic, réglages de couleurs ;
  soleil) et `decorer(salle)` à la fin de `Monde.habiller()` (particules `ParticulesAmbiance extends
  CPUParticles3D`, `niveaux/ambiances/*.tscn`, `adapter(ConstructeurDecor.boite_du_sol(salle))`). Vignette :
  `interface/vignette.tscn` (`Vignette`, CanvasLayer -1, shader `vignette.gdshader`), nœud de `partie.tscn`.
  Flammes : nœuds vides `lumiere_N` dans les pièces des kits (échelle = taille de la flamme, écrits par
  `kit.piece(..., lumieres=...)`) → `ConstructeurDecor._allumer_les_flammes()` pose un `LueurDecor`
  (`systemes/visuel/lueur_decor.gd` : halo, tache au sol, `OmniLight3D` pour `DecorMonde.lumieres_max`
  flammes au plus, à 4 m les unes des autres, coupée par `Options.lumieres_torches`). Ce qui brille :
  masques d'émission `DecorMonde.lueurs` / `lueurs_kit_en_plus` (`lueurs_*.png`, noir = rien) × `force_lueurs`.
- Plein air (étape 221, Ruines) : `DecorMonde.plein_air` → `ConstructeurPleinAir extends ConstructeurDecor`
  (`systemes/visuel/constructeur_plein_air.gd` : herbe = grand `PlaneMesh` « Herbe » + `materiau_herbe(hasard)`
  partagé avec `Clairiere`, Sol caché ; coins pavés `coins`, `dalles_posees` ; chemins ; murs du fond en ruine
  `_poser_les_ruines()` (variation de hauteur, `murs_effondres`, `colonnes_murs`, lierre accroché au HAUT de
  chaque pan, repère = haut de la face avant) ; dehors `_planter_le_dehors()` : arbres sauf au sud et sauf
  `_cacherait_le_sol()`, sinon `plantes_basses`). Exports du groupe « Plein air » (faux/vides par défaut) ;
  `DecorMonde.piliers` (obstacles carrés au hasard). Copies du décor rangées par `[Mesh, ombre]`.
  Piliers (étape 233) : `DecorMonde.facteur_hauteur_piliers`, `habillage_piliers` (+ `echelle_habillage_piliers`),
  posés par `ConstructeurDecor._poser_le_pilier()` (Glacier : colonne `pilier` × 1,4 + `pilier_glace` au pied).
  Fontaine de soin construite en code (`niveaux/commun/fontaine.gd`, étape 233).
  Pièces faites en code (`kit_decor.py` : `boule`, `buisson`, `touffe`, `lierre`, `arbre_feuillu`,
  `changer_de_case`) ; verts peints dans les cases (3..6, 3) de `texture_cimetiere.png`.
- Style « Verre » de toute l'interface (étape 494, règles dans DESIGN.md) : noir fumé, liseré d'or. Trois outils, à utiliser pour TOUT
  nouvel écran : `StyleVerre` (`interface/style_verre.gd`, static : couleurs `DORE`, `TEXTE`, `LISERE`..., `ecrire()` = texte à halo posé
  sur le jeu, `dessiner_creux()` / `remplir_barre()` = barre fine, `dessiner_disque()` = bouton rond, `nombres_en_or(texte)`),
  `BoiteVerre extends StyleBox` (la plaque : dégradé, `teinte` / `teinte_bis` d'un élément, `liserer()` ; `installer()` la donne aux
  `PanelContainer` du thème au démarrage), `FondNuit` (à la place d'un `ColorRect` noir ; `force` ; dès 0,7 il cache
  les nœuds du groupe `sous_la_nuit` = HUD dessiné, par `self_modulate`, sauf si `cache_le_hud` est faux). Jamais une couleur « en dur ».
  Dialogues : `BoiteDialogue` se place en bas quand un personnage parle (portrait qui dépasse), au milieu sinon ; 2 ou 3 réponses
  courtes côte à côte. Bouton de la spéciale (tactile) = `Arme.icone_speciale` : à remplir pour toute nouvelle arme.
  Photos de tous les écrans, debout et couché : `-- --photos --menus` (`systemes/verification/photos_menus.gd`, workflow `photos.yml`).
- Thème des menus : `interface/theme_verre.tres` (réglage du projet `gui/theme/custom`) : polices
  `interface/polices/texte.ttf`, `texte_gras.ttf`, `titres.ttf` (titres et boutons ; emojis en secours ; étape 495 :
  titres « Rempart » = Grenze, textes = Piazzolla ; les changer : `outils/polices/preparer_polices.py`), panneaux
  (`PanelContainer`), boutons, onglets, barres. Variantes (`theme_type_variation`) : `Titre`, `SousTitre`,
  `Section` (titres de section), `Explication` (texte d'aide), `BoutonPrincipal`, `BoutonRond` (rond « II »
  du menu Pause sur l'écran de choix, en haut à droite comme le bouton tactile), `Onglet` / `SousOnglet`
  (boutons à bascule dans un `ButtonGroup`) + `PanneauOnglets` (cadre sous les onglets) : modèle =
  `menu_collection.gd` (étape 206 : onglets Armes / Sorts / Objets, sous-onglets par élément ; étape 207 :
  1er onglet `SECTION_ACHATS` « À acheter », texte d'onglet sur 2 lignes si `Ecran.est_etroit()`). Un nouveau menu : PAS de
  `theme_override_styles/panel` ni de couleur de texte « en dur » : utiliser le thème et ses variantes.
  Cartes de choix du HUD : `CarteChoix extends PanelContainer` (`interface/carte_choix.gd`, signal `pressed`,
  `disabled`, `remplir(categorie, icone, nom, texte, couleur, couleur_bis)`, `ajouter_ligne(texte, variation)`,
  `animer_apparition(rang, ecart)`, `choisissable` (faux = fiche à lire), `choisie` (cadre lumineux),
  `rendre_compacte()`, `ajouter_barre(valeur, max, texte)`, `celebrer()` ; variations `Carte`, `CarteActive`,
  `CarteEteinte`, `CarteCategorie`, `CarteNom`, `CarteTexte`, `CartePrix`, `CarteObtenue`). Aussi utilisée
  chez la Collectionneuse, le maître d'armes (coups, sorts) et dans l'inventaire du menu Pause. Variation
  `Essence` (texte bleu de l'Essence, emoji 💎).
- Interface en jeu (étape 190) : `PlaqueJoueur` (`interface/plaque_joueur.gd`, nœud `Plaque` du HUD,
  `brancher(joueur)`) dessine niveau + anneau d'expérience, vie (traînée, soin, vie basse), or 🪙 et
  Essence 💎 ; `IconeSort` (`interface/icone_sort.gd`, nœud `Sort`, `brancher(lanceur)`) : le sort hors
  tactile (recharge circulaire, utilisations, éclat quand il est prêt). Animations en temps réel
  (`Time.get_ticks_msec()`), car `Engine.time_scale` change (Ressenti). `mouse_filter` PASS sans `accept_event()` sur les clics : le
  `ScrollContainer` parent défile au doigt. Tweens d'interface : `set_ignore_time_scale(true)` (Ressenti).
- Effets des sorts (étape 191) : `EffetPonctuel` (`acteurs/effets/effet_ponctuel.gd`, scènes dans
  `acteurs/effets/sorts/` : particules `CPUParticles3D` enfants réglées dans la scène + éclair, onde au sol,
  lueur ; `EffetPonctuel.creer(scene, parent, lieu, taille, teinte)`, `taille_reference` agrandit les
  particules). `Projectile.scene_impact` (explosion à la taille de `rayon_explosion`, sinon à l'impact ;
  remplace le disque) ; traînée = nœud `CPUParticles3D` « Trainee » (`emitting = false` dans la scène,
  allumée au 1er pas de physique, confiée à la salle par `_disparaitre()` : tout `queue_free()` d'un
  projectile passe par `_disparaitre()`). Éclat au lancer : `LanceurSort.SCENE_ECLAT_LANCER` (teinte
  `Sort.couleur`). `Sort.scene_souffle` (`SouffleVent`, Bourrasque, appelé par `_frapper_zone()`).
  Surcharge : `aura_surcharge.tscn` (`AuraElectrique`) en `Statut.scene_pendant`. Images/matériaux en code :
  `MateriauxEffets` (`systemes/visuel/`). Rendu Compatibility : CPUParticles3D, matériaux unshaded,
  pas de `GeometryInstance3D.transparency` (ignorée) : un matériau par forme dont on anime l'alpha.
  Un CPUParticles3D émet DÈS son entrée dans l'arbre (et à `emitting = true`, `restart()`) : placer le
  nœud AVANT `add_child` (`top_level` + `position`).
  Étape 273 : au plus `EffetPonctuel.NOMBRE_MAX` (14) effets à la fois (`nombre_actifs` ; au-delà `creer()` renvoie
  null : ne jamais compter sur son retour) ; flash, onde et lueur = formes partagées (`_forme_partagee()`).
  `GardeMateriaux` coupe l'ombre de tout `CPUParticles3D` et `Label3D` ajouté (ils n'en ont pas besoin).
- Menus en `CanvasLayer` : mettre `visible = false` DANS la scène (.tscn), pas seulement dans `_ready()`,
  pour qu'un script qui ne se charge pas ne laisse pas un menu bloquer l'écran.
- Coup débloqué : `interface/notification_nouveaute.gd` (nœud du HUD, en haut à droite, écoute
  `Progression.coup_debloque` / `nouveautes_changees`) ; `Progression.nouveaux_coups(marquer_vus)` (section
  `nouveautes` de la sauvegarde), vidée à l'ouverture du menu du maître d'armes (« ! » au-dessus de lui).
  `progression.gd` est à 20 fonctions publiques (limite gdlint) : ajouter plutôt des fonctions privées.
- `interface/hud.gd` approche la limite de 1000 lignes de gdlint (984 à l'étape 249) : avant d'y ajouter beaucoup, en extraire
  une partie dans un script à part (comme `inventaire.gd`, `tableau_fin.gd` = tableau de fin de partie).
  Menu Pause ouvrable depuis l'écran de choix (`Hud.pause_sur_choix`, bouton `BoutonMenuPause` ; fermer la
  pause rouvre le choix sans relancer le jeu).
  `Hud.offrir_bonus_general()` : 3 bonus généraux au choix (après boss de monde, mini-boss, M le Maudit),
  file `generaux_en_attente` traitée dans `_fermer_choix()` comme `niveaux_en_attente`.
- Étape 325 : barre de vie des ennemis = `BarreVieEnnemi` (`acteurs/ennemis/barre_vie_ennemi.gd`, posée par
  `Ennemi._ready()`, montrée si 0 < vie < max, jamais si `BarreBoss.montre_le_boss(ennemi)`). FUITE DE MÉMOIRE TROUVÉE :
  chaque taille de police utilisée (Label3D, `font_size_override`...) garde ses lettres en mémoire pour toujours :
  JAMAIS de taille de police qui varie avec un nombre (dégâts...) : une taille fixe, et agrandir par `pixel_size`
  (`ChiffreDegats.POLICE_UNIQUE`) ou `scale`. Essai d'une vraie partie jouée seule : `godot --headless --fixed-fps 60
  -- --partie-auto` (`outils/essais/partie_auto.gd`, lancé par `Jeu._ready()`), lignes « AUTO » (mémoire par salle).
  Une cible gardée en variable peut être libérée : paramètre `Variant` + `is_instance_valid` avant `as`.
- Étape 327 : modèles faits avec Blender sur le PC de Nicolas (`outils/modeles/construire_effets.py` → `.obj` SANS matériau
  dans `modeles/effets/`, `.obj.import` avec `generate_tangents=false`). Feu = shader `systemes/visuel/feu.gdshader`
  (unshaded : chaleur = face caméra × position le long de `axe`, ondulation des sommets avec `TIME`) sur la boule de
  feu (`boule_de_feu.tscn`, aussi le Pyromancien) et `BouleExplosion` (`acteurs/effets/boule_explosion.gd`, enfant de
  `impact_feu.tscn`, suit `EffetPonctuel.taille`). `TourneSurPlace` (`systemes/visuel/tourne_sur_place.gd`) : rotation
  décorative (orbe d'eau). Élémentaire : `Corps` = roche (origine au sol) + enfants `Yeux`, `Coeur`, `Queue`,
  `PoingGauche`/`PoingDroit` (même `materiau` que le corps, animés dans `Elementaire._process`), `Cheveux`
  (`Elementaire.cheveux`, réglé par chaque variante). Spectre : `Corps` = robe à capuche (`Yeux` de la base cachés).
  Nuage de Kirin : `_ajouter_les_cornes()`, `_attaque_eclair_bleue()`. Hub : `ArbreCompetence`
  (`niveaux/hub/arbre_competence.gd`, décor, export `Clairiere.arbre` qui réserve sa place).
  Étape 328 : `Spectre extends Ennemi` (`acteurs/ennemis/spectre.gd`, pose du corps selon `etat` dans `_process`) ;
  coups verrouillés du maître d'armes = `MenuArmes.COUP_SECRET` (« ??? ») à la place de leur nom.
- Lot du 18/12/2026 (étapes 299, 300, 401 à 403) :
  `Joueur.PV_MIN_STATUTS` (un malus qui dure ne tue jamais le héros, dans `subir_degats_statut`) ; `TypeSalle.or_fin_de_salle`
  (Combat doré, `partie._donner_l_or_de_fin_de_salle()`) ; `Monde.multiplicateur_degats_ennemis` (× dans
  `Salle.multiplicateur_degats`). `Statut.element_des_degats_recus` : `degats_recus_en_plus` seulement pour un coup de cet
  élément (`Statuts.facteur_degats_recus(elements)`, l'ennemi passe `coup.elements`). Sol chargé de Kirin 2 = `SolCharge`
  (`acteurs/effets/sol_charge.gd`, `poser(parent, point, rayon, duree, statut)`, groupe `pieges`). Éclairs comptés pour
  l'objet Pluie d'orage : `ObjetOrbeEclairs.noter_eclair(joueur, cible)` (static) : à appeler pour TOUT nouvel éclair du
  joueur (déjà dans `Eclair.frapper`, `PouvoirsRouquine`, `Paratonnerre`). Ruée d'orage niv. 2-3 : `RueeOrage.attaque_eclairs`.
  Coups reçus des ennemis : `ReactionCoup.reagir(ennemi, coup)` (`acteurs/ennemis/reaction_coup.gd` : flash, étincelles
  à la couleur des éléments, recul animé sur `modele_anime.instance_modele` ou décalage du `corps`, tremblement) :
  appelé par `Ennemi.recevoir_coup` et `AnneauSerpent` ; `ennemi.gd` est à 997 lignes.
  Élément Ébullition (`donnees/elements/ebullition.tres`) : cartes `AmeliorationCompagnon extends Amelioration`
  (`part_vie`, `delai_retour`, crochets `vient_au_sort()`, `creer_compagnon()`) → `AppelCompagnon` (nœud du joueur,
  `ajouter()`/`de()`, un seul compagnon, retour après `delai_retour`) → `CompagnonAmour extends CharacterBody3D`
  (`acteurs/allies/compagnon_amour.gd` : base des compagnons, crochets `_agir(delta)`, `_construire_corps()`,
  `_degats_recus()`, `_avant_de_partir()`, `_quand_la_salle_change()` ; outils `_ajouter_forme()`, `_au_sol()`,
  `_direction_vers()`, `_ennemis_autour()`). `TheLover` (états ABRI / CANALISE_LIEN / LIEN / CANALISE_FLECHE / REPOS,
  `FlecheCataclysme.tirer(...)`, statut `lien_d_amour.tres`) ; `TheLoved` (`provoque`, `ZoneSoinAmour.poser(...)`).
  Soins des alliés : `SoinAllies` (static : `allies_de(joueur)`, `part_de_vie()`, `soigner()`, `le_plus_blesse()`) ;
  tout allié qui a des PV doit avoir `vie`, `vie_max`, `soigner(montant)` et `statuts`. Provocation : `Provocation`
  (static, meta `provoque_par` sur l'ennemi, lue au début d'`Ennemi._choisir_cible()`) : tout nouveau choix de cible
  d'un ennemi doit la respecter.
  The Loved 2 (étape 428) : même classe `AmeliorationTheLoved` (`degats_pour_canalisation`, `duree_canalisation`,
  `part_recharge_rendue`) ; `AppelCompagnon._changer_de_carte` garde le compagnon si le script est le même (réglages
  seulement) ; canalisation = `CanalisationLoved` (`acteurs/allies/canalisation_loved.gd`, RefCounted gardé par
  `TheLoved.canalisation`, cercles `CercleCanalisation`). Prérequis « l'un OU l'autre » : `Bonus.autre_element_des_bonus_requis`.
  Modèles de l'atelier 3D (étapes 424-426) : `AmeliorationCompagnon.modele` (fiche `donnees/modeles/the_lover.tres` /
  `the_loved.tres`, fichiers `modeles/allies/`) → `CompagnonAmour.modele_anime` (sous `pivot` ; sans fichier, formes
  simples de `_construire_corps()`) ; crochets `_construire_effets()` (bulle, lien, boule : avec ou sans modèle),
  `_taille_du_corps()`, `_hauteur_barre()` ; mort = `ModeleAnime.mourir()` puis `_duree_de_la_chute()`. The Lover cale
  ses animations sur ses canalisations (`_jouer_cale(nom, moment, duree)` : `MOMENT_TIR` 3,0 s, `MOMENT_LIEN` 2,0 s ;
  `Lien_tenu` en boucle), flèche lâchée depuis `DEPART_FLECHE_MODELE`. Reflets en coop : un `ModeleAnime` est décrit
  par le chemin de sa fiche et recréé chez les autres, animation recalée par `ModeleAnime.suivre_a_distance(nom,
  position, vitesse)` (tout nouvel allié au modèle animé passe ainsi). Souffle du Loup-garou = `SouffleGivreLoup`
  (`acteurs/effets/souffle_givre_loup.gd`, nœud `SouffleGivre` de `loup_garou.tscn` seulement, demi-tour en Y) : lit
  `etat` / `attaque_en_cours.nom` du boss (aussi sur un miroir), vitesse = durées de l'attaque / `facteur_vitesse_attaque`.
  `Attaque.chemin_original` (rempli par `copier()`) : envoyé aux miroirs pour une copie sans fichier (boss en colère).
- Lot du 19/12/2026 (étapes 404 à 407) :
  `Sort.une_seule_utilisation` (Âme sœur : `LanceurSort.charges_max()` = 1, objets ignorés) ; `Experience.experience_en_plus_au_debut`
  (60 XP au niveau 1, fondus jusqu'au niveau 13, dans `necessaire_au_niveau`) ; crochet `CompagnonAmour._se_teleporte_si_trop_loin()`
  (faux pour The Loved) ; `AmeliorationTheLover.part_vie_heros_fleche` (2,0 × PV max du héros).
  Retours des invocations (étape 405) : `RetoursInvocations.du_heros(joueur)` (`interface/retours_invocations.gd`, static, lu à
  chaque image par `StatutsHeros` : carrés couleur + chrono) : toute nouvelle invocation qui revient après sa mort doit y être ajoutée.
  Ennemis PROJETÉS (étape 406) : `Attaque.projection` (m) → `Coup.projection` → `ReactionCoup` (différé) →
  `ProjectionEnnemi.projeter(cible, sens, distance, source)` (`acteurs/ennemis/projection_ennemi.gd`, nœud ajouté à
  l'ennemi la 1re fois ; vol = `Ennemi.repousser`, statut `projete.tres` ; `peut_projeter(ennemi)` : pas les boss, mini-boss
  ni morceaux de boss SAUF vaincus, dont le corps vole sans physique jusqu'au 1er mur). Boule de feu (3 niveaux) 4 m ;
  `RueeOrage` : `prise` (1er ennemi, traîné à `DISTANCE_PRISE` devant le héros), `projection_fin` 5 m.
  `Attaque.imparable` → `Coup.imparable` : `Joueur.recevoir_coup` ne tente alors ni `Substitution.tenter` ni `BouclierAme.absorber`.
  Le Marché noir (étape 407 ; SEULEMENT boss du Cirque depuis l'étape 477 : le duel, son PNJ `MarcheNoirDuel` et sa salle sont
  RETIRÉS, ne pas les recréer ; le marchand `marche_noir.gd` reste).
  Boss = `MarcheNoirBoss extends Boss` (`acteurs/ennemis/marche_noir_boss.gd/.tscn`, 15 600 PV EXACTS : son `renforcer_vie()` ne fait rien ; groupe `BarreBoss.GROUPE`,
  `Action` COMBO / PIERRE / BOULE_DE_FEU / MUR, Kirin après `ACTIONS_AVANT_KIRIN` (7), ETOURDI ignoré pendant Kirin,
  `_quand_points_changent` → barre de break) ; effets : `MurPierre` (`acteurs/effets/mur_pierre.gd`, StaticBody3D 3 m, groupe
  `MurPierre.GROUPE` + `FrappeAuSol.GROUPE_FRAPPABLES`, `creer()`, `frapper()`, `eclater(...)`) posé sur `LanceurSort.sort_lance`
  (sort à projectile, pas à effet) ; `PierreTraqueuse` (80 % de la vitesse du héros, statut `petrifie.tres` posé DIRECTEMENT,
  callables `quand_touche` / `quand_finie`, rochers `RocherMeteore`) ; `KirinMarcheNoir` (`acteurs/effets/kirin_marche_noir.gd` :
  100 orbes rouges remplacées si attrapées, 5 PV chacune, `DEGATS_FOUDROIEMENT` 300 tels quels, `ajouter_degats()` → break à `SEUIL_BREAK` 3000, `quand_brise`).
  Pas encore de coop pour ce boss (ni pour le Cirque).
  Étape 408 : envol de sa Boule de feu niv. 3 = `hauteur_vol` 3,2, `nombre_tirs` 8, phase active finie par `_tirer_du_ciel()`
  (durée de la scène = sécurité) ; `en_l_air()` (> `HAUTEUR_HORS_D_ATTEINTE`) → `peut_etre_touche()` faux et `recevoir_coup`
  ignoré ; le nœud `statuts` monte avec lui.
  Étapes 409 à 412 (mise en scène) : `MiseEnSceneMarcheNoir` (`acteurs/ennemis/mise_en_scene_marche_noir.gd`, Node3D enfant
  du boss, ne change pas les règles : `presenter()` = héros figé (`process_mode` DISABLED), `MarcheNoirBoss.en_presentation`,
  `allumer_les_yeux()` (BoneAttachment3D sur `os_tete`), `nommer(texte, couleur)` (Label3D, police unique), envol suivi dans
  `_process` (ombre, cercle, zoom, `_atterrir()`), `montrer_le_break()`) ; `TexteEcran` (`interface/texte_ecran.gd`,
  CanvasLayer 5 ajouté à la racine : `titre()`, `choc()`, `compteur()` + `changer()` / `fermer()`, tailles FIXES) ;
  `CameraSuiveuse.zoomer(depuis, facteur, duree)` (`zoom`, remis à 1 par `recentrer()`) ; `KirinMarcheNoir` assombrit la salle,
  flash d'éclairs (CanvasLayer + ColorRect additif), compteur `TexteEcran`, tout rendu dans `_exit_tree()` ;
  `MurPierre.retourner()` / `MurPierre.ebrecher(corps, attaque, partie)` (appelé par `Projectile`) : `Arme.Partie.CHARGEE` ou
  `SPECIALE` → pierres du HÉROS vers le boss (`attaque_retour`, `scene_pierre_retour` donnés par le boss).
- Lot du 20/12/2026 (étapes 413 à 416) :
  Embrasement niv. 3 = `SoleilEmbrasement extends EffetSort` (`acteurs/sorts/soleil_embrasement.gd`, `embrasement_3.tscn` :
  héros piloté, bras levés `ModeleAnime.lever_les_bras(duree)` (étape 423), soleil formé en `duree_formation` 3 s qui avale les
  Brûlures (ennemis + `ZoneElement` de feu du héros, `brulures_max` 50), dégâts lerp(attaque → `degats_max` 300), rayon
  lerp(`rayon_min` → `rayon_max` 5 m) = taille du soleil, cercle dirigé par `Joueur.direction_commandes()`, bouton = lancer
  plus tôt). Marché noir (étape 414) : Ruée d'orage jusqu'à la cible à travers les obstacles (`_traverser_les_obstacles()`,
  exceptions de collision rendues par `_quitter_l_action`), `Attaque.distance_poussee` (6 m par défaut → `Coup` →
  `ProjectionJoueur.distance` / `duree_vol`) ; `attaque_tir` (boules `boule_de_feu.tscn` lancées de lui,
  `_lancer_une_boule_de_feu()`, `intervalle_tirs` 0,5) ; traînée de `PierreTraqueuse` (2 CPUParticles3D confiés à la salle) ;
  `KirinMarcheNoir.ORBES_REQUISES` = 100. Entrée des boss (étape 415) : `EntreeBoss` (`acteurs/ennemis/entree_boss.gd`,
  `EntreeBoss.preparer(boss)` appelé par `Boss._ready()` : boss de monde (`fin_de_salle_a_sa_mort`), `Maudit` ou groupe
  `BarreBoss.GROUPE` ; jamais miroir, coop ni invocation ; il faut `Boss.sous_titre_entree` non vide (+ `couleur_entree`) :
  le remplir pour TOUT nouveau boss de monde ; attente = `temps_apparition` + 2,8 s, héros figé). Cercles (étape 416) :
  `CercleCanalisation.poser(porteur, couleur, diametre, lanceur_suivi)` / `enlever(cercle)` (static,
  `acteurs/effets/cercle_canalisation.gd`, forme et matériaux partagés, retiré tout seul si le lanceur suivi disparaît) :
  TOUTE nouvelle canalisation (sort, ennemi, allié) pose un cercle sous le lanceur (`DIAMETRE_HEROS` / `DIAMETRE_BOSS`) et
  sous sa cible (`DIAMETRE_CIBLE`), et les enlève quand elle s'arrête.
- Arme Taijutsu (étapes 417 à 421, `donnees/armes/taijutsu.tres`, coups dans `donnees/armes/taijutsu/`, règles dans DESIGN.md) :
  TECHNIQUES de coup : `Attaque.scene_technique` = une scène dont la racine hérite de `TechniqueCoup`
  (`acteurs/joueur/technique_coup.gd`, scènes et scripts dans `acteurs/joueur/taijutsu/`) : créée sur le héros quand le coup
  part (`TechniqueCoup.remplacer()` dans `CombatJoueur._lancer`, `CombatJoueur.technique`), retirée à `_terminer_attaque()` ;
  crochets `commencer()`, `frapper()` (signal `frappe_lancee`), `quand_coup_porte()`, `terminer()` (TOUT ce qu'elle change y
  est rendu), `retient_la_recharge()` (spéciale), `hauteur_du_heros()` ; outils `ennemis_autour()`, `ennemi_devant()`,
  `ennemi_le_plus_proche()`, `frapper_ennemi()`, `finir_la_frappe()`, `tourner_vers()`, `jouer_animation(nom, geste, duree)`.
  Une attaque de portée 0 avec technique ne frappe que par sa technique (Pied volant, Rush, Foo fighter, Harpon de lame, Coup de grâce...).
  `Attaque.repetee_tant_que_tenue` (Rafale : part dès la charge pleine, phase active relancée tant que le bouton est tenu,
  `frappe_lancee` émis une seule fois ; héros planté, `peut_tourner`). Statut `en_l_air.tres` (scène `EnLAir`, tag
  `EnLAir.TAG`, `TechniqueEnLAir`) ; projections qui se cognent = `TechniqueProjection` + `ChocTaijutsu` (solo seulement) ;
  `MarqueRappel` (groupe `pieges`, recopiée par les reflets) ; (Prise de lutte : remplacée par le Foo fighter, étape 521.) Toute projection ou mise en l'air d'un ennemi passe par `ProjectionEnnemi.peut_projeter()`.
  ANIMATIONS EN PLUS : `Attaque.animation` (nom d'animation, prioritaire sur `geste` si le modèle l'a,
  `ModeleAnime.a_l_animation()`), fichiers d'animations seules `DescriptionModele.animations_en_plus` (fiches du héros :
  `res://modeles/animations/taijutsu.glb` + `bras_leves.glb`, livrés par l'atelier 3D aux étapes 422-423 ; absent = ignoré),
  gestes `Attaque.Geste.COUP_DE_POING` / `COUP_DE_PIED` (`anim_coup_de_poing` / `anim_coup_de_pied`) ; objets cachés selon
  l'arme : `DescriptionModele.objets_caches_par_arme` (« taijutsu » : bouclier et épée). Coop : `_action` envoie
  « geste|animation ». Spéciale de base d'une arme : `Arme.icone_speciale` / `description_speciale`.
  Étape 422 : `ModeleAnime.jouer_en_boucle(nom, duree_d_un_tour, duree)` (animation en LOOP, redemandée = durée allongée
  sans repartir du début) : Rafale (`Attaque.repetee_tant_que_tenue`, dans `jouer_attaque`) ; coop : `_action` envoie
  « geste|animation|durée d'un tour ». Étape 423 : `ModeleAnime.lever_les_bras(duree)` (`DescriptionModele.anim_bras_leves`
  « Bras_leves », sinon « Cheer » figé) : `SoleilEmbrasement`, `VolDeFeu`, envol de `MarcheNoirBoss` (sa fiche a aussi
  `bras_leves.glb`). Tout nouveau .glb d'animations seules : `modeles/animations/` + `.import` + texture à côté.
  Étape 429 : `CombatJoueur.vitesse_du_coup()` (statuts × Cadence pour le combo et la Rafale) = LA vitesse d'un coup du
  héros (jeu, animation `jouer_attaque`, coop `_action`) ; `Attaque.attaque_finale` (lancée en CHARGEE quand la Rafale
  s'arrête, comptée par `Arme.attaques_de_la_partie`) ; `combat_joueur.gd` est à 994 lignes : nouveau comportement
  ailleurs. Étape 430 : `ProjectionEnnemi` retient `lanceur`, `moment`, `par_un_combo`
  (`ReactionCoup` passe `par_combo`) ; `ProjectionEnnemi.dernier_projete(joueur, memoire)` / `arreter(cible)` (coop :
  `Reseau.envoyer_recul` à zéro) ; Poursuite lunaire = `TechniquePoursuite` (`poursuite.tscn`, spéciale
  `poursuite_lunaire.tres`).
- Lot du 21/12/2026 (étapes 431 à 438, livraisons de l'atelier 3D) :
  Charge animée : `Attaque.animation_charge` / `animation_charge_tenue` (Tourbillon de l'épée) → `GesteCharge`
  (`acteurs/joueur/geste_charge.gd`, RefCounted gardé par `Joueur.geste_charge`, `suivre()` dans `_animer_modele()` :
  charge calée sur `_duree_charge`, puis tenue en boucle) ; coop : `Reseau.partager_geste(animation, tour, duree)`.
  Animations du héros relivrées : `modeles/animations/epee.glb` (fiches du héros) et `taijutsu.glb` (+ `Taijutsu_Ippon`,
  Prise de lutte). Saut en vrille = coup du combo de l'épée (`donnees/armes/epee/saut_en_vrille.tres`, 1 100 utilisations).
  Tenue Boxeur thaï (étape 433) : `donnees/tenues/boxeur.tres` → fiche `donnees/modeles/heros_taijutsu.tres`
  (`modeles/heros/heros_taijutsu.glb`, échelle 1,0) ; épée en main = `modeles/armes/epee_en_main.tscn` (+ `epee_chevalier.obj`).
  EFFETS DE L'ATELIER (étapes 434 à 438, commande `docs/EFFETS_SORTS.md`) : fichiers `modeles/effets/sorts/*.glb` (regardent
  vers +Z : `Basis(Vector3.UP, angle_du_heros + PI)`). `ModeleEffet` (`systemes/visuel/modele_effet.gd`, Node3D : `creer(parent,
  chemin, force_lueur, ombres)` = null sans fichier, `jouer(nom, duree, en_boucle)`, `changer_vitesse()`, `faire_fondre()` ;
  toon sans contour ; recopié par `RefletsReseau` dans un `EffetSort`). `EffetAtelier extends EffetPonctuel`
  (`acteurs/effets/effet_atelier.gd`, scènes `acteurs/effets/sorts/*.tscn` : exports `fichier`, `animation`, `duree_animation`,
  `objets_fixes` + `attente_fonte` / `duree_fonte` (traces qui fondent)) : `EffetAtelier.poser(scene, parent, lieu, taille,
  duree)` (null si `EffetPonctuel.NOMBRE_MAX`), `etirer(depart, arrivee)`. RÈGLE : si `poser()` rend un effet sans `modele`
  (fichier absent) → le libérer et jouer l'ancien effet fait en code. Tout nouvel effet de l'atelier = une scène
  `EffetAtelier` (ou un `ModeleEffet` DANS un `EffetSort`, jamais un `EffetAtelier` enfant d'un `EffetSort`). Coop : un
  `EffetPonctuel` est envoyé avec sa taille, sa teinte et sa `global_basis` (`_effet_allie`) : étirer/tourner juste après `poser()`.
  Boule de feu du JOUEUR = `acteurs/projectiles/boule_de_feu_sort.tscn` (impact de l'atelier ; `boule_de_feu.tscn` reste
  pour le Pyromancien, le Marché noir et la Rouquine). `SilhouetteRemanente.laisser(modele_anime, couleur, duree)`
  (`acteurs/effets/silhouette_remanente.gd`, réserve de 10 par modèle qui resservent, `PoseFigee`, étape 550) : Surcharge
  (`AuraElectrique` : exports `scene_eclair`, `scene_pas`, `couleur_silhouettes` (alpha 0 = aucune), aussi sur un
  `Coequipier`) et `RueeOrage`. `Sort.scene_au_lancer` / `scene_fil_allies` (Fouet de l'Osa, posés par
  `LanceurSort._poser_les_effets_au_lancer()`). Embrasement : colonne par ennemi touché (`_faire_jaillir_la_colonne`) et
  anneau ; Paratonnerre : tige `ModeleEffet` (`Chute` puis `Gresille` en boucle) + `etoile_foudre.tscn` ; Rouquine : couronne
  (`ModeleEffet` sur la fée), `eclat_rouquine.tscn`, colonne niv. 3 ; Âme sœur : `apparition_ame_soeur.tscn`,
  `flash_echange.tscn`, `trait_echange.tscn`.
- Lot du 22/12/2026 (étapes 439 à 443) :
  `ObjetSoinStatut.soin_max_par_seconde` (Sangsue : 1). BOSS PROJETABLES quand ils sont étourdis :
  `ProjectionEnnemi.peut_projeter(cible)` accepte un `Boss` dont `ProjectionEnnemi.etourdi_restant(cible)` > 0
  (`Boss.temps_etourdi()`, à redéfinir pour un boss qui a son propre étourdissement, ex. BREAK du Marché noir) ; toujours
  passer par `peut_projeter()`, jamais par `is Boss`. Objets : `ObjetProjectionEnChaine` (Quilles de Borée : `de(joueur)`,
  `heurter(...)`, appelé par `ProjectionEnnemi._heurter_les_voisins()`, liste `heurtes` partagée par lancer),
  `ObjetEssencePoursuite.quand_projete(joueur, cible)` (static) → `SpecialeOfferte.donner(joueur)` (étape 518),
  `ObjetSpecialeRenforcee` (Médaille : statut `speciale_renforcee.tres`). `ChocsPhysiques.rayon(corps)` (static).
  `combat_joueur.gd` est à 975 lignes.
  COLÈRE DES BOSS (étape 442) : `ColereBoss.preparer(boss)` (`acteurs/ennemis/colere_boss.gd`, fin de `Boss._s_enerver()`) :
  `get_tree().paused = true` pendant la scène, seuls la caméra, le modèle du boss et le titre en PROCESS_MODE_ALWAYS ;
  il faut `Boss.phrase_colere` non vide (à remplir pour TOUT nouveau boss de monde), jamais en coop ni pour un mini-boss ;
  `Boss.montrer_la_colere()` (il brille) et `couleur_de_colere()`. `ObscuriteSalle` continue pendant la pause. Vérifiée par
  `verifier_decor.gd._essayer_la_colere()` (lignes « VERIF colère »).
  SALLES (étape 443) : `AGRANDISSEMENT = 1.3` dans `outils/salles/generer_plans.py` (les tailles de `PLANS` sont celles
  d'AVANT) ; les 16 plans utilisés sont tous générés (aussi `arene_ouverte`, `arene_boss`, `salle_fontaine`) : ne plus les
  modifier à la main ; `arene_couloirs` et `arene_piliers` ne servent pas. Une attaque de boss qui dépend de la taille de
  la salle doit lire `Salle.limites_du_sol()`. Idées graphiques : `docs/IDEES_GRAPHIQUES.md`.
- Mondes plus beaux (étapes 444 à 452, 22/12/2026, règles dans DESIGN.md) :
  BANC D'ESSAI (étape 444) : `-- --essai-images [--monde N] [--paysage]` (`systemes/verification/essai_images.gd`), lancé par GitHub avec
  un écran virtuel (`.github/workflows/essai_images.yml`, une machine par monde, le hub en étalon) : lignes « MESURE » (images/s, ms, dessins,
  triangles, mémoire) et captures en texte, relues par `outils/essais/lire_captures.py <journal> <dossier>`. Les images/s sont
  celles d'un processeur sans carte graphique : elles servent à COMPARER, pas à prédire un téléphone.
  QUALITÉ (étape 445) : `Options.qualite` (`Options.Qualite` ECONOME / NORMALE / BELLE, signal `qualite_changee`) ;
  `SelonQualite` (`systemes/visuel/selon_qualite.gd`) = une boîte dont le contenu se voit à partir de `minimum` (caché = aucun
  dessin) ; ses `avec_ombre` perdent leur ombre en Économe, ses `deux_matieres` changent de matériau. Tout nouveau décor
  coûteux va dans un `SelonQualite`.
  PIÈCES (étapes 446-453) : `DecorMonde.kit_atelier` (`modeles/decors/decor_<monde>.glb`, commande `docs/MODELES_DECORS.md`,
  LIVRÉS à l'étape 453, repères du fond aux étapes 499 et 505 : 53 pièces, lignes « VERIF atelier » ; jamais d'image de lueurs sur ces pièces) ; si une pièce
  manque, `ConstructeurDecor._piece(nom)` prend la version provisoire de `PiecesProvisoires`
  (`systemes/visuel/grand_decor/provisoires_*.gd`, faite avec `FormesDecor`). Parties spéciales par le nom du nœud
  (`Glace`, `Lave`, `Verre`, `Grille`, `Fresque`, `Feuillage`) → `MatieresDecor` (glace = `glace_decor.gdshader` : opacité
  selon l'angle de vue, 0,34 pour un bloc, 0,72 pour une porte). `ConstructeurDecor.monter(nom)` = une pièce seule.
  Pièces rares collées : `FusionDecor` (`fusion_decor.gd`) = un seul dessin par matière pour toutes les pièces provisoires et de
  l'atelier (`ConstructeurDecor.a_fusionner`) ; les formes de `FormesDecor` gardent leurs listes de points en meta.
  GRAND DÉCOR : `DecorMonde.grand_decor` = une fiche `GrandDecor` (`donnees/decors/grand_decor_*.tres`, classes `GrandDecorRuines`
  / `Glacier` / `Crypte` / `Volcan`) : `preparer(chantier)` pose les pièces AVANT les autres objets (son propre hasard), réserve
  `places_prises`, `murs_pris`, `dehors_pris` ; `construire(chantier)` = `HorizonDecor` (mer, falaise, 3 plans de silhouettes : 3
  dessins) puis `_ajouter_le_reste()` (eau, aurore, `EruptionLointaine`, `TracesDePas`, lumière des vitraux). `OmbresContact` :
  une seule forme par salle (`ombres` toujours, `ombres_en_plus` avec le grand décor). Neige = `DecorMonde.neige` →
  `neige_decor.gdshader` sur le kit principal. Priorités de dessin (transparents) : ombres -20, empreintes -18, eau -17, vitraux
  -16 : tout le reste (cercles des attaques) passe par-dessus. Shaders : `unshaded` ou toon, jamais SCREEN_TEXTURE ni DEPTH_TEXTURE.
  Images peintes par `outils/decor/dessiner_images.py`. Rien de solide : les collisions restent celles du plan.
  PORTES (étape 448) : `PorteMonde.creer(decor, couleur)` → `Portail.habiller(porte)` (`niveaux/commun/porte_monde.gd`).
  CARTE POSTALE (étape 452) : `CartePostale.jouer(...)` (`niveaux/commun/carte_postale.gd`, 2e caméra, héros DISABLED,
  `Salle.en_attente`), à la fin de `partie._entrer_dans_monde()` ; jamais en coop ni sans écran ; `CartePostale.en_cours`.
- Lot du 22/12/2026 (2) (étapes 455 à 459) :
  COMBO : `CompteurCombo` (`interface/compteur_combo.gd`, nœud du HUD, tout en `_draw()`) lit `Ressenti.coup_porte(coup)` (émis par
  `Ressenti.quand_coup_porte`, donc chaque coup DIRECT du héros de cet appareil) et `Joueur.coup_recu` ; `DELAI` 5 s, figé quand le
  héros ne peut rien faire. Toute nouvelle façon de frapper qui doit compter passe par `Ressenti.quand_coup_porte`.
  CHUTE des ennemis projetés : `ChuteProjetee` (`acteurs/ennemis/chute_projetee.gd`, RefCounted avancé par `ProjectionEnnemi` : VOL, MUR,
  REBOND, AU_SOL, RELEVE ; dessine par un nœud `PivotChute` au-dessus du modèle) + `ImpactChute` (`acteurs/effets/impact_chute.gd`,
  scène `sorts/impact_chute.tscn`, couleur = `DecorMonde.couleur_poussiere`) ; `DescriptionModele.quatre_pattes` = tombe sur le flanc.
  REPÈRES d'arrière-plan (étape 458) : `GrandDecor.reperes` (noms de pièces) + `reperes_par_salle`, un sac par monde (`_sacs`), posés par
  `_poser_les_reperes()` ; versions provisoires `ReperesClairs` / `ReperesSombres` (`systemes/visuel/grand_decor/`), partie spéciale
  `Lueur` (sans ombre, couleur par pièce : `MatieresDecor.LUEURS`). Nouveau repère = une pièce du kit + son nom dans la fiche
  `donnees/decors/grand_decor_*.tres`. `GrandDecor.repere_d_essai` : impose un repère (banc d'essai, photographe).
  Modèles de l'atelier (étapes 499 et 505, tous les mondes) ; `clocher_ensorcele` et `arbre_lanternes` n'ont PAS
  de version en code. La lave d'un repère tombe jusqu'à y = -7,6 m : suit `HorizonDecor.piton` (`RAYON_PITON` 5), ne pas le changer.
  IMAGES DE CHARGEMENT (étape 459) : `ImagesChargement` (`interface/images_chargement.gd`, dans le `Rideau` quand « Chargement… » est
  écrit ; liste `SCENES`, fichiers `interface/chargement/<scene>_debout.jpg` et `_couche.jpg`, `.import` pré-écrits en compression avec
  perte). Photos faites par le PHOTOGRAPHE : `-- --photos [--angles] --monde N` (`systemes/verification/photographe.gd`, workflow
  `photos.yml`) : une fonction `_scene_<nom>()` par image, jeu figé, caméra à part dans un `SubViewport`. Refaire une image =
  changer sa scène ou son angle (`CADRES`), pousser, puis `outils/essais/lire_captures.py` et `outils/essais/ranger_images.py`.
  JAMAIS d'image de l'Horlogerie ni du Cirque dans `SCENES` (demande du 23/12/2026).
  Traces au sol d'un `EffetAtelier` (`objets_fixes`) : posées à `HAUTEUR_TRACE` même si l'effet éclate en l'air.
- Mondes à part (étapes 460 à 467, 22/12/2026, règles dans DESIGN.md) : `Jeu.MONDES_A_PART` (`donnees/mondes/horlogerie.tres`,
  `cirque.tres` ; PAS dans `partie.tscn`), visités par `Jeu.visiter(monde)` (pupitre de la salle d'essai, `Partie.en_visite`).
  Étape 576 : quel monde après celui-ci = `EnchainementMondes` (`systemes/partie/enchainement_mondes.gd`, nœud de la partie : `choisir_la_suite()`
  au boss vaincu, `finit_au_cirque()`, `texte_des_defis()`) : 4 mondes par partie ; boss du 2e monde en moins de
  `Partie.temps_boss_pour_l_horlogerie` (90 s) → l'Horlogerie ; 10 salles parfaites → le Cirque ; jamais en coop ni en visite. Le Lac noir
  (4e monde après un Cirque en 3e) reste à construire. Boss du Cirque (étape 475) = `marche_noir_boss.tscn`
  (`donnees/salles/cirque/boss.tres` : en ajouter un autre = l'ajouter à la liste `ennemis`). Boss de l'Horlogerie (étape 504) =
  `veuve_minuit.tscn` (`donnees/salles/horlogerie/boss.tres`). `_ouvrir_la_sortie()` (appelé par `ouvrir_portes()` quand `types_portes` est
  vide) = portail suivant d'un monde sans boss. EN VISITE,
  un boss vaincu passe aussi par `_ouvrir_la_sortie()` (porte vers le hub), JAMAIS par `_gagner_la_partie()` (sa prime d'Essence se
  gagnerait sans jouer la partie) ; `mini_boss` encore vides. Un `Ennemi` peut être créé SANS entrer dans le jeu (`Partie._modeles_du_monde()`, Zango) : il ne fabrique
  jamais de nœud en dehors de `_ready()` (pas de `var x := UnNoeud.new()`), sinon ce nœud reste perdu en mémoire (« orphelins » de
  la vérification). `_reglage_du_monde(nom)` = le plus fort des
  mondes traversés. Zango les ajoute à son bestiaire.
  RÈGLE D'UN MONDE : `Monde.regle` = `RegleMonde` (`systemes/partie/regle_monde.gd` : `installer(salle, graine)`, `sols_de(salle)`) →
  `RegleTapis` / `RegleProjecteurs`. Sol qui bouge : `SolMouvant` (`niveaux/commun/`, static `transporter(corps, delta)` = héros, ennemis,
  alliés ; `vitesse_sous(point)` = tirs ; `foudroyer(point)`) ; bases `TapisRoulant`, `GrandeRoue`. Projecteurs (étape 476) : `TirageVedette`
  (`niveaux/commun/tirage_vedette.gd`, un par salle, posé par `RegleProjecteurs` : `tirer()` toutes les `duree_vedette` s parmi
  `entites()` = groupes joueur, alliés, ennemis ; pose le statut `vedette.tres`, commande les `Projecteur.suivre(corps)`) ; un boss
  impose sa vedette avec une fonction `vedette_des_projecteurs()` (groupe `BarreBoss.GROUPE`) ; `braquer(corps)` marche jeu figé.
  DEUX ENNEMIS AU MÊME POINT = éjectés à 60 m/s à travers les murs (Godot pousse les deux du même côté ; `platform_floor_layers`
  n'y change rien, essayé) : ne jamais poser deux corps exactement au même endroit. `FiletDeSecurite`
  (`niveaux/commun/filet_de_securite.gd`, posé par `Salle._ready()`, pas en coop) les écarte pendant leur apparition, et ramène un ennemi
  tombé (y < -2 et en chute), ligne « HORS DU SOL » dans le journal ; un ennemi qui se cache exprès sous le sol garde `velocity.y` à 0.
  CARTE DE NAVIGATION : en service 1 à 4 pas APRÈS l'arrivée de la salle ; avant, `map_get_closest_point` donne la même place à tous.
  Les vagues l'attendent (`Salle._attend_la_carte()`, `CarteNavigation.est_prete()`) ; tout ce qui la questionne à l'arrivée aussi.
  Colère du Marché noir : `MarcheNoirBoss._s_enerver()` attend l'état POURSUITE ; `CameraSuiveuse.zoom_voulu` = le zoom où elle va
  (à rendre après une scène, plutôt que `zoom`). Tout nouvel allié qui marche doit appeler `SolMouvant.transporter`.
  ENNEMIS (modèles de l'atelier, étapes 480 à 483 ; les corps provisoires faits en code sont retirés) : « Être remonté » = nœud `Corps/Ressort` (`Ressort`, `acteurs/ennemis/ressort.gd`, réglages
  par scène : `duree`, `duree_vide`, `usure_attaque`, `allure_vide`, `degats_recus_vide`, `bloque_les_coups` ; groupe `ressorts`, `remonter()`) :
  un nouvel automate = une scène avec ce nœud, sans script. Remonteur, Coucou (caché = `BouclierMagique`, étape 627), Illusionniste (`faux`,
  `original`, `copies`), Échassier (`est_au_sol()`), Imitateur (`LanceurSort.sort_lance`), LanceurCouteaux (`SilhouetteCouteaux extends
  FrappeAuSol`), Acrobate (par deux ; `modele_du_partenaire` = le bleu). `ProjectionEnnemi.peut_projeter()` refuse l'Échassier perché, les
  faux Illusionnistes et tout ennemi protégé.
  ANIMATIONS d'un ennemi : `ModeleAnime.changer_de_posture(repos, marche)` (boucles à la place du repos et de la marche, jusqu'au prochain
  changement ; sans rien = posture normale) + `jouer_action()` pour les gestes, le tout dans `_animer_modele(teinte)` APRÈS `super(teinte)`.
  Fiche modifiée en jeu (`anim_touche` selon l'état : Échassier, Diable) : `modele = modele.duplicate()` AVANT `super()` dans `_ready()`.
  BOUCLIER (étape 481) : statut `donnees/statuts/bouclier.tres`, `BouclierMagique` (`acteurs/effets/bouclier_magique.gd`, static : `protege(ennemi)`,
  `donner(ennemi, duree_en_plus)` = faux s'il en a déjà un, `bloque(ennemi, coup)` appelé par `Ennemi.recevoir_coup`, `enlever(ennemi)`).
  `Planetaire extends AutomateTireur` (`_canaliser...` : bouclier donné à un allié), `EtoileFilante extends Projectile` (suit la cible).
  `DiableEnBoite` (étape 483) : `boite` FERMEE / OUVERTURE / OUVERTE / FERMETURE / BRISEE, `est_protege()`. Tout nouvel ennemi protégé : même règle
  (seules `Arme.Partie.CHARGEE` et `SPECIALE` passent et brisent, puis Groggy), et l'ajouter à `ProjectionEnnemi.peut_projeter()`.
  La Veuve de minuit (étapes 506 à 508, règles dans DESIGN.md) : `VeuveMinuit extends Boss` (`acteurs/ennemis/veuve_minuit.gd` = les RÈGLES :
  `couvercle` FERME / OUVERT / DEPLOYE / REFERME, `plafond`, `heures`, `est_protege()`, `dans_le_rouge()`, `patte_de_l_heure()`,
  `_commencer(attaque)` ; SON AVANT (-Z) = LA DIRECTION DE L'AIGUILLE, pas sa tête : `cap`) ; l'IMAGE à part : `CorpsVeuve` (`corps_veuve.gd` :
  corps, cadran du dos, poses, entrée, mort ; ses 10 morceaux = `modeles/creatures/veuve_minuit.glb`, étape 516, avec `grande_aiguille`), `PattesVeuve` (`pattes_veuve.gd` : 12
  pattes en 2 MultiMesh, pas et genoux calculés, aucune animation), `CadranVeuve` (cadran de lumière au sol, `cadran_sol.gdshader`), `GrandeAiguille`
  (`est_a_l_abri(point)`), `PatteAuSol extends FrappeAuSol`. `Attaque.META_RAYON` (meta d'un très gros ennemi) + `Attaque.rayon_de(cible)` : la portée
  des coups et sorts du héros compte son épaisseur (toute nouvelle façon de frapper une zone doit l'ajouter). `Boss.recul_camera` (1,85 pour elle) et
  `Boss.point_a_filmer()` : entrée et colère d'un très grand boss ; `ColereBoss.en_cours`. `SolMouvant.tout_arreter(oui)` : sols à l'arrêt. Essai de chaque
  règle : `systemes/verification/essai_veuve.gd` (lignes « VERIF Veuve ») ; photos : `-- --photos --veuve` (`photos_veuve.gd`).
  Pas de coop dans ces mondes. Banc d'essai : `essai_ennemis.gd` joue chaque ennemi du monde (lignes « ENNEMI », photos `N-ennemi-*`).
  Commandes à l'atelier : 3e partie de `docs/MODELES_DECORS.md` et `docs/MODELES_ENNEMIS.md`.
- L'Échiquier (étapes 509 à 528, règles dans DESIGN.md, histoire dans `docs/IDEES_MONDES.md`) = JUMEAU de la Crypte : `Monde.jumeau` (un CHEMIN),
  tiré par `partie._tirer_les_jumeaux()` (une chance sur deux ; jamais en coop ni pendant les essais de GitHub) ; `Jeu.MONDES_JUMEAUX` = la liste pour Zango,
  le pupitre et les essais.
  `ConstructeurEchiquier extends ConstructeurPleinAir` (chemins, trous d'obus, `SolEchiquier` = tout le damier en UNE forme,
  sous les ronds rouges des attaques), `GrandDecorEchiquier` (repère posé d'après sa boîte `boite_de`, étendards, horizon). Ses 39 pièces =
  `modeles/decors/decor_echiquier.glb`, faites par l'atelier 3D (étape 515) : ne pas les refaire ici. `energie_soleil` 0,35 : ses murs sont presque blancs.
  RÈGLE (étape 510) : `RegleTours` → `TourDeJeu` (`niveaux/commun/tour_de_jeu.gd`, `TourDeJeu.de(noeud)`, `rejouer(camp, temps)`) + `SablierTours` ; `Camp`
  (`acteurs/ennemis/camp.gd`, static : `de(ennemi)` lit sa variable `camp`, `attend(ennemi)`, `pieces()`, `place_libre()`) ; statut `attend_son_tour.tres`
  (`Statut.montre_sur_les_ennemis` faux = pas de texte). ENNEMIS (étapes 511 à 514) : base `PieceEchecs` (`camp` -1 = tiré à l'arrivée, `modele_noir`, `_avant_le_modele()`,
  `AnimationSonne`, `_sonner(duree)`) → `PionGladiateur`, `TourEnChar`, `Augure`, `Destrier`, `Cesar` ; `Imperatrice extends Boss` (mini-boss, a son propre `camp`).
  Toute nouvelle pièce, boss compris : une variable `camp`, et rien faire si `Camp.attend(self)`. `PionTombe` + `Relevement` = relever un pion ; `LumiereAuSol` = cercle ou croix.
  Modèles de l'atelier 3D (étape 525, réglages dans leurs `FICHE.md`) : `DescriptionModele.moments_du_coup` = { animation : moment où elle porte } quand
  un ennemi a plusieurs attaques ; leurs animations `Brise` / `Tombe` / `Chute` montrent elles-mêmes l'objet perdu par terre : ne le cacher qu'à la fin
  (`bouclier_a_terre`, `etendard_a_terre`, `Cesar._laisser_la_litiere()`). Pas de coop.
  BOSS (`donnees/salles/echiquier/boss.tres`) : les Deux Mains (étape 526) = `DeuxMains extends Boss` (le CHEF : invisible, intouchable, pas dans le groupe `ennemis`,
  porte la vie ; `Boss.compte_comme_boss` ; le plateau = `PlateauIncline` + `PieceGlissante` + `CameraSuiveuse.pencher`) + 2 `MainGeante extends Ennemi` (la noire = la
  blanche en échelle -1 ; `Geste`, `obeir(ordre...)`, vie relayée au chef ; couche de collision `Projectile.COUCHE_DES_MAINS` : à ajouter au masque de toute
  nouvelle Area3D qui doit toucher les ennemis). Pièces géantes : `FormesEchecs` (formes faites en code), `FrappePiece` (zone CERCLE / CROIX / COULOIR), `PieceGeante`.
  Gambit (étape 527) = `Gambit extends Boss` (les RÈGLES : `Geste`, `programme`, `ouverte`, `est_protege()`, × 2 de face) + `CorpsGambit` (l'IMAGE) ;
  `PionCrache`, `PageEchiquier extends FrappeAuSol`. Faire apparaître un pion : `PieceEchecs.appeler_un_pion(boss, scene, camp, point)` (static).
  Très grand ennemi qui cache le héros : `CorpsTransparent` (`systemes/visuel/corps_transparent.gd`, `cacher(oui)`). Essais et photos : `-- --photos --echecs`
  (`photos_echecs.gd`) et `--gambit` (`photos_gambit.gd`).
- Personnages du hub en 3D (étape 479) : `ModelePnj` (`acteurs/pnj/modele_pnj.gd`) pose la fiche d'une tenue sur un PNJ et le tourne vers le
  héros proche. Photos de toutes les tenues : `-- --photos --tenues` (`systemes/verification/photos_tenues.gd`, workflow `photos.yml`).
- Héros touché (étape 484) : `EffetTouche` (`interface/effet_touche.gd` + `.gdshader`, 1er nœud du HUD, donc sous le reste), branché sur
  `Joueur.coup_recu` : bords rouges du côté du coup (`_cote_de_l_ecran()`), étincelles `ReactionCoup.etinceler(lieu, point, direction, elements,
  couleur_sans_element)` (static, aussi pour les ennemis) ; tremblement dans `Ressenti.quand_joueur_touche()` (`TREMBLEMENT_RECU_MIN` / `MAX`).
  Un effet plein écran se dessine transparent quelques images au départ (`IMAGES_DE_PREPARATION`), sinon à-coup au 1er usage.
- Effets de l'atelier (étapes 468 à 470) : `TornadeFeu` = `ModeleEffet` `tempete_fuego.glb` (Naissance → Tourne → Fin) + `sol_fuego.glb`
  en `top_level` (reste où elle est née) ; `RayonPlasma` = `rayon_blaster.glb` étiré ; `NuageKirin._montrer_le_pilier()` =
  `pilier_kirin.tscn` + `impact_kirin.tscn` ; ancien dessin gardé si le fichier manque. `ModeleEffet` cache à chaque image les formes
  minuscules (`ECHELLE_INVISIBLE`) : moins de dessins. Photos d'un effet du début à la fin : `-- --photos --monde N --effets`
  (`Photographe.EFFETS`, workflow `photos.yml`). Kits `decor_horlogerie.glb` / `decor_cirque.glb` (étapes 472 et
  496) : 21 et 24 pièces, COMPLETS. Une pièce accrochée au mur est faite pour 4 m : la poser avec
  `GrandDecor._a_la_hauteur_du_mur(chantier, nom, place)`.
- Projectiles de l'atelier (étape 497) : `FormeAtelier` (`systemes/visuel/forme_atelier.gd`, MeshInstance3D : `fichier` + `objet` ;
  `FormeAtelier.lire(chemin, nom)` static, formes partagées) = UN objet d'un .glb qui en contient plusieurs ; couleurs =
  `acteurs/projectiles/matiere_projectiles.tres` en `material_override` (contour fin). Couteaux de `SilhouetteCouteaux` : 9 copies collées.
  Jamais dans `DecorMonde.objets_epars` (milieu du sol) un objet qui ressemble à un tir d'ennemi : `objets_au_sol` (étape 498).
- Effets « juteux » et interface (étapes 485 à 493, 23/12/2026, choix de la personne dans DESIGN.md) :
  `ChiffreDegats.afficher(cible, montant, couleur, coup = false)` : `coup` vrai = un coup direct (grand saut, doré, étoile dès 100 dégâts).
  `CorpsElastique` (`acteurs/joueur/corps_elastique.gd`, `Joueur.elastique`, `rebondir(force)`) ; écrasement des ennemis dans `ReactionCoup`.
  `Ressenti.noir_et_blanc()` (coup final) lu par `EnvironnementReglable`. `CelebrationNiveau.jouer(joueur)` (await, dans
  `Hud._quand_niveau_gagne`, `Hud.fete_en_cours`). `BoutonsElastiques` (nœud d'`Ecran`) anime TOUS les `BaseButton` tout seul ;
  `VolDeCarte.lancer(joueur)` prend `CarteChoix.derniere_choisie`. `EffetTouche.battement_du_coeur()` (static, sous `PART_VIE_BASSE`),
  lu aussi par `PlaqueJoueur` (or et Essence discrets : `_reste_or`, `_vue_or`...).
  Dialogues : `BoiteDialogue.personnage` (fiche `DescriptionModele`) ou `formes` (formes simples) à remplir avant `montrer()` : le
  `PortraitDialogue` (`interface/portrait_dialogue.gd`, SubViewport à part) montre qui parle ; rien = texte seul ; plus de `TEXTE_LONG`
  lettres = sans portrait. Tout nouveau personnage qui parle le remplit.
  Entre deux salles : `Rideau.fermer()` / `ouvrir()` = `PanDeVerre` (`avancee` 0 → 1 → 2) ; `fermer_tout_de_suite()` = image et fondu.
  Photos de tout l'écran : `-- --photos --ressenti` (`systemes/verification/photos_ressenti.gd`, workflow `photos.yml`).
  `hud.gd` est à 996 lignes (PLEIN). Pas de son, pas de couleur par monde, emojis gardés (choix de la personne).
- Lot du 24/12/2026 (étapes 517 à 522, règles dans DESIGN.md) :
  XP de la salle en RÉSERVE (`Experience.reserve`, versée à la fin de la salle : ne jamais donner l'XP d'un combat autrement) ; ralenti final incoupable
  de 1 s (`Ressenti.ralenti_final()`, à attendre avec `Ressenti.attendre_la_fin_du_ralenti()` avant d'ouvrir un écran) ; chiffre d'un coup =
  `ChiffreDegats.afficher_coup(cible, coup)` (couleur de l'élément) ; `partie._offrir_un_bonus_general()`.
  COUP FORT : `Coup.est_fort()` / `Coup.partie_forte(partie, attaque)` (static) = chargée, spéciale ou `Attaque.brise_boucliers` (Fend-terre) : TOUT nouveau
  test « ce coup brise-t-il ? » passe par là, plus jamais par la partie seule.
  À TERRE : `ProjectionEnnemi.faire_tomber(cible, sens)`, `est_a_terre(cible)`, `dans_les_airs()`, `tenir_a_terre(cible, secondes)`, `plaquer(cible)` ;
  un ennemi étourdi tombe tout seul (`Statuts._tomber_ou_monter`) ; `ChuteProjetee` phase BASCULE, `DUREE_AU_SOL` 0,5.
  ÉPÉE : techniques dans `acteurs/joueur/epee/` (`TechniqueEpee` = trace de lame, `TechniqueBond`, `TechniqueCroix`, `TechniqueHarpon`, `TechniqueAssaut`,
  `TechniqueGrace`), effets `TraceLame.poser(...)`, `EntailleSol`, `LameHarpon`. Crochets de `TechniqueCoup` : `tour_du_heros()` (angle du modèle vers l'avant, ignoré si
  le modèle a l'animation du coup ; `tour_en_boule` faux = seulement penché), `rendre_vulnerable()` (à appeler dans `terminer()` : ne jamais « rendre »
  l'ancienne valeur d'`invulnerable`, une roulade pouvait être en cours).
  FOO FIGHTER : `TechniqueFooFighter` (`foo_fighter.tscn`) ; son réglage garde le fichier `prise_de_lutte.tres` (sauvegardes). `ChuteLutte` et `TechniquePrise`
  n'existent plus ; `ChocsPhysiques` n'a plus que `rayon(corps)`.
  FLAQUE : `FlaqueHeros` (`acteurs/sorts/flaque_heros.gd`), enfant de `Resurgence` (groupe `Resurgence.GROUPE`, `garder_dans_l_eau(point)`) ; héros
  piloté, collisions à 0 puis rendues ; `EffetSort.texte_du_bouton()` = texte sous le bouton tactile du sort.
  OBJETS : `ObjetExplosionVictoire`, `ObjetBuveuse` (`part_gagnee(joueur)`), `ObjetOrbeDeplacement` ; spéciales gratuites : `SpecialeOfferte.donner(joueur)` /
  `nombre()` / `depenser()` (3 s). `PoursuiteImposee` n'existe plus.
  LOTERIE : `TheatreLoterie` (scène, rideaux, projecteurs), `SpectacleLoterie` (le tirage, l'annonce du lot).
  Essai de tout ce lot en vrai : `-- --photos --nouveautes` (`EssaiNouveautes`, lignes « ESSAI » du journal, + `PhotosNouveautes`) ; une seule séance :
  `gh api -X POST repos/<dépôt>/actions/workflows/photos.yml/dispatches -f ref=main -f 'inputs[quoi]=--monde 0 --nouveautes'`.
  Animations commandées à l'atelier : `docs/ANIMATIONS_EPEE.md`.
- 2e lot du 24/12/2026 (étapes 529 à 534, règles dans DESIGN.md) :
  `TechniqueVrille` (Saut en vrille : la dernière frappe projette) ; `TechniqueHarpon.proie` = `ProjectionEnnemi.dernier_projete()` d'abord ; Fente et
  Retraite tranchante RETIRÉES. `Resurgence.prend_le_bouton()` ne regarde plus les utilisations (dans l'eau = flaque) ; son dessin = `SourceResurgence`
  (`acteurs/sorts/source_resurgence.gd` + `.gdshader`). `Hud._proposer_niveau()` : le niveau traité = `experience.niveau - niveaux_en_attente`, le sort
  s'améliore dès que `niveau >= 10 × niveau_sort` (jamais d'égalité : on peut gagner plusieurs niveaux d'un coup). `Hud.DELAI_AVANT_CHOIX` 0,45 /
  `DELAI_ENTRE_DEUX_CHOIX` 0,25 ; `hud.gd` est à 998 lignes. Tout sort a 3 niveaux (aussi le Fouet de l'Osa) : un nouveau sort aussi.
  `NiveauxDeSort` (`systemes/progression/niveaux_de_sort.gd`, static : `noter()` appelé par `LanceurSort`, `deja_eu()` ; seulement en partie) ;
  `FicheSort.ouvrir(menu, sort, decrire)` (niveaux 2 et 3, « ??? ») ; `CarteChoix.appui_long_actif` + signal `appui_long` (appui, clic droit, touche du
  sort). `ShurikenToupie extends ShurikenRevenant` (Toupie céleste, `donnees/armes/jet/toupie_celeste.tres`) : arrêt au bout de l'aller, statut « En
  l'air ». Tout ce qui est posé au sol dans le monde 1 passe au-dessus de ses dalles (5 cm). Essai en vrai : `-- --photos --reglages` (`EssaiReglages`).
- 3e lot du 24/12/2026 (étapes 546 à 549, règles dans DESIGN.md) :
  Coup de grâce : `ProjectionEnnemi.juste_debout(cible)` (relevé depuis < 0,35 s), `recoucher(cible)`, `temps_avant_le_sol(cible)` ; `TechniqueGrace`
  tient sa cible à terre jusqu'au coup (`_tenir_la_cible()`), en change si elle disparaît, sinon rend la spéciale. Une technique qui dure tient sa cible
  dans l'état qu'il lui faut, au lieu de le vérifier au départ.
  GOUTTES : toute goutte d'eau est un `ProjectileChercheur`, qui prévient `ObjetChuteGoutte` (Jarre des Danaïdes : `quand_lancee(goutte)`,
  `quand_touche(goutte, corps)` ; comptes en meta sur le héros et sur chaque boss, `_boss_de(corps)`, `_est_protege(boss)`) ; `fait_tomber` = la grosse.
  Prérequis « ET » : `Bonus.element_aussi_requis` (même niveau que `nombre_bonus_element_requis` ; Kirin 2 : Eau 9 et Foudre 9).
  REPOS DES DANAÏDES : `donnees/salles/repos_danaides.tres` (`Partie.type_avant_boss` depuis l'étape 553 : seule porte avant chaque boss de monde, ne compte pas ; petit plan `salle_danaides`), PNJ `acteurs/pnj/danaides/repos_danaides.gd` (`prix()`, `soin(joueur)`,
  groupe `fontaines` = pas de Maudit), décor en code `BassinDanaides` ; `TypeSalle.avec_shopper` = Shopper toujours là. Essai :
  `-- --photos --reglages --danaides` (`EssaiDanaides`).
- Livraison de l'atelier du 24/12/2026 (étapes 537 à 543) :
  SCÈNE DES COMBINAISONS (étape 541) : `CinematiqueCombinaison.declencher(joueur, fiche, acteur)` (`acteurs/effets/cinematique_combinaison.gd`), fiches
  `SceneCombinaison` (`donnees/combinaisons/*.tres` : `a_chaque_fois`, `animation`, couleurs, `titre`, `phrase`, `role`, `combinaison` = le nom
  commun de plusieurs fiches) ; toute nouvelle combinaison a sa fiche et l'appelle quand elle se déclenche. Avec plusieurs combinaisons, une scène par
  combinaison et par salle (étape 607) : ne JAMAIS compter sur la scène pour faire avancer l'effet. Essai : `-- --photos --reglages --deux-combinaisons`.
  Même principe que `ColereBoss` (jeu en pause) : ce que la scène change est rendu dans `_liberer()`.
  `BourrasqueOnde` = nœud « Forme » de l'Onde tranchante (`finir()` appelé par `Projectile._disparaitre()`, `reglages_coop()`).
  PAGE WEB (étape 543) : après l'export, `outils/web/preparer_page.py` (travail « Préparer la page » de `version_web.yml`) donne aux fichiers un nom tiré
  de leur contenu, écrit `version.txt` et ajoute `outils/web/gardien.html` en haut de la page : version périmée → va chercher la neuve ; « webglcontextlost »
  → panneau en français. `PageWeb.noter(etat)` (`systemes/page_web.gd`) dit à la page où on en est ; `PageWeb.coupures()` = les coupures notées (Pause >
  Options > Image). Si une mise à jour de Godot change sa page, `preparer_page.py` s'arrête et rien n'est publié : l'adapter. Essai en quelques secondes :
  `node outils/web/essai_gardien.js <page exportée par Godot>`. `Statistiques.noter_salle()` enregistre la progression à chaque salle.
  MÉMOIRE GRAPHIQUE (étape 542) : `-- --essai-memoire [--monde N] [--tours N]` dans un vrai navigateur (`outils/essais/essai_web.js`, workflow
  `essai_web.yml`) : lignes « CARTE » du journal (images, formes, tampons, mémoire du moteur après chaque lieu). Règles (étape 544) : tout nouveau
  `Sky` a `radiance_size = 1` ; ombre du soleil et finesse de l'écran selon la qualité (`Options.OMBRES`, `Options.NETTETE` →
  `PageWeb.limiter_la_nettete()`, un nombre ENTIER) ; après avoir refait `emoji.ttf`, lancer `outils/polices/alleger_emojis.py` ; pas de nouvelle taille
  d'écriture sans besoin (chaque taille garde ses propres images de lettres). `project.godot` (étape 545) : `gl_compatibility/item_buffer_size` 1024
  (dessin des menus : 21 réserves de 2 Mo avec la valeur de Godot, de 128 Ko depuis l'étape 634) et limites de Jolt réduites (réserve de calcul de la physique).
- Coupures de l'image sur iPhone (étape 550, 25/12/2026) :
  RÈGLE : ne JAMAIS relire la mémoire de la puce graphique pendant le jeu (sur le web, tout le jeu attend, et Safari finit par couper l'image) :
  pas de `bake_mesh_from_current_skeleton_pose()`, `Mesh.surface_get_arrays()`, `get_image()`, `ArrayMesh.create_from` ou `SurfaceTool.create_from` sur
  un modèle chargé, sauf pendant un chargement. Copie figée d'un modèle animé = `PoseFigee.prendre(forme)` (`systemes/visuel/pose_figee.gd` : même
  forme, copie des os). Un effet laissé plusieurs fois par seconde RESSERT (réserve), il n'est pas refabriqué.
  BOÎTE NOIRE : `BoiteNoire` (`systemes/boite_noire.gd`, web seulement, créée par `Jeu`) dit à la page ce qui se passe (`PageWeb.noter_evenement()`) ;
  `gardien.html` garde les 60 derniers événements, le rythme des 12 dernières secondes et les comptes de la puce ; bouton « Copier le rapport » du
  panneau de coupure et de Pause > Options > Image (`PageWeb.dernier_rapport()`). `WEBGL_provoking_vertex` y est réglé sur le premier coin (moins de
  travail pour Safari).
  ESSAIS : `-- --essai-combat [--monde N] [--arme X] [--coups a,b] [--sans sorts,cartes] [--grace]` (`essai_combat.gd`, combat sans fin joué tout seul) ;
  workflow `essai_safari.yml` (à la main, vrai Safari sur Mac, iPhone simulé, ou Chrome : `outils/essais/essai_safari.js`, lignes « RYTHME », « LECTURES »,
  « IMAGE COUPÉE ») ; les machines Mac peuvent se faire attendre longtemps, Chrome part tout de suite.
- Coupures de l'image, la vraie cause (étape 556) :
  RÈGLE : rien de ce qu'on garde sur l'appareil (`user://`) pour aller plus vite ne doit GROSSIR sans fin : toujours une limite, et un tri par lieu
  ou par version. Un essai sur un appareil neuf ne voit pas ce genre de défaut : `essai_safari.js --avant "<arguments>"` joue d'abord une première
  séance (entrée `avant` du workflow), puis `--essai-combat --rencontres` (la Loterie et le Frère de sang entre deux combats).
  Un matériau 3D de plus = environ 4 à 8 programmes sur la puce. `gardien.html` : les 4 programmes « par défaut » de Godot 4.7 deviennent vides (reconnus
  à leurs premières lignes, `PAR_DEFAUT` ; à vérifier à chaque changement de version de Godot : « dessins avec eux » doit rester à 0 dans l'essai), et
  les textes des shaders sont rendus dès que le programme est fait. `project.godot` : `driver/depth_prepass/enable.web=false` (Safari cache le nom de
  la puce, donc Godot dessinait tout deux fois).
- Lot du 25/12/2026 (étapes 551 à 555, règles dans DESIGN.md) :
  `Attaque.rayon_autour` (un rectangle qui touche AUSSI tout autour du lanceur, Fend-terre ; dessiné par `VisuelArc`). `ObjetCendre.part_gagnee(joueur)`
  (Cendre de grâce ; un boss = `Boss.compte_comme_boss()` / mini-boss, jamais une créature du groupe `invocations`). Éclairs de Kirin :
  `donnees/attaques/eclair_kirin.tres`. Avant le boss : `partie.gd`, `type_avant_boss` (lignes « VERIF repos avant le boss »).
  EN L'AIR : `TechniqueEnLAir.soulever(ennemi, statut, en_plus, de_combien = 1 m)` (static) = LA façon de mettre en l'air (passe par
  `ProjectionEnnemi.peut_projeter()`). Étape 559 : le corps monte pour de vrai (`ProjectionEnnemi.soulever()` → `ChuteProjetee` phase SOULEVE, puis
  REBOND / AU_SOL : il finit à terre) ; `ProjectionEnnemi.hauteur_de(cible)` = sa hauteur (0 au sol) : tout effet posé SUR un ennemi doit l'ajouter.
  Un coup à plusieurs frappes ne monte qu'une fois (liste `souleves`, `de_combien` 0 ensuite). Tout statut « En l'air » posé autrement le soulève
  aussi (`EnLAir.soulever_si_besoin`, appelé par `Statuts`) ; `EnLAir` ne dessine que l'ombre au sol. `EffetAtelier.hauteur_trace`.
  Essai : `-- --photos --reglages --en-l-air` (`EssaiEnLAir`). Éclairs du Plasma : `ArcsPlasma` (`acteurs/effets/arcs_plasma.gd`, dans l'aura).
  Techniques du Taijutsu : `TechniquePoingEclair`, `TechniqueDragon`, `TechniqueBicyclette` (elles héritent de `TechniqueEpee` pour ses outils),
  `TechniqueLotus`. Crochet `TechniqueCoup.vrille_du_heros()` (tour sur son axe vertical, 5e argument de `ModeleAnime.pivoter_en_avant`) ; avec
  `TechniqueEpee.animer_le_coup_sans_l_atelier(nom, geste)`, la vrille et le geste de secours s'arrêtent dès que l'animation de l'atelier existe.
  `TraitLumineux.arc_electrique()` : éclairs qui se voient sur un sol clair (couleur franche, sans boule au bout).
  PORTER un ennemi : `ProjectionEnnemi.porter(cible, vers, levee, angle, vrille)` à CHAQUE image (0,15 s sans ordre = il retombe tout seul), puis
  `lacher()` ou `plaquer()`. Essai de tout ce lot : `-- --photos --reglages --lotus` (`EssaiLotus`). Commande : `docs/ANIMATIONS_TAIJUTSU_2.md`.
- Étape 562 : un `TexteEcran` se cache tout seul pendant une pause (`NOTIFICATION_PAUSED`), sauf en `PROCESS_MODE_ALWAYS` (scènes jouées jeu figé).
  Avant d'ouvrir une fenêtre de choix, attendre la fin d'un titre (`SpectacleLoterie.attendre_la_fin_du_titre()`), jamais une durée. Essai des
  enchaînements : `-- --photos --reglages --combos` (`EssaiCombos`, lignes « COMBO » : dégâts, hauteur, part du temps où l'ennemi est malmené ;
  ajouter un combo = une ligne de `COMBOS` ; `--seulement-combos` pour eux seuls).
- Étapes 563 à 566 (25/12/2026, règles dans DESIGN.md) : Shuriken explosif = `TechniqueDoubleShuriken` (`acteurs/joueur/jet/`, lance elle-même :
  crochet `TechniqueCoup.lance_les_tirs()` = vrai → `CombatJoueur` ne lance rien) + `ShurikenExplosif extends Projectile` (phases VOL / PLANTE /
  EXPLOSE ; le second suit `premier`, qui reste caché après son explosion : c'est lui l'horloge des 0,3 s ; groupe `pieges`). RUSH =
  `TechniqueRush extends TechniqueEpee` (`acteurs/joueur/taijutsu/technique_rush.gd`, ATTENTE / COURSE / ELAN / FINI). Un nouvel instant d'animation de
  l'atelier = `DescriptionModele.moments_du_coup` dans les 13 fiches du héros (celles qui citent `taijutsu.glb`). Essai : `-- --photos --reglages --rush`
  (`EssaiRush`, lignes « ESSAI » + trois combos). Étape 567 : animations de l'atelier (`modeles/animations/jet.glb`, dans
  `animations_en_plus` des 13 fiches ; prochaines animations de cette arme : dans CE fichier) ; le second shuriken part de la main gauche
  (`TechniqueDoubleShuriken.main_gauche`) ; `Taijutsu_Poing_Canon` = le poing SAUTÉ (ne pas soulever le héros en plus), l'ancien geste =
  `Taijutsu_Poing_Final` (Poing final de la Rafale, secours du Foo fighter).
- Lot du 25/12/2026 (4) (étapes 569 à 573, règles dans DESIGN.md) :
  `Joueur.cloue` (Foo fighter) : le héros ne bouge pas, ne roule pas, ne prend ni coup, ni dégât de malus, ni nouveau malus : tout nouveau « peut-il
  être déplacé / blessé ? » le teste. `ObjetRechargeCombo` (Tambour de Raijin, écoute `frappe_lancee`). Invocation qui part au bout d'un moment :
  l'ajouter à `PresencesInvocations.du_heros()` (carré du temps restant, `StatutsHeros`). `TechniqueTigre extends TechniqueRush`
  (`technique_tigre.gd`, glissade + `TraceGlissade`). Étape 574 (atelier) : geste `Taijutsu_Charge_Tigre`, et `scene_tigre` = `EffetAtelier`
  `tigre_rugit.tscn` posé par `_donner_le_coup()` à l'échelle `CombatJoueur._echelle_zone()`. Essai : `-- --photos --reglages --rugit` (`EssaiRugit`).
  BARRE DE BREAK : `BarreBreak` (`acteurs/ennemis/barre_break.gd`, nœud posé par `Boss._ready()`, `de(ennemi)`, `est_brise(ennemi)`) écoute
  `PointsDeVie.degats_subis(montant, force_break)` : TOUTE nouvelle façon de blesser un ennemi passe la force en 2e argument de `subir_degats()`
  (`BarreBreak.force_du_coup(coup)` / `force_du_statut(statut)` : 2 pour une chargée ou la Brûlure, sinon 1). Tout nouveau boss qui ne peut pas
  toujours tomber, ou qui tombe à sa façon : `peut_etre_brise()` (faux = la barre vide attend), `tomber_brise(duree)`, `barre_de_break_active()` ;
  `quand_il_se_releve()` lance la colère retenue. Dessin : `BarreBoss` (sous la vie). Essais : `-- --photos --reglages --break` (`EssaiBreak`, un
  break par boss : y ajouter tout nouveau boss) et `--tigre` (`EssaiTigre`).
- Lot du 28/12/2026 (étapes 575 à 584, règles dans DESIGN.md) :
  OBJETS RARES : `Objet.rare` → `Objet.chance_de_sortir(bonus)` (0,25), lu par `CatalogueBonus.tirer()`. `ObjetForceBreak` (Enclume d'Héphaïstos),
  `ObjetSoinSpeciale` (Lotus des naïades). `Attaque.force_break` (Embrasement 2). BREAK : `BarreBreak.quand_coup_recu(cible)` = + 0,1 s par coup reçu
  brisé ou étourdi (2 s au plus) ; `Salle.FACTEUR_VIE_BOSS_MONDE` 1,3 (la Veuve et le Marché noir : PV exacts dans leur scène).
  « Bloqué » : TOUT nouvel ennemi protégé l'écrit par `ChiffreDegats.afficher_bloque()`. `Coup.brise_tout` (flèche de The Lover) passe les boucliers :
  jamais contre un boss.
  SOL : `Salle.rectangles_du_sol(noeud)`, `Salle.garder_sur_le_sol(noeud, point)`. Très grande zone au sol = `ZoneRonde` (coupée au bord de la salle).
  SORTS : `EffetSort.place_libre(depart)` (où le héros repose les pieds) et `vrille_du_heros()` ; un sort ne réutilise JAMAIS un nom de son parent
  (Godot refuse alors le script : `ruee_orage.gd`, étape 584). `LanceurSort.sort_relance` = le bouton pris par un effet en cours (les compagnons
  viennent). `Intangible.est_intangible(joueur)` (statut avec `intangible_en_combo`, Surcharge 3). `Machoires` (gueule qui claque, signal `mord` ; flaque
  et Maudit) ; `FlaqueHeros` passe sous les murs. `Envol` : `facteur_malmene` 3 (à terre ou en l'air).
  INVOCATIONS : `ChasseAme` (qui Âme sœur attaque ; `tir_pour()` = ses traits traversent les petits ennemis si elle vise un boss) ; `Provocation` = le
  CHARME de The Loved (`marche(ennemi, delta)` appelé par `Ennemi`, statut `charme.tres`) ; `DernierBattement` (son explosion).
  JET : `TechniqueCorbeaux` + `CorbeauTranchant` + `SolTranche` ; `TechniqueTenChiJin` (choisit CIEL / TERRE / HOMME) + `KunaiCiel`, `SabreGeant`,
  `CoupeEcran.jouer()`, `ShurikenRoue`. `TechniquePoingCanon`. Commande : `docs/ANIMATIONS_CORBEAUX.md`.
  M LE MAUDIT : `acte` 1 à 3, `_choisir_une_grande()`, effets dans `acteurs/effets/maudit/` (`GueuleMaudite`, `FaucheMaudite` + `FantomeMaudit`,
  `EclipseMaudite`), `annuler()` = l'arrêter ; il fait son entrée 2,8 s même dans la salle d'essai (un essai attend `temps_apparition` <= 0).
  SCÈNES des combinaisons : après `CinematiqueCombinaison.PATIENCE` (1,2 s), elles n'attendent plus que le strict nécessaire.
  Essais : `-- --photos --reglages` avec `--maudit`, `--jet`, `--sorts`, `--scenes` ou `--break`. Menu du maître d'armes : `docs/IDEES_MENU_ARMES.md`.
- Menu du maître d'armes (étapes 585 à 588, règles dans DESIGN.md) : `MenuArmes` (`interface/menu_armes.gd`, `Case` COUP_1 … SORT, `montrer_la_case()`,
  `cartes` mises à jour sur place par `_actualiser()`), en haut `BandeauEquipement` (cadre d'or « Combo » dessiné dans son `_draw()`, étape 589), « Mes sets » = `ListeSets` + `SetsEnregistres`
  (`systemes/progression/sets_enregistres.gd`, static, section « sets » de la sauvegarde, 6 places, chemins des fichiers) ; `BoutonSur` = bouton qui demande
  « Sûr ? » ; textes d'un coup = `TextesArmes`. ÉTIQUETTES : `Attaque.effets` (cases à cocher `EFFET_...`) et `Attaque.demande`, à REMPLIR pour tout
  nouveau coup. APPUI LONG : `FenetreCoup.jouer(menu, attaque, arme)` (`extends FicheSort`) → `TheatreCoup` (`systemes/visuel/theatre_coup.gd`, monde à
  part, aucune règle du jeu) qui suit une fiche de `ScenesDesCoups.FICHES` (clé = `Attaque.nom`) : tout nouveau coup qui n'est pas un simple coup sur
  place a la sienne (renommer un coup = renommer sa clé). Vérifié par `VerifierCoups` (lignes « VERIF coups », « VERIF sets »). Essais :
  `-- --photos --reglages --menu-armes` (+ `--theatre` : chaque coup en 4 images).
- 2e lot du 28/12/2026 (étapes 590 à 594, règles dans DESIGN.md) :
  ÉNERGIE : `Endurance` (`acteurs/joueur/endurance.gd`, `joueur.endurance` : `permet(cout)`, `depenser(cout)`, `refuser()`, `lethargie`, `attente()`) ;
  dessin = `BarreEndurance` (créée par `PlaqueJoueur`). Un sort ne coûte RIEN (étape 608, demande du 29/12/2026 : `Sort.energie()` et `cout_energie`
  RETIRÉS, ne pas les remettre). Toute nouvelle action qui doit fatiguer le héros : `permet()` avant, `depenser()` quand elle part.
  Étape 605 : tout coup d'arme coûte `Attaque.energie()` = dégâts × `nombre_frappes` × `nombre_projectiles`, payé par `Endurance.payer_le_coup()` quand il
  frappe : si une TECHNIQUE fait d'autres dégâts que ça, écrire `Attaque.cout_energie` (vérifié par l'essai `-- --photos --reglages --cout-des-coups`, qui
  mesure les deux). Étapes 608 et 609 : on n'en paie que la MOITIÉ (`PART_SPECIALE`, `PART_COUP`) ; `Endurance.cout_du_coup(attaque, speciale)` = LE prix, à lire
  partout, aussi pour un texte (`TextesArmes.decrire(attaque, true)`) ; `cout_energie` et `cout_energie_entre` (coût qui change, Ten-Chi-Jin) s'écrivent ENTIERS.
  `duree_lethargie` = 4 s, quelle que soit la barre. `Attaque.energie_rendue_si_victoire` (Coup de grâce) : `Endurance.quand_ennemi_vaincu()`, appelé par
  `Joueur.notifier_ennemi_vaincu()` (solo : avant de payer ; coop : après, on rend). `Endurance.agrandir()` = `ObjetEnergieMax` (Pile de Volta). 
  Un essai qui frappe en boucle appelle `joueur.endurance.remplir()` à chaque image, sinon il finit en léthargie.
  PROTÉGÉ : `ProtectionEnnemi.est_protege(ennemi)` = LA réponse pour tous les boucliers (dalle, pion, magique, boîte, cadran...) ; rien ne fait tomber,
  ne projette ni ne soulève un ennemi protégé. Un nouvel ennemi protégé : une fonction `est_protege()` suffit.
  À TERRE : `ObjetDegatsATerre.facteur(joueur, ennemi)` (Talon d'Achille ; coups et malus). Coup de grâce refusé tant que `dans_les_airs()`.
  ÉCHO DES RUINES : `EchoRuines.court_circuit(depuis)` appelé par `StatueEcho._mourir()` (pas si `brisee_par_l_echo`), `TraitDeRune`
  (`acteurs/effets/trait_de_rune.*`, décor seul). Commande : `docs/MODELES_ECHO_RUINES.md`. Essai : `-- --photos --reglages --energie` (`EssaiEnergie`).
- 3e lot du 28/12/2026 (étapes 595 à 600, livraisons de l'atelier, règles dans DESIGN.md) :
  PORTES DES BOSS : `PorteMonde.du_boss(scene)` → pièce `porte_` + nom du fichier de la scène du boss (`modeles/decors/portes_boss.glb`) : tout nouveau boss de
  monde commande la sienne (sinon la porte du monde). `partie.boss_tire` est tiré à l'ouverture de la porte → `Salle.boss_impose`.
  ZONES AU SOL : toute zone qui montre où un coup tombe a la matière `MateriauZone` (`systemes/visuel/materiau_zone.gd`, `zone_lumiere.gdshader` : `part()`,
  `rectangle()`, `croix()`, `unie()` ; `avancement` 0 à 1 = le front, `eclat`) ; `VisuelArc.montrer(..., avancement)`. FEUX : `ZoneElement.modele_feu` /
  `rayon_du_feu`, 26 au plus à la fois (`FEUX_MAX`). `ModeleEffet.enchainer(debut, boucle)`, `creer_a_cote(porteur, chemin)`, `finir()`.
  ÉLÉMENTS : `CoupsElementaires` (nœud du héros ; `habiller(projectile)` ; niveau en meta `NIVEAU` : 2 = sillage, dès la 1re carte d'élément du COMBO, `allumer_le_sillage()`, étape 603) : un nouveau coup de
  PIED s'ajoute à `QUI_FRAPPE`, un projectile qui a déjà son effet à `SANS_ENVELOPPE`. `MalusElementaires` (nœud de chaque ennemi, lit ses statuts tout
  seul ; `voile_de()`). `TechniqueCoup.dessine_sa_trace()` vrai = la zone au sol du coup se fait discrète. `SilhouetteNeon.laisser_neon()`.
  Essais : `-- --photos --reglages --livraison` et `--portes a` / `b` (`EssaiLivraison`). `ennemi.gd` : 998 lignes (PLEIN).
- Étapes 601 et 602 (28/12/2026, atelier) : pylône de l'Écho = `StatueEcho` + fiche `pylone_echo.tres` (`_montrer_les_fissures()` branché sur
  `points_changes` : `Fissure_n` puis posture `Repos_fissure_n` ; `ECLATS` cachés jusqu'au 1er coup) ; anneaux = `EffetAtelier` `court_circuit.tscn`, geste
  `Echo_Court_circuit` (`EchoRuines._animer_modele()` l'empêche d'être remplacé par le geste « touché »). SOL du Glacier : plaques `sol_taniere_*` de 4 m
  (`ConstructeurDecor._paver()` tourne la dalle AVANT de l'étirer : garder cet ordre), restes = `DecorMonde.objets_epars`. Un sol de monde doit rester assez
  sombre ou assez neutre pour que les zones de danger s'y voient. Essais : `-- --photos --reglages --pylones` et `--taniere` (`EssaiTaniere`).
- Étape 606 (28/12/2026) : `Monde.ennemis_tardifs` + `salle_de_tous_les_ennemis` (5) → `Salle.ennemis_absents` → `Salle.ennemis_possibles()`. Un nouvel ennemi
  de monde : l'ajouter aux listes `TypeSalle.ennemis`, et décider s'il est tardif (environ 60 % des sortes avant la 5e salle ; lignes « VERIF ennemis »).
- Lot du 30/12/2026 (étapes 612 à 619, règles dans DESIGN.md) :
  ESQUIVE PARFAITE : `EsquiveParfaite` (`acteurs/joueur/esquive_parfaite.gd`, `Roulade.esquive`) = un LEURRE laissé 0,2 s au départ de la roulade, groupe
  `EsquiveParfaite.GROUPE`. TOUTE nouvelle attaque d'ennemi qui cherche le héros parcourt `EsquiveParfaite.GROUPES` (joueur, alliés, leurre), pas seulement `joueur` (sauf la
  lave, le feu et ce qu'une roulade n'évite pas). `Endurance.rendre(quantite)` ; `Ressenti.esquive_parfaite()` ; `TexteEcran.eclat()` = un mot bref en l'air.
  RÉPIT : `Joueur.PROTECTION_APRES_COUP` (0,5 s) posé par `recevoir_coup` (coups de plus de 0 dégât). Un essai qui frappe le héros en boucle doit en tenir compte.
  FEU AU SOL : `FeuAuSol` (`acteurs/effets/feu_au_sol.gd` : `ajouter_un_rectangle()`, `ajouter_un_rond()`, `hostile` = liseré rouge, `s_eteindre()`) = le dessin
  de TOUTE zone de feu qui dure ; elle donne sa forme exacte, jamais un rond dans un rectangle. `FLAMMES_EN_TOUT` 480.
  COULEURS D'UN SHADER : en rendu Compatibility (Godot 4.7), ce qu'on écrit dans `ALBEDO` et `EMISSION` est lu « comme à l'écran » (sRGB, comme dans le sélecteur de
  couleurs) : Godot le rend linéaire après. Les facteurs d'un .glb (`emissiveFactor`) sont LINÉAIRES : les convertir avant de les recopier (sinon l'orange devient rouge).
  CARTES PRÉCIEUSES : `CarteChoix.precieuse = Objet.est_rare(contenu)`, à écrire partout où l'on crée la carte d'un objet ; dessin = `ParurePrecieuse`.
  `Attaque.energie_gagnee_si_victoire` ; `Sort.statut_renforce` + `cumuls_max_en_plus` (tant que le sort est équipé, `Statuts._cumuls_max_pour`).
  Essai : `-- --photos --reglages --lot-30 combat` ou `feux` (`EssaiLot30`).
- 2e lot du 30/12/2026 (étapes 620 à 630, règles dans DESIGN.md) :
  CARTES : `ParureCarte` = toutes les cartes, `ParurePrecieuse` = les rares ; `CarteChoix.barree` = grosse croix rouge.
  `RafaleTenue` (nœud `Joueur.rafale`) : `est_plante()` = plus aucun recul ni poussée ; `renforcer(coup)`. Tout nouveau « peut-il être déplacé ? » le teste, comme `Joueur.cloue`.
  `BarreBreak.entamer(part)` = vider une part de la barre sans coup. `Projectile.bute_par_le_milieu` = un tir très large ne bute que par son milieu (il longe les murs).
  FLAQUE : `MorsureFlaque` (`degats_morsure`, `intervalle_morsure` de `Resurgence`) = les règles, `GueuleFlaque` (étape 632) = le dessin : la flaque elle-même saute
  et mord ; `EffetSort.voile_du_heros()` = couleur du héros pendant un sort.
  SCÈNES DES COMBINAISONS : décor d'une fiche = `SceneCombinaison.pieces` (`PieceDeScene` : fichier de l'atelier, moment, place, cercle, `ouverture` = arc vide côté caméra,
  `teinte`), monté par `DecorCombinaison` ; caméra = `zoom`, `descente`, `biais` ; scènes en même temps = une file (groupe `GROUPE_FILE`).
  MÉMOIRE DU JEU SUR LE WEB : `gardien.html` réserve `RESERVE` Mo au lancement (200 : ce que deux tours des 7 mondes demandent, étape 631 ; `hyper_reserve` dans la page : « non » = ce téléphone a refusé, plus jamais essayé). Si l'essai
  web montre que la mémoire grandit encore en pleine partie, augmenter `RESERVE`. Une page fermée par le téléphone est reconnue au retour (`#relance`).
  Ce que chaque morceau du jeu pèse : workflow `essai_place.yml` (`outils/essais/mesurer_memoire.gd`, lignes « PLACE »).
  Essai : `-- --photos --reglages --lot-30b regles`, `cartes` ou `scenes` (`EssaiLot30b`).
- MÉMOIRE DU JEU SUR LE TÉLÉPHONE (étape 631 ; un iPhone ferme la page quand elle prend trop de place ; la mémoire du jeu ne fait que grandir, jamais rétrécir) :
  RÈGLE DES TEXTES : un `Label` ou un `RichTextLabel` qui va à la ligne (`autowrap_mode`) et qui n'a pas encore de largeur (menu fermé, onglet caché, nœud pas encore
  rangé) est coupé LETTRE PAR LETTRE : les 200 fiches du Lexique prenaient ainsi 80 Mo dans chaque lieu. Donc : une longue liste de textes ne se crée que
  quand on la regarde, se vide quand on la ferme (`Inventaire._suivre_le_lexique()`), et chaque texte reçoit `size.x` AVANT `text`.
  `Rangement.changer_de_lieu()` (`systemes/visuel/rangement.gd`) lâche les modèles et décors gardés de l'ancien monde : toute nouvelle liste `static` qui garde des
  modèles, formes ou matières y est ajoutée. `Brouillons.tout_lire_et_rendre()` (`systemes/brouillons.gd`, au lancement) : lit tous les scripts, puis rend leurs
  brouillons ; seulement avec NOTRE MOTEUR : `outils/moteur/` (`reglages.txt` = ce qu'on garde de Godot, `moins_de_memoire.patch`), fabriqué par `moteur_web.yml` (gardé en
  réserve tant que ce dossier ne change pas), mis à la place de celui de Godot à chaque export web ; s'il manque, celui de Godot sert (ligne d'avertissement). Une fonction de Godot
  absente sur le web seulement = un module retiré dans `reglages.txt`. Nouvelle version de Godot : adapter le patch, puis relancer les essais.
  LES LETTRES (étape 634) : Godot garde un dessin de chaque lettre par police, par TAILLE et par contour, dans la mémoire du jeu ET sur la puce, sans jamais les
  rendre. Donc : reprendre une taille déjà utilisée ; pas de taille au-dessus de 64 (agrandir par `pixel_size` ou `scale`) ; emojis = un seul dessin pour toutes
  les tailles (`Ecran.TAILLE_EMOJIS`, jamais plus de 32) ; `Lettres.rendre()` (`systemes/visuel/lettres.gd`) à chaque changement de lieu.
  UN GRAND MENU rend ses cartes en se fermant (`_vider_la_liste()`) et les refait à l'ouverture ; `CarteChoix.LARGEUR_DE_DEPART` = largeur
  donnée aux textes d'une carte avant leur texte. Lexique : `FicheLexique` n'écrit que les fiches à l'écran. Un `.glb` d'animations seules s'importe en
  `animation_library`. `project.godot` : réserve de Jolt 4 Mo, 2048 contacts (aucun corps qui roule librement dans le jeu : à revoir si on en ajoute).
  Mesurer : workflow `essai_moteur.yml` (à la main) : `quoi` = `["chrome"]` (lignes « PLACE », « GRANDIT », « CARTE », « LETTRES » ; `jeu` = `--essai-memoire --tours 2`, ou `--detail`
  = les grands menus) ou `["tas"]` (lignes « TAS » : la mémoire famille par famille) ; vrai Safari : `essai_safari.yml`, lignes « EMPREINTE ».
- **ABANDONNÉ (la personne, 25/12/2026) : les idées de nouveaux combos** (spéciale au milieu du combo, « le combo se souvient »...) : ne plus les
  proposer. `docs/IDEES_COUPS.md` ne garde que les mesures.
- `trait` est un MOT RÉSERVÉ de Godot 4.7 : jamais comme nom de variable (gdparse ne le voit pas ; erreur
  « Expected loop variable name » / « Could not parse global class » à l'ouverture, étapes 261 et 263).
- Jamais de liste de son PROPRE type dans un script (`Array[Element]` dans `element.gd`, `Array[Bonus]`
  dans `bonus.gd`) : Godot ne peut plus libérer ce script (« resources still in use at exit » à la
  construction web). Écrire `Array[Resource]` et convertir avec `as` (voir `Element.composants`,
  `Bonus.bonus_incompatibles`). Un simple `var x: Bonus` dans `bonus.gd` ne pose pas de problème.
- Après une grosse mise à jour (beaucoup de nouveaux `class_name`), rappeler de FERMER Godot avant le Pull
  et de le rouvrir après : sinon Godot peut ne pas connaître les nouvelles classes au premier lancement.

## Vérifications avant chaque commit
- Syntaxe GDScript : `gdparse` et `gdlint` (paquet PyPI `gdtoolkit`, à installer dans un venv).
- Scènes : vérifier que chaque `SubResource`/`ExtResource` est défini avant d'être utilisé
  et que chaque `parent=` désigne un nœud existant.
