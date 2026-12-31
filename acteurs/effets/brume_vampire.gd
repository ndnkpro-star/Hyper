# brume_vampire.gd
# Le Vampire INTANGIBLE (atelier 3D, étape 638) : son corps devient une ombre violette qu'on voit à
# travers, sans contour ; seuls ses yeux rouges restent allumés. On VOIT que les coups passent.
# (Les copies transparentes sont préparées à son arrivée, puis échangées avec ses vrais matériaux :
# changer la transparence d'un matériau en plein combat ferait un à-coup sur téléphone.)
#   brume = BrumeVampire.new(modele_anime)
#   brume.cacher(il_est_intangible)      # à chaque image, ne fait rien si rien ne change
class_name BrumeVampire
extends CorpsTransparent

const OMBRE: Color = Color(0.62, 0.42, 0.85, 0.34)


func _init(modele: ModeleAnime) -> void:
	super(modele, true)
	for copie: BaseMaterial3D in copies.values():
		copie.albedo_color = OMBRE
