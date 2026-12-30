---
paths:
  - "acteurs/ennemis/**"
  - "donnees/salles/**"
  - "acteurs/effets/en_l_air*"
  - "acteurs/effets/impact_chute*"
  - "acteurs/effets/bouclier_magique*"
  - "acteurs/effets/rempart_dalle*"
  - "acteurs/effets/trainee_verglas*"
  - "acteurs/mannequin/**"
---

# Les ennemis, leurs boucliers, la chute et la projection, la mise en l'air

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
- Ennemis « protégés » (étape 297, règles dans DESIGN.md) : Porte-dalle = `PorteDalle extends Ennemi`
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
- Élites : `Elite` (`acteurs/ennemis/elite.gd`, static : `rendre_elite()` AVANT `add_child` (PV × 3, dégâts × 1,3,
  XP et or × 3, meta `Elite.META`), `habiller()` appelé par `Ennemi._ready()`), `Salle.ennemis_par_elite` (réglé par
  `Partie.monde_debut_elites` / `ennemis_par_elite`), envoyé aux miroirs (index 11 de l'état des ennemis). Bouton
  « Élite : oui/non » du menu des outils. `ennemi.gd` est à 994 lignes : tout nouveau comportement d'ennemi dans
  un script à part (comme `Elite`).
- Flash blanc des ennemis : `corps.material_overlay`. Apparition : `Ennemi.duree_apparition` (cercle
  `CercleApparition`), `Ennemi.echelle_corps` = taille normale du corps.
- Ennemis : export `Ennemi.modele` (pas si `opacite < 1` ou intangible), `modele_anime` ; animé par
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
- Ennemis (étape 238) : `molosse_lave.tscn`, `pyromancien.tscn` (projectile `boule_de_feu.tscn`
  + `rayon_explosion`), `squelette_calcine.tscn` (`SqueletteCalcine` : `_mourir()` pose une `ExplosionCalcinee`,
  `acteurs/effets/explosion_calcinee.gd`, hors du groupe des effets, qui touche joueur, alliés ET ennemis ; rien si
  `s_effondrer()`), mini-boss `titan_magma.tscn` ; modèles par `outils/modeles/preparer_volcan.py`
  (`loup_lave_texture.png`, `golem_magma.glb`) et `repeindre_textures.py` (`mage_feu`, `squelette_calcine`).
- Étape 325 : barre de vie des ennemis = `BarreVieEnnemi` (`acteurs/ennemis/barre_vie_ennemi.gd`, posée par
  `Ennemi._ready()`, montrée si 0 < vie < max, jamais si `BarreBoss.montre_le_boss(ennemi)`).
- Étape 328 : `Spectre extends Ennemi` (`acteurs/ennemis/spectre.gd`, pose du corps selon `etat` dans `_process`) ;
  coups verrouillés du maître d'armes = `MenuArmes.COUP_SECRET` (« ??? ») à la place de leur nom.
- Coups reçus des ennemis : `ReactionCoup.reagir(ennemi, coup)` (`acteurs/ennemis/reaction_coup.gd` : flash, étincelles
  à la couleur des éléments, recul animé sur `modele_anime.instance_modele` ou décalage du `corps`, tremblement) :
  appelé par `Ennemi.recevoir_coup` et `AnneauSerpent` ; `ennemi.gd` est à 997 lignes.
- Ennemis PROJETÉS (étape 406) : `Attaque.projection` (m) → `Coup.projection` → `ReactionCoup` (différé) →
  `ProjectionEnnemi.projeter(cible, sens, distance, source)` (`acteurs/ennemis/projection_ennemi.gd`, nœud ajouté à
  l'ennemi la 1re fois ; vol = `Ennemi.repousser`, statut `projete.tres` ; `peut_projeter(ennemi)` : pas les boss, mini-boss
  ni morceaux de boss SAUF vaincus, dont le corps vole sans physique jusqu'au 1er mur). Boule de feu (3 niveaux) 4 m ;
  `RueeOrage` : `prise` (1er ennemi, traîné à `DISTANCE_PRISE` devant le héros), `projection_fin` 5 m.
  `Attaque.imparable` → `Coup.imparable` : `Joueur.recevoir_coup` ne tente alors ni `Substitution.tenter` ni `BouclierAme.absorber`.
- BOSS PROJETABLES quand ils sont étourdis :
  `ProjectionEnnemi.peut_projeter(cible)` accepte un `Boss` dont `ProjectionEnnemi.etourdi_restant(cible)` > 0
  (`Boss.temps_etourdi()`, à redéfinir pour un boss qui a son propre étourdissement, ex. BREAK du Marché noir) ; toujours
  passer par `peut_projeter()`, jamais par `is Boss`.
- CHUTE des ennemis projetés : `ChuteProjetee` (`acteurs/ennemis/chute_projetee.gd`, RefCounted avancé par `ProjectionEnnemi` : VOL, MUR,
  REBOND, AU_SOL, RELEVE ; dessine par un nœud `PivotChute` au-dessus du modèle) + `ImpactChute` (`acteurs/effets/impact_chute.gd`,
  scène `sorts/impact_chute.tscn`, couleur = `DecorMonde.couleur_poussiere`) ; `DescriptionModele.quatre_pattes` = tombe sur le flanc.
- DEUX ENNEMIS AU MÊME POINT = éjectés à 60 m/s à travers les murs (Godot pousse les deux du même côté ; `platform_floor_layers`
  n'y change rien, essayé) : ne jamais poser deux corps exactement au même endroit. `FiletDeSecurite`
  (`niveaux/commun/filet_de_securite.gd`, posé par `Salle._ready()`, pas en coop) les écarte pendant leur apparition, et ramène un ennemi
  tombé (y < -2 et en chute), ligne « HORS DU SOL » dans le journal ; un ennemi qui se cache exprès sous le sol garde `velocity.y` à 0.
  CARTE DE NAVIGATION : en service 1 à 4 pas APRÈS l'arrivée de la salle ; avant, `map_get_closest_point` donne la même place à tous.
  Les vagues l'attendent (`Salle._attend_la_carte()`, `CarteNavigation.est_prete()`) ; tout ce qui la questionne à l'arrivée aussi.
- ENNEMIS (modèles de l'atelier, étapes 480 à 483 ; les corps provisoires faits en code sont retirés) : « Être remonté » = nœud `Corps/Ressort` (`Ressort`, `acteurs/ennemis/ressort.gd`, réglages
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
- À TERRE : `ProjectionEnnemi.faire_tomber(cible, sens)`, `est_a_terre(cible)`, `dans_les_airs()`, `tenir_a_terre(cible, secondes)`, `plaquer(cible)` ;
  un ennemi étourdi tombe tout seul (`Statuts._tomber_ou_monter`) ; `ChuteProjetee` phase BASCULE, `DUREE_AU_SOL` 0,5.
- EN L'AIR : `TechniqueEnLAir.soulever(ennemi, statut, en_plus, de_combien = 1 m)` (static) = LA façon de mettre en l'air (passe par
  `ProjectionEnnemi.peut_projeter()`). Étape 559 : le corps monte pour de vrai (`ProjectionEnnemi.soulever()` → `ChuteProjetee` phase SOULEVE, puis
  REBOND / AU_SOL : il finit à terre) ; `ProjectionEnnemi.hauteur_de(cible)` = sa hauteur (0 au sol) : tout effet posé SUR un ennemi doit l'ajouter.
  Un coup à plusieurs frappes ne monte qu'une fois (liste `souleves`, `de_combien` 0 ensuite). Tout statut « En l'air » posé autrement le soulève
  aussi (`EnLAir.soulever_si_besoin`, appelé par `Statuts`) ; `EnLAir` ne dessine que l'ombre au sol. `EffetAtelier.hauteur_trace`.
  Essai : `-- --photos --reglages --en-l-air` (`EssaiEnLAir`). Éclairs du Plasma : `ArcsPlasma` (`acteurs/effets/arcs_plasma.gd`, dans l'aura).
- PORTER un ennemi : `ProjectionEnnemi.porter(cible, vers, levee, angle, vrille)` à CHAQUE image (0,15 s sans ordre = il retombe tout seul), puis
  `lacher()` ou `plaquer()`. Essai de tout ce lot : `-- --photos --reglages --lotus` (`EssaiLotus`). Commande : `docs/ANIMATIONS_TAIJUTSU_2.md`.
- « Bloqué » : TOUT nouvel ennemi protégé l'écrit par `ChiffreDegats.afficher_bloque()`. `Coup.brise_tout` (flèche de The Lover) passe les boucliers :
  jamais contre un boss.
- PROTÉGÉ : `ProtectionEnnemi.est_protege(ennemi)` = LA réponse pour tous les boucliers (dalle, pion, magique, boîte, cadran...) ; rien ne fait tomber,
  ne projette ni ne soulève un ennemi protégé. Un nouvel ennemi protégé : une fonction `est_protege()` suffit.
  À TERRE : `ObjetDegatsATerre.facteur(joueur, ennemi)` (Talon d'Achille ; coups et malus). Coup de grâce refusé tant que `dans_les_airs()`.
- Étape 606 (28/12/2026) : `Monde.ennemis_tardifs` + `salle_de_tous_les_ennemis` (5) → `Salle.ennemis_absents` → `Salle.ennemis_possibles()`. Un nouvel ennemi
  de monde : l'ajouter aux listes `TypeSalle.ennemis`, et décider s'il est tardif (environ 60 % des sortes avant la 5e salle ; lignes « VERIF ennemis »).
- ESQUIVE PARFAITE : `EsquiveParfaite` (`acteurs/joueur/esquive_parfaite.gd`, `Roulade.esquive`) = un LEURRE laissé 0,2 s au départ de la roulade, groupe
  `EsquiveParfaite.GROUPE`. TOUTE nouvelle attaque d'ennemi qui cherche le héros parcourt `EsquiveParfaite.GROUPES` (joueur, alliés, leurre), pas seulement `joueur` (sauf la
  lave, le feu et ce qu'une roulade n'évite pas). `Endurance.rendre(quantite)` ; `Ressenti.esquive_parfaite()` ; `TexteEcran.eclat()` = un mot bref en l'air.
