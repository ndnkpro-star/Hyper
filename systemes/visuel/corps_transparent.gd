# corps_transparent.gd
# Un très grand ennemi qui passe entre la caméra et le héros (les Deux Mains, étape 526) devient
# transparent tant qu'il le cache : on ne perd jamais son personnage de vue. On garde ses vrais
# matériaux, et on pose à leur place des copies transparentes, sans contour.
#   corps = CorpsTransparent.new(modele_anime)
#   corps.cacher(il_cache_le_heros)      # à chaque image, ne fait rien si rien ne change
class_name CorpsTransparent
extends RefCounted

const OPACITE: float = 0.4

var transparent: bool = false
var formes: Array[MeshInstance3D] = []
# Pour chaque vrai matériau, sa copie transparente.
var copies: Dictionary = {}


func _init(modele: ModeleAnime) -> void:
	formes = modele.formes
	for materiau in modele.materiaux:
		var copie := materiau.duplicate() as BaseMaterial3D
		copie.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		copie.next_pass = null
		copie.albedo_color.a = OPACITE
		# (Dessinée une fois au chargement : pas d'à-coup la première fois, étape 210.)
		GardeMateriaux.garder(copie)
		copies[materiau] = copie


func cacher(oui: bool) -> void:
	if oui == transparent:
		return
	transparent = oui
	for vrai: BaseMaterial3D in copies:
		var copie := copies[vrai] as BaseMaterial3D
		# (Il a pu changer de couleur : un boss en colère brille.)
		copie.emission_enabled = vrai.emission_enabled
		copie.emission = vrai.emission
		copie.emission_energy_multiplier = vrai.emission_energy_multiplier
		_echanger(vrai if oui else copie, copie if oui else vrai)


func _echanger(avant: BaseMaterial3D, apres: BaseMaterial3D) -> void:
	for forme in formes:
		if not is_instance_valid(forme):
			continue
		for index in forme.get_surface_override_material_count():
			if forme.get_surface_override_material(index) == avant:
				forme.set_surface_override_material(index, apres)
