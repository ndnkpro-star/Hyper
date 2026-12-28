# frappe_piece.gd
# Une frappe des DEUX MAINS (l'Échiquier, étape 526), annoncée au sol comme toutes les autres
# (FrappeAuSol), mais de trois formes :
# - un CERCLE (le pouce baissé, le Pion et la Dame qu'elles abattent) ;
# - une CROIX qui traverse toute la salle : droite pour la Tour, en diagonale pour le Fou (on
#   tourne alors le nœud d'un huitième de tour), comme ces pièces se déplacent aux échecs ;
# - un COULOIR devant la main (la pichenette) : il part du nœud, vers son avant (-Z).
# C'est la main qui décide quand elle frappe (frapper()) : le compte à rebours ne fait que remplir
# la zone. Elle la déplace tant qu'elle vise, et l'annule si on l'arrête.
class_name FrappePiece
extends FrappeAuSol

enum Zone { CERCLE, CROIX, COULOIR }

const SCENE_CHUTE: PackedScene = preload("res://acteurs/effets/sorts/impact_chute.tscn")
const COULEUR := Color(1.0, 0.27, 0.16)

var zone: Zone = Zone.CERCLE
## La largeur (m) d'une branche de la croix, ou du couloir (« rayon » est leur longueur).
var largeur: float = 2.3
## La taille de la poussière et des fissures de l'impact.
var taille_impact: float = 2.6


## Une zone de cette forme, posée sur le sol de « lieu ». Elle frappe au bout de « delai » s.
static func poser(lieu: Node, par: Ennemi, son_attaque: Attaque, forme: Zone, point: Vector3,
		angle: float, taille: float, temps_annonce: float) -> FrappePiece:
	var frappe := FrappePiece.new()
	frappe.source = par
	frappe.attaque = son_attaque
	frappe.zone = forme
	frappe.rayon = taille
	frappe.delai = temps_annonce
	frappe.top_level = true
	frappe.position = Vector3(point.x, 0.0, point.z)
	frappe.rotation.y = angle
	lieu.add_child(frappe)
	return frappe


func _init() -> void:
	couleur = COULEUR
	scene_impact = null
	duree_effacement = 0.45


func _physics_process(delta: float) -> void:
	# Elle attend la main : pleine, mais elle ne frappe pas toute seule.
	if not a_frappe:
		temps = minf(temps, delai - delta - 0.01)
	super(delta)


## Maintenant !
func frapper() -> void:
	if not a_frappe:
		temps = delai
		_frapper()


## Elle ne frappera pas (la main a été arrêtée).
func annuler() -> void:
	if not a_frappe:
		queue_free()


func _creer_disque(hauteur: float, materiau: Material) -> MeshInstance3D:
	var pose := super(hauteur, materiau)
	# Un peu plus haut que les dalles du damier et que le dessin du plateau penché.
	pose.position.y = hauteur + 0.03
	if zone == Zone.CROIX:
		(materiau as MateriauZone).croix(largeur, rayon)
		pose.mesh = _forme_de_croix()
	elif zone == Zone.COULOIR:
		(materiau as MateriauZone).rectangle(largeur, rayon)
		pose.mesh = _forme_de_couloir()
	return pose


# Un cercle se remplit depuis son centre, un couloir depuis la main ; la croix, elle, s'allume.
func _pendant_l_annonce(ecoule: float) -> void:
	var part := clampf(ecoule / maxf(delai, 0.01), 0.0, 1.0)
	if zone == Zone.COULOIR:
		remplissage.scale = Vector3(1.0, 1.0, part)
	elif zone == Zone.CROIX:
		remplissage.scale = Vector3.ONE
		materiau_remplissage.albedo_color.a *= part * part


func _frapper() -> void:
	super()
	remplissage.scale = Vector3.ONE
	EffetPonctuel.creer(SCENE_CHUTE, get_parent(), global_position, taille_impact,
		ImpactChute.couleur_du_sol(self))


# (La croix et le couloir ne grandissent pas en s'effaçant : ils mentiraient sur leur taille.)
func _pendant_l_effacement(_fin: float) -> void:
	if zone != Zone.CERCLE:
		remplissage.scale = Vector3.ONE


func _peut_toucher(cible: Node3D, marge: float = MARGE_CORPS) -> bool:
	if not super(cible, marge):
		return false
	if zone == Zone.CERCLE:
		return true
	var ici := to_local(cible.global_position)
	var demi := largeur / 2.0 + marge
	if zone == Zone.COULOIR:
		return absf(ici.x) <= demi and ici.z <= marge
	return minf(absf(ici.x), absf(ici.z)) <= demi


# Le recul du couloir part tout droit ; les autres repoussent depuis leur centre.
func _sens_vers(cible: Node3D) -> Vector3:
	return -global_basis.z if zone == Zone.COULOIR else super(cible)


# Quatre branches qui s'arrêtent aux murs de la salle, et leur carrefour.
func _forme_de_croix() -> Mesh:
	var sol := Salle.limites_du_sol(self, 0.0)
	var outil := SurfaceTool.new()
	var boite := BoxMesh.new()
	boite.size = Vector3(largeur, 0.01, largeur)
	outil.append_from(boite, 0, Transform3D.IDENTITY)
	for i in 4:
		var sens := Basis(Vector3.UP, TAU * i / 4.0)
		var bout := _jusqu_au_mur(sol, global_basis * sens * Vector3.BACK)
		if bout <= largeur / 2.0 + 0.1:
			continue
		boite.size = Vector3(largeur, 0.01, bout - largeur / 2.0)
		var place := sens * Vector3(0.0, 0.0, (bout + largeur / 2.0) / 2.0)
		outil.append_from(boite, 0, Transform3D(sens, place))
	return outil.commit()


# La longueur (m) d'une branche dans ce sens, sans sortir du sol.
func _jusqu_au_mur(sol: Rect2, sens: Vector3) -> float:
	if not sol.has_area():
		return rayon
	var longueur := rayon
	if absf(sens.x) > 0.01:
		var bord_x := sol.end.x if sens.x > 0.0 else sol.position.x
		longueur = minf(longueur, (bord_x - global_position.x) / sens.x)
	if absf(sens.z) > 0.01:
		var bord_z := sol.end.y if sens.z > 0.0 else sol.position.y
		longueur = minf(longueur, (bord_z - global_position.z) / sens.z)
	return maxf(longueur, 0.0)


func _forme_de_couloir() -> Mesh:
	var boite := BoxMesh.new()
	boite.size = Vector3(largeur, 0.01, rayon)
	var outil := SurfaceTool.new()
	outil.append_from(boite, 0, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -rayon / 2.0)))
	return outil.commit()
