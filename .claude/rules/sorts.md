---
paths:
  - "acteurs/sorts/**"
  - "systemes/sorts/**"
  - "donnees/sorts/**"
  - "acteurs/joueur/lanceur_sort.gd"
  - "systemes/progression/niveaux_de_sort.gd"
  - "interface/fiche_sort.gd"
  - "interface/icone_sort.gd"
  - "donnees/bonus/sort_*"
---

# Les sorts, leurs niveaux, la Résurgence, l'Envol, la Ruée d'orage

- Visée automatique des sorts (étape 226) : `Options.visee_auto_sorts` (case `CaseViseeSorts` du menu Pause),
  `LanceurSort._direction_du_sort()` (ennemi le plus en face, 60°, 14 m ; tourne le joueur si `peut_tourner`).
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
- Outils d'`EffetSort` : `au_sol(point)` (carte de
  navigation), `ajouter_forme(forme, couleur)` (forme simple unshaded, recopiée en coop par les reflets).
  Nouveau sort : l'ajouter à `donnees/sorts/catalogue.tres`, + une carte `BonusSort` (`donnees/bonus/sort_<sort>.tres`)
  dans `donnees/bonus/catalogue_sorts.tres` (pupitre), + un `Deblocage` et son exploit.
- Sort à plusieurs utilisations : `Sort.utilisations` (`LanceurSort.charges` / `charges_max()`) ; objets :
  `LanceurSort.ajouter_utilisations()` (seulement si `Sort.est_offensif()`, ex. `ObjetUtilisationSort`).
- Sort d'amélioration : `Sort.statut_lanceur` (attaque vide), posé sur le joueur. `Statut.facteur_vitesse`
  peut dépasser 1 ; `Statut.facteur_vitesse_attaque` accélère les phases des coups du joueur.
- Lot du 20/12/2026 (étapes 413 à 416) :
  Embrasement niv. 3 = `SoleilEmbrasement extends EffetSort` (`acteurs/sorts/soleil_embrasement.gd`, `embrasement_3.tscn` :
  héros piloté, bras levés `ModeleAnime.lever_les_bras(duree)` (étape 423), soleil formé en `duree_formation` 3 s qui avale les
  Brûlures (ennemis + `ZoneElement` de feu du héros, `brulures_max` 50), dégâts lerp(attaque → `degats_max` 300), rayon
  lerp(`rayon_min` → `rayon_max` 5 m) = taille du soleil, cercle dirigé par `Joueur.direction_commandes()`, bouton = lancer
  plus tôt).
- FLAQUE : `FlaqueHeros` (`acteurs/sorts/flaque_heros.gd`), enfant de `Resurgence` (groupe `Resurgence.GROUPE`, `garder_dans_l_eau(point)`) ; héros
  piloté, collisions à 0 puis rendues ; `EffetSort.texte_du_bouton()` = texte sous le bouton tactile du sort.
- `Resurgence.prend_le_bouton()` ne regarde plus les utilisations (dans l'eau = flaque) ; son dessin = `SourceResurgence`
  (`acteurs/sorts/source_resurgence.gd` + `.gdshader`).
- Tout sort a 3 niveaux (aussi le Fouet de l'Osa) : un nouveau sort aussi.
  `NiveauxDeSort` (`systemes/progression/niveaux_de_sort.gd`, static : `noter()` appelé par `LanceurSort`, `deja_eu()` ; seulement en partie) ;
  `FicheSort.ouvrir(menu, sort, decrire)` (niveaux 2 et 3, « ??? ») ; `CarteChoix.appui_long_actif` + signal `appui_long` (appui, clic droit, touche du
  sort).
- SORTS : `EffetSort.place_libre(depart)` (où le héros repose les pieds) et `vrille_du_heros()` ; un sort ne réutilise JAMAIS un nom de son parent
  (Godot refuse alors le script : `ruee_orage.gd`, étape 584). `LanceurSort.sort_relance` = le bouton pris par un effet en cours (les compagnons
  viennent). `Intangible.est_intangible(joueur)` (statut avec `intangible_en_combo`, Surcharge 3). `Machoires` (gueule qui claque, signal `mord` ; flaque
  et Maudit) ; `FlaqueHeros` passe sous les murs. `Envol` : `facteur_malmene` 3 (à terre ou en l'air).
- FLAQUE : `MorsureFlaque` (`degats_morsure`, `intervalle_morsure` de `Resurgence`) = les règles, `GueuleFlaque` (étape 632) = le dessin : la flaque elle-même saute
  et mord ; `EffetSort.voile_du_heros()` = couleur du héros pendant un sort.
