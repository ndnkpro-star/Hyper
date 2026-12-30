---
paths:
  - "interface/**"
  - "systemes/visuel/*"
  - "acteurs/effets/**"
  - "systemes/verification/essai_memoire.gd"
  - "outils/moteur/**"
  - "systemes/brouillons.gd"
  - "project.godot"
---

# Ne pas ralentir le téléphone ni remplir sa mémoire : textes, lettres, matériaux, puce graphique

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
- Fluidité : `Jeu._changer_de_scene()` ferme son `Rideau` (« Chargement… ») 2 images avant de changer de scène et le
  rouvre 3 images après (le changement est donc différé : `Jeu.changement_en_cours`) ; soleils en
  `directional_shadow_mode = 0` (une passe) ; formes partagées dans `TraitLumineux` et `CercleApparition` (préférer
  `material_override` + une forme `static` pour tout effet fréquent) ; `ChiffreDegats.NOMBRE_MAX` (24) ; statue du
  hub : copies transparentes préparées et échangées (ne jamais changer `transparency` d'un matériau en jeu) ;
  `Statuts` ne refait ses textes que quand ils changent. `ennemi.gd` est à 998 lignes (limite 1000).
- FUITE DE MÉMOIRE TROUVÉE :
  chaque taille de police utilisée (Label3D, `font_size_override`...) garde ses lettres en mémoire pour toujours :
  JAMAIS de taille de police qui varie avec un nombre (dégâts...) : une taille fixe, et agrandir par `pixel_size`
  (`ChiffreDegats.POLICE_UNIQUE`) ou `scale`. Essai d'une vraie partie jouée seule : `godot --headless --fixed-fps 60
  -- --partie-auto` (`outils/essais/partie_auto.gd`, lancé par `Jeu._ready()`), lignes « AUTO » (mémoire par salle).
- RÈGLE : ne JAMAIS relire la mémoire de la puce graphique pendant le jeu (sur le web, tout le jeu attend, et Safari finit par couper l'image) :
  pas de `bake_mesh_from_current_skeleton_pose()`, `Mesh.surface_get_arrays()`, `get_image()`, `ArrayMesh.create_from` ou `SurfaceTool.create_from` sur
  un modèle chargé, sauf pendant un chargement. Copie figée d'un modèle animé = `PoseFigee.prendre(forme)` (`systemes/visuel/pose_figee.gd` : même
  forme, copie des os). Un effet laissé plusieurs fois par seconde RESSERT (réserve), il n'est pas refabriqué.
- RÈGLE : rien de ce qu'on garde sur l'appareil (`user://`) pour aller plus vite ne doit GROSSIR sans fin : toujours une limite, et un tri par lieu
  ou par version. Un essai sur un appareil neuf ne voit pas ce genre de défaut : `essai_safari.js --avant "<arguments>"` joue d'abord une première
  séance (entrée `avant` du workflow), puis `--essai-combat --rencontres` (la Loterie et le Frère de sang entre deux combats).
  Un matériau 3D de plus = environ 4 à 8 programmes sur la puce. `gardien.html` : les 4 programmes « par défaut » de Godot 4.7 deviennent vides (reconnus
  à leurs premières lignes, `PAR_DEFAUT` ; à vérifier à chaque changement de version de Godot : « dessins avec eux » doit rester à 0 dans l'essai), et
  les textes des shaders sont rendus dès que le programme est fait. `project.godot` : `driver/depth_prepass/enable.web=false` (Safari cache le nom de
  la puce, donc Godot dessinait tout deux fois).
- RÈGLE DES TEXTES : un `Label` ou un `RichTextLabel` qui va à la ligne (`autowrap_mode`) et qui n'a pas encore de largeur (menu fermé, onglet caché, nœud pas encore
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
