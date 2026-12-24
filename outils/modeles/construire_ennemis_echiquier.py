# construire_ennemis_echiquier.py
# Les six ennemis de l'Échiquier, faits avec les croquis validés le 24/12/2026 (docs/croquis/echiquier_arene.py) et animés comme des
# marionnettes (outils/modeles/marionnette.py) :
#   /home/user/hyper-atelier-3d/.venv/bin/python3 outils/modeles/construire_ennemis_echiquier.py [pion_gladiateur tour_char ...]
# écrit modeles/creatures/<nom>.glb et ses palettes. C'est une PREMIÈRE version : l'atelier 3D les remplacera (mêmes noms de fichiers,
# d'animations et de parties, voir docs/MODELES_ENNEMIS.md, commande n° 3).
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))

from marionnette import JEU, avec, cles, marionnette, onde, petites_choses      # noqa: E402
import marionnette as m                                                        # noqa: E402
import echiquier_arene as ea                                                    # noqa: E402
from echiquier_arene import *                                                   # noqa: E402,F403

DEUX_CAMPS = ("blanc", "noir")
OR = ("magie", "magie2")


def tranches(*regles):
    """regles : (premier rang, dernier rang, partie), dans l'ordre ; la 1re qui contient le rang gagne."""
    def regle(rang):
        for a, b, partie in regles:
            if a <= rang <= b: return partie
        return regles[-1][2]
    return regle


# ------------------------------------------------------------------ le Pion gladiateur
def pas(angle, haut=0.05, bras=8):
    """Une marche : les jambes en opposition, le corps qui rebondit."""
    return lambda t: {"jambe_d": (angle * onde(t),), "jambe_g": (-angle * onde(t),), "corps": (4, 2.5 * onde(t), 3 * onde(t), 0, 0, haut * abs(onde(t))), "bras_d": (-bras * onde(t),), "bras_g": (bras * 0.6 * onde(t),), "tete": (0, -2 * onde(t))}

GARDE = {"bras_g": (4, 0, -44, 0.04, -0.06, 0.02), "corps": (12, 0, 8, 0, 0, -0.03), "bras_d": (26, 0, -10), "tete": (6, 0, -6, 0, 0, -0.07)}
SONNE = {"corps": (22, 0, 0), "tete": (26,), "bras_d": (30, 0, 10), "bras_g": (34, 0, -8), "jambe_d": (8,), "jambe_g": (-8,)}
COUCHE = {"racine": (-86, 0, 0, 0, 0.1, 0.30), "bras_d": (0, 0, -40), "bras_g": (0, 0, 40), "tete": (-8,)}
def tangue(pose, partie="corps", ry=9, rz=8): return avec(lambda t: pose, lambda t: {partie: (4 * onde(t, 2), ry * onde(t), rz * onde(t, 1, 0.25))})

