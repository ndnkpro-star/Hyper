---
paths:
  - "systemes/objets/**"
  - "systemes/progression/**"
  - "systemes/effets/**"
  - "donnees/bonus/**"
  - "donnees/objets/**"
  - "donnees/elements/**"
  - "donnees/statuts/**"
  - "donnees/reactions/**"
  - "donnees/exploits/**"
  - "donnees/collection/**"
  - "systemes/statistiques.gd"
  - "acteurs/effets/zone_*"
  - "acteurs/effets/orbe_*"
  - "acteurs/effets/epee_damocles*"
  - "acteurs/effets/aspiration*"
---

# Les cartes, les objets, les éléments, les statuts, l'expérience, l'Essence, les exploits

- Objets (`Objet extends Bonus`) : FAMILLE `Objet.famille` (un `Element` ; vide = Neutre), à remplir pour
  tout nouvel objet, et sa `couleur` = celle de cet élément (neutre : `Bonus.COULEUR_NEUTRE`, étape 262) ;
  `nom_famille()`, `titre_famille()`, tri `Objet.avant(a, b)`. Crochets `modifier_coup`, `quand_ennemi_vaincu`, `debut_roulade`,
  `pendant_roulade` ; le joueur les appelle (`Joueur.preparer_coup()` pour TOUT coup du joueur : épée,
  sort, projectile). Sorts (`Sort` = Attaque + recharge) lancés par `LanceurSort` ; trésor de sort =
  `BonusSort`. `Bonus.est_disponible(joueur)` filtre les tirages. Or : `Joueur.gagner_or()`, pièces
  `PieceOr`. Écran de choix du HUD (groupe `hud`) : `ModeChoix` NIVEAU / TRESOR / BOUTIQUE / ELEMENT (montée de
  niveau : élément d'abord, `Element.icone`/`description`, puis ses bonus ; `CatalogueBonus.disponibles_pour()`).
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
- Courbe d'expérience (étape 232) : `Experience.necessaire_au_niveau(n)` (20 × n, puis × (1 + `croissance_par_niveau`)
  par niveau après `niveau_debut_croissance` = 13) ; ne jamais recopier la formule ailleurs (Loterie : lot Niveaux).
