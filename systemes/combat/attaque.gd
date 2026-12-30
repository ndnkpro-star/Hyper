# attaque.gd
# Décrit UNE attaque : ses dégâts, la zone qu'elle touche, son rythme...
# C'est une « ressource » : un paquet de données qu'on enregistre dans un
# fichier .tres et qu'on règle dans l'Inspecteur, sans toucher au code.
# Faire évoluer une arme, ce sera modifier ou remplacer ces données.
# Les lignes qui commencent par ## s'affichent en bulle d'aide dans l'Inspecteur.
class_name Attaque
extends Resource

## Le geste du personnage (son animation) quand il lance ce coup. Chaque modèle 3D dit quelle
## animation correspond à chaque geste (voir DescriptionModele). (Étape 417 : coup de poing et
## coup de pied, pour l'arme Taijutsu ; toujours AJOUTER à la fin : les scènes gardent des numéros.)
enum Geste {
	AUTOMATIQUE, TAILLE, BALAYAGE, ESTOC, TOURNOIEMENT, LANCER, ECRASEMENT, INVOCATION,
	COUP_DE_POING, COUP_DE_PIED,
}

# Rayon approximatif d'un personnage : une cible est touchée dès que son
# bord entre dans la zone, pas seulement son centre.
const RAYON_CIBLE: float = 0.4
# Un très grand corps (étape 506 : la Veuve de minuit) note le sien ici (set_meta) : voir rayon_de.
const META_RAYON: StringName = &"rayon_cible"

# Les étiquettes d'effet (étape 585) : la valeur de chacune dans « effets », et leurs noms.
const EFFET_A_TERRE: int = 1
const EFFET_EN_L_AIR: int = 2
const EFFET_PROJETTE: int = 4
const EFFET_ATTIRE: int = 8
const EFFET_DE_LOIN: int = 16
const EFFET_BRISE: int = 32
const NOMS_EFFETS: Array[String] = [
	"À terre", "En l'air", "Projette", "Attire", "De loin", "Brise",
]

@export var nom: String = "Attaque"
## Ce que le coup a de spécial, en quelques mots (affiché chez le maître d'armes).
## Ex. « Touche tous les ennemis alignés. » Vide = rien de spécial.
## 40 caractères au plus : le texte ne passe pas à la ligne (écrans de téléphone).
@export var description: String = ""
## Ses ÉTIQUETTES chez le maître d'armes (étape 585) : ce qu'il fait à l'ennemi. À remplir pour
## tout nouveau coup. (Elles n'ont aucun effet dans le jeu : elles décrivent.)
@export_flags("À terre", "En l'air", "Projette", "Attire", "De loin", "Brise") var effets: int = 0
## Ce qu'il lui faut pour partir (ex. le Coup de grâce : un ennemi à terre). 0 = rien.
@export_flags("À terre", "En l'air", "Projeté") var demande: int = 0

@export_group("Dégâts")
## Points de vie retirés à la cible.
@export var degats: float = 10.0
## Catégorie pour certains bonus (ex. &"eau" : les gouttes et les orbes d'eau, renforcées par
## l'amélioration Marée haute). Vide = aucune.
@export var categorie: StringName = &""
## Force avec laquelle la cible est repoussée.
@export var recul: float = 4.0
## Attaque de POUSSÉE (étape 295, demande du 18/12/2026) : un coup d'ennemi qui projette le héros
## 6 m en arrière, en ligne droite. S'il heurte un obstacle (mur, pilier... pas un ennemi), il tombe
## et reste étourdi 1 s ; sinon il glisse et se rattrape (voir ProjectionJoueur).
@export var poussee: bool = false
## Longueur (m) du vol d'un coup de poussée (étape 414 : la Ruée d'orage du Marché noir, 12 m).
@export var distance_poussee: float = 6.0
## Cette poussée fait ROULER le héros au sol (une grosse charge) ; sinon il encaisse debout.
@export var poussee_au_sol: bool = false
## Coup qui PROJETTE les ennemis (étape 406, demande du 19/12/2026 : la Boule de feu) : distance
## (m) du vol de l'ennemi touché, loin du coup (0 = non). Pas les boss, sauf si le coup les
## achève (voir ProjectionEnnemi).
@export var projection: float = 0.0
## Coup IMPARABLE (étape 407, le Marché noir) : ni la Substitution, ni le Bouclier d'Âme sœur ne
## l'arrêtent (la roulade, elle, l'évite toujours).
@export var imparable: bool = false
## Coup du héros qui BRISE LES BOUCLIERS (étape 520, le Fend-terre de l'épée) : il passe les
## protections des ennemis comme une attaque chargée ou une spéciale (voir Coup.est_fort).
@export var brise_boucliers: bool = false
## Ses dégâts comptent ce nombre de fois pour la barre de break d'un boss (étape 578 ; 1 = normal).
@export var force_break: float = 1.0
## Coup de l'arme du héros : l'énergie qu'il dépense quand il frappe (étape 605, voir Endurance ;
## il n'en paie que la moitié, étapes 608 et 609 : écrire ici le nombre ENTIER).
## -1 = tous ses dégâts de base sur un ennemi (ses frappes ou ses projectiles additionnés). À écrire
## si le coup frappe autrement que par ces réglages (ex. les 6 coups de pied de la Bicyclette).
@export var cout_energie: float = -1.0
## Si le coût change d'une fois à l'autre (Ten-Chi-Jin : 40 à 90) : le plus petit (x) et le plus
## grand (y), en nombres entiers eux aussi. Seulement pour le texte du maître d'armes.
@export var cout_energie_entre: Vector2 = Vector2.ZERO
## Attaque spéciale : si elle achève un ennemi, son énergie est rendue (étape 610, demande du
## 29/12/2026 : le Coup de grâce de l'épée).
@export var energie_rendue_si_victoire: bool = false
## ... et elle donne cette énergie EN PLUS (étape 612, demande du 30/12/2026 : la Poursuite lunaire,
## 80). Une fois par spéciale, même si elle achève plusieurs ennemis.
@export var energie_gagnee_si_victoire: float = 0.0

