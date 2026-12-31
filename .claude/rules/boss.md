---
paths:
  - "acteurs/ennemis/boss*"
  - "acteurs/ennemis/*_boss*"
  - "acteurs/ennemis/barre_break*"
  - "acteurs/ennemis/cadran_veuve*"
  - "acteurs/ennemis/champion_ruines*"
  - "acteurs/ennemis/colosse_os*"
  - "acteurs/ennemis/colere_boss*"
  - "acteurs/ennemis/entree_boss*"
  - "acteurs/ennemis/corps_serpent*"
  - "acteurs/ennemis/corps_veuve*"
  - "acteurs/ennemis/formes_veuve*"
  - "acteurs/ennemis/pattes_veuve*"
  - "acteurs/ennemis/veuve_minuit*"
  - "acteurs/ennemis/grande_aiguille*"
  - "acteurs/ennemis/dame_cierges*"
  - "acteurs/ennemis/echo_ruines*"
  - "acteurs/ennemis/statue_echo*"
  - "acteurs/ennemis/loup_garou*"
  - "acteurs/ennemis/maudit*"
  - "acteurs/ennemis/miroir_givre*"
  - "acteurs/ennemis/mise_en_scene*"
  - "acteurs/ennemis/roi_cendres*"
  - "acteurs/ennemis/serpent*"
  - "acteurs/ennemis/anneau_serpent*"
  - "acteurs/ennemis/titan_magma*"
  - "acteurs/ennemis/valseuse*"
  - "acteurs/ennemis/vampire*"
  - "acteurs/effets/blizzard_valseuse*"
  - "acteurs/effets/brume_vampire*"
  - "acteurs/effets/nuee_vampire*"
  - "acteurs/effets/cierge_dame*"
  - "acteurs/effets/cire_au_sol*"
  - "acteurs/effets/dalle_levee*"
  - "acteurs/effets/fissure_lave*"
  - "acteurs/effets/frappe_au_sol*"
  - "acteurs/effets/geyser_feu*"
  - "acteurs/effets/kirin_marche_noir*"
  - "acteurs/effets/mare_serpent*"
  - "acteurs/effets/maree_lave*"
  - "acteurs/effets/maudit/**"
  - "acteurs/effets/meteore_volcan*"
  - "acteurs/effets/mur_glace*"
  - "acteurs/effets/mur_pierre*"
  - "acteurs/effets/nuee_*"
  - "acteurs/effets/obscurite_salle*"
  - "acteurs/effets/onde_de_choc*"
  - "acteurs/effets/patte_au_sol*"
  - "acteurs/effets/pierre_traqueuse*"
  - "acteurs/effets/plaque_verglas*"
  - "acteurs/effets/rocher_meteore*"
  - "acteurs/effets/souffle_givre_loup*"
  - "acteurs/effets/stalactite_givre*"
  - "acteurs/effets/trait_de_rune*"
  - "acteurs/effets/zone_maudite*"
  - "acteurs/projectiles/eclat_givre*"
  - "acteurs/projectiles/disque_ricochet*"
  - "interface/barre_boss.gd"
  - "niveaux/commun/porte_monde.gd"
  - "donnees/attaques/**"
  - "donnees/salles/*/boss.tres"
---

# Tous les boss, leur entrée, leur colère, la barre de break, M le Maudit, le Marché noir

