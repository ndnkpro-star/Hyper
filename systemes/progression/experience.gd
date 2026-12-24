# experience.gd
# Un composant qui donne au joueur de l'expérience et des niveaux.
# Chaque ennemi vaincu rapporte de l'expérience ; quand la jauge est pleine,
# le joueur monte de niveau et le HUD lui propose de choisir un bonus.
# Courbe (étape 232, demande du 07/12/2026) : comme avant jusqu'au niveau 13 (20, 40, 60...),
# puis chaque niveau demande 10 % de plus qu'avec l'ancienne courbe, en s'ajoutant
# (× 1,1, puis × 1,21...) : environ le niveau 30 à la fin du monde 5 (voir docs/DESIGN.md).
# Étape 299 (demande du 18/12/2026) : 19 % de plus par niveau au lieu de 10 %, pour finir une
# partie (fin du Volcan) vers le niveau 24 au lieu de 27 ; le début ne change pas (niveau 13).
# Étape 404 (demande du 19/12/2026) : les PREMIERS niveaux coûtent plus (+60 XP au niveau 1,
# un peu moins à chaque niveau, plus rien au niveau 13) : environ 2 niveaux de moins à la fin
# du monde 1 (≈ 7,5 au lieu de 9,5), et la fin de partie ne bouge presque pas (≈ 23,6).
# Étape 517 (demande du 24/12/2026) : l'expérience des ennemis vaincus est mise de côté
# (« reserve ») pendant le combat, et donnée d'un coup à la fin de la salle : plus de carte à
# choisir au milieu d'un combat.
class_name Experience
extends Node

signal experience_changee(actuelle: float, necessaire: float, niveau: int)
signal niveau_gagne(niveau: int)

## La couleur du « +120 XP » écrit au-dessus du héros à la fin d'une salle.
const COULEUR: Color = Color(0.72, 0.9, 1.0)

## Expérience nécessaire pour passer du niveau 1 au niveau 2.
@export var experience_base: float = 20.0
## Expérience demandée en plus à chaque nouveau niveau (20, puis 40, puis 60...).
@export var experience_par_niveau: float = 20.0
## À partir de ce niveau, chaque niveau devient plus long que l'ancienne courbe...
@export var niveau_debut_croissance: int = 13
## ... de cette part en plus, qui se cumule à chaque niveau (0,19 : × 1,19, puis × 1,42...).
@export var croissance_par_niveau: float = 0.19
## Expérience demandée EN PLUS pour passer du niveau 1 au niveau 2 ; ce supplément diminue à
## chaque niveau et disparaît au niveau « Niveau Debut Croissance » (60 : +60, +55, +50... +5).
@export var experience_en_plus_au_debut: float = 60.0
## Points de vie maximum gagnés à chaque nouveau niveau (rendus tout de suite).
@export var vie_par_niveau: float = 5.0

var niveau: int = 1
var actuelle: float = 0.0
## L'expérience gagnée dans le combat en cours, pas encore donnée.
var reserve: float = 0.0


# L'expérience à atteindre pour passer au niveau suivant.
func necessaire() -> float:
	return necessaire_au_niveau(niveau)


# L'expérience à atteindre pour passer d'un niveau donné au suivant (ex. niveau 1 : 20 + 60 = 80 ;
# niveau 7 : 140 + 30 = 170 ; niveau 13 : 260 ; niveau 14 : 280 × 1,19 = 333 ;
# niveau 19 : 380 × 1,19^6 = 1079 ; niveau 23 : 460 × 1,19^10 = 2620).
func necessaire_au_niveau(un_niveau: int) -> float:
	var de_base := experience_base + experience_par_niveau * (un_niveau - 1)
	# Le supplément du début : entier au niveau 1, puis de moins en moins, 0 au niveau 13.
	if un_niveau < niveau_debut_croissance and niveau_debut_croissance > 1:
		var reste := 1.0 - float(un_niveau - 1) / float(niveau_debut_croissance - 1)
		de_base += experience_en_plus_au_debut * reste
	# pow(a, b) = a multiplié b fois par lui-même (pow(1.1, 2) = 1,21).
	var niveaux_en_plus := maxi(un_niveau - niveau_debut_croissance, 0)
	return de_base * pow(1.0 + croissance_par_niveau, niveaux_en_plus)


# L'expérience d'un ennemi vaincu : gardée jusqu'à la fin du combat (tout de suite dans la salle
# d'essai, où une salle ne se termine jamais).
func gagner_au_combat(montant: float) -> void:
	reserve += montant
	if not _combat_en_cours():
		_donner_la_reserve()


func _physics_process(_delta: float) -> void:
	if reserve > 0.0 and not _combat_en_cours():
		_donner_la_reserve()


# Un combat est en cours tant que la salle n'est pas finie ; et, une fois finie, tant qu'il reste
# un ennemi (M le Maudit, les mini-boss du Parieur).
func _combat_en_cours() -> bool:
	var salle := get_tree().get_first_node_in_group(Salle.GROUPE) as Salle
	if salle == null or salle.type == null:
		return false
	return not salle.est_terminee or not get_tree().get_nodes_in_group(&"ennemis").is_empty()


func _donner_la_reserve() -> void:
	var montant := reserve
	reserve = 0.0
	var joueur := get_parent() as Joueur
	if joueur != null and joueur.is_inside_tree() and Jeu.en_partie:
		ChiffreDegats.afficher_texte(joueur, "+%d XP" % maxi(roundi(montant), 1), COULEUR)
	gagner(montant)


func gagner(montant: float) -> void:
	actuelle += montant
	# « while » : tant que la jauge est pleine, on monte de niveau
	# (un gros gain peut faire passer plusieurs niveaux d'un coup).
	while actuelle >= necessaire():
		actuelle -= necessaire()
		niveau += 1
		_gagner_la_vie_du_niveau()
		niveau_gagne.emit(niveau)
	experience_changee.emit(actuelle, necessaire(), niveau)


# Chaque niveau rend le joueur plus solide (demande du 08/12/2026) : + vie_par_niveau PV
# maximum, et autant de PV rendus (pas rendus sous l'anti-soin de M le Maudit).
func _gagner_la_vie_du_niveau() -> void:
	var joueur := get_parent() as Joueur
	if joueur == null or vie_par_niveau <= 0.0:
		return
	var vie := joueur.points_de_vie
	vie.maximum += vie_par_niveau
	if joueur.soigner(vie_par_niveau) <= 0.0:
		# Pas de soin : on prévient quand même la plaque que le maximum a changé.
		vie.points_changes.emit(vie.actuels, vie.maximum)
