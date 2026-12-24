# description_modele.gd
# La fiche d'un modèle 3D animé (le héros, un ennemi) : quel fichier, à quelle taille,
# quels objets montrer ou cacher, et le nom de chacune de ses animations.
# Les noms écrits par défaut sont ceux des personnages du pack KayKit (licence CC0).
# Pour un modèle fait dans Blender : créer une nouvelle fiche et y écrire SES noms d'animations.
class_name DescriptionModele
extends Resource

## Le fichier du modèle (.glb, .gltf ou .tscn). Il est chargé pendant le jeu : si le fichier
## manque ou ne se charge pas, le personnage garde sa forme simple (sa capsule).
@export_file("*.glb", "*.gltf", "*.tscn") var fichier: String = ""
## Taille du modèle (1 = la taille du fichier).
@export var echelle: float = 1.0
## Une autre image des couleurs du modèle (vide = celle du fichier) : le même modèle,
## repeint (ex. le Frère de sang : le chevalier du héros en noir, avec une cape rouge).
@export_file("*.png") var texture: String = ""
## Faire faire demi-tour au modèle : les modèles glTF regardent vers +Z, nos personnages vers -Z.
@export var demi_tour: bool = true
## Les objets du modèle à toujours cacher (épées, boucliers en trop...).
@export var objets_caches: PackedStringArray = []
## L'objet tenu selon l'arme du héros : { identifiant de l'arme : nom de l'objet }.
## Les objets de cette liste qui ne vont pas avec l'arme du moment sont cachés.
## Le nom peut aussi être le chemin d'une scène (« res://... ») : elle est accrochée à la main
## droite (ex. le kunai de l'arme de jet : res://modeles/armes/kunai_en_main.tscn).
@export var objets_des_armes: Dictionary = {}
## Le moment où le coup porte dans les animations d'attaque (0,4 = aux 40 % de l'animation) :
## sert à caler l'animation sur le moment où l'attaque touche vraiment.
@export_range(0.1, 0.9) var moment_du_coup: float = 0.4
## Les animations dont le coup porte à un AUTRE moment : { nom de l'animation : moment }.
@export var moments_du_coup: Dictionary = {}
## Les objets du modèle à cacher avec une arme : { identifiant de l'arme : noms des objets }.
## Par défaut (étape 417) : les boucliers des chevaliers KayKit, cachés avec le Taijutsu
## (mains nues).
@export var objets_caches_par_arme: Dictionary = {
	"taijutsu": PackedStringArray([
		"Round_Shield", "Badge_Shield", "Rectangle_Shield", "Spike_Shield",
	]),
}
## Des fichiers d'animations EN PLUS (étape 417) : un .glb fait sur le même squelette (armature
## « Rig », mêmes os), ex. les coups du Taijutsu faits par l'atelier 3D. Leurs animations
## s'ajoutent à celles du modèle (un fichier absent est ignoré : le jeu garde ses gestes).
@export_file("*.glb", "*.gltf", "*.tscn") var animations_en_plus: PackedStringArray = []

@export_group("Objets ajoutés")
## Un objet à part (fichier .glb) tenu dans la main droite (vide = rien). Ex. l'épée d'un squelette.
@export_file("*.glb", "*.gltf", "*.tscn") var objet_main_droite: String = ""
## Un objet à part tenu dans la main gauche (vide = rien). Ex. un bouclier.
@export_file("*.glb", "*.gltf", "*.tscn") var objet_main_gauche: String = ""
## Le nom de l'os de chaque main, dans le squelette du modèle.
@export var os_main_droite: String = "handslot.r"
@export var os_main_gauche: String = "handslot.l"
## Un objet à part posé sur la tête (vide = rien). Ex. les oreilles du Loup-garou.
@export_file("*.glb", "*.gltf", "*.tscn") var objet_tete: String = ""
## Le nom de l'os de la tête, dans le squelette du modèle.
@export var os_tete: String = "head"
## Son portrait dans les dialogues : la hauteur (m) à laquelle il flotte pendant son animation de
## repos (The Lover), et la largeur (m) à laisser voir (0 = celle de sa tête ; plus pour des ailes).
@export var hauteur_de_vol: float = 0.0
@export var largeur_portrait: float = 0.0

