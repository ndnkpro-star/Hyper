---
paths:
  - "acteurs/allies/**"
  - "donnees/allies/**"
  - "acteurs/sorts/rouquine*"
  - "acteurs/sorts/pouvoirs_rouquine*"
  - "acteurs/sorts/invocation_ame*"
  - "acteurs/effets/metamorphose*"
  - "acteurs/effets/dernier_battement*"
  - "systemes/objets/amelioration_buddy*"
  - "systemes/objets/*_buddy*"
  - "systemes/objets/amelioration_compagnon*"
  - "systemes/objets/amelioration_the_*"
  - "systemes/objets/objet_renfort_invocations*"
  - "interface/presences_invocations.gd"
  - "interface/retours_invocations.gd"
  - "donnees/bonus/buddy*"
---

# Buddy, Âme sœur, la Rouquine, The Lover et The Loved

- Renfort des invocations (étape 275) : objet Os du compagnon = `ObjetRenfortInvocations.facteur(joueur)` (static, × 1,2),
  lu par Buddy via `AmeliorationBuddy.renfort()` (PV max, rythme), `force()` (dégâts), `vitesse(joueur, part)`.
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
- Rouquine (feu, étape 288) = `Rouquine` (fée = formes d'`ajouter_forme`, suit le héros ; tirs = `boule_de_feu.tscn` × 0,3,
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
- Buddy niveau 3 : `AuraBuddy` (`acteurs/allies/aura_buddy.gd` : `verifier()`,
  `taille_voulue()`, `rapport_de_taille()`) ; `AmeliorationEvolutionBuddy.style_aura` / `couleur_aura`.
- Élément Ébullition (`donnees/elements/ebullition.tres`) : cartes `AmeliorationCompagnon extends Amelioration`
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
  position, vitesse)` (tout nouvel allié au modèle animé passe ainsi).
- Lot du 19/12/2026 (étapes 404 à 407) :
  `Sort.une_seule_utilisation` (Âme sœur : `LanceurSort.charges_max()` = 1, objets ignorés) ; `Experience.experience_en_plus_au_debut`
  (60 XP au niveau 1, fondus jusqu'au niveau 13, dans `necessaire_au_niveau`) ; crochet `CompagnonAmour._se_teleporte_si_trop_loin()`
  (faux pour The Loved) ; `AmeliorationTheLover.part_vie_heros_fleche` (2,0 × PV max du héros).
  Retours des invocations (étape 405) : `RetoursInvocations.du_heros(joueur)` (`interface/retours_invocations.gd`, static, lu à
  chaque image par `StatutsHeros` : carrés couleur + chrono) : toute nouvelle invocation qui revient après sa mort doit y être ajoutée.
- INVOCATIONS : `ChasseAme` (qui Âme sœur attaque ; `tir_pour()` = ses traits traversent les petits ennemis si elle vise un boss) ; `Provocation` = le
  CHARME de The Loved (`marche(ennemi, delta)` appelé par `Ennemi`, statut `charme.tres`) ; `DernierBattement` (son explosion).
