"""Ajoute une mise à jour ou une fiche du Lexique, sans ouvrir ces gros fichiers.
  ajouter.py maj "ligne 1" "ligne 2" ...              une NOUVELLE mise à jour (numéro suivant, date du jour)
  ajouter.py maj+ "ligne" ...                          des lignes en plus dans la DERNIÈRE mise à jour
  ajouter.py lexique "Catégorie" "Titre" "🛡" "texte" [après quel titre]
  ajouter.py lexique= "Titre" "nouveau texte"          change le texte d'une fiche
  ajouter.py lexique? "mot"                            cherche dans le Lexique
La date : celle de la personne (option --date 31/12/2026 si elle diffère de celle de la machine)."""
import datetime, pathlib, re, sys
R = pathlib.Path(__file__).resolve().parents[2]
MAJ, LEX = R / 'donnees/mises_a_jour.tres', R / 'donnees/lexique.tres'
mots = sys.argv[1:]
date = datetime.date.today().strftime('%d/%m/%Y')
if '--date' in mots:
    i = mots.index('--date'); date = mots[i + 1]; del mots[i:i + 2]
if not mots: sys.exit(__doc__)
quoi, reste = mots[0], mots[1:]
sur = lambda s: s.replace('\\', '\\\\').replace('"', '\\"')
if quoi in ('maj', 'maj+'):
    t = MAJ.read_text(encoding='utf8'); n = max(map(int, re.findall(r'id="Resource_maj_(\d+)"', t)))
    lignes = '\n'.join('• ' + sur(x.lstrip('• ')) for x in reste)
    fin = t.index('\n[resource]')
    if quoi == 'maj':
        n += 1
        bloc = (f'\n[sub_resource type="Resource" id="Resource_maj_{n}"]\nscript = ExtResource("2_mise_a_jour")\n'
            f'numero = {n}\ndate = "{date}"\nresume = "{lignes}"\n')
        t = t[:fin] + bloc + t[fin:]
        avant = f'SubResource("Resource_maj_{n - 1}")])'
        assert t.count(avant) == 1
        t = t.replace(avant, avant[:-2] + f', SubResource("Resource_maj_{n}")])')
    else:
        assert t[:fin].rstrip().endswith('"')
        t = t[:fin].rstrip()[:-1] + '\n' + lignes + '"\n' + t[fin:]
    MAJ.write_text(t, encoding='utf8'); print('mise à jour', n, ':', len(reste), 'ligne(s)')
elif quoi.startswith('lexique'):
    t = LEX.read_text(encoding='utf8')
    fiches = {m[1]: m for m in re.finditer(
        r'\[sub_resource type="Resource" id="(Entree_\d+)"\]\nscript = [^\n]+\ncategorie = "([^"]*)"\n'
        r'titre = "((?:[^"\\]|\\.)*)"\n(?:icone = "([^"]*)"\n)?texte = "((?:[^"\\]|\\.)*)"\n', t)}
    par_titre = {m[3]: m for m in fiches.values()}
    if quoi == 'lexique?':
        for i, m in fiches.items():
            if reste[0].lower() in (m[3] + m[5]).lower(): print(i, '|', m[2], '|', m[3], '|', m[5], '\n')
    elif quoi == 'lexique=':
        m = par_titre[reste[0]]
        LEX.write_text(t[:m.start(5)] + sur(reste[1]) + t[m.end(5):], encoding='utf8'); print('changée :', m[1])
    else:
        cat, titre, icone, texte = reste[:4]
        assert titre not in par_titre, 'cette fiche existe déjà (lexique=)'
        assert cat in {m[2] for m in fiches.values()}, 'catégories : ' + ', '.join(sorted({m[2] for m in fiches.values()}))
        n = max(int(i[7:]) for i in fiches) + 1
        fin = t.index('\n[resource]')
        t = t[:fin] + (f'\n[sub_resource type="Resource" id="Entree_{n}"]\nscript = ExtResource("2_entree")\ncategorie = "{cat}"\n'
            f'titre = "{sur(titre)}"\nicone = "{icone}"\ntexte = "{sur(texte)}"\n') + t[fin:]
        liste = t.index('\nentrees = '); ligne = t[liste:t.index('\n', liste + 1)]
        # À côté de la fiche nommée, sinon après la dernière de sa catégorie.
        voisine = par_titre[reste[4]][1] if len(reste) > 4 else [i for i in re.findall(r'Entree_\d+', ligne) if fiches[i][2] == cat][-1]
        a = f'SubResource("{voisine}")'
        assert ligne.count(a) == 1
        LEX.write_text(t.replace(ligne, ligne.replace(a, a + f', SubResource("Entree_{n}")')), encoding='utf8')
        print('ajoutée : Entree_%d, après %s' % (n, fiches[voisine][3]))
else:
    sys.exit(__doc__)