@export_group("Déplacements")
@export var anim_repos: String = "Idle"
@export var anim_marche: String = "Walking_A"
@export var anim_course: String = "Running_A"
## Vitesse (m/s) à laquelle l'animation de marche est jouée à vitesse normale, pour un modèle
## de taille 1 (un modèle 2 fois plus grand fait des pas 2 fois plus longs : c'est compté).
@export var vitesse_marche: float = 2.5
## Vitesse (m/s) à laquelle l'animation de course est jouée à vitesse normale (taille 1).
@export var vitesse_course: float = 6.0
@export var anim_roulade: String = "Dodge_Forward"
## Sa course en cercle autour de sa proie (Boss.attaque_course), en boucle : la proie à sa DROITE,
## puis à sa GAUCHE (vide = sa course normale). Ex. le Loup-garou (étape 537).
@export var anim_course_droite: String = ""
@export var anim_course_gauche: String = ""
## Vrai : en course, le buste se penche et les bras partent tendus vers l'arrière
## (CourseBrasEnArriere, par-dessus l'animation de course ; tenue Ninja de l'ombre, étape 249).
@export var course_bras_en_arriere: bool = false

@export_group("Réactions")
@export var anim_touche: String = "Hit_A"
@export var anim_mort: String = "Death_A"
## Il marche à quatre pattes (loup, phoque...) : projeté par un coup, il retombe sur le flanc, pas
## sur le dos (ChuteProjetee, étape 457).
@export var quatre_pattes: bool = false
@export var anim_sort: String = "Spellcast_Shoot"
## Joué quand il apparaît (vide = aucune).
@export var anim_apparition: String = ""
## Joué quand il invoque des créatures (vide = celle du sort).
@export var anim_invocation: String = ""

@export_group("Gestes d'attaque")
## Un coup d'arme simple (Attaque.Geste.TAILLE).
@export var anim_taille: String = "1H_Melee_Attack_Chop"
## Un large coup de côté.
@export var anim_balayage: String = "1H_Melee_Attack_Slice_Horizontal"
## Un coup droit devant (zone étroite).
@export var anim_estoc: String = "1H_Melee_Attack_Stab"
## Un tour complet sur soi-même.
@export var anim_tournoiement: String = "2H_Melee_Attack_Spin"
## Un projectile lancé ou un objet posé.
@export var anim_lancer: String = "Throw"
## Un gros coup de haut en bas.
@export var anim_ecrasement: String = "2H_Melee_Attack_Chop"
## Un coup de poing (Attaque.Geste.COUP_DE_POING, arme Taijutsu, étape 417).
@export var anim_coup_de_poing: String = "Unarmed_Melee_Attack_Punch_A"
## Un coup de pied (vide = celle du coup de poing : les modèles KayKit n'en ont pas).
@export var anim_coup_de_pied: String = ""
## Les bras levés au-dessus de la tête, en boucle (il tient une boule de feu, un soleil... :
## animation de l'atelier 3D, fichier « bras_leves.glb » des animations en plus, étape 423).
## Absente du modèle : une image figée de « Cheer » à la place (ModeleAnime.lever_les_bras).
@export var anim_bras_leves: String = "Bras_leves"


# Le nom de l'animation qui correspond à ce geste d'attaque.
func animation_du_geste(geste: Attaque.Geste) -> String:
	var nom := anim_taille
	match geste:
		Attaque.Geste.BALAYAGE:
			nom = anim_balayage
		Attaque.Geste.ESTOC:
			nom = anim_estoc
		Attaque.Geste.TOURNOIEMENT:
			nom = anim_tournoiement
		Attaque.Geste.LANCER:
			nom = anim_lancer
		Attaque.Geste.ECRASEMENT:
			nom = anim_ecrasement
		Attaque.Geste.INVOCATION:
			nom = anim_invocation if not anim_invocation.is_empty() else anim_sort
		Attaque.Geste.COUP_DE_POING:
			nom = anim_coup_de_poing
		Attaque.Geste.COUP_DE_PIED:
			nom = anim_coup_de_pied if not anim_coup_de_pied.is_empty() else anim_coup_de_poing
	return nom
