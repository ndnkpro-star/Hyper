# formes_veuve.gd
# Deux petites formes de la Veuve de minuit faites en code (étape 506) : ce que le modèle de
# l'atelier 3D n'a pas. Son corps, lui, vient du fichier CorpsVeuve.FICHIER (étape 516).
# Chaque forme n'est fabriquée qu'une fois.
class_name FormesVeuve
extends RefCounted

## Un rouage : combien de dents, et son épaisseur (m).
const DENTS: int = 6
const EPAISSEUR: float = 0.08

static var _formes: Dictionary = {}


## Une forme minuscule à cette hauteur : elle ne se voit pas, elle donne le milieu du corps.
static func repere(hauteur: float) -> ArrayMesh:
	if not _formes.has(&"repere"):
		var f := FormesDecor.new()
		f.boule(Vector3(0.0, hauteur, 0.0), Vector3.ONE * 0.4, Color.WHITE)
		_formes[&"repere"] = f.fermer(null)
	return _formes[&"repere"] as ArrayMesh


## Un petit rouage (ceux qui sautent quand son cadran explose).
static func petit_rouage(rayon: float) -> ArrayMesh:
	if not _formes.has(&"petit_rouage"):
		var f := FormesDecor.new()
		f.cone(Vector3.ZERO, rayon * 0.84, rayon * 0.84, EPAISSEUR, 14, Color.WHITE)
		for i in DENTS:
			var angle := TAU * i / DENTS
			var sens := Vector3(sin(angle), 0.0, cos(angle))
			f.boite(Transform3D(Basis(Vector3.UP, angle), sens * rayon * 0.88),
				Vector3(rayon * 0.3, EPAISSEUR, rayon * 0.3), Color.WHITE)
		f.cone(Vector3.UP * EPAISSEUR, rayon * 0.26, rayon * 0.2, 0.08, 8, Color.WHITE)
		_formes[&"petit_rouage"] = f.fermer(null)
	return _formes[&"petit_rouage"] as ArrayMesh
