# Optimisation du travail avec Claude

Idées pour réduire les calculs de Claude **sans baisser la qualité**. Gardées de côté à la demande de la personne
le 24/12/2026, puis **appliquées le 30/12/2026** (étape 635, plan A à E plus bas).

## Ce qui a été mesuré (24/12/2026, environ 6 heures de travail sur le jeu)
- 228 étapes ; à chacune, Claude relit toute la conversation (environ 305 000 « tokens », des morceaux de mots).
- `CLAUDE.md` (152 Ko) compte pour environ un sixième de cette relecture (estimation).
- 36 images regardées : quelques pour cent du total (estimation).
- L'atelier 3D est une conversation à part : il n'a pas été mesuré. Les images y pèsent sûrement plus.

## Nouvelle mesure (30/12/2026, trois jours de travail : 920 opérations)
- À chaque étape, Claude relit en moyenne 335 000 morceaux de mots (toute la conversation). `CLAUDE.md` a grossi : 180 Ko, 1 571 lignes (conseil officiel : moins de 200 lignes).
- Où vont les opérations : lire et chercher 50 %, essais et photos sur GitHub 23 %, modifier 11 %. Seulement 110 sur 920 touchent aux documents.
- Où va le temps : 201 minutes à attendre GitHub, 165 minutes à travailler. La mise en ligne joue deux longues vérifications l'une APRÈS l'autre (286 s puis 327 s).

## Plan accepté et appliqué le 30/12/2026, étape 635 (condition de la personne : ne jamais entraver la qualité du jeu)
A. **Fiches qui s'ouvrent toutes seules** : couper `CLAUDE.md` en fiches par thème dans `.claude/rules/`, avec la liste des dossiers concernés (`paths`). Claude Code ouvre la fiche
   quand Claude lit un fichier de ce dossier (avec Read, Edit, Write, `cat` ou `head` ; PAS quand il le change par `sed -i` ou un script : toujours lire avant). Rien n'est supprimé ;
   les pièges dangereux restent dans `CLAUDE.md`. Vérifié : en lisant la Valseuse, seules les fiches « ennemis » et « boss » se sont ouvertes.
B. **`/clear` entre deux grands sujets**, avec une page `docs/EN_COURS.md` (questions en attente, travail commencé, dernière étape, dernière mise à jour), relue au début de chaque conversation.
C. **Mise en ligne plus rapide** : les deux vérifications sur deux machines en même temps, puis coupées par moitié de mondes. Les mêmes vérifications, sans en retirer.
D. **Outils de Claude rangés dans `outils/`** : une commande pour envoyer, attendre, lire les erreurs et préparer la planche de photos ; une autre pour la fin d'une demande (mise à jour,
   Lexique, journal).
E. **Une carte du jeu** : pour chaque chose (sort, coup, boss, écran), les fichiers qui la font. Fabriquée par un script, donc toujours juste.

**Mesuré le 30/12/2026** (construction 52818424259, sans compter une panne de GitHub de 4 heures) : la mise en ligne prend 5 min 49 s, contre 12 min 57 s le matin même. Les 4 vérifications
vont au bout, avec 890 lignes « VERIF » (860 avant) : rien n'a été retiré.
F. **Les noms qui n'existent pas** (ajouté le 30/12/2026) : `verif.py` cherche aussi, en une seconde, les types, fonctions et variables inconnus (`noms.py`). Une faute de ce genre a coûté
   un aller-retour sur GitHub pour l'essai de la Valseuse ; elle se voit maintenant avant l'envoi.
Refusé d'avance, car cela toucherait à la qualité : moins de vérifications, moins de photos des nouveautés, un modèle de Claude moins fort.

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