@export_group("Zone touchée")
## Distance maximale du coup, en mètres.
@export var portee: float = 1.8
## Largeur de l'arc devant le personnage, en degrés (360 = tout autour).
@export_range(0.0, 360.0) var angle: float = 90.0
## Si plus grand que 0 : la zone est un RECTANGLE de cette largeur (m) devant le personnage,
## profond de « portee » mètres (au lieu d'un arc). Ex. la morsure du loup-garou.
@export var largeur_rectangle: float = 0.0
## Avec un rectangle : si plus grand que 0, le coup touche AUSSI tout autour du personnage, sur ce
## rayon (m) : un peu derrière et sur les côtés (étape 551, le Fend-terre de l'épée).
@export var rayon_autour: float = 0.0

@export_group("Rythme (en secondes)")
## L'élan avant le coup : c'est ce qui permet à l'adversaire de le voir venir.
@export var duree_preparation: float = 0.1
## Le moment où le coup peut toucher.
@export var duree_active: float = 0.12
## Le temps de se remettre en garde après le coup.
@export var duree_recuperation: float = 0.25
## Nombre de frappes pendant le moment où le coup peut toucher (ex. X, de l'épée : 2).
## Ce moment est coupé en parts égales ; chaque frappe touche chaque cible une fois. Pour le joueur.
@export var nombre_frappes: int = 1

@export_group("Éléments")
## Les éléments portés par cette attaque : chacun pose son statut sur la cible touchée.
## Les bonus de niveau en ajoutent pendant la partie.
@export var elements: Array[Element] = []
## Cumuls en plus posés par chaque élément de l'attaque (ex. Torrent niv. 2 : 1, soit 2 cumuls).
@export var cumuls_en_plus: int = 0
## Si coché : quand le coup part, chacun de ses éléments qui a une « Scene Zone » la laisse au sol,
## autour du lanceur (ex. le Tourbillon de feu laisse une zone qui brûle).
@export var laisse_zone_element: bool = false
## Si coché : le coup détruit les projectiles adverses qui sont dans sa zone
## (ex. la Bourrasque dissipe les flèches).
@export var annule_projectiles: bool = false
## Vol de vie : part des dégâts infligés rendue en PV au lanceur (1 = autant que les dégâts ;
## ex. la morsure du vampire). Pour les ennemis.
@export var vol_de_vie: float = 0.0

@export_group("Effets des bonus de foudre")
## Attaque spéciale : si elle achève un ennemi, elle est prête aussitôt (sa recharge est rendue).
## Allumé par le bonus « Spéciale de foudre ».
@export var recharge_rendue_si_victoire: bool = false
## Quand le coup part, un éclair frappe TOUS les ennemis qui portent déjà cet élément, à
## n'importe quelle distance, et leur en pose 1 cumul de plus. Posé par le « Tourbillon de foudre ».
@export var element_eclair: Element

