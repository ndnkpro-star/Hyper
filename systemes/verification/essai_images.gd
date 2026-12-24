# essai_images.gd
# Le BANC D'ESSAI de l'image (étape 444), lancé par GitHub (jamais pendant une vraie partie) avec
# « -- --essai-images ». Contrairement à verifier_decor.gd, le jeu tourne ici AVEC un écran (un
# écran virtuel, dessiné par le processeur) : on peut mesurer et regarder.
# Avec « --monde 2 », seulement ce monde (0 = les Ruines, et le hub). Avec « --paysage » (et la
# fenêtre lancée en 1280 x 720), l'écran couché : une seule qualité, sans combat.
# Pour chaque monde, toujours les mêmes salles (graines fixes), à chaque qualité d'image :
# - des lignes « MESURE » : images par seconde, temps d'une image (ms), dessins par image (« draw
#   calls »), triangles, mémoire vidéo. Les images par seconde sont celles de la machine de GitHub
#   (sans carte graphique, donc bien plus lente qu'un téléphone) : elles servent à COMPARER ;
# - des captures d'écran, écrites dans le journal en texte (« base64 ») entre deux repères :
#   outils/essais/lire_captures.py les retrouve.
extends Node

# Le script de la partie (il n'a pas de « class_name » : on le désigne par son fichier).
const ScriptPartie := preload("res://niveaux/partie.gd")
## Au bout de tant de secondes, on quitte quoi qu'il arrive.
const DUREE_MAX: float = 1500.0
## Images mesurées à chaque fois, après quelques images pour laisser le jeu se calmer.
const IMAGES_CALME: int = 12
const IMAGES_MESUREES: int = 50
## Le combat du boss : on le photographie après chacune de ces attentes (s), l'une après l'autre.
const MOMENTS_BOSS: Array[float] = [1.1, 4.0, 2.0, 3.0, 3.0, 3.0, 4.0, 4.0]
## Puis on lui retire la moitié de ses PV : quand il rugit, après chacune de ces attentes (s).
const MOMENTS_COLERE: Array[float] = [0.15, 0.6, 0.8, 3.0, 3.0]
## Le texte des captures est coupé en morceaux de cette longueur (une ligne du journal).
const LIGNE_CAPTURE: int = 3000
const QUALITE_JPG: float = 0.82
const NOMS_QUALITES: Array[String] = ["Économe", "Normale", "Belle"]

var partie: ScriptPartie = null
var salle: Salle = null
var paysage: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().create_timer(DUREE_MAX, true, false, true).timeout.connect(_quitter)
	_essayer.call_deferred()


func _quitter() -> void:
	get_tree().quit()


func _essayer() -> void:
	print("ESSAI début")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	paysage = OS.get_cmdline_user_args().has("--paysage")
	await _attendre(3.0)
	print("ESSAI fenêtre ", get_window().size)
	var numeros := _mondes_a_essayer()
	# Le hub sert d'étalon : les ordinateurs de GitHub ne vont pas tous à la même vitesse. On divise
	# les temps d'une machine par celui de SON hub avant de les comparer.
	await _mesurer("hub")
	if numeros.is_empty() or numeros.has(0):
		await _capturer("hub-paysage" if paysage else "hub")
	Jeu.commencer_partie()
	while partie == null:
		await get_tree().process_frame
		partie = get_tree().get_first_node_in_group(&"partie") as ScriptPartie
	await _attendre_la_salle()
	# Les mondes à part (étape 460) ont les numéros suivants : 4, 5..., puis ceux en essai : 6.
	for chemin: String in Jeu.MONDES_A_PART + Jeu.MONDES_EN_ESSAI:
		var a_part := load(chemin) as Monde
		if a_part != null:
			partie.mondes.append(a_part)
	for index in partie.mondes.size():
		if numeros.is_empty() or numeros.has(index):
			await _essayer_le_monde(index)
	print("ESSAI fin")
	_quitter()


