# pieces_provisoires.gd
# Les versions PROVISOIRES, faites en code, des modèles commandés à l'atelier 3D
# (docs/MODELES_DECORS.md, étapes 448 à 451). Même nom, même taille et même repère que la commande :
# quand le vrai modèle arrive dans le kit du monde (DecorMonde.kit_atelier), il prend la place de
# celui-ci sans rien changer au code qui le pose.
# creer(nom) renvoie les parties de la pièce : nom de la partie (« » = la partie normale, « Glace »,
# « Lave »...) -> FormesDecor. Vide si le nom n'est pas connu.
class_name PiecesProvisoires
extends RefCounted


static func creer(nom: String) -> Dictionary:
	var parties := ProvisoiresRuines.creer(nom)
	if parties.is_empty():
		parties = ProvisoiresCrypte.creer(nom)
	if parties.is_empty():
		parties = ProvisoiresGlacier.creer(nom)
	if parties.is_empty():
		parties = ProvisoiresVolcan.creer(nom)
	if parties.is_empty():
		parties = ProvisoiresHorlogerie.creer(nom)
	if parties.is_empty():
		parties = ProvisoiresCirque.creer(nom)
	# Les grands repères de l'arrière-plan (étape 458).
	if parties.is_empty():
		parties = ReperesClairs.creer(nom)
	if parties.is_empty():
		parties = ReperesSombres.creer(nom)
	if parties.is_empty():
		parties = ReperesHorlogerie.creer(nom)
	if parties.is_empty():
		parties = ReperesCirque.creer(nom)
	return parties
