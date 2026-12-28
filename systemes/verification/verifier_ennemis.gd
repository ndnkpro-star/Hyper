# verifier_ennemis.gd
# Les ennemis de chaque salle (étape 606), vérifiés à chaque construction du jeu : lignes « VERIF
# ennemis » du journal. Dans les premières salles d'un monde, environ 60 % de ses sortes d'ennemis ;
# ensuite, toutes.
class_name VerifierEnnemis
extends RefCounted


# Ce que les réglages de chaque monde donnent : les sortes d'ennemis possibles, salle par salle.
static func tout(chemins: Array) -> void:
	for chemin: String in chemins:
		var monde := load(chemin) as Monde
		if monde == null:
			printerr("VERIF ennemis : monde illisible ", chemin)
			continue
		var debut := _sortes(monde, 1)
		var fin := _sortes(monde, monde.salle_de_tous_les_ennemis)
		var tard: Array[String] = []
		for nom in fin:
			if not nom in debut:
				tard.append(nom)
		printerr("VERIF ennemis, ", monde.nom, " : ", debut.size(), " sortes sur ", fin.size(), " (",
			roundi(100.0 * debut.size() / maxf(fin.size(), 1.0)), " %) avant la salle ",
			monde.salle_de_tous_les_ennemis, " : ", ", ".join(debut), " ; puis aussi : ",
			", ".join(tard), " ; PROBLÈME" if tard.size() != monde.ennemis_tardifs.size() else "")


static func _sortes(monde: Monde, numero: int) -> Array[String]:
	var types: Array[TypeSalle] = monde.types_au_choix.duplicate()
	types.append(monde.type_premiere_salle)
	var noms: Array[String] = []
	for type in types:
		if type.ennemis.is_empty():
			continue
		var salle := Salle.new()
		salle.type = type
		salle.ennemis_absents = monde.ennemis_absents(numero)
		for scene in salle.ennemis_possibles():
			var nom := scene.resource_path.get_file().get_basename()
			if not nom in noms:
				noms.append(nom)
		salle.free()
	return noms


# Dans une vraie salle : qui est là, et y a-t-il quelqu'un qui ne devrait pas encore venir ?
static func noter(partie: Node) -> void:
	var salle := partie.get("salle_actuelle") as Salle
	var presents: Array[String] = []
	var en_trop: Array[String] = []
	var absents: Array[String] = []
	for scene in salle.ennemis_absents:
		absents.append(scene.resource_path)
	for noeud in partie.get_tree().get_nodes_in_group(&"ennemis"):
		var chemin := noeud.scene_file_path
		presents.append(chemin.get_file().get_basename())
		if chemin in absents:
			en_trop.append(chemin.get_file().get_basename())
	printerr("VERIF ennemis présents, salle ", partie.get("numero_salle"), " : ", ", ".join(presents),
		" ; en trop : ", en_trop)