# « --monde 2 » : seulement ce monde (GitHub les lance tous en même temps) ; sinon, tous (vide).
func _mondes_a_essayer() -> Array[int]:
	var mots := OS.get_cmdline_user_args()
	var place := mots.find("--monde")
	var liste: Array[int] = []
	if place >= 0 and place + 1 < mots.size():
		liste.append(int(mots[place + 1]))
	return liste


# Un monde : son arrivée, puis la même salle à chaque qualité.
func _essayer_le_monde(index: int) -> void:
	var monde := partie.mondes[index]
	partie.hasard.seed = 1000 + index
	partie.plans_recents.clear()
	partie._entrer_dans_monde(index)
	# La carte postale : une image au tout début du survol, une au milieu.
	while not CartePostale.en_cours:
		await get_tree().process_frame
	await _attendre(0.7)
	await _capturer("%d%s-carte_postale" % [index, "-paysage" if paysage else ""])
	await _attendre(0.9)
	await _capturer("%d%s-carte_postale_suite" % [index, "-paysage" if paysage else ""])
	await _attendre_la_salle()
	await _capturer("%d%s-arrivee" % [index, "-paysage" if paysage else ""])
	if not paysage:
		await _mesurer_sans_le_grand_decor(index)
	for qualite in _qualites():
		_choisir_la_qualite(qualite)
		var nom := "%d-%s-q%d" % [index, monde.nom.to_lower().replace(" ", "_"), qualite]
		if paysage:
			nom += "-paysage"
		await _refaire_la_salle(index, monde.types_au_choix[0])
		await _regarder_la_salle(nom)
	await _photographier_les_reperes(index)
	if index == 0:
		await _photographier_le_heros_touche(index)
	if monde.resource_path in Jeu.MONDES_A_PART + Jeu.MONDES_EN_ESSAI and not paysage:
		await _regarder_le_boss(index)
		await _essayer_les_ennemis(index)


# Le héros touché (étape 484) : un petit coup qui vient de la gauche, un gros qui vient du bas, puis
# un coup dont on ne connaît pas le sens. L'image juste après chaque coup (le rouge au plus fort).
func _photographier_le_heros_touche(index: int) -> void:
	var joueur := partie.joueur
	joueur.invulnerable = false
	joueur.protection_restante = 0.0
	var vie := joueur.points_de_vie.maximum
	for essai: Array in [["petit-gauche", 0.05, Vector3.RIGHT], ["gros-bas", 0.3, Vector3.FORWARD],
			["sans-sens", 0.12, Vector3.ZERO]]:
		var coup := Coup.new()
		coup.degats = vie * float(essai[1])
		coup.direction = essai[2]
		joueur.recevoir_coup(coup)
		await get_tree().process_frame
		await _capturer("%d%s-touche-%s" % [index, "-paysage" if paysage else "", essai[0]])
		await _attendre(1.2)
	joueur.points_de_vie.soigner(vie)
	joueur.invulnerable = true


# Le boss d'un monde à part, dans son arène (étape 475) : son entrée en scène, puis son combat, avec
# la règle du monde (les projecteurs du Cirque restent allumés : est-ce encore lisible ?).
func _regarder_le_boss(index: int) -> void:
	var monde := partie.mondes[index]
	if monde.type_boss == null:
		return
	_choisir_la_qualite(1)
	await _refaire_la_salle(index, monde.type_boss)
	var milieu := Salle.limites_du_sol(salle.point_depart, 0.0).get_center()
	await _aller_a(Vector3(milieu.x, 0.0, milieu.y + 6.0))
	salle.en_attente = false
	while get_tree().get_nodes_in_group(&"ennemis").is_empty():
		await get_tree().process_frame
	for numero in MOMENTS_BOSS.size():
		await _attendre(MOMENTS_BOSS[numero])
		await _capturer("%d-boss-%d" % [index, numero])
	await _mesurer("%d boss" % index)
	await _regarder_sa_colere(index)
	# « En attente » AVANT de l'enlever : sinon la salle serait finie, et la partie gagnée.
	salle.en_attente = true
	get_tree().call_group(&"ennemis", "queue_free")


