# Les polices du jeu

## Police des emojis

`emoji.ttf` : une petite partie de la police **Noto Color Emoji** (Google, licence SIL Open Font
License 1.1, voir `OFL.txt`), avec seulement quelques dizaines d'emojis utiles au jeu (feu, vent,
foudre, armes, potions, trésors...). La police entière pèse plus de 10 Mo : trop lourd pour la
version web.

Pourquoi une police ? Dans un navigateur (version web, iPhone), Godot ne peut pas utiliser les emojis
du système : sans cette police, ils s'afficheraient comme des carrés vides. L'autoload `Ecran`
l'ajoute en « police de secours » de la police par défaut au démarrage.

Emojis inclus :
🔥💨⚡❄🧊🌀🌪💧🌊☠🦠💀🗡⚔🏹🛡🪓🔪🔨🪄🔮💎💰🪙🏆👑💍📿🧪⚗🍀🌿🌱🍄🌙⭐🌟✨☀🌩💥🎯❤💚💙💜🩸⏳⌛🔋🧲🪶🦴👢🧤🎒🗝🕯📜💣🧨🌋🪨🐉🕸🦇👁🌑🌞🧿⛓🪤🩹⚙🎰🔄🎫🐸🥋👊🦶🤼🎳🏅🧭🌾🏺⚱🪷

Pour en ajouter : prendre la police complète (paquet Ubuntu `fonts-noto-color-emoji`), puis
`pyftsubset NotoColorEmoji.ttf --unicodes-file=codes.txt --output-file=emoji.ttf --no-layout-closure`
(outil `fonttools`), avec dans `codes.txt` les points de code de TOUS les emojis voulus (anciens et
nouveaux), sans le sélecteur U+FE0F. N'écrire les emojis dans les données que sans U+FE0F.
Puis `python3 outils/polices/alleger_emojis.py interface/polices/emoji.ttf` (étape 544) : les emojis un
peu réduits (116 points de large) prennent 4 fois moins de mémoire graphique, sans différence visible.

## Les écritures du style « Verre » (étape 494)

Choisies par la personne le 23/12/2026 (étape 495) : titres « Rempart », textes « Piazzolla ». Une dernière
vérification est prévue (voir `docs/PEAUFINAGE.md`). Un seul outil les change toutes :
`outils/polices/preparer_polices.py` (ex. `... rempart piazzolla`). Il règle aussi la hauteur des lignes, pour
que les cartes et les menus gardent la même taille quelle que soit l'écriture.

- `titres.ttf` (« Hyper Titres ») : tirée de **Grenze** (Omnibus-Type, licence SIL Open Font License 1.1, voir
  `OFL_grenze.txt`). C'est « Rempart » : serrée et droite, pour les titres et les boutons.
- `texte.ttf` et `texte_gras.ttf` (« Hyper Texte ») : tirées de **Piazzolla** (Huerta Tipográfica, même licence,
  voir `OFL_piazzolla.txt`). Un livre de contes, un peu anguleux, pour tout ce qui se lit.
- Les flèches (← ↑ → ↓) des titres viennent aussi de **Piazzolla**.

Elles sont préparées avec `fonttools` : une seule graisse, seulement les lettres latines (accents
compris), des chiffres « alignés » (tous de la même hauteur). Comme elles sont modifiées, la licence leur
demande un autre nom (« Hyper ... »).

Elles sont utilisées par le thème `interface/theme_verre.tres` (avec la police des emojis en secours).