@export_group("Effets des bonus de vent")
## Attaque chargée : pendant qu'on la CHARGE, les ennemis proches sont attirés vers le joueur,
## à cette vitesse (m/s ; 0 = rien). Allumé par le « Tourbillon de vent » (étape 160).
@export var attraction_pendant_charge: float = 0.0
## Distance (m) jusqu'à laquelle les ennemis sont attirés pendant la charge.
@export var rayon_attraction_charge: float = 6.0
## Multiplie la poussée du coup (recul de l'attaque + recul du vent) : 0,5 = deux fois moins
## loin. Réglé par le « Tourbillon de vent » (étape 173).
@export var facteur_recul: float = 1.0

@export_group("Statut posé")
## Un statut posé par le coup lui-même sur chaque ennemi touché, en plus des éléments
## (ex. un coup qui étourdit). Pas sur ceux qui résistent aux interruptions (boss...).
@export var statut_pose: Statut
## Durée de ce statut, en secondes (0 = sa durée normale).
@export var duree_statut_pose: float = 0.0

@export_group("Sur le lanceur (Potion)")
## Points de vie rendus au joueur quand le coup part (la Potion : 50). Étape 214.
@export var soin_lanceur: float = 0.0
## Statuts posés sur le joueur quand le coup part, pour leur durée (ex. Potion d'eau :
## Régénération ; Potion de foudre : Célérité). Rempli par les cartes d'élément (étape 215).
@export var statuts_lanceur: Array[Statut] = []
## Si plus de 0 : la zone de chaque élément du coup qui en a une (le feu) est laissée sous le
## joueur quand le coup part, pendant ce temps (s). Ex. Potion de feu : 10 s.
@export var duree_zone_lanceur: float = 0.0

@export_group("Mouvement")
## Distance parcourue en avant pendant le coup (0 = sur place ; négative = en reculant).
@export var avancee: float = 0.0
## Vitesse de déplacement autorisée pendant l'attaque (0 = immobile, 1 = normale). Pour le héros,
## jamais moins de 0,5 depuis l'étape 290 (CombatJoueur.DEPLACEMENT_EN_ATTAQUE), sauf une ruée.
@export_range(0.0, 1.0) var facteur_deplacement: float = 0.2
## Si coché (joueur) : pendant le coup (phase active), le héros fait un SAUT PÉRILLEUX vers
## l'arrière (un tour complet en l'air). Avec une « Avancee » négative, il recule en même temps
## (ex. le Parchemin explosif de l'arme de jet).
@export var saut_perilleux: bool = false

@export_group("Traversée et ruée")
## Distance (m) jusqu'à laquelle un ennemi est visé (Traversée de l'épée, Danse des ombres).
@export var portee_traversee: float = 5.0
## Longueur (m) de la roulade quand aucun ennemi n'est devant (Traversée), ou de la ruée (Danse
## des ombres).
@export var roulade_sans_cible: float = 3.0
## Si coché : pendant la préparation (« Duree Preparation »), une RUÉE en ligne droite, longue de
## « Roulade Sans Cible » m, à travers TOUS les ennemis du chemin, invulnérable (ex. la Danse des
## ombres de l'arme de jet). La Traversée de l'épée, elle, est une technique (étape 547 :
## acteurs/joueur/epee/technique_traversee.gd).
@export var traverse_tout: bool = false
## Un objet planté dans chaque ennemi frôlé par la ruée (une scène ParcheminExplosif : ex. un
## kunai d'ombre qui explose). Ses dégâts et son rayon d'explosion sont ceux de cette attaque.
## (Pour une Substitution : la bûche laissée à la place du joueur.)
@export var scene_marque: PackedScene
## Les objets plantés explosent tous ensemble, ce temps (s) après la fin de la ruée.
## (Pour une Substitution : la bûche explose ce temps après le coup évité.)
@export var delai_marques: float = 1.0
## Des particules laissées derrière le joueur pendant la ruée (un CPUParticles3D : ex. une
## fumée d'ombre).
@export var scene_trainee: PackedScene

@export_group("Substitution")
## Si renseigné : ce statut est posé sur le joueur quand le coup part. Tant qu'il l'a, le
## PREMIER coup qu'il reçoit est évité : une bûche (« Scene Marque ») apparaît à sa place et
## explose (dégâts et rayon de cette attaque), et le joueur réapparaît derrière l'ennemi qui
## l'a frappé (ex. la Substitution de l'arme de jet).
@export var statut_substitution: Statut
## Posé sur le joueur quand la substitution a lieu (ex. « Invisible »).
@export var statut_apres_substitution: Statut
## PV rendus au joueur quand la substitution a lieu (étape 274 : 10).
@export var soin_substitution: float = 0.0
## Un nuage de fumée (une scène EffetPonctuel), là où le joueur disparaît et là où il réapparaît.
@export var scene_fumee: PackedScene