PION = {
    "Repos": (2.0, lambda t: {"corps": (1.5 * onde(t), 0, 0, 0, 0, 0.012 * onde(t)), "tete": (0, 0, 8 * onde(t, 1, 0.2)), "bras_d": (4 * onde(t, 1, 0.1),), "bras_g": (3 * onde(t, 1, 0.3),)}),
    "Marche": (0.62, pas(30)),
    "Garde": (0.8, avec(lambda t: GARDE, pas(20, 0.03, 3))),
    "Glaive": (0.9, cles((0, {}), (0.30, {"bras_d": (-14, 0, 14, 0, 0.42, 0.10), "corps": (-7, 0, -22), "jambe_g": (-14,), "jambe_d": (12,)}), (0.42, {"bras_d": (-14, 0, 14, 0, 0.44, 0.10), "corps": (-8, 0, -24), "jambe_g": (-16,), "jambe_d": (14,)}), (0.52, {"bras_d": (16, 0, 12, 0.10, -0.52, 0), "corps": (20, 0, 26, 0, -0.18, -0.03), "jambe_g": (-30,), "jambe_d": (30,), "bras_g": (20, 0, 20)}), (0.68, {"bras_d": (16, 0, 12, 0.10, -0.46, 0), "corps": (18, 0, 22, 0, -0.16, -0.03), "jambe_g": (-28,), "jambe_d": (28,), "bras_g": (18, 0, 18)}), (1, {}))),
    "Saute_devant": (0.5, cles((0, {}), (0.2, {"corps": (16, 0, 0, 0, 0, -0.10)}), (0.6, {"racine": (0, 0, 0, 0, 0, 0.55), "corps": (-6, 0, 22), "bras_g": (-26, 0, -50, 0.05, -0.15, 0.10), "bras_d": (30, 0, -20), "jambe_d": (42,), "jambe_g": (-38,)}), (1, GARDE))),
    "Bloque": (0.3, cles((0, GARDE), (0.3, {**GARDE, "corps": (-6, 0, 12, 0, 0.12, 0), "bras_g": (0, 0, -40, 0.02, 0.10, 0)}), (1, GARDE))),
    "Brise": (0.8, cles((0, GARDE), (0.18, {"corps": (-26, 0, -14, 0, 0.18, 0), "bras_g": (-60, 0, 60), "bras_d": (-30, 0, -40), "tete": (-20,)}), (0.45, {"corps": (-14, 8, 0, 0, 0.12, 0), "bras_g": (-20, 0, 40), "bras_d": (0, 0, -30), "tete": (-8,)}), (1, SONNE))),
    "Brise_boucle": (1.5, tangue(SONNE)),
    "Porte": (0.7, avec(lambda t: {"bras_d": (-66, 0, 24, 0.02, 0, 0.06), "bras_g": (-66, 0, -24, -0.02, 0, 0.06)}, lambda t: {"jambe_d": (24 * onde(t),), "jambe_g": (-24 * onde(t),), "corps": (3, 2 * onde(t), 0, 0, 0, 0.03 * abs(onde(t)))})),
    "Releve": (1.0, cles((0, COUCHE), (0.45, {"racine": (-52, 0, 0, 0, 0.1, 0.22), "corps": (30,), "bras_d": (30,), "bras_g": (30,)}), (0.8, {"corps": (20,), "tete": (-10,), "bras_d": (10,)}), (1, {}))),
    "Touche": (0.4, cles((0, {}), (0.25, {"corps": (-18, 0, 10, 0, 0.08, 0), "tete": (-14,), "bras_d": (-10, 0, -14), "bras_g": (0, 0, 12)}), (1, {}))),
    "Mort": (1.0, cles((0, {}), (0.2, {"racine": (-16, 0, 0), "corps": (-14,), "bras_d": (-50, 0, -30), "bras_g": (-50, 0, 30)}), (0.62, COUCHE), (0.76, {**COUCHE, "racine": (-78, 0, 0, 0, 0.1, 0.36)}), (0.9, COUCHE), (1, COUCHE))),
}


def pion(p, camp): pion_gladiateur(p, noir=camp == 1)


# ------------------------------------------------------------------ la Tour en char
def trot(haut, angle, roue, vite=1):
    def image(t):
        r = {"roue_d": (roue * t,), "roue_g": (roue * t,), "caisse": (1.5 * onde(t, 2 * vite), 1.2 * onde(t, vite), 0, 0, 0, 0.02 * abs(onde(t, vite)))}
        for n, d in (("cheval_d", 0.0), ("cheval_g", 0.22)):
            q = (t * vite + d) % 1.0; r[n] = (angle * math.cos(2 * math.pi * q), 0, 0, 0, 0, haut * math.sin(math.pi * q) ** 2)
        return r
    return image

