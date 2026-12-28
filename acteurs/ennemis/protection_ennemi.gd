# protection_ennemi.gd
# Cet ennemi est-il derrière un BOUCLIER en ce moment ? (étape 592, demande du 28/12/2026)
# RÈGLE : tant qu'il l'est, on ne peut ni le mettre à terre, ni le projeter, ni le mettre en l'air
# (ProjectionEnnemi.peut_projeter, par où passe tout ce qui déplace un ennemi). Son bouclier brisé,
# il redevient un ennemi comme un autre, y compris pour le coup qui vient de le briser.
# Tout nouvel ennemi protégé : une fonction « est_protege() », et il est compté ici.
class_name ProtectionEnnemi
extends RefCounted


static func est_protege(ennemi: Ennemi) -> bool:
	if not is_instance_valid(ennemi) or ennemi.etat == Ennemi.Etat.MORT:
		return false
	# Les anneaux de lumière donnés par le Planétaire : sur n'importe quel ennemi.
	if BouclierMagique.protege(ennemi):
		return true
	# La dalle du Porte-dalle, tant qu'il la tient (plantée devant lui, elle ne le couvre plus).
	if ennemi is PorteDalle:
		return (ennemi as PorteDalle).dalle == PorteDalle.Dalle.EN_MAIN
	# Le Pion : même sonné, son bouclier au bras le garde debout.
	if ennemi is PionGladiateur:
		return (ennemi as PionGladiateur).a_son_bouclier
	# Le Cœur en fusion du Roi des cendres.
	if ennemi is RoiDesCendres:
		return (ennemi as RoiDesCendres).bouclier_actif
	# Le Garde de cuivre, le Diable en boîte, la Veuve de minuit, Gambit, une main qui tient une pièce.
	return ennemi.has_method(&"est_protege") and bool(ennemi.call(&"est_protege"))
