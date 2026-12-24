# Optimisation du travail avec Claude

Idées pour réduire les calculs de Claude **sans baisser la qualité**. Gardées de côté à la demande de la personne
le 24/12/2026 : **rien n'est appliqué pour l'instant**. À relire ensemble quand elle en parle.

## Ce qui a été mesuré (24/12/2026, environ 6 heures de travail sur le jeu)
- 228 étapes ; à chacune, Claude relit toute la conversation (environ 305 000 « tokens », des morceaux de mots).
- `CLAUDE.md` (152 Ko) compte pour environ un sixième de cette relecture (estimation).
- 36 images regardées : quelques pour cent du total (estimation).
- L'atelier 3D est une conversation à part : il n'a pas été mesuré. Les images y pèsent sûrement plus.

## Les idées, de la plus utile à la moins utile
1. **Une nouvelle conversation par grand sujet** (un monde, un boss, une série de réglages) : Claude repart avec
   les règles et les décisions notées dans le projet, sans relire l'historique.
2. **Alléger `CLAUDE.md`** : garder l'essentiel (règles, conventions, pièges) et ranger les détails par thème
   (coop, armes, sorts, ennemis, boss, mondes, interface, effets...) dans des fichiers ouverts seulement au besoin.
   Rien n'est supprimé.
3. **Grouper les petites demandes** : chaque envoi relance vérifications, documentation et construction web.
4. **Atelier 3D : moins d'allers-retours.** Valider d'abord l'idée ou le croquis, puis une seule planche finale.
   Phrase à lui écrire : « Vérifie tes rendus toi-même et montre-moi seulement la planche finale. »
5. **Côté Claude** : attendre les photos et la construction web en une seule fois ; ne demander des photos que si
   l'image du jeu change.

## À ne pas économiser
- La vérification avant chaque envoi, et la construction web qui joue tous les mondes et tous les boss.
- Les photos d'un nouvel effet ou d'un nouveau modèle. Exemple : elles ont montré que la fin du dragon d'eau
  (Typhon mystique 3) était ratée, ce que les mesures ne disaient pas.
- Montrer moins de rendus à la personne fait gagner très peu : c'est le regard de Claude sur l'image qui coûte,
  et il protège la qualité.

## À faire AVANT de changer de conversation
Les petits outils de Claude sont dans le dossier temporaire de la conversation du 24/12/2026 et disparaîtront avec
elle. Il faudra d'abord les ranger dans `outils/`, sinon les refaire :
- la vérification complète avant un envoi (syntaxe, scènes, longueur des lignes et des fichiers) ;
- la création d'identifiants (UID) au format de Godot ;
- l'ajout d'une entrée au Lexique et d'une mise à jour au panneau du hub ;
- l'attente et la lecture de la construction web, des photos et du banc d'essai ;
- les planches d'images et la loupe pour regarder les photos.