CASSE = {"cheval_d": (28, -10, 14, -0.10, 0.10, 0), "cheval_g": (24, 12, -16, 0.10, 0.06, 0), "tour": (24, 4, 0, 0, 0, 0), "caisse": (6, 0, 0)}
TOUR = {
    "Repos": (2.0, lambda t: {"cheval_d": (4 * onde(t), 0, 3 * onde(t, 1, 0.3), 0, 0, 0.03 * abs(onde(t))), "cheval_g": (4 * onde(t, 1, 0.4), 0, 3 * onde(t, 1, 0.6)), "tour": (0, 0, 5 * onde(t, 1, 0.1))}),
    "Marche": (0.6, trot(0.26, 10, 90)),
    "Vise": (1.0, avec(lambda t: {"racine": (0, 0, 0, 0, 0.22, 0), "tour": (10,), "caisse": (-3,)}, lambda t: {"cheval_d": (-13 + 11 * onde(t, 2), 0, 0, 0, 0, 0.05 * abs(onde(t, 2))), "cheval_g": (-13 + 11 * onde(t, 2, 0.5), 0, 0, 0, 0, 0.05 * abs(onde(t, 2, 0.5))), "tour": (2 * onde(t, 3),)})),
    "Charge": (0.4, avec(trot(0.42, 15, 135), lambda t: {"tour": (15,), "caisse": (3 * onde(t, 2),)})),
    "Choc": (0.5, cles((0, {"tour": (15,)}), (0.25, {"cheval_d": (40, -16, 20, -0.18, 0.40, 0.18), "cheval_g": (36, 16, -22, 0.18, 0.34, 0.12), "tour": (46, 0, 0, 0, -0.10, 0), "caisse": (16, 0, 0, 0, 0, 0.10)}), (0.6, {**CASSE, "tour": (6,)}), (1, CASSE))),
    "Choc_boucle": (1.6, avec(lambda t: CASSE, lambda t: {"tour": (5 * onde(t), 7 * onde(t, 1, 0.25), 0), "cheval_d": (5 * onde(t, 1, 0.1), 6 * onde(t), 0), "cheval_g": (5 * onde(t, 1, 0.5), 6 * onde(t, 1, 0.4), 0)})),
    "Touche": (0.4, cles((0, {}), (0.25, {"tour": (-14, 6, 0), "cheval_d": (-10,), "cheval_g": (-7,)}), (1, {}))),
    "Mort": (1.2, cles((0, {}), (0.3, {"tour": (-20, 14, 0, 0, 0, 0.10), "cheval_d": (-34, 0, 0, 0, 0, 0.12), "cheval_g": (-28, 0, 0, 0, 0, 0.10)}), (0.75, {"tour": (10, 84, 0, 0.75, 0, -0.30), "caisse": (0, 13, 0, 0, 0, -0.10), "cheval_d": (0, -84, 0, -0.2, 0, 0.36), "cheval_g": (0, 84, 0, 0.2, 0, 0.36), "roue_g": (0, 34, 0, 0.35, 0, -0.10)}), (1, {"tour": (10, 88, 0, 0.8, 0, -0.42), "caisse": (0, 14, 0, 0, 0, -0.12), "cheval_d": (0, -88, 0, -0.2, 0, 0.36), "cheval_g": (0, 88, 0, 0.2, 0, 0.36), "roue_g": (0, 60, 0, 0.55, 0, -0.30)}))),
}


# ------------------------------------------------------------------ l'Augure
def flotte(haut=0.07, penche=0.0):
    return lambda t: {"racine": (0, 0, 0, 0, 0, haut * onde(t)), "corps": (penche + 1.5 * onde(t, 1, 0.2), 1.5 * onde(t, 1, 0.4), 0), "bras_d": (3 * onde(t, 1, 0.3),), "bras_g": (4 * onde(t, 1, 0.1), 0, 3 * onde(t)), "tete": (0, 0, 4 * onde(t, 1, 0.6)),
                      **{"oiseau_%d" % k: (5 * onde(t, 2, 0.2 * k), 8 * onde(t, 1, 0.3 * k), 14 * onde(t, 1, 0.33 * k), 0.10 * onde(t, 1, 0.3 * k), 0, 0.16 * onde(t, 1, 0.37 * k)) for k in (1, 2, 3)}}