- Autoload `Statistiques` : tout nouvel évènement à compter passe par `Statistiques.noter_...()`
  (sans effet hors partie ; `statistiques.gd` est à 20 fonctions publiques : nouvelles fonctions privées ou
  ailleurs ; les compteurs de l'ÉQUIPE en coop passent par `Reseau.bilan.noter_...()`, voir étape 248). Tout soin du joueur passe par `Joueur.soigner(montant, depuis_fontaine)`.
- Montée de niveau : `Experience.vie_par_niveau` (+5 PV max et rendus, `_gagner_la_vie_du_niveau()`).
  Un coup à 0 dégât n'affiche pas de chiffre (`Ennemi.recevoir_coup`).
- Chaîne des synergies : `Attaque.elements` -> `Coup.elements` -> la cible (composant `Statuts`)
  applique `Element.statut`. Un statut peut en déclencher un autre au maximum de cumuls.
  Nouvel élément = `donnees/elements/*.tres` + son statut + ses bonus ajoutés à `donnees/bonus/catalogue.tres`.
- Éclatement : `Statut.scene_eclatement` (+ `attaque_eclatement`, `delai_eclatement`) : au max de cumuls
  ou à la mort (`Statuts.eclater_tout()`), un `ProjectileChercheur` par cumul. Orbes : `Element.scene_orbe`
  + `coups_par_orbe`, comptés par `Joueur.noter_coup_element()` (groupe `orbes`, retiré au changement de salle).
- Dégâts dans le temps : le porteur du composant `Statuts` doit avoir `subir_degats_statut(montant, statut, source)`.
- Élément NEUTRE (étape 219) = l'ancienne carte « Général » (pas un fichier `Element`) : `Bonus.NOM_NEUTRE`,
  `ICONE_NEUTRE`, `COULEUR_NEUTRE` ; niveau neutre = `Bonus.niveau_neutre(joueur)` (cartes `est_general()` prises),
  prérequis `Bonus.niveau_neutre_requis`. Sort neutre = `Sort.element` vide (Fouet de l'Osa, `Sort.part_soin_lanceur` ;
  `Sort.aux_allies` : statut + soin aussi aux alliés, `LanceurSort._donner_aux_allies()`, étape 234).
- Durée des bonus (étape 271) : objet Sablier complice = `ObjetDureeBonusSorts.duree_en_plus(joueur, statut)` (static),
  passé en `duree_en_plus` de `Statuts.appliquer` par `LanceurSort._duree_en_plus_du_bonus()` (sorts sans élément) et
  `PouvoirsBuddy._lancer()` (tous les sorts de Buddy) ; pas pour les coéquipiers en coop.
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
- Dégâts selon le niveau neutre (étape 269) : `ObjetDegatsNiveauNeutre` (Talisman étoilé, `part_par_niveau` 0,01 ×
  `Bonus.niveau_neutre(joueur)`, dans `modifier_coup`).
- Dégâts contre un statut : `ObjetDegatsContreStatut` (Coup de grâce, × 2 sur les étourdis) →
  `Joueur.multiplicateurs_contre_statut` (tag -> facteur), lu par `Ennemi._multiplicateur_degats_recus()`.
- Pas de l'éclair : `AmeliorationRoulade.attaque_charge` (`charge_eclair.tres`, 15 dégâts) ; carte de renfort
  `AmeliorationRouladeRenfort` (`renforce` = la carte renforcée : cibles, dégâts, portée, `comme_projectile`),
  lue dans `joueur.objets` à chaque roulade (Pas de l'éclair 2).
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
  `AmeliorationPortee` (+ `multiplicateur_autres_attaques` = le combo : Allonge 1,3).
- Lot du 18/12/2026 (étapes 299, 300, 401 à 403) :
  `Joueur.PV_MIN_STATUTS` (un malus qui dure ne tue jamais le héros, dans `subir_degats_statut`) ; `TypeSalle.or_fin_de_salle`
  (Combat doré, `partie._donner_l_or_de_fin_de_salle()`) ; `Monde.multiplicateur_degats_ennemis` (× dans
  `Salle.multiplicateur_degats`). `Statut.element_des_degats_recus` : `degats_recus_en_plus` seulement pour un coup de cet
  élément (`Statuts.facteur_degats_recus(elements)`, l'ennemi passe `coup.elements`). Sol chargé de Kirin 2 = `SolCharge`
  (`acteurs/effets/sol_charge.gd`, `poser(parent, point, rayon, duree, statut)`, groupe `pieges`). Éclairs comptés pour
  l'objet Pluie d'orage : `ObjetOrbeEclairs.noter_eclair(joueur, cible)` (static) : à appeler pour TOUT nouvel éclair du
  joueur (déjà dans `Eclair.frapper`, `PouvoirsRouquine`, `Paratonnerre`). Ruée d'orage niv. 2-3 : `RueeOrage.attaque_eclairs`.
- Lot du 22/12/2026 (étapes 439 à 443) :
  `ObjetSoinStatut.soin_max_par_seconde` (Sangsue : 1).
- Objets : `ObjetProjectionEnChaine` (Quilles de Borée : `de(joueur)`,
  `heurter(...)`, appelé par `ProjectionEnnemi._heurter_les_voisins()`, liste `heurtes` partagée par lancer),
  `ObjetEssencePoursuite.quand_projete(joueur, cible)` (static) → `SpecialeOfferte.donner(joueur)` (étape 518),
  `ObjetSpecialeRenforcee` (Médaille : statut `speciale_renforcee.tres`). `ChocsPhysiques.rayon(corps)` (static).
  `combat_joueur.gd` est à 975 lignes.
- Lot du 24/12/2026 (étapes 517 à 522, règles dans DESIGN.md) :
  XP de la salle en RÉSERVE (`Experience.reserve`, versée à la fin de la salle : ne jamais donner l'XP d'un combat autrement) ; ralenti final incoupable
  de 1 s (`Ressenti.ralenti_final()`, à attendre avec `Ressenti.attendre_la_fin_du_ralenti()` avant d'ouvrir un écran) ; chiffre d'un coup =
  `ChiffreDegats.afficher_coup(cible, coup)` (couleur de l'élément) ; `partie._offrir_un_bonus_general()`.
- OBJETS : `ObjetExplosionVictoire`, `ObjetBuveuse` (`part_gagnee(joueur)`), `ObjetOrbeDeplacement` ; spéciales gratuites : `SpecialeOfferte.donner(joueur)` /
  `nombre()` / `depenser()` (3 s). `PoursuiteImposee` n'existe plus.
- GOUTTES : toute goutte d'eau est un `ProjectileChercheur`, qui prévient `ObjetChuteGoutte` (Jarre des Danaïdes : `quand_lancee(goutte)`,
  `quand_touche(goutte, corps)` ; comptes en meta sur le héros et sur chaque boss, `_boss_de(corps)`, `_est_protege(boss)`) ; `fait_tomber` = la grosse.
  Prérequis « ET » : `Bonus.element_aussi_requis` (même niveau que `nombre_bonus_element_requis` ; Kirin 2 : Eau 9 et Foudre 9).
- `ObjetCendre.part_gagnee(joueur)`
  (Cendre de grâce ; un boss = `Boss.compte_comme_boss()` / mini-boss, jamais une créature du groupe `invocations`). Éclairs de Kirin :
  `donnees/attaques/eclair_kirin.tres`. Avant le boss : `partie.gd`, `type_avant_boss` (lignes « VERIF repos avant le boss »).
- OBJETS RARES : `Objet.rare` → `Objet.chance_de_sortir(bonus)` (0,25), lu par `CatalogueBonus.tirer()`. `ObjetForceBreak` (Enclume d'Héphaïstos),
  `ObjetSoinSpeciale` (Lotus des naïades). `Attaque.force_break` (Embrasement 2).