# Le boss s'énerve (étape 476) : il rugit, et les projecteurs du Cirque quittent le héros pour lui.
func _regarder_sa_colere(index: int) -> void:
	var boss := get_tree().get_first_node_in_group(&"ennemis") as MarcheNoirBoss
	if boss == null:
		return
	boss.points_de_vie.subir_degats(boss.points_de_vie.maximum * 0.55)
	while is_instance_valid(boss) and not boss.a_la_lumiere:
		await get_tree().process_frame
	for numero in MOMENTS_COLERE.size():
		await _attendre(MOMENTS_COLERE[numero])
		await _capturer("%d-colere-%d" % [index, numero])


# Les ennemis d'un monde à part, un par un puis ensemble (étape 462, voir EssaiEnnemis).
func _essayer_les_ennemis(index: int) -> void:
	var monde := partie.mondes[index]
	await _refaire_la_salle(index, monde.types_au_choix[0])
	get_tree().call_group(&"ennemis", "queue_free")
	var milieu := Salle.limites_du_sol(salle.point_depart, 0.0).get_center()
	await _aller_a(Vector3(milieu.x, 0.0, milieu.y + 1.5))
	var essai := EssaiEnnemis.new()
	essai.salle = salle
	essai.joueur = partie.joueur
	essai.camera_du_jeu = partie.camera
	essai.capturer = _capturer
	add_child(essai)
	partie.hud.visible = false
	await essai.essayer(monde, str(index))
	partie.hud.visible = true
	essai.queue_free()


# Les grands repères de l'arrière-plan (étape 458), un par un, vus du fond de la salle.
func _photographier_les_reperes(index: int) -> void:
	var monde := partie.mondes[index]
	var grand := monde.decor.grand_decor as GrandDecor
	_choisir_la_qualite(1)
	partie.hud.visible = false
	for repere in grand.reperes:
		GrandDecor.repere_d_essai = repere
		await _refaire_la_salle(index, monde.types_au_choix[0])
		get_tree().call_group(&"ennemis", "queue_free")
		var sol := Salle.limites_du_sol(salle.point_depart, 0.0)
		await _aller_a(Vector3(sol.get_center().x, 0.0, sol.position.y + 3.0))
		await _mesurer("%d repère %s" % [index, repere])
		await _capturer("%d%s-repere-%s" % [index, "-paysage" if paysage else "", repere])
	GrandDecor.repere_d_essai = ""
	partie.hud.visible = true


# L'« avant » : la même salle, sur la même machine, en Normale, mais sans les grands décors des
# étapes 446 à 451. C'est la comparaison la plus juste.
func _mesurer_sans_le_grand_decor(index: int) -> void:
	var monde := partie.mondes[index]
	var decor := monde.decor
	var gardes: Array = [decor.grand_decor, decor.neige, decor.porte]
	decor.grand_decor = null
	decor.neige = 0.0
	decor.porte = ""
	_choisir_la_qualite(1)
	await _refaire_la_salle(index, monde.types_au_choix[0])
	await _regarder_la_salle("%d-%s-avant" % [index, monde.nom.to_lower().replace(" ", "_")])
	decor.grand_decor = gardes[0]
	decor.neige = gardes[1]
	decor.porte = gardes[2]


# Les qualités essayées : toutes si le réglage existe, sinon l'image telle qu'elle est.
func _qualites() -> Array[int]:
	var liste: Array[int] = [0]
	if paysage:
		liste = [1]
	elif Options.get(&"qualite") != null:
		liste = [0, 1, 2]
	return liste


func _choisir_la_qualite(qualite: int) -> void:
	if Options.get(&"qualite") != null:
		Options.call(&"definir_qualite", qualite)


# La même salle à chaque fois : le plan (hasard de la partie) et le décor (ConstructeurDecor)
# sont tirés avec les mêmes graines.
func _refaire_la_salle(index: int, type: TypeSalle) -> void:
	partie.hasard.seed = 2000 + index
	partie.plans_recents.clear()
	ConstructeurDecor.graine_d_essai = 3000 + index
	partie._changer_de_salle(type)
	await _attendre_la_salle()
	ConstructeurDecor.graine_d_essai = 0


