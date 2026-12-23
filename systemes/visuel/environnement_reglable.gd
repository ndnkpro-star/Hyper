# environnement_reglable.gd
# L'environnement 3D d'un lieu (hub, partie, bac à sable), avec la luminosité et le contraste
# choisis par la personne qui joue (menu Pause > Options > Image, autoload Options).
# Étape 245 (demande du 08/12/2026).
# Les réglages du lieu sont gardés (ex. le contraste de l'ambiance d'un monde) : ceux du joueur
# s'y ajoutent (ils les multiplient). Quand la partie change d'environnement (nouveau monde),
# on le voit tout de suite et on règle le nouveau.
# Étape 487 : au coup final d'une salle, l'image passe en noir et blanc, puis sa couleur revient
# (Ressenti.noir_et_blanc). L'interface, elle, garde ses couleurs.
class_name EnvironnementReglable
extends WorldEnvironment

## Le noir et blanc du coup final est aussi plus contrasté (en plus, au plus fort).
const CONTRASTE_NOIR_ET_BLANC: float = 0.35
## ... et un peu plus sombre (part de luminosité en moins).
const OMBRE_NOIR_ET_BLANC: float = 0.14

# L'environnement qu'on a déjà réglé (une copie), et les valeurs du lieu avant notre réglage.
var environnement_regle: Environment = null
var ajustement_du_lieu: bool = false
var luminosite_du_lieu: float = 1.0
var contraste_du_lieu: float = 1.0
var saturation_du_lieu: float = 1.0
# Le noir et blanc du moment (0 = en couleurs).
var gris: float = 0.0


func _ready() -> void:
	# Même en pause (une montée de niveau au coup final), la couleur doit revenir.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Options.image_changee.connect(_appliquer)
	_suivre_l_environnement()


func _process(_delta: float) -> void:
	# La partie (ou l'ambiance du hub) remplace l'environnement : on règle le nouveau.
	var nouveau_gris := Ressenti.noir_et_blanc()
	if environment != environnement_regle:
		gris = nouveau_gris
		_suivre_l_environnement()
	elif not is_equal_approx(nouveau_gris, gris):
		gris = nouveau_gris
		_appliquer()


func _suivre_l_environnement() -> void:
	if environment == null:
		environnement_regle = null
		return
	# On règle une COPIE : l'environnement d'origine (celui de la scène ou du fichier du monde)
	# ne change pas, sinon il serait assombri encore une fois à chaque retour au hub.
	var copie := environment.duplicate() as Environment
	ajustement_du_lieu = copie.adjustment_enabled
	luminosite_du_lieu = copie.adjustment_brightness if ajustement_du_lieu else 1.0
	contraste_du_lieu = copie.adjustment_contrast if ajustement_du_lieu else 1.0
	saturation_du_lieu = copie.adjustment_saturation if ajustement_du_lieu else 1.0
	environnement_regle = copie
	environment = copie
	_appliquer()


# Les « réglages de couleurs » de Godot (Adjustments) : luminosité et contraste de toute
# l'image 3D. Ils marchent aussi dans la version web (rendu Compatibility).
func _appliquer() -> void:
	var reglage := environnement_regle
	if reglage == null:
		return
	var change := (
		not is_equal_approx(Options.luminosite, 1.0) or not is_equal_approx(Options.contraste, 1.0)
	)
	# Rien à changer et rien de réglé par le lieu : on laisse les réglages éteints (moins de calculs).
	reglage.adjustment_enabled = ajustement_du_lieu or change or gris > 0.0
	# (Un peu plus sombre en noir et blanc : un sol clair ne devient pas tout blanc.)
	reglage.adjustment_brightness = (
		luminosite_du_lieu * Options.luminosite * (1.0 - OMBRE_NOIR_ET_BLANC * gris)
	)
	reglage.adjustment_contrast = (
		contraste_du_lieu * Options.contraste * (1.0 + CONTRASTE_NOIR_ET_BLANC * gris)
	)
	reglage.adjustment_saturation = saturation_du_lieu * (1.0 - gris)