- Mini-boss : `Boss` (colère à 50 % = seconde phase, `nom_annonce`, `lueur_colere` ; onde de choc =
  `scene_posee` `OndeDeChoc`, invocations dans le groupe `invocations`, `invocation_des_le_debut` ; course du loup
  `attaque_course` (cercle autour du centre de la salle) enchaînée avec `attaque_ruee` (bond en ligne
  droite, via `_changer_etat`)). Loup-garou =
  `loup_garou.tscn` (scène héritée de `boss.tscn`) ; `Boss.statut_fureur` (1 cumul par invocation vaincue,
  `donnees/statuts/fureur.tres`, `Statut.vitesse_par_cumul`) ; les phases d'attaque des ennemis suivent
  `Statuts.facteur_vitesse_attaque()` (`Ennemi._rythme_attaque()`). Vampire = `vampire.gd extends Boss` (nuée : `attaque_nuee`
  enchaînée avec `attaque_frappe` via `_changer_etat` ; étape 638 : modèle `vampire.glb`, `_montrer_le_corps()`, `NueeVampire.partir()` / `arriver()`, et
  `BrumeVampire.cacher(oui)` tant qu'il est intangible ; étape 643 : `_en_nuee()`, `_traverser_les_personnages(oui)` regardé à chaque pas, aussi par le miroir en coop, et
  `_place_de_reapparition()` cherche un côté libre). UN BOSS QUI SE DÉPLACE EN CHANGEANT `global_position` (vol, ruée, téléportation glissée) doit traverser les héros
  (`add_collision_exception_with`) : sinon il les pousse, et en coop sa copie pousse le héros du téléphone. Un boss tire des projectiles en éventail si son
  attaque a `scene_projectile` ; `Attaque.vol_de_vie` + `Ennemi.voler_vie()` (aussi par les projectiles). Zone en rectangle : `Attaque.largeur_rectangle`. `Hud.annoncer(texte)` pour un message.
  Boss des Ruines = `acteurs/ennemis/boss_ruines.tscn` (héritée de `boss.tscn`, qui sert de BASE à 8 autres boss :
  ne rien ajouter à `boss.tscn` qui ne vaille que pour lui) ; Tourbillon de hache (étape 241) : `Boss.attaque_tourbillon`
  (phase active = toupie qui avance, `_guider_le_tourbillon()` vide `cibles_touchees` toutes les `intervalle_tourbillon` ;
  récupération = tournis, `_a_le_tournis()` → × `facteur_degats_tournis` ; visuel dans `_montrer_le_tourbillon()`, joué
  aussi par les miroirs ; pas accéléré par la colère : une copie n'a pas de chemin de fichier, la coop la reconnaît par lui).
- Loup-garou : `Boss.courses_min` / `courses_max` (1 à 3 courses + ruées d'affilée, `courses_restantes`).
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
  Ronde de glace (étape 636) : `RondeDeGlace` (`acteurs/ennemis/ronde_glace.gd`, RefCounted `ValseuseGivre.ronde` : `phase` AUCUNE / PATINE / ENFERMEE, `noter_la_vie()`,
  `avancer(delta)` = vrai quand elle conduit le boss (son `_physics_process` saute alors tout le reste), `abandonner()`, `code()` / `recevoir()` = bits 5 et plus de
  `etat_special()`) ; `est_protege()` = pendant toute la ronde. `CercleDeGlace extends FrappeAuSol` (`acteurs/effets/cercle_glace.gd`, `fissurer(restantes)`,
  `se_briser()`, `CercleDeGlace.bloquer(corps)` appelé par les projectiles du joueur ; `_garder_dehors()` écarte héros et alliés). `DanseuseGivre extends Ennemi` (groupe
  `DanseuseGivre.GROUPE`, l'heure commune = les pas de physique ; modèle `danseuse_givre.glb`). Essai : `-- --monde 1 --photos --reglages --valseuse` (`EssaiValseuse`).
  Étape 641 : `RempartDeGlace` (`acteurs/effets/rempart_de_glace.gd`) dessine le cercle, 4 quarts (`avancer(part)`, `fissurer(quart)`, `eclater()`) ; sans son `.glb`, les 2 MultiMesh de
  `CercleDeGlace` reviennent. PRÉPARER À L'AVANCE : tout ce qu'un ennemi crée lui-même en plein combat (modèle, matière) se prépare derrière l'écran de chargement : une fonction
  `preparer_a_l_avance()` dans son script (`partie._modeles_du_monde()` l'appelle), et la scène de sa créature dans la liste de cette fonction (`scene_danseuse`, `scene_miroir`).
  Étape 644 : `MiroirGivre` + fiche `miroir_givre.tres` : `_montrer_les_fissures()` sur `points_changes` (aussi chez un coéquipier), `reflechir()` = `Renvoi`, `_jouer_sans_fondu()` =
  toute animation où des morceaux sortent de sous le sol. Essai : `-- --monde 1 --photos --reglages --miroirs` (`EssaiMiroirs`).
  Le Serpent des braises (étape 254, `SerpentBraises extends Boss`) : corps = `CorpsSerpent` (RefCounted : `creer()`,
  `suivre(point)` = trace de la tête, `bruler_au_contact()`, `couper()`, `effondrer()` ; static `accepter_coup()`,
  `anneaux_de()`, `faire_courir_la_foudre()`) qui pose des `AnneauSerpent extends Ennemi` (sans IA, groupe `invocations`,
  coups transmis à `recevoir_coup_du_corps(coup)` de la tête, `est_petit()` pour reconnaître sa tête sur un téléphone,
  `etat_special` = sous terre / petit / taille) ; `SerpenteauBraises extends Ennemi` (la division) ; `MareSerpent extends
  FrappeAuSol` (groupe `MareSerpent.GROUPE`, `poser()`, `durcir()`, `durcie_sous()`, `durcir_autour()`). Effets au sol
  frappables par le joueur : groupe `FrappeAuSol.GROUPE_FRAPPABLES` + `frapper(attaque)`, appelé par
  `CombatJoueur._toucher_les_cibles()` (murs de glace et mares de lave).
- Boss (étape 239) : `roi_cendres.tscn` (`RoiDesCendres extends Boss`, `acteurs/ennemis/roi_cendres.gd`, son propre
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
- Souffle du Loup-garou = `SouffleGivreLoup`
  (`acteurs/effets/souffle_givre_loup.gd`, nœud `SouffleGivre` de `loup_garou.tscn` seulement, demi-tour en Y) : lit
  `etat` / `attaque_en_cours.nom` du boss (aussi sur un miroir), vitesse = durées de l'attaque / `facteur_vitesse_attaque`.
  `Attaque.chemin_original` (rempli par `copier()`) : envoyé aux miroirs pour une copie sans fichier (boss en colère).
- Le Marché noir (étape 407 ; SEULEMENT boss du Cirque depuis l'étape 477 : le duel, son PNJ `MarcheNoirDuel` et sa salle sont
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
- Marché noir (étape 414) : Ruée d'orage jusqu'à la cible à travers les obstacles (`_traverser_les_obstacles()`,
  exceptions de collision rendues par `_quitter_l_action`), `Attaque.distance_poussee` (6 m par défaut → `Coup` →
  `ProjectionJoueur.distance` / `duree_vol`) ; `attaque_tir` (boules `boule_de_feu.tscn` lancées de lui,
  `_lancer_une_boule_de_feu()`, `intervalle_tirs` 0,5) ; traînée de `PierreTraqueuse` (2 CPUParticles3D confiés à la salle) ;
  `KirinMarcheNoir.ORBES_REQUISES` = 100. Entrée des boss (étape 415) : `EntreeBoss` (`acteurs/ennemis/entree_boss.gd`,
  `EntreeBoss.preparer(boss)` appelé par `Boss._ready()` : boss de monde (`fin_de_salle_a_sa_mort`), `Maudit` ou groupe
  `BarreBoss.GROUPE` ; jamais miroir, coop ni invocation ; il faut `Boss.sous_titre_entree` non vide (+ `couleur_entree`) :
  le remplir pour TOUT nouveau boss de monde ; attente = `temps_apparition` + 2,8 s, héros figé).
- COLÈRE DES BOSS (étape 442) : `ColereBoss.preparer(boss)` (`acteurs/ennemis/colere_boss.gd`, fin de `Boss._s_enerver()`) :
  `get_tree().paused = true` pendant la scène, seuls la caméra, le modèle du boss et le titre en PROCESS_MODE_ALWAYS ;
  il faut `Boss.phrase_colere` non vide (à remplir pour TOUT nouveau boss de monde), jamais en coop ni pour un mini-boss ;
  `Boss.montrer_la_colere()` (il brille) et `couleur_de_colere()`. `ObscuriteSalle` continue pendant la pause. Vérifiée par
  `verifier_decor.gd._essayer_la_colere()` (lignes « VERIF colère »).
- Colère du Marché noir : `MarcheNoirBoss._s_enerver()` attend l'état POURSUITE ; `CameraSuiveuse.zoom_voulu` = le zoom où elle va
  (à rendre après une scène, plutôt que `zoom`). Tout nouvel allié qui marche doit appeler `SolMouvant.transporter`.
- La Veuve de minuit (étapes 506 à 508, règles dans DESIGN.md) : `VeuveMinuit extends Boss` (`acteurs/ennemis/veuve_minuit.gd` = les RÈGLES :
  `couvercle` FERME / OUVERT / DEPLOYE / REFERME, `plafond`, `heures`, `est_protege()`, `dans_le_rouge()`, `patte_de_l_heure()`,
  `_commencer(attaque)` ; SON AVANT (-Z) = LA DIRECTION DE L'AIGUILLE, pas sa tête : `cap`) ; l'IMAGE à part : `CorpsVeuve` (`corps_veuve.gd` :
  corps, cadran du dos, poses, entrée, mort ; ses 10 morceaux = `modeles/creatures/veuve_minuit.glb`, étape 516, avec `grande_aiguille`), `PattesVeuve` (`pattes_veuve.gd` : 12
  pattes en 2 MultiMesh, pas et genoux calculés, aucune animation), `CadranVeuve` (cadran de lumière au sol, `cadran_sol.gdshader`), `GrandeAiguille`
  (`est_a_l_abri(point)`), `PatteAuSol extends FrappeAuSol`. `Attaque.META_RAYON` (meta d'un très gros ennemi) + `Attaque.rayon_de(cible)` : la portée
  des coups et sorts du héros compte son épaisseur (toute nouvelle façon de frapper une zone doit l'ajouter). `Boss.recul_camera` (1,85 pour elle) et
  `Boss.point_a_filmer()` : entrée et colère d'un très grand boss ; `ColereBoss.en_cours`. `SolMouvant.tout_arreter(oui)` : sols à l'arrêt. Essai de chaque
  règle : `systemes/verification/essai_veuve.gd` (lignes « VERIF Veuve ») ; photos : `-- --photos --veuve` (`photos_veuve.gd`).
- BARRE DE BREAK : `BarreBreak` (`acteurs/ennemis/barre_break.gd`, nœud posé par `Boss._ready()`, `de(ennemi)`, `est_brise(ennemi)`) écoute
  `PointsDeVie.degats_subis(montant, force_break)` : TOUTE nouvelle façon de blesser un ennemi passe la force en 2e argument de `subir_degats()`
  (`BarreBreak.force_du_coup(coup)` / `force_du_statut(statut)` : 2 pour une chargée ou la Brûlure, sinon 1). Tout nouveau boss qui ne peut pas
  toujours tomber, ou qui tombe à sa façon : `peut_etre_brise()` (faux = la barre vide attend), `tomber_brise(duree)`, `barre_de_break_active()` ;
  `quand_il_se_releve()` lance la colère retenue. Dessin : `BarreBoss` (sous la vie). Essais : `-- --photos --reglages --break` (`EssaiBreak`, un
  break par boss : y ajouter tout nouveau boss) et `--tigre` (`EssaiTigre`).
- BREAK : `BarreBreak.quand_coup_recu(cible)` = + 0,1 s par coup reçu
  brisé ou étourdi (2 s au plus) ; `Salle.FACTEUR_VIE_BOSS_MONDE` 1,3 (la Veuve et le Marché noir : PV exacts dans leur scène).
- M LE MAUDIT : `acte` 1 à 3, `_choisir_une_grande()`, effets dans `acteurs/effets/maudit/` (`GueuleMaudite`, `FaucheMaudite` + `FantomeMaudit`,
  `EclipseMaudite`), `annuler()` = l'arrêter ; il fait son entrée 2,8 s même dans la salle d'essai (un essai attend `temps_apparition` <= 0).
- ÉCHO DES RUINES : `EchoRuines.court_circuit(depuis)` appelé par `StatueEcho._mourir()` (pas si `brisee_par_l_echo`), `TraitDeRune`
  (`acteurs/effets/trait_de_rune.*`, décor seul). Commande : `docs/MODELES_ECHO_RUINES.md`. Essai : `-- --photos --reglages --energie` (`EssaiEnergie`).
- PORTES DES BOSS : `PorteMonde.du_boss(scene)` → pièce `porte_` + nom du fichier de la scène du boss (`modeles/decors/portes_boss.glb`) : tout nouveau boss de
  monde commande la sienne (sinon la porte du monde). `partie.boss_tire` est tiré à l'ouverture de la porte → `Salle.boss_impose`.
- Étapes 601 et 602 (28/12/2026, atelier) : pylône de l'Écho = `StatueEcho` + fiche `pylone_echo.tres` (`_montrer_les_fissures()` branché sur
  `points_changes` : `Fissure_n` puis posture `Repos_fissure_n` ; `ECLATS` cachés jusqu'au 1er coup) ; anneaux = `EffetAtelier` `court_circuit.tscn`, geste
  `Echo_Court_circuit` (`EchoRuines._animer_modele()` l'empêche d'être remplacé par le geste « touché »).
- `BarreBreak.entamer(part)` = vider une part de la barre sans coup.
