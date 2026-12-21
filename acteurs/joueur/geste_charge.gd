# geste_charge.gd
# Le geste du héros pendant qu'il CHARGE l'attaque chargée (étape 431) : le Tourbillon de l'épée a
# ses animations de charge, faites par l'atelier 3D (Attaque.animation_charge et
# animation_charge_tenue). Quand le bouton est tenu un peu (pas un simple appui du combo), la
# charge se joue, calée pour finir quand la charge est pleine ; ensuite la charge tenue tourne en
# boucle tant que le bouton reste appuyé. Au relâchement, l'animation du coup (Attaque.animation)
# part de la même pose. Gardé par le Joueur, appelé à chaque image par Joueur._animer_modele().
class_name GesteCharge
extends RefCounted

enum Phase { AUCUNE, CHARGE, TENUE }

## Le bouton doit être tenu au moins ce temps de charge avant que l'animation parte : un simple
## appui du combo ne la joue pas.
const DEBUT: float = 0.1
## La charge tenue est redemandée pour ce temps (s) à chaque image : elle s'arrête d'elle-même
## peu après le relâchement (si aucun coup ne la remplace).
const DUREE_TENUE: float = 0.25
## Coop : la charge tenue est renvoyée aux autres joueurs toutes les « ENVOI_TENUE » s, pour
## « ENVOI_TENUE » + 0,3 s.
const ENVOI_TENUE: float = 0.8

var phase: Phase = Phase.AUCUNE
var avant_envoi: float = 0.0


func suivre(joueur: Joueur, delta: float) -> void:
	var combat := joueur.combat
	var modele := joueur.modele_anime
	var chargee: Attaque = null
	if combat.arme != null:
		chargee = combat.arme.attaque_chargee
	if modele == null or chargee == null or not combat.en_charge or combat.charge < DEBUT:
		phase = Phase.AUCUNE
		return
	var vitesse := maxf(joueur.facteur_vitesse_attaque, 0.01)
	var duree_charge := combat.arme.duree_charge * joueur.facteur_charge
	if combat.charge < duree_charge:
		# La charge : elle finit quand la charge est pleine.
		if phase == Phase.AUCUNE and modele.a_l_animation(chargee.animation_charge):
			var reste := (duree_charge - combat.charge) / vitesse
			modele.jouer_action(chargee.animation_charge, reste)
			Reseau.partager_geste(chargee.animation_charge, 0.0, reste)
			phase = Phase.CHARGE
		return
	var tenue := chargee.animation_charge_tenue
	if not modele.a_l_animation(tenue):
		return
	var tour := modele.lecteur.get_animation(tenue).length
	modele.jouer_en_boucle(tenue, tour, DUREE_TENUE)
	avant_envoi -= delta
	if phase != Phase.TENUE or avant_envoi <= 0.0:
		avant_envoi = ENVOI_TENUE
		Reseau.partager_geste(tenue, tour, ENVOI_TENUE + 0.3)
	phase = Phase.TENUE