AUGURE = {
    "Repos": (3.0, flotte()), "Marche": (1.8, flotte(0.06, 11)),
    "Croix": (1.2, avec(flotte(0.03), cles((0, {}), (0.38, {"bras_d": (-52, 0, 0, 0, 0, 0.12), "corps": (-12, 0, 0, 0, 0, 0.14), "tete": (-14,)}), (0.52, {"bras_d": (-56, 0, 0, 0, 0, 0.14), "corps": (-14, 0, 0, 0, 0, 0.16), "tete": (-16,)}), (0.64, {"bras_d": (34, 0, 16, 0, -0.08, -0.05), "corps": (22,), "tete": (10,)}), (0.8, {"bras_d": (30, 0, 14, 0, -0.08, -0.05), "corps": (19,), "tete": (8,)}), (1, {})))),
    "Oiseaux": (1.0, avec(flotte(0.03), cles((0, {}), (0.45, {"bras_d": (-20, 0, -48), "bras_g": (-20, 0, 48), "tete": (-24,), "corps": (-8, 0, 0, 0, 0, 0.16), "oiseau_1": (0, 0, 0, 0.3, -0.2, 0.5), "oiseau_2": (0, 0, 0, 0.2, 0, 0.5), "oiseau_3": (0, 0, 0, -0.3, 0, 0.5)}), (0.75, {"bras_d": (-14, 0, -40), "bras_g": (-14, 0, 40), "tete": (-18,), "corps": (-6, 0, 0, 0, 0, 0.14)}), (1, {})))),
    "Releve_un_pion": (2.0, avec(lambda t: {"bras_d": (-28, 0, 14, 0, -0.16, 0.05), "bras_g": (-22, 0, 18), "corps": (8,), "tete": (8,)}, flotte(0.05), lambda t: {"bras_d": (2.5 * onde(t, 8),)})),
    "Touche": (0.4, cles((0, {}), (0.25, {"corps": (-16, 0, 8, 0, 0.08, 0), "tete": (-14,), "bras_d": (0, 0, -14), "bras_g": (0, 0, 14)}), (1, {}))),
    "Mort": (1.1, cles((0, {}), (0.25, {"corps": (-18,), "tete": (-20,), "bras_g": (-60,), "bras_d": (-30,), "oiseau_1": (0, 0, 40, 0.8, 0, 0.8), "oiseau_2": (0, 0, -40, 0.5, 0.5, 0.9), "oiseau_3": (0, 0, 40, -0.8, 0.2, 0.9)}), (0.8, {"racine": (0, 0, 0, 0, 0, -0.2), "corps": (84, 0, 0, 0, 0, 0.30), "tete": (-10,), "oiseau_1": (0, 0, 60, 2.6, 0, 2.6), "oiseau_2": (0, 0, -60, 1.6, 1.5, 3.0), "oiseau_3": (0, 0, 60, -2.6, 0.6, 2.8)}), (1, {"racine": (0, 0, 0, 0, 0, -0.2), "corps": (86, 0, 0, 0, 0, 0.30), "tete": (-10,), "oiseau_1": (0, 0, 60, 4, 0, 4), "oiseau_2": (0, 0, -60, 3, 2, 4.4), "oiseau_3": (0, 0, 60, -4, 0.8, 4.2)}))),
}


# ------------------------------------------------------------------ le Destrier
def pattes(avd, avg, ard, arg): return {"patte_avd": (avd,), "patte_avg": (avg,), "patte_ard": (ard,), "patte_arg": (arg,)}
def allure(angle, haut, corps, ensemble):
    def image(t):
        a, b = onde(t), onde(t, 1, 0.5 if not ensemble else 0.12)
        d = (a, b, onde(t, 1, 0.5), onde(t, 1, 0.62)) if ensemble else (a, b, b, a)
        return {**pattes(*(angle * x for x in d)), "corps": (corps * onde(t, 1, 0.25), 0, 0, 0, 0, haut * abs(onde(t))), "tete": (-corps * 0.8 * onde(t, 1, 0.25),), "queue": (-10 - 8 * onde(t),), "etendard": (-3 * onde(t, 1, 0.1),)}
    return image

ABATTU = {"corps": (6, 0, 0, 0, 0, -0.05), "tete": (34,), "queue": (14,), **pattes(-8, 6, 8, -6)}
DESTRIER = {
    "Repos": (2.4, lambda t: {"corps": (1 * onde(t), 0, 0, 0, 0, 0.015 * onde(t)), "tete": (5 * onde(t, 1, 0.2), 0, 5 * onde(t, 1, 0.5)), "queue": (0, 0, 14 * onde(t, 2)), "patte_avd": (-10 * max(0, onde(t, 1, 0.1)),), "etendard": (1.5 * onde(t), 2 * onde(t, 1, 0.3))}),
    "Marche": (0.75, allure(26, 0.07, 2, False)), "Galop": (0.5, allure(44, 0.20, 8, True)),
    "Ruade": (0.9, cles((0, {}), (0.3, {"corps": (-10, 0, 0, 0, 0, -0.08), "tete": (-12,), **pattes(-12, -12, -30, -30)}), (0.42, {"corps": (6, 0, 0, 0, 0, 0.02), "tete": (4,), **pattes(-8, -8, -50, -50)}), (0.54, {"corps": (32, 0, 0, 0, 0, 0.34), "tete": (24,), "queue": (-50,), "etendard": (-24,), **pattes(-32, -30, 74, 78)}), (0.7, {"corps": (26, 0, 0, 0, 0, 0.28), "tete": (20,), "queue": (-40,), **pattes(-26, -26, 40, 44)}), (1, {}))),
    "Cabre": (0.8, cles((0, {}), (0.4, {"corps": (-44, 0, 0, 0, 0.10, 0.46), "tete": (24,), "queue": (26,), "etendard": (30,), **pattes(-50, -30, 44, 44)}), (0.65, {"corps": (-46, 0, 0, 0, 0.10, 0.48), "tete": (12,), "queue": (26,), "etendard": (34,), **pattes(-26, -58, 46, 46)}), (1, {}))),
    "Saut": (0.9, cles((0, {}), (0.18, {"corps": (6, 0, 0, 0, 0, -0.20), "tete": (10,), **pattes(-20, -20, -24, -24)}), (0.4, {"corps": (-20,), "tete": (8,), **pattes(-64, -56, 48, 54)}), (0.75, {"corps": (14,), "tete": (-10,), **pattes(-40, -34, -20, -14)}), (0.9, {"corps": (8, 0, 0, 0, 0, -0.14), "tete": (14,), **pattes(-16, -12, -14, -10)}), (1, {}))),
    "Tombe": (0.6, cles((0, {}), (0.3, {"corps": (-30, 10, 0, 0, 0, 0.26), "tete": (20, 0, 20), **pattes(-40, -20, 30, 30)}), (1, ABATTU))),
    "Tombe_boucle": (1.6, tangue(ABATTU, ry=6, rz=5)),
    "Touche": (0.4, cles((0, {}), (0.25, {"corps": (-8, 0, 0, 0, 0.08, 0.05), "tete": (-16, 0, 14)}), (1, {}))),
    "Mort": (1.1, cles((0, {}), (0.3, {"corps": (-26, 8, 0, 0, 0, 0.24), "tete": (20,), **pattes(-50, -30, 26, 26)}), (0.75, {"racine": (0, 78, 0, -0.9, 0, 0.30), "tete": (-20,), **pattes(-20, -30, 20, 30), "etendard": (0, 12, 0)}), (1, {"racine": (0, 84, 0, -1.0, 0, 0.32), "tete": (-24,), **pattes(-16, -26, 16, 26), "etendard": (0, 14, 0)}))),
}


