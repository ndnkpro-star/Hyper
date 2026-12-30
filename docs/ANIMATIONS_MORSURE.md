# Commande pour l'atelier 3D : la morsure de la flaque (30/12/2026)

> **LIVRÉE ET INTÉGRÉE le 30/12/2026 (étape 632), autrement que commandée** : la personne a choisi avec l'atelier l'idée « la goutte ». C'est la flaque elle-même qui
> devient une gueule (`modeles/effets/sorts/flaque_mord.glb`, bougée par `acteurs/sorts/gueule_flaque.gd`) ; le héros ne sort plus de l'eau. Ni l'animation
> `Flaque_Morsure` ni la gueule d'eau de la partie 2 ne sont donc à faire. Ce qui suit est gardé pour mémoire.

Sort d'eau **Résurgence**, niveaux 2 et 3 : le héros est changé en flaque et glisse sous les ennemis. Quand il passe sous l'un d'eux, il **bondit hors de l'eau et
le mord**, puis replonge. Le jeu marche déjà sans cette commande : il joue un geste du Taijutsu (`Taijutsu_Charge_Tigre`) à la place.
- **Partie 1, l'animation du héros** : le jeu l'attend déjà sous ce nom ; une fois livrée, dis-le à la conversation du jeu, qui la branche.
- **Partie 2, la gueule d'eau** : facultative ; je la branche à la livraison.

## Partie 1 : l'animation

**Où** : un nouveau fichier `modeles/animations/morsure.glb` (animations seules, comme `jet.glb`).

**Règles** (les mêmes que d'habitude) : squelette du chevalier KayKit (« Rig »), nom recopié EXACTEMENT, geste grand et lisible de loin (le héros est vu d'en haut,
petit à l'écran). Le héros reste **sur place** : c'est le jeu qui le fait sortir du sol, monter et replonger.

| Nom | Durée | Ce que fait le héros | Les instants (en % de la durée) |
|---|---|---|---|
| `Flaque_Morsure` | 0,46 s | Il jaillit comme un requin. Au départ, le corps tendu vers le haut, bras collés au corps, tête renversée en arrière. En montant, il **ouvre les bras en grand**, l'un en haut, l'autre en bas, comme deux mâchoires, le buste cambré. Puis les deux bras **claquent l'un sur l'autre devant lui**, mains crochues, la tête plonge en avant avec eux : c'est la morsure. Il reste refermé sur sa proie, puis se laisse retomber en boule, tête la première | bras collés à 0 %, **mâchoires grandes ouvertes à 26 %**, **claquement à 39 %**, il serre jusqu'à 63 %, en boule, tête en bas à 100 % |

- Les instants en gras sont ce qui compte le plus : les dégâts tombent à **39 %**. S'ils changent, me le dire dans la fiche.
- On ne voit le héros que **des genoux à la tête** (le reste est sous l'eau) : tout doit se lire dans les bras, le buste et la tête. Les jambes serrées, pointes tendues.
- Mains vides : pas d'arme (le jeu la cache). Le héros est teint en bleu, comme fait d'eau : pas de texture à prévoir.
- Le geste se rejoue toutes les 0,5 s si la flaque reste sous un ennemi : la fin et le début doivent s'enchaîner sans à-coup.

## Partie 2 : la gueule d'eau (facultatif)

| Fichier | Ce qu'on voit | Détails |
|---|---|---|
| `modeles/effets/sorts/gueule_eau.glb` | Deux mâchoires d'eau qui sortent du sol autour de la proie et claquent : bleu franc `#38A0FF`, bord et dents en écume presque blanche `#E4F6FF`, aucun œil | 1,6 m de large, 1,4 m de haut une fois refermée, origine AU SOL au centre, regarde vers +Z. Moins de 500 triangles, 3 matières au plus, pas de transparence. Une animation `Mord`, 0,46 s : sort du sol jusqu'à 26 %, grande ouverte, **claque à 39 %**, gouttes qui giclent, puis retombe en flaque et disparaît (échelle 0) à 100 % |

## À livrer
Un dossier `livraison/animations_morsure/` (`morsure.glb`, et `gueule_eau.glb` si elle est faite) avec sa `FICHE.md` (durée réelle, instants, ce qui a changé).
Planches de contrôle : au moins 6 images, de profil ET vues de la caméra du jeu, coupées aux genoux.
