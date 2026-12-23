# Prépare les 3 polices de l'interface (style « Verre », étape 494) : une graisse fixe, seulement les
# caractères latins, des chiffres alignés, et au besoin un dessin agrandi (unitsPerEm plus petit).
#   preparer_polices.py <dossier des polices d'origine> <dossier de sortie> <titres> <texte>
#   ex. preparer_polices.py ~/polices interface/polices rempart piazzolla
# Changer l'écriture du jeu = relancer cette commande avec un autre nom (les fichiers gardent le
# même nom, donc rien d'autre ne change). Les polices d'origine viennent de Google Fonts (OFL).
import sys
from fontTools.pens.boundsPen import BoundsPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools import subset

ENTREE, SORTIE, TITRES, TEXTE = sys.argv[1:5]
UNICODES = list(range(0x20, 0x7F)) + list(range(0xA0, 0x180)) + [
    0x192, 0x2C6, 0x2DC, 0x2013, 0x2014, 0x2018, 0x2019, 0x201A, 0x201C, 0x201D, 0x201E,
    0x2020, 0x2021, 0x2022, 0x2026, 0x2030, 0x2039, 0x203A, 0x20AC, 0x2122, 0x2212,
    0x2190, 0x2191, 0x2192, 0x2193,
]


# Les écritures connues : fichier d'origine, réglages de la police variable (vide = police fixe),
# agrandissement (pour que le texte prenne la même place qu'avec les autres), chiffres à aligner.
ECRITURES_TITRES = {
    "rempart": ("Grenze.ttf", {"wght": 540}, 1.26, True),
    "chronique": ("Texturina.ttf", {"wght": 600, "opsz": 12}, 1.08, True),
    "calame": ("Calame.ttf", {}, 1.08, True),
    "legende": ("Marcellus.ttf", {}, 1.04, True),
    "cinzel": ("Cinzel.ttf", {"wght": 700}, 1.0, False),
}
# Pour le texte : le fichier, ses réglages, la graisse normale, la graisse des mots importants,
# l'agrandissement, les chiffres à aligner. « opsz » = la taille pour laquelle la lettre est dessinée
# (petite : des lettres plus larges et plus solides, faites pour être lues).
ECRITURES_TEXTE = {
    "piazzolla": ("Piazzolla.ttf", {"opsz": 14}, 560, 850, 1.06, True),
    "mulish": ("Mulish.ttf", {}, 600, 850, 1.0, True),
    "alegreya": ("Alegreya.ttf", {}, 500, 700, 1.16, True),
}
# La place d'une ligne de texte (au-dessus et au-dessous de la ligne d'écriture, pour une taille de
# 1) : la même pour toutes les écritures, sinon les cartes et les menus changeraient de hauteur.
LIGNE_TEXTE = (1.005, 0.25)
# L'espace entre deux mots d'un texte, au moins : plus serré, les mots se collent en petit.
ESPACE_TEXTE = 0.22


# Les flèches (le Blizzard de la Valseuse, l'aide des commandes) n'existent pas dans toutes les
# polices : on emprunte alors celles de Piazzolla, à la bonne échelle.
FLECHES = [0x2190, 0x2191, 0x2192, 0x2193]


def emprunter_les_fleches(police, agrandir):
    if "glyf" not in police or all(code in police.getBestCmap() for code in FLECHES):
        return
    autre = instancer.instantiateVariableFont(TTFont(ENTREE + "/Piazzolla.ttf"),
                                              {"wght": 560, "opsz": 14})
    echelle = 1.06 / agrandir * police["head"].unitsPerEm / autre["head"].unitsPerEm
    for code in FLECHES:
        nom, source = "fleche%x" % code, autre.getBestCmap()[code]
        dessin = autre["glyf"][source]
        dessin.coordinates.scale((echelle, echelle))
        dessin.coordinates.toInt()
        dessin.program = None
        dessin.removeHinting()
        dessin.recalcBounds(autre["glyf"])
        police.setGlyphOrder(police.getGlyphOrder() + [nom])
        police["glyf"].glyphs[nom] = dessin
        police["hmtx"][nom] = (round(autre["hmtx"][source][0] * echelle), dessin.xMin)
        for table in police["cmap"].tables:
            if table.isUnicode():
                table.cmap[code] = nom


