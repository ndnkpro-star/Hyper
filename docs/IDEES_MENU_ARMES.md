# Le menu du maître d'armes : propositions d'ergonomie (28/12/2026)

**Rien n'est codé : en attente du choix de la personne.** Une page privée, « Menu du maître d'armes », contient un prototype à essayer au doigt
(son lien est dans la conversation). Le style (Verre, or, noir fumé) ne change pas : « ne change rien en terme de DA ».

**Ce qui gêne aujourd'hui** : une seule longue page ; en bas de la liste on ne voit plus son combo ; « Fermer » et « Retirer » tout en bas ; un coup
verrouillé prend autant de place qu'un autre ; rien ne dit d'un coup d'œil ce qu'un coup fait à l'ennemi ; l'attaque chargée n'est décrite nulle part.

| N° | Idée | Conseil |
|---|---|---|
| 1 | Équipement toujours visible en haut (arme, 3 coups, chargée, spéciale, sort) : un seul écran, plus d'onglets | oui |
| 2 | Un toucher place le coup, la case suivante est choisie toute seule ; retoucher une case dorée la vide | oui |
| 3 | « Fermer » et les autres boutons toujours sous le doigt | oui |
| 4 | Étiquettes d'effet : À terre, En l'air, Projette, De loin, Brise | oui |
| 5 | Filtres par effet | oui |
| 6 | La ligne du combo : total des dégâts, suite des effets, et si la spéciale sera possible | oui |
| 7 | Coups secrets regroupés en une ligne, avec la barre du prochain | oui |
| 8 | Comparer : + ou - de dégâts par rapport au coup remplacé | oui |
| 9 | « Essayer au mannequin » | oui |
| 10 | 3 combos enregistrés par arme | à voir |
| 11 | Appui long : le héros joue le coup en 3D dans une petite fenêtre | à voir (le plus long à faire) |
| 12 | Téléphone couché : deux colonnes | oui |

Pour coder : `interface/menu_armes.gd` / `.tscn` (560 lignes : prévoir un script à part pour le bandeau d'équipement) ; les étiquettes demandent un
nouveau réglage sur `Attaque` (une liste d'effets), rempli pour les 28 coups et les 8 spéciales.
