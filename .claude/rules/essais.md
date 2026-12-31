---
paths:
  - "systemes/verification/**"
  - "outils/essais/**"
  - ".github/workflows/**"
  - "outils/claude/**"
---

# Les essais en vrai et les photos sur GitHub

- BANC D'ESSAI (étape 444) : `-- --essai-images [--monde N] [--paysage]` (`systemes/verification/essai_images.gd`), lancé par GitHub avec
  un écran virtuel (`.github/workflows/essai_images.yml`, une machine par monde, le hub en étalon) : lignes « MESURE » (images/s, ms, dessins,
  triangles, mémoire) et captures en texte, relues par `outils/essais/lire_captures.py <journal> <dossier>`. Les images/s sont
  celles d'un processeur sans carte graphique : elles servent à COMPARER, pas à prédire un téléphone.
- Pas de coop dans ces mondes. Banc d'essai : `essai_ennemis.gd` joue chaque ennemi du monde (lignes « ENNEMI », photos `N-ennemi-*`).
- Essai de tout ce lot en vrai : `-- --photos --nouveautes` (`EssaiNouveautes`, lignes « ESSAI » du journal, + `PhotosNouveautes`) ; une seule séance :
  `gh api -X POST repos/<dépôt>/actions/workflows/photos.yml/dispatches -f ref=main -f 'inputs[quoi]=--monde 0 --nouveautes'`.
- Essai en vrai : `-- --photos --reglages` (`EssaiReglages`).
- Essais : `-- --photos --reglages` avec `--maudit`, `--jet`, `--sorts`, `--scenes` ou `--break`. Menu du maître d'armes : `docs/IDEES_MENU_ARMES.md`.
- Essais : `-- --photos --reglages --livraison` et `--portes a` / `b` (`EssaiLivraison`). `ennemi.gd` : 998 lignes (PLEIN).
- Essai : `-- --photos --reglages --lot-30 combat` ou `feux` (`EssaiLot30`).
- Essai : `-- --photos --reglages --lot-30b regles`, `cartes` ou `scenes` (`EssaiLot30b`).
- UNE COMMANDE POUR TOUT (étape 635, `outils/claude/github.py`, à lancer en arrière-plan) : `publier "message"` (carte, vérification, commit, envoi, attente de la version
  web, soucis), `envoyer "message"` (sans attendre ; `[skip ci]` tout seul si rien que des documents), `essai <nom> "--monde 0 --reglages --mon-essai"` (lance la séance de
  photos, écrit les lignes « ESSAI », range les photos et fait les planches), `web` / `lire` (relire). Envoyer AVANT de lancer un essai : GitHub joue ce qui est sur `main`.
- Noms inconnus : `verif.py` appelle `noms.py` (types, fonctions, variables de nos classes). « KO nom inconnu » : soit une faute, soit un nom de Godot jamais utilisé avant ; dans ce
  cas, après l'avoir vérifié, `python3 outils/claude/noms.py --accepter` l'ajoute à `noms_godot.txt`. `Partie` n'est PAS un type (`partie.gd` n'a pas de `class_name`) : écrire `Node`.
- Un nouvel essai = un script `systemes/verification/essai_<sujet>.gd` (`static func tout(photographe)`) + son option dans `EssaiReglages.tout()`. Outils du photographe : `_images(n)`,
  `_placer_le_heros(depart, vers)`, `_poser(nom, place, delai)`, `_frapper(coup)`, `PhotosRessenti._suivre(photographe, nom, images)`, `EssaiNouveautes._place(photographe, arme)`.
- La version web vérifie le jeu sur 4 machines à la fois (étape 635) : le projet et le jeu exporté, chacun en 2 moitiés (`--verifier-decor --moitie 1` / `2`). Un nouvel essai
  long de `verifier_decor.gd` se range dans la moitié la plus courte (la 1re : boss et mondes 1 à 3 ; la 2e : mondes 4 à 7 et fin de partie). 335 s au plus chacune.
- ESSAYER DANS LE CONTENEUR, avant d'envoyer (31/12/2026 ; import 17 s, une séance de photos 1 à 3 min, trois à la fois) : télécharger `Godot_v4.7.2-stable_linux.x86_64.zip` (page « releases »
  du dépôt GitHub `godotengine/godot`), copier le jeu dans un dossier de TRAVAIL (jamais dans le dépôt : Godot y écrirait), puis `godot --path <copie> --headless --import` : les lignes
  « SCRIPT ERROR » montrent ce que `verif.py` ne voit pas (chargement en rond, étape 640). Ensuite la même commande que `photos.yml` : `xvfb-run -a -s "-screen 0 1280x1280x24" godot --path
  <copie> --rendering-method gl_compatibility --audio-driver Dummy --resolution 270x480 --fixed-fps 60 -- --photos --monde 0 --reglages --mon-essai`, et `lire_captures.py`.
- Essai : `-- --monde 1 --photos --reglages --miroirs` (`EssaiMiroirs`, étape 644 : la Galerie des glaces de la Valseuse, le modèle prêt avant le combat, la copie d'un coéquipier).
- Essai : `-- --photos --reglages --personnages soin`, `vampire` (avec `--monde 2`), `parieur` ou `shopper` (`EssaiPersonnages`, étapes 637 à 640), `nuee` (avec `--monde 2`,
  étape 643 : vol, poussée du héros, mur, coin, copie en coop). Le bord de la salle : `Salle.limites_du_sol(photographe.partie.salle_actuelle.point_depart, marge)` (vide avec le héros).
