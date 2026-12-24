# augure.gd
# L'AUGURE, le Fou blanc de l'Échiquier (étape 512) : un prêtre qui flotte, sa mitre fendue
# luit. Il reste loin du héros.
# - LA CROIX : une croix de lumière en diagonale se dessine sous le héros, puis explose.
# - LES OISEAUX : trois oiseaux de lumière suivent le héros.
# - IL RELÈVE UN PION BLANC tombé (2 s de canalisation, un coup l'interrompt), une fois par pion.
class_name Augure
extends PieceEchecs

@export_group("Distances")
@export var distance_min: float = 5.5
@export var distance_max: float = 11.0
@export_group("Attaques")
## La croix (« attaque » de l'ennemi) : la longueur de ses branches, et le temps avant l'éclat.
@export var longueur_croix: float = 4.2
@export var delai_croix: float = 1.0
@export var recharge_croix: float = 4.5
## Les oiseaux de lumière.
@export var attaque_oiseaux: Attaque
@export var recharge_oiseaux: float = 6.0
## Relever un pion : une Attaque sans dégâts, sa préparation est la canalisation.
@export var attaque_relever: Attaque
@export var recharge_relever: float = 9.0
@export_group("")

var temps_avant_croix: float = 1.2
var temps_avant_oiseaux: float = 2.5
var temps_avant_relever: float = 2.0
var relevement := Relevement.new()


func _physics_process(delta: float) -> void:
	if miroir:
		super(delta)
		return
	temps_avant_croix = maxf(temps_avant_croix - delta, 0.0)
	temps_avant_oiseaux = maxf(temps_avant_oiseaux - delta, 0.0)
	temps_avant_relever = maxf(temps_avant_relever - delta, 0.0)
	super(delta)


func _poursuivre(delta: float) -> Vector3:
	if cible == null or Camp.attend(self):
		return super(delta)
	var vers := cible.global_position - global_position
	vers.y = 0.0
	var distance := vers.length()
	_tourner_vers_cible(delta)
	var choix := _choisir_attaque(distance)
	if choix != null:
		attaque_en_cours = choix
		_changer_etat(Etat.PREPARATION)
		return Vector3.ZERO
	if distance < distance_min:
		return _direction_de_fuite(cible.global_position) * vitesse
	if distance > distance_max or not _voit_la_cible():
		return direction_vers(cible.global_position, delta) * vitesse
	# À bonne distance, il glisse de côté, comme un fou : en diagonale.
	var cote := vers.normalized().rotated(Vector3.UP, deg_to_rad(100.0))
	return cote * vitesse * 0.35 if _place_devant(cote) else Vector3.ZERO


func _place_devant(sens: Vector3) -> bool:
	var essai := global_position + sens * 1.2
	var sol := _au_sol_le_plus_proche(essai)
	return Vector2(sol.x - essai.x, sol.z - essai.z).length() < 0.2


func _choisir_attaque(distance: float) -> Attaque:
	if attaque_relever != null and temps_avant_relever <= 0.0:
		var tombe := PionTombe.le_plus_proche(self, camp, Relevement.PORTEE)
		if tombe != null:
			relevement.commencer(self, tombe, LumiereAuSol.COULEUR)
			return attaque_relever
	if distance > distance_max + 3.0:
		return null
	if attaque_oiseaux != null and temps_avant_oiseaux <= 0.0 and _voit_la_cible():
		return attaque_oiseaux
	if attaque != null and temps_avant_croix <= 0.0:
		return attaque
	return null


func _debut_attaque_active() -> void:
	if attaque_en_cours == attaque_relever:
		temps_avant_relever = recharge_relever
		relevement.finir()
	elif attaque_en_cours == attaque_oiseaux:
		temps_avant_oiseaux = recharge_oiseaux
		_lancer_les_oiseaux()
	else:
		temps_avant_croix = recharge_croix
		_poser_la_croix()


func _toucher_les_cibles() -> void:
	pass


func _poser_la_croix() -> void:
	if cible == null:
		return
	var croix := LumiereAuSol.new()
	croix.attaque = attaque
	croix.source = self
	croix.en_croix = true
	croix.rayon = longueur_croix
	croix.delai = delai_croix
	croix.position = (get_parent() as Node3D).to_local(cible.global_position)
	get_parent().add_child(croix)


func _lancer_les_oiseaux() -> void:
	for sens in attaque_oiseaux.directions_projectiles(direction_regard()):
		var oiseau := attaque_oiseaux.scene_projectile.instantiate() as Projectile
		oiseau.attaque = attaque_oiseaux
		oiseau.source = self
		oiseau.direction = sens
		oiseau.position = (get_parent() as Node3D).to_local(
			global_position + Vector3.UP * 1.25 + sens * 0.9)
		get_parent().add_child(oiseau)
		oiseau.reset_physics_interpolation()


# Interrompu (ou vaincu) pendant qu'il relevait un pion : ses cercles s'effacent.
func _changer_etat(nouvel_etat: Etat) -> void:
	if etat == Etat.PREPARATION and nouvel_etat != Etat.ACTIVE \
			and attaque_en_cours == attaque_relever:
		temps_avant_relever = recharge_relever * 0.5
		relevement.arreter()
	super(nouvel_etat)


# Il tend les bras jusqu'au bout de la canalisation (son animation tourne en boucle).
func _animer_modele(teinte: Color) -> void:
	super(teinte)
	if etat == Etat.PREPARATION and attaque_en_cours == attaque_relever:
		modele_anime.jouer_en_boucle(attaque_relever.animation, 2.0, 0.2)
