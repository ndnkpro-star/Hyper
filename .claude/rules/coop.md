---
paths:
  - "systemes/reseau/**"
  - "acteurs/joueur/coequipier.gd"
  - "acteurs/joueur/joueur_distant.gd"
  - "acteurs/projectiles/projectile_distant.gd"
  - "acteurs/effets/orbe_distante.gd"
  - "interface/panneau_coop.gd"
  - "interface/ceremonie.gd"
---

# Le jeu à deux en ligne : serveur, miroirs, reflets, bilan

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
- Cérémonie des meilleurs (coop) : `BilanCoop` (`systemes/reseau/bilan_coop.gd`, nœud enfant de l'autoload :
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
