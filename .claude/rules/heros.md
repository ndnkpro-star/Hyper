---
paths:
  - "acteurs/joueur/**"
  - "systemes/combat/**"
  - "donnees/armes/**"
  - "acteurs/projectiles/**"
  - "acteurs/effets/trace_lame*"
  - "acteurs/effets/trace_glissade*"
  - "acteurs/effets/lame_harpon*"
  - "acteurs/effets/entaille_sol*"
  - "acteurs/effets/sabre_geant*"
  - "acteurs/effets/sol_tranche*"
  - "acteurs/effets/poussiere_projection*"
---

# Le héros, ses armes, ses coups, ses techniques, son énergie, ses projectiles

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
- Les ressources (`epee.tres`, attaques des ennemis) sont partagées entre toutes les instances :
  le joueur travaille sur une copie de son arme (`Arme.copier()`, appelée dans `combat_joueur.gd`).
- Micro-pause plus douce pour une attaque : `Attaque.facteur_ressenti` (Éclair 0,6), lu par `Ressenti`.
- Vitesse d'attaque du joueur : lire la propriété `Joueur.facteur_vitesse_attaque` (statuts × objet
  Transformateur `ObjetVitesseAttaque`, `Joueur.part_vitesse_en_vitesse_attaque` × vitesse de déplacement).