@export_group("Projectile")
## Si renseigné, l'attaque tire ce projectile (une flèche...) au lieu de frapper au corps à corps.
@export var scene_projectile: PackedScene
## Vitesse du projectile, en mètres par seconde.
@export var vitesse_projectile: float = 14.0
## Distance maximale parcourue par le projectile.
@export var portee_projectile: float = 14.0
## Si plus grand que 0 : le projectile explose à l'impact et touche tout dans ce rayon (m).
@export var rayon_explosion: float = 0.0
## Nombre de projectiles lancés d'un coup (ex. 3 kunai).
@export var nombre_projectiles: int = 1
## Ouverture de l'éventail des projectiles, en degrés (0 = tous dans la même direction).
@export_range(0.0, 180.0) var ecart_projectiles: float = 0.0
## Si coché : le projectile traverse les cibles (il touche chacune une fois) au lieu de s'arrêter.
@export var perforant: bool = false
## Projectiles en plus qui tournent autour du premier (ex. Boule de feu niv. 2 : 2).
@export var projectiles_en_orbite: int = 0
## Distance (m) et vitesse (degrés par seconde) de leur ronde.
@export var rayon_orbite: float = 1.1
@export var vitesse_orbite: float = 300.0
## À l'impact, le projectile se divise en ce nombre d'éclats, qui partent en éventail vers l'avant
## (ex. Boule de feu niv. 3 : 3). Les éclats utilisent « Attaque Eclats » (sans éclats : ils ne
## se divisent pas à leur tour).
@export var eclats_a_l_impact: int = 0
@export var attaque_eclats: Attaque
@export_range(0.0, 360.0) var ecart_eclats: float = 120.0
## Une zone laissée au sol à l'impact (ex. une zone de feu), avec l'élément de l'attaque.
@export var scene_zone_impact: PackedScene

@export_group("Objet posé")
## Si renseigné, l'attaque pose cet objet aux pieds du lanceur (un piège...) au lieu de frapper.
@export var scene_posee: PackedScene

@export_group("Apparence")
## Couleur de la zone affichée quand le coup part.
@export var couleur: Color = Color(1, 1, 1)
## Sens du coup d'épée : de gauche à droite, ou l'inverse.
@export var balayage_inverse: bool = false
## Force de la micro-pause et du tremblement quand ce coup touche (1 = normale ; 0,6 = plus
## douce, ex. l'Éclair depuis l'étape 174). Voir Ressenti.quand_coup_porte().
@export var facteur_ressenti: float = 1.0
## Le geste du personnage qui lance ce coup (son animation). Automatique = choisi selon la zone :
## tour complet = tournoiement, projectile = lancer, zone étroite = estoc, large = balayage.
@export var geste: Geste = Geste.AUTOMATIQUE
## L'animation du héros propre à ce coup (étape 417, ex. « Taijutsu_Uppercut » : faite par l'atelier
## 3D, voir DescriptionModele.animations_en_plus). Jouée si son modèle l'a ; sinon, celle du geste.
## Le coup doit y porter au « moment du coup » de la fiche (40 % de l'animation).
@export var animation: String = ""
## Pendant qu'on CHARGE cette attaque chargée (étape 431, le Tourbillon de l'épée : animations de
## l'atelier 3D) : l'animation de la charge (calée pour finir quand la charge est pleine), puis
## celle de la charge tenue, en boucle, tant que le bouton reste appuyé (GesteCharge).
@export var animation_charge: String = ""
@export var animation_charge_tenue: String = ""

@export_group("Technique (Taijutsu)")
## Rafale (étape 418, attaque chargée) : part dès qu'elle est chargée, puis sa phase active
## recommence tant que le bouton reste appuyé. Le héros reste planté (le joystick le tourne).
@export var repetee_tant_que_tenue: bool = false
## Le COUP FINAL d'une Rafale (étape 429) : lancé quand elle s'arrête (bouton relâché).
## Vide = aucun.
## (Les cartes qui renforcent l'attaque chargée le renforcent aussi : Arme.attaques_de_la_partie.)
@export var attaque_finale: Attaque
## Ce que le coup fait en plus de ses réglages (étape 417) : une scène dont la racine hérite de
## TechniqueCoup (saisir un ennemi, bondir, poser une marque...). Créée quand le coup part, posée
## sur le héros, retirée quand il finit.
@export var scene_technique: PackedScene

