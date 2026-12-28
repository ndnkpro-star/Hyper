# Commande pour l'atelier 3D : corbeaux, Ten-Chi-Jin, Envol et la faux du Maudit (28/12/2026)

Le jeu marche déjà sans cette commande : tout joue des gestes de secours et des formes faites en code.
- **Partie 1, les 5 animations du héros** : dès qu'elles sont livrées sous ces noms, le jeu les prend tout seul.
- **Partie 2, les 3 modèles** : facultatifs ; je les branche à la livraison.

## Partie 1 : les animations

**Où** : dans le fichier déjà livré `modeles/animations/jet.glb`, À CÔTÉ de `Jet_Double_Shuriken` (ne rien retirer).

**Règles** (les mêmes que d'habitude) : squelette du chevalier KayKit (« Rig »), animations seules, noms recopiés EXACTEMENT, gestes grands et lisibles
de loin (le héros est vu d'en haut, petit à l'écran). Le héros reste **sur place** : c'est le jeu qui le fait avancer et monter.

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Jet_Corbeaux` | 1,24 s | Un geste LENT de maître des corbeaux. Il croise les avant-bras devant son visage, tête baissée ; il les écarte lentement, paumes vers le ciel, le buste se redresse, la tête se lève (trois corbeaux naissent de chaque côté). Puis il **croise les deux bras d'un coup sec devant lui**, comme des ciseaux, un pied en avant | bras croisés 0 à 8 %, grands ouverts à 34 % et tenus (il tremble un peu) jusqu'à 42 %, **les bras se croisent à 48 %** (les corbeaux partent), pose tenue jusqu'à 72 %, garde à 100 % |
| `Jet_Ciel` | 0,92 s | Contre un ennemi en l'air. Il plie les genoux, recule l'épaule droite, puis lance un kunai **vers le haut et devant lui**, bras droit tendu vers le ciel, le corps en arc, talon gauche levé | bras armé à 18 %, **lâcher à 34 %**, pose tenue jusqu'à 60 %, garde à 100 % |
| `Jet_Roue` | 0,92 s | Contre un ennemi debout. Il fait un tour sur lui-même en se baissant, une main près du sol, et **lance la roue au ras du sol**, comme une boule de bowling géante : bras droit qui passe de derrière à devant, genou gauche presque à terre | tour de 0 à 26 %, **lâcher à 34 %**, main tendue devant jusqu'à 58 %, garde à 100 % |
| `Jet_Sabre` | 0,95 s | Contre un ennemi à terre : LE coup de sabre. Très bas, main droite sur une poignée imaginaire à la hanche GAUCHE, le regard caché ; un temps d'arrêt ; puis il **dégaine à l'horizontale**, de sa gauche à sa droite, le bras droit complètement déplié, tout le corps suit. Il finit de dos aux trois quarts, bras tendu, **immobile** | accroupi de 0 à 12 %, arrêt total jusqu'à 28 %, **la lame passe devant lui à 32 %**, bras au bout à 36 %, **immobile de 36 à 70 %** (c'est ce silence qui fait la force du coup), retour en garde |
| `Envol_Tourbillon` | 0,78 s | Sort de vent. En l'air, il tourne **3 tours complets** autour de son axe vertical et donne **3 coups de pied circulaires**, jambe tendue à l'horizontale (droite, gauche, droite), l'autre repliée. Les bras serrés, puis ouverts à chaque coup | départ accroupi à 0 %, **pied tendu à 16 %, à 50 % et à 84 %**, réception genoux pliés à 100 % |

- Les instants en gras sont ce qui compte le plus. S'ils changent, me le dire dans la fiche.
- `Jet_Sabre` : le sabre géant (5 m) est dessiné par le jeu, dans l'axe du bras droit, à 85 cm du sol. Ne pas modéliser d'épée dans l'animation.
- `Envol_Tourbillon` : mains vides OU arme en main (le sort se lance avec les trois armes) : garder les mains fermées près du corps.

## Partie 2 : les modèles (facultatif)

| Fichier | Ce qu'on voit | Détails |
|---|---|---|
| `modeles/effets/sorts/corbeau_tranchant.glb` | Un corbeau tout en arêtes, comme découpé au couteau : noir `#17121F`, bord des ailes et bec violets lumineux `#9B5CFF`, un œil blanc | Envergure 1,1 m, moins de 300 triangles, regarde vers +Z. Animations en boucle : `Sur_place` (0,42 s, un battement), `Vol` (0,16 s, ailes rasantes) |
| `modeles/effets/sorts/shuriken_roue.glb` | Le shuriken de 2 m qui roule debout : 4 lames courbes, anneau au centre, acier clair `#C9D6E6`, tranchants blancs | Debout dans le plan Y-Z (il roule vers +Z), origine au CENTRE. Moins de 600 triangles. Pas d'animation : le jeu le fait tourner |
| `modeles/creatures/faux_maudite.glb` | La faux de M le Maudit et de ses fantômes : manche d'os noir tordu, longue lame courbe rose rouge `#FF4080`, un petit masque de théâtre qui rit à la jointure | 2,6 m de long, origine à l'endroit où il la tient (un tiers du manche), lame vers -X. Moins de 700 triangles |

## À livrer
Un dossier `livraison/animations_corbeaux/` (le `jet.glb` complet) et, si les modèles sont faits, un dossier `livraison/modeles_corbeaux/`, chacun avec sa
`FICHE.md` (durées réelles, instants, ce qui a changé). Planches de contrôle : au moins 6 images par animation, de profil ET vues de la caméra du jeu.
