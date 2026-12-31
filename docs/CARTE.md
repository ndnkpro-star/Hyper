# Carte du jeu

Fabriquée par `outils/claude/carte.py` : ne pas la modifier à la main, ne pas la lire en entier.
Chercher un mot : `grep -i "valseuse" docs/CARTE.md`. (Une classe utilisée par plus de 25 scripts n'est pas répétée.)

## Scripts : fichier | classe | ce qu'il fait | utilise | utilisé par | scènes

### acteurs/allies
- `acteurs/allies/ame_soeur.gd` (711 l.) | AmeSoeur < CharacterBody3D | ÂME SŒUR (sort neutre, étape 289) : une magicienne alliée invoquée par le sort Âme sœur (InvocationAmeSoeur). | utilise : ArriveeBuddy, BouclierAme, Buddy, CercleApparition, ChasseAme, EffetAtelier, EsquiveAme, ForceEnnemi, InvocationAmeSoeur, LanceurSort, MeteoriteAme, ObjetRenfortInvocations, SanctuaireAme, SolMouvant | utilisé par : chasse_ame, esquive_ame, essai_sorts_28, invocation_ame_soeur, objet_buveuse
- `acteurs/allies/appel_compagnon.gd` (109 l.) | AppelCompagnon < Node | Le nœud qui fait venir le compagnon d'une carte Ébullition (étape 402), ajouté au joueur par AmeliorationCompagnon.appliquer(). | utilise : AmeliorationCompagnon, CinematiqueCombinaison, CompagnonAmour | utilisé par : amelioration_compagnon, essai_combinaisons, essai_livraison, essai_scenes, essai_sorts_28, retours_invocations
- `acteurs/allies/arrivee_buddy.gd` (26 l.) | ArriveeBuddy < RefCounted | L'ARRIVÉE de Buddy dans une nouvelle salle (étape 267, demande du 11/12/2026). | utilise : Buddy | utilisé par : ame_soeur, buddy, compagnon_amour
- `acteurs/allies/aura_buddy.gd` (207 l.) | AuraBuddy < Node3D | Buddy au niveau 3 (niveau neutre 28 depuis l'étape 264 ; | utilise : AmeliorationEvolutionBuddy, Buddy | utilisé par : buddy
- `acteurs/allies/bouclier_ame.gd` (24 l.) | BouclierAme < RefCounted | Le BOUCLIER d'Âme sœur (sort Âme sœur niveau 2, étape 289) : | utilisé par : ame_soeur, joueur
- `acteurs/allies/buddy.gd` (997 l.) | Buddy < CharacterBody3D | Buddy, le compagnon de l'élément neutre (étape 220, demande du 06/12/2026) : | utilise : AmeliorationBuddy, AmeliorationEvolutionBuddy, ArriveeBuddy, AuraBuddy, CercleApparition, DisqueExplosion, FeteBuddy, ForceEnnemi, Hud, LanceurSort, PouvoirsBuddy, PrudenceBuddy, SanctuaireAme, SolMouvant, TenueBuddy, VisuelArc | utilisé par : ame_soeur, amelioration_buddy, amelioration_evolution_buddy, amelioration_soin_buddy, arrivee_buddy, aura_buddy, compagnon_amour, fete_buddy, lanceur_sort, menu_outils, pouvoirs_buddy, prudence_buddy, reflets, reseau_allies, retours_invocations, ruee_buddy, soin_allies, tenue_buddy, verifier_decor
- `acteurs/allies/canalisation_loved.gd` (158 l.) | CanalisationLoved < RefCounted | La CANALISATION de The Loved 2 (étape 428, demande du 21/12/2026). | utilise : AmeliorationTheLoved, CercleCanalisation, LanceurSort, TheLoved | utilisé par : the_loved
- `acteurs/allies/chasse_ame.gd` (72 l.) | ChasseAme < RefCounted | Qui Âme sœur attaque (étape 581, demande du 28/12/2026 : | utilise : AmeSoeur, AnneauSerpent, MainGeante | utilisé par : ame_soeur, fleche_cataclysme, the_loved
- `acteurs/allies/compagnon_amour.gd` (485 l.) | CompagnonAmour < CharacterBody3D | La BASE des deux compagnons de l'élément Ébullition (Feu 7 + Eau 7, étape 402) : | utilise : AmeliorationCompagnon, ArriveeBuddy, Buddy, CercleApparition, ForceEnnemi, LanceurSort, ObjetRenfortInvocations, SanctuaireAme, SolMouvant | utilisé par : amelioration_compagnon, amelioration_the_loved, amelioration_the_lover, appel_compagnon, essai_sorts_28, fleche_cataclysme, reflets, the_loved, the_lover
- `acteurs/allies/esquive_ame.gd` (144 l.) | EsquiveAme < RefCounted | L'ESQUIVE d'Âme sœur (étape 292, demande du 17/12/2026). | utilise : AmeSoeur | utilisé par : ame_soeur
- `acteurs/allies/fete_buddy.gd` (74 l.) | FeteBuddy < RefCounted | La JOIE de Buddy à la fin d'une salle (étape 247, demande du 08/12/2026) : | utilise : Buddy, LanceurSort | utilisé par : buddy
- `acteurs/allies/fleche_cataclysme.gd` (208 l.) | FlecheCataclysme < Node3D | La FLÈCHE DU CATACLYSME de The Lover (étape 402) : | utilise : AnneauSerpent, ChasseAme, CompagnonAmour, LanceurSort, MainGeante, ProtectionEnnemi | utilisé par : reflets, the_lover
- `acteurs/allies/meteorite_ame.gd` (121 l.) | MeteoriteAme < Node3D | La MÉTÉORITE d'Âme sœur (sort Âme sœur niveau 3, étape 289) : | utilise : DisqueExplosion | utilisé par : ame_soeur
- `acteurs/allies/pouvoirs_buddy.gd` (276 l.) | PouvoirsBuddy < Node | Les pouvoirs de Buddy évolué (étape 224) : un nœud ajouté à Buddy par Buddy.evoluer(). | utilise : AmeliorationDamocles, AmeliorationEvolutionBuddy, Buddy, EpeeDamocles, LanceurSort, ObjetDureeBonusSorts, RueeBuddy | utilisé par : buddy
- `acteurs/allies/provocation.gd` (69 l.) | Provocation < RefCounted | Le CHARME de The Loved (étape 403 ; un charme depuis l'étape 581) : | utilise : Camp | utilisé par : ennemi, the_loved
- `acteurs/allies/prudence_buddy.gd` (116 l.) | PrudenceBuddy < RefCounted | La PRUDENCE de Buddy (étape 247, demande du 08/12/2026) : | utilise : Buddy | utilisé par : buddy
- `acteurs/allies/ruee_buddy.gd` (187 l.) | RueeBuddy < RefCounted | La RUÉE de Buddy (carte « Buddy Puissance 2 », étape 277) : | utilise : AmeliorationRueeBuddy, Buddy, LanceurSort | utilisé par : pouvoirs_buddy
- `acteurs/allies/sanctuaire_ame.gd` (135 l.) | SanctuaireAme < Node3D | Le SANCTUAIRE d'Âme sœur (sort Âme sœur niveau 3, étape 293, demande du 17/12/2026) : | utilisé par : ame_soeur, buddy, compagnon_amour, joueur, kirin_marche_noir, pierre_traqueuse
- `acteurs/allies/soin_allies.gd` (73 l.) | SoinAllies < RefCounted | Petits outils pour SOIGNER les alliés du joueur (étape 402), utilisés par The Lover (le Lien d'amour) et The Loved (sa zone de soin). | utilise : Buddy | utilisé par : the_lover, zone_soin_amour
- `acteurs/allies/tenue_buddy.gd` (39 l.) | TenueBuddy < RefCounted | Le modèle de Buddy selon la tenue du héros (étape 265, demande du 11/12/2026) : | utilise : Buddy, Tenue | utilisé par : buddy
- `acteurs/allies/the_loved.gd` (292 l.) | TheLoved < CompagnonAmour | THE LOVED (carte de l'élément Ébullition, étape 403) : | utilise : AmeliorationTheLoved, CanalisationLoved, ChasseAme, DernierBattement, ObjetRenfortInvocations, Provocation, ZoneSoinAmour | utilisé par : amelioration_the_loved, canalisation_loved, dernier_battement, essai_livraison, essai_sorts_28
- `acteurs/allies/the_lover.gd` (477 l.) | TheLover < CompagnonAmour | THE LOVER (carte de l'élément Ébullition, étape 402) : | utilise : AmeliorationTheLover, CercleCanalisation, CinematiqueCombinaison, FlecheCataclysme, ObjetRenfortInvocations, SoinAllies | utilisé par : amelioration_the_lover
- `acteurs/allies/zone_soin_amour.gd` (98 l.) | ZoneSoinAmour < Node3D | La ZONE DE SOIN de The Loved (étape 403) : un disque rose au sol (3 m de diamètre) posé là où il se tient. | utilise : SoinAllies | utilisé par : reflets, the_loved

### acteurs/effets
- `acteurs/effets/anneau_etendard.gd` (30 l.) | AnneauEtendard < MeshInstance3D | Le cercle doré autour du Destrier tant qu'il porte son étendard (étape 513) : | utilisé par : destrier
- `acteurs/effets/arcs_plasma.gd` (164 l.) | ArcsPlasma < Node3D | Les éclairs de l'état Plasma (étape 561, demande du 25/12/2026, « comme le super guerrier 2 » d'un manga célèbre) : | utilisé par : essai_en_l_air | scènes : acteurs/effets/sorts/aura_plasma.tscn
- `acteurs/effets/aspiration.gd` (165 l.) | Aspiration < Node3D | L'effet du statut « Aspiration » (étape 165) : | utilise : ModeleEffet, TornadeFeu | utilisé par : essai_livraison, reseau_allies | scènes : acteurs/effets/aspiration.tscn
- `acteurs/effets/aura_electrique.gd` (246 l.) | AuraElectrique < Node3D | L'aura de la Surcharge (étape 191) : tant que le statut dure, de petits éclairs crépitent autour du joueur, des étincelles en jaillissent (les particules de la scène, nœud « Etincelles ») et | utilise : Coequipier, EffetAtelier, ModeleEffet, SilhouetteNeon, SilhouetteRemanente | scènes : acteurs/effets/sorts/aura_surcharge.tscn
- `acteurs/effets/blizzard_valseuse.gd` (92 l.) | BlizzardValseuse < Node3D | Le BLIZZARD de la Valseuse de givre énervée (Glacier, étape 253) : | utilisé par : valseuse_givre
- `acteurs/effets/bouclier_magique.gd` (149 l.) | BouclierMagique < Node3D | Le BOUCLIER MAGIQUE de l'Horlogerie (étape 481) : | utilise : ModeleEffet | utilisé par : coucou, ennemi, essai_energie, essai_ennemis, essai_lot_30b, planetaire, protection_ennemi | scènes : acteurs/effets/bouclier_magique.tscn
- `acteurs/effets/boule_explosion.gd` (30 l.) | BouleExplosion < MeshInstance3D | La boule de feu d'une explosion (enfant d'un EffetPonctuel, ex. | scènes : acteurs/effets/sorts/impact_boule_feu.tscn, acteurs/effets/sorts/impact_feu.tscn
- `acteurs/effets/brume_vampire.gd` (17 l.) | BrumeVampire < CorpsTransparent | Le Vampire INTANGIBLE (atelier 3D, étape 638) : | utilisé par : vampire
- `acteurs/effets/celebration_niveau.gd` (200 l.) | CelebrationNiveau < Node3D | Le héros monte de niveau (étape 488, demande du 23/12/2026) : | utilisé par : hud
- `acteurs/effets/cercle_apparition.gd` (73 l.) | CercleApparition < Node3D | Le cercle lumineux qui annonce l'arrivée d'un ennemi : | utilisé par : ame_soeur, buddy, compagnon_amour, ennemi, garde_materiaux, maudit, reflets, reseau_allies, reseau_ennemis, vampire, veuve_minuit
- `acteurs/effets/cercle_canalisation.gd` (143 l.) | CercleCanalisation < Node3D | Le CERCLE MAGIQUE des canalisations (étape 416, demande du 20/12/2026 : | utilisé par : canalisation_loved, imitateur, kirin_marche_noir, main_geante, mise_en_scene_marche_noir, pierre_traqueuse, planetaire, relevement, remonteur, soleil_embrasement, the_lover, vol_de_feu
- `acteurs/effets/cercle_glace.gd` (310 l.) | CercleDeGlace < FrappeAuSol | Le CERCLE DE GLACE de la Valseuse de givre (étape 636, idée du 30/12/2026) : | utilise : DisqueExplosion, JoueurDistant, MateriauZone, RempartDeGlace, RondeDeGlace, ValseuseGivre | utilisé par : danseuse_givre, essai_valseuse, projectile, ronde_glace, shuriken_explosif
- `acteurs/effets/cierge_dame.gd` (184 l.) | CiergeDame < Node3D | Un cierge de la Dame aux Cierges (Crypte, étape 252) : | utilisé par : dame_cierges
- `acteurs/effets/cinematique_combinaison.gd` (644 l.) | CinematiqueCombinaison < Node3D | LA SCÈNE D'UNE COMBINAISON ÉLÉMENTAIRE (étape 541, demande du 24/12/2026 : | utilise : CameraSuiveuse, CartePostale, ColereBoss, DecorCombinaison, Hud, LanceurSort, NuageKirin, ObscuriteSalle, SceneCombinaison, TexteEcran | utilisé par : appel_compagnon, dernier_battement, essai_combinaisons, essai_lot_30b, essai_scenes, etat_plasma, etat_supersub, nuage_kirin, reaction_elementaire, the_lover, typhon_mystique
- `acteurs/effets/cire_au_sol.gd` (196 l.) | CireAuSol < FrappeAuSol | La cire de la Dame aux Cierges (Crypte, étape 252), posée au sol (une FrappeAuSol qui dure) : | utilise : FeuAuSol | utilisé par : dame_cierges, essai_lot_30

### acteurs/effets/coups_elementaires
- `acteurs/effets/coups_elementaires/coups_elementaires.gd` (334 l.) | CoupsElementaires < Node | Les COUPS IMPRÉGNÉS D'UN ÉLÉMENT (atelier 3D, point 12 du 28/12/2026) : | utilise : SillageElement | utilisé par : bonus_element, essai_livraison, joueur, projectile
- `acteurs/effets/coups_elementaires/sillage_element.gd` (450 l.) | SillageElement < MeshInstance3D | Le SILLAGE d'un coup imprégné d'un élément (atelier 3D, point 12 du 28/12/2026, idée A) : | utilisé par : coups_elementaires

### acteurs/effets
- `acteurs/effets/dalle_levee.gd` (122 l.) | DalleLevee < FrappeAuSol | Une dalle des « Dalles levées » de l'Écho des Ruines (étape 251). | utilisé par : echo_ruines
- `acteurs/effets/decor_combinaison.gd` (86 l.) | DecorCombinaison < Node3D | LE DÉCOR D'UNE SCÈNE DE COMBINAISON (étape 630, demande du 30/12/2026 : | utilise : ModeleEffet, PieceDeScene, SceneCombinaison | utilisé par : cinematique_combinaison
- `acteurs/effets/dernier_battement.gd` (154 l.) | DernierBattement < Node3D | Le DERNIER BATTEMENT de The Loved (étape 581, demande du 28/12/2026) : | utilise : AmeliorationTheLoved, CinematiqueCombinaison, DisqueExplosion, ModeleEffet, ObjetRenfortInvocations, SceneCombinaison, TheLoved | utilisé par : essai_livraison, reflets, the_loved
- `acteurs/effets/disque_explosion.gd` (34 l.) | DisqueExplosion < MeshInstance3D | Un disque coloré au sol qui grandit puis s'efface : | utilisé par : amelioration_combustion, barre_break, buddy, cercle_glace, dernier_battement, eclair, embrasement, invocation_ame_soeur, kirin_marche_noir, meteorite_ame, mise_en_scene_marche_noir, nuage_kirin, paratonnerre, pouvoirs_rouquine, reflets, resurgence, rouquine, ruee_orage, soleil_embrasement, veuve_minuit
- `acteurs/effets/eau_typhon.gd` (210 l.) | EauTyphon < MeshInstance3D | Le DESSIN du Typhon mystique (étapes 535 et 536, choix de la personne le 24/12/2026) : | utilise : AmeliorationTyphon, FormeAtelier, OrbeEau | utilisé par : reflets, typhon_mystique
- `acteurs/effets/eclair.gd` (39 l.) | Eclair < RefCounted | « L'éclair » (étape 170) : un éclair frappe un ennemi d'un coup du joueur. | utilise : DisqueExplosion, ObjetOrbeEclairs | utilisé par : nuage_kirin, objet_statut_pose, paratonnerre, pouvoirs_rouquine, ruee_orage, statue_echo
- `acteurs/effets/eclair_imite.gd` (19 l.) | EclairImite < FrappeAuSol | Un éclair annoncé au sol (étape 466) : l'Imitateur du Cirque des cauchemars en fait tomber trois quand il recopie un sort de foudre. | utilisé par : imitateur
- `acteurs/effets/effet_atelier.gd` (104 l.) | EffetAtelier < EffetPonctuel | Un effet visuel d'un instant fait dans l'atelier 3D (étape 434) : | utilise : ModeleEffet | utilisé par : ame_soeur, aura_electrique, echo_ruines, embrasement, essai_rugit, essai_taniere, invocation_ame_soeur, lanceur_sort, nuage_kirin, paratonnerre, rouquine, ruee_orage, technique_balayage, technique_dragon, technique_lotus, technique_poing_eclair, technique_poursuite, technique_tigre, theatre_coup, vol_de_feu | scènes : acteurs/effets/sorts/anneau_embrasement.tscn, acteurs/effets/sorts/apparition_ame_soeur.tscn, acteurs/effets/sorts/balayage.tscn, acteurs/effets/sorts/colonne_embrasement.tscn, acteurs/effets/sorts/colonne_tir_ciel.tscn, acteurs/effets/sorts/court_circuit.tscn
- `acteurs/effets/effet_ponctuel.gd` (196 l.) | EffetPonctuel < Node3D | Un effet visuel d'un instant (étape 191) : l'explosion d'une boule de feu, l'éclaboussure du Torrent, l'éclat de lumière quand on lance un sort... | scènes : acteurs/effets/sorts/fumee_substitution.tscn, acteurs/effets/sorts/impact_eau.tscn, acteurs/effets/sorts/impact_etoile.tscn, acteurs/effets/sorts/impact_feu.tscn, acteurs/effets/sorts/impact_lumiere.tscn, acteurs/effets/sorts/impact_ombre.tscn
- `acteurs/effets/effet_soin.gd` (242 l.) | EffetSoin < Node3D | LE SOIN du héros (atelier 3D, étape 637, idée « la source ») : | utilisé par : essai_personnages, joueur, soin_de_barre
- `acteurs/effets/en_l_air.gd` (64 l.) | EnLAir < Node3D | Le statut « En l'air » (étape 419, Taijutsu : l'Uppercut céleste, puis le Poing éclair, le Dragon levant, la Bicyclette..., et la Toupie céleste) : | utilise : ProtectionEnnemi, TechniqueEnLAir | utilisé par : essai_en_l_air, essai_lotus, essai_reglages, projection_ennemi, statuts, technique_bicyclette, technique_lotus, technique_rush | scènes : acteurs/effets/en_l_air.tscn
- `acteurs/effets/entaille_sol.gd` (134 l.) | EntailleSol < EffetPonctuel | La GROSSE ENTAILLE du Fend-terre (étape 520, coup de l'épée) : | utilise : ImpactChute | utilisé par : technique_bond, technique_ten_chi_jin, theatre_coup | scènes : acteurs/effets/sorts/entaille_sol.tscn
- `acteurs/effets/epee_damocles.gd` (192 l.) | EpeeDamocles < Node3D | L'épée de Damoclès : une épée suspendue au-dessus d'un ennemi par un fil. | utilise : AmeliorationForceDamocles | utilisé par : amelioration_damocles, pouvoirs_buddy, reflets
- `acteurs/effets/etat_plasma.gd` (205 l.) | EtatPlasma < Node | L'état « Plasma » (étape 223), un nœud ajouté au joueur par l'amélioration Blaster. | utilise : AmeliorationBlaster, CinematiqueCombinaison, LanceurSort, RayonPlasma, SceneCombinaison, TornadeFeu, ZoneTrainee | utilisé par : amelioration_blaster, essai_combinaisons, essai_combos, essai_livraison, photographe
- `acteurs/effets/etat_supersub.gd` (151 l.) | EtatSupersub < Node3D | L'état « Supersub » (étape 172), un nœud ajouté au joueur par l'amélioration Supersub. | utilise : AmeliorationSupersub, CinematiqueCombinaison, SceneCombinaison | utilisé par : amelioration_supersub, essai_combinaisons, reflets
- `acteurs/effets/explosion_calcinee.gd` (43 l.) | ExplosionCalcinee < FrappeAuSol | L'explosion d'un Squelette calciné, juste après sa mort (Volcan, étape 238). | utilisé par : squelette_calcine
- `acteurs/effets/feu_au_sol.gd` (432 l.) | FeuAuSol < Node3D | LE FEU D'UNE ZONE, À SA FORME (étape 615, demande du 30/12/2026) : | utilisé par : cire_au_sol, essai_lot_30, fissure_lave, mare_serpent, maree_lave, reflets, zone_element, zone_ronde, zone_trainee
- `acteurs/effets/fissure_lave.gd` (139 l.) | FissureLave < Node3D | La fissure de lave laissée par le Marteau de forge du Roi des cendres (Volcan, étape 239) : | utilise : FeuAuSol | utilisé par : essai_lot_30, reseau_allies, reseau_ennemis, roi_cendres
- `acteurs/effets/frappe_au_sol.gd` (179 l.) | FrappeAuSol < Node3D | Une frappe ANNONCÉE au sol (Volcan, étape 239) : | utilise : EsquiveParfaite, MateriauZone
- `acteurs/effets/frappe_piece.gd` (157 l.) | FrappePiece < FrappeAuSol | Une frappe des DEUX MAINS (l'Échiquier, étape 526), annoncée au sol comme toutes les autres (FrappeAuSol), mais de trois formes : | utilise : ImpactChute, MateriauZone | utilisé par : eclipse_maudite, gambit, gueule_maudite, main_geante, page_echiquier, piece_glissante, pion_crache
- `acteurs/effets/geyser_feu.gd` (50 l.) | GeyserFeu < FrappeAuSol | Un geyser de feu des Geysers en spirale du Roi des cendres (Volcan, étape 240). | utilisé par : reseau_ennemis, roi_cendres
- `acteurs/effets/goutte_essence.gd` (36 l.) | GoutteEssence < PieceOr | Les gouttes d'Essence lâchées par un ennemi vaincu, pendant une partie. | utilisé par : ennemi
- `acteurs/effets/impact_chute.gd` (104 l.) | ImpactChute < EffetPonctuel | Un corps lourd s'écrase au sol (étape 457 : un ennemi projeté, voir ChuteProjetee) : | utilise : Monde | utilisé par : chute_projetee, eclipse_maudite, entaille_sol, frappe_piece, gambit, gueule_maudite, page_echiquier, patte_au_sol, piece_glissante, shuriken_explosif, sol_tranche, technique_bond, technique_dragon, technique_foo_fighter, technique_grace, technique_lotus, technique_rush, technique_ten_chi_jin, technique_tigre, theatre_coup, veuve_minuit | scènes : acteurs/effets/sorts/impact_chute.tscn
- `acteurs/effets/kirin_marche_noir.gd` (509 l.) | KirinMarcheNoir < Node3D | Le KIRIN du Marché noir (étape 407, demande du 19/12/2026) : | utilise : CercleCanalisation, DisqueExplosion, ObscuriteSalle, SanctuaireAme, TexteEcran | utilisé par : marche_noir_boss, mise_en_scene_marche_noir
- `acteurs/effets/lame_harpon.gd` (80 l.) | LameHarpon < Node3D | L'épée lancée au bout de sa chaîne (étape 520, Harpon de lame) : | utilisé par : reflets, technique_harpon, theatre_coup
- `acteurs/effets/lumiere_au_sol.gd` (127 l.) | LumiereAuSol < FrappeAuSol | Une frappe de LUMIÈRE (l'Échiquier, étape 512) : | utilise : MateriauZone | utilisé par : augure, imperatrice
- `acteurs/effets/machoires.gd` (126 l.) | Machoires < Node3D | Une GUEULE qui jaillit du sol, s'ouvre et claque (étape 579) : | utilisé par : gueule_maudite

### acteurs/effets/malus
- `acteurs/effets/malus/malus_elementaires.gd` (228 l.) | MalusElementaires < Node3D | Les ennemis sous un MALUS ÉLÉMENTAIRE (étape 598, atelier 3D, livraison du 28/12/2026) : | utilisé par : ennemi, essai_livraison

### acteurs/effets
- `acteurs/effets/mare_serpent.gd` (302 l.) | MareSerpent < FrappeAuSol | Une MARE DE LAVE du Serpent des braises (Volcan, étape 254), posée au sol (une FrappeAuSol qui dure) : | utilise : FeuAuSol | utilisé par : essai_lot_30, serpent_braises, serpenteau_braises
- `acteurs/effets/maree_lave.gd` (140 l.) | MareeLave < Node3D | La Marée de lave du Roi des cendres (Volcan, étape 240) : | utilise : FeuAuSol | utilisé par : essai_lot_30, reseau_allies, reseau_ennemis, roi_cendres

### acteurs/effets/maudit
- `acteurs/effets/maudit/eclipse_maudite.gd` (234 l.) | EclipseMaudite < FrappeAuSol | L'ÉCLIPSE de M le Maudit (étape 583) : la salle s'éteint, une lune noire grossit au-dessus de lui. | utilise : FrappePiece, ImpactChute, LanceurSort, ObscuriteSalle | utilisé par : essai_maudit, maudit
- `acteurs/effets/maudit/fantome_maudit.gd` (133 l.) | FantomeMaudit < Node3D | Un FANTÔME de M le Maudit (étape 583, le Bal des faux) : | utilise : PoseFigee | utilisé par : essai_maudit, fauche_maudite
- `acteurs/effets/maudit/fauche_maudite.gd` (115 l.) | FaucheMaudite < FrappeAuSol | LE BAL DES FAUX de M le Maudit (étape 583) : un couloir s'allume au sol, un fantôme de M se tient au bout, la faux levée ; | utilise : FantomeMaudit, MateriauZone, Maudit | utilisé par : maudit
- `acteurs/effets/maudit/gueule_maudite.gd` (60 l.) | GueuleMaudite < FrappeAuSol | LE FESTIN de M le Maudit (étape 583) : un trou noir s'ouvre au sol sous le héros, puis une gueule en jaillit et claque. | utilise : FrappePiece, ImpactChute, Machoires, Maudit | utilisé par : maudit

### acteurs/effets
- `acteurs/effets/metamorphose.gd` (120 l.) | Metamorphose < Node3D | La MÉTAMORPHOSE (étape 294, demande du 17/12/2026) : | utilise : AnneauSerpent, MiroirGivre, StatueEcho | utilisé par : pouvoirs_rouquine | scènes : acteurs/effets/metamorphose.tscn
- `acteurs/effets/meteore_volcan.gd` (72 l.) | MeteoreVolcan < FrappeAuSol | Un météore de la Pluie de météores du Roi des cendres (Volcan, étape 239). | utilise : RocherMeteore | utilisé par : photographe, reseau_ennemis, roi_cendres
- `acteurs/effets/mur_glace.gd` (240 l.) | MurGlace < FrappeAuSol | Un pan de MUR DE GLACE de la Valseuse de givre (Glacier, étape 253). | utilise : PlaqueVerglas | utilisé par : projectile, ronde_glace, shuriken_explosif, valseuse_givre
- `acteurs/effets/mur_pierre.gd` (245 l.) | MurPierre < StaticBody3D | Le MUR DE PIERRE du Marché noir (étape 407, demande du 19/12/2026) : | utilisé par : marche_noir_boss, projectile, shuriken_explosif
- `acteurs/effets/nuage_kirin.gd` (542 l.) | NuageKirin < Node3D | Le NUAGE NOIR de l'amélioration Kirin (étape 216). | utilise : AmeliorationKirin, CinematiqueCombinaison, DisqueExplosion, Eclair, EffetAtelier, SceneCombinaison, SolCharge | utilisé par : amelioration_kirin, cinematique_combinaison, essai_combinaisons, orbe_eau, photographe, reflets
- `acteurs/effets/nuee_vampire.gd` (161 l.) | NueeVampire < Node3D | LA NUÉE du Vampire (atelier 3D, étape 638) : il éclate en chauves-souris, elles filent comme un ruban vers le héros (chacune à sa vitesse : | utilisé par : rangement, vampire
- `acteurs/effets/obscurite_salle.gd` (72 l.) | ObscuriteSalle < RefCounted | Assombrir la salle, puis lui rendre sa lumière (étape 252, la Dame aux Cierges). | utilisé par : cinematique_combinaison, colere_boss, dame_cierges, eclipse_maudite, entree_boss, essai_combinaisons, essai_maudit, kirin_marche_noir, mise_en_scene_marche_noir, spectacle_loterie
- `acteurs/effets/onde_de_choc.gd` (80 l.) | OndeDeChoc < Node3D | Une onde de choc : un anneau rouge qui part de son lanceur et s'élargit au sol. | utilise : EsquiveParfaite | utilisé par : gambit, main_geante, reseau_allies, reseau_ennemis | scènes : acteurs/effets/onde_de_choc.tscn
- `acteurs/effets/orbe_distante.gd` (62 l.) | OrbeDistante < Node3D | Coop (étape 322) : sur notre téléphone, la copie d'une orbe d'eau créée par un AUTRE joueur. | utilisé par : reseau_allies
- `acteurs/effets/orbe_eau.gd` (188 l.) | OrbeEau < Area3D | Une orbe d'eau posée au sol (élément Eau : elle apparaît tous les 5 coups d'eau). | utilise : NuageKirin, ProjectileChercheur, TyphonMystique | utilisé par : eau_typhon, essai_combinaisons, essai_typhon, reseau_allies, typhon_mystique | scènes : acteurs/effets/orbe_eau.tscn
- `acteurs/effets/page_echiquier.gd` (130 l.) | PageEchiquier < FrappeAuSol | UNE PAGE DU LIVRE de Gambit (étape 527) : une moitié du sol devient rouge, la zone se remplit depuis le milieu de la salle ; | utilise : FrappePiece, Gambit, ImpactChute, MateriauZone, PionGladiateur | utilisé par : gambit
- `acteurs/effets/patte_au_sol.gd` (34 l.) | PatteAuSol < FrappeAuSol | Une patte de la « ronde des heures » de la Veuve de minuit (étape 507) : | utilise : ImpactChute | utilisé par : veuve_minuit
- `acteurs/effets/piece_de_scene.gd` (35 l.) | PieceDeScene < Resource | UN EFFET du décor d'une scène de combinaison (étape 630) : | utilisé par : decor_combinaison, scene_combinaison
- `acteurs/effets/piece_geante.gd` (99 l.) | PieceGeante < StaticBody3D | Une PIÈCE D'ÉCHECS GÉANTE (étape 526), abattue par une des Deux Mains : | utilise : Camp, FormesEchecs | utilisé par : main_geante, piece_glissante, pion_crache
- `acteurs/effets/piece_glissante.gd` (107 l.) | PieceGlissante < Node3D | Une pièce géante qui DÉVALE le plateau penché (colère des Deux Mains, étape 526). | utilise : Camp, EsquiveParfaite, FormesEchecs, FrappePiece, ImpactChute, PieceGeante | utilisé par : deux_mains
- `acteurs/effets/piece_or.gd` (84 l.) | PieceOr < MeshInstance3D | Les pièces d'or lâchées par un ennemi vaincu : | utilisé par : ennemi, goutte_essence, hud, objet_salle_parfaite
- `acteurs/effets/pierre_traqueuse.gd` (270 l.) | PierreTraqueuse < Node3D | La PIERRE TRAQUEUSE du Marché noir (étape 407, demande du 19/12/2026) : | utilise : CercleCanalisation, RocherMeteore, SanctuaireAme | utilisé par : marche_noir_boss
- `acteurs/effets/pion_crache.gd` (73 l.) | PionCrache < Node3D | Un PION GÉANT craché par Gambit (étape 527) : il sort de sa gueule, monte, et retombe sur le cercle rouge en tournant sur lui-même. | utilise : Camp, FormesEchecs, FrappePiece, Gambit, PieceGeante | utilisé par : gambit
- `acteurs/effets/plaque_verglas.gd` (209 l.) | PlaqueVerglas < FrappeAuSol | Une plaque de VERGLAS de la Valseuse de givre (Glacier, étape 253), posée au sol (une FrappeAuSol qui dure) : | utilise : TornadeFeu, ZoneElement, ZoneTrainee | utilisé par : mur_glace, phoque_belier, trainee_verglas, valseuse_givre
- `acteurs/effets/poussiere_projection.gd` (360 l.) | PoussiereProjection < Node3D | LA POUSSIÈRE du héros projeté par une poussée (atelier 3D, 30/12/2026, idée « le panache ») : | utilisé par : essai_projete, projection_joueur
- `acteurs/effets/rayon_plasma.gd` (94 l.) | RayonPlasma < Node3D | Le dessin du rayon d'énergie du Blaster (étape 223). | utilise : ModeleEffet | utilisé par : etat_plasma, reflets
- `acteurs/effets/rempart_dalle.gd` (311 l.) | RempartDalle < FrappeAuSol | Le REMPART du Porte-dalle (Ruines, étape 297) : | utilise : PorteDalle | utilisé par : lanceur_sort, porte_dalle, projectile, rangement, shuriken_explosif
- `acteurs/effets/rempart_de_glace.gd` (89 l.) | RempartDeGlace < Node3D | Le REMPART de la Ronde de glace (étape 641, modèle de l'atelier 3D) : | utilisé par : cercle_glace, rangement, valseuse_givre
- `acteurs/effets/rocher_meteore.gd` (106 l.) | RocherMeteore < StaticBody3D | Le rocher laissé par un météore du Roi des cendres (Volcan, étape 239) : | utilisé par : meteore_volcan, pierre_traqueuse
- `acteurs/effets/sablier_attente.gd` (69 l.) | SablierAttente < MeshInstance3D | Le petit SABLIER au-dessus d'une pièce de l'Échiquier qui attend son tour (étape 510) : | scènes : acteurs/effets/sablier_attente.tscn
- `acteurs/effets/sabre_geant.gd` (95 l.) | SabreGeant < Node3D | Le SABRE GÉANT du Ten-Chi-Jin (étape 582, arme de jet) : | utilisé par : technique_ten_chi_jin
- `acteurs/effets/silhouette_couteaux.gd` (138 l.) | SilhouetteCouteaux < FrappeAuSol | La silhouette dessinée au sol par la Lanceuse de couteaux (étape 466) : | utilise : FormeAtelier, MateriauZone | utilisé par : lanceur_couteaux
- `acteurs/effets/silhouette_remanente.gd` (109 l.) | SilhouetteRemanente < Node3D | Une SILHOUETTE du héros (étape 435, idées 2b et 10b de docs/EFFETS_SORTS.md) : | utilise : PoseFigee | utilisé par : aura_electrique, esquive_parfaite, ruee_orage, silhouette_neon, technique_dragon, technique_grace, technique_lotus, technique_rush, technique_ten_chi_jin
- `acteurs/effets/sol_charge.gd` (97 l.) | SolCharge < Node3D | Le « Sol chargé » de Kirin 2 (étape 300) : tous les 2 foudroiements du nuage, une zone de 3 m de diamètre s'électrise sous l'ennemi frappé, pendant quelques secondes. | utilisé par : nuage_kirin, reflets
- `acteurs/effets/sol_tranche.gd` (179 l.) | SolTranche < EffetPonctuel | LE SOL COUPÉ EN DÉS DE PIERRE (étape 582, coup « Meurtre de corbeaux » de l'arme de jet) : | utilise : ImpactChute | utilisé par : corbeau_tranchant | scènes : acteurs/effets/sorts/sol_tranche.tscn
- `acteurs/effets/souffle_givre_loup.gd` (112 l.) | SouffleGivreLoup < Node3D | « Souffle de givre », fait dans l'atelier 3D (modeles/effets/souffle_glace.glb : | scènes : acteurs/ennemis/loup_garou.tscn
- `acteurs/effets/souffle_vent.gd` (138 l.) | SouffleVent < Node3D | Le dessin d'un souffle de vent (étape 191) : la Bourrasque et ses échos. | utilisé par : dame_cierges, imitateur, lanceur_sort, reseau_allies, roi_cendres | scènes : acteurs/effets/sorts/souffle_vent.tscn
- `acteurs/effets/stalactite_givre.gd` (80 l.) | StalactiteGivre < FrappeAuSol | Une STALACTITE de la Valseuse de givre (Glacier, étape 253) : | utilisé par : valseuse_givre
- `acteurs/effets/tornade_feu.gd` (299 l.) | TornadeFeu < Node3D | La Tornade de fuego : une tornade de feu qui tourbillonne sur place et brûle, à chaque seconde, les ennemis qui s'y trouvent. | utilise : AmeliorationTraineeTornade, ModeleEffet, TechniqueEnLAir, ZoneElement | utilisé par : aspiration, combat_joueur, etat_plasma, lanceur_sort, partie, partie_auto, photographe, plaque_verglas, reflets | scènes : acteurs/effets/tornade_feu.tscn
- `acteurs/effets/trace_en_l.gd` (46 l.) | TraceEnL < Node3D | Le L dessiné au sol avant le saut du Destrier (l'Échiquier, étape 513) : | utilisé par : destrier
- `acteurs/effets/trace_glissade.gd` (62 l.) | TraceGlissade < EffetPonctuel | Les deux TRACES DE FREINAGE laissées par la glissade de la Charge du tigre (étape 572) : | scènes : acteurs/effets/sorts/trace_glissade.tscn
- `acteurs/effets/trace_lame.gd` (96 l.) | TraceLame < EffetPonctuel | La TRACE d'un coup d'épée (étape 520, les nouveaux coups de l'épée) : | utilisé par : envol, technique_assaut, technique_croix, technique_dragon, technique_epee, technique_grace, technique_lotus, technique_ten_chi_jin, theatre_coup | scènes : acteurs/effets/sorts/trace_assaut.tscn, acteurs/effets/sorts/trace_bond.tscn, acteurs/effets/sorts/trace_croix.tscn, acteurs/effets/sorts/trace_envol.tscn, acteurs/effets/sorts/trace_grace.tscn, acteurs/effets/sorts/trace_lune.tscn
- `acteurs/effets/trainee_verglas.gd` (17 l.) | TraineeVerglas < PlaqueVerglas | La TRAÎNÉE DE VERGLAS du Phoque-bélier (Glacier, étape 298) : | utilisé par : phoque_belier
- `acteurs/effets/trait_de_rune.gd` (80 l.) | TraitDeRune < MeshInstance3D | L'inscription de runes au sol entre un pylône et l'Écho des Ruines (étape 593, demande du 28/12/2026) : | utilise : StatueEcho | utilisé par : essai_energie, statue_echo | scènes : acteurs/effets/trait_de_rune.tscn
- `acteurs/effets/trait_lumineux.gd` (219 l.) | TraitLumineux < MeshInstance3D | Un trait de lumière entre deux points, qui s'efface très vite :
- `acteurs/effets/typhon_mystique.gd` (212 l.) | TyphonMystique < Node3D | L'effet de l'amélioration « Typhon mystique » (étape 168). | utilise : AmeliorationTyphon, CinematiqueCombinaison, EauTyphon, OrbeEau, SceneCombinaison | utilisé par : amelioration_typhon, essai_typhon, orbe_eau, reflets
- `acteurs/effets/zone_element.gd` (170 l.) | ZoneElement < Area3D | Une zone au sol qui pose un élément sur les ennemis qui s'y trouvent (ex. | utilise : FeuAuSol, ModeleEffet | utilisé par : combat_joueur, essai_livraison, objet_degats_zone, objet_soin_statut, objet_trainee_roulade, partie, partie_auto, plaque_verglas, projectile, reflets, soleil_embrasement, tornade_feu, zone_ronde, zone_trainee | scènes : acteurs/effets/zone_element.tscn
- `acteurs/effets/zone_maudite.gd` (106 l.) | ZoneMaudite < Node3D | Une zone maudite, posée au sol par M le Maudit : | utilise : EsquiveParfaite, MateriauZone | utilisé par : maudit, reseau_allies, reseau_ennemis
- `acteurs/effets/zone_ronde.gd` (80 l.) | ZoneRonde < ZoneElement | Une zone ronde au sol, de n'importe quelle taille (étape 579) : | utilise : FeuAuSol | utilisé par : essai_lot_30, essai_sorts_28, soleil_embrasement | scènes : acteurs/effets/zone_ronde.tscn
- `acteurs/effets/zone_trainee.gd` (95 l.) | ZoneTrainee < ZoneElement | Une traînée au sol en UN seul morceau (étape 227) : | utilise : FeuAuSol | utilisé par : etat_plasma, plaque_verglas | scènes : acteurs/effets/zone_feu_rayon.tscn

### acteurs/ennemis
- `acteurs/ennemis/acrobate.gd` (290 l.) | Acrobate < Ennemi | LES ACROBATES du Cirque des cauchemars (étape 467) : | utilise : Elite, PointsDeVie | scènes : acteurs/ennemis/acrobate.tscn
- `acteurs/ennemis/animation_sonne.gd` (46 l.) | AnimationSonne < RefCounted | L'animation d'un ennemi SONNÉ (étape 511) : une entrée (le bouclier vole en éclats, les chevaux s'écroulent...), puis une boucle (il titube) tant que le statut dure. | utilisé par : destrier, imperatrice, piece_echecs, pion_gladiateur, tour_en_char
- `acteurs/ennemis/anneau_serpent.gd` (185 l.) | AnneauSerpent < Ennemi | Un ANNEAU du corps d'un serpent de braise (Volcan, étape 254) : | utilise : ReactionCoup | utilisé par : barre_break, chasse_ame, corps_serpent, fleche_cataclysme, metamorphose, objet_chute_goutte, projection_ennemi | scènes : acteurs/ennemis/anneau_serpent.tscn
- `acteurs/ennemis/archer.gd` (83 l.) | Archer < Ennemi | Un archer : il garde ses distances. | utilisé par : automate_tireur, illusionniste, lanceur_couteaux, porte_dalle | scènes : acteurs/ennemis/archer.tscn
- `acteurs/ennemis/augure.gd` (138 l.) | Augure < PieceEchecs | L'AUGURE, le Fou blanc de l'Échiquier (étape 512) : | utilise : Camp, LumiereAuSol, PionTombe, Relevement | utilisé par : pion_gladiateur | scènes : acteurs/ennemis/augure.tscn
- `acteurs/ennemis/automate.gd` (51 l.) | Automate < Ennemi | Un AUTOMATE de l'Horlogerie qui se bat au corps à corps (étape 462) : | utilise : Ressort | utilisé par : planetaire | scènes : acteurs/ennemis/garde_cuivre.tscn, acteurs/ennemis/soldat_cle.tscn
- `acteurs/ennemis/automate_tireur.gd` (37 l.) | AutomateTireur < Archer | Un TIREUR À RESSORT de l'Horlogerie (étape 462) : | utilise : Ressort | utilisé par : planetaire
- `acteurs/ennemis/barre_break.gd` (254 l.) | BarreBreak < Node | La BARRE DE BREAK d'un boss (étape 573, demande du 25/12/2026) : | utilise : AnneauSerpent, BarreBoss, CameraSuiveuse, ColereBoss, DisqueExplosion, MainGeante, ObjetForceBreak, TexteEcran | utilisé par : barre_boss, boss, echo_ruines, ennemi, essai_break, essai_lot_30b, essai_valseuse, reaction_coup, reseau_ennemis, ronde_glace, serpent_braises
- `acteurs/ennemis/barre_vie_ennemi.gd` (77 l.) | BarreVieEnnemi < Node3D | Une petite barre de vie au-dessus d'un ennemi (étape 325, demande du 12/12/2026) : | utilise : BarreBoss | utilisé par : echassier, ennemi, photographe
- `acteurs/ennemis/boss.gd` (724 l.) | Boss < Ennemi | Le mini-boss de fin de partie. Il « hérite » de l'ennemi de base (extends Ennemi) : | utilise : BarreBreak, ColereBoss, EntreeBoss, Hud, MainGeante, Maudit | scènes : acteurs/ennemis/boss.tscn
- `acteurs/ennemis/cadran_veuve.gd` (63 l.) | CadranVeuve < MeshInstance3D | Le cadran de LUMIÈRE au sol, sous la Veuve de minuit (étape 506). | utilise : VeuveMinuit | utilisé par : corps_veuve, veuve_minuit
- `acteurs/ennemis/camp.gd` (88 l.) | Camp < RefCounted | Les deux CAMPS de l'Échiquier (étape 510) : les pièces blanches et les pièces noires. | utilisé par : augure, cesar, destrier, deux_mains, gambit, imperatrice, main_geante, photos_echecs, photos_gambit, piece_echecs, piece_geante, piece_glissante, pion_crache, pion_tombe, provocation, sablier_tours, tour_de_jeu, tour_en_char
- `acteurs/ennemis/cesar.gd` (233 l.) | Cesar < PieceEchecs | CÉSAR, le Roi de l'Échiquier (étape 514) : assis sur une litière portée par deux pions, il a peur du héros et s'enfuit. | utilise : Camp, PionGladiateur, PoseFigee, TourDeJeu | utilisé par : projection_ennemi | scènes : acteurs/ennemis/cesar.tscn
- `acteurs/ennemis/chocs_physiques.gd` (26 l.) | ChocsPhysiques < RefCounted | La taille des corps, pour tout ce qui se touche au sol (étape 429). | utilisé par : combat_joueur, projection_ennemi, shuriken_explosif, shuriken_roue, substitution, technique_foo_fighter, technique_grace, technique_harpon, technique_rush, technique_ten_chi_jin, technique_traversee
- `acteurs/ennemis/chute_projetee.gd` (544 l.) | ChuteProjetee < RefCounted | La CHUTE d'un ennemi projeté (étape 457, demande du 22/12/2026 : | utilise : ImpactChute | utilisé par : projection_ennemi, shuriken_explosif, technique_rush, technique_ten_chi_jin, technique_tigre
- `acteurs/ennemis/colere_boss.gd` (344 l.) | ColereBoss < Node3D | La CINÉMATIQUE DE COLÈRE d'un boss (étape 442, demande du 22/12/2026) : | utilise : BarreBoss, CameraSuiveuse, ObscuriteSalle, TexteEcran | utilisé par : barre_break, boss, cinematique_combinaison, corps_gambit, corps_veuve, ronde_glace
- `acteurs/ennemis/corps_gambit.gd` (470 l.) | CorpsGambit < Node3D | LE CORPS DE GAMBIT (étape 527) : une boîte d'échecs qui s'ouvre comme une gueule. | utilise : ColereBoss, FormesVeuve, Gambit | utilisé par : gambit
- `acteurs/ennemis/corps_serpent.gd` (254 l.) | CorpsSerpent < RefCounted | Le CORPS d'un serpent de braise (Volcan, étape 254) : | utilise : AnneauSerpent, EsquiveParfaite | utilisé par : serpent_braises, serpenteau_braises
- `acteurs/ennemis/corps_veuve.gd` (510 l.) | CorpsVeuve < Node3D | LE CORPS DE LA VEUVE DE MINUIT (étape 506) : une montre à gousset géante, une tête aux huit yeux de rubis, et 12 pattes (PattesVeuve). | utilise : CadranVeuve, ColereBoss, FormeAtelier, FormesVeuve, PattesVeuve, VeuveMinuit | utilisé par : grande_aiguille, pattes_veuve, veuve_minuit
- `acteurs/ennemis/coucou.gd` (246 l.) | Coucou < Ennemi | Le COUCOU de l'Horlogerie (étape 463) : une horloge posée contre un mur, qui ne bouge pas. | utilise : BouclierMagique | utilisé par : essai_lot_30b, planetaire, projection_ennemi | scènes : acteurs/ennemis/coucou.tscn
- `acteurs/ennemis/dame_cierges.gd` (677 l.) | DameCierges < Boss | La Dame aux Cierges, second boss de la Crypte (étape 252). | utilise : CiergeDame, CireAuSol, ObscuriteSalle, SouffleVent | scènes : acteurs/ennemis/dame_cierges.tscn
- `acteurs/ennemis/danseuse_givre.gd` (115 l.) | DanseuseGivre < Ennemi | Une DANSEUSE DE GIVRE (étape 636) : la Valseuse en miniature. | utilise : CercleDeGlace | utilisé par : essai_valseuse, ronde_glace | scènes : acteurs/ennemis/danseuse_givre.tscn
- `acteurs/ennemis/destrier.gd` (322 l.) | Destrier < PieceEchecs | Le DESTRIER, le Cavalier noir de l'Échiquier (étape 513) : | utilise : AnimationSonne, AnneauEtendard, Camp, EsquiveParfaite, TraceEnL | utilisé par : projection_ennemi | scènes : acteurs/ennemis/destrier.tscn
- `acteurs/ennemis/deux_mains.gd` (303 l.) | DeuxMains < Boss | LES DEUX MAINS (étape 526), 1er boss de l'Échiquier : | utilise : BarreBoss, Camp, FormesEchecs, Hud, MainGeante, PieceGlissante, PlateauIncline, TourDeJeu | utilisé par : essai_break, main_geante, photos_echecs | scènes : acteurs/ennemis/deux_mains.tscn
- `acteurs/ennemis/diable_en_boite.gd` (213 l.) | DiableEnBoite < Ennemi | Le DIABLE EN BOÎTE du Cirque des cauchemars (étape 483) : | utilisé par : essai_ennemis | scènes : acteurs/ennemis/diable_en_boite.tscn
- `acteurs/ennemis/echassier.gd` (141 l.) | Echassier < Ennemi | L'ÉCHASSIER du Cirque des cauchemars (étape 466) : | utilise : BarreVieEnnemi | utilisé par : projection_ennemi | scènes : acteurs/ennemis/echassier.tscn
- `acteurs/ennemis/echo_ruines.gd` (586 l.) | EchoRuines < Boss | L'Écho des Ruines, second boss des Ruines (étape 251) : | utilise : BarreBreak, DalleLevee, DisqueRicochet, EffetAtelier, LanceurSort, ReactionCoup, StatueEcho | utilisé par : essai_energie, essai_taniere, statue_echo | scènes : acteurs/ennemis/echo_ruines.tscn
- `acteurs/ennemis/elementaire.gd` (77 l.) | Elementaire < Ennemi | Un élémentaire : un ennemi lié à un élément (feu, foudre...). | scènes : acteurs/ennemis/elementaire.tscn
- `acteurs/ennemis/elite.gd` (82 l.) | Elite < RefCounted | Les ennemis d'ÉLITE (étape 248, demande du 09/12/2026 : | utilisé par : acrobate, ennemi, illusionniste, menu_outils, reseau_ennemis, salle
- `acteurs/ennemis/ennemi.gd` (999 l.) | Ennemi < CharacterBody3D | Un ennemi de base : il poursuit le joueur, prépare son attaque (il s'allume et sa zone apparaît au sol : | utilise : AmeliorationReaction, BarreBreak, BarreVieEnnemi, BouclierMagique, CercleApparition, Elite, EsquiveParfaite, GoutteEssence, Intangible, MalusElementaires, ObjetDegatsATerre, ObjetDegatsContreStatut, PieceOr, PointsDeVie, Provocation, ReactionCoup | scènes : acteurs/ennemis/ennemi.tscn
- `acteurs/ennemis/entree_boss.gd` (154 l.) | EntreeBoss < Node3D | L'ENTRÉE THÉÂTRALE des boss (étape 415, demande du 20/12/2026 : | utilise : BarreBoss, CameraSuiveuse, Maudit, ObscuriteSalle, TexteEcran | utilisé par : boss
- `acteurs/ennemis/force_ennemi.gd` (19 l.) | ForceEnnemi < RefCounted | Par combien multiplier les dégâts d'un ennemi (étape 465) : | utilisé par : ame_soeur, buddy, compagnon_amour, joueur
- `acteurs/ennemis/formes_veuve.gd` (36 l.) | FormesVeuve < RefCounted | Deux petites formes de la Veuve de minuit faites en code (étape 506) : | utilisé par : corps_gambit, corps_veuve, rangement
- `acteurs/ennemis/gambit.gd` (727 l.) | Gambit < Boss | GAMBIT, LA BOÎTE AFFAMÉE (étape 527), 2e boss de l'Échiquier : | utilise : Camp, CorpsGambit, EsquiveParfaite, FrappePiece, Hud, ImpactChute, OndeDeChoc, PageEchiquier, PieceEchecs, PionCrache, PionGladiateur, ReactionCoup, SolMouvant, TourDeJeu | utilisé par : corps_gambit, page_echiquier, photos_gambit, pion_crache, projection_ennemi | scènes : acteurs/ennemis/gambit.tscn
- `acteurs/ennemis/grande_aiguille.gd` (318 l.) | GrandeAiguille < Node3D | La GRANDE AIGUILLE de la Veuve de minuit (étape 503, adaptée à l'étape 507) : | utilise : CorpsVeuve, FormeAtelier | utilisé par : veuve_minuit
- `acteurs/ennemis/illusionniste.gd` (302 l.) | Illusionniste < Archer | L'ILLUSIONNISTE du Cirque des cauchemars (étape 466) : | utilise : Elite, PointsDeVie | utilisé par : projection_ennemi | scènes : acteurs/ennemis/illusionniste.tscn
- `acteurs/ennemis/imitateur.gd` (217 l.) | Imitateur < Ennemi | L'IMITATEUR du Cirque des cauchemars (étape 466) : | utilise : CercleCanalisation, EclairImite, SouffleVent | utilisé par : essai_ennemis | scènes : acteurs/ennemis/imitateur.tscn
- `acteurs/ennemis/imperatrice.gd` (238 l.) | Imperatrice < Boss | L'IMPÉRATRICE, la Reine noire et mini-boss de l'Échiquier (étape 513). | utilise : AnimationSonne, Camp, FormeAtelier, LumiereAuSol, PionTombe, Relevement | scènes : acteurs/ennemis/imperatrice.tscn
- `acteurs/ennemis/lanceur_couteaux.gd` (57 l.) | LanceurCouteaux < Archer | La LANCEUSE DE COUTEAUX du Cirque des cauchemars (étape 466), les yeux bandés. | utilise : SilhouetteCouteaux | utilisé par : essai_ennemis | scènes : acteurs/ennemis/lanceur_couteaux.tscn
- `acteurs/ennemis/main_geante.gd` (739 l.) | MainGeante < Ennemi | UNE DES DEUX MAINS (étape 526, boss de l'Échiquier) : | utilise : Camp, CercleCanalisation, CorpsTransparent, DeuxMains, FormesEchecs, FrappePiece, OndeDeChoc, PieceEchecs, PieceGeante, PionGladiateur, PionTombe, Relevement | utilisé par : barre_break, boss, chasse_ame, deux_mains, essai_break, fleche_cataclysme, objet_chute_goutte, photos_echecs, projection_ennemi | scènes : acteurs/ennemis/main_geante.tscn
- `acteurs/ennemis/marche_noir_boss.gd` (718 l.) | MarcheNoirBoss < Boss | LE MARCHÉ NOIR (étape 407), le boss du CIRQUE DES CAUCHEMARS (étape 475, fiche donnees/salles/cirque/boss.tres), le dernier combat de la partie. | utilise : BarreBoss, KirinMarcheNoir, LanceurSort, MiseEnSceneMarcheNoir, MurPierre, PierreTraqueuse, TirageVedette | utilisé par : essai_images, mise_en_scene_marche_noir, projection_ennemi | scènes : acteurs/ennemis/marche_noir_boss.tscn
- `acteurs/ennemis/maudit.gd` (660 l.) | Maudit < Boss | M le Maudit : un boss qui surgit parfois quand on veut quitter une salle (voir partie.gd). | utilise : CercleApparition, EclipseMaudite, FaucheMaudite, GueuleMaudite, Hud, TexteEcran, ZoneMaudite | utilisé par : barre_boss, boss, entree_boss, essai_lot_30, essai_maudit, fauche_maudite, gueule_maudite, objet_force_break, partie, reseau | scènes : acteurs/ennemis/maudit.tscn
- `acteurs/ennemis/miroir_givre.gd` (115 l.) | MiroirGivre < Ennemi | Un Miroir de givre, posé par la Valseuse de givre (Glacier, étape 253). | utilisé par : essai_miroirs, metamorphose, projection_ennemi, ronde_glace, valseuse_givre | scènes : acteurs/ennemis/miroir_givre.tscn
- `acteurs/ennemis/mise_en_scene_marche_noir.gd` (407 l.) | MiseEnSceneMarcheNoir < Node3D | La MISE EN SCÈNE du combat contre le Marché noir (étapes 409 et suivantes, demande du 19/12/2026 : | utilise : CameraSuiveuse, CercleCanalisation, DisqueExplosion, KirinMarcheNoir, MarcheNoirBoss, ObscuriteSalle, TexteEcran | utilisé par : marche_noir_boss
- `acteurs/ennemis/necromancien.gd` (110 l.) | Necromancien < Ennemi | Le nécromancien (Crypte) : il n'attaque pas lui-même. | scènes : acteurs/ennemis/necromancien.tscn
- `acteurs/ennemis/pattes_veuve.gd` (304 l.) | PattesVeuve < Node3D | Les 12 PATTES de la Veuve de minuit (étape 506) : | utilise : CorpsVeuve | utilisé par : corps_veuve
- `acteurs/ennemis/phoque_belier.gd` (233 l.) | PhoqueBelier < Ennemi | Le PHOQUE-BÉLIER (Glacier, étape 298) : un gros phoque à cornes de bélier (modèle fait dans l'atelier 3D). | utilise : PlaqueVerglas, TraineeVerglas | scènes : acteurs/ennemis/phoque_belier.tscn
- `acteurs/ennemis/piece_echecs.gd` (105 l.) | PieceEchecs < Ennemi | Une PIÈCE de l'Échiquier (étape 511) : la base du Pion gladiateur, de la Tour en char, de l'Augure, du Destrier et de César. | utilise : AnimationSonne, Camp, PionTombe | utilisé par : augure, cesar, destrier, gambit, main_geante, photos_gambit, pion_gladiateur, pion_tombe, tour_en_char
- `acteurs/ennemis/pion_gladiateur.gd` (310 l.) | PionGladiateur < PieceEchecs | Le PION GLADIATEUR (l'Échiquier, étape 511) : un glaive, et un GRAND BOUCLIER. | utilise : AnimationSonne, Augure, PionTombe | utilisé par : cesar, essai_ennemis, gambit, main_geante, page_echiquier, photos_echecs, photos_gambit, projection_ennemi, protection_ennemi | scènes : acteurs/ennemis/pion_gladiateur.tscn
- `acteurs/ennemis/pion_tombe.gd` (72 l.) | PionTombe < Node3D | La place où un PION est tombé (étape 511). L'Augure et l'Impératrice peuvent l'y RELEVER : | utilise : Camp, PieceEchecs | utilisé par : augure, imperatrice, main_geante, piece_echecs, pion_gladiateur, relevement
- `acteurs/ennemis/planetaire.gd` (187 l.) | Planetaire < AutomateTireur | Le PLANÉTAIRE, le magicien de l'Horlogerie (étape 481) : | utilise : Automate, BouclierMagique, CercleCanalisation, Coucou | scènes : acteurs/ennemis/planetaire.tscn
- `acteurs/ennemis/porte_dalle.gd` (327 l.) | PorteDalle < Ennemi | Le PORTE-DALLE (Ruines, étape 297) : une boule de poils noire aux yeux jaunes, cachée derrière une grande dalle de pierre (modèle fait dans l'atelier 3D). | utilise : Archer, RempartDalle | utilisé par : protection_ennemi, rempart_dalle | scènes : acteurs/ennemis/porte_dalle.tscn
- `acteurs/ennemis/projection_ennemi.gd` (522 l.) | ProjectionEnnemi < Node | Un ennemi PROJETÉ (étape 406, demande du 19/12/2026), pareil pour TOUS les ennemis : | utilise : AnneauSerpent, Cesar, ChocsPhysiques, ChuteProjetee, Coucou, Destrier, Echassier, EnLAir, Gambit, Illusionniste, MainGeante, MarcheNoirBoss, MiroirGivre, ObjetEssencePoursuite, ObjetProjectionEnChaine, PionGladiateur
- `acteurs/ennemis/protection_ennemi.gd` (27 l.) | ProtectionEnnemi < RefCounted | Cet ennemi est-il derrière un BOUCLIER en ce moment ? (étape 592, demande du 28/12/2026) RÈGLE : | utilise : BouclierMagique, PionGladiateur, PorteDalle, RoiDesCendres | utilisé par : en_l_air, essai_danaides, essai_energie, essai_valseuse, fleche_cataclysme, objet_chute_goutte, projection_ennemi, technique_harpon
- `acteurs/ennemis/reaction_coup.gd` (362 l.) | ReactionCoup < Node | Comment un ennemi ACCUSE un coup (étape 401, demande du 18/12/2026), pareil pour TOUS les ennemis (Ennemi.recevoir_coup appelle ReactionCoup.reagir) : | utilise : BarreBreak, ObjetSoinSpeciale, SolMouvant | utilisé par : anneau_serpent, echo_ruines, effet_touche, ennemi, gambit, veuve_minuit
- `acteurs/ennemis/relevement.gd` (37 l.) | Relevement < RefCounted | RELEVER un pion tombé (étape 512) : les deux cercles de la canalisation, sous le lanceur et là où le pion est tombé, et le pion qui se remet debout. | utilise : CercleCanalisation, PionTombe | utilisé par : augure, imperatrice, main_geante
- `acteurs/ennemis/remonteur.gd` (153 l.) | Remonteur < Ennemi | Le REMONTEUR de l'Horlogerie (étape 463) : un petit mécanicien qui ne se bat pas. | utilise : CercleCanalisation, Ressort | scènes : acteurs/ennemis/remonteur.tscn
- `acteurs/ennemis/ressort.gd` (202 l.) | Ressort < Node3D | Le RESSORT d'un automate de l'Horlogerie (étape 462, idée gardée par la personne : | utilisé par : automate, automate_tireur, remonteur | scènes : acteurs/ennemis/garde_cuivre.tscn, acteurs/ennemis/planetaire.tscn, acteurs/ennemis/soldat_cle.tscn
- `acteurs/ennemis/roi_cendres.gd` (559 l.) | RoiDesCendres < Boss | Le Roi des cendres, boss du Volcan (étape 239) : | utilise : FissureLave, GeyserFeu, MareeLave, MeteoreVolcan, SouffleVent | utilisé par : essai_energie, photographe, projection_ennemi, protection_ennemi | scènes : acteurs/ennemis/roi_cendres.tscn
- `acteurs/ennemis/ronde_glace.gd` (255 l.) | RondeDeGlace < RefCounted | La RONDE DE GLACE de la Valseuse de givre (étape 636, idée de la personne, 30/12/2026) : | utilise : BarreBreak, CercleDeGlace, ColereBoss, DanseuseGivre, MiroirGivre, MurGlace, ValseuseGivre | utilisé par : cercle_glace, essai_valseuse, valseuse_givre
- `acteurs/ennemis/serpent_braises.gd` (570 l.) | SerpentBraises < Boss | Le Serpent des braises, second boss du Volcan (étape 254) : | utilise : BarreBreak, CorpsSerpent, MareSerpent, PointsDeVie | utilisé par : projection_ennemi | scènes : acteurs/ennemis/serpent_braises.tscn
- `acteurs/ennemis/serpenteau_braises.gd` (133 l.) | SerpenteauBraises < Ennemi | Le SERPENTEAU (Volcan, étape 254) : la moitié arrière du Serpent des braises, qui s'en détache quand il s'énerve (SerpentBraises._se_diviser). | utilise : CorpsSerpent, MareSerpent | scènes : acteurs/ennemis/serpenteau_braises.tscn
- `acteurs/ennemis/spectre.gd` (40 l.) | Spectre < Ennemi | Le Spectre de la Crypte : un fantôme en robe à capuche (modèle de l'étape 327). | scènes : acteurs/ennemis/spectre.tscn
- `acteurs/ennemis/squelette_calcine.gd` (46 l.) | SqueletteCalcine < Ennemi | Le Squelette calciné (Volcan, étape 238) : un squelette noirci par le feu, dont les coups brûlent. | utilise : ExplosionCalcinee | scènes : acteurs/ennemis/squelette_calcine.tscn
- `acteurs/ennemis/statue_echo.gd` (139 l.) | StatueEcho < Ennemi | Un PYLÔNE d'écho (avant : « statue »), posé par l'Écho des Ruines (étape 251). | utilise : EchoRuines, Eclair, TraitDeRune | utilisé par : echo_ruines, essai_taniere, metamorphose, projection_ennemi, trait_de_rune | scènes : acteurs/ennemis/statue_echo.tscn
- `acteurs/ennemis/tour_en_char.gd` (176 l.) | TourEnChar < PieceEchecs | La TOUR EN CHAR (l'Échiquier, étape 512) : une tour d'échecs debout dans un char romain, tirée par deux cavaliers. | utilise : AnimationSonne, Camp | scènes : acteurs/ennemis/tour_en_char.tscn
- `acteurs/ennemis/valseuse_givre.gd` (730 l.) | ValseuseGivre < Boss | La Valseuse de givre, second boss du Glacier (étape 253) : | utilise : BlizzardValseuse, EclatGivre, Hud, MiroirGivre, MurGlace, PlaqueVerglas, RempartDeGlace, RondeDeGlace, StalactiteGivre | utilisé par : cercle_glace, essai_miroirs, essai_valseuse, ronde_glace | scènes : acteurs/ennemis/valseuse_givre.tscn
- `acteurs/ennemis/vampire.gd` (410 l.) | Vampire < Boss | Le Vampire, boss de la Crypte. Il hérite du boss (Boss) : | utilise : BrumeVampire, CercleApparition, NueeVampire | utilisé par : essai_personnages | scènes : acteurs/ennemis/vampire.tscn
- `acteurs/ennemis/veuve_minuit.gd` (955 l.) | VeuveMinuit < Boss | LA VEUVE DE MINUIT, le boss de l'Horlogerie (étapes 506 à 508, choisie par la personne le 23/12/2026) : | utilise : CadranVeuve, CercleApparition, CorpsVeuve, DisqueExplosion, GrandeAiguille, ImpactChute, PatteAuSol, ReactionCoup, SolMouvant | utilisé par : cadran_veuve, corps_veuve, essai_break, photos_veuve, projection_ennemi | scènes : acteurs/ennemis/veuve_minuit.tscn

### acteurs/joueur
- `acteurs/joueur/coequipier.gd` (180 l.) | Coequipier < Node3D | Le héros d'un autre joueur, vu dans notre hub (coop, étape 302). | utilise : ProjectionJoueur | utilisé par : aura_electrique, lanceur_sort, reseau, reseau_allies, reseau_base
- `acteurs/joueur/combat_joueur.gd` (992 l.) | CombatJoueur < Node3D | Gère les attaques du joueur avec l'arme équipée : | utilise : CatalogueArmes, ChocsPhysiques, LanceurSort, ParcheminExplosif, SpecialeOfferte, TechniqueCoup, TornadeFeu, VisuelArc, ZoneElement | scènes : acteurs/joueur/joueur.tscn
- `acteurs/joueur/corps_elastique.gd` (85 l.) | CorpsElastique < RefCounted | Le corps ÉLASTIQUE du héros (étape 486, demande du 23/12/2026) : | utilisé par : joueur
- `acteurs/joueur/endurance.gd` (207 l.) | Endurance < Node | L'ÉNERGIE du héros (étape 594, demande du 28/12/2026) : | utilise : EsquiveParfaite, ObjetSoinSpeciale, SpecialeOfferte | utilisé par : barre_endurance, commandes_tactiles, essai_energie, joueur, textes_armes | scènes : acteurs/joueur/joueur.tscn

### acteurs/joueur/epee
- `acteurs/joueur/epee/technique_assaut.gd` (114 l.) | TechniqueAssaut < TechniqueEpee | Assaut aérien (étape 520, épée) : le héros fonce de 2,5 m, donne deux coups de pied qui soulèvent les ennemis devant lui (statut « En l'air », 1 m pour les deux), puis un grand coup d'épée q | utilise : TechniqueEnLAir, TraceLame | scènes : acteurs/joueur/epee/assaut.tscn
- `acteurs/joueur/epee/technique_bond.gd` (106 l.) | TechniqueBond < TechniqueEpee | Un BOND pendant la préparation du coup, et l'épée s'abat à l'atterrissage (étape 520) : | utilise : EntailleSol, ImpactChute | scènes : acteurs/joueur/epee/coup_bondissant.tscn, acteurs/joueur/epee/fend_terre.tscn
- `acteurs/joueur/epee/technique_croix.gd` (46 l.) | TechniqueCroix < TechniqueEpee | X (étape 520, épée) : deux coups croisés. | utilise : TraceLame | scènes : acteurs/joueur/epee/croix.tscn
- `acteurs/joueur/epee/technique_epee.gd` (75 l.) | TechniqueEpee < TechniqueCoup | La base des coups d'épée de l'étape 520 (demande du 24/12/2026) : | utilise : TraceLame | utilisé par : technique_assaut, technique_bicyclette, technique_bond, technique_croix, technique_dragon, technique_grace, technique_harpon, technique_poing_eclair, technique_rush, technique_traversee, technique_vrille | scènes : acteurs/joueur/epee/demi_lune.tscn
- `acteurs/joueur/epee/technique_grace.gd` (292 l.) | TechniqueGrace < TechniqueEpee | COUP DE GRÂCE (étape 520, la spéciale de l'épée, demande du 24/12/2026) : | utilise : ChocsPhysiques, ImpactChute, LanceurSort, SilhouetteRemanente, TraceLame | scènes : acteurs/joueur/epee/coup_de_grace.tscn
- `acteurs/joueur/epee/technique_harpon.gd` (215 l.) | TechniqueHarpon < TechniqueEpee | Harpon de lame (étape 520, épée) : le héros LANCE son épée, retenue par une chaîne, droit devant lui jusqu'à 7 m. | utilise : ChocsPhysiques, LameHarpon, ProtectionEnnemi | scènes : acteurs/joueur/epee/harpon.tscn
- `acteurs/joueur/epee/technique_traversee.gd` (102 l.) | TechniqueTraversee < TechniqueEpee | TRAVERSÉE (épée ; refaite à l'étape 547, demande du 24/12/2026) : | utilise : ChocsPhysiques | scènes : acteurs/joueur/epee/traversee.tscn
- `acteurs/joueur/epee/technique_vrille.gd` (42 l.) | TechniqueVrille < TechniqueEpee | Saut en vrille (étapes 432 et 529, épée) : le héros bondit de 5 m en tournoyant. | scènes : acteurs/joueur/epee/vrille.tscn

### acteurs/joueur
- `acteurs/joueur/esquive_parfaite.gd` (114 l.) | EsquiveParfaite < Node3D | L'ESQUIVE PARFAITE (étape 617, demande du 30/12/2026) : | utilise : SilhouetteRemanente, TexteEcran | utilisé par : corps_serpent, destrier, endurance, ennemi, frappe_au_sol, gambit, joueur, onde_de_choc, piece_glissante, projectile, roulade, zone_maudite
- `acteurs/joueur/geste_charge.gd` (55 l.) | GesteCharge < RefCounted | Le geste du héros pendant qu'il CHARGE l'attaque chargée (étape 431) : | utilisé par : joueur
- `acteurs/joueur/intangible.gd` (34 l.) | Intangible < RefCounted | Le héros INTANGIBLE pendant ses combos d'arme (étape 579) : | utilisé par : ennemi, joueur

### acteurs/joueur/jet
- `acteurs/joueur/jet/technique_corbeaux.gd` (141 l.) | TechniqueCorbeaux < TechniqueCoup | MEURTRE DE CORBEAUX (étape 582, coup de l'arme de jet, demande du 28/12/2026) : | utilise : CorbeauTranchant | scènes : acteurs/joueur/jet/corbeaux.tscn
- `acteurs/joueur/jet/technique_double_shuriken.gd` (94 l.) | TechniqueDoubleShuriken < TechniqueCoup | Shuriken explosif (arme de jet, refait à l'étape 563) : | utilise : ShurikenExplosif | scènes : acteurs/joueur/jet/double_shuriken.tscn
- `acteurs/joueur/jet/technique_ten_chi_jin.gd` (280 l.) | TechniqueTenChiJin < TechniqueCoup | TEN-CHI-JIN (« ciel, terre, homme » en japonais ; | utilise : ChocsPhysiques, ChuteProjetee, CoupeEcran, EntailleSol, ImpactChute, KunaiCiel, SabreGeant, ShurikenRoue, SilhouetteRemanente, TraceLame | utilisé par : essai_ten_chi_jin | scènes : acteurs/joueur/jet/ten_chi_jin.tscn

### acteurs/joueur
- `acteurs/joueur/joueur.gd` (816 l.) | Joueur < CharacterBody3D | Le personnage contrôlé par le joueur : il se déplace, se tourne dans la direction où il marche (c'est là qu'il attaque), encaisse les coups et peut mourir. | utilise : BouclierAme, CorpsElastique, CoupsElementaires, EffetSoin, EffetSort, Endurance, EsquiveParfaite, Experience, ForceEnnemi, GesteCharge, Intangible, LanceurSort, PointsDeVie, ProjectionJoueur, RafaleTenue, Roulade | scènes : acteurs/joueur/joueur.tscn
- `acteurs/joueur/joueur_distant.gd` (77 l.) | JoueurDistant < CharacterBody3D | Sur le SERVEUR de coop (PC B) seulement : la « doublure » d'un joueur connecté, placée là où son téléphone dit qu'il est. | utilisé par : cercle_glace, portail, reseau_allies, reseau_ennemis
- `acteurs/joueur/lanceur_sort.gd` (495 l.) | LanceurSort < Node3D | Le sort du joueur (un seul à la fois), lancé avec le bouton « sort » (L, molette de la souris, RB). | utilise : BilanCoop, Buddy, CatalogueSorts, Coequipier, EffetAtelier, EffetSort, NiveauxDeSort, ObjetDureeBonusSorts, RempartDalle, SouffleVent, TornadeFeu, VisuelArc | utilisé par : ame_soeur, buddy, canalisation_loved, cinematique_combinaison, combat_joueur, compagnon_amour, echo_ruines, eclipse_maudite, effet_sort, etat_plasma, fete_buddy, fleche_cataclysme, icone_sort, joueur, loterie, marche_noir_boss, objet_projection_en_chaine, parieur, pouvoirs_buddy, retours_invocations, rouquine, ruee_buddy, technique_grace, vol_de_carte | scènes : acteurs/joueur/joueur.tscn
- `acteurs/joueur/projection_joueur.gd` (349 l.) | ProjectionJoueur < RefCounted | Les attaques de POUSSÉE des ennemis (étape 295, demande du 18/12/2026) : | utilise : PoussiereProjection | utilisé par : coequipier, joueur, menu_outils
- `acteurs/joueur/rafale_tenue.gd` (60 l.) | RafaleTenue < Node | La Rafale du Taijutsu TENUE longtemps (étape 626, demande du 30/12/2026). | utilisé par : joueur
- `acteurs/joueur/roulade.gd` (160 l.) | Roulade < Node | L'esquive du joueur : une roulade rapide dans la direction des commandes (ou droit devant si on ne touche à rien). | utilise : EsquiveParfaite | utilisé par : commandes_tactiles, joueur | scènes : acteurs/joueur/joueur.tscn
- `acteurs/joueur/speciale_offerte.gd` (26 l.) | SpecialeOfferte < RefCounted | Les utilisations GRATUITES de l'attaque spéciale (étape 518, demande du 24/12/2026), données par l'objet Essence de poursuite. | utilisé par : combat_joueur, endurance, essai_nouveautes, objet_essence_poursuite
- `acteurs/joueur/substitution.gd` (134 l.) | Substitution < RefCounted | La « Substitution », une spéciale de l'arme de jet (étape 244, demande du 08/12/2026), la technique des ninjas : | utilise : ChocsPhysiques, ParcheminExplosif | utilisé par : attaque, eclat_givre, ennemi, etoile_filante, joueur, scenes_des_coups

### acteurs/joueur/taijutsu
- `acteurs/joueur/taijutsu/choc_taijutsu.gd` (58 l.) | ChocTaijutsu < Node | Un ennemi projeté par le Taijutsu (étape 419) qui percute un AUTRE ennemi pendant son vol : | utilisé par : technique_projection
- `acteurs/joueur/taijutsu/marque_rappel.gd` (112 l.) | MarqueRappel < Node3D | La MARQUE DE RAPPEL (étape 417, spéciale de base du Taijutsu) : | utilisé par : reflets, technique_rappel
- `acteurs/joueur/taijutsu/technique_balayage.gd` (41 l.) | TechniqueBalayage < TechniqueCoup | BALAYAGE LUNAIRE (étape 597, effet de l'atelier 3D livré le 28/12/2026) : | utilise : EffetAtelier | utilisé par : technique_poursuite | scènes : acteurs/joueur/taijutsu/balayage.tscn
- `acteurs/joueur/taijutsu/technique_bicyclette.gd` (237 l.) | TechniqueBicyclette < TechniqueEpee | Bicyclette (étape 554, Taijutsu, demande du 25/12/2026 : | utilise : EnLAir, TechniqueEnLAir | scènes : acteurs/joueur/taijutsu/bicyclette.tscn
- `acteurs/joueur/taijutsu/technique_dragon.gd` (126 l.) | TechniqueDragon < TechniqueEpee | Dragon levant (étape 554, Taijutsu, demande du 25/12/2026 : | utilise : EffetAtelier, ImpactChute, SilhouetteRemanente, TechniqueEnLAir, TraceLame | scènes : acteurs/joueur/taijutsu/dragon_levant.tscn
- `acteurs/joueur/taijutsu/technique_en_l_air.gd` (38 l.) | TechniqueEnLAir < TechniqueCoup | Uppercut céleste (étape 419, Taijutsu) : chaque ennemi touché est lancé EN L'AIR (statut « En l'air » : | utilisé par : en_l_air, envol, essai_cout_des_coups, essai_energie, essai_livraison, essai_rush, essai_ten_chi_jin, shuriken_roue, shuriken_toupie, technique_assaut, technique_bicyclette, technique_dragon, technique_poing_eclair, tornade_feu | scènes : acteurs/joueur/taijutsu/uppercut.tscn
- `acteurs/joueur/taijutsu/technique_foo_fighter.gd` (322 l.) | TechniqueFooFighter < TechniqueCoup | FOO FIGHTER (étape 521, demande du 24/12/2026 ; | utilise : CameraSuiveuse, ChocsPhysiques, ImpactChute | scènes : acteurs/joueur/taijutsu/foo_fighter.tscn
- `acteurs/joueur/taijutsu/technique_lotus.gd` (363 l.) | TechniqueLotus < TechniqueCoup | LOTUS (étape 555, spéciale du Taijutsu, demande du 25/12/2026, d'après la « fleur du lotus » d'un manga) : | utilise : CameraSuiveuse, EffetAtelier, EnLAir, ImpactChute, ModeleEffet, SilhouetteRemanente, TraceLame | scènes : acteurs/joueur/taijutsu/lotus.tscn
- `acteurs/joueur/taijutsu/technique_pied_volant.gd` (112 l.) | TechniquePiedVolant < TechniqueCoup | Pied volant (étape 420, Taijutsu) : le héros BONDIT en avant (5,5 m au plus) vers l'ennemi devant lui. | scènes : acteurs/joueur/taijutsu/pied_volant.tscn
- `acteurs/joueur/taijutsu/technique_poing_canon.gd` (64 l.) | TechniquePoingCanon < TechniqueCoup | Poing-canon (étape 582, Taijutsu, demande du 28/12/2026) : | scènes : acteurs/joueur/taijutsu/poing_canon.tscn
- `acteurs/joueur/taijutsu/technique_poing_eclair.gd` (91 l.) | TechniquePoingEclair < TechniqueEpee | Poing éclair (étape 554, Taijutsu, demande du 25/12/2026 : | utilise : EffetAtelier, TechniqueEnLAir | scènes : acteurs/joueur/taijutsu/poing_eclair.tscn
- `acteurs/joueur/taijutsu/technique_poursuite.gd` (84 l.) | TechniquePoursuite < TechniqueBalayage | POURSUITE LUNAIRE (étape 430, 3e spéciale du Taijutsu, demande du 21/12/2026) : | utilise : EffetAtelier, SilhouetteNeon | scènes : acteurs/joueur/taijutsu/poursuite.tscn
- `acteurs/joueur/taijutsu/technique_projection.gd` (24 l.) | TechniqueProjection < TechniqueCoup | Retourné acrobatique (étape 419, Taijutsu) : le coup PROJETTE l'ennemi (réglage « Projection » de l'attaque, voir ProjectionEnnemi). | utilise : ChocTaijutsu | scènes : acteurs/joueur/taijutsu/retourne.tscn
- `acteurs/joueur/taijutsu/technique_rappel.gd` (51 l.) | TechniqueRappel < TechniqueCoup | La spéciale de base du Taijutsu (étape 417, idée de la personne) : | utilise : MarqueRappel | scènes : acteurs/joueur/taijutsu/rappel.tscn
- `acteurs/joueur/taijutsu/technique_rush.gd` (339 l.) | TechniqueRush < TechniqueEpee | RUSH (étape 565, demande du 25/12/2026, Taijutsu) : | utilise : ChocsPhysiques, ChuteProjetee, EnLAir, ImpactChute, SilhouetteRemanente | utilisé par : technique_tigre | scènes : acteurs/joueur/taijutsu/rush.tscn
- `acteurs/joueur/taijutsu/technique_tigre.gd` (102 l.) | TechniqueTigre < TechniqueRush | CHARGE DU TIGRE (étape 572, demande du 25/12/2026, Taijutsu) : | utilise : ChuteProjetee, EffetAtelier, ImpactChute | scènes : acteurs/joueur/taijutsu/charge_tigre.tscn

### acteurs/joueur
- `acteurs/joueur/technique_coup.gd` (223 l.) | TechniqueCoup < Node3D | Ce qu'un coup du héros fait EN PLUS de ses réglages (étape 417, arme Taijutsu) : | utilisé par : combat_joueur, projection_ennemi, technique_balayage, technique_corbeaux, technique_double_shuriken, technique_en_l_air, technique_epee, technique_foo_fighter, technique_lotus, technique_pied_volant, technique_poing_canon, technique_projection, technique_rappel, technique_ten_chi_jin

### acteurs/mannequin
- `acteurs/mannequin/mannequin.gd` (49 l.) | - < StaticBody3D | Un mannequin d'entraînement : il encaisse les coups sans jamais tomber, affiche chaque dégât et le total de la dernière série de coups. | scènes : acteurs/mannequin/mannequin.tscn

### acteurs/pnj
- `acteurs/pnj/collectionneuse.gd` (20 l.) | - < StaticBody3D | La Collectionneuse, un personnage (PNJ) du hub. | utilise : Interactif, MenuCollection | scènes : acteurs/pnj/collectionneuse.tscn

### acteurs/pnj/danaides
- `acteurs/pnj/danaides/bassin_danaides.gd` (291 l.) | BassinDanaides < Node3D | Le décor du Repos des Danaïdes (étape 549, demande du 24/12/2026), fait en code : | scènes : acteurs/pnj/danaides/repos_danaides.tscn
- `acteurs/pnj/danaides/repos_danaides.gd` (126 l.) | - < StaticBody3D | Le REPOS DES DANAÏDES (étape 549, demande du 24/12/2026) : | utilise : BoiteDialogue, Interactif, PersonnageAntichambre | scènes : acteurs/pnj/danaides/repos_danaides.tscn

### acteurs/pnj
- `acteurs/pnj/doxe.gd` (102 l.) | - < StaticBody3D | Doxe, le marchand de la salle d'entrée (l'antichambre, avant le donjon ; | utilise : BoiteDialogue, CatalogueBonus, Interactif, PersonnageAntichambre | scènes : acteurs/pnj/doxe.tscn
- `acteurs/pnj/face_roue.gd` (188 l.) | FaceRoue < Control | La face de la grande roue de la Loterie (étape 273, fluidité) : | utilisé par : roue_loterie
- `acteurs/pnj/frere_de_sang.gd` (115 l.) | - < StaticBody3D | Le Frère de sang, le personnage de la salle du même nom (salle spéciale rare, comme le Parieur). | utilise : BoiteDialogue, Hud, Interactif | scènes : acteurs/pnj/frere_de_sang.tscn
- `acteurs/pnj/interactif.gd` (69 l.) | Interactif < Node3D | Un point d'interaction réutilisable (scène interaction.tscn) : | utilisé par : coffre, collectionneuse, doxe, frere_de_sang, loterie, maitre_armes, marche_noir, panneau_nouveautes, para, parieur, repos_danaides, shopper, voyageur, zango | scènes : acteurs/pnj/interaction.tscn
- `acteurs/pnj/loterie.gd` (238 l.) | - < Node3D | La salle de la Loterie (étape 200, demande du 05/12/2026) : | utilise : BoiteDialogue, Hud, Interactif, LanceurSort, RoueLoterie, SpectacleLoterie | scènes : acteurs/pnj/loterie.tscn
- `acteurs/pnj/maitre_armes.gd` (57 l.) | - < StaticBody3D | Le maître d'armes, un personnage (PNJ) du hub. | utilise : Interactif, MenuArmes | scènes : acteurs/pnj/maitre_armes.tscn
- `acteurs/pnj/marche_noir.gd` (97 l.) | - < StaticBody3D | Le Shopper du marché noir (étape 196, demande du 05/12/2026) : | utilise : BoiteDialogue, Hud, Interactif | scènes : acteurs/pnj/marche_noir.tscn
- `acteurs/pnj/modele_parieur.gd` (37 l.) | ModeleParieur < ModelePnj | Le modèle 3D du Parieur (atelier 3D, étape 639) : | utilisé par : parieur | scènes : acteurs/pnj/parieur.tscn
- `acteurs/pnj/modele_pnj.gd` (51 l.) | ModelePnj < Node3D | Le modèle 3D d'un personnage du hub (étape 479, demande du 23/12/2026) : | utilisé par : modele_parieur, modele_shopper, zango | scènes : acteurs/pnj/collectionneuse.tscn, acteurs/pnj/maitre_armes.tscn, acteurs/pnj/voyageur.tscn, acteurs/pnj/zango.tscn
- `acteurs/pnj/modele_shopper.gd` (71 l.) | ModeleShopper < ModelePnj | Le modèle 3D du Shopper (atelier 3D, étape 640) : | utilise : Hud | utilisé par : essai_personnages, shopper | scènes : acteurs/pnj/shopper.tscn
- `acteurs/pnj/para.gd` (47 l.) | - < StaticBody3D | Para, le héraut de la salle d'entrée (l'antichambre, avant le donjon ; | utilise : BoiteDialogue, Interactif, PersonnageAntichambre | scènes : acteurs/pnj/para.tscn
- `acteurs/pnj/parieur.gd` (363 l.) | Parieur < StaticBody3D | Le Parieur, le personnage de la salle du même nom. | utilise : BoiteDialogue, Hud, Interactif, LanceurSort, ModeleParieur | utilisé par : essai_personnages, reseau_allies, zango | scènes : acteurs/pnj/parieur.tscn
- `acteurs/pnj/personnage_antichambre.gd` (16 l.) | PersonnageAntichambre < RefCounted | Ce que Para et Doxe (les personnages de l'antichambre, étape 249) ont en commun : | utilisé par : doxe, para, repos_danaides
- `acteurs/pnj/roue_loterie.gd` (258 l.) | RoueLoterie < StaticBody3D | La grande roue de la Loterie (étape 200 ; refaite à l'étape 519, demande du 24/12/2026 : | utilise : FaceRoue, TheatreLoterie | utilisé par : loterie, photos_nouveautes, spectacle_loterie | scènes : acteurs/pnj/loterie.tscn
- `acteurs/pnj/shopper.gd` (42 l.) | - < StaticBody3D | Le Shopper, un marchand qui apparaît parfois quand une salle est terminée (jamais chez le mini-boss). | utilise : CatalogueBonus, Hud, Interactif, ModeleShopper | scènes : acteurs/pnj/shopper.tscn
- `acteurs/pnj/spectacle_loterie.gd` (88 l.) | SpectacleLoterie < Node3D | Ce qui se passe AUTOUR de la roue pendant un tirage de la Loterie (étape 519) : | utilise : CameraSuiveuse, ObscuriteSalle, RoueLoterie, TexteEcran | utilisé par : loterie
- `acteurs/pnj/theatre_loterie.gd` (471 l.) | TheatreLoterie < Node3D | Le petit THÉÂTRE qui entoure la grande roue de la Loterie (étape 519, demande du 24/12/2026 : | utilisé par : roue_loterie
- `acteurs/pnj/voyageur.gd` (32 l.) | - < StaticBody3D | Le Voyageur D.D, un personnage du hub. Il montre tous les objets du jeu (ceux des trésors) : | utilise : CatalogueBonus, Interactif, ListeVoyageur | scènes : acteurs/pnj/voyageur.tscn
- `acteurs/pnj/zango.gd` (196 l.) | - < StaticBody3D | Zango le Dozo, un personnage du hub. Deux onglets : | utilise : BoiteDialogue, CatalogueTenues, Interactif, Lexique, ModelePnj, Monde, Parieur, PointsDeVie, TypeSalle | scènes : acteurs/pnj/zango.tscn

### acteurs/projectiles
- `acteurs/projectiles/bourrasque_onde.gd` (95 l.) | BourrasqueOnde < Node3D | Le dessin de l'Onde tranchante de l'épée (étape 539, atelier 3D : | utilise : ModeleEffet | utilisé par : projectile, projectile_distant, reseau_allies | scènes : acteurs/projectiles/onde_tranchante.tscn
- `acteurs/projectiles/corbeau_tranchant.gd` (128 l.) | CorbeauTranchant < Projectile | Un corbeau du « Meurtre de corbeaux » (étape 582, coup de l'arme de jet, demande du 28/12/2026). | utilise : FormeCorbeau, SolTranche | utilisé par : technique_corbeaux | scènes : acteurs/projectiles/corbeau_tranchant.tscn
- `acteurs/projectiles/disque_ricochet.gd` (118 l.) | DisqueRicochet < Projectile | Le Disque ricochet de l'Écho des Ruines (étape 251) : | utilisé par : echo_ruines | scènes : acteurs/projectiles/disque_ricochet.tscn
- `acteurs/projectiles/eclat_givre.gd` (59 l.) | EclatGivre < Projectile | Un ÉCLAT de givre de la Valseuse de givre (Glacier, étape 253) : | utilise : Substitution | utilisé par : valseuse_givre | scènes : acteurs/projectiles/eclat_givre.tscn
- `acteurs/projectiles/etoile_filante.gd` (62 l.) | EtoileFilante < Projectile | L'ÉTOILE FILANTE du Planétaire (étape 481, choix de la personne : | utilise : Substitution | utilisé par : oiseau_lumiere | scènes : acteurs/projectiles/etoile_filante.tscn
- `acteurs/projectiles/forme_corbeau.gd` (58 l.) | FormeCorbeau < Node3D | Le DESSIN d'un corbeau tranchant (étape 582, coup « Meurtre de corbeaux » de l'arme de jet) : | utilise : ModeleEffet, TraineeCorbeau | utilisé par : corbeau_tranchant, theatre_coup | scènes : acteurs/projectiles/corbeau_tranchant.tscn
- `acteurs/projectiles/forme_roue.gd` (19 l.) | FormeRoue < Node3D | Le DESSIN de la roue du Ten-Chi-Jin (étape 582) : | utilise : ModeleEffet | scènes : acteurs/projectiles/shuriken_roue.tscn
- `acteurs/projectiles/grue_papier.gd` (171 l.) | GruePapier < Projectile | Les « Grues de papier », un coup de l'arme de jet (étape 243, demande du 08/12/2026). | scènes : acteurs/projectiles/grue_papier.tscn
- `acteurs/projectiles/kunai_ciel.gd` (50 l.) | KunaiCiel < Projectile | Le kunai explosif du Ten-Chi-Jin (étape 582, arme de jet) : | utilisé par : technique_ten_chi_jin | scènes : acteurs/projectiles/kunai_ciel.tscn
- `acteurs/projectiles/oiseau_lumiere.gd` (27 l.) | OiseauLumiere < EtoileFilante | Un OISEAU de lumière de l'Augure (l'Échiquier, étape 512). | scènes : acteurs/projectiles/oiseau_lumiere.tscn
- `acteurs/projectiles/parchemin_explosif.gd` (169 l.) | ParcheminExplosif < Projectile | Le « Parchemin explosif », une spéciale de l'arme de jet (étape 242, demande du 08/12/2026). | utilise : MateriauZone | utilisé par : combat_joueur, substitution | scènes : acteurs/projectiles/buche_substitution.tscn, acteurs/projectiles/kunai_ombre.tscn, acteurs/projectiles/parchemin_explosif.tscn
- `acteurs/projectiles/piege.gd` (48 l.) | Piege < Projectile | Un piège posé au sol (le « piège à kunai » de l'arme de jet). | scènes : acteurs/projectiles/piege_kunai.tscn
- `acteurs/projectiles/projectile.gd` (399 l.) | Projectile < Area3D | Un projectile (une flèche, une boule de feu, un shuriken...) : | utilise : BourrasqueOnde, CercleDeGlace, CoupsElementaires, EsquiveParfaite, MurGlace, MurPierre, RempartDalle, SolMouvant, ZoneElement | scènes : acteurs/projectiles/balle_jongle.tscn, acteurs/projectiles/boule_de_feu.tscn, acteurs/projectiles/carte.tscn, acteurs/projectiles/eclat_glace.tscn, acteurs/projectiles/eclat_pierre.tscn, acteurs/projectiles/fleche.tscn
- `acteurs/projectiles/projectile_chercheur.gd` (103 l.) | ProjectileChercheur < Projectile | Un projectile qui flotte un court instant, puis file vers sa cible en la suivant (il tourne avec elle). | utilise : ObjetChuteGoutte | utilisé par : essai_danaides, objet_chute_goutte, objet_goutte_soin, orbe_eau, pouvoirs_rouquine, statuts | scènes : acteurs/projectiles/goutte_eau.tscn
- `acteurs/projectiles/projectile_distant.gd` (47 l.) | ProjectileDistant < Node3D | Sur un TÉLÉPHONE en coop : l'image d'un projectile ennemi calculé par le serveur (flèche, boule de feu...). | utilise : BourrasqueOnde | utilisé par : reseau_allies, reseau_ennemis
- `acteurs/projectiles/shuriken_explosif.gd` (330 l.) | ShurikenExplosif < Projectile | Un des DEUX shurikens du coup « Shuriken explosif » (arme de jet, refait à l'étape 563, demande du 25/12/2026). | utilise : CercleDeGlace, ChocsPhysiques, ChuteProjetee, ImpactChute, MurGlace, MurPierre, RempartDalle, SolMouvant | utilisé par : technique_double_shuriken | scènes : acteurs/projectiles/shuriken_explosif.tscn
- `acteurs/projectiles/shuriken_revenant.gd` (89 l.) | ShurikenRevenant < Projectile | Un shuriken qui REVIENT comme un boomerang (étape 243) : | utilisé par : shuriken_toupie
- `acteurs/projectiles/shuriken_roue.gd` (179 l.) | ShurikenRoue < Projectile | La ROUE du Ten-Chi-Jin (étape 582, arme de jet) : | utilise : ChocsPhysiques, SolMouvant, TechniqueEnLAir | utilisé par : technique_ten_chi_jin | scènes : acteurs/projectiles/shuriken_roue.tscn
- `acteurs/projectiles/shuriken_toupie.gd` (103 l.) | ShurikenToupie < ShurikenRevenant | La « Toupie céleste », un coup de l'arme de jet (étape 534, demande du 24/12/2026) : | utilise : TechniqueEnLAir | utilisé par : essai_reglages | scènes : acteurs/projectiles/shuriken_toupie.tscn
- `acteurs/projectiles/trainee_corbeau.gd` (117 l.) | TraineeCorbeau < MeshInstance3D | La FINE TRAÎNÉE d'un corbeau tranchant (atelier 3D, 28/12/2026) : | utilisé par : forme_corbeau

### acteurs/sorts
- `acteurs/sorts/effet_sort.gd` (184 l.) | EffetSort < Node3D | Un SORT À EFFET (étape 282) : au lieu d'une simple zone devant soi ou d'un projectile, le sort pose une scène qui fait tout le travail (Embrasement, Résurgence, Paratonnerre, Envol...). | utilise : LanceurSort | utilisé par : embrasement, envol, invocation_ame_soeur, joueur, lanceur_sort, paratonnerre, reflets, resurgence, rouquine, ruee_orage, soleil_embrasement, source_resurgence, vol_de_feu
- `acteurs/sorts/embrasement.gd` (76 l.) | Embrasement < EffetSort | Le sort EMBRASEMENT (feu, étape 282) : les Brûlures des ennemis proches s'embrasent d'un coup. | utilise : DisqueExplosion, EffetAtelier | utilisé par : essai_lot_30, images_chargement, soleil_embrasement | scènes : acteurs/sorts/embrasement.tscn, acteurs/sorts/embrasement_2.tscn
- `acteurs/sorts/envol.gd` (150 l.) | Envol < EffetSort | Le sort ENVOL (vent, étape 285 ; refait à l'étape 580, demande du 28/12/2026) : | utilise : TechniqueEnLAir, TraceLame | scènes : acteurs/sorts/envol.tscn, acteurs/sorts/envol_2.tscn, acteurs/sorts/envol_3.tscn
- `acteurs/sorts/flaque_heros.gd` (219 l.) | FlaqueHeros < Node3D | Le héros changé en FLAQUE D'EAU (étape 522, demande du 24/12/2026), pendant une Résurgence : | utilise : MorsureFlaque, Resurgence | utilisé par : morsure_flaque, resurgence
- `acteurs/sorts/gueule_flaque.gd` (273 l.) | GueuleFlaque < Node3D | LA FLAQUE QUI MORD (atelier 3D, idée « la goutte », choisie par la personne le 30/12/2026) : | utilisé par : morsure_flaque
- `acteurs/sorts/invocation_ame_soeur.gd` (168 l.) | InvocationAmeSoeur < EffetSort | Le sort neutre ÂME SŒUR (étape 289) : il invoque Âme sœur (AmeSoeur), une magicienne alliée qui reste jusqu'à sa mort (elle suit le héros de salle en salle). | utilise : AmeSoeur, DisqueExplosion, EffetAtelier | utilisé par : ame_soeur | scènes : acteurs/sorts/invocation_ame_soeur.tscn, acteurs/sorts/invocation_ame_soeur_2.tscn, acteurs/sorts/invocation_ame_soeur_3.tscn
- `acteurs/sorts/morsure_flaque.gd` (109 l.) | MorsureFlaque < Node3D | LA MORSURE de la flaque (étape 623, demande du 30/12/2026) : | utilise : FlaqueHeros, GueuleFlaque, Resurgence | utilisé par : flaque_heros
- `acteurs/sorts/paratonnerre.gd` (189 l.) | Paratonnerre < EffetSort | Le sort PARATONNERRE (foudre, étape 284) : une tige de métal plantée là où est le joueur, qui reste « duree » secondes. | utilise : DisqueExplosion, Eclair, EffetAtelier, ModeleEffet, ObjetOrbeEclairs, SolMouvant | scènes : acteurs/sorts/paratonnerre.tscn, acteurs/sorts/paratonnerre_2.tscn, acteurs/sorts/paratonnerre_3.tscn
- `acteurs/sorts/pouvoirs_rouquine.gd` (124 l.) | PouvoirsRouquine < RefCounted | Les POUVOIRS de la Rouquine selon son NIVEAU DE FÉE (étape 294, demande du 17/12/2026). | utilise : DisqueExplosion, Eclair, Metamorphose, ObjetOrbeEclairs, ProjectileChercheur, Rouquine | utilisé par : rouquine
- `acteurs/sorts/resurgence.gd` (228 l.) | Resurgence < EffetSort | Le sort RÉSURGENCE (eau, étape 283) : une source jaillit du sol, là où est le joueur, et reste « duree » secondes. | utilise : DisqueExplosion, FlaqueHeros, SourceResurgence | utilisé par : essai_nouveautes, essai_reglages, flaque_heros, morsure_flaque | scènes : acteurs/sorts/resurgence.tscn, acteurs/sorts/resurgence_2.tscn, acteurs/sorts/resurgence_3.tscn
- `acteurs/sorts/rouquine.gd` (466 l.) | Rouquine < EffetSort | Le sort ROUQUINE (feu, étape 288) : une petite fée de feu aux cheveux roux vole près de l'épaule du héros pendant « duree » secondes. | utilise : DisqueExplosion, EffetAtelier, LanceurSort, ModeleEffet, ObjetRenfortInvocations, PouvoirsRouquine | utilisé par : essai_tigre, pouvoirs_rouquine, presences_invocations | scènes : acteurs/sorts/rouquine.tscn, acteurs/sorts/rouquine_2.tscn, acteurs/sorts/rouquine_3.tscn
- `acteurs/sorts/ruee_orage.gd` (250 l.) | RueeOrage < EffetSort | Le sort RUÉE D'ORAGE (foudre, étape 286) : le héros fonce tout droit sur « distance » m (il s'arrête avant un mur). | utilise : DisqueExplosion, Eclair, EffetAtelier, SilhouetteRemanente | scènes : acteurs/sorts/ruee_orage.tscn, acteurs/sorts/ruee_orage_2.tscn, acteurs/sorts/ruee_orage_3.tscn
- `acteurs/sorts/soleil_embrasement.gd` (471 l.) | SoleilEmbrasement < EffetSort | L'EMBRASEMENT niveau 3 (étape 413, demande du 20/12/2026) : | utilise : CameraSuiveuse, CercleCanalisation, DisqueExplosion, Embrasement, ZoneElement, ZoneRonde | scènes : acteurs/sorts/embrasement_3.tscn
- `acteurs/sorts/source_resurgence.gd` (208 l.) | SourceResurgence < Node3D | Le DESSIN de la source du sort Résurgence (étape 530, demande du 24/12/2026 : | utilise : EffetSort | utilisé par : resurgence
- `acteurs/sorts/vol_de_feu.gd` (260 l.) | VolDeFeu < EffetSort | La BOULE DE FEU niveau 3 (étape 287) : le héros s'envole « duree_vol » secondes, intouchable (il est « piloté » : | utilise : CameraSuiveuse, CercleCanalisation, EffetAtelier | scènes : acteurs/sorts/vol_de_feu.tscn

### interface
- `interface/bandeau_equipement.gd` (183 l.) | BandeauEquipement < VBoxContainer | Le haut du menu du maître d'armes (étape 586, idée 1 du 28/12/2026) : | utilisé par : menu_armes | scènes : interface/menu_armes.tscn
- `interface/barre_boss.gd` (211 l.) | BarreBoss < Control |  | utilise : BarreBreak, Maudit, StatutsHeros | utilisé par : barre_break, barre_vie_ennemi, colere_boss, deux_mains, entree_boss, essai_break, essai_lot_30b, essai_maudit, essai_valseuse, marche_noir_boss, menu_outils, photos_echecs, photos_menus, sablier_tours, statuts_heros, tirage_vedette | scènes : interface/hud.tscn
- `interface/barre_endurance.gd` (98 l.) | BarreEndurance < Control |  | utilise : Endurance, FondNuit | utilisé par : plaque_joueur
- `interface/boite_dialogue.gd` (140 l.) | BoiteDialogue < CanvasLayer | Une boîte de dialogue simple : un titre, un message, et des boutons de choix. | utilise : FondNuit, PortraitDialogue | utilisé par : coffre, doxe, essai_combat, essai_danaides, frere_de_sang, loterie, marche_noir, panneau_nouveautes, para, parieur, repos_danaides, reseau, zango | scènes : interface/boite_dialogue.tscn
- `interface/boite_verre.gd` (149 l.) | BoiteVerre < StyleBox | La matière de l'interface (étape 494, style « Verre » choisi le 23/12/2026) : | utilisé par : carte_choix, ecran, fiche_sort, notification_nouveaute, sablier_tours
- `interface/bouton_sur.gd` (44 l.) | BoutonSur < Button | Un bouton qui demande « sûr ? » (étape 587) : le 1er toucher change son texte, le 2e, dans les 2,5 secondes, agit vraiment. | utilisé par : essai_menu_armes, liste_sets, menu_armes | scènes : interface/menu_armes.tscn
- `interface/boutons_elastiques.gd` (59 l.) | BoutonsElastiques < Node | Tous les boutons des menus sont ÉLASTIQUES (étape 489, demande du 23/12/2026) : | utilisé par : ecran
- `interface/carte_choix.gd` (617 l.) | CarteChoix < PanelContainer |  | utilise : BoiteVerre, ParureCarte, ParurePrecieuse | utilisé par : essai_combat, essai_menu_armes, essai_reglages, fenetre_coup, fiche_sort, hud, inventaire, liste_midas, liste_sets, liste_voyageur, menu_armes, menu_collection, partie_auto, photos_ressenti, vol_de_carte
- `interface/case_option.gd` (24 l.) | CaseOption < CheckButton | Une case à cocher du menu Pause (onglet Options) branchée toute seule sur un réglage de l'autoload Options, d'après son nom (étape 258) : | scènes : interface/hud.tscn
- `interface/ceremonie.gd` (718 l.) | Ceremonie < CanvasLayer | La « cérémonie des meilleurs » (étape 248, demande du 09/12/2026) : | utilise : EnvironnementReglable | utilisé par : hud, menu_outils
- `interface/chiffre_degats.gd` (282 l.) | ChiffreDegats < Label3D | Un chiffre qui saute au-dessus d'un personnage touché, puis retombe.
- `interface/commandes_tactiles.gd` (551 l.) | CommandesTactiles < Control | Les commandes au doigt (téléphone, tablette), dessinées par-dessus le jeu : | utilise : Endurance, GestesUneMain, Roulade | utilisé par : carte_postale, gestes_une_main, hud | scènes : interface/hud.tscn
- `interface/compteur_combo.gd` (184 l.) | CompteurCombo < Control |  | scènes : interface/hud.tscn
- `interface/compteur_images.gd` (58 l.) | CompteurImages < Label | Petit texte en haut à gauche : le nombre d'images par seconde et la plus longue image des dernières 0,5 s (en millisecondes). | scènes : interface/hud.tscn
- `interface/coupe_ecran.gd` (69 l.) | CoupeEcran < CanvasLayer | L'ÉCRAN COUPÉ EN DEUX (étape 582, le sabre géant du Ten-Chi-Jin) : | utilisé par : technique_ten_chi_jin
- `interface/effet_touche.gd` (148 l.) | EffetTouche < ColorRect | Le héros vient d'être touché : ça se VOIT (étape 484, demande du 23/12/2026). | utilise : ReactionCoup | utilisé par : photos_ressenti, plaque_joueur | scènes : interface/hud.tscn
- `interface/fenetre_coup.gd` (49 l.) | FenetreCoup < FicheSort | La fenêtre qui s'ouvre chez le maître d'armes quand on reste appuyé sur un coup (étape 588, idée 11 du 28/12/2026) : | utilise : CarteChoix, TextesArmes, TheatreCoup | utilisé par : essai_menu_armes, menu_armes
- `interface/fiche_lexique.gd` (51 l.) | FicheLexique < Control | UNE FICHE du Lexique (étape 634) : sa place dans la liste est toujours là, mais son texte n'est écrit que quand elle est à l'écran. | utilisé par : inventaire
- `interface/fiche_sort.gd` (136 l.) | FicheSort < CanvasLayer | Les niveaux 2 et 3 d'un sort (étape 533, demande du 24/12/2026) : | utilise : BoiteVerre, CarteChoix, FondNuit, NiveauxDeSort | utilisé par : essai_reglages, fenetre_coup, menu_armes
- `interface/fond_nuit.gd` (63 l.) | FondNuit < Control | La nuit derrière un écran de choix ou un menu (étape 494, style « Verre ») : | utilisé par : barre_endurance, boite_dialogue, fiche_sort, liste_midas | scènes : interface/boite_dialogue.tscn, interface/hud.tscn, interface/menu_armes.tscn, interface/menu_collection.tscn, interface/menu_outils.tscn
- `interface/gestes_une_main.gd` (165 l.) | GestesUneMain < RefCounted | Le contrôle à une main (étape 258, demande du 11/12/2026). | utilise : CommandesTactiles | utilisé par : commandes_tactiles
- `interface/hud.gd` (999 l.) | Hud < CanvasLayer | L'interface affichée par-dessus le jeu (« HUD ») : | utilise : BonusSort, CarteChoix, CatalogueBonus, CelebrationNiveau, Ceremonie, CommandesTactiles, IconeSort, Inventaire, MessageLieu, PieceOr, PlaqueJoueur, TableauFin, VolDeCarte | utilisé par : boss, buddy, cinematique_combinaison, coffre, deux_mains, essai_combos, essai_personnages, essai_reglages, essai_scenes, frere_de_sang, gambit, loterie, marche_noir, maudit, modele_shopper, parieur, partie, photos_menus, photos_ressenti, reseau, salles_parfaites, shopper, valseuse_givre | scènes : interface/hud.tscn
- `interface/icone_sort.gd` (120 l.) | IconeSort < Control |  | utilise : LanceurSort | utilisé par : hud | scènes : interface/hud.tscn
- `interface/images_chargement.gd` (142 l.) | ImagesChargement < Control | L'image montrée pendant les chargements (étape 459, demande du 22/12/2026) : | utilise : Embrasement | utilisé par : rideau
- `interface/inventaire.gd` (330 l.) | Inventaire < TabContainer | L'inventaire du menu Pause : des onglets (un TabContainer). | utilise : BonusSort, CarteChoix, FicheLexique, Lexique | utilisé par : essai_memoire, hud | scènes : interface/hud.tscn
- `interface/liste_midas.gd` (355 l.) | ListeMidas < CanvasLayer | La liste du trésor de Midas (étape 263) : TOUS les objets qu'on peut prendre, en cartes rangées par élément (Feu, Eau, Vent, Foudre, Neutre), chaque groupe sous un titre de la couleur de son | utilise : CarteChoix, FondNuit | utilisé par : coffre, liste_voyageur, photos_menus, reseau
- `interface/liste_sets.gd` (85 l.) | ListeSets < VBoxContainer | La page « Mes sets » du maître d'armes (étape 587, demande du 28/12/2026) : | utilise : BoutonSur, CarteChoix, CatalogueArmes, CatalogueSorts, SetsEnregistres | utilisé par : essai_menu_armes, menu_armes
- `interface/liste_voyageur.gd` (142 l.) | ListeVoyageur < ListeMidas | La liste du Voyageur D.D (étape 272, demande du 11/12/2026) : | utilise : CarteChoix, Deblocage, ObjetsRetires | utilisé par : essai_memoire, voyageur
- `interface/menu_armes.gd` (590 l.) | MenuArmes < CanvasLayer | Le menu du maître d'armes, sur UN seul écran (refait à l'étape 586, choix de la personne du 28/12/2026) : | utilise : BandeauEquipement, BoutonSur, CarteChoix, CatalogueArmes, CatalogueSorts, CoupDeblocable, FenetreCoup, FicheSort, ListeSets, SetsEnregistres, SpecialeArme, TextesArmes | utilisé par : essai_memoire, essai_menu_armes, essai_reglages, maitre_armes, photos_menus | scènes : interface/menu_armes.tscn
- `interface/menu_collection.gd` (540 l.) | MenuCollection < CanvasLayer | Le menu de la Collectionneuse, un personnage du hub. | utilise : CarteChoix, Deblocage | utilisé par : collectionneuse | scènes : interface/menu_collection.tscn
- `interface/menu_outils.gd` (291 l.) | MenuOutils < CanvasLayer | Le menu du pupitre de la salle d'essai : des outils pour tester rapidement. | utilise : BarreBoss, Buddy, CatalogueBonus, Ceremonie, Elite, Monde, ProjectionJoueur | scènes : interface/menu_outils.tscn
- `interface/message_lieu.gd` (16 l.) | MessageLieu < Label | Le message d'un lieu (hub, salle d'essai, partie) : | utilisé par : hud | scènes : niveaux/bac_a_sable.tscn, niveaux/hub.tscn, niveaux/partie.tscn
- `interface/notification_nouveaute.gd` (77 l.) | - < VBoxContainer | Une notification discrète, en haut à droite de l'écran, quand un nouveau coup d'arme est débloqué, ou quand un exploit est réussi : | utilise : BoiteVerre, Exploit | scènes : interface/hud.tscn
- `interface/pan_de_verre.gd` (85 l.) | PanDeVerre < Control | Le passage dessiné entre deux salles (étape 493, idée 18 du 23/12/2026) remplace le fondu noir : | utilisé par : rideau
- `interface/panneau_coop.gd` (118 l.) | - < VBoxContainer | Section « Coop (essai) » de l'onglet Options du menu Pause : | scènes : interface/hud.tscn
- `interface/parure_carte.gd` (114 l.) | ParureCarte < RefCounted | La PARURE de toutes les cartes du jeu (étape 620, demande du 30/12/2026 : | utilisé par : carte_choix, parure_precieuse
- `interface/parure_precieuse.gd` (239 l.) | ParurePrecieuse < RefCounted | La PARURE d'une carte d'OBJET RARE. Étape 616 (demande du 30/12/2026), puis étape 620 : | utilise : ParureCarte | utilisé par : carte_choix
- `interface/plaque_joueur.gd` (330 l.) | PlaqueJoueur < Control |  | utilise : BarreEndurance, EffetTouche, Experience, SoinDeBarre | utilisé par : hud | scènes : interface/hud.tscn
- `interface/portrait_dialogue.gd` (235 l.) | PortraitDialogue < Control | Le personnage qui parle, en 3D et animé, à côté de son texte (étape 492, demande du 23/12/2026). | utilisé par : boite_dialogue
- `interface/presences_invocations.gd` (25 l.) | PresencesInvocations < RefCounted | Les INVOCATIONS du héros qui ne restent qu'un moment (étape 571, demande du 25/12/2026) : | utilise : Rouquine | utilisé par : essai_tigre, statuts_heros
- `interface/reglages_image.gd` (99 l.) | - < VBoxContainer | Section « Image » de l'onglet Options du menu Pause (étape 245, demande du 08/12/2026) : | utilise : PageWeb | scènes : interface/hud.tscn
- `interface/reglages_qualite.gd` (51 l.) | - < VBoxContainer | Section « Qualité de l'image » de l'onglet Options du menu Pause (étape 445, idée 11 du 22/12/2026) : | scènes : interface/hud.tscn
- `interface/retours_invocations.gd` (45 l.) | RetoursInvocations < RefCounted | Les INVOCATIONS du héros qui sont mortes et attendent de revenir (étape 405, demande du 19/12/2026) : | utilise : AppelCompagnon, Buddy, LanceurSort | utilisé par : statuts_heros
- `interface/rideau.gd` (114 l.) | Rideau < CanvasLayer | Le « rideau » : un écran posé par-dessus tout le jeu (étape 211). | utilise : ImagesChargement, PanDeVerre | utilisé par : jeu, partie, photos_ressenti
- `interface/sablier_tours.gd` (167 l.) | SablierTours < CanvasLayer | Le grand SABLIER de l'Échiquier (étape 510), en haut de l'écran : | utilise : BarreBoss, BoiteVerre, Camp, TourDeJeu | utilisé par : tour_de_jeu
- `interface/soin_de_barre.gd` (111 l.) | SoinDeBarre < RefCounted | LE SOIN sur la barre de vie (atelier 3D, étape 637, idée « la source ») : | utilise : EffetSoin | utilisé par : plaque_joueur
- `interface/statuts_heros.gd` (194 l.) | StatutsHeros < Control |  | utilise : BarreBoss, PresencesInvocations, RetoursInvocations | utilisé par : barre_boss, carte_postale | scènes : interface/hud.tscn
- `interface/style_verre.gd` (105 l.) | StyleVerre < RefCounted | Les couleurs et les gestes communs de TOUTE l'interface (étape 494, demande du 23/12/2026) :
- `interface/tableau_fin.gd` (187 l.) | TableauFin < RefCounted | Le tableau des statistiques de l'écran de fin de partie (« Tu es mort », « Victoire ! ») : | utilisé par : hud
- `interface/texte_ecran.gd` (294 l.) | TexteEcran < CanvasLayer | Un GRAND TEXTE posé sur l'écran, par-dessus le jeu (étape 409, la mise en scène du Marché noir). | utilisé par : barre_break, carte_postale, cinematique_combinaison, colere_boss, entree_boss, esquive_parfaite, essai_combos, kirin_marche_noir, maudit, mise_en_scene_marche_noir, photos_menus, spectacle_loterie
- `interface/textes_armes.gd` (124 l.) | TextesArmes < RefCounted | Les phrases du menu du maître d'armes : ce que fait un coup, une spéciale ou un sort, en chiffres. | utilise : Endurance | utilisé par : essai_cout_des_coups, essai_energie, essai_reglages, fenetre_coup, menu_armes
- `interface/vignette.gd` (23 l.) | Vignette < CanvasLayer | La vignette : les bords de l'écran doucement assombris (d'une couleur), pour attirer l'œil vers le centre et donner de l'ambiance. | utilisé par : ambiance_monde, clairiere, partie | scènes : interface/vignette.tscn
- `interface/vol_de_carte.gd` (86 l.) | VolDeCarte < CanvasLayer | La carte choisie VOLE vers le héros (étape 489, demande du 23/12/2026) : | utilise : CarteChoix, LanceurSort | utilisé par : hud

### niveaux/commun
- `niveaux/commun/camera_suiveuse.gd` (207 l.) | CameraSuiveuse < Camera3D | Une caméra fixe (elle ne tourne jamais) qui suit une cible en douceur, en restant toujours à la même distance au-dessus et derrière elle. | utilisé par : barre_break, cinematique_combinaison, colere_boss, entree_boss, essai_break, essai_combinaisons, essai_en_l_air, mise_en_scene_marche_noir, partie, plateau_incline, ressenti, soleil_embrasement, spectacle_loterie, technique_foo_fighter, technique_lotus, vol_de_feu | scènes : niveaux/bac_a_sable.tscn, niveaux/hub.tscn, niveaux/partie.tscn
- `niveaux/commun/carte_navigation.gd` (64 l.) | CarteNavigation < NavigationRegion3D | La « carte de navigation » d'un lieu (salle, bac à sable) : | utilisé par : salle | scènes : niveaux/bac_a_sable.tscn
- `niveaux/commun/carte_postale.gd` (136 l.) | CartePostale < Camera3D | La CARTE POSTALE d'un monde (étape 452, idée 8) : | utilise : CommandesTactiles, ConstructeurDecor, StatutsHeros, TexteEcran | utilisé par : cinematique_combinaison, essai_combat, essai_images, essai_memoire, partie, photographe
- `niveaux/commun/coffre.gd` (116 l.) | - < StaticBody3D | Le coffre d'une salle au trésor : il apparaît quand les ennemis sont vaincus. | utilise : BoiteDialogue, CatalogueBonus, Hud, Interactif, ListeMidas, ModeleCoffre | scènes : niveaux/commun/coffre.tscn
- `niveaux/commun/filet_de_securite.gd` (90 l.) | FiletDeSecurite < Node | Le FILET de la salle (étape 476). Un ennemi éjecté de la salle tomberait sans fin, et la salle ne se terminerait jamais (elle attend que tous soient vaincus). | utilisé par : salle
- `niveaux/commun/fontaine.gd` (195 l.) | - < Area3D | Une fontaine de soin : quand le joueur entre dedans, elle lui rend une partie de ses points de vie, une seule fois, puis elle s'éteint. | scènes : niveaux/commun/fontaine.tscn
- `niveaux/commun/grande_roue.gd` (56 l.) | GrandeRoue < SolMouvant | Une grande roue dentée à plat dans le sol de l'Horlogerie (étape 461) : | utilisé par : regle_tapis
- `niveaux/commun/plateau_incline.gd` (81 l.) | PlateauIncline < SolMouvant | Le PLATEAU PENCHÉ (colère des Deux Mains, étape 526) : | utilise : CameraSuiveuse | utilisé par : deux_mains
- `niveaux/commun/portail.gd` (195 l.) | Portail < Area3D | Un portail : quand le joueur entre dedans, il change de lieu. | utilise : JoueurDistant, PorteMonde | utilisé par : essai_livraison, partie, reseau | scènes : niveaux/commun/portail.tscn
- `niveaux/commun/porte_monde.gd` (99 l.) | PorteMonde < Node3D | La PORTE d'un monde (étape 448, idée 9) : une arche moussue dans les Ruines, une grille qui se lève dans la Crypte, une porte de glace, une bouche de lave... | utilise : ConstructeurDecor, DecorMonde, GrandDecor | utilisé par : partie, portail
- `niveaux/commun/projecteur.gd` (169 l.) | Projecteur < Node3D | Un projecteur du Cirque des cauchemars (étape 465, posé par RegleProjecteurs) : | utilisé par : regle_projecteurs, tirage_vedette
- `niveaux/commun/salle.gd` (351 l.) | Salle < Node3D | Le script commun à tous les plans de salle (niveaux/salles/). | utilise : CarteNavigation, Elite, EvenementSalle, FiletDeSecurite, TypeSalle | scènes : niveaux/salles/antichambre.tscn, niveaux/salles/arene_boss.tscn, niveaux/salles/arene_boss_cour.tscn, niveaux/salles/arene_boss_croix.tscn, niveaux/salles/arene_couloirs.tscn, niveaux/salles/arene_ouverte.tscn
- `niveaux/commun/salles_parfaites.gd` (76 l.) | SallesParfaites < RefCounted | « Salle parfaite ! » (étape 279, demande du 14/12/2026) : | utilise : Hud, ObjetSalleParfaite | utilisé par : partie
- `niveaux/commun/sol_mouvant.gd` (159 l.) | SolMouvant < Node3D | Un morceau de sol qui TRANSPORTE ce qui est dessus (étape 461, règle de l'Horlogerie) : | utilisé par : ame_soeur, buddy, compagnon_amour, constructeur_decor, ennemi, gambit, grande_roue, joueur, paratonnerre, plateau_incline, projectile, reaction_coup, regle_tapis, shuriken_explosif, shuriken_roue, tapis_roulant, veuve_minuit
- `niveaux/commun/tapis_roulant.gd` (58 l.) | TapisRoulant < SolMouvant | Un tapis roulant de l'Horlogerie (étape 461) : | utilisé par : regle_tapis
- `niveaux/commun/tirage_vedette.gd` (146 l.) | TirageVedette < Node | Les projecteurs du Cirque des cauchemars choisissent une VEDETTE (étape 476, demande du 23/12/2026) : | utilise : BarreBoss, Projecteur | utilisé par : marche_noir_boss, regle_projecteurs
- `niveaux/commun/tour_de_jeu.gd` (98 l.) | TourDeJeu < Node | La règle de l'Échiquier : CHACUN SON TOUR (étape 510). | utilise : Camp, SablierTours | utilisé par : cesar, deux_mains, gambit, photos_gambit, regle_tours, sablier_tours

### niveaux/hub
- `niveaux/hub/arbre_competence.gd` (95 l.) | ArbreCompetence < Node3D | L'arbre de compétence du hub : un vieil arbre magique (modèle choisi par Nicolas le 12/12/2026). | scènes : niveaux/hub.tscn
- `niveaux/hub/clairiere.gd` (448 l.) | Clairiere < Node3D | Le hub : une clairière ronde en ruines (étape 202). | utilise : AmbianceMonde, ConstructeurDecor, ConstructeurPleinAir, DecorMonde, ParticulesAmbiance, Vignette | scènes : niveaux/hub.tscn
- `niveaux/hub/panneau_nouveautes.gd` (64 l.) | PanneauNouveautes < StaticBody3D | Le panneau en bois devant la statue du hub (étape 222, demande du 07/12/2026) : | utilise : BoiteDialogue, Interactif, MiseAJour, NotesMisesAJour | scènes : niveaux/hub/panneau_nouveautes.tscn
- `niveaux/hub/statue_heros.gd` (138 l.) | StatueHeros < StaticBody3D | La grande statue en or du héros, au centre du hub (étape 202) : | scènes : niveaux/hub/statue_heros.tscn

### niveaux
- `niveaux/partie.gd` (937 l.) | DeroulementPartie < Node3D | Le chef d'orchestre d'une partie (une « run »). | utilise : CameraSuiveuse, CartePostale, ConstructeurDecor, EnchainementMondes, EvenementSalle, GrandDecor, Hud, Lettres, Maudit, Monde, Portail, PorteMonde, Rangement, Rideau, SallesParfaites, TornadeFeu | utilisé par : enchainement_mondes | scènes : niveaux/partie.tscn

### outils/essais
- `outils/essais/mesurer_memoire.gd` (118 l.) | - < SceneTree | QU'EST-CE QUI PREND DE LA PLACE ? (étape 625) Lancé par GitHub, sans écran (« godot --headless --script res://outils/essais/mesurer_memoire.gd ») :
- `outils/essais/partie_auto.gd` (201 l.) | - < Node | Lancement : godot --headless --fixed-fps 60 -- --partie-auto Le héros (invincible) fonce sur l'ennemi le plus proche et attaque (épée, spéciale, sort, roulades), prend les cartes au hasard à | utilise : CarteChoix, PointsDeVie, TornadeFeu, ZoneElement

### systemes
- `systemes/boite_noire.gd` (80 l.) | BoiteNoire < Node | LA BOÎTE NOIRE (étape 550), seulement sur la version web. | utilise : PageWeb | utilisé par : jeu
- `systemes/brouillons.gd` (52 l.) | Brouillons < RefCounted | LA MÉMOIRE DES SCRIPTS (étape 631), pour que le téléphone ne ferme plus la page du jeu. | utilisé par : jeu

### systemes/combat
- `systemes/combat/arme.gd` (170 l.) | Arme < Resource | Décrit une arme et son set d'attaques. Dans Hyper, une arme = une classe : | utilise : CoupDeblocable, SpecialeArme
- `systemes/combat/attaque.gd` (467 l.) | Attaque < Resource | Décrit UNE attaque : ses dégâts, la zone qu'elle touche, son rythme... | utilise : Substitution | scènes : acteurs/effets/orbe_eau.tscn, acteurs/ennemis/acrobate.tscn, acteurs/ennemis/archer.tscn, acteurs/ennemis/augure.tscn, acteurs/ennemis/boss.tscn, acteurs/ennemis/boss_ruines.tscn
- `systemes/combat/catalogue_armes.gd` (8 l.) | CatalogueArmes < Resource | La liste de toutes les armes du jeu. Le maître d'armes du hub les affiche toutes. | utilisé par : combat_joueur, essai_combat, essai_cout_des_coups, essai_menu_armes, liste_sets, menu_armes, progression, sets_enregistres, verifier_coups
- `systemes/combat/coup.gd` (72 l.) | Coup < RefCounted | Un « coup » : le message envoyé à une cible quand une attaque la touche.
- `systemes/combat/coup_deblocable.gd` (11 l.) | CoupDeblocable < Resource | Un coup de combo qu'une arme peut débloquer : l'attaque elle-même, et le nombre d'utilisations de l'arme qu'il faut atteindre pour l'obtenir. | utilisé par : arme, menu_armes, progression
- `systemes/combat/points_de_vie.gd` (50 l.) | PointsDeVie < Node | Un « composant » : un nœud qu'on ajoute à n'importe quel personnage pour lui donner des points de vie. | utilisé par : acrobate, ennemi, illusionniste, joueur, partie_auto, serpent_braises, zango | scènes : acteurs/ennemis/archer.tscn, acteurs/ennemis/boss.tscn, acteurs/ennemis/elementaire.tscn, acteurs/ennemis/ennemi.tscn, acteurs/joueur/joueur.tscn
- `systemes/combat/speciale_arme.gd` (41 l.) | SpecialeArme < Resource | Une AUTRE attaque spéciale qu'on peut choisir pour une arme chez le maître d'armes (étape 214, demande du 05/12/2026), ex. | utilisé par : arme, essai_combos, essai_cout_des_coups, essai_energie, essai_livraison, essai_lotus, essai_nouveautes, essai_tigre, menu_armes, sets_enregistres
- `systemes/combat/visuel_arc.gd` (134 l.) | VisuelArc < MeshInstance3D | Dessine au sol, en transparence, la zone touchée par une attaque (une part de « camembert » devant le personnage). | utilise : MateriauZone | utilisé par : buddy, combat_joueur, ennemi, lanceur_sort | scènes : acteurs/ennemis/archer.tscn, acteurs/ennemis/boss.tscn, acteurs/ennemis/elementaire.tscn, acteurs/ennemis/ennemi.tscn, acteurs/joueur/joueur.tscn

### systemes
- `systemes/ecran.gd` (139 l.) | - < Node | Autoload « Ecran » : il s'occupe de la forme de l'écran et de la façon de jouer. | utilise : BoiteVerre, BoutonsElastiques

### systemes/effets
- `systemes/effets/element.gd` (69 l.) | Element < Resource | Un élément (feu, foudre...). Quand une attaque imprégnée d'un élément touche une cible, l'élément pose son statut sur elle. | scènes : acteurs/ennemis/dame_cierges.tscn, acteurs/ennemis/danseuse_givre.tscn, acteurs/ennemis/esprit_blizzard.tscn, acteurs/ennemis/golem_glace.tscn, acteurs/ennemis/imitateur.tscn, acteurs/ennemis/loup_garou.tscn
- `systemes/effets/reaction_elementaire.gd` (73 l.) | ReactionElementaire < Resource | Une RÉACTION ÉLÉMENTAIRE : quand un coup d'un élément touche un ennemi qui porte beaucoup de cumuls d'un certain statut, ces cumuls sont CONSOMMÉS (retirés) et un effet apparaît à cet endroi | utilise : CinematiqueCombinaison, SceneCombinaison | utilisé par : amelioration_reaction, essai_combinaisons, photographe
- `systemes/effets/scene_combinaison.gd` (41 l.) | SceneCombinaison < Resource | La fiche de la petite scène d'une COMBINAISON ÉLÉMENTAIRE (étape 541, demande du 24/12/2026) : | utilise : PieceDeScene | utilisé par : amelioration_compagnon, amelioration_the_loved, amelioration_the_lover, cinematique_combinaison, decor_combinaison, dernier_battement, etat_plasma, etat_supersub, nuage_kirin, reaction_elementaire, typhon_mystique
- `systemes/effets/statut.gd` (122 l.) | Statut < Resource | Un statut : un état temporaire posé sur une cible (brûlure, étourdi...).
- `systemes/effets/statuts.gd` (597 l.) | Statuts < Node3D | Un composant à ajouter à un personnage pour qu'il puisse porter des statuts (brûlure, charges de foudre, étourdi...). | utilise : EnLAir, ObjetDegatsATerre, ProjectileChercheur | scènes : acteurs/ennemis/archer.tscn, acteurs/ennemis/boss.tscn, acteurs/ennemis/elementaire.tscn, acteurs/ennemis/ennemi.tscn, acteurs/joueur/joueur.tscn

### systemes
- `systemes/jeu.gd` (131 l.) | - < Node | Le « chef d'orchestre » du jeu. C'est un « autoload » : | utilise : BoiteNoire, Brouillons, Lettres, Monde, PageWeb, Rangement, Rideau

### systemes/lexique
- `systemes/lexique/entree_lexique.gd` (14 l.) | EntreeLexique < Resource | Une entrée du Lexique (menu Pause, onglet « Lexique ») : | utilisé par : lexique
- `systemes/lexique/lexique.gd` (11 l.) | Lexique < Resource | Le Lexique du jeu (menu Pause, onglet « Lexique ») : | utilise : EntreeLexique | utilisé par : essai_memoire, inventaire, zango

### systemes/objets
- `systemes/objets/amelioration.gd` (52 l.) | Amelioration < Objet | Une amélioration de niveau : un effet passif, comme un objet, mais proposé sur les cartes de niveau (pas dans les coffres ni chez le Shopper).
- `systemes/objets/amelioration_affaiblissement.gd` (16 l.) | AmeliorationAffaiblissement < Amelioration | Amélioration : les ennemis qui portent un statut frappent moins fort.
- `systemes/objets/amelioration_blaster.gd` (67 l.) | AmeliorationBlaster < Amelioration | Amélioration « Blaster » (élément combiné Plasma = Feu + Foudre, étape 223, demande du 07/12/2026). | utilise : EtatPlasma | utilisé par : etat_plasma
- `systemes/objets/amelioration_buddy.gd` (109 l.) | AmeliorationBuddy < Amelioration | Carte « Buddy ! » de l'élément neutre (étape 220, demande du 06/12/2026) : | utilise : AmeliorationEvolutionBuddy, AmeliorationForceBuddy, AmeliorationRueeBuddy, Buddy, ObjetRenfortInvocations | utilisé par : buddy
- `systemes/objets/amelioration_collision.gd` (15 l.) | AmeliorationCollision < Amelioration | Amélioration « Collision » (vent) : un ennemi que le joueur déplace (repoussé, attiré) et qui heurte aussitôt un mur ou un autre ennemi subit des dégâts (10).
- `systemes/objets/amelioration_combustion.gd` (48 l.) | AmeliorationCombustion < Amelioration | Amélioration « Combustion » (feu) : quand un ennemi atteint le maximum de brûlures (10), il explose : | utilise : DisqueExplosion
- `systemes/objets/amelioration_compagnon.gd` (36 l.) | AmeliorationCompagnon < Amelioration | La BASE des deux cartes de l'élément Ébullition (étape 402) : | utilise : AppelCompagnon, CompagnonAmour, SceneCombinaison | utilisé par : amelioration_the_loved, amelioration_the_lover, appel_compagnon, compagnon_amour
- `systemes/objets/amelioration_damocles.gd` (34 l.) | AmeliorationDamocles < Amelioration | Amélioration « Épée de Damoclès » : quand un ennemi reçoit le 3e coup de l'arme du joueur, une épée apparaît au-dessus de lui ; | utilise : EpeeDamocles | utilisé par : pouvoirs_buddy
- `systemes/objets/amelioration_degats.gd` (68 l.) | AmeliorationDegats < Amelioration | Amélioration de niveau : certains dégâts d'un élément sont plus forts.
- `systemes/objets/amelioration_degats_par_cumul.gd` (16 l.) | AmeliorationDegatsParCumul < Amelioration | Amélioration : tes coups font plus de dégâts selon le nombre de cumuls d'un statut sur l'ennemi.
- `systemes/objets/amelioration_evolution_buddy.gd` (85 l.) | AmeliorationEvolutionBuddy < Amelioration | Une ÉVOLUTION de Buddy (étape 224, demande du 07/12/2026). | utilise : Buddy | utilisé par : amelioration_buddy, aura_buddy, buddy, pouvoirs_buddy
- `systemes/objets/amelioration_force_buddy.gd` (25 l.) | AmeliorationForceBuddy < Amelioration | Carte « Complicité » de l'élément neutre (étape 270, demande du 11/12/2026) : | utilisé par : amelioration_buddy
- `systemes/objets/amelioration_force_damocles.gd` (27 l.) | AmeliorationForceDamocles < Amelioration | Carte « Épée de Damoclès 2 » de l'élément neutre (étape 276, demande du 11/12/2026) : | utilisé par : epee_damocles
- `systemes/objets/amelioration_kirin.gd` (63 l.) | AmeliorationKirin < Amelioration | Amélioration « Kirin » (élément combiné Aquafulgur = Eau + Foudre ; | utilise : NuageKirin | utilisé par : nuage_kirin
- `systemes/objets/amelioration_orbe_coup.gd` (16 l.) | AmeliorationOrbeCoup < Amelioration | Amélioration : chaque ennemi touché par une partie du set (ex.
- `systemes/objets/amelioration_orbes_speciale.gd` (47 l.) | AmeliorationOrbesSpeciale < Amelioration | Amélioration : chaque fois que la spéciale du joueur part (le Coup de grâce, la Potion...), des orbes apparaissent en cercle autour de lui.
- `systemes/objets/amelioration_portee.gd` (29 l.) | AmeliorationPortee < Amelioration | Amélioration (carte de niveau) : une partie du set d'attaques porte plus loin.
- `systemes/objets/amelioration_reaction.gd` (10 l.) | AmeliorationReaction < Amelioration | Amélioration qui donne au joueur une RÉACTION ÉLÉMENTAIRE (voir reaction_elementaire.gd). | utilise : ReactionElementaire | utilisé par : ennemi
- `systemes/objets/amelioration_reaction_chaine.gd` (36 l.) | AmeliorationReactionChaine < Amelioration | Amélioration « Réaction en chaîne » (foudre) :
- `systemes/objets/amelioration_recharge_victoire.gd` (12 l.) | AmeliorationRechargeVictoire < Amelioration | Amélioration : chaque ennemi vaincu par le joueur raccourcit l'attente de sa spéciale.
- `systemes/objets/amelioration_riposte.gd` (20 l.) | AmeliorationRiposte < Amelioration | Amélioration : chaque fois qu'un ennemi touche le joueur (même de loin), il reçoit un élément (ex.
- `systemes/objets/amelioration_roulade.gd` (81 l.) | AmeliorationRoulade < Amelioration | Amélioration de la roulade : elle coûte moins d'énergie (étape 594), et chaque roulade pose un élément sur l'ennemi le plus proche. | utilise : AmeliorationRouladeRenfort
- `systemes/objets/amelioration_roulade_renfort.gd` (21 l.) | AmeliorationRouladeRenfort < Amelioration | Une carte qui RENFORCE une amélioration de roulade déjà prise (étape 176). | utilisé par : amelioration_roulade
- `systemes/objets/amelioration_ruee_buddy.gd` (46 l.) | AmeliorationRueeBuddy < Amelioration | Carte « Buddy Puissance 2 » de l'élément neutre (étape 277, demande du 11/12/2026). | utilisé par : amelioration_buddy, ruee_buddy
- `systemes/objets/amelioration_second_souffle.gd` (44 l.) | AmeliorationSecondSouffle < Amelioration | Amélioration « Second souffle » : la première fois, dans chaque salle, que les points de vie du joueur passent sous un seuil (30 %), il regagne d'un coup des points de vie (25).
- `systemes/objets/amelioration_soif_de_sang.gd` (34 l.) | AmeliorationSoifDeSang < Amelioration | Amélioration « Soif de sang » : tous les 3 coups de l'arme qui touchent un ennemi, le joueur regagne 1 % de sa vie maximum, plus 10 % des dégâts du coup qui déclenche le soin.
- `systemes/objets/amelioration_soin_buddy.gd` (16 l.) | AmeliorationSoinBuddy < Amelioration | Carte « Soins partagés » de l'élément neutre (étape 264, demande du 11/12/2026) : | utilise : Buddy
- `systemes/objets/amelioration_soin_fin_salle.gd` (27 l.) | AmeliorationSoinFinSalle < Amelioration | Amélioration générale « Combativité » : des points de vie maximum en plus (30), et à la fin de chaque salle, le joueur regagne des points de vie (20).
- `systemes/objets/amelioration_soin_orbes.gd` (14 l.) | AmeliorationSoinOrbes < Amelioration | Amélioration : chaque orbe d'eau ramassée soigne de quelques PV en plus.
- `systemes/objets/amelioration_statut_coup.gd` (57 l.) | AmeliorationStatutCoup < Amelioration | Amélioration : chaque coup d'une partie du set (ex.
- `systemes/objets/amelioration_statut_deplacement.gd` (36 l.) | AmeliorationStatutDeplacement < Amelioration | Amélioration : chaque ennemi que le joueur déplace (repoussé ou attiré) pose un statut, sur le joueur et/ou sur cet ennemi.
- `systemes/objets/amelioration_statut_roulade.gd` (15 l.) | AmeliorationStatutRoulade < Amelioration | Amélioration : après chaque roulade, le joueur reçoit un statut pendant quelques secondes.
- `systemes/objets/amelioration_statut_zone.gd` (17 l.) | AmeliorationStatutZone < Amelioration | Amélioration : tant que le joueur se tient dans une zone au sol de cet élément, il porte un statut (renouvelé à chaque effet de la zone, environ toutes les 0,5 s).
- `systemes/objets/amelioration_supersub.gd` (52 l.) | AmeliorationSupersub < Amelioration | Amélioration « Supersub » (élément combiné Supersub = Vent + Foudre, étape 172). | utilise : EtatSupersub | utilisé par : etat_supersub
- `systemes/objets/amelioration_the_loved.gd` (58 l.) | AmeliorationTheLoved < AmeliorationCompagnon | Carte « The Loved » de l'élément Ébullition (Feu 7 + Eau 7, étape 403). | utilise : CompagnonAmour, SceneCombinaison, TheLoved | utilisé par : canalisation_loved, dernier_battement, the_loved
- `systemes/objets/amelioration_the_lover.gd` (56 l.) | AmeliorationTheLover < AmeliorationCompagnon | Carte « The Lover » de l'élément Ébullition (Feu 7 + Eau 7, étape 402). | utilise : CompagnonAmour, SceneCombinaison, TheLover | utilisé par : the_lover
- `systemes/objets/amelioration_trainee_tornade.gd` (16 l.) | AmeliorationTraineeTornade < Amelioration | Amélioration « Tempête de fuego 2 » : la tornade de feu laisse derrière elle une traînée de zones de feu (des sols enflammés). | utilisé par : tornade_feu
- `systemes/objets/amelioration_typhon.gd` (49 l.) | AmeliorationTyphon < Amelioration | Amélioration « Typhon mystique » (élément combiné Njord = Eau + Vent, étape 168). | utilise : TyphonMystique | utilisé par : eau_typhon, typhon_mystique
- `systemes/objets/amelioration_utilisation_sort.gd` (21 l.) | AmeliorationUtilisationSort < Amelioration | Amélioration générale « Focus » : le sort du joueur gagne une utilisation d'affilée, comme avec le Parchemin d'écho (ObjetUtilisationSort), mais proposée sur la carte « Élément neutre ».
- `systemes/objets/objet.gd` (218 l.) | Objet < Bonus | Un objet : un bonus passif gardé jusqu'à la fin de la partie.
- `systemes/objets/objet_arc_elementaire.gd` (67 l.) | ObjetArcElementaire < Objet | Effet déclenché : quand un coup du joueur touche un ennemi chargé d'un statut (ex.
- `systemes/objets/objet_buveuse.gd` (61 l.) | ObjetBuveuse < Objet | Objet NEUTRE « La buveuse » (étape 518, demande du 24/12/2026) : | utilise : AmeSoeur | utilisé par : essai_livraison, essai_nouveautes
- `systemes/objets/objet_cendre.gd` (63 l.) | ObjetCendre < Objet | Objet NEUTRE « Cendre de grâce » (étape 552, demande du 25/12/2026) : | utilisé par : essai_livraison, essai_lotus
- `systemes/objets/objet_chute_goutte.gd` (130 l.) | ObjetChuteGoutte < Objet | Objet d'EAU (étape 548, demande du 24/12/2026) : | utilise : AnneauSerpent, MainGeante, ProjectileChercheur, ProtectionEnnemi | utilisé par : essai_danaides, projectile_chercheur
- `systemes/objets/objet_cout_roulade.gd` (15 l.) | ObjetCoutRoulade < Objet | Objet de roulade : chaque roulade coûte moins d'énergie (voir Endurance et Roulade.cout_reel).
- `systemes/objets/objet_cumuls_max.gd` (19 l.) | ObjetCumulsMax < Objet | Objet : un malus que le joueur pose sur les ennemis peut se cumuler davantage.
- `systemes/objets/objet_degats_a_terre.gd` (23 l.) | ObjetDegatsATerre < Objet | Objet NEUTRE « Talon d'Achille » (étape 591, demande du 28/12/2026) : | utilisé par : ennemi, statuts
- `systemes/objets/objet_degats_contre_statut.gd` (30 l.) | ObjetDegatsContreStatut < Objet | Objet : tes coups font plus de dégâts aux ennemis qui portent un statut. | utilisé par : ennemi
- `systemes/objets/objet_degats_deplacement.gd` (39 l.) | ObjetDegatsDeplacement < Objet | Objet : chaque ennemi que le joueur DÉPLACE (repoussé ou attiré par le vent, la Bourrasque, la Roulade tempête, ou un coup très fort) subit des dégâts en plus.
- `systemes/objets/objet_degats_niveau_neutre.gd` (15 l.) | ObjetDegatsNiveauNeutre < Objet | Objet NEUTRE (étape 269, demande du 11/12/2026) :
- `systemes/objets/objet_degats_projectiles.gd` (22 l.) | ObjetDegatsProjectiles < Objet | Objet : les projectiles du joueur font plus de dégâts (ex.
- `systemes/objets/objet_degats_zone.gd` (18 l.) | ObjetDegatsZone < Objet | Objet : tant que le joueur se tient dans une zone au sol de cet élément, ses coups qui portent cet élément font plus de dégâts. | utilise : ZoneElement
- `systemes/objets/objet_duree_bonus_sorts.gd` (25 l.) | ObjetDureeBonusSorts < Objet | Objet NEUTRE (étape 271, demande du 11/12/2026) : | utilisé par : lanceur_sort, pouvoirs_buddy
- `systemes/objets/objet_duree_statuts.gd` (21 l.) | ObjetDureeStatuts < Objet | Objet : les malus que le joueur pose sur les ennemis (brûlure, charges de foudre, mouillé...) durent plus longtemps (pas les étourdissements depuis l'étape 174 :
- `systemes/objets/objet_eclats_dernier_coup.gd` (21 l.) | ObjetEclatsDernierCoup < Objet | Objet : quand le DERNIER coup du combo touche un ennemi, des projectiles d'un statut jaillissent de lui (pour chaque ennemi touché) et filent vers les ennemis les plus proches.
- `systemes/objets/objet_eclats_sur_coup.gd` (26 l.) | ObjetEclatsSurCoup < Objet | Objet : quand une attaque (arme) ou un sort du joueur touche un ennemi qui porte déjà un statut, des projectiles de ce statut jaillissent de lui, comme quand il « éclate ».
- `systemes/objets/objet_element_coup_final.gd` (14 l.) | ObjetElementCoupFinal < Objet | Effet déclenché : un coup précis du combo (le 3e par défaut) porte un élément en plus.
- `systemes/objets/objet_elementaire.gd` (35 l.) | ObjetElementaire < Objet | Objet élémentaire : il renforce un élément sur tous les coups du joueur qui le portent.
- `systemes/objets/objet_energie_max.gd` (15 l.) | ObjetEnergieMax < Objet | Objet : la barre d'ÉNERGIE du héros est plus grande jusqu'à la fin de la partie (la place en plus arrive pleine).
- `systemes/objets/objet_essence_poursuite.gd` (34 l.) | ObjetEssencePoursuite < Objet | Objet : l'« Essence de poursuite » (donnees/objets/essence_de_poursuite.tres, étape 441) : | utilise : SpecialeOfferte | utilisé par : projection_ennemi
- `systemes/objets/objet_explosion_victoire.gd` (58 l.) | ObjetExplosionVictoire < Objet | Objet de FEU (étape 518, demande du 24/12/2026) :
- `systemes/objets/objet_force.gd` (36 l.) | ObjetForce < Objet | Objet : chaque roulade (esquive) donne au joueur 1 cumul d'un statut de renfort, la « Force » (donnees/statuts/force.tres :
- `systemes/objets/objet_force_break.gd` (27 l.) | ObjetForceBreak < Objet | Objet de FEU (étape 578, demande du 28/12/2026) : | utilise : Maudit | utilisé par : barre_break
- `systemes/objets/objet_goutte_soin.gd` (48 l.) | ObjetGoutteSoin < Objet | Objet : à chaque soin reçu par le joueur (orbe d'eau, Sangsue, Coupe du vainqueur...), une goutte d'eau jaillit de lui et file vers l'ennemi le plus proche. | utilise : ProjectileChercheur
- `systemes/objets/objet_invulnerabilite_roulade.gd` (16 l.) | ObjetInvulnerabiliteRoulade < Objet | Objet de roulade : le joueur reste invulnérable plus longtemps quand il roule (ex.
- `systemes/objets/objet_orbe_deplacement.gd` (41 l.) | ObjetOrbeDeplacement < Objet | Objet de VENT (étape 518, demande du 24/12/2026) :
- `systemes/objets/objet_orbe_eclairs.gd` (39 l.) | ObjetOrbeEclairs < Objet | Objet de FOUDRE (étape 300, demande du 18/12/2026) : | utilisé par : eclair, paratonnerre, pouvoirs_rouquine
- `systemes/objets/objet_projection_en_chaine.gd` (52 l.) | ObjetProjectionEnChaine < Objet | Objet : un ennemi PROJETÉ qui en touche un autre le blesse et le projette à son tour (un peu). | utilise : LanceurSort | utilisé par : projection_ennemi
- `systemes/objets/objet_recharge_combo.gd` (42 l.) | ObjetRechargeCombo < Objet | Objet : à chaque 3e coup du combo, la recharge de l'attaque SPÉCIALE avance de « secondes » s.
- `systemes/objets/objet_renfort_invocations.gd` (23 l.) | ObjetRenfortInvocations < Objet | Objet NEUTRE (étape 275, demande du 11/12/2026) : | utilisé par : ame_soeur, amelioration_buddy, compagnon_amour, dernier_battement, rouquine, the_loved, the_lover
- `systemes/objets/objet_roulade_repousse.gd` (35 l.) | ObjetRouladeRepousse < Objet | Objet de roulade : les ennemis que le joueur traverse en roulant sont repoussés sur les côtés (une seule fois chacun par roulade).
- `systemes/objets/objet_salle_parfaite.gd` (41 l.) | ObjetSalleParfaite < Objet | Objets NEUTRES qui récompensent chaque « Salle parfaite ! » (étape 280, demande du 14/12/2026 ; | utilise : PieceOr | utilisé par : salles_parfaites
- `systemes/objets/objet_soin_en_plus.gd` (15 l.) | ObjetSoinEnPlus < Objet | Objet : chaque soin que reçoit le joueur lui rend quelques points de vie de plus (orbes d'eau, fontaine, Coupe du vainqueur, bonus de vie...).
- `systemes/objets/objet_soin_speciale.gd` (37 l.) | ObjetSoinSpeciale < Objet | Objet d'EAU (étape 578, demande du 28/12/2026) : | utilisé par : endurance, essai_energie, reaction_coup
- `systemes/objets/objet_soin_statut.gd` (57 l.) | ObjetSoinStatut < Objet | Effet déclenché : chaque malus (statut) que le joueur pose sur un ennemi lui rend des points de vie, et aussi (si coché) chaque fois qu'un malus « agit », c'est-à-dire inflige des dégâts dan | utilise : ZoneElement
- `systemes/objets/objet_soin_victoire.gd` (15 l.) | ObjetSoinVictoire < Objet | Effet déclenché : chaque ennemi vaincu rend quelques points de vie au joueur.
- `systemes/objets/objet_soin_zone.gd` (33 l.) | ObjetSoinZone < Objet | Objet : le joueur est soigné quand il se tient dans une zone au sol de cet élément.
- `systemes/objets/objet_sort_sur_victoire.gd` (20 l.) | ObjetSortSurVictoire < Objet | Objet : chaque ennemi que le joueur achève l'aide à retrouver son sort :
- `systemes/objets/objet_speciale_renforcee.gd` (81 l.) | ObjetSpecialeRenforcee < Objet | Objet : tous les « coups_necessaires » DERNIERS coups du combo (le 3e) qui touchent, la prochaine attaque SPÉCIALE fait plus de dégâts (une seule fois, puis on recommence à compter).
- `systemes/objets/objet_statut_combo.gd` (22 l.) | ObjetStatutCombo < Objet | Objet : un coup précis du combo (ex.
- `systemes/objets/objet_statut_pose.gd` (39 l.) | ObjetStatutPose < Objet | Objet : quand le joueur pose un certain statut sur un ennemi (ex. | utilise : Eclair
- `systemes/objets/objet_statut_sur_etourdissement.gd` (17 l.) | ObjetStatutSurEtourdissement < Objet | Objet : chaque fois que le joueur ÉTOURDIT un ennemi (un statut qui immobilise :
- `systemes/objets/objet_statut_tous_les_coups.gd` (36 l.) | ObjetStatutTousLesCoups < Objet | Objet : tous les « coups_necessaires » coups de l'arme qui touchent un ennemi, le JOUEUR reçoit un statut pendant « duree » secondes.
- `systemes/objets/objet_trainee_roulade.gd` (25 l.) | ObjetTraineeRoulade < Objet | Objet de roulade : la roulade laisse derrière elle une traînée de zones au sol qui posent un élément sur les ennemis (ex. | utilise : ZoneElement
- `systemes/objets/objet_transmission_statut.gd` (29 l.) | ObjetTransmissionStatut < Objet | Effet déclenché : quand un ennemi meurt, les cumuls d'un statut qu'il portait (ex.
- `systemes/objets/objet_utilisation_sort.gd` (23 l.) | ObjetUtilisationSort < Objet | Objet : le sort du joueur gagne des utilisations d'affilée (ex.
- `systemes/objets/objet_vie_max.gd` (14 l.) | ObjetVieMax < Objet | Objet : le joueur gagne des points de vie maximum (et il est soigné d'autant tout de suite).
- `systemes/objets/objet_vitesse_attaque.gd` (16 l.) | ObjetVitesseAttaque < Objet | Objet : le joueur gagne une part de sa vitesse de déplacement en vitesse d'attaque.

### systemes
- `systemes/options.gd` (190 l.) | - < Node | Autoload « Options » : les réglages choisis par la personne qui joue (menu Pause). | utilise : PageWeb
- `systemes/page_web.gd` (98 l.) | PageWeb < RefCounted | Ce que le jeu dit à la page du navigateur (étape 543), seulement sur la version web. | utilisé par : boite_noire, jeu, options, reglages_image, statistiques

### systemes/partie
- `systemes/partie/enchainement_mondes.gd` (164 l.) | EnchainementMondes < Node | QUEL MONDE APRÈS CELUI-CI ? (étape 576, demande du 28/12/2026) Une partie traverse toujours 4 mondes : | utilise : DeroulementPartie, Monde | utilisé par : partie
- `systemes/partie/evenement_salle.gd` (25 l.) | EvenementSalle < Resource | Un « événement de salle » : une surprise qui peut tomber sur une salle de combat en y entrant (pas la salle du boss, ni la fontaine). | utilisé par : partie, salle | scènes : niveaux/partie.tscn
- `systemes/partie/monde.gd` (98 l.) | Monde < Resource | Un monde de la partie (les Ruines, le Glacier...) : | utilise : AmbianceMonde, DecorMonde, RegleMonde, TypeSalle | utilisé par : enchainement_mondes, essai_ennemis, essai_images, essai_livraison, essai_memoire, essai_taniere, impact_chute, jeu, menu_outils, partie, photos_echecs, photos_gambit, photos_veuve, verifier_ennemis, zango | scènes : acteurs/pnj/zango.tscn, niveaux/partie.tscn
- `systemes/partie/regle_monde.gd` (85 l.) | RegleMonde < Resource | La RÈGLE d'un monde (étape 461) : ce qui rend sa façon de jouer différente des autres (les tapis roulants de l'Horlogerie, les projecteurs du Cirque...). | utilisé par : grand_decor_cirque, monde, regle_projecteurs, regle_tapis, regle_tours
- `systemes/partie/regle_projecteurs.gd` (29 l.) | RegleProjecteurs < RegleMonde | La règle du Cirque des cauchemars (étape 465, refaite à l'étape 476) : | utilise : Projecteur, TirageVedette
- `systemes/partie/regle_tapis.gd` (91 l.) | RegleTapis < RegleMonde | La règle de l'Horlogerie (étape 461) : dans chaque salle, une grande roue dentée et des tapis roulants, posés à plat dans le sol, transportent tout ce qui est dessus (voir SolMouvant). | utilise : GrandeRoue, SolMouvant, TapisRoulant
- `systemes/partie/regle_tours.gd` (18 l.) | RegleTours < RegleMonde | La règle de l'Échiquier (étape 510) : chacun son tour. | utilise : TourDeJeu
- `systemes/partie/type_salle.gd` (46 l.) | TypeSalle < Resource | Un type de salle (« Combat », « Combat difficile », « Fontaine de soin », « Mini-boss »). | utilisé par : essai_combat, essai_combos, essai_danaides, essai_images, essai_livraison, essai_taniere, essai_valseuse, monde, partie, photographe, photos_echecs, photos_nouveautes, salle, verifier_ennemis, zango | scènes : niveaux/partie.tscn

### systemes/progression
- `systemes/progression/bonus.gd` (213 l.) | Bonus < Resource | Un bonus proposé au joueur quand il monte de niveau. | scènes : acteurs/pnj/loterie.tscn
- `systemes/progression/bonus_element.gd` (133 l.) | BonusElement < Bonus | Un bonus qui imprègne une partie du set d'attaques d'un élément : | utilise : CoupsElementaires | utilisé par : bonus_potion
- `systemes/progression/bonus_general.gd` (80 l.) | BonusGeneral < Bonus | Un bonus « général » de montée de niveau : une amélioration simple du personnage (vie, dégâts, vitesse, recharge, roulade), sans élément.
- `systemes/progression/bonus_potion.gd` (46 l.) | BonusPotion < BonusElement | Une carte d'élément de la spéciale quand la spéciale choisie est la POTION (étape 215, demande du 05/12/2026).
- `systemes/progression/bonus_sort.gd` (30 l.) | BonusSort < Bonus | Un trésor qui donne un sort. Le joueur n'a qu'un sort : | utilisé par : hud, inventaire
- `systemes/progression/catalogue_bonus.gd` (57 l.) | CatalogueBonus < Resource | La liste de tous les bonus qui peuvent être proposés au joueur. | utilise : ObjetsRetires | utilisé par : coffre, doxe, essai_combat, essai_danaides, essai_lot_30b, essai_memoire, essai_personnages, hud, menu_outils, photos_menus, shopper, voyageur
- `systemes/progression/catalogue_collection.gd` (24 l.) | CatalogueCollection < Resource | La liste de tout ce que la Collectionneuse peut débloquer (fichier donnees/collection/catalogue.tres). | utilise : Deblocage, Exploit | utilisé par : progression
- `systemes/progression/deblocage.gd` (17 l.) | Deblocage < Resource | Une chose à débloquer chez la Collectionneuse, avec de l'Essence : | utilise : Exploit | utilisé par : catalogue_collection, liste_voyageur, menu_collection, progression
- `systemes/progression/experience.gd` (117 l.) | Experience < Node | Un composant qui donne au joueur de l'expérience et des niveaux. | utilisé par : joueur, plaque_joueur | scènes : acteurs/joueur/joueur.tscn
- `systemes/progression/exploit.gd` (31 l.) | Exploit < Resource | Un exploit : un défi à réussir en jouant, toutes parties confondues (ex. | utilisé par : catalogue_collection, deblocage, exploits, notification_nouveaute
- `systemes/progression/exploits.gd` (147 l.) | - < Node | Les exploits : des compteurs PERMANENTS qui s'additionnent d'une partie à l'autre (ennemis vaincus, roulades, soins des orbes d'eau...). | utilise : Exploit
- `systemes/progression/mise_a_jour.gd` (13 l.) | MiseAJour < Resource | Une mise à jour du jeu, lue sur le panneau en bois du hub (étape 222) : | utilisé par : notes_mises_a_jour, panneau_nouveautes
- `systemes/progression/niveaux_de_sort.gd` (36 l.) | NiveauxDeSort < RefCounted | Les niveaux de sort (2 et 3) que le joueur a DÉJÀ EUS pendant une partie (étape 533, demande du 24/12/2026). | utilisé par : essai_reglages, fiche_sort, lanceur_sort
- `systemes/progression/notes_mises_a_jour.gd` (18 l.) | NotesMisesAJour < Resource | La liste de toutes les mises à jour du jeu (donnees/mises_a_jour.tres), lue par le panneau en bois devant la statue du hub (étape 222). | utilise : MiseAJour | utilisé par : garde_materiaux, panneau_nouveautes, reseau
- `systemes/progression/objets_retires.gd` (43 l.) | ObjetsRetires < RefCounted | Les objets que le joueur a RETIRÉS de ses parties chez le Voyageur D.D (hub) : | utilisé par : catalogue_bonus, essai_lot_30b, liste_voyageur
- `systemes/progression/progression.gd` (256 l.) | - < Node | La progression PERMANENTE du joueur, gardée d'une partie à l'autre et même après avoir fermé le jeu. | utilise : CatalogueArmes, CatalogueCollection, CatalogueSorts, CoupDeblocable, Deblocage
- `systemes/progression/sets_enregistres.gd` (109 l.) | SetsEnregistres < RefCounted | Les SETS du maître d'armes (étape 587, demande du 28/12/2026) : | utilise : CatalogueArmes, CatalogueSorts, SpecialeArme | utilisé par : essai_menu_armes, liste_sets, menu_armes, verifier_coups

### systemes/reseau
- `systemes/reseau/bilan_coop.gd` (149 l.) | BilanCoop < Node | Ce que chaque joueur a fait pour l'équipe pendant une partie à plusieurs (étape 248, demande du 09/12/2026), pour la « cérémonie des meilleurs » qui suit l'écran de fin (interface/ceremonie. | utilisé par : lanceur_sort, reseau, reseau_base
- `systemes/reseau/reflets.gd` (316 l.) | RefletsReseau < Node | Coop (étape 322) : les « reflets ». | utilise : Buddy, CercleApparition, CompagnonAmour, DernierBattement, DisqueExplosion, EauTyphon, EffetSort, EpeeDamocles, EtatSupersub, FeuAuSol, FlecheCataclysme, LameHarpon, MarqueRappel, ModeleEffet, NuageKirin, RayonPlasma | utilisé par : reseau, reseau_base
- `systemes/reseau/reseau.gd` (564 l.) | - < ReseauAllies | Autoload « Reseau » : la coop en ligne (étape 302, premier essai). | utilise : BilanCoop, BoiteDialogue, Coequipier, Hud, ListeMidas, Maudit, NotesMisesAJour, Portail, RefletsReseau
- `systemes/reseau/reseau_allies.gd` (574 l.) | ReseauAllies < ReseauEnnemis | Coop en ligne, 3e étage de « Reseau » (voir reseau_base.gd) : | utilise : Aspiration, BourrasqueOnde, Buddy, CercleApparition, Coequipier, FissureLave, JoueurDistant, MareeLave, OndeDeChoc, OrbeDistante, OrbeEau, Parieur, ProjectileDistant, SouffleVent, ZoneMaudite | utilisé par : reseau
- `systemes/reseau/reseau_base.gd` (184 l.) | ReseauBase < Node | Coop en ligne, 1er étage de l'autoload « Reseau » : | utilise : BilanCoop, Coequipier, RefletsReseau | utilisé par : reseau_ennemis
- `systemes/reseau/reseau_ennemis.gd` (724 l.) | ReseauEnnemis < ReseauBase | Coop en ligne, 2e étage de « Reseau » (voir reseau_base.gd) : | utilise : BarreBreak, CercleApparition, Elite, FissureLave, GeyserFeu, JoueurDistant, MareeLave, MeteoreVolcan, OndeDeChoc, ProjectileDistant, ZoneMaudite | utilisé par : reseau_allies

### systemes
- `systemes/ressenti.gd` (206 l.) | - < Node | Autoload « Ressenti » : les petits effets qui donnent du poids aux coups (« game feel ») : | utilise : CameraSuiveuse

### systemes/sorts
- `systemes/sorts/catalogue_sorts.gd` (7 l.) | CatalogueSorts < Resource | La liste de tous les sorts du jeu (affichée chez le maître d'armes, où l'on choisit son sort de départ). | utilisé par : essai_combat, essai_memoire, essai_menu_armes, essai_reglages, lanceur_sort, liste_sets, menu_armes, progression, sets_enregistres, verifier_coups
- `systemes/sorts/sort.gd` (118 l.) | Sort < Resource | Un sort : une attaque spéciale lancée avec le bouton « sort » (L, molette, RB), puis un temps de recharge.

### systemes
- `systemes/statistiques.gd` (216 l.) | - < Node | Les statistiques de la partie en cours. C'est un « autoload » (comme Jeu) : | utilise : PageWeb

### systemes/verification
- `systemes/verification/essai_break.gd` (162 l.) | EssaiBreak < RefCounted | La barre de break des boss (étape 573), jouée pour de vrai pendant la séance « -- --photos --reglages --break ». | utilise : BarreBoss, BarreBreak, CameraSuiveuse, DeuxMains, EssaiNouveautes, EssaiReglages, EssaiRush, MainGeante, VeuveMinuit | utilisé par : essai_maudit, essai_reglages
- `systemes/verification/essai_combat.gd` (320 l.) | - < Node | UN COMBAT SANS FIN (étape 550), pour l'enquête sur l'image coupée des iPhone : | utilise : BoiteDialogue, CarteChoix, CartePostale, CatalogueArmes, CatalogueBonus, CatalogueSorts, TypeSalle
- `systemes/verification/essai_combinaisons.gd` (247 l.) | EssaiCombinaisons < RefCounted | La livraison de l'atelier du 24/12/2026 (étapes 537 à 541), jouée pour de vrai pendant la séance « -- --photos --reglages --combinaisons » : | utilise : AppelCompagnon, CameraSuiveuse, CinematiqueCombinaison, EssaiNouveautes, EssaiReglages, EtatPlasma, EtatSupersub, NuageKirin, ObscuriteSalle, OrbeEau, ReactionElementaire | utilisé par : essai_lot_30b, essai_reglages, essai_scenes, essai_sorts_28
- `systemes/verification/essai_combos.gd` (267 l.) | EssaiCombos < RefCounted | Le lot du 25/12/2026, 3e partie (étape 562), joué pour de vrai pendant la séance « -- --photos --reglages --combos » : | utilise : EssaiLotus, EssaiNouveautes, EssaiReglages, EtatPlasma, Hud, SpecialeArme, TexteEcran, TypeSalle | utilisé par : essai_reglages, essai_rush
- `systemes/verification/essai_cout_des_coups.gd` (218 l.) | EssaiCoutDesCoups < RefCounted | L'énergie des coups d'arme et la trace jaune (étapes 604 et 605), jouées pour de vrai pendant la séance « -- --photos --reglages --cout-des-coups » : | utilise : CatalogueArmes, EssaiLotus, EssaiNouveautes, EssaiReglages, EssaiScenes, SpecialeArme, TechniqueEnLAir, TextesArmes | utilisé par : essai_reglages
- `systemes/verification/essai_danaides.gd` (307 l.) | EssaiDanaides < RefCounted | Le 3e lot du 24/12/2026 (étapes 546 à 549), joué pour de vrai pendant la séance « -- --photos --reglages --danaides [--salle] » : | utilise : BoiteDialogue, CatalogueBonus, EssaiNouveautes, EssaiReglages, ObjetChuteGoutte, ProjectileChercheur, ProtectionEnnemi, TypeSalle | utilisé par : essai_reglages
- `systemes/verification/essai_en_l_air.gd` (256 l.) | EssaiEnLAir < RefCounted | Le lot du 25/12/2026, 2e partie (étapes 557 à 561), joué pour de vrai pendant la séance « -- --photos --reglages --en-l-air » : | utilise : ArcsPlasma, CameraSuiveuse, EnLAir, EssaiLotus, EssaiNouveautes, EssaiReglages | utilisé par : essai_reglages
- `systemes/verification/essai_energie.gd` (367 l.) | EssaiEnergie < RefCounted | Le 2e lot du 28/12/2026 (étapes 591 à 594), joué pour de vrai pendant la séance « -- --photos --reglages --energie » : | utilise : BouclierMagique, EchoRuines, Endurance, EssaiLotus, EssaiNouveautes, EssaiReglages, ObjetSoinSpeciale, ProtectionEnnemi, RoiDesCendres, SpecialeArme, TechniqueEnLAir, TextesArmes, TraitDeRune | utilisé par : essai_lot_30b, essai_reglages, essai_taniere
- `systemes/verification/essai_ennemis.gd` (165 l.) | EssaiEnnemis < Node | Les ennemis des mondes à part (étape 462), un par un, pour le banc d'essai de l'image (essai_images.gd) : | utilise : BouclierMagique, DiableEnBoite, Imitateur, LanceurCouteaux, Monde, PionGladiateur | utilisé par : essai_images
- `systemes/verification/essai_images.gd` (347 l.) | - < Node | Le BANC D'ESSAI de l'image (étape 444), lancé par GitHub (jamais pendant une vraie partie) avec « -- --essai-images ». | utilise : CartePostale, ConstructeurDecor, EssaiEnnemis, GrandDecor, MarcheNoirBoss, Monde, TypeSalle
- `systemes/verification/essai_livraison.gd` (427 l.) | EssaiLivraison < RefCounted | Les huit livraisons de l'atelier 3D du 28/12/2026 (étapes 595 à 600), jouées pour de vrai pendant la séance de photos : | utilise : AppelCompagnon, Aspiration, CoupsElementaires, DernierBattement, EssaiLotus, EssaiNouveautes, EssaiReglages, EssaiSorts28, EtatPlasma, MalusElementaires, Monde, ObjetBuveuse, ObjetCendre, Portail, SpecialeArme, TechniqueEnLAir | utilisé par : essai_lot_30, essai_reglages
- `systemes/verification/essai_lot_30.gd` (360 l.) | EssaiLot30 < RefCounted | Le lot du 30/12/2026 (étapes 612 à 619), joué pour de vrai pendant la séance « -- --photos --reglages --lot-30 combat » ou « ... | utilise : CireAuSol, Embrasement, EssaiLivraison, EssaiLotus, EssaiNouveautes, EssaiReglages, FeuAuSol, FissureLave, MareSerpent, MareeLave, Maudit, ZoneRonde | utilisé par : essai_lot_30b, essai_reglages
- `systemes/verification/essai_lot_30b.gd` (346 l.) | EssaiLot30b < RefCounted | Le 2e lot du 30/12/2026 (étapes 620 à 630), joué pour de vrai pendant la séance « -- --photos --reglages --lot-30b regles » (les pylônes de l'Écho, le bouclier du Coucou, la Rafale tenue, l' | utilise : BarreBoss, BarreBreak, BouclierMagique, CatalogueBonus, CinematiqueCombinaison, Coucou, EssaiCombinaisons, EssaiEnergie, EssaiLot30, EssaiLotus, EssaiNouveautes, EssaiReglages, EssaiSorts28, ObjetsRetires | utilisé par : essai_projete, essai_reglages
- `systemes/verification/essai_lotus.gd` (265 l.) | EssaiLotus < RefCounted | Le lot du 25/12/2026 (étapes 551 à 555), joué pour de vrai pendant la séance « -- --photos --reglages --lotus » : | utilise : EnLAir, EssaiNouveautes, EssaiReglages, ObjetCendre, SpecialeArme | utilisé par : essai_combos, essai_cout_des_coups, essai_en_l_air, essai_energie, essai_livraison, essai_lot_30, essai_lot_30b, essai_miroirs, essai_projete, essai_reglages, essai_rugit, essai_rush, essai_sorts_28, essai_taniere, essai_ten_chi_jin, essai_tigre, essai_valseuse
- `systemes/verification/essai_maudit.gd` (200 l.) | EssaiMaudit < RefCounted | Les trois grandes attaques et les trois actes de M le Maudit (étape 583), joués pour de vrai pendant la séance « -- --photos --reglages --maudit » : | utilise : BarreBoss, EclipseMaudite, EssaiBreak, EssaiNouveautes, EssaiReglages, FantomeMaudit, Maudit, ObscuriteSalle | utilisé par : essai_reglages
- `systemes/verification/essai_memoire.gd` (222 l.) | - < Node | LA MÉMOIRE GRAPHIQUE (étape 542), mesurée par GitHub dans un vrai navigateur, sur la version web du jeu (« -- --essai-memoire », lancé par .github/workflows/essai_web.yml). | utilise : CartePostale, CatalogueBonus, CatalogueSorts, Inventaire, Lettres, Lexique, ListeVoyageur, MenuArmes, Monde
- `systemes/verification/essai_menu_armes.gd` (257 l.) | EssaiMenuArmes < RefCounted | Le nouveau menu du maître d'armes (étapes 585 à 588), essayé pour de vrai pendant la séance « -- --photos --reglages --menu-armes » : | utilise : BoutonSur, CarteChoix, CatalogueArmes, CatalogueSorts, FenetreCoup, ListeSets, MenuArmes, SetsEnregistres | utilisé par : essai_reglages
- `systemes/verification/essai_miroirs.gd` (135 l.) | EssaiMiroirs < RefCounted | Les Miroirs de givre de la Valseuse (modèle de l'atelier 3D, étape 644), joués pour de vrai pendant la séance « -- --monde 1 --photos --reglages --miroirs » : | utilise : EssaiLotus, EssaiNouveautes, EssaiValseuse, MiroirGivre, ValseuseGivre | utilisé par : essai_reglages
- `systemes/verification/essai_nouveautes.gd` (218 l.) | EssaiNouveautes < RefCounted | Les règles du lot du 24/12/2026, jouées pour de vrai pendant la séance de photos (« -- --photos --nouveautes ») : | utilise : ObjetBuveuse, Resurgence, SpecialeArme, SpecialeOfferte | utilisé par : essai_break, essai_combinaisons, essai_combos, essai_cout_des_coups, essai_danaides, essai_en_l_air, essai_energie, essai_livraison, essai_lot_30, essai_lot_30b, essai_lotus, essai_maudit, essai_miroirs, essai_personnages, essai_projete, essai_reglages, essai_rugit, essai_rush, essai_scenes, essai_sorts_28, essai_ten_chi_jin, essai_tigre, essai_typhon, essai_valseuse, photos_nouveautes
- `systemes/verification/essai_personnages.gd` (306 l.) | EssaiPersonnages < RefCounted | Les livraisons du 31/12/2026 (étapes 637 à 640), jouées pour de vrai pendant la séance « -- --photos --reglages --personnages soin », « vampire », « parieur » ou « shopper » (le Vampire : | utilise : CatalogueBonus, EffetSoin, EssaiNouveautes, Hud, ModeleShopper, Parieur, Vampire | utilisé par : essai_reglages
- `systemes/verification/essai_projete.gd` (76 l.) | EssaiProjete < RefCounted | Les deux livraisons du 30/12/2026 (étapes 632 et 633), jouées pour de vrai pendant la séance « -- --photos --reglages --projete » : | utilise : EssaiLot30b, EssaiLotus, EssaiNouveautes, EssaiReglages, EssaiSorts28, PoussiereProjection | utilisé par : essai_reglages
- `systemes/verification/essai_reglages.gd` (440 l.) | EssaiReglages < RefCounted | Le 2e lot du 24/12/2026 (étapes 529 à 534), joué pour de vrai pendant la séance de photos (« -- --photos --reglages ») : | utilise : CarteChoix, CatalogueSorts, EnLAir, EssaiBreak, EssaiCombinaisons, EssaiCombos, EssaiCoutDesCoups, EssaiDanaides, EssaiEnLAir, EssaiEnergie, EssaiLivraison, EssaiLot30, EssaiLot30b, EssaiLotus, EssaiMaudit, EssaiMenuArmes | utilisé par : essai_break, essai_combinaisons, essai_combos, essai_cout_des_coups, essai_danaides, essai_en_l_air, essai_energie, essai_livraison, essai_lot_30, essai_lot_30b, essai_lotus, essai_maudit, essai_projete, essai_rugit, essai_rush, essai_scenes, essai_sorts_28, essai_taniere, essai_ten_chi_jin, essai_tigre, essai_typhon, photographe
- `systemes/verification/essai_rugit.gd` (112 l.) | EssaiRugit < RefCounted | La Charge du tigre avec la livraison de l'atelier 3D (étape 574), jouée pour de vrai pendant la séance « -- --photos --reglages --rugit » : | utilise : EffetAtelier, EssaiLotus, EssaiNouveautes, EssaiReglages, EssaiRush | utilisé par : essai_reglages
- `systemes/verification/essai_rush.gd` (310 l.) | EssaiRush < RefCounted | Les deux coups des étapes 563 et 565 (demande du 25/12/2026), joués pour de vrai pendant la séance « -- --photos --reglages --rush » : | utilise : EssaiCombos, EssaiLotus, EssaiNouveautes, EssaiReglages, TechniqueEnLAir | utilisé par : essai_break, essai_reglages, essai_rugit, essai_tigre
- `systemes/verification/essai_scenes.gd` (198 l.) | EssaiScenes < RefCounted | Pourquoi la scène d'une combinaison ne se voit-elle pas en partie ? (demande du 26/12/2026) Ici, le héros se bat POUR DE VRAI pendant que la combinaison se déclenche : | utilise : AppelCompagnon, CinematiqueCombinaison, EssaiCombinaisons, EssaiNouveautes, EssaiReglages, Hud | utilisé par : essai_cout_des_coups, essai_reglages
- `systemes/verification/essai_sorts_28.gd` (333 l.) | EssaiSorts28 < RefCounted | Les sorts et les invocations du lot du 28/12/2026 (étapes 579 à 581), joués pour de vrai pendant la séance « -- --photos --reglages --sorts » : | utilise : AmeSoeur, AppelCompagnon, CompagnonAmour, EssaiCombinaisons, EssaiLotus, EssaiNouveautes, EssaiReglages, TheLoved, ZoneRonde | utilisé par : essai_livraison, essai_lot_30b, essai_projete, essai_reglages
- `systemes/verification/essai_taniere.gd` (175 l.) | EssaiTaniere < RefCounted | Les deux livraisons de l'atelier 3D du 28/12/2026 au soir, jouées pour de vrai : | utilise : EchoRuines, EffetAtelier, EssaiEnergie, EssaiLotus, EssaiReglages, Monde, StatueEcho, TypeSalle | utilisé par : essai_reglages
- `systemes/verification/essai_ten_chi_jin.gd` (121 l.) | EssaiTenChiJin < RefCounted | Les nouveaux coups de l'étape 582, joués pour de vrai pendant la séance « -- --photos --reglages --jet » : | utilise : EssaiLotus, EssaiNouveautes, EssaiReglages, TechniqueEnLAir, TechniqueTenChiJin | utilisé par : essai_reglages
- `systemes/verification/essai_tigre.gd` (276 l.) | EssaiTigre < RefCounted | Le lot du 25/12/2026, 4e partie (étapes 569 à 572), joué pour de vrai pendant la séance « -- --photos --reglages --tigre » : | utilise : EssaiLotus, EssaiNouveautes, EssaiReglages, EssaiRush, PresencesInvocations, Rouquine, SpecialeArme | utilisé par : essai_reglages
- `systemes/verification/essai_typhon.gd` (70 l.) | EssaiTyphon < RefCounted | Le ruban et le dragon d'eau du Typhon mystique (étapes 535 et 536), joués pour de vrai pendant la séance « -- --photos --reglages --typhon » : | utilise : EssaiNouveautes, EssaiReglages, OrbeEau, TyphonMystique | utilisé par : essai_reglages
- `systemes/verification/essai_valseuse.gd` (306 l.) | EssaiValseuse < RefCounted | La ronde de glace de la Valseuse de givre (étape 636), jouée pour de vrai pendant la séance « -- --monde 2 --photos --reglages --valseuse » : | utilise : BarreBoss, BarreBreak, CercleDeGlace, DanseuseGivre, EssaiLotus, EssaiNouveautes, ProtectionEnnemi, RondeDeGlace, TypeSalle, ValseuseGivre | utilisé par : essai_miroirs, essai_reglages
- `systemes/verification/essai_veuve.gd` (296 l.) | - < RefCounted | L'essai de la Veuve de minuit (étape 508), dans sa vraie salle, pendant la vérification lancée par GitHub (verifier_decor.gd).
- `systemes/verification/photographe.gd` (605 l.) | - < Node | Le PHOTOGRAPHE (étape 459) : il met en scène de vrais moments du jeu (le Blaster, une Tempête de fuego, le Loup-garou qui souffle...), fige tout, et prend des photos avec une caméra à lui. | utilise : BarreVieEnnemi, CartePostale, ConstructeurDecor, EssaiReglages, EtatPlasma, GrandDecor, MeteoreVolcan, NuageKirin, ParticulesAmbiance, PhotosEchecs, PhotosGambit, PhotosMenus, PhotosNouveautes, PhotosTenues, PhotosVeuve, ReactionElementaire
- `systemes/verification/photos_echecs.gd` (249 l.) | PhotosEchecs < RefCounted | Les Deux Mains (étape 526), boss de l'Échiquier, pour le photographe (« --photos --echecs ») : | utilise : BarreBoss, Camp, DeuxMains, MainGeante, Monde, PionGladiateur, TypeSalle | utilisé par : photographe, photos_gambit
- `systemes/verification/photos_gambit.gd` (231 l.) | PhotosGambit < RefCounted | Gambit, la boîte affamée (étape 527) pour le photographe (« -- --photos --gambit ») : | utilise : Camp, Gambit, Monde, PhotosEchecs, PieceEchecs, PionGladiateur, TourDeJeu | utilisé par : photographe
- `systemes/verification/photos_menus.gd` (169 l.) | PhotosMenus < RefCounted | Tous les écrans de l'interface (étape 494, style « Verre »), pour le photographe (« -- --photos --menus ») : | utilise : BarreBoss, CatalogueBonus, Hud, ListeMidas, MenuArmes, TexteEcran | utilisé par : photographe
- `systemes/verification/photos_nouveautes.gd` (63 l.) | PhotosNouveautes < RefCounted | Les nouveautés du lot du 24/12/2026 (étapes 519 et suivantes), pour le photographe (« -- --photos --nouveautes ») : | utilise : EssaiNouveautes, RoueLoterie, TypeSalle | utilisé par : photographe
- `systemes/verification/photos_ressenti.gd` (196 l.) | PhotosRessenti < RefCounted | Les effets « juteux » (étapes 485 à 491), pour le photographe (« -- --photos --ressenti ») : | utilise : CarteChoix, EffetTouche, Hud, Rideau
- `systemes/verification/photos_tenues.gd` (95 l.) | PhotosTenues < RefCounted | Les tenues du héros et les personnages du hub (étape 479), pour le photographe (photographe.gd, « -- --photos --monde 0 --tenues ») : | utilisé par : photographe
- `systemes/verification/photos_veuve.gd` (216 l.) | PhotosVeuve < RefCounted | La Veuve de minuit, le boss de l'Horlogerie (étape 508), pour le photographe (« -- --photos --veuve ») : | utilise : Monde, VeuveMinuit | utilisé par : photographe
- `systemes/verification/verifier_coups.gd` (85 l.) | VerifierCoups < RefCounted | Le menu du maître d'armes (étapes 585 à 588), vérifié à chaque construction du jeu : | utilise : CatalogueArmes, CatalogueSorts, ScenesDesCoups, SetsEnregistres, TheatreCoup | utilisé par : verifier_decor
- `systemes/verification/verifier_decor.gd` (928 l.) | - < Node | Une vérification lancée par GitHub à chaque construction de la version web (jamais pendant une vraie partie). | utilise : Buddy, FormeAtelier, VerifierCoups, VerifierEnnemis
- `systemes/verification/verifier_ennemis.gd` (60 l.) | VerifierEnnemis < RefCounted | Les ennemis de chaque salle (étape 606), vérifiés à chaque construction du jeu : | utilise : Monde, TypeSalle | utilisé par : verifier_decor

### systemes/visuel
- `systemes/visuel/ambiance_monde.gd` (108 l.) | AmbianceMonde < Resource | L'ambiance lumineuse d'un monde : la couleur et la direction du soleil (ou de la lune), la couleur des zones à l'ombre, la brume, le halo autour de ce qui brille, les couleurs de l'image, la | utilise : ConstructeurDecor, ParticulesAmbiance, Vignette | utilisé par : clairiere, monde
- `systemes/visuel/catalogue_tenues.gd` (16 l.) | CatalogueTenues < Resource | La liste des tenues du héros proposées chez Zango le Dozo (onglet « Sapologie »), dans l'ordre d'affichage. | utilise : Tenue | utilisé par : zango
- `systemes/visuel/constructeur_decor.gd` (901 l.) | ConstructeurDecor < RefCounted | Construit le décor d'une salle d'après la fiche DecorMonde du monde : | utilise : DecorMonde, FusionDecor, GrandDecor, LueurDecor, MatieresDecor, OmbresContact, PiecesProvisoires, SelonQualite, SolMouvant | utilisé par : ambiance_monde, carte_postale, clairiere, constructeur_plein_air, decor_monde, essai_images, grand_decor, grand_decor_cirque, grand_decor_crypte, grand_decor_echiquier, grand_decor_glacier, grand_decor_horlogerie, grand_decor_ruines, grand_decor_volcan, horizon_decor, partie, photographe, porte_monde, rangement
- `systemes/visuel/constructeur_echiquier.gd` (145 l.) | ConstructeurEchiquier < ConstructeurPleinAir | Le décor d'une salle de l'Échiquier (étape 509). | utilise : SolEchiquier | utilisé par : decor_monde
- `systemes/visuel/constructeur_plein_air.gd` (463 l.) | ConstructeurPleinAir < ConstructeurDecor | Le décor d'une salle « en plein air » (étape 221 : | utilisé par : clairiere, constructeur_echiquier, decor_monde, grand_decor_ruines
- `systemes/visuel/corps_transparent.gd` (53 l.) | CorpsTransparent < RefCounted | Un très grand ennemi qui passe entre la caméra et le héros (les Deux Mains, étape 526) devient transparent tant qu'il le cache : | utilisé par : brume_vampire, main_geante
- `systemes/visuel/course_bras_en_arriere.gd` (118 l.) | CourseBrasEnArriere < SkeletonModifier3D | Une course « buste penché en avant, bras tendus vers l'arrière » (tenue Ninja de l'ombre, étape 249, demande du 10/12/2026). | utilisé par : modele_anime
- `systemes/visuel/decor_monde.gd` (150 l.) | DecorMonde < Resource | Le décor des salles d'un monde : les dalles du sol, les murs, les piliers et les objets posés le long des murs (tonneaux, torches, tombes...). | utilise : ConstructeurDecor, ConstructeurEchiquier, ConstructeurPleinAir | utilisé par : clairiere, constructeur_decor, monde, porte_monde
- `systemes/visuel/description_modele.gd` (134 l.) | DescriptionModele < Resource | La fiche d'un modèle 3D animé (le héros, un ennemi) :
- `systemes/visuel/echarpe_flottante.gd` (121 l.) | EcharpeFlottante < Node3D | Un long pan d'écharpe qui flotte derrière le personnage (tenue « Ninja de l'ombre », étape 242, demande du 08/12/2026 : | scènes : modeles/tenues/ninja.tscn, modeles/tenues/pans_voyageur.tscn
- `systemes/visuel/environnement_reglable.gd` (80 l.) | EnvironnementReglable < WorldEnvironment | L'environnement 3D d'un lieu (hub, partie, bac à sable), avec la luminosité et le contraste choisis par la personne qui joue (menu Pause > Options > Image, autoload Options). | utilisé par : ceremonie | scènes : niveaux/bac_a_sable.tscn, niveaux/hub.tscn, niveaux/partie.tscn
- `systemes/visuel/forme_atelier.gd` (43 l.) | FormeAtelier < MeshInstance3D | UN objet tiré d'un fichier de l'atelier 3D qui en contient plusieurs (étape 497 : | utilisé par : corps_veuve, eau_typhon, grande_aiguille, imperatrice, rangement, silhouette_couteaux, verifier_decor | scènes : acteurs/projectiles/balle_jongle.tscn, acteurs/projectiles/carte.tscn, acteurs/projectiles/lance_lumiere.tscn, acteurs/projectiles/oiseau_lumiere.tscn, acteurs/projectiles/rouage.tscn
- `systemes/visuel/formes_echecs.gd` (121 l.) | FormesEchecs < RefCounted | Les quatre PIÈCES D'ÉCHECS ENTIÈRES que les Deux Mains abattent (étape 526) : | utilisé par : deux_mains, main_geante, piece_geante, piece_glissante, pion_crache, rangement
- `systemes/visuel/garde_materiaux.gd` (547 l.) | - < Node | Autoload « GardeMateriaux » : il évite des ralentissements (étape 210). | utilise : CercleApparition, NotesMisesAJour

### systemes/visuel/grand_decor
- `systemes/visuel/grand_decor/dessins_cirque.gd` (139 l.) | DessinsCirque < RefCounted | De quoi fabriquer un cirque avec FormesDecor (étape 464, le monde du Cirque des cauchemars) : | utilisé par : grand_decor_cirque, provisoires_cirque, reperes_cirque
- `systemes/visuel/grand_decor/dessins_rouages.gd` (77 l.) | DessinsRouages < RefCounted | De quoi fabriquer des engrenages et des cadrans d'horloge avec FormesDecor (étape 460, le monde de l'Horlogerie) : | utilisé par : provisoires_horlogerie, reperes_horlogerie, rouages_tic_tac
- `systemes/visuel/grand_decor/eruption_lointaine.gd` (95 l.) | EruptionLointaine < Node3D | L'éruption du volcan de l'horizon (étape 447, idée 28) : | utilisé par : grand_decor_volcan
- `systemes/visuel/grand_decor/formes_decor.gd` (330 l.) | FormesDecor < RefCounted | Un petit « établi » pour fabriquer des formes 3D en code (étape 446) : | utilise : FusionDecor
- `systemes/visuel/grand_decor/fusion_decor.gd` (83 l.) | FusionDecor < RefCounted | Colle en UNE seule forme les pièces rares d'une salle qui ont la même matière (étape 452). | utilisé par : constructeur_decor, formes_decor, rangement
- `systemes/visuel/grand_decor/grand_decor.gd` (178 l.) | GrandDecor < Resource | Ce qui rend un monde UNIQUE (étapes 447 à 451, idées 3, 13 à 15, 17, 19, 22, 24, 25, 28 du 22/12/2026) : | utilise : ConstructeurDecor, HorizonDecor, SelonQualite | utilisé par : constructeur_decor, essai_images, grand_decor_cirque, grand_decor_crypte, grand_decor_echiquier, grand_decor_glacier, grand_decor_horlogerie, grand_decor_ruines, grand_decor_volcan, horizon_decor, partie, photographe, porte_monde
- `systemes/visuel/grand_decor/grand_decor_cirque.gd` (89 l.) | GrandDecorCirque < GrandDecor | Le grand décor du Cirque des cauchemars (étape 464) : | utilise : ConstructeurDecor, DessinsCirque, HorizonDecor, RegleMonde
- `systemes/visuel/grand_decor/grand_decor_crypte.gd` (152 l.) | GrandDecorCrypte < GrandDecor | Le grand décor de la Crypte (étapes 447 et 450) : | utilise : ConstructeurDecor, HorizonDecor, MatieresDecor
- `systemes/visuel/grand_decor/grand_decor_echiquier.gd` (128 l.) | GrandDecorEchiquier < GrandDecor | Le grand décor de l'Échiquier (étape 509) : derrière le mur du fond, une pièce d'échecs géante, cassée ou à moitié enterrée (dix au choix ; | utilise : ConstructeurDecor
- `systemes/visuel/grand_decor/grand_decor_glacier.gd` (150 l.) | GrandDecorGlacier < GrandDecor | Le grand décor du Glacier (étapes 447 et 451) : | utilise : ConstructeurDecor, HorizonDecor, SelonQualite, TourneSurPlace, TracesDePas
- `systemes/visuel/grand_decor/grand_decor_horlogerie.gd` (97 l.) | GrandDecorHorlogerie < GrandDecor | Le grand décor de l'Horlogerie (étape 460) : une ville de cuivre au-dessus d'une mer de vapeur. | utilise : ConstructeurDecor, HorizonDecor, RouagesTicTac
- `systemes/visuel/grand_decor/grand_decor_ruines.gd` (345 l.) | GrandDecorRuines < GrandDecor | Le grand décor des Ruines (étapes 447 et 449) : | utilise : ConstructeurDecor, ConstructeurPleinAir, TourneSurPlace
- `systemes/visuel/grand_decor/grand_decor_volcan.gd` (48 l.) | GrandDecorVolcan < GrandDecor | Le grand décor du Volcan (étape 447, idée 28) : | utilise : ConstructeurDecor, EruptionLointaine, HorizonDecor
- `systemes/visuel/grand_decor/horizon_decor.gd` (235 l.) | HorizonDecor < RefCounted | Construit l'horizon d'une salle (étape 447, idée 3) d'après les réglages d'un GrandDecor : | utilise : ConstructeurDecor, GrandDecor | utilisé par : grand_decor, grand_decor_cirque, grand_decor_crypte, grand_decor_glacier, grand_decor_horlogerie, grand_decor_volcan
- `systemes/visuel/grand_decor/matieres_decor.gd` (124 l.) | MatieresDecor < RefCounted | Les matières spéciales des grands décors (étape 448) : | utilisé par : constructeur_decor, grand_decor_crypte, rangement
- `systemes/visuel/grand_decor/ombres_contact.gd` (110 l.) | OmbresContact < RefCounted | Les OMBRES DE CONTACT (étape 446, idée 1 du 22/12/2026) : | utilisé par : constructeur_decor
- `systemes/visuel/grand_decor/pieces_provisoires.gd` (33 l.) | PiecesProvisoires < RefCounted | Les versions PROVISOIRES, faites en code, des modèles commandés à l'atelier 3D (docs/MODELES_DECORS.md, étapes 448 à 451). | utilise : ProvisoiresCirque, ProvisoiresCrypte, ProvisoiresGlacier, ProvisoiresHorlogerie, ProvisoiresRuines, ProvisoiresVolcan, ReperesCirque, ReperesClairs, ReperesHorlogerie, ReperesSombres | utilisé par : constructeur_decor
- `systemes/visuel/grand_decor/provisoires_cirque.gd` (364 l.) | ProvisoiresCirque < RefCounted | Les pièces provisoires du Cirque des cauchemars (étape 464, voir PiecesProvisoires), en attendant celles de l'atelier 3D (docs/MODELES_DECORS.md) : | utilise : DessinsCirque | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/provisoires_crypte.gd` (157 l.) | ProvisoiresCrypte < RefCounted | Les pièces provisoires de la Crypte (voir PiecesProvisoires) : | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/provisoires_glacier.gd` (186 l.) | ProvisoiresGlacier < RefCounted | Les pièces provisoires du Glacier (voir PiecesProvisoires) : | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/provisoires_horlogerie.gd` (304 l.) | ProvisoiresHorlogerie < RefCounted | Les pièces provisoires du monde de l'Horlogerie (étape 460, voir PiecesProvisoires), en attendant celles de l'atelier 3D (docs/MODELES_DECORS.md) : | utilise : DessinsRouages | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/provisoires_ruines.gd` (253 l.) | ProvisoiresRuines < RefCounted | Les pièces provisoires des Ruines (voir PiecesProvisoires) : | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/provisoires_volcan.gd` (111 l.) | ProvisoiresVolcan < RefCounted | Les pièces provisoires du Volcan (voir PiecesProvisoires) : | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/reperes_cirque.gd` (183 l.) | ReperesCirque < RefCounted | Les grands REPÈRES provisoires du Cirque des cauchemars (étape 464), derrière le mur du fond ; | utilise : DessinsCirque | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/reperes_clairs.gd` (479 l.) | ReperesClairs < RefCounted | Les grands REPÈRES provisoires des mondes clairs (étape 458, demande du 22/12/2026 : | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/reperes_horlogerie.gd` (197 l.) | ReperesHorlogerie < RefCounted | Les grands REPÈRES provisoires de l'Horlogerie (étape 460), derrière le mur du fond ; | utilise : DessinsRouages | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/reperes_sombres.gd` (471 l.) | ReperesSombres < RefCounted | Les grands REPÈRES provisoires des mondes sombres (étape 458, demande du 22/12/2026 : | utilisé par : pieces_provisoires
- `systemes/visuel/grand_decor/rouages_tic_tac.gd` (49 l.) | RouagesTicTac < Node3D | De grands engrenages qui dépassent derrière le mur du fond de l'Horlogerie (étape 460) : | utilise : DessinsRouages | utilisé par : grand_decor_horlogerie
- `systemes/visuel/grand_decor/sol_echiquier.gd` (410 l.) | SolEchiquier < RefCounted | Le sol de l'Échiquier (étape 509) : un grand échiquier de pierre en ruine. | utilisé par : constructeur_echiquier
- `systemes/visuel/grand_decor/traces_de_pas.gd` (109 l.) | TracesDePas < Node3D | Les traces de pas du héros dans la neige du Glacier (étape 451, idée 24) : | utilisé par : grand_decor_glacier

### systemes/visuel
- `systemes/visuel/lettres.gd` (70 l.) | Lettres < RefCounted | LES IMAGES DES LETTRES (étape 634). Pour écrire, Godot dessine chaque lettre (et chaque emoji) une fois, dans de petites images qu'il garde : | utilisé par : essai_memoire, jeu, partie
- `systemes/visuel/lueur_decor.gd` (128 l.) | LueurDecor < Node3D | Une flamme du décor qui éclaire (torche, bougies, lanterne), posée par ConstructeurDecor : | utilisé par : constructeur_decor
- `systemes/visuel/materiau_zone.gd` (115 l.) | MateriauZone < ShaderMaterial | LE TRAIT DE LUMIÈRE : la matière de toutes les zones au sol (là où un coup touche), voir zone_lumiere.gdshader. | utilisé par : cercle_glace, fauche_maudite, frappe_au_sol, frappe_piece, lumiere_au_sol, page_echiquier, parchemin_explosif, silhouette_couteaux, visuel_arc, zone_maudite
- `systemes/visuel/materiaux_effets.gd` (75 l.) | MateriauxEffets < RefCounted | Les images et les matériaux des effets des sorts (étape 191), fabriqués en code (pas de fichier image à importer) :
- `systemes/visuel/modele_anime.gd` (518 l.) | ModeleAnime < Node3D | Un modèle 3D animé (le héros, un ennemi), créé d'après sa fiche (DescriptionModele). | utilise : CourseBrasEnArriere
- `systemes/visuel/modele_coffre.gd` (170 l.) | ModeleCoffre < Node3D | L'allure d'un coffre (étape 194) : un vrai coffre 3D (pièces KayKit) au lieu de deux boîtes. | utilisé par : coffre | scènes : niveaux/commun/coffre.tscn
- `systemes/visuel/modele_effet.gd` (252 l.) | ModeleEffet < Node3D | Le modèle d'un effet visuel fait dans l'atelier 3D (étape 434, commande docs/EFFETS_SORTS.md) : | utilisé par : aspiration, aura_electrique, bouclier_magique, bourrasque_onde, decor_combinaison, dernier_battement, effet_atelier, forme_corbeau, forme_roue, paratonnerre, rayon_plasma, reflets, rouquine, technique_lotus, tornade_feu, zone_element
- `systemes/visuel/particules_ambiance.gd` (29 l.) | ParticulesAmbiance < CPUParticles3D | Ce qui flotte dans l'air d'une salle : poussière dorée, flocons de neige, feux follets... | utilisé par : ambiance_monde, clairiere, photographe | scènes : niveaux/ambiances/braises.tscn, niveaux/ambiances/confettis.tscn, niveaux/ambiances/feuilles.tscn, niveaux/ambiances/feux_follets.tscn, niveaux/ambiances/neige.tscn, niveaux/ambiances/poussiere.tscn
- `systemes/visuel/pose_figee.gd` (42 l.) | PoseFigee < MeshInstance3D | Une COPIE FIGÉE d'une forme qui suit un squelette (étape 550) : | utilisé par : cesar, fantome_maudit, silhouette_remanente
- `systemes/visuel/rangement.gd` (32 l.) | Rangement < RefCounted | RANGER EN PARTANT (étape 631). Pour ne pas relire un fichier à chaque ennemi ou à chaque salle, le jeu garde en mémoire les modèles et les décors déjà lus. | utilise : ConstructeurDecor, FormeAtelier, FormesEchecs, FormesVeuve, FusionDecor, MatieresDecor, NueeVampire, RempartDalle, RempartDeGlace | utilisé par : jeu, partie
- `systemes/visuel/scenes_des_coups.gd` (231 l.) | ScenesDesCoups < RefCounted | Comment montrer chaque coup dans le petit théâtre du maître d'armes (étape 588, voir TheatreCoup). | utilise : Substitution | utilisé par : theatre_coup, verifier_coups
- `systemes/visuel/selon_qualite.gd` (44 l.) | SelonQualite < Node3D | Une boîte qui range une partie du décor (étape 445) : | utilisé par : constructeur_decor, grand_decor, grand_decor_glacier
- `systemes/visuel/silhouette_neon.gd` (83 l.) | SilhouetteNeon < SilhouetteRemanente | Les images rémanentes « néon » (atelier 3D, idée 6B choisie le 28/12/2026) : | utilisé par : aura_electrique, technique_poursuite
- `systemes/visuel/style_toon.gd` (90 l.) | StyleToon < RefCounted | Le style « toon » (dessin animé) du jeu : - la lumière en aplats nets :
- `systemes/visuel/tenue.gd` (45 l.) | Tenue < Resource | Une tenue du héros (étape 235, demande du 07/12/2026) : | utilisé par : catalogue_tenues, joueur, tenue_buddy, theatre_coup
- `systemes/visuel/theatre_coup.gd` (802 l.) | TheatreCoup < Control | Le petit théâtre du maître d'armes (étape 588) : | utilise : EffetAtelier, EntailleSol, FormeCorbeau, ImpactChute, LameHarpon, ScenesDesCoups, Tenue, TraceLame | utilisé par : fenetre_coup, verifier_coups
- `systemes/visuel/tourne_sur_place.gd` (14 l.) | TourneSurPlace < Node3D | Fait tourner un objet sur lui-même, sans arrêt (tourbillon de l'orbe d'eau, gouttelettes qui tournent autour...). | utilisé par : grand_decor_glacier, grand_decor_ruines | scènes : acteurs/effets/orbe_eau.tscn

## Ressources et scènes qui ont un nom : fichier | nom dans le jeu | fichiers cités

### acteurs/ennemis
- `acteurs/ennemis/acrobate.tscn` | Acrobates | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/acrobate.gd, acteurs/projectiles/balle_jongle.tscn, donnees/modeles/acrobate.tres, donnees/modeles/acrobate_bleu.tres
- `acteurs/ennemis/anneau_serpent.tscn` | Anneau de braise | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/anneau_serpent.gd
- `acteurs/ennemis/archer.tscn` | Archer | acteurs/ennemis/archer.gd, systemes/effets/statuts.gd, acteurs/projectiles/fleche.tscn, donnees/modeles/voleur_arbalete.tres
- `acteurs/ennemis/augure.tscn` | Augure | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/augure.gd, donnees/modeles/augure.tres, acteurs/projectiles/oiseau_lumiere.tscn
- `acteurs/ennemis/boss.tscn` | Le Boss des Ruines | acteurs/ennemis/boss.gd, systemes/effets/statuts.gd, acteurs/effets/onde_de_choc.tscn, acteurs/ennemis/ennemi.tscn, acteurs/ennemis/archer.tscn, acteurs/ennemis/elementaire_feu.tscn, acteurs/ennemis/elementaire_foudre.tscn, donnees/modeles/chef_barbare.tres
- `acteurs/ennemis/boss_ruines.tscn` | Le Boss des Ruines | acteurs/ennemis/boss.tscn
- `acteurs/ennemis/cesar.tscn` | César | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/cesar.gd, donnees/modeles/cesar_blanc.tres, donnees/modeles/cesar_noir.tres, acteurs/ennemis/pion_gladiateur.tscn
- `acteurs/ennemis/champion_ruines.tscn` | Le Champion des Ruines | acteurs/ennemis/boss.tscn, donnees/modeles/champion_ruines.tres
- `acteurs/ennemis/colosse_os.tscn` | Le Colosse d'os | acteurs/ennemis/boss.tscn, acteurs/effets/onde_de_choc.tscn, donnees/modeles/colosse_os.tres
- `acteurs/ennemis/corbeau.tscn` | Corbeau | acteurs/ennemis/ennemi.tscn
- `acteurs/ennemis/coucou.tscn` | Coucou | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/coucou.gd, acteurs/projectiles/rouage.tscn, donnees/modeles/coucou.tres
- `acteurs/ennemis/dame_cierges.tscn` | La Dame aux Cierges | acteurs/ennemis/boss.tscn, acteurs/ennemis/dame_cierges.gd, systemes/effets/element.gd, donnees/statuts/tenebres.tres, donnees/statuts/cire.tres, donnees/statuts/sonne.tres, acteurs/effets/sorts/souffle_glace.tscn, donnees/modeles/dame_cierges.tres
- `acteurs/ennemis/danseuse_givre.tscn` | Danseuse de givre | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/danseuse_givre.gd, systemes/effets/element.gd, donnees/modeles/danseuse_givre.tres
- `acteurs/ennemis/destrier.tscn` | Destrier | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/destrier.gd, donnees/modeles/destrier.tres
- `acteurs/ennemis/deux_mains.tscn` | Les Deux Mains | acteurs/ennemis/boss.tscn, acteurs/ennemis/deux_mains.gd, acteurs/ennemis/main_geante.tscn
- `acteurs/ennemis/diable_en_boite.tscn` | Diable en boîte | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/diable_en_boite.gd, donnees/modeles/diable_en_boite.tres
- `acteurs/ennemis/echassier.tscn` | Échassier | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/echassier.gd, donnees/modeles/echassier.tres
- `acteurs/ennemis/echo_ruines.tscn` | L'Écho des Ruines | acteurs/ennemis/boss.tscn, acteurs/ennemis/echo_ruines.gd, acteurs/projectiles/disque_ricochet.tscn, acteurs/ennemis/statue_echo.tscn, donnees/modeles/echo_ruines.tres
- `acteurs/ennemis/elementaire.tscn` | Élémentaire | acteurs/ennemis/elementaire.gd, systemes/effets/statuts.gd, modeles/effets/elementaire_corps.obj, modeles/effets/elementaire_poing.obj, modeles/effets/elementaire_queue.obj
- `acteurs/ennemis/elementaire_feu.tscn` | Élémentaire de feu | acteurs/ennemis/elementaire.tscn, modeles/effets/elementaire_flammes.obj
- `acteurs/ennemis/elementaire_foudre.tscn` | Élémentaire de foudre | acteurs/ennemis/elementaire.tscn, modeles/effets/elementaire_eclairs.obj
- `acteurs/ennemis/ennemi.tscn` | Ennemi de base | acteurs/ennemis/ennemi.gd, systemes/effets/statuts.gd, donnees/modeles/barbare.tres
- `acteurs/ennemis/esprit_blizzard.tscn` | Esprit du blizzard | acteurs/ennemis/archer.tscn, systemes/effets/element.gd, acteurs/projectiles/eclat_glace.tscn, donnees/modeles/esprit_blizzard.tres
- `acteurs/ennemis/gambit.tscn` | Gambit, la boîte affamée / Gambit | acteurs/ennemis/boss.tscn, acteurs/ennemis/gambit.gd, acteurs/effets/onde_de_choc.tscn, acteurs/ennemis/pion_gladiateur.tscn
- `acteurs/ennemis/garde_cuivre.tscn` | Garde de cuivre | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/automate.gd, acteurs/ennemis/ressort.gd, donnees/modeles/garde_cuivre.tres
- `acteurs/ennemis/golem_glace.tscn` | Golem de glace | acteurs/ennemis/ennemi.tscn, systemes/effets/element.gd, donnees/modeles/golem_glace.tres
- `acteurs/ennemis/illusionniste.tscn` | Illusionniste | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/illusionniste.gd, acteurs/projectiles/carte.tscn, donnees/modeles/illusionniste.tres
- `acteurs/ennemis/imitateur.tscn` | Imitateur | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/imitateur.gd, acteurs/projectiles/boule_de_feu.tscn, acteurs/projectiles/jet_eau.tscn, systemes/effets/element.gd, donnees/modeles/imitateur.tres
- `acteurs/ennemis/imperatrice.tscn` | L'Impératrice | acteurs/ennemis/boss.tscn, acteurs/ennemis/imperatrice.gd, donnees/modeles/imperatrice.tres, acteurs/projectiles/lance_lumiere.tscn
- `acteurs/ennemis/lanceur_couteaux.tscn` | Lanceuse de couteaux | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/lanceur_couteaux.gd, donnees/modeles/lanceur_couteaux.tres
- `acteurs/ennemis/loup_alpha.tscn` | Le Loup alpha | acteurs/ennemis/boss.tscn, acteurs/ennemis/loup_glaces.tscn, donnees/modeles/loup_alpha.tres
- `acteurs/ennemis/loup_garou.tscn` | Le loup-garou | acteurs/ennemis/boss.tscn, systemes/effets/element.gd, acteurs/ennemis/loup_glaces.tscn, donnees/statuts/fureur.tres, donnees/modeles/loup_garou.tres, acteurs/effets/souffle_givre_loup.gd
- `acteurs/ennemis/loup_glaces.tscn` | Loup des glaces | acteurs/ennemis/ennemi.tscn, donnees/modeles/loup_glaces.tres
- `acteurs/ennemis/main_geante.tscn` | Les Deux Mains | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/main_geante.gd, donnees/modeles/main_blanche.tres, donnees/modeles/main_noire.tres, acteurs/effets/onde_de_choc.tscn, acteurs/ennemis/pion_gladiateur.tscn
- `acteurs/ennemis/marche_noir_boss.tscn` | Le Marché noir | acteurs/ennemis/boss.tscn, acteurs/ennemis/marche_noir_boss.gd, systemes/effets/element.gd, acteurs/projectiles/eclat_pierre.tscn, acteurs/projectiles/boule_de_feu.tscn, donnees/modeles/marche_noir_boss.tres
- `acteurs/ennemis/maudit.tscn` | M le Maudit | acteurs/ennemis/boss.tscn, acteurs/ennemis/maudit.gd, systemes/effets/element.gd, donnees/statuts/entrave.tres, acteurs/projectiles/boule_maudite.tscn, donnees/modeles/maudit.tres, donnees/statuts/groggy.tres
- `acteurs/ennemis/miroir_givre.tscn` | Miroir de givre | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/miroir_givre.gd, donnees/modeles/miroir_givre.tres
- `acteurs/ennemis/molosse_lave.tscn` | Molosse de lave | acteurs/ennemis/ennemi.tscn, systemes/effets/element.gd, donnees/modeles/molosse_lave.tres
- `acteurs/ennemis/necromancien.tscn` | Nécromancien | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/necromancien.gd, acteurs/ennemis/squelette.tscn, donnees/modeles/necromancien.tres
- `acteurs/ennemis/phoque_belier.tscn` | Phoque-bélier | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/phoque_belier.gd, donnees/modeles/phoque_belier.tres
- `acteurs/ennemis/pion_gladiateur.tscn` | Pion gladiateur | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/pion_gladiateur.gd, donnees/modeles/pion_gladiateur_blanc.tres, donnees/modeles/pion_gladiateur_noir.tres
- `acteurs/ennemis/planetaire.tscn` | Planétaire | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/planetaire.gd, acteurs/ennemis/ressort.gd, acteurs/projectiles/etoile_filante.tscn, donnees/modeles/planetaire.tres
- `acteurs/ennemis/porte_dalle.tscn` | Porte-dalle | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/porte_dalle.gd, donnees/modeles/porte_dalle.tres
- `acteurs/ennemis/pyromancien.tscn` | Pyromancien | acteurs/ennemis/archer.tscn, systemes/effets/element.gd, acteurs/projectiles/boule_de_feu.tscn, donnees/modeles/pyromancien.tres
- `acteurs/ennemis/remonteur.tscn` | Remonteur | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/remonteur.gd, donnees/modeles/remonteur.tres
- `acteurs/ennemis/roi_cendres.tscn` | Le Roi des cendres | acteurs/ennemis/boss.tscn, acteurs/ennemis/roi_cendres.gd, systemes/effets/element.gd, donnees/statuts/sonne.tres, acteurs/effets/sorts/souffle_feu.tscn, acteurs/ennemis/squelette_calcine.tscn, donnees/modeles/roi_cendres.tres
- `acteurs/ennemis/serpent_braises.tscn` | Le Serpent des braises | acteurs/ennemis/boss.tscn, acteurs/ennemis/serpent_braises.gd, systemes/effets/element.gd, donnees/statuts/sonne.tres, acteurs/ennemis/anneau_serpent.tscn, acteurs/ennemis/serpenteau_braises.tscn
- `acteurs/ennemis/serpenteau_braises.tscn` | Serpenteau des braises | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/serpenteau_braises.gd, systemes/effets/element.gd, acteurs/ennemis/anneau_serpent.tscn
- `acteurs/ennemis/soldat_cle.tscn` | Soldat à clé | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/automate.gd, acteurs/ennemis/ressort.gd, donnees/modeles/soldat_cle.tres
- `acteurs/ennemis/spectre.tscn` | Spectre | acteurs/ennemis/ennemi.tscn, modeles/effets/spectre_corps.obj, modeles/effets/spectre_chaine.obj, acteurs/ennemis/spectre.gd
- `acteurs/ennemis/squelette.tscn` | Squelette | acteurs/ennemis/ennemi.tscn, donnees/modeles/squelette.tres
- `acteurs/ennemis/squelette_calcine.tscn` | Squelette calciné | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/squelette_calcine.gd, systemes/effets/element.gd, donnees/modeles/squelette_calcine.tres
- `acteurs/ennemis/statue_echo.tscn` | Pylône d'écho | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/statue_echo.gd, acteurs/effets/trait_de_rune.tscn, donnees/modeles/pylone_echo.tres
- `acteurs/ennemis/titan_magma.tscn` | Le Titan de magma | acteurs/ennemis/boss.tscn, systemes/effets/element.gd, acteurs/effets/onde_de_choc.tscn, acteurs/ennemis/squelette_calcine.tscn, donnees/modeles/titan_magma.tres
- `acteurs/ennemis/tour_en_char.tscn` | Tour en char | acteurs/ennemis/ennemi.tscn, acteurs/ennemis/tour_en_char.gd, donnees/modeles/tour_char_blanc.tres, donnees/modeles/tour_char_noir.tres
- `acteurs/ennemis/valseuse_givre.tscn` | La Valseuse de givre | acteurs/ennemis/boss.tscn, acteurs/ennemis/valseuse_givre.gd, systemes/effets/element.gd, donnees/statuts/sonne.tres, donnees/statuts/verglas.tres, acteurs/ennemis/miroir_givre.tscn, acteurs/projectiles/eclat_givre.tscn, acteurs/ennemis/danseuse_givre.tscn, donnees/modeles/valseuse_givre.tres
- `acteurs/ennemis/vampire.tscn` | Le Vampire | acteurs/ennemis/boss.tscn, acteurs/ennemis/vampire.gd, acteurs/projectiles/orbe_sang.tscn, acteurs/ennemis/corbeau.tscn, donnees/modeles/vampire.tres
- `acteurs/ennemis/veuve_minuit.tscn` | La Veuve de minuit | acteurs/ennemis/boss.tscn, acteurs/ennemis/veuve_minuit.gd, acteurs/effets/onde_de_choc.tscn, acteurs/projectiles/rouage.tscn

### donnees/allies/ame_soeur
- `donnees/allies/ame_soeur/eventail.tres` | Éventail d'étoiles | acteurs/projectiles/trait_ame_soeur.tscn
- `donnees/allies/ame_soeur/meteorite.tres` | Météorite
- `donnees/allies/ame_soeur/orbe.tres` | Orbe d'âme | acteurs/projectiles/trait_ame_soeur.tscn
- `donnees/allies/ame_soeur/trait.tres` | Trait d'âme | acteurs/projectiles/trait_ame_soeur.tscn
- `donnees/allies/ame_soeur/trait_jumeau.tres` | Trait jumeau | acteurs/projectiles/trait_ame_soeur.tscn

### donnees/allies/buddy
- `donnees/allies/buddy/bond_griffu.tres` | Bond griffu
- `donnees/allies/buddy/ecrasement.tres` | Écrasement | donnees/statuts/etourdi.tres
- `donnees/allies/buddy/toupie.tres` | Toupie
- `donnees/allies/buddy/tournoiement.tres` | Tournoiement

### donnees/armes
- `donnees/armes/epee.tres` | Épée | donnees/armes/epee/coup_bondissant.tres, donnees/armes/epee/croix.tres, donnees/armes/epee/demi_lune.tres, donnees/armes/epee/harpon_de_lame.tres, donnees/armes/epee/fend_terre.tres, donnees/armes/epee/assaut_aerien.tres, donnees/armes/epee/onde_tranchante.tres, donnees/armes/epee/traversee.tres, donnees/armes/epee/saut_en_vrille.tres, donnees/armes/epee/coup_de_grace.tres, donnees/armes/epee/potion.tres

### donnees/armes/epee
- `donnees/armes/epee/assaut_aerien.tres` | Assaut aérien | acteurs/joueur/epee/assaut.tscn
- `donnees/armes/epee/assaut_pied.tres` | Coup de pied
- `donnees/armes/epee/coup_bondissant.tres` | Coup bondissant | acteurs/joueur/epee/coup_bondissant.tscn
- `donnees/armes/epee/coup_de_grace.tres` | Coup de grâce | acteurs/joueur/epee/coup_de_grace.tscn
- `donnees/armes/epee/croix.tres` | X | acteurs/joueur/epee/croix.tscn
- `donnees/armes/epee/demi_lune.tres` | Demi-lune | acteurs/joueur/epee/demi_lune.tscn
- `donnees/armes/epee/fend_terre.tres` | Fend-terre | acteurs/joueur/epee/fend_terre.tscn
- `donnees/armes/epee/harpon_de_lame.tres` | Harpon de lame | acteurs/joueur/epee/harpon.tscn
- `donnees/armes/epee/onde_tranchante.tres` | Onde tranchante | acteurs/projectiles/onde_tranchante.tscn
- `donnees/armes/epee/saut_en_vrille.tres` | Saut en vrille | acteurs/joueur/epee/vrille.tscn
- `donnees/armes/epee/traversee.tres` | Traversée | acteurs/joueur/epee/traversee.tscn

### donnees/armes
- `donnees/armes/jet.tres` | Arme de jet | donnees/armes/jet/deux_shurikens.tres, donnees/armes/jet/trois_kunai.tres, donnees/armes/jet/meurtre_de_corbeaux.tres, donnees/armes/jet/ten_chi_jin.tres, donnees/armes/jet/grues_de_papier.tres, donnees/armes/jet/shuriken_explosif.tres, acteurs/projectiles/kunai_explosif.tscn, acteurs/projectiles/piege_kunai.tscn, donnees/armes/jet/parchemin_explosif.tres, donnees/armes/jet/danse_des_ombres.tres, donnees/armes/jet/substitution.tres, donnees/armes/jet/toupie_celeste.tres

### donnees/armes/jet
- `donnees/armes/jet/danse_des_ombres.tres` | Danse des ombres | acteurs/projectiles/kunai_ombre.tscn, acteurs/effets/trainee_ombre.tscn
- `donnees/armes/jet/deux_shurikens.tres` | Deux shurikens | acteurs/projectiles/shuriken.tscn
- `donnees/armes/jet/grues_de_papier.tres` | Grues de papier | acteurs/projectiles/grue_papier.tscn
- `donnees/armes/jet/meurtre_de_corbeaux.tres` | Meurtre de corbeaux | acteurs/projectiles/corbeau_tranchant.tscn, acteurs/joueur/jet/corbeaux.tscn
- `donnees/armes/jet/parchemin_explosif.tres` | Parchemin explosif | acteurs/projectiles/parchemin_explosif.tscn
- `donnees/armes/jet/shuriken_explosif.tres` | Shuriken explosif | acteurs/projectiles/shuriken_explosif.tscn, acteurs/joueur/jet/double_shuriken.tscn
- `donnees/armes/jet/ten_chi_jin.tres` | Ten-Chi-Jin | acteurs/projectiles/shuriken_roue.tscn, acteurs/joueur/jet/ten_chi_jin.tscn
- `donnees/armes/jet/toupie_celeste.tres` | Toupie céleste | acteurs/projectiles/shuriken_toupie.tscn
- `donnees/armes/jet/trois_kunai.tres` | Trois kunai | acteurs/projectiles/kunai.tscn

### donnees/armes
- `donnees/armes/taijutsu.tres` | Taijutsu | donnees/armes/taijutsu/balayage_lunaire.tres, donnees/armes/taijutsu/poing_canon.tres, acteurs/joueur/taijutsu/rappel.tscn, donnees/armes/taijutsu/uppercut_celeste.tres, donnees/armes/taijutsu/retourne_acrobatique.tres, donnees/armes/taijutsu/pied_volant.tres, donnees/armes/taijutsu/rush.tres, donnees/armes/taijutsu/prise_de_lutte.tres, donnees/armes/taijutsu/poursuite_lunaire.tres, donnees/armes/taijutsu/poing_eclair.tres, donnees/armes/taijutsu/dragon_levant.tres, donnees/armes/taijutsu/bicyclette.tres, donnees/armes/taijutsu/lotus.tres, donnees/armes/taijutsu/charge_tigre.tres

### donnees/armes/taijutsu
- `donnees/armes/taijutsu/balayage_lunaire.tres` | Balayage lunaire | acteurs/joueur/taijutsu/balayage.tscn
- `donnees/armes/taijutsu/bicyclette.tres` | Bicyclette | acteurs/joueur/taijutsu/bicyclette.tscn
- `donnees/armes/taijutsu/charge_tigre.tres` | Charge du tigre | acteurs/joueur/taijutsu/charge_tigre.tscn
- `donnees/armes/taijutsu/dragon_levant.tres` | Dragon levant | acteurs/joueur/taijutsu/dragon_levant.tscn
- `donnees/armes/taijutsu/pied_volant.tres` | Pied volant | acteurs/joueur/taijutsu/pied_volant.tscn
- `donnees/armes/taijutsu/poing_canon.tres` | Poing-canon | acteurs/projectiles/poing_energie.tscn, acteurs/joueur/taijutsu/poing_canon.tscn
- `donnees/armes/taijutsu/poing_eclair.tres` | Poing éclair | acteurs/joueur/taijutsu/poing_eclair.tscn
- `donnees/armes/taijutsu/retourne_acrobatique.tres` | Retourné acrobatique | acteurs/joueur/taijutsu/retourne.tscn
- `donnees/armes/taijutsu/rush.tres` | Rush | acteurs/joueur/taijutsu/rush.tscn
- `donnees/armes/taijutsu/uppercut_celeste.tres` | Uppercut céleste | acteurs/joueur/taijutsu/uppercut.tscn

### donnees/attaques
- `donnees/attaques/charge_eclair.tres` | Charge éclair | systemes/effets/element.gd
- `donnees/attaques/dernier_battement.tres` | Dernier battement | systemes/effets/element.gd
- `donnees/attaques/derniere_etincelle.tres` | Dernière étincelle | systemes/effets/element.gd
- `donnees/attaques/eclair.tres` | Éclair | systemes/effets/element.gd
- `donnees/attaques/eclair_kirin.tres` | Éclair de Kirin | systemes/effets/element.gd
- `donnees/attaques/eclair_sort.tres` | Éclair | systemes/effets/element.gd
- `donnees/attaques/fleche_cataclysme.tres` | Flèche du cataclysme | systemes/effets/element.gd
- `donnees/attaques/foudroiement.tres` | Foudroiement | systemes/effets/element.gd
- `donnees/attaques/goutte_rouquine.tres` | Goutte de la Rouquine | systemes/effets/element.gd
- `donnees/attaques/lame_eclair.tres` | Lame d'éclair | systemes/effets/element.gd
- `donnees/attaques/lame_vent.tres` | Lame de vent | systemes/effets/element.gd
- `donnees/attaques/rayon_plasma.tres` | Rayon de plasma | systemes/effets/element.gd

### donnees/bonus
- `donnees/bonus/agilite.tres` | Agilité
- `donnees/bonus/allonge.tres` | Allonge | systemes/objets/amelioration_portee.gd, donnees/bonus/puissance.tres
- `donnees/bonus/blaster.tres` | Blaster | systemes/objets/amelioration_blaster.gd, donnees/statuts/etourdi.tres, donnees/statuts/charge_plasma.tres, donnees/statuts/plasma.tres, donnees/attaques/rayon_plasma.tres, acteurs/effets/zone_feu_rayon.tscn
- `donnees/bonus/buddy.tres` | Buddy ! | systemes/objets/amelioration_buddy.gd, donnees/modeles/buddy.tres, donnees/allies/buddy/bond_griffu.tres, donnees/allies/buddy/toupie.tres, donnees/allies/buddy/ecrasement.tres, systemes/objets/amelioration_evolution_buddy.gd, donnees/bonus/buddy_puissance.tres, donnees/bonus/buddy_vigueur.tres, donnees/bonus/buddy_agilite.tres, donnees/bonus/buddy_concentration.tres
- `donnees/bonus/buddy_agilite.tres` | Buddy Agilité | systemes/objets/amelioration_evolution_buddy.gd, donnees/bonus/agilite.tres, donnees/modeles/buddy_agilite.tres, systemes/sorts/sort.gd, donnees/sorts/fouet_de_l_osa.tres, donnees/statuts/fureur.tres
- `donnees/bonus/buddy_concentration.tres` | Buddy Concentration | systemes/objets/amelioration_evolution_buddy.gd, donnees/bonus/concentration.tres, donnees/modeles/buddy_concentration.tres, systemes/sorts/sort.gd, donnees/sorts/torrent.tres, donnees/sorts/boule_de_feu.tres, donnees/statuts/fureur.tres
- `donnees/bonus/buddy_puissance.tres` | Buddy Puissance | systemes/objets/amelioration_evolution_buddy.gd, donnees/bonus/puissance.tres, donnees/modeles/buddy_puissance.tres, donnees/allies/buddy/tournoiement.tres
- `donnees/bonus/buddy_puissance_2.tres` | Buddy Puissance 2 | systemes/objets/amelioration_ruee_buddy.gd, donnees/bonus/buddy_puissance.tres
- `donnees/bonus/buddy_vigueur.tres` | Buddy Vigueur | systemes/objets/amelioration_evolution_buddy.gd, donnees/bonus/vigueur.tres, donnees/modeles/buddy_vigueur.tres
- `donnees/bonus/cadence.tres` | Cadence | donnees/bonus/agilite.tres
- `donnees/bonus/champ_electrique.tres` | Champ électrique | systemes/objets/amelioration_degats_par_cumul.gd, donnees/statuts/charge_foudre.tres, donnees/bonus/foudre_chargee.tres
- `donnees/bonus/charge_rapide.tres` | Charge rapide | donnees/bonus/agilite.tres
- `donnees/bonus/collision.tres` | Collision | systemes/objets/amelioration_collision.gd, donnees/bonus/vent_chargee.tres
- `donnees/bonus/combativite.tres` | Combativité | systemes/objets/amelioration_soin_fin_salle.gd, donnees/bonus/vigueur.tres
- `donnees/bonus/combustion.tres` | Combustion | systemes/objets/amelioration_combustion.gd, donnees/statuts/brulure.tres, donnees/bonus/feu_combo.tres
- `donnees/bonus/complicite.tres` | Complicité | systemes/objets/amelioration_force_buddy.gd, donnees/bonus/buddy.tres
- `donnees/bonus/concentration.tres` | Concentration
- `donnees/bonus/coupe_vent.tres` | Coupe-vent | systemes/objets/amelioration_statut_deplacement.gd, donnees/statuts/fragilise.tres, donnees/bonus/vent_speciale.tres
- `donnees/bonus/doux_foyer.tres` | Doux foyer | systemes/objets/amelioration_statut_zone.gd, donnees/statuts/bouclier_de_feu.tres, donnees/bonus/feu_chargee.tres, donnees/bonus/combustion.tres
- `donnees/bonus/doux_foyer_2.tres` | Doux foyer 2 | systemes/objets/amelioration_riposte.gd, donnees/statuts/epines.tres, donnees/bonus/doux_foyer.tres
- `donnees/bonus/eau_chargee.tres` | Vague chargée
- `donnees/bonus/eau_combo.tres` | Combo d'eau 1
- `donnees/bonus/eau_combo_2.tres` | Combo d'eau 2 | donnees/bonus/eau_combo.tres
- `donnees/bonus/eau_combo_3.tres` | Combo d'eau 3 | donnees/bonus/eau_combo_2.tres
- `donnees/bonus/eau_lourde.tres` | Eau lourde | systemes/objets/amelioration_affaiblissement.gd, donnees/statuts/mouille.tres
- `donnees/bonus/eau_speciale.tres` | Spéciale d'eau
- `donnees/bonus/elan.tres` | Élan | systemes/objets/amelioration_statut_roulade.gd, donnees/statuts/elan.tres, donnees/bonus/agilite.tres
- `donnees/bonus/epee_de_damocles.tres` | Épée de Damoclès | systemes/objets/amelioration_damocles.gd, donnees/bonus/puissance.tres
- `donnees/bonus/epee_de_damocles_2.tres` | Épée de Damoclès 2 | systemes/objets/amelioration_force_damocles.gd, donnees/bonus/epee_de_damocles.tres
- `donnees/bonus/feu_chargee.tres` | Attaque chargée de feu
- `donnees/bonus/feu_combo.tres` | Combo de feu 1
- `donnees/bonus/feu_combo_2.tres` | Combo de feu 2 | donnees/bonus/feu_combo.tres
- `donnees/bonus/feu_combo_3.tres` | Combo de feu 3 | donnees/bonus/feu_combo_2.tres
- `donnees/bonus/feu_speciale.tres` | Spéciale de feu
- `donnees/bonus/focus.tres` | Focus | systemes/objets/amelioration_utilisation_sort.gd, donnees/bonus/concentration.tres
- `donnees/bonus/foudre_chargee.tres` | Attaque chargée de foudre
- `donnees/bonus/foudre_combo.tres` | Combo de foudre 1
- `donnees/bonus/foudre_combo_2.tres` | Combo de foudre 2 | donnees/bonus/foudre_combo.tres
- `donnees/bonus/foudre_combo_3.tres` | Combo de foudre 3 | donnees/bonus/foudre_combo_2.tres
- `donnees/bonus/foudre_speciale.tres` | Spéciale de foudre
- `donnees/bonus/fournaise.tres` | Fournaise | systemes/objets/amelioration_degats.gd, donnees/statuts/brulure.tres
- `donnees/bonus/haute_tension.tres` | Haute tension | systemes/objets/amelioration_degats.gd, donnees/statuts/charge_foudre.tres
- `donnees/bonus/kirin.tres` | Kirin | systemes/objets/amelioration_kirin.gd, donnees/attaques/foudroiement.tres, donnees/attaques/eclair_kirin.tres
- `donnees/bonus/kirin_2.tres` | Kirin 2 | systemes/objets/amelioration_kirin.gd, donnees/attaques/foudroiement.tres, donnees/bonus/kirin.tres, donnees/attaques/eclair_kirin.tres, donnees/statuts/sol_charge.tres
- `donnees/bonus/maitrise_elementaire.tres` | Maîtrise élémentaire | donnees/bonus/concentration.tres
- `donnees/bonus/maree_haute.tres` | Marée haute | systemes/objets/amelioration_degats.gd
- `donnees/bonus/njord_chargee.tres` | Attaque chargée de Njord | donnees/bonus/typhon_mystique.tres
- `donnees/bonus/njord_combo.tres` | Combo de Njord | donnees/bonus/typhon_mystique.tres
- `donnees/bonus/njord_speciale.tres` | Spéciale de Njord | donnees/bonus/typhon_mystique.tres
- `donnees/bonus/pas_de_l_eclair.tres` | Pas de l'éclair | systemes/objets/amelioration_roulade.gd, donnees/bonus/foudre_speciale.tres, donnees/attaques/charge_eclair.tres
- `donnees/bonus/pas_de_l_eclair_2.tres` | Pas de l'éclair 2 | systemes/objets/amelioration_roulade_renfort.gd, donnees/bonus/pas_de_l_eclair.tres
- `donnees/bonus/peau_dure.tres` | Peau dure | donnees/bonus/vigueur.tres
- `donnees/bonus/potion_eau.tres` | Potion d'eau | donnees/bonus/eau_speciale.tres, donnees/statuts/regeneration.tres
- `donnees/bonus/potion_feu.tres` | Potion de feu | donnees/bonus/feu_speciale.tres
- `donnees/bonus/potion_foudre.tres` | Potion de foudre | donnees/bonus/foudre_speciale.tres, donnees/statuts/celerite.tres
- `donnees/bonus/potion_njord.tres` | Potion de Njord | donnees/bonus/njord_speciale.tres, donnees/statuts/regeneration.tres
- `donnees/bonus/potion_supersub.tres` | Potion Supersub | donnees/bonus/supersub_speciale.tres, donnees/statuts/celerite.tres
- `donnees/bonus/potion_vent.tres` | Potion de vent | donnees/bonus/vent_speciale.tres
- `donnees/bonus/potion_vents_ardents.tres` | Potion ardente | donnees/bonus/vents_ardents_speciale.tres
- `donnees/bonus/puissance.tres` | Puissance
- `donnees/bonus/reaction_en_chaine.tres` | Réaction en chaîne | systemes/objets/amelioration_reaction_chaine.gd, donnees/statuts/charge_foudre.tres
- `donnees/bonus/recuperation.tres` | Récupération | systemes/objets/amelioration_recharge_victoire.gd, donnees/bonus/concentration.tres
- `donnees/bonus/ressac.tres` | Ressac | systemes/objets/amelioration_orbe_coup.gd, acteurs/effets/orbe_eau.tscn, donnees/bonus/eau_chargee.tres
- `donnees/bonus/ressac_2.tres` | Ressac 2 | systemes/objets/amelioration_soin_orbes.gd, donnees/bonus/ressac.tres
- `donnees/bonus/second_souffle.tres` | Second souffle | systemes/objets/amelioration_second_souffle.gd, donnees/bonus/vigueur.tres
- `donnees/bonus/soif_de_sang.tres` | Soif de sang | systemes/objets/amelioration_soif_de_sang.gd, donnees/bonus/puissance.tres
- `donnees/bonus/soins_partages.tres` | Soins partagés | systemes/objets/amelioration_soin_buddy.gd, donnees/bonus/buddy.tres
- `donnees/bonus/sort_ame_soeur.tres` | Sort : Âme sœur | donnees/sorts/ame_soeur.tres
- `donnees/bonus/sort_boule_de_feu.tres` | Sort : Boule de feu | donnees/sorts/boule_de_feu.tres
- `donnees/bonus/sort_bourrasque.tres` | Sort : Bourrasque | donnees/sorts/bourrasque.tres
- `donnees/bonus/sort_embrasement.tres` | Sort : Embrasement | donnees/sorts/embrasement.tres
- `donnees/bonus/sort_envol.tres` | Sort : Envol | donnees/sorts/envol.tres
- `donnees/bonus/sort_paratonnerre.tres` | Sort : Paratonnerre | donnees/sorts/paratonnerre.tres
- `donnees/bonus/sort_resurgence.tres` | Sort : Résurgence | donnees/sorts/resurgence.tres
- `donnees/bonus/sort_rouquine.tres` | Sort : Rouquine | donnees/sorts/rouquine.tres
- `donnees/bonus/sort_ruee_orage.tres` | Sort : Ruée d'orage | donnees/sorts/ruee_orage.tres
- `donnees/bonus/sort_surcharge.tres` | Sort : Surcharge | donnees/sorts/surcharge.tres
- `donnees/bonus/sort_torrent.tres` | Sort : Torrent | donnees/sorts/torrent.tres
- `donnees/bonus/souplesse.tres` | Souplesse | donnees/bonus/agilite.tres
- `donnees/bonus/source_de_njord.tres` | Source de Njord | systemes/objets/amelioration_orbes_speciale.gd, acteurs/effets/orbe_eau.tscn, donnees/bonus/typhon_mystique.tres
- `donnees/bonus/supersub.tres` | Supersub | systemes/objets/amelioration_supersub.gd, donnees/statuts/etourdi.tres, donnees/statuts/supersub.tres, donnees/attaques/lame_eclair.tres, donnees/attaques/lame_vent.tres
- `donnees/bonus/supersub_chargee.tres` | Attaque chargée Supersub
- `donnees/bonus/supersub_combo.tres` | Combo Supersub
- `donnees/bonus/supersub_speciale.tres` | Spéciale Supersub
- `donnees/bonus/tempete_de_fuego.tres` | Tempête de fuego | systemes/objets/amelioration_reaction.gd, donnees/reactions/tempete_de_fuego.tres
- `donnees/bonus/tempete_de_fuego_2.tres` | Tempête de fuego 2 | systemes/objets/amelioration_trainee_tornade.gd, donnees/bonus/tempete_de_fuego.tres, acteurs/effets/zone_feu_tornade.tscn
- `donnees/bonus/the_loved.tres` | The Loved | systemes/objets/amelioration_the_loved.gd, donnees/bonus/the_lover.tres, donnees/modeles/the_loved.tres, donnees/combinaisons/the_loved.tres, donnees/attaques/dernier_battement.tres, donnees/combinaisons/the_loved_mort.tres
- `donnees/bonus/the_loved_2.tres` | The Loved 2 | systemes/objets/amelioration_the_loved.gd, donnees/bonus/the_lover.tres, donnees/modeles/the_loved.tres, donnees/bonus/the_loved.tres, donnees/combinaisons/the_loved.tres, donnees/attaques/dernier_battement.tres, donnees/combinaisons/the_loved_mort.tres
- `donnees/bonus/the_lover.tres` | The Lover | systemes/objets/amelioration_the_lover.gd, donnees/statuts/lien_d_amour.tres, donnees/attaques/fleche_cataclysme.tres, donnees/modeles/the_lover.tres, donnees/combinaisons/the_lover.tres
- `donnees/bonus/typhon_mystique.tres` | Typhon mystique | systemes/objets/amelioration_typhon.gd, donnees/statuts/vent_arriere.tres
- `donnees/bonus/typhon_mystique_2.tres` | Typhon mystique 2 | systemes/objets/amelioration_typhon.gd, donnees/statuts/vent_arriere.tres, donnees/bonus/typhon_mystique.tres
- `donnees/bonus/typhon_mystique_3.tres` | Typhon mystique 3 | systemes/objets/amelioration_typhon.gd, donnees/statuts/vent_arriere.tres, donnees/bonus/typhon_mystique_2.tres
- `donnees/bonus/vent_arriere.tres` | Vent arrière | systemes/objets/amelioration_statut_deplacement.gd, donnees/statuts/vent_arriere.tres, donnees/bonus/vent_combo.tres
- `donnees/bonus/vent_chargee.tres` | Attaque chargée de vent
- `donnees/bonus/vent_chargee_2.tres` | Attaque chargée de vent 2 | systemes/objets/amelioration_statut_coup.gd, donnees/bonus/vent_chargee.tres, donnees/statuts/sonne.tres, donnees/statuts/aspiration.tres
- `donnees/bonus/vent_combo.tres` | Combo de vent
- `donnees/bonus/vent_combo_2.tres` | Combo de vent 2 | donnees/bonus/vent_combo.tres
- `donnees/bonus/vent_combo_3.tres` | Combo de vent 3 | systemes/objets/amelioration_statut_coup.gd, donnees/bonus/vent_combo_2.tres, donnees/statuts/vent_arriere.tres
- `donnees/bonus/vent_speciale.tres` | Spéciale de vent
- `donnees/bonus/vents_ardents_chargee.tres` | Attaque chargée ardente | donnees/bonus/tempete_de_fuego.tres
- `donnees/bonus/vents_ardents_combo.tres` | Combo ardent | donnees/bonus/tempete_de_fuego.tres
- `donnees/bonus/vents_ardents_speciale.tres` | Spéciale ardente | donnees/bonus/tempete_de_fuego.tres
- `donnees/bonus/vigueur.tres` | Vigueur

### donnees/combinaisons
- `donnees/combinaisons/kirin.tres` | Kirin | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/plasma.tres` | Plasma | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/supersub.tres` | Supersub | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/tempete_de_fuego.tres` | Tempête de fuego | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/the_loved.tres` | The Loved | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/the_loved_mort.tres` | Dernier battement | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/the_lover.tres` | Flèche du cataclysme | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd
- `donnees/combinaisons/typhon.tres` | Typhon mystique | systemes/effets/scene_combinaison.gd, acteurs/effets/piece_de_scene.gd

### donnees/elements
- `donnees/elements/aquafulgur.tres` | Aquafulgur | systemes/effets/element.gd
- `donnees/elements/eau.tres` | Eau | systemes/effets/element.gd, donnees/statuts/mouille.tres, acteurs/effets/orbe_eau.tscn
- `donnees/elements/ebullition.tres` | Ébullition | systemes/effets/element.gd
- `donnees/elements/feu.tres` | Feu | systemes/effets/element.gd, donnees/statuts/brulure.tres, acteurs/effets/zone_feu_tourbillon.tscn
- `donnees/elements/foudre.tres` | Foudre | systemes/effets/element.gd, donnees/statuts/charge_foudre.tres
- `donnees/elements/givre.tres` | Givre | systemes/effets/element.gd, donnees/statuts/gelure.tres
- `donnees/elements/malediction.tres` | Malédiction | systemes/effets/element.gd, donnees/statuts/anti_soin.tres
- `donnees/elements/njord.tres` | Njord | systemes/effets/element.gd
- `donnees/elements/plasma.tres` | Plasma | systemes/effets/element.gd
- `donnees/elements/supersub.tres` | Supersub | systemes/effets/element.gd
- `donnees/elements/vent.tres` | Vent | systemes/effets/element.gd
- `donnees/elements/vents_ardents.tres` | Vents ardents | systemes/effets/element.gd

### donnees/evenements
- `donnees/evenements/maison_de_monstres.tres` | Maison de monstres | systemes/partie/evenement_salle.gd, niveaux/commun/coffre.tscn

### donnees/mondes
- `donnees/mondes/cirque.tres` | Le Cirque des cauchemars | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/cirque/combat.tres, donnees/salles/cirque/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/cirque/tresor.tres, donnees/salles/cirque/boss.tres, donnees/salles/cirque/combat_dore.tres, donnees/decors/cirque.tres, donnees/ambiances/cirque.tres, donnees/mondes/regle_projecteurs.tres, acteurs/ennemis/illusionniste.tscn, acteurs/ennemis/imitateur.tscn
- `donnees/mondes/crypte.tres` | La Crypte | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/crypte/combat.tres, donnees/salles/crypte/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/crypte/tresor.tres, donnees/salles/crypte/combat_dore.tres, donnees/salles/crypte/boss.tres, acteurs/ennemis/colosse_os.tscn, donnees/decors/crypte.tres, donnees/ambiances/crypte.tres, acteurs/ennemis/necromancien.tscn
- `donnees/mondes/echiquier.tres` | L'Échiquier | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/echiquier/combat.tres, donnees/salles/echiquier/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/echiquier/tresor.tres, donnees/salles/echiquier/boss.tres, donnees/salles/echiquier/combat_dore.tres, acteurs/ennemis/imperatrice.tscn, donnees/decors/echiquier.tres, donnees/ambiances/echiquier.tres, donnees/mondes/regle_tours.tres, acteurs/ennemis/destrier.tscn, acteurs/ennemis/cesar.tscn
- `donnees/mondes/glacier.tres` | Le Glacier | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/glacier/combat.tres, donnees/salles/glacier/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/glacier/tresor.tres, donnees/salles/glacier/combat_dore.tres, donnees/salles/glacier/boss.tres, acteurs/ennemis/loup_alpha.tscn, donnees/decors/glacier.tres, donnees/ambiances/glacier.tres, acteurs/ennemis/golem_glace.tscn, acteurs/ennemis/phoque_belier.tscn
- `donnees/mondes/horlogerie.tres` | L'Horlogerie | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/horlogerie/combat.tres, donnees/salles/horlogerie/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/horlogerie/tresor.tres, donnees/salles/horlogerie/boss.tres, donnees/salles/horlogerie/combat_dore.tres, donnees/decors/horlogerie.tres, donnees/ambiances/horlogerie.tres, donnees/mondes/regle_tapis.tres, acteurs/ennemis/planetaire.tscn, acteurs/ennemis/remonteur.tscn
- `donnees/mondes/ruines.tres` | Les Ruines | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/combat.tres, donnees/salles/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/tresor.tres, donnees/salles/combat_dore.tres, donnees/salles/mini_boss.tres, acteurs/ennemis/champion_ruines.tscn, donnees/decors/ruines.tres, donnees/ambiances/ruines.tres, acteurs/ennemis/elementaire_foudre.tscn, acteurs/ennemis/porte_dalle.tscn
- `donnees/mondes/volcan.tres` | Le Volcan | systemes/partie/monde.gd, systemes/partie/type_salle.gd, donnees/salles/volcan/combat.tres, donnees/salles/volcan/combat_difficile.tres, donnees/salles/fontaine.tres, donnees/salles/volcan/tresor.tres, donnees/salles/volcan/combat_dore.tres, donnees/salles/volcan/boss.tres, acteurs/ennemis/titan_magma.tscn, donnees/decors/volcan.tres, donnees/ambiances/volcan.tres, acteurs/ennemis/pyromancien.tscn

### donnees/objets
- `donnees/objets/aimant_brutal.tres` | Aimant brutal | systemes/objets/objet_degats_deplacement.gd
- `donnees/objets/amulette_des_marees.tres` | Amulette des marées | systemes/objets/objet_elementaire.gd
- `donnees/objets/anneau_de_midas.tres` | Anneau de Midas | systemes/objets/objet_salle_parfaite.gd
- `donnees/objets/anneau_des_marees.tres` | Anneau des marées | systemes/objets/objet_eclats_dernier_coup.gd, donnees/statuts/mouille.tres
- `donnees/objets/anneau_du_precurseur.tres` | Anneau du précurseur | systemes/objets/objet_salle_parfaite.gd
- `donnees/objets/arc_electrique.tres` | Arc électrique | systemes/objets/objet_arc_elementaire.gd
- `donnees/objets/baguette_vorace.tres` | Baguette vorace | systemes/objets/objet_sort_sur_victoire.gd
- `donnees/objets/baume_du_guerisseur.tres` | Baume du guérisseur | systemes/objets/objet_soin_en_plus.gd
- `donnees/objets/bottes_de_braise.tres` | Bottes de braise | systemes/objets/objet_trainee_roulade.gd, acteurs/effets/zone_element.tscn
- `donnees/objets/boucle_d_enel.tres` | Boucle d'Enel | systemes/objets/objet_statut_pose.gd, donnees/statuts/etourdi.tres, donnees/statuts/boucle_d_enel.tres
- `donnees/objets/braise_contagieuse.tres` | Braise contagieuse | systemes/objets/objet_transmission_statut.gd
- `donnees/objets/braises_tenaces.tres` | Braises tenaces | systemes/objets/objet_elementaire.gd
- `donnees/objets/cendre_de_grace.tres` | Cendre de grâce | systemes/objets/objet_cendre.gd
- `donnees/objets/chandelle_infernale.tres` | Chandelle infernale | systemes/objets/objet_cumuls_max.gd, donnees/statuts/brulure.tres
- `donnees/objets/coeur_de_volcan.tres` | Cœur de volcan | systemes/objets/objet_degats_zone.gd
- `donnees/objets/conducteur.tres` | Conducteur | systemes/objets/objet_elementaire.gd
- `donnees/objets/coup_de_grace.tres` | Coup de grâce | systemes/objets/objet_degats_contre_statut.gd, donnees/statuts/etourdi.tres
- `donnees/objets/coupe_du_vainqueur.tres` | Coupe du vainqueur | systemes/objets/objet_soin_victoire.gd
- `donnees/objets/derniere_etincelle.tres` | Dernière étincelle | systemes/objets/objet_explosion_victoire.gd, donnees/attaques/derniere_etincelle.tres, acteurs/effets/sorts/impact_boule_feu.tscn
- `donnees/objets/ecaille_de_dragon.tres` | Écaille de dragon | systemes/objets/objet_soin_zone.gd
- `donnees/objets/eclat_de_rage.tres` | Éclat de rage | systemes/objets/objet_statut_sur_etourdissement.gd, donnees/statuts/fureur.tres
- `donnees/objets/enclume_d_hephaistos.tres` | Enclume d'Héphaïstos | systemes/objets/objet_force_break.gd
- `donnees/objets/essence_de_poursuite.tres` | Essence de poursuite | systemes/objets/objet_essence_poursuite.gd
- `donnees/objets/fiole_d_averse.tres` | Fiole d'averse | systemes/objets/objet_eclats_sur_coup.gd, donnees/statuts/mouille.tres
- `donnees/objets/gantelets_de_force.tres` | Gantelets de force | systemes/objets/objet_force.gd, donnees/statuts/force.tres
- `donnees/objets/jarre_des_danaides.tres` | Jarre des Danaïdes | systemes/objets/objet_chute_goutte.gd
- `donnees/objets/la_buveuse.tres` | La buveuse | systemes/objets/objet_buveuse.gd
- `donnees/objets/lame_ardente.tres` | Lame ardente | systemes/objets/objet_statut_tous_les_coups.gd, donnees/statuts/bouclier_de_feu.tres
- `donnees/objets/larme_d_ondine.tres` | Larme d'ondine | systemes/objets/objet_vie_max.gd
- `donnees/objets/lentille_du_mage.tres` | Lentille du mage | systemes/objets/objet_degats_projectiles.gd
- `donnees/objets/lotus_des_naiades.tres` | Lotus des naïades | systemes/objets/objet_soin_speciale.gd
- `donnees/objets/marteau_sonnant.tres` | Marteau sonnant | systemes/objets/objet_duree_statuts.gd
- `donnees/objets/medaille_du_maitre.tres` | Médaille du maître d'armes | systemes/objets/objet_speciale_renforcee.gd, donnees/statuts/speciale_renforcee.tres
- `donnees/objets/mjolnir.tres` | Mjölnir | systemes/objets/objet_statut_pose.gd, donnees/statuts/etourdi.tres, donnees/attaques/eclair.tres
- `donnees/objets/oeil_du_cyclone.tres` | Œil du cyclone | systemes/objets/objet_elementaire.gd, donnees/statuts/sonne.tres
- `donnees/objets/os_du_compagnon.tres` | Os du compagnon | systemes/objets/objet_renfort_invocations.gd
- `donnees/objets/parchemin_d_echo.tres` | Parchemin d'écho | systemes/objets/objet_utilisation_sort.gd
- `donnees/objets/pile_de_volta.tres` | Pile de Volta | systemes/objets/objet_energie_max.gd
- `donnees/objets/pluie_d_orage.tres` | Pluie d'orage | systemes/objets/objet_orbe_eclairs.gd
- `donnees/objets/plume_du_vent.tres` | Plume du vent | systemes/objets/objet_cout_roulade.gd
- `donnees/objets/quilles_de_boree.tres` | Quilles de Borée | systemes/objets/objet_projection_en_chaine.gd
- `donnees/objets/roulade_tempete.tres` | Roulade tempête | systemes/objets/objet_roulade_repousse.gd
- `donnees/objets/sablier_complice.tres` | Sablier complice | systemes/objets/objet_duree_bonus_sorts.gd
- `donnees/objets/sablier_ensorcele.tres` | Sablier ensorcelé | systemes/objets/objet_duree_statuts.gd
- `donnees/objets/sangsue.tres` | Sangsue | systemes/objets/objet_soin_statut.gd
- `donnees/objets/sillage_d_ecume.tres` | Sillage d'écume | systemes/objets/objet_orbe_deplacement.gd
- `donnees/objets/siphon.tres` | Siphon | systemes/objets/objet_statut_combo.gd, donnees/statuts/aspiration.tres
- `donnees/objets/source_vive.tres` | Source vive | systemes/objets/objet_goutte_soin.gd, donnees/statuts/mouille.tres
- `donnees/objets/talisman_etoile.tres` | Talisman étoilé | systemes/objets/objet_degats_niveau_neutre.gd
- `donnees/objets/talon_d_achille.tres` | Talon d'Achille | systemes/objets/objet_degats_a_terre.gd
- `donnees/objets/tambour_de_raijin.tres` | Tambour de Raijin | systemes/objets/objet_recharge_combo.gd
- `donnees/objets/transformateur.tres` | Transformateur | systemes/objets/objet_vitesse_attaque.gd
- `donnees/objets/voile_du_zephyr.tres` | Voile du zéphyr | systemes/objets/objet_invulnerabilite_roulade.gd

### donnees/reactions
- `donnees/reactions/tempete_de_fuego.tres` | Tempête de fuego | systemes/effets/reaction_elementaire.gd, donnees/statuts/brulure.tres, acteurs/effets/tornade_feu.tscn, donnees/combinaisons/tempete_de_fuego.tres

### donnees/salles
- `donnees/salles/antichambre.tres` | L'antichambre | systemes/partie/type_salle.gd, niveaux/salles/antichambre.tscn, acteurs/pnj/antichambre.tscn

### donnees/salles/cirque
- `donnees/salles/cirque/boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, acteurs/ennemis/marche_noir_boss.tscn
- `donnees/salles/cirque/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/illusionniste.tscn, acteurs/ennemis/echassier.tscn, acteurs/ennemis/imitateur.tscn
- `donnees/salles/cirque/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/illusionniste.tscn, acteurs/ennemis/echassier.tscn, acteurs/ennemis/imitateur.tscn
- `donnees/salles/cirque/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/illusionniste.tscn, acteurs/ennemis/echassier.tscn, acteurs/ennemis/imitateur.tscn
- `donnees/salles/cirque/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/illusionniste.tscn, acteurs/ennemis/echassier.tscn, acteurs/ennemis/imitateur.tscn

### donnees/salles
- `donnees/salles/coffre_midas.tres` | Coffre-fort de Midas | systemes/partie/type_salle.gd, niveaux/salles/arene_ouverte.tscn, niveaux/commun/coffre_midas.tscn
- `donnees/salles/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/ennemi.tscn, acteurs/ennemis/archer.tscn, acteurs/ennemis/elementaire_feu.tscn
- `donnees/salles/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/ennemi.tscn, acteurs/ennemis/archer.tscn, acteurs/ennemis/elementaire_feu.tscn
- `donnees/salles/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/ennemi.tscn, acteurs/ennemis/archer.tscn, acteurs/ennemis/elementaire_feu.tscn

### donnees/salles/crypte
- `donnees/salles/crypte/boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, niveaux/salles/arene_boss_cour.tscn, niveaux/salles/arene_boss_croix.tscn, acteurs/ennemis/vampire.tscn, acteurs/ennemis/dame_cierges.tscn
- `donnees/salles/crypte/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/corbeau.tscn, acteurs/ennemis/spectre.tscn, acteurs/ennemis/necromancien.tscn
- `donnees/salles/crypte/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/corbeau.tscn, acteurs/ennemis/spectre.tscn, acteurs/ennemis/necromancien.tscn
- `donnees/salles/crypte/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/corbeau.tscn, acteurs/ennemis/spectre.tscn, acteurs/ennemis/necromancien.tscn
- `donnees/salles/crypte/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/corbeau.tscn, acteurs/ennemis/spectre.tscn, acteurs/ennemis/necromancien.tscn

### donnees/salles/echiquier
- `donnees/salles/echiquier/boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, acteurs/ennemis/deux_mains.tscn, acteurs/ennemis/gambit.tscn
- `donnees/salles/echiquier/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/pion_gladiateur.tscn, acteurs/ennemis/tour_en_char.tscn, acteurs/ennemis/augure.tscn
- `donnees/salles/echiquier/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/pion_gladiateur.tscn, acteurs/ennemis/tour_en_char.tscn, acteurs/ennemis/augure.tscn
- `donnees/salles/echiquier/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/pion_gladiateur.tscn, acteurs/ennemis/tour_en_char.tscn, acteurs/ennemis/augure.tscn
- `donnees/salles/echiquier/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/pion_gladiateur.tscn, acteurs/ennemis/tour_en_char.tscn, acteurs/ennemis/augure.tscn

### donnees/salles
- `donnees/salles/fontaine.tres` | Fontaine de soin | systemes/partie/type_salle.gd, niveaux/salles/salle_fontaine.tscn
- `donnees/salles/frere_de_sang.tres` | Le Frère de sang | systemes/partie/type_salle.gd, niveaux/salles/arene_ouverte.tscn, acteurs/pnj/frere_de_sang.tscn

### donnees/salles/glacier
- `donnees/salles/glacier/boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, niveaux/salles/arene_boss_cour.tscn, niveaux/salles/arene_boss_croix.tscn, acteurs/ennemis/loup_garou.tscn, acteurs/ennemis/valseuse_givre.tscn
- `donnees/salles/glacier/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/loup_glaces.tscn, acteurs/ennemis/golem_glace.tscn, acteurs/ennemis/esprit_blizzard.tscn
- `donnees/salles/glacier/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/loup_glaces.tscn, acteurs/ennemis/golem_glace.tscn, acteurs/ennemis/esprit_blizzard.tscn
- `donnees/salles/glacier/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/loup_glaces.tscn, acteurs/ennemis/golem_glace.tscn, acteurs/ennemis/esprit_blizzard.tscn
- `donnees/salles/glacier/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/loup_glaces.tscn, acteurs/ennemis/golem_glace.tscn, acteurs/ennemis/esprit_blizzard.tscn

### donnees/salles/horlogerie
- `donnees/salles/horlogerie/boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, acteurs/ennemis/veuve_minuit.tscn
- `donnees/salles/horlogerie/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/soldat_cle.tscn, acteurs/ennemis/garde_cuivre.tscn, acteurs/ennemis/planetaire.tscn
- `donnees/salles/horlogerie/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/soldat_cle.tscn, acteurs/ennemis/garde_cuivre.tscn, acteurs/ennemis/planetaire.tscn
- `donnees/salles/horlogerie/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/soldat_cle.tscn, acteurs/ennemis/garde_cuivre.tscn, acteurs/ennemis/planetaire.tscn
- `donnees/salles/horlogerie/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/soldat_cle.tscn, acteurs/ennemis/garde_cuivre.tscn, acteurs/ennemis/planetaire.tscn

### donnees/salles
- `donnees/salles/loterie.tres` | La loterie | systemes/partie/type_salle.gd, niveaux/salles/arene_ouverte.tscn, acteurs/pnj/loterie.tscn
- `donnees/salles/mini_boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, niveaux/salles/arene_boss_cour.tscn, niveaux/salles/arene_boss_croix.tscn, acteurs/ennemis/boss_ruines.tscn, acteurs/ennemis/echo_ruines.tscn
- `donnees/salles/parieur.tres` | Le Parieur | systemes/partie/type_salle.gd, niveaux/salles/arene_ouverte.tscn, acteurs/pnj/parieur.tscn
- `donnees/salles/repos_danaides.tres` | Repos des Danaïdes | systemes/partie/type_salle.gd, niveaux/salles/salle_danaides.tscn, acteurs/pnj/danaides/repos_danaides.tscn
- `donnees/salles/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/ennemi.tscn, acteurs/ennemis/archer.tscn, acteurs/ennemis/elementaire_feu.tscn

### donnees/salles/volcan
- `donnees/salles/volcan/boss.tres` | Le boss | systemes/partie/type_salle.gd, niveaux/salles/arene_boss.tscn, niveaux/salles/arene_boss_cour.tscn, niveaux/salles/arene_boss_croix.tscn, acteurs/ennemis/roi_cendres.tscn, acteurs/ennemis/serpent_braises.tscn
- `donnees/salles/volcan/combat.tres` | Combat | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/molosse_lave.tscn, acteurs/ennemis/squelette_calcine.tscn, acteurs/ennemis/pyromancien.tscn
- `donnees/salles/volcan/combat_difficile.tres` | Combat difficile | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/molosse_lave.tscn, acteurs/ennemis/squelette_calcine.tscn, acteurs/ennemis/pyromancien.tscn
- `donnees/salles/volcan/combat_dore.tres` | Combat doré | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/molosse_lave.tscn, acteurs/ennemis/squelette_calcine.tscn, acteurs/ennemis/pyromancien.tscn
- `donnees/salles/volcan/tresor.tres` | Salle au trésor | systemes/partie/type_salle.gd, niveaux/salles/salle_cour.tscn, niveaux/salles/salle_galerie.tscn, niveaux/salles/salle_croix.tscn, niveaux/salles/salle_alcoves.tscn, niveaux/salles/salle_equerre.tscn, niveaux/salles/salle_murets.tscn, niveaux/salles/salle_nef.tscn, niveaux/salles/salle_eboulis.tscn, niveaux/salles/salle_t.tscn, niveaux/salles/salle_vestibule.tscn, acteurs/ennemis/molosse_lave.tscn, acteurs/ennemis/squelette_calcine.tscn, acteurs/ennemis/pyromancien.tscn

### donnees/sorts
- `donnees/sorts/ame_soeur.tres` | Âme sœur | systemes/sorts/sort.gd, acteurs/sorts/invocation_ame_soeur.tscn, donnees/sorts/ame_soeur_2.tres
- `donnees/sorts/ame_soeur_2.tres` | Âme sœur | systemes/sorts/sort.gd, acteurs/sorts/invocation_ame_soeur_2.tscn, donnees/sorts/ame_soeur_3.tres
- `donnees/sorts/ame_soeur_3.tres` | Âme sœur | systemes/sorts/sort.gd, acteurs/sorts/invocation_ame_soeur_3.tscn
- `donnees/sorts/boule_de_feu.tres` | Boule de feu | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/projectiles/boule_de_feu_sort.tscn, donnees/sorts/boule_de_feu_2.tres
- `donnees/sorts/boule_de_feu_2.tres` | Boule de feu | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/projectiles/boule_de_feu_sort.tscn, donnees/sorts/boule_de_feu_3.tres
- `donnees/sorts/boule_de_feu_3.tres` | Boule de feu | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/projectiles/boule_de_feu_sort.tscn, acteurs/effets/zone_feu_large.tscn, acteurs/sorts/vol_de_feu.tscn
- `donnees/sorts/bourrasque.tres` | Bourrasque | systemes/sorts/sort.gd, systemes/effets/element.gd, donnees/sorts/bourrasque_2.tres, acteurs/effets/sorts/souffle_vent.tscn
- `donnees/sorts/bourrasque_2.tres` | Bourrasque | systemes/sorts/sort.gd, systemes/effets/element.gd, donnees/sorts/bourrasque_3.tres, acteurs/effets/sorts/souffle_vent.tscn
- `donnees/sorts/bourrasque_3.tres` | Bourrasque | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/effets/sorts/souffle_vent.tscn
- `donnees/sorts/embrasement.tres` | Embrasement | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/embrasement.tscn, donnees/sorts/embrasement_2.tres
- `donnees/sorts/embrasement_2.tres` | Embrasement | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/embrasement_2.tscn, donnees/sorts/embrasement_3.tres
- `donnees/sorts/embrasement_3.tres` | Embrasement | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/embrasement_3.tscn, donnees/statuts/brulure.tres
- `donnees/sorts/envol.tres` | Envol | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/envol.tscn, donnees/sorts/envol_2.tres
- `donnees/sorts/envol_2.tres` | Envol | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/envol_2.tscn, donnees/sorts/envol_3.tres
- `donnees/sorts/envol_3.tres` | Envol | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/envol_3.tscn
- `donnees/sorts/fouet_de_l_osa.tres` | Fouet de l'Osa | systemes/sorts/sort.gd, donnees/statuts/fouet_de_l_osa.tres, acteurs/effets/sorts/fouet_osa.tscn, acteurs/effets/sorts/fil_osa.tscn, donnees/sorts/fouet_de_l_osa_2.tres
- `donnees/sorts/fouet_de_l_osa_2.tres` | Fouet de l'Osa | systemes/sorts/sort.gd, donnees/statuts/fouet_de_l_osa_2.tres, acteurs/effets/sorts/fouet_osa.tscn, acteurs/effets/sorts/fil_osa.tscn, donnees/sorts/fouet_de_l_osa_3.tres
- `donnees/sorts/fouet_de_l_osa_3.tres` | Fouet de l'Osa | systemes/sorts/sort.gd, donnees/statuts/fouet_de_l_osa_3.tres, acteurs/effets/sorts/fouet_osa.tscn, acteurs/effets/sorts/fil_osa.tscn
- `donnees/sorts/paratonnerre.tres` | Paratonnerre | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/paratonnerre.tscn, donnees/sorts/paratonnerre_2.tres
- `donnees/sorts/paratonnerre_2.tres` | Paratonnerre | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/paratonnerre_2.tscn, donnees/sorts/paratonnerre_3.tres
- `donnees/sorts/paratonnerre_3.tres` | Paratonnerre | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/paratonnerre_3.tscn
- `donnees/sorts/resurgence.tres` | Résurgence | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/resurgence.tscn, donnees/sorts/resurgence_2.tres, acteurs/effets/orbe_eau.tscn
- `donnees/sorts/resurgence_2.tres` | Résurgence | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/resurgence_2.tscn, donnees/sorts/resurgence_3.tres, acteurs/effets/orbe_eau.tscn
- `donnees/sorts/resurgence_3.tres` | Résurgence | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/resurgence_3.tscn, acteurs/effets/orbe_eau.tscn
- `donnees/sorts/rouquine.tres` | Rouquine | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/rouquine.tscn, donnees/sorts/rouquine_2.tres, acteurs/projectiles/boule_de_feu.tscn
- `donnees/sorts/rouquine_2.tres` | Rouquine | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/rouquine_2.tscn, donnees/sorts/rouquine_3.tres, acteurs/projectiles/boule_de_feu.tscn
- `donnees/sorts/rouquine_3.tres` | Rouquine | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/rouquine_3.tscn, acteurs/projectiles/boule_de_feu.tscn
- `donnees/sorts/ruee_orage.tres` | Ruée d'orage | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/ruee_orage.tscn, donnees/sorts/ruee_orage_2.tres
- `donnees/sorts/ruee_orage_2.tres` | Ruée d'orage | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/ruee_orage_2.tscn, donnees/sorts/ruee_orage_3.tres
- `donnees/sorts/ruee_orage_3.tres` | Ruée d'orage | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/sorts/ruee_orage_3.tscn
- `donnees/sorts/surcharge.tres` | Surcharge | systemes/sorts/sort.gd, donnees/statuts/surcharge.tres, donnees/sorts/surcharge_2.tres
- `donnees/sorts/surcharge_2.tres` | Surcharge | systemes/sorts/sort.gd, donnees/statuts/surcharge_2.tres, donnees/sorts/surcharge_3.tres
- `donnees/sorts/surcharge_3.tres` | Surcharge | systemes/sorts/sort.gd, donnees/statuts/surcharge_3.tres
- `donnees/sorts/torrent.tres` | Torrent | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/projectiles/jet_eau.tscn, donnees/sorts/torrent_2.tres
- `donnees/sorts/torrent_2.tres` | Torrent | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/projectiles/jet_eau.tscn, acteurs/effets/orbe_eau.tscn, donnees/sorts/torrent_3.tres
- `donnees/sorts/torrent_3.tres` | Torrent | systemes/sorts/sort.gd, systemes/effets/element.gd, acteurs/projectiles/jet_eau.tscn, acteurs/effets/orbe_eau.tscn

### donnees/statuts
- `donnees/statuts/anti_soin.tres` | Anti-soin | systemes/effets/statut.gd
- `donnees/statuts/aspiration.tres` | Aspiration | systemes/effets/statut.gd, acteurs/effets/aspiration.tscn
- `donnees/statuts/attend_son_tour.tres` | Attend son tour | systemes/effets/statut.gd, acteurs/effets/sablier_attente.tscn
- `donnees/statuts/boucle_d_enel.tres` | Boucle d'Enel | systemes/effets/statut.gd
- `donnees/statuts/bouclier.tres` | Bouclier | systemes/effets/statut.gd, acteurs/effets/bouclier_magique.tscn
- `donnees/statuts/bouclier_ame.tres` | Bouclier d'âme | systemes/effets/statut.gd, acteurs/effets/bulle_bouclier.tscn
- `donnees/statuts/bouclier_de_feu.tres` | Bouclier de feu | systemes/effets/statut.gd
- `donnees/statuts/brulure.tres` | Brûlure | systemes/effets/statut.gd
- `donnees/statuts/cadence_etendard.tres` | Étendard | systemes/effets/statut.gd
- `donnees/statuts/celerite.tres` | Célérité | systemes/effets/statut.gd
- `donnees/statuts/charge_foudre.tres` | Foudre | systemes/effets/statut.gd, donnees/statuts/etourdi.tres
- `donnees/statuts/charge_plasma.tres` | Plasma | systemes/effets/statut.gd
- `donnees/statuts/charme.tres` | Charmé | systemes/effets/statut.gd
- `donnees/statuts/cire.tres` | Cire collante | systemes/effets/statut.gd
- `donnees/statuts/dalle_perdue.tres` | Sans dalle | systemes/effets/statut.gd
- `donnees/statuts/devie.tres` | Dévié | systemes/effets/statut.gd
- `donnees/statuts/elan.tres` | Élan | systemes/effets/statut.gd
- `donnees/statuts/en_l_air.tres` | En l'air | systemes/effets/statut.gd, acteurs/effets/en_l_air.tscn
- `donnees/statuts/entrave.tres` | Entrave | systemes/effets/statut.gd
- `donnees/statuts/epines.tres` | Épines | systemes/effets/statut.gd
- `donnees/statuts/etourdi.tres` | Étourdi | systemes/effets/statut.gd
- `donnees/statuts/force.tres` | Force | systemes/effets/statut.gd
- `donnees/statuts/fouet_de_l_osa.tres` | Fouet de l'Osa | systemes/effets/statut.gd
- `donnees/statuts/fouet_de_l_osa_2.tres` | Fouet de l'Osa | systemes/effets/statut.gd
- `donnees/statuts/fouet_de_l_osa_3.tres` | Fouet de l'Osa | systemes/effets/statut.gd
- `donnees/statuts/fragilise.tres` | Fragilisé | systemes/effets/statut.gd
- `donnees/statuts/fureur.tres` | Fureur | systemes/effets/statut.gd
- `donnees/statuts/gelure.tres` | Gelure | systemes/effets/statut.gd
- `donnees/statuts/groggy.tres` | Groggy | systemes/effets/statut.gd
- `donnees/statuts/invisible.tres` | Invisible | systemes/effets/statut.gd
- `donnees/statuts/lien_d_amour.tres` | Lien d'amour | systemes/effets/statut.gd
- `donnees/statuts/metamorphose.tres` | Métamorphosé | systemes/effets/statut.gd, acteurs/effets/metamorphose.tscn
- `donnees/statuts/mouille.tres` | Mouillé | systemes/effets/statut.gd, acteurs/projectiles/goutte_eau.tscn
- `donnees/statuts/petrifie.tres` | Pétrifié | systemes/effets/statut.gd
- `donnees/statuts/plasma.tres` | État plasma | systemes/effets/statut.gd, acteurs/effets/sorts/aura_plasma.tscn
- `donnees/statuts/projete.tres` | Projeté | systemes/effets/statut.gd
- `donnees/statuts/regeneration.tres` | Régénération | systemes/effets/statut.gd
- `donnees/statuts/sans_defense.tres` | Sans défense | systemes/effets/statut.gd
- `donnees/statuts/sol_charge.tres` | Sol chargé | systemes/effets/statut.gd
- `donnees/statuts/sonne.tres` | Sonné | systemes/effets/statut.gd
- `donnees/statuts/speciale_offerte.tres` | Spéciale gratuite | systemes/effets/statut.gd
- `donnees/statuts/speciale_renforcee.tres` | Spéciale renforcée | systemes/effets/statut.gd
- `donnees/statuts/substitution.tres` | Substitution | systemes/effets/statut.gd, acteurs/effets/aura_substitution.tscn
- `donnees/statuts/supersub.tres` | Supersub | systemes/effets/statut.gd
- `donnees/statuts/surcharge.tres` | Surcharge | systemes/effets/statut.gd, acteurs/effets/sorts/aura_surcharge.tscn
- `donnees/statuts/surcharge_2.tres` | Surcharge | systemes/effets/statut.gd, acteurs/effets/sorts/aura_surcharge.tscn
- `donnees/statuts/surcharge_3.tres` | Surcharge | systemes/effets/statut.gd, acteurs/effets/sorts/aura_surcharge.tscn
- `donnees/statuts/tenebres.tres` | Ténèbres | systemes/effets/statut.gd
- `donnees/statuts/vedette.tres` | Vedette | systemes/effets/statut.gd
- `donnees/statuts/vent_arriere.tres` | Vent arrière | systemes/effets/statut.gd
- `donnees/statuts/verglas.tres` | Verglas | systemes/effets/statut.gd

### donnees/tenues
- `donnees/tenues/acier.tres` | Chevalier d'acier | systemes/visuel/tenue.gd, donnees/modeles/chevalier.tres
- `donnees/tenues/boxeur.tres` | Boxeur thaï | systemes/visuel/tenue.gd, donnees/modeles/heros_taijutsu.tres
- `donnees/tenues/bronze.tres` | Légionnaire de bronze | systemes/visuel/tenue.gd, donnees/modeles/chevalier_bronze.tres
- `donnees/tenues/clan.tres` | Chef de clan | systemes/visuel/tenue.gd, donnees/modeles/chevalier_clan.tres
- `donnees/tenues/heros_illusionniste.tres` | L'Illusionniste | systemes/visuel/tenue.gd, donnees/modeles/heros_illusionniste.tres
- `donnees/tenues/ivoire.tres` | Paladin d'ivoire | systemes/visuel/tenue.gd, donnees/modeles/chevalier_ivoire.tres
- `donnees/tenues/maitre_armes.tres` | Maître d'armes | systemes/visuel/tenue.gd, donnees/modeles/maitre_armes.tres
- `donnees/tenues/maitre_armes_ronin.tres` | Rônin de braise | systemes/visuel/tenue.gd, donnees/modeles/maitre_armes_ronin.tres
- `donnees/tenues/ninja.tres` | Ninja de l'ombre | systemes/visuel/tenue.gd, donnees/modeles/ninja.tres, systemes/visuel/description_modele.gd, donnees/modeles/grenouille_verte.tres, donnees/modeles/grenouille_orange.tres, donnees/modeles/grenouille_rouge.tres
- `donnees/tenues/nuit.tres` | Prince de la nuit | systemes/visuel/tenue.gd, donnees/modeles/chevalier_nuit.tres
- `donnees/tenues/sables.tres` | Nomade des sables | systemes/visuel/tenue.gd, donnees/modeles/chevalier_sables.tres
- `donnees/tenues/voyageur.tres` | Le Voyageur D.D | systemes/visuel/tenue.gd, donnees/modeles/voyageur.tres
- `donnees/tenues/zango.tres` | Zango le Dozo | systemes/visuel/tenue.gd, donnees/modeles/zango.tres

### niveaux/commun
- `niveaux/commun/coffre_midas.tscn` | Trésor de Midas | niveaux/commun/coffre.tscn, interface/boite_dialogue.tscn, systemes/visuel/rayon_lumiere.gdshader
- `niveaux/commun/coffre_statistique.tscn` | Statistique ! | niveaux/commun/coffre.tscn, donnees/bonus/catalogue_statistique.tres