# ------------------------------------------------------------------ l'Impératrice
def plane(haut=0.09, penche=0.0):
    return lambda t: {"racine": (0, 0, 0, 0, 0, haut * onde(t)), "corps": (penche + onde(t, 1, 0.2), 1.2 * onde(t, 1, 0.4), 0), "bras_d": (0, 3 * onde(t, 1, 0.3), 0), "bras_g": (3 * onde(t, 1, 0.1),), "tete": (0, 0, 5 * onde(t, 1, 0.6)), "anneau": (0, 45 * t, 0)}
PLAT = {"pouce": (0, 90, 0)}
LASSE = {"corps": (12, 0, 0, 0, 0, -0.16), "tete": (32,), "bras_d": (52, 0, 20), "bras_g": (26, 0, -10), "pouce": (0, 90, 0)}
REINE = {
    "Repos": (3.0, avec(plane(), lambda t: PLAT)), "Marche": (2.0, avec(plane(0.07, 9), lambda t: PLAT)),
    "Lances": (1.0, avec(plane(0.02), cles((0, PLAT), (0.4, {**PLAT, "bras_g": (-34, 0, 0, 0, 0.10, 0.20), "corps": (-9, 0, -12, 0, 0, 0.14), "tete": (-8,)}), (0.55, {**PLAT, "bras_g": (52, 0, -14, 0, -0.18, 0.14), "corps": (14, 0, 12)}), (0.75, {**PLAT, "bras_g": (46, 0, -12, 0, -0.16, 0.14), "corps": (12, 0, 10)}), (1, PLAT)))),
    "Pouce_bas": (1.2, avec(plane(0.02), cles((0, PLAT), (0.32, {"bras_d": (0, 30, 22, 0, -0.06, 0.08), "pouce": (0, 150, 0), "tete": (-10,), "corps": (-5,)}), (0.52, {"bras_d": (0, 32, 22, 0, -0.06, 0.10), "pouce": (0, 172, 0), "tete": (-12,), "corps": (-6,)}), (0.66, {"bras_d": (10, -8, 22, 0, -0.10, -0.06), "pouce": (0, 0, 0), "tete": (12,), "corps": (8,)}), (0.88, {"bras_d": (10, -8, 22, 0, -0.10, -0.08), "pouce": (0, 0, 0), "tete": (12,), "corps": (8,)}), (1, PLAT)))),
    "Pouce_haut": (1.5, avec(plane(0.02), cles((0, PLAT), (0.35, {"bras_d": (0, 0, 20), "pouce": (0, 20, 0), "tete": (8,)}), (0.6, {"bras_d": (0, 34, 24, 0, -0.06, 0.12), "pouce": (0, 178, 0), "tete": (-14,), "corps": (-7,)}), (0.85, {"bras_d": (0, 34, 24, 0, -0.06, 0.12), "pouce": (0, 180, 0), "tete": (-14,), "corps": (-7,)}), (1, PLAT)))),
    "Epuisee": (0.5, cles((0, PLAT), (0.4, {**PLAT, "corps": (-10, 0, 0, 0, 0, 0.10), "tete": (-16,)}), (1, LASSE))),
    "Epuisee_boucle": (2.0, avec(lambda t: LASSE, lambda t: {"corps": (4 * onde(t),), "tete": (5 * onde(t, 1, 0.15),), "racine": (0, 0, 0, 0, 0, 0.04 * onde(t))})),
    "Touche": (0.4, cles((0, PLAT), (0.25, {**PLAT, "corps": (-12, 0, 8, 0, 0.08, 0), "tete": (-14,), "bras_d": (0, 14, 0), "bras_g": (0, 0, 14)}), (1, PLAT))),
    "Mort": (1.4, cles((0, PLAT), (0.25, {**PLAT, "corps": (-16, 0, 0, 0, 0, 0.30), "tete": (-24,), "bras_d": (0, 50, 0), "bras_g": (-40, 0, 20)}), (0.55, {**PLAT, "corps": (6, 26, 30, 0, 0, 0.20), "tete": (10,)}), (0.9, {**PLAT, "corps": (0, 88, 40, 0, 0, 0.90), "tete": (0, 6, 0)}), (1, {**PLAT, "corps": (0, 88, 40, 0, 0, 0.88), "tete": (0, 8, 0)}))),
}


