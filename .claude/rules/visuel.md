---
paths:
  - "systemes/visuel/*"
  - "acteurs/effets/**"
  - "modeles/effets/**"
  - "modeles/animations/**"
  - "modeles/heros/**"
  - "modeles/creatures/**"
  - "modeles/tenues/**"
  - "donnees/modeles/**"
  - "donnees/tenues/**"
  - "systemes/ressenti.gd"
  - "outils/modeles/**"
---

# Les modèles animés, les effets de l'atelier, les particules, les zones au sol, les tenues

- Tenues du héros (étape 235) : `Tenue` (`systemes/visuel/tenue.gd`, `donnees/tenues/*.tres` : `modele` =
  fiche `donnees/modeles/chevalier_*.tres`), `CatalogueTenues` (`donnees/tenues/catalogue.tres`, `portee()`),
  choix sauvé dans `Options.tenue` (chemin ; signal `Options.tenue_changee` → `Joueur._changer_de_tenue()`,
  `Joueur.modele_de_base`). Ornements : `outils/modeles/construire_tenues.py` → `modeles/tenues/*.glb`
  (repère de l'os `head`) ; couleurs : `repeindre_textures.py`. Vérifiées par `verifier_decor.gd`.
  Tenue Ninja (étape 242) : `donnees/modeles/ninja.tres` = voleur à capuche (`voleur_capuche.glb`, même squelette),
  `objet_tete` = `modeles/tenues/ninja.tscn` (masque `masque_ninja()` de `construire_tenues.py`, fait par lancer de
  rayons sur la tête du voleur, + 2 `EcharpeFlottante` = ruban simulé en code, `systemes/visuel/echarpe_flottante.gd`). `Attaque.categorie` (ex. &"eau") et
  `Joueur.multiplicateurs_categories` / `multiplicateurs_statuts` (`AmeliorationDegats`) ; `Coup.numero`.
- Course « bras en arrière » : `DescriptionModele.course_bras_en_arriere`
  → `CourseBrasEnArriere extends SkeletonModifier3D` (`systemes/visuel/course_bras_en_arriere.gd`, sous le squelette,
  `suivre(delta, en_course)` appelé par `ModeleAnime.mettre_a_jour`).
- Ressenti des coups : autoload `Ressenti` (`micro_pause`, `ralenti`, `secouer`, `quand_coup_porte(coup)`,
  `quand_joueur_touche()`, `quand_explosion()`, `ralenti_final()`) via `Engine.time_scale` (temps réel) ;
  tremblement = `CameraSuiveuse.secouer()` (h_offset/v_offset), option `Options.tremblement_ecran`.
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
- Armes à part : `DescriptionModele.objet_main_droite` / `objet_main_gauche` (BoneAttachment3D sur
  `os_main_*`), `objet_tete` (sur `os_tete`). Les fichiers chargés sont gardés dans `ModeleAnime._scenes_chargees`.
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
- Étape 327 : modèles faits avec Blender sur le PC de Nicolas (`outils/modeles/construire_effets.py` → `.obj` SANS matériau
  dans `modeles/effets/`, `.obj.import` avec `generate_tangents=false`). Feu = shader `systemes/visuel/feu.gdshader`
  (unshaded : chaleur = face caméra × position le long de `axe`, ondulation des sommets avec `TIME`) sur la boule de
  feu (`boule_de_feu.tscn`, aussi le Pyromancien) et `BouleExplosion` (`acteurs/effets/boule_explosion.gd`, enfant de
  `impact_feu.tscn`, suit `EffetPonctuel.taille`). `TourneSurPlace` (`systemes/visuel/tourne_sur_place.gd`) : rotation
  décorative (orbe d'eau). Élémentaire : `Corps` = roche (origine au sol) + enfants `Yeux`, `Coeur`, `Queue`,
  `PoingGauche`/`PoingDroit` (même `materiau` que le corps, animés dans `Elementaire._process`), `Cheveux`
  (`Elementaire.cheveux`, réglé par chaque variante). Spectre : `Corps` = robe à capuche (`Yeux` de la base cachés).
- Cercles (étape 416) :
  `CercleCanalisation.poser(porteur, couleur, diametre, lanceur_suivi)` / `enlever(cercle)` (static,
  `acteurs/effets/cercle_canalisation.gd`, forme et matériaux partagés, retiré tout seul si le lanceur suivi disparaît) :
  TOUTE nouvelle canalisation (sort, ennemi, allié) pose un cercle sous le lanceur (`DIAMETRE_HEROS` / `DIAMETRE_BOSS`) et
  sous sa cible (`DIAMETRE_CIBLE`), et les enlève quand elle s'arrête.
- Tenue Boxeur thaï (étape 433) : `donnees/tenues/boxeur.tres` → fiche `donnees/modeles/heros_taijutsu.tres`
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
- Traces au sol d'un `EffetAtelier` (`objets_fixes`) : posées à `HAUTEUR_TRACE` même si l'effet éclate en l'air.
- Commandes à l'atelier : 3e partie de `docs/MODELES_DECORS.md` et `docs/MODELES_ENNEMIS.md`.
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
- ZONES AU SOL : toute zone qui montre où un coup tombe a la matière `MateriauZone` (`systemes/visuel/materiau_zone.gd`, `zone_lumiere.gdshader` : `part()`,
  `rectangle()`, `croix()`, `unie()` ; `avancement` 0 à 1 = le front, `eclat`) ; `VisuelArc.montrer(..., avancement)`. FEUX : `ZoneElement.modele_feu` /
  `rayon_du_feu`, 26 au plus à la fois (`FEUX_MAX`). `ModeleEffet.enchainer(debut, boucle)`, `creer_a_cote(porteur, chemin)`, `finir()`.
  ÉLÉMENTS : `CoupsElementaires` (nœud du héros ; `habiller(projectile)` ; niveau en meta `NIVEAU` : 2 = sillage, dès la 1re carte d'élément du COMBO, `allumer_le_sillage()`, étape 603) : un nouveau coup de
  PIED s'ajoute à `QUI_FRAPPE`, un projectile qui a déjà son effet à `SANS_ENVELOPPE`. `MalusElementaires` (nœud de chaque ennemi, lit ses statuts tout
  seul ; `voile_de()`). `TechniqueCoup.dessine_sa_trace()` vrai = la zone au sol du coup se fait discrète. `SilhouetteNeon.laisser_neon()`.
- FEU AU SOL : `FeuAuSol` (`acteurs/effets/feu_au_sol.gd` : `ajouter_un_rectangle()`, `ajouter_un_rond()`, `hostile` = liseré rouge, `s_eteindre()`) = le dessin
  de TOUTE zone de feu qui dure ; elle donne sa forme exacte, jamais un rond dans un rectangle. `FLAMMES_EN_TOUT` 480.
  COULEURS D'UN SHADER : en rendu Compatibility (Godot 4.7), ce qu'on écrit dans `ALBEDO` et `EMISSION` est lu « comme à l'écran » (sRGB, comme dans le sélecteur de
  couleurs) : Godot le rend linéaire après. Les facteurs d'un .glb (`emissiveFactor`) sont LINÉAIRES : les convertir avant de les recopier (sinon l'orange devient rouge).
- UN CORPS QU'ON VOIT À TRAVERS : `CorpsTransparent.new(modele_anime, garder_les_lueurs)` puis `cacher(oui)` : il prépare des copies transparentes et les échange. Jamais changer la
  `transparency` d'un matériau en jeu (à-coup sur téléphone). Exemple : `BrumeVampire` (étape 638). Beaucoup de copies d'un petit modèle : un `MultiMesh` par morceau (`NueeVampire`).
- FICHES DE MODÈLES (`DescriptionModele`) : jamais de `preload` d'une fiche `.tres` dans `partie.gd` (étape 640) : elle a besoin de ce script, Godot tourne en rond et refuse des dizaines de
  scripts (« Cannot assign a value of type Resource to constant »). `verif.py` ne le voit pas, seul un vrai import le montre. Écrire son chemin, et `load()` derrière le chargement.
- LE SOIN : `EffetSoin.montrer(qui, rendus, maximum)`, appelé par `Joueur.soigner()` (tous les soins du héros y passent). Sur la barre : `SoinDeBarre` (`plaque_joueur.gd`).
