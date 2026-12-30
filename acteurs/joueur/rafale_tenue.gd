# rafale_tenue.gd
# La Rafale du Taijutsu TENUE longtemps (étape 626, demande du 30/12/2026). Tant que le héros
# enchaîne ses poings (attaque chargée, bouton gardé appuyé) et pendant le Poing final :
# - il est PLANTÉ : aucun ennemi ne le déplace (ni recul, ni poussée, ni blizzard, ni bousculade).
#   Il reste blessé par les coups : ce n'est pas un bouclier ;
# - chaque seconde tenue ajoute 20 % à ses dégâts (1 s : × 1,2 ; 2 s : × 1,4...), arrondis à
#   l'unité inférieure. Le Poing final en profite aussi. Seule son énergie l'arrête.
# Un nœud enfant du héros (Joueur.rafale). Le compte est en vraies secondes de jeu : la vitesse
# d'attaque donne plus de poings, pas plus de secondes.
class_name RafaleTenue
extends Node

## Les dégâts gagnés à chaque seconde tenue (0.2 = +20 %).
const GAIN_PAR_SECONDE: float = 0.2
const COULEUR := Color(1.0, 0.72, 0.3)

# Depuis combien de secondes la Rafale est tenue (0 : pas de Rafale en cours).
var tenue: float = 0.0


func _physics_process(delta: float) -> void:
	var joueur := get_parent() as Joueur
	var attaque := joueur.combat.attaque_en_cours
	if attaque == null:
		tenue = 0.0
	elif attaque.repetee_tant_que_tenue:
		var avant := int(tenue)
		tenue += delta
		if int(tenue) > avant:
			_annoncer(joueur)
	elif not _est_le_coup_final(joueur, attaque):
		tenue = 0.0


## Le héros est-il planté sur place ? (Pendant les poings et le Poing final.)
func est_plante() -> bool:
	var joueur := get_parent() as Joueur
	var attaque := joueur.combat.attaque_en_cours
	return attaque != null \
		and (attaque.repetee_tant_que_tenue or _est_le_coup_final(joueur, attaque))


## Ce coup de la Rafale est plus fort selon le temps tenu (après tous les bonus du héros).
func renforcer(coup: Coup) -> void:
	var secondes := int(tenue)
	if secondes > 0:
		coup.degats = floorf(coup.degats * (1.0 + GAIN_PAR_SECONDE * secondes))


func _est_le_coup_final(joueur: Joueur, attaque: Attaque) -> bool:
	var arme := joueur.combat.arme
	return arme != null and arme.attaque_chargee != null \
		and attaque == arme.attaque_chargee.attaque_finale


# Chaque seconde gagnée se voit : « +20 % », « +40 % »..., et le corps du héros rebondit.
func _annoncer(joueur: Joueur) -> void:
	var gain := roundi(int(tenue) * GAIN_PAR_SECONDE * 100.0)
	ChiffreDegats.afficher_texte(joueur, "+%d %%" % gain, COULEUR)
	joueur.elastique.rebondir(0.6)