- Roulade : `cout` × `facteur_cout` = son énergie (étape 594, objet `ObjetCoutRoulade`), `avancee()` (0 à 1),
  `facteur_invulnerabilite` (objet `ObjetInvulnerabiliteRoulade`, Voile du zéphyr ; au-delà de la roulade,
  `invulnerabilite_apres`) ; vraie roulade du
  modèle si `Roulade.roulade_complete` (`BonusGeneral.roulade_complete`, Souplesse) : `ModeleAnime.pivoter_en_avant(angle,
  hauteur)` (tourne le .glb autour d'un point, `TAU` = un tour ; 0 = remis droit), appelé par `Joueur._animer_modele()`.
- Spéciale à tout moment (sauf en roulade) : `CombatJoueur._lire_commandes()` la lance dès `_speciale_prete()`
  (`_lancer_speciale()` finit d'abord une Traversée) ; `Arme.speciale_coupe_combo` / `SpecialeArme.coupe_combo`
  RETIRÉS. Visée de l'attaque chargée à projectile : `CombatJoueur._viser_pour_la_chargee()`. Danse des ombres
  (`traverse_tout`) : `cible_traversee` (avant, cône puis tout autour) → `_retourner_apres_traversee()`.
- Protection après une montée de niveau : `Joueur.protection_restante` (`PROTECTION_APRES_NIVEAU` 0,5 s, posée par
  `Hud._fermer_choix()`).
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
- Charge animée : `Attaque.animation_charge` / `animation_charge_tenue` (Tourbillon de l'épée) → `GesteCharge`
  (`acteurs/joueur/geste_charge.gd`, RefCounted gardé par `Joueur.geste_charge`, `suivre()` dans `_animer_modele()` :
  charge calée sur `_duree_charge`, puis tenue en boucle) ; coop : `Reseau.partager_geste(animation, tour, duree)`.
  Animations du héros relivrées : `modeles/animations/epee.glb` (fiches du héros) et `taijutsu.glb` (+ `Taijutsu_Ippon`,
  Prise de lutte). Saut en vrille = coup du combo de l'épée (`donnees/armes/epee/saut_en_vrille.tres`, 1 100 utilisations).
- COUP FORT : `Coup.est_fort()` / `Coup.partie_forte(partie, attaque)` (static) = chargée, spéciale ou `Attaque.brise_boucliers` (Fend-terre) : TOUT nouveau
  test « ce coup brise-t-il ? » passe par là, plus jamais par la partie seule.
- ÉPÉE : techniques dans `acteurs/joueur/epee/` (`TechniqueEpee` = trace de lame, `TechniqueBond`, `TechniqueCroix`, `TechniqueHarpon`, `TechniqueAssaut`,
  `TechniqueGrace`), effets `TraceLame.poser(...)`, `EntailleSol`, `LameHarpon`. Crochets de `TechniqueCoup` : `tour_du_heros()` (angle du modèle vers l'avant, ignoré si
  le modèle a l'animation du coup ; `tour_en_boule` faux = seulement penché), `rendre_vulnerable()` (à appeler dans `terminer()` : ne jamais « rendre »
  l'ancienne valeur d'`invulnerable`, une roulade pouvait être en cours).
  FOO FIGHTER : `TechniqueFooFighter` (`foo_fighter.tscn`) ; son réglage garde le fichier `prise_de_lutte.tres` (sauvegardes). `ChuteLutte` et `TechniquePrise`
  n'existent plus ; `ChocsPhysiques` n'a plus que `rayon(corps)`.
- Animations commandées à l'atelier : `docs/ANIMATIONS_EPEE.md`.
- 2e lot du 24/12/2026 (étapes 529 à 534, règles dans DESIGN.md) :
  `TechniqueVrille` (Saut en vrille : la dernière frappe projette) ; `TechniqueHarpon.proie` = `ProjectionEnnemi.dernier_projete()` d'abord ; Fente et
  Retraite tranchante RETIRÉES.
- `ShurikenToupie extends ShurikenRevenant` (Toupie céleste, `donnees/armes/jet/toupie_celeste.tres`) : arrêt au bout de l'aller, statut « En
  l'air ».
- Coup de grâce : `ProjectionEnnemi.juste_debout(cible)` (relevé depuis < 0,35 s), `recoucher(cible)`, `temps_avant_le_sol(cible)` ; `TechniqueGrace`
  tient sa cible à terre jusqu'au coup (`_tenir_la_cible()`), en change si elle disparaît, sinon rend la spéciale. Une technique qui dure tient sa cible
  dans l'état qu'il lui faut, au lieu de le vérifier au départ.
- `BourrasqueOnde` = nœud « Forme » de l'Onde tranchante (`finir()` appelé par `Projectile._disparaitre()`, `reglages_coop()`).
- Lot du 25/12/2026 (étapes 551 à 555, règles dans DESIGN.md) :
  `Attaque.rayon_autour` (un rectangle qui touche AUSSI tout autour du lanceur, Fend-terre ; dessiné par `VisuelArc`).
- Techniques du Taijutsu : `TechniquePoingEclair`, `TechniqueDragon`, `TechniqueBicyclette` (elles héritent de `TechniqueEpee` pour ses outils),
  `TechniqueLotus`. Crochet `TechniqueCoup.vrille_du_heros()` (tour sur son axe vertical, 5e argument de `ModeleAnime.pivoter_en_avant`) ; avec
  `TechniqueEpee.animer_le_coup_sans_l_atelier(nom, geste)`, la vrille et le geste de secours s'arrêtent dès que l'animation de l'atelier existe.
  `TraitLumineux.arc_electrique()` : éclairs qui se voient sur un sol clair (couleur franche, sans boule au bout).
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
- JET : `TechniqueCorbeaux` + `CorbeauTranchant` + `SolTranche` ; `TechniqueTenChiJin` (choisit CIEL / TERRE / HOMME) + `KunaiCiel`, `SabreGeant`,
  `CoupeEcran.jouer()`, `ShurikenRoue`. `TechniquePoingCanon`. Commande : `docs/ANIMATIONS_CORBEAUX.md`.
- ÉNERGIE : `Endurance` (`acteurs/joueur/endurance.gd`, `joueur.endurance` : `permet(cout)`, `depenser(cout)`, `refuser()`, `lethargie`, `attente()`) ;
  dessin = `BarreEndurance` (créée par `PlaqueJoueur`). Un sort ne coûte RIEN (étape 608, demande du 29/12/2026 : `Sort.energie()` et `cout_energie`
  RETIRÉS, ne pas les remettre). Toute nouvelle action qui doit fatiguer le héros : `permet()` avant, `depenser()` quand elle part.
  Étape 605 : tout coup d'arme coûte `Attaque.energie()` = dégâts × `nombre_frappes` × `nombre_projectiles`, payé par `Endurance.payer_le_coup()` quand il
  frappe : si une TECHNIQUE fait d'autres dégâts que ça, écrire `Attaque.cout_energie` (vérifié par l'essai `-- --photos --reglages --cout-des-coups`, qui
  mesure les deux). Étapes 608 et 609 : on n'en paie que la MOITIÉ (`PART_SPECIALE`, `PART_COUP`) ; `Endurance.cout_du_coup(attaque, speciale)` = LE prix, à lire
  partout, aussi pour un texte (`TextesArmes.decrire(attaque, true)`) ; `cout_energie` et `cout_energie_entre` (coût qui change, Ten-Chi-Jin) s'écrivent ENTIERS.
  `duree_lethargie` = 4 s, quelle que soit la barre. `Attaque.energie_rendue_si_victoire` (Coup de grâce) : `Endurance.quand_ennemi_vaincu()`, appelé par
  `Joueur.notifier_ennemi_vaincu()` (solo : avant de payer ; coop : après, on rend). `Endurance.agrandir()` = `ObjetEnergieMax` (Pile de Volta). 
  Un essai qui frappe en boucle appelle `joueur.endurance.remplir()` à chaque image, sinon il finit en léthargie.
- RÉPIT : `Joueur.PROTECTION_APRES_COUP` (0,5 s) posé par `recevoir_coup` (coups de plus de 0 dégât). Un essai qui frappe le héros en boucle doit en tenir compte.
- `Attaque.energie_gagnee_si_victoire` ; `Sort.statut_renforce` + `cumuls_max_en_plus` (tant que le sort est équipé, `Statuts._cumuls_max_pour`).
- `RafaleTenue` (nœud `Joueur.rafale`) : `est_plante()` = plus aucun recul ni poussée ; `renforcer(coup)`. Tout nouveau « peut-il être déplacé ? » le teste, comme `Joueur.cloue`.
- `Projectile.bute_par_le_milieu` = un tir très large ne bute que par son milieu (il longe les murs).