# ------------------------------------------------------------------ César
A_PIED = -1.68
def court(t): return {"corps": (14, 6 * onde(t), 5 * onde(t), 0, 0, A_PIED + 0.20 * abs(onde(t))), "tete": (-10, 0, 16 * onde(t, 1, 0.2)), "bras_d": (-50 + 24 * onde(t, 2), 0, -30), "bras_g": (-50 - 24 * onde(t, 2), 0, 30)}
CESAR = {
    "Repos": (2.0, lambda t: {"corps": (0, 2.5 * onde(t), 4 * onde(t, 1, 0.2)), "tete": (0, 0, 14 * onde(t)), "bras_g": (8 * onde(t, 2), 0, 0), "bras_d": (4 * onde(t),), "litiere": (0, 0.6 * onde(t), 0)}),
    "Marche": (0.7, lambda t: {"corps": (3 * onde(t, 2), 4 * onde(t), 0, 0, 0, 0.03 * abs(onde(t))), "litiere": (0, 2 * onde(t), 0, 0, 0, 0.02 * abs(onde(t))), "tete": (0, -3 * onde(t), 12 * onde(t, 1, 0.3)), "bras_g": (-20 + 12 * onde(t, 2),), "bras_d": (6 * onde(t),)}),
    "Ordre": (1.0, cles((0, {}), (0.35, {"bras_g": (-60, 0, 10), "corps": (-8, 0, -8), "tete": (-10,)}), (0.5, {"bras_g": (-6, 0, -30, 0, -0.18, 0.05), "corps": (14, 0, 10), "tete": (6,)}), (0.8, {"bras_g": (-6, 0, -30, 0, -0.18, 0.05), "corps": (12, 0, 10), "tete": (6,)}), (1, {}))),
    "Chute": (0.8, cles((0, {}), (0.25, {"corps": (0, 10, 0, 0, 0, 0.30), "tete": (-20,), "bras_d": (-90, 0, -20), "bras_g": (-90, 0, 20), "litiere": (0, -14, 0, 0, 0, -0.40)}), (0.6, {"corps": (24, 0, 0, 0, -0.5, A_PIED - 0.08), "tete": (20,), "bras_d": (-40,), "bras_g": (-40,), "litiere": (4, -12, 0, 0, 0.3, -1.22)}), (0.75, {"corps": (4, 0, 0, 0, -0.5, A_PIED + 0.22), "tete": (0,), "bras_d": (-50,), "bras_g": (-50,), "litiere": (2, -9, 0, 0, 0.3, -1.16)}), (1, {"corps": (6, 0, 0, 0, 0, A_PIED), "bras_d": (-40,), "bras_g": (-40,), "litiere": (3, -11, 0, 0, 0.3, -1.22)}))),
    "Course": (0.44, court),
    "Peur": (0.5, lambda t: {"corps": (4, 2 * onde(t, 3), 0, 0, 0, A_PIED), "tete": (0, 0, 8 * onde(t)), "bras_d": (-70 + 4 * onde(t, 4), 0, 40), "bras_g": (-70 - 4 * onde(t, 4), 0, -40)}),
    "Touche": (0.4, cles((0, {}), (0.25, {"corps": (-14, 0, 8), "tete": (-16,), "bras_d": (-30,), "bras_g": (-40,)}), (1, {}))),
    "Touche_a_pied": (0.4, cles((0, {"corps": (4, 0, 0, 0, 0, A_PIED)}), (0.25, {"corps": (-16, 0, 10, 0, 0.1, A_PIED + 0.12), "tete": (-16,), "bras_d": (-60,), "bras_g": (-60,)}), (1, {"corps": (4, 0, 0, 0, 0, A_PIED)}))),
    "Mort": (1.5, cles((0, {"corps": (4, 0, 0, 0, 0, A_PIED)}), (0.2, {"corps": (-10, 0, 0, 0, 0, A_PIED + 0.10), "tete": (-20,), "bras_d": (-110, 0, -10), "bras_g": (-110, 0, 10)}), (0.42, {"corps": (0, 14, 60, 0, 0, A_PIED), "bras_d": (-60,), "bras_g": (-60,)}), (0.58, {"corps": (0, -10, 120, 0, 0, A_PIED), "bras_d": (-40,), "bras_g": (-40,)}), (0.85, {"corps": (0, 88, 200, 0, 0, A_PIED + 0.52), "bras_d": (-20,), "bras_g": (-20,)}), (0.92, {"corps": (0, 84, 205, 0, 0, A_PIED + 0.58), "bras_d": (-20,), "bras_g": (-20,)}), (1, {"corps": (0, 88, 206, 0, 0, A_PIED + 0.52), "bras_d": (-20,), "bras_g": (-20,)}))),
}


