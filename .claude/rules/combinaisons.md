---
paths:
  - "acteurs/effets/typhon*"
  - "acteurs/effets/*_typhon*"
  - "acteurs/effets/nuage_kirin*"
  - "acteurs/effets/etat_*"
  - "acteurs/effets/rayon_plasma*"
  - "acteurs/effets/arcs_plasma*"
  - "acteurs/effets/eclair*"
  - "acteurs/effets/sol_charge*"
  - "acteurs/effets/cinematique_combinaison*"
  - "acteurs/effets/decor_combinaison*"
  - "acteurs/effets/piece_de_scene*"
  - "acteurs/effets/trait_lumineux*"
  - "acteurs/effets/tornade_feu*"
  - "systemes/objets/amelioration_typhon*"
  - "systemes/objets/amelioration_kirin*"
  - "systemes/objets/amelioration_supersub*"
  - "systemes/objets/amelioration_blaster*"
  - "donnees/combinaisons/**"
  - "systemes/effets/scene_combinaison.gd"
  - "outils/modeles/construire_typhon.py"
---

# Les combinaisons d'éléments : Typhon, Kirin, Supersub, Plasma, éclairs, et leurs scènes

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
- Nuage de Kirin : `_ajouter_les_cornes()`, `_attaque_eclair_bleue()`. Hub : `ArbreCompetence`
  (`niveaux/hub/arbre_competence.gd`, décor, export `Clairiere.arbre` qui réserve sa place).
- SCÈNE DES COMBINAISONS (étape 541) : `CinematiqueCombinaison.declencher(joueur, fiche, acteur)` (`acteurs/effets/cinematique_combinaison.gd`), fiches
  `SceneCombinaison` (`donnees/combinaisons/*.tres` : `a_chaque_fois`, `animation`, couleurs, `titre`, `phrase`, `role`, `combinaison` = le nom
  commun de plusieurs fiches) ; toute nouvelle combinaison a sa fiche et l'appelle quand elle se déclenche. Avec plusieurs combinaisons, une scène par
  combinaison et par salle (étape 607) : ne JAMAIS compter sur la scène pour faire avancer l'effet. Essai : `-- --photos --reglages --deux-combinaisons`.
  Même principe que `ColereBoss` (jeu en pause) : ce que la scène change est rendu dans `_liberer()`.
- SCÈNES des combinaisons : après `CinematiqueCombinaison.PATIENCE` (1,2 s), elles n'attendent plus que le strict nécessaire.
- SCÈNES DES COMBINAISONS : décor d'une fiche = `SceneCombinaison.pieces` (`PieceDeScene` : fichier de l'atelier, moment, place, cercle, `ouverture` = arc vide côté caméra,
  `teinte`), monté par `DecorCombinaison` ; caméra = `zoom`, `descente`, `biais` ; scènes en même temps = une file (groupe `GROUPE_FILE`).
