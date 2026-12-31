# soin_de_barre.gd
# LE SOIN sur la barre de vie (atelier 3D, étape 637, idée « la source ») : la part gagnée s'allume
# d'un coup en vert, avec un halo, puis le rouge la remplit ; « +43 » s'écrit à côté des points, et
# de petites croix s'envolent du bout de la barre. Un petit soin : un bout vert et une seule croix.
# Utilisé par PlaqueJoueur, en temps réel comme le reste de l'interface.
class_name SoinDeBarre
extends RefCounted

const VERT := Color(0.45, 1.0, 0.5)
const VERT_FONCE := Color(0.05, 0.36, 0.18)
const PALE := Color(0.88, 1.0, 0.86)
## Le rouge attend, puis remplit la part gagnée en ce temps (s) ; le « +43 » reste jusqu'à FIN.
const ATTENTE: float = 0.28
const REMPLIT: float = 0.45
const FIN: float = 1.25
const VIE_CROIX: float = 0.8
## Les six croix d'un gros soin : place dans la part gagnée, taille et montée (pixels).
const CROIX_GROS: Array[Vector3] = [
	Vector3(0.35, 4.8, 24.0), Vector3(0.85, 6.0, 32.0), Vector3(0.1, 4.2, 20.0),
	Vector3(0.6, 5.2, 27.0), Vector3(1.0, 4.6, 22.0), Vector3(0.45, 5.6, 34.0),
]

var temps: float = 99.0
var points: float = 0.0
var gros: bool = false
# La part de vie à remplir, au moment du soin.
var ecart: float = 0.0
var croix: Array[Dictionary] = []


## La vie vient de monter : « dessinee » est la part encore montrée en rouge.
func noter(dessinee: float, apres: float, gagnes: float, maximum: float) -> void:
	# Des soins qui se suivent de près s'ajoutent : un seul nombre.
	points = gagnes + (points if temps < 0.5 else 0.0)
	var etait_gros := gros and temps < FIN
	gros = points >= maximum * EffetSoin.PART_GROS or etait_gros
	ecart = maxf(apres - dessinee, 0.0)
	temps = 0.0
	if not gros and croix.is_empty():
		croix.append({"ne": 0.0, "part": 1.0, "taille": 4.4, "monte": 13.0})
	elif gros and not etait_gros:
		for i in CROIX_GROS.size():
			var c := CROIX_GROS[i]
			croix.append({"ne": -0.05 * i, "part": c.x, "taille": c.y, "monte": c.z})


## La part rouge à dessiner maintenant, elle qui suivait la vraie vie presque aussitôt.
func suivre(dessinee: float, cible: float, dt: float) -> float:
	temps += dt
	for c in croix:
		c["ne"] += dt
	croix = croix.filter(func(c: Dictionary) -> bool: return c["ne"] < VIE_CROIX)
	var attente := ATTENTE if gros else ATTENTE * 0.4
	if cible <= dessinee or temps > attente + REMPLIT:
		return lerpf(dessinee, cible, minf(dt * 14.0, 1.0))
	if temps < attente:
		return dessinee
	return move_toward(dessinee, cible, dt * maxf(ecart, 0.02) / REMPLIT)


## Sous la vie rouge : le halo et la part gagnée.
func dessiner_la_part(toile: CanvasItem, cadre: Rect2, dessinee: float, cible: float) -> void:
	if temps > FIN or cible <= dessinee + 0.002:
		return
	var eclat := 1.0 - clampf(temps / (ATTENTE + REMPLIT), 0.0, 1.0)
	var gagnee := Rect2(cadre.position + Vector2(cadre.size.x * dessinee, 0.0),
		Vector2(cadre.size.x * (cible - dessinee), cadre.size.y))
	var halo := StyleBoxFlat.new()
	for grossi: float in ([6.0, 4.0, 2.0] if gros else [2.0]):
		halo.bg_color = Color(VERT, 0.20 * (0.35 + 0.65 * eclat))
		halo.set_corner_radius_all(ceili(cadre.size.y / 2.0 + grossi))
		toile.draw_style_box(halo, gagnee.grow(grossi))
	StyleVerre.remplir_barre(toile, cadre, cible, VERT.lerp(PALE, eclat * 0.45))


## Par-dessus : « +43 » après les points de vie, et les croix. « ici » : le bas gauche du nombre.
func dessiner_le_reste(
	toile: CanvasItem, cadre: Rect2, cible: float, police: Font, ici: Vector2, taille: int
) -> void:
	# (Les croix partent à droite du nombre : devant lui, on ne le lirait plus.)
	var bord := 0.0
	if gros and temps < FIN and points >= 1.0:
		var texte := "+%d" % roundi(points)
		bord = ici.x + police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x + 12.0
		var saut := 5.0 * maxf(1.0 - temps / 0.15, 0.0)
		StyleVerre.ecrire(toile, police, ici + Vector2(0.0, -saut), texte, -1.0, taille,
			Color(VERT.lerp(PALE, 0.35), 1.0 - smoothstep(FIN - 0.3, FIN, temps)))
	for c in croix:
		var x: float = c["ne"] / VIE_CROIX
		if x < 0.0:
			continue
		var bout := cadre.position.x + cadre.size.x * lerpf(maxf(cible - ecart, 0.0), cible, c["part"])
		if gros:
			bout = maxf(bout, bord + 62.0 * float(c["part"]))
		var haut := float(c["monte"]) * (1.0 - pow(1.0 - x, 2.0))
		var place := Vector2(bout, cadre.position.y + 2.0 - haut)
		var rayon: float = c["taille"] * minf(x / 0.15, 1.0)
		var force := 1.0 - smoothstep(0.55, 1.0, x)
		_croix(toile, place, rayon + 1.8, rayon * 0.36 + 1.8, Color(VERT_FONCE, force * 0.9))
		_croix(toile, place, rayon, rayon * 0.36, Color(PALE, force))


func _croix(toile: CanvasItem, place: Vector2, r: float, e: float, couleur: Color) -> void:
	# (Un seul contour, sans recouvrement : à moitié transparente, on verrait les deux barres.)
	var coins := PackedVector2Array([
		Vector2(-e, -r), Vector2(e, -r), Vector2(e, -e), Vector2(r, -e), Vector2(r, e), Vector2(e, e),
		Vector2(e, r), Vector2(-e, r), Vector2(-e, e), Vector2(-r, e), Vector2(-r, -e), Vector2(-e, -e),
	])
	for i in coins.size():
		coins[i] += place
	toile.draw_colored_polygon(coins, couleur)