# ------------------------------------------------------------------ les petites choses
def corps_oiseau(p): p.tube([(0, 0.34, 0.0), (0, 0.0, 0), (0, -0.28, 0.05), (0, -0.44, 0.04)], [0.0, 0.10, 0.08, 0.0], "tissu", 6, 0.0); p.boule((0, -0.24, 0.05), 0.085, "blanc", 1)
def aile(s): return lambda p: p.ajouter([(0, -0.16, 0.0), (0, 0.14, -0.02), (s * 0.41, 0.02, 0.10), (s * 0.81, 0.22, 0.02), (s * 0.39, -0.20, 0.12)], [[0, 1, 2, 4], [4, 2, 3]], ["blanc", "magie2"])
def lance_de_lumiere(p):
    p.tube([(0, 0.85, 0), (0, -0.40, 0)], [0.045, 0.045], "magie", 6, 0.0); p.pointe((0, -0.36, 0), (0, -0.85, 0), 0.12, "magie2", 6); p.boule((0, -0.36, 0), 0.10, "magie", 1); p.pointe((0, 0.84, 0), (0, 1.0, 0), 0.05, "magie2", 5)


ENNEMIS = {
    "pion_gladiateur": lambda: marionnette("pion_gladiateur", pion, tranches((0, 3, "jambe_d"), (4, 7, "jambe_g"), (8, 26, "corps"), (27, 34, "bras_d"), (35, 36, "bras_g"), (37, 47, "tete"), (48, 51, "glaive"), (52, 99, "bouclier")),
        {"racine": (None, (0, 0, 0)), "corps": ("racine", (0, 0, 0.72)), "tete": ("corps", (0, 0, 1.46)), "bras_d": ("corps", (-0.34, 0, 1.33)), "bras_g": ("corps", (0.34, 0, 1.33)), "jambe_d": ("racine", (-0.15, 0, 0.70)), "jambe_g": ("racine", (0.15, 0, 0.70)), "glaive": ("bras_d", (-0.56, -0.38, 1.08)), "bouclier": ("bras_g", (0.60, -0.30, 1.04))},
        PION, DEUX_CAMPS, ("glaive", "bouclier"), (), 0.90),
    "tour_char": lambda: marionnette("tour_char", lambda p, c: tour_en_char(p, c == 1), tranches((0, 11, "roue_d"), (12, 23, "roue_g"), (24, 32, "caisse"), (33, 50, "tour"), (51, 61, "caisse"), (62, 84, "cheval_d"), (85, 85, "caisse"), (86, 108, "cheval_g"), (109, 999, "caisse")),
        {"racine": (None, (0, 0, 0)), "caisse": ("racine", (0, 0, 0.70)), "tour": ("caisse", (-0.12, 0, 0.84)), "roue_d": ("racine", (0, -1.02, 0.70)), "roue_g": ("racine", (0, 1.02, 0.70)), "cheval_d": ("racine", (2.62, -0.66, 0.18)), "cheval_g": ("racine", (2.62, 0.66, 0.04))},
        TOUR, DEUX_CAMPS, (), (), 0.82, -90),
    "augure": lambda: marionnette("augure", lambda p, c: fou_augure(p, False), tranches((0, 12, "corps"), (13, 20, "bras_d"), (21, 28, "bras_g"), (29, 32, "tete"), (33, 34, "bras_d"), (35, 37, "oiseau_1"), (38, 40, "oiseau_2"), (41, 99, "oiseau_3")),
        {"racine": (None, (0, 0, 0)), "corps": ("racine", (0, 0, 0.30)), "tete": ("corps", (0, 0, 1.84)), "bras_d": ("corps", (-0.30, 0, 1.55)), "bras_g": ("corps", (0.30, 0, 1.55)), "oiseau_1": ("racine", (1.35, -0.55, 2.45)), "oiseau_2": ("racine", (0.85, 0.55, 3.35)), "oiseau_3": ("racine", (-1.45, 0.35, 3.05))},
        AUGURE, ("",), (), OR, 0.95),
    "destrier": lambda: marionnette("destrier", lambda p, c: destrier(p, True), tranches((0, 2, "corps"), (3, 4, "patte_avd"), (5, 6, "patte_avg"), (7, 8, "patte_ard"), (9, 10, "patte_arg"), (11, 28, "tete"), (29, 29, "queue"), (30, 69, "corps"), (70, 99, "etendard")),
        {"racine": (None, (0, 0, 0)), "corps": ("racine", (-0.20, 0, 1.45)), "tete": ("corps", (0.60, 0, 1.62)), "queue": ("corps", (-1.25, 0, 1.75)), "patte_avd": ("corps", (0.62, -0.26, 1.42)), "patte_avg": ("corps", (0.60, 0.26, 1.42)), "patte_ard": ("corps", (-0.92, -0.26, 1.42)), "patte_arg": ("corps", (-0.96, 0.26, 1.42)), "etendard": ("corps", (-0.55, 0, 1.95))},
        DESTRIER, ("",), ("etendard",), (), 0.90, -90),
    "imperatrice": lambda: marionnette("imperatrice", lambda p, c: reine_imperatrice(p, True), tranches((0, 14, "corps"), (15, 35, "tete"), (36, 36, "bras_d"), (37, 42, "pouce"), (43, 51, "bras_g"), (52, 75, None), (76, 99, "anneau")),
        {"racine": (None, (0, 0, 0)), "corps": ("racine", (0, 0, 0.30)), "tete": ("corps", (0, 0, 2.56)), "bras_d": ("corps", (-0.34, 0, 2.42)), "pouce": ("bras_d", (-1.36, -0.48, 2.54)), "bras_g": ("corps", (0.34, 0, 2.42)), "anneau": ("corps", (0, 0.62, 2.35))},
        REINE, ("",), (), OR, 0.90),
    "cesar": lambda: marionnette("cesar", lambda p, c: roi_cesar(p, c == 1), tranches((0, 83, None), (84, 104, "litiere"), (105, 116, "corps"), (127, 128, "bras_d"), (136, 137, "bras_g"), (138, 138, "bras_d"), (117, 999, "tete")),
        {"racine": (None, (0, 0, 0)), "corps": ("racine", (0, -0.02, 1.70)), "tete": ("corps", (0, -0.02, 3.0)), "bras_d": ("corps", (-0.26, -0.02, 2.78)), "bras_g": ("corps", (0.26, -0.02, 2.78)), "litiere": ("racine", (0, 0, 1.46))},
        CESAR, DEUX_CAMPS, ("litiere",), (), 0.90),
    "petites_echiquier": lambda: petites_choses("petites_echiquier", {"oiseau": corps_oiseau, "aile_gauche": aile(1), "aile_droite": aile(-1), "lance_de_lumiere": lance_de_lumiere}, JEU / "modeles" / "effets", OR),
}

if __name__ == "__main__":
    ea.er.C.clear(); ea.er.C.update(ea.mn.C); ea.er.C.update(ea.NB)
    for nom in sys.argv[1:] or list(ENNEMIS): ENNEMIS[nom]()