# Cumuls en plus pour un élément précis : { Element -> nombre }. Rempli pendant la partie
# par les niveaux du combo (ex. Combo d'eau 2 : { eau -> 1 } sur le dernier coup).
var cumuls_par_element: Dictionary = {}
# Le fichier de l'attaque d'origine, pour une copie (qui n'a pas de fichier à elle) : en coop,
# le serveur envoie ce chemin pour la copie plus rapide d'un boss en colère (étape 426).
var chemin_original: String = ""


# Les étiquettes de ce coup (« À terre », « Brise »...), dans l'ordre de NOMS_EFFETS.
func noms_des_effets() -> PackedStringArray:
	var noms := PackedStringArray()
	for i in NOMS_EFFETS.size():
		if a_l_effet(1 << i):
			noms.append(NOMS_EFFETS[i])
	return noms


# Vrai si le coup porte cette étiquette (ex. Attaque.EFFET_PROJETTE).
func a_l_effet(effet: int) -> bool:
	return effets & effet != 0


# Le geste à jouer : celui choisi dans l'Inspecteur, sinon deviné d'après la zone touchée.
func geste_reel() -> Geste:
	if geste != Geste.AUTOMATIQUE:
		return geste
	if angle >= 300.0:
		return Geste.TOURNOIEMENT
	if scene_projectile != null or scene_posee != null:
		return Geste.LANCER
	if angle <= 45.0:
		return Geste.ESTOC
	if angle >= 130.0:
		return Geste.BALAYAGE
	return Geste.TAILLE


# Une copie indépendante de cette attaque (on peut la modifier sans toucher à l'original).
func copier() -> Attaque:
	var copie := duplicate() as Attaque
	copie.elements = elements.duplicate()
	copie.statuts_lanceur = statuts_lanceur.duplicate()
	copie.cumuls_par_element = cumuls_par_element.duplicate()
	copie.chemin_original = resource_path if not resource_path.is_empty() else chemin_original
	if attaque_finale != null:
		copie.attaque_finale = attaque_finale.copier()
	return copie


# La couleur à afficher : celle du dernier élément ajouté, sinon la couleur de base.
func couleur_affichee() -> Color:
	if elements.is_empty():
		return couleur
	var dernier: Element = elements.back()
	return dernier.couleur


# Vrai si l'attaque frappe au corps à corps (pas de projectile, rien de posé au sol).
func est_au_corps_a_corps() -> bool:
	return scene_projectile == null and scene_posee == null


# L'énergie que coûte ce coup du héros : ses dégâts de base (les cartes et les objets qui les
# augmentent ne le rendent pas plus fatigant), sauf si on a choisi un autre nombre.
func energie() -> float:
	if cout_energie >= 0.0:
		return cout_energie
	var fois := maxi(nombre_frappes, 1)
	if scene_projectile != null:
		fois *= maxi(nombre_projectiles, 1)
	return degats * fois


# Les directions des projectiles, en éventail autour de « direction » (vu de dessus).
# Ex. 3 projectiles avec un écart de 20° : -10°, 0° et +10°.
func directions_projectiles(direction: Vector3) -> Array[Vector3]:
	var resultat: Array[Vector3] = []
	var devant := Vector3(direction.x, 0.0, direction.z).normalized()
	var nombre := maxi(nombre_projectiles, 1)
	for i in nombre:
		var angle_degres := 0.0
		if nombre > 1:
			# De -écart/2 à +écart/2, à intervalles réguliers.
			var part := float(i) / float(nombre - 1)
			angle_degres = lerpf(-ecart_projectiles / 2.0, ecart_projectiles / 2.0, part)
		# rotated() : tourne la direction autour de l'axe vertical (Y).
		resultat.append(devant.rotated(Vector3.UP, deg_to_rad(angle_degres)))
	return resultat


# Longueur du couloir à annoncer au sol : la distance de la charge, ou celle du tir.
func longueur_couloir() -> float:
	if scene_projectile != null:
		return portee_projectile
	return maxf(avancee, 0.0)


# Le rayon de cette cible : celui d'un personnage normal, sauf si elle en a noté un plus grand.
static func rayon_de(cible: Node) -> float:
	return float(cible.get_meta(META_RAYON, RAYON_CIBLE))