# Une écriture de titres prévoit souvent beaucoup de place au-dessus et au-dessous des lettres : un
# titre sur deux lignes est alors trop espacé, et un texte trop bas dans son bouton. On garde juste
# la place d'un « É », et autant de place dessous qu'il faut pour que les majuscules soient au milieu.
def ligne_d_un_titre(police):
    noms = police.getBestCmap()
    glyphes = police.getGlyphSet()

    def limites(lettre):
        crayon = BoundsPen(glyphes)
        glyphes[noms[ord(lettre)]].draw(crayon)
        return crayon.bounds

    haut = limites("É")[3]
    return haut, max(haut - limites("H")[3], -limites("g")[1])


def regler_les_lignes(police, haut, bas):
    for table, montee, descente, ecart in (("hhea", "ascent", "descent", "lineGap"),
                                           ("OS/2", "sTypoAscender", "sTypoDescender", "sTypoLineGap")):
        setattr(police[table], montee, round(haut))
        setattr(police[table], descente, -round(bas))
        setattr(police[table], ecart, 0)
    police["OS/2"].usWinAscent = round(haut)
    police["OS/2"].usWinDescent = round(bas)


def preparer(source, axes, cible, famille, style, agrandir=1.0, chiffres_alignes=False,
             ligne=None):
    police = TTFont(source)
    if axes:
        police = instancer.instantiateVariableFont(police, axes)
    emprunter_les_fleches(police, agrandir)
    if chiffres_alignes and "GSUB" in police:
        # Les chiffres « alignés » (lnum) remplacent les chiffres « elzéviriens » par défaut.
        gsub = police["GSUB"].table
        cmap = police.getBestCmap()
        for rec in gsub.FeatureList.FeatureRecord:
            if rec.FeatureTag != "lnum":
                continue
            for index in rec.Feature.LookupListIndex:
                for table in gsub.LookupList.Lookup[index].SubTable:
                    t = table.ExtSubTable if hasattr(table, "ExtSubTable") else table
                    mapping = getattr(t, "mapping", None)
                    if not mapping:
                        continue
                    for table_cmap in police["cmap"].tables:
                        for code in range(0x30, 0x3A):
                            glyphe = table_cmap.cmap.get(code)
                            if glyphe in mapping:
                                table_cmap.cmap[code] = mapping[glyphe]
    if ligne:
        unite = police["head"].unitsPerEm / agrandir
        regler_les_lignes(police, ligne[0] * unite, ligne[1] * unite)
        for code in (0x20, 0xA0):
            espace = police.getBestCmap()[code]
            place, marge = police["hmtx"][espace]
            police["hmtx"][espace] = (max(place, round(ESPACE_TEXTE * unite)), marge)
    else:
        regler_les_lignes(police, *ligne_d_un_titre(police))
    options = subset.Options()
    options.layout_features = ["kern", "liga", "mark", "mkmk", "ccmp", "locl"]
    options.hinting = False
    options.name_IDs = ["*"]
    options.notdef_outline = True
    sous = subset.Subsetter(options)
    sous.populate(unicodes=UNICODES)
    sous.subset(police)
    if agrandir != 1.0:
        # Même dessin, mais une « unité » plus grande : le texte s'affiche plus gros.
        police["head"].unitsPerEm = round(police["head"].unitsPerEm / agrandir)
    # Nouveau nom (police modifiée : licence OFL).
    noms = police["name"]
    for ident in (16, 17, 21, 22, 25):
        noms.removeNames(nameID=ident)
    complet = famille + " " + style
    for ident, valeur in ((1, famille), (2, style), (3, complet), (4, complet),
                          (6, complet.replace(" ", "-"))):
        noms.setName(valeur, ident, 3, 1, 0x409)
        noms.setName(valeur, ident, 1, 0, 0)
    police.save(cible)
    print(cible, police["head"].unitsPerEm)


fichier, axes, taille, alignes = ECRITURES_TITRES[TITRES]
preparer(ENTREE + "/" + fichier, axes, SORTIE + "/titres.ttf", "Hyper Titres", "Bold", taille,
         alignes)
fichier, axes, normal, gras, taille, alignes = ECRITURES_TEXTE[TEXTE]
preparer(ENTREE + "/" + fichier, {**axes, "wght": normal}, SORTIE + "/texte.ttf", "Hyper Texte",
         "Regular", taille, alignes, LIGNE_TEXTE)
preparer(ENTREE + "/" + fichier, {**axes, "wght": gras}, SORTIE + "/texte_gras.ttf", "Hyper Texte",
         "Bold", taille, alignes, LIGNE_TEXTE)