# Du fond de la salle (le mur du haut de l'écran), du côté gauche, puis des portes ouvertes.
func _regarder_la_salle(nom: String) -> void:
	var sol := Salle.limites_du_sol(salle.point_depart, 0.0)
	var milieu := sol.get_center()
	partie.hud.visible = false
	# Sans ennemi : on ne mesure que le décor (le combat est mesuré à la fin).
	get_tree().call_group(&"ennemis", "queue_free")
	await _aller_a(Vector3(milieu.x, 0.0, sol.position.y + 3.0))
	await _mesurer(nom + " fond")
	await _capturer(nom + "-fond")
	await _aller_a(Vector3(sol.position.x + 2.5, 0.0, milieu.y))
	await _capturer(nom + "-cote")
	partie.types_portes = [partie.monde.types_au_choix[0], partie.monde.types_au_choix[1]]
	partie.ouvrir_portes()
	await _aller_a(Vector3(milieu.x, 0.0, milieu.y - 1.0))
	await _attendre(1.6)
	await _mesurer(nom + " milieu")
	await _capturer(nom + "-milieu")
	partie.retirer_portes()
	partie.hud.visible = true
	if not paysage:
		await _mesurer_le_combat(nom)


# Un combat : les vagues arrivent, le héros (invincible) reste au milieu.
func _mesurer_le_combat(nom: String) -> void:
	seed(4000)
	salle.en_attente = false
	await _attendre(5.0)
	await _mesurer(nom + " combat (%d ennemis)" % get_tree().get_nodes_in_group(&"ennemis").size())
	await _capturer(nom + "-combat")
	salle.en_attente = true
	get_tree().call_group(&"ennemis", "queue_free")


func _aller_a(lieu: Vector3) -> void:
	partie.joueur.invulnerable = true
	partie.joueur.global_position = lieu
	partie.joueur.reset_physics_interpolation()
	partie.camera.recentrer()
	await _attendre(0.5)


# Attend la fin du changement de salle ; les vagues, elles, attendent (Salle.en_attente).
func _attendre_la_salle() -> void:
	while (partie.changement_en_cours or partie.salle_actuelle == null
			or CartePostale.en_cours):
		await get_tree().process_frame
	salle = partie.salle_actuelle
	salle.en_attente = true
	partie.joueur.invulnerable = true
	await _attendre(0.8)


func _attendre(duree: float) -> void:
	await get_tree().create_timer(duree, true, false, true).timeout


# Une ligne « MESURE » : la moyenne sur IMAGES_MESUREES images (en temps réel).
func _mesurer(nom: String) -> void:
	for _i in IMAGES_CALME:
		await get_tree().process_frame
	var debut := Time.get_ticks_usec()
	var pire := 0
	var precedente := debut
	for _i in IMAGES_MESUREES:
		await get_tree().process_frame
		var maintenant := Time.get_ticks_usec()
		pire = maxi(pire, maintenant - precedente)
		precedente = maintenant
	var duree_ms := (precedente - debut) / 1000.0 / IMAGES_MESUREES
	print("MESURE %s | %.1f images/s | %.1f ms (pire %.0f) | %d dessins | %d triangles | %d Mo" % [
		nom, 1000.0 / duree_ms, duree_ms, pire / 1000.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
	])


# Une capture d'écran dans le journal, en texte.
func _capturer(nom: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		print("CAPTURE impossible : ", nom)
		return
	image.convert(Image.FORMAT_RGB8)
	var texte := Marshalls.raw_to_base64(image.save_jpg_to_buffer(QUALITE_JPG))
	print("CAPTURE_DEBUT ", nom)
	var place := 0
	while place < texte.length():
		print("CAPTURE_LIGNE ", texte.substr(place, LIGNE_CAPTURE))
		place += LIGNE_CAPTURE
	print("CAPTURE_FIN ", nom)
