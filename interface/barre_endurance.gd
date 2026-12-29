class_name BarreEndurance
extends Control
## La barre d'ÉNERGIE du héros (étape 594, demande du 28/12/2026), fine, juste sous sa barre de vie
## dans la plaque (PlaqueJoueur la crée). Elle se vide à chaque roulade et à chaque coup de l'arme
## (pas pour un sort). Étape 604 : la part dépensée reste en JAUNE un court instant, puis descend,
## comme la vie perdue (coup après coup, le jaune s'allonge : on voit ce que tout l'assaut a coûté).
## En léthargie, elle devient violette, bat doucement et porte le mot « Léthargie » jusqu'à ce
## qu'elle soit pleine. Un essai refusé la fait clignoter.
## Le style « Verre » : voir StyleVerre. Les règles : Endurance (acteurs/joueur/endurance.gd).

const HAUTEUR: float = 6.0
## L'écart sous la barre de vie.
const ECART: float = 5.0
const TAILLE_MOT: int = 14
## La trace de l'énergie dépensée : elle attend, puis descend à cette vitesse (part par seconde).
## Mêmes temps que la vie perdue (PlaqueJoueur).
const COULEUR_TRAINEE: Color = Color(1.0, 0.82, 0.16, 0.95)
const ATTENTE_TRAINEE: float = 0.35
const VITESSE_TRAINEE: float = 0.7
const DUREE_REFUS: float = 0.45

var endurance: Endurance = null
var cadre: Rect2 = Rect2()

var _part: float = 1.0
var _trainee: float = 1.0
var _attente: float = 0.0
## La part d'énergie à l'image d'avant : si elle a baissé, on vient d'en dépenser.
var _avant: float = 1.0
var _refus_vus: int = 0
var _refus: float = 0.0
var _temps: float = 0.0
var _dernier_instant: float = 0.0


## Se place sous la barre de vie (« cadre_vie », dans la plaque) et suit cette endurance.
static func creer(parent: Control, une_endurance: Endurance, cadre_vie: Rect2) -> BarreEndurance:
	var barre := BarreEndurance.new()
	barre.endurance = une_endurance
	barre.cadre = Rect2(cadre_vie.position.x, cadre_vie.end.y + ECART, cadre_vie.size.x, HAUTEUR)
	# (Cachée comme le reste du HUD derrière la nuit d'un écran de choix.)
	barre.add_to_group(FondNuit.GROUPE_CACHES)
	parent.add_child(barre)
	return barre


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dernier_instant = Time.get_ticks_msec() / 1000.0


# En temps réel : le jeu peut être ralenti (Ressenti).
func _process(_delta: float) -> void:
	var maintenant := Time.get_ticks_msec() / 1000.0
	var dt := clampf(maintenant - _dernier_instant, 0.0, 0.1)
	_dernier_instant = maintenant
	_temps += dt
	if not is_instance_valid(endurance):
		return
	var cible := endurance.part()
	if cible < _avant - 0.001:
		_attente = ATTENTE_TRAINEE
	_avant = cible
	_part = lerpf(_part, cible, minf(dt * 16.0, 1.0))
	_attente = maxf(_attente - dt, 0.0)
	if _attente <= 0.0:
		_trainee = move_toward(_trainee, _part, dt * VITESSE_TRAINEE)
	_trainee = maxf(_trainee, _part)
	if endurance.refus != _refus_vus:
		_refus_vus = endurance.refus
		_refus = 1.0
	_refus = maxf(_refus - dt / DUREE_REFUS, 0.0)
	queue_redraw()


func _draw() -> void:
	if not is_instance_valid(endurance):
		return
	var fatigue := endurance.lethargie
	var souffle := 0.5 + 0.5 * sin(_temps * 4.0) if fatigue else 0.0
	var bord := StyleVerre.LISERE.lerp(Endurance.COULEUR_LETHARGIE, souffle * 0.8)
	# Un essai refusé : le cadre s'allume et la barre a un petit sursaut.
	bord = bord.lerp(Color.WHITE, _refus * 0.8)
	var decalage := Vector2(sin(_temps * 70.0) * 3.0 * _refus, 0.0)
	var place := Rect2(cadre.position + decalage, cadre.size)
	StyleVerre.dessiner_creux(self, place, bord)
	if _trainee > _part + 0.003:
		StyleVerre.remplir_barre(self, place, _trainee, COULEUR_TRAINEE)
	var couleur := Endurance.COULEUR
	if fatigue:
		couleur = Endurance.COULEUR_LETHARGIE.darkened(0.25 - 0.2 * souffle)
	if _part > 0.004:
		StyleVerre.remplir_barre(self, place, _part, couleur)
	if fatigue:
		var base := Vector2(place.position.x, place.get_center().y + TAILLE_MOT * 0.36)
		StyleVerre.ecrire(self, get_theme_font(&"font", &"Titre"), base, "Léthargie", place.size.x,
			TAILLE_MOT, Color.WHITE.lerp(Endurance.COULEUR_LETHARGIE, 0.35 * souffle),
			HORIZONTAL_ALIGNMENT_CENTER)
