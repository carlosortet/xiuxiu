#!/usr/bin/env python3
"""Xiuxiu · frases en catalán → visemas → fotogramas clave sintéticos.

G2P aproximada para el catalán central (sin acentuación prosódica real).
Visemas (lo que se VE en los labios; muchos fonemas son indistinguibles):
  P  p b m            labios cerrados
  F  f v              labio inferior contra dientes
  T  t d n l s z r ç  dentales/alveolares (boca entreabierta)
  K  k g q c(a/o/u)   velares (boca entreabierta, lengua no visible)
  X  x ix tx j g(e/i) ny ll  postalveolares/palatales (labios proyectados)
  A  a                abierta
  E  e é è ə          media, estirada
  I  i í j(i)         cerrada, muy estirada
  O  o ò ó            media, redondeada
  U  u ú w            cerrada, redondeada
Uso: python3 visemes.py frases.txt distractores.txt salida_dir
"""
import json, sys, unicodedata, itertools

KEY = {  # (apertura, anchura) relativas, mismo espacio que las pruebas Swift
    'R': (0.00, 0.30),  # reposo
    'P': (0.00, 0.29), 'F': (0.04, 0.31), 'T': (0.10, 0.33), 'K': (0.15, 0.32),
    'X': (0.09, 0.25), 'A': (0.42, 0.34), 'E': (0.24, 0.37), 'I': (0.11, 0.40),
    'O': (0.28, 0.26), 'U': (0.14, 0.21),
}

def g2v(text):
    s = text.lower().replace('l·l', 'l').replace("'", ' ').replace('’', ' ')
    s = ''.join(c for c in s if c.isalpha() or c in 'àèéíïòóúüç ')
    out = []
    i = 0
    while i < len(s):
        c, n = s[i], s[i+1:i+2]
        two, three = s[i:i+2], s[i:i+3]
        if c == ' ': i += 1; continue
        if three in ('tge', 'tgi', 'tja', 'tjo', 'tju'): out.append('X'); i += 2; continue
        if two in ('ny', 'll', 'ix', 'tx', 'tj', 'tg'):
            out.append('X'); i += 2; continue
        if two in ('qu', 'gu') and s[i+2:i+3] in ('e', 'i', 'é', 'è', 'í'):
            out.append('K'); i += 2; continue
        if c == 'h': i += 1; continue
        if c in 'pbm': out.append('P')
        elif c in 'fv': out.append('F')
        elif c in 'tdnlrszç': out.append('T')
        elif c == 'c': out.append('T' if n in ('e', 'i', 'é', 'è', 'í') else 'K')
        elif c == 'g': out.append('X' if n in ('e', 'i', 'é', 'è', 'í') else 'K')
        elif c in 'kq': out.append('K')
        elif c in 'xj': out.append('X')
        elif c in 'aà': out.append('A')
        elif c in 'eéè': out.append('E')
        elif c in 'iíïy': out.append('I')
        elif c in 'oòó': out.append('O')
        elif c in 'uúü': out.append('U')
        i += 1
    return [k for k, _ in itertools.groupby(out)]  # fusiona visemas repetidos

def lev(a, b):
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        p, d[0] = d[0], i
        for j, y in enumerate(b, 1):
            p, d[j] = d[j], min(d[j] + 1, d[j-1] + 1, p + (x != y))
    return d[-1]

def load(path):
    rows = []
    for line in open(path, encoding='utf-8'):
        line = line.strip()
        if not line: continue
        cat, text = line.split('|', 1) if '|' in line else ('distractor', line)
        rows.append({'categoria': cat, 'text': text})
    return rows

def main(fr, di, outdir):
    phrases, distract = load(fr), load(di)
    for i, p in enumerate(phrases + distract):
        v = g2v(p['text'])
        p['visemes'] = ''.join(v)
        p['keys'] = [KEY['R']] + [KEY[x] for x in v] + [KEY['R']]
    for i, p in enumerate(phrases, 1): p['id'] = f'ca{i:03d}'
    for i, p in enumerate(distract, 1): p['id'] = f'dx{i:03d}'
    # Confusabilidad visual: distancia de edición normalizada entre cadenas de visemas
    pairs = []
    for a, b in itertools.combinations(phrases, 2):
        d = lev(a['visemes'], b['visemes']) / max(len(a['visemes']), len(b['visemes']))
        pairs.append((d, a['text'], b['text'], a['visemes'], b['visemes']))
    pairs.sort()
    for p in phrases:
        near = min((lev(p['visemes'], q['visemes']) / max(len(p['visemes']), len(q['visemes'])), q['text'])
                   for q in phrases if q is not p)
        p['vecina'] = {'text': near[1], 'dist': round(near[0], 3)}
    homo = {}
    for p in phrases: homo.setdefault(p['visemes'], []).append(p['text'])
    json.dump({'version': 1, 'idioma': 'ca', 'frases': phrases, 'distractores': distract,
               'visemas': KEY}, open(f'{outdir}/frases-ca.json', 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1)
    # Datos para el arnés Swift
    def sw(p): return '        ("%s", [%s]),' % (p['text'].replace('"', '\\"'), ', '.join('(%.2f, %.2f)' % k for k in p['keys']))
    with open(f'{outdir}/CatalanPhrases.swift', 'w', encoding='utf-8') as f:
        f.write('// Generado por data/scripts/visemes.py. No editar a mano.\n')
        f.write('enum CatalanPhrases {\n    static let common: [(String, [(Float, Float)])] = [\n')
        f.write('\n'.join(sw(p) for p in phrases))
        f.write('\n    ]\n    static let distractors: [(String, [(Float, Float)])] = [\n')
        f.write('\n'.join(sw(p) for p in distract))
        f.write('\n    ]\n}\n')
    lens = sorted(len(p['visemes']) for p in phrases)
    print('frases', len(phrases), 'distractores', len(distract))
    print('visemas por frase: min', lens[0], 'mediana', lens[len(lens)//2], 'max', lens[-1])
    print('homofemas visuales (misma cadena):', [v for v in homo.values() if len(v) > 1])
    print('pares más confundibles:')
    for d, a, b, va, vb in pairs[:15]: print(f'  {d:.2f}  {a} [{va}]  ~  {b} [{vb}]')
    print('distractor más parecido a una frase del catálogo:')
    for q in distract:
        d, t = min((lev(q['visemes'], p['visemes']) / max(len(q['visemes']), len(p['visemes'])), p['text']) for p in phrases)
        if d < 0.35: print(f'  {d:.2f}  {q["text"]} ~ {t}')

if __name__ == '__main__': main(*sys.argv[1:4])