# Renvoie la liste des cibles (nœuds du groupe « groupe ») qui se trouvent
# dans la zone de l'attaque, devant « lanceur » dans la direction donnée.
# Détruit les projectiles qui visent « groupe_vise » (ex. « joueur » : ceux des ennemis)
# et qui sont dans la zone de l'attaque. Renvoie le nombre de projectiles détruits.
# « echelle » : la zone est agrandie d'autant (ex. 2 pendant la Surcharge du joueur).
func annuler_projectiles(lanceur: Node3D, direction: Vector3, groupe_vise: StringName,
		echelle := 1.0) -> int:
	# Coop : les vrais tirs ennemis sont sur le serveur : on lui envoie la zone (voir Reseau).
	if lanceur is Joueur and groupe_vise == &"joueur":
		Reseau.partager_dissipation(lanceur.global_position, direction, self, echelle)
	var nombre := 0
	for noeud in trouver_cibles(lanceur, direction, Projectile.GROUPE, echelle):
		var projectile := noeud as Projectile
		if projectile != null and projectile.groupe_cibles == groupe_vise and not projectile.a_touche:
			projectile.dissiper(couleur_affichee())
			nombre += 1
	return nombre


# « echelle » : la zone est agrandie d'autant, en portée et en largeur (1 = normale ; 2 pendant
# la Surcharge du joueur, étape 209). L'angle de l'arc ne change pas.
func trouver_cibles(lanceur: Node3D, direction: Vector3, groupe: StringName,
		echelle := 1.0) -> Array[Node3D]:
	var resultat: Array[Node3D] = []
	var portee_zone := portee * echelle
	var largeur_zone := largeur_rectangle * echelle
	# On travaille « vu de dessus » : on ignore la hauteur (axe Y).
	var devant := Vector3(direction.x, 0.0, direction.z).normalized()
	# Le côté droit : perpendiculaire à « devant », à l'horizontale (pour le rectangle).
	var droite := devant.cross(Vector3.UP)
	for noeud in lanceur.get_tree().get_nodes_in_group(groupe):
		var cible := noeud as Node3D
		if cible == null or cible == lanceur:
			continue
		var vers_cible := cible.global_position - lanceur.global_position
		vers_cible.y = 0.0
		var rayon_cible := rayon_de(cible)
		if largeur_zone > 0.0:
			# Rectangle : assez devant (mais pas derrière), et pas trop sur le côté.
			var en_avant := vers_cible.dot(devant)
			var de_cote := absf(vers_cible.dot(droite))
			var dedans := en_avant >= -rayon_cible and en_avant <= portee_zone + rayon_cible
			var tout_pres := rayon_autour > 0.0 \
				and vers_cible.length() <= rayon_autour * echelle + rayon_cible
			if tout_pres or (dedans and de_cote <= largeur_zone / 2.0 + rayon_cible):
				resultat.append(cible)
			continue
		var distance := vers_cible.length()
		# Trop loin ?
		if distance > portee_zone + rayon_cible:
			continue
		# Collée à nous : touchée quel que soit l'angle.
		if distance < 0.01:
			resultat.append(cible)
			continue
		# Dans l'arc ? angle_to() donne l'angle (en radians) entre deux directions.
		var ecart := rad_to_deg(devant.angle_to(vers_cible / distance))
		if ecart <= angle / 2.0:
			resultat.append(cible)
	return resultat


# Fabrique le « coup » qu'on envoie à une cible touchée.
func creer_coup(lanceur: Node3D, direction: Vector3) -> Coup:
	var coup := Coup.new()
	coup.source = lanceur
	coup.attaque = self
	coup.degats = degats
	coup.recul = recul
	# Certains éléments (le vent) repoussent plus fort.
	for element in elements:
		coup.recul += element.recul_bonus
	coup.recul *= facteur_recul
	coup.poussee = poussee
	coup.distance_poussee = distance_poussee
	coup.poussee_au_sol = poussee_au_sol
	coup.projection = projection
	coup.imparable = imparable
	coup.direction = direction
	coup.elements = elements.duplicate()
	if cumuls_en_plus > 0:
		for element in elements:
			coup.cumuls_bonus[element] = cumuls_en_plus
	# Cumuls en plus pour un seul élément (ex. Combo d'eau 2 : le dernier coup pose 2 Mouillé).
	for cle: Variant in cumuls_par_element:
		var element := cle as Element
		if element in elements:
			var avant: int = coup.cumuls_bonus.get(element, 0)
			coup.cumuls_bonus[element] = avant + int(cumuls_par_element[element])
	return coup
