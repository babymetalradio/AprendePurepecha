#!/usr/bin/env python3
"""Fusiona vocabulario-extraido.json + glosario-transcrito.json en contenido.json
y empaqueta los assets (audio MP3 + imágenes redimensionadas) en contenido.zip.

Reglas:
- El español del glosario manda sobre la glosa derivada de nombres de archivo.
- Solo se corrige el español; la ortografía en purépecha del vocabulario se respeta.
- Las frases de encabezado del glosario pasan a ser la "intro" de su lección.
- Las formas que solo están en el glosario se agregan a su lección (sin audio/imagen,
  salvo las frases de presentación p2, que se ligan a los personajes por nombre).
- Nada se inventa: lo que no se pudo resolver queda en null y se reporta.
"""
import json, os, re, shutil, zipfile
from pathlib import Path
from collections import Counter, defaultdict
from PIL import Image

SRC = Path('/home/hatch/workspace/purepecha-old')
OBB = SRC / 'obb' / 'res' / 'content'
OUT = Path('/home/hatch/workspace/aprende-purepecha')
STAGE = OUT / 'contenido-src'
AUDIO_DST = STAGE / 'audio'
IMG_DST = STAGE / 'imagenes'
MAX_IMG_W = 800

LECCIONES = [
    (1, 'Saludar'), (2, 'Familia'), (3, 'Cocina'), (4, 'Números'),
    (5, 'Animales'), (6, 'Comida'), (7, 'Partes del cuerpo'),
    (8, 'Vestimenta'), (9, 'Fiesta'), (10, 'Paisaje'),
]
LECCION_POR_NOMBRE = {n: i for i, n in LECCIONES}

# Correcciones explícitas de números grandes (glosario): el vocabulario los traía
# como ~101/~102/~103 por posición; el glosario dice 200/300/400.
CORRECCIONES_NUMEROS = {
    "t'émpini ekwatse": ('200', '200.mp3'),
    "t'émpini yúmu ekwatse": ('300', '300.mp3'),
    'ma irepeta': ('400', '400.mp3'),
}


def key1(s):
    """Clave de coincidencia estricta: minúsculas, sin puntuación de bordes, espacios simples."""
    s = (s or '').strip().lower()
    s = re.sub(r'^[\s¿¡"\'«»]+|[\s?!"\'.,;:»«]+$', '', s)
    s = re.sub(r'\s+', ' ', s)
    return s


def key2(s):
    """Clave suelta: sin apóstrofos y con ï->i (para variantes de archivo)."""
    s = key1(s).replace("'", '').replace('’', '').replace('ï', 'i')
    return s


def key3(s):
    """Clave sin espacios ni acentos ni puntuación: para variantes tipo "Ép' u" vs "Ép'u"."""
    import unicodedata
    s = unicodedata.normalize('NFD', key2(s))
    s = ''.join(c for c in s if not unicodedata.combining(c))
    s = re.sub(r'[^a-z0-9]', '', s)
    return s


def norm_es(s):
    """Español normalizado para comparar glosas (sin acentos ni puntuación)."""
    import unicodedata
    s = unicodedata.normalize('NFD', (s or '').strip().lower())
    s = ''.join(c for c in s if not unicodedata.combining(c))
    s = re.sub(r'[^a-z0-9]', '', s)
    return s


def levenshtein(a, b):
    if a == b:
        return 0
    if not a:
        return len(b)
    if not b:
        return len(a)
    prev = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        cur = [i]
        for j, cb in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (0 if ca == cb else 1)))
        prev = cur
    return prev[-1]


def canon_img(stem):
    """Base canónica de una imagen: sin @2x y sin sufijo _on/_off/_exam."""
    s = stem
    if s.endswith('@2x'):
        s = s[:-3]
    for suf in ('_on', '_off', '_exam'):
        if s.endswith(suf):
            s = s[:-len(suf)]
            break
    return s


# Audios de posesivos (sound/p5/, nombre p6): mapeo semántico por la glosa del
# glosario. Sin verificar el contenido del audio; se reporta como tal.
POSESIYO_AUDIO = {
    'juchiiti': 'p6_audio_posesivo_mi.mp3',
    "t'uchiiti": 'p6_audio_posesivo_tu.mp3',
    'imeeri': 'p6_audio_posesivo_de_el.mp3',
    'juchaari': 'p6_audio_posesivo_nuestro.mp3',
    "t'uchaari": 'p6_audio_posesivo_de_ustedes.mp3',
    'imeecheeri': 'p6_audio_posesivo_de_ellos.mp3',
}


def leccion_de_tema(tema):
    m = re.search(r'Lecci[oó]n\s+(\d+)', tema or '')
    return int(m.group(1)) if m else None


def main():
    vocab = json.load(open(SRC / 'vocabulario-extraido.json', encoding='utf-8-sig'))
    glos = json.load(open(SRC / 'glosario-transcrito.json', encoding='utf-8-sig'))
    palabras_vocab = vocab['vocabulario']

    def norm_nombre(s):
        import unicodedata
        return unicodedata.normalize('NFD', s).encode('ascii', 'ignore').decode().lower()
    personajes = {norm_nombre(p['nombre']): p for p in vocab.get('personajes_p2', [])}

    # --- índices de archivos reales ---
    audio_idx = {}   # nombre de archivo -> ruta
    for p in (OBB / 'sound').rglob('*.mp3'):
        audio_idx.setdefault(p.name, p)
    img_idx = defaultdict(list)  # base canónica -> [rutas]
    for p in (OBB / 'images').rglob('*'):
        if p.suffix.lower() in ('.png', '.jpg', '.jpeg'):
            img_idx[canon_img(p.stem)].append(p)

    def resolver_audio(nombre, escena=None):
        if not nombre:
            return None
        p = audio_idx.get(nombre)
        if p is None:
            return None
        # preferir carpeta de la escena
        if escena:
            for cand in (OBB / 'sound').rglob(nombre):
                if cand.parent.name == escena:
                    return cand
        return p

    def resolver_imagen(nombre, escena=None):
        if not nombre:
            return None
        base = nombre[:-4] if nombre.lower().endswith(('.png', '.jpg')) else nombre
        cands = img_idx.get(canon_img(base), [])
        if not cands:
            return None
        def rango(c):
            st = c.stem
            r = 3
            if st.endswith('@2x'):
                st = st[:-3]
            if st.endswith('_on'):
                r = 0
            elif st.endswith('_off'):
                r = 2
            elif st.endswith('_exam'):
                r = 3
            elif not any(st.endswith(x) for x in ('_on', '_off', '_exam')):
                r = 1
            return (0 if c.parent.name == escena else 1, r,
                    1 if '@2x' in c.name else 0)
        cands.sort(key=rango)
        return cands[0]

    # --- índice del glosario ---
    # entradas por (lección, key1) y (key1) global; headers aparte como intros
    glos_por_leccion_key1 = defaultdict(list)
    glos_global_key1 = defaultdict(list)
    glos_por_leccion_key2 = defaultdict(list)
    glos_global_key2 = defaultdict(list)
    glos_por_leccion_key3 = defaultdict(list)
    glos_global_key3 = defaultdict(list)
    glos_por_numero = {}  # español numérico -> entrada
    intros = defaultdict(list)  # lección -> [{purepecha, espanol}] (frases de encabezado)
    for e in glos:
        lec = leccion_de_tema(e.get('tema'))
        if 'frase de encabezado' in (e.get('nota') or ''):
            if lec:
                intros[lec].append({'purepecha': e['purepecha'], 'espanol': e['espanol']})
            continue
        k1, k2, k3 = key1(e['purepecha']), key2(e['purepecha']), key3(e['purepecha'])
        glos_por_leccion_key1[(lec, k1)].append(e)
        glos_global_key1[k1].append(e)
        glos_por_leccion_key2[(lec, k2)].append(e)
        glos_global_key2[k2].append(e)
        glos_por_leccion_key3[(lec, k3)].append(e)
        glos_global_key3[k3].append(e)
        if e['espanol'].strip().isdigit():
            glos_por_numero[e['espanol'].strip()] = e

    def buscar_glosa(purepecha, leccion_id, espanol_vocab):
        """Devuelve (espanol_glosario, nivel, [entradas usadas]) o (None, None, [])."""
        k1, k2, k3 = key1(purepecha), key2(purepecha), key3(purepecha)
        for nivel, tabla, clave in (
            ('misma-leccion exacta', glos_por_leccion_key1, (leccion_id, k1)),
            ('global exacta', glos_global_key1, k1),
            ('misma-leccion suelta', glos_por_leccion_key2, (leccion_id, k2)),
            ('global suelta', glos_global_key2, k2),
            ('misma-leccion sin-espacios', glos_por_leccion_key3, (leccion_id, k3)),
            ('global sin-espacios', glos_global_key3, k3),
        ):
            hits = tabla.get(clave)
            if hits:
                esps = []
                for h in hits:
                    if h['espanol'] not in esps:
                        esps.append(h['espanol'])
                return ' / '.join(esps), nivel, list(hits)
        # números: por valor numérico del español
        if leccion_id == 4 and espanol_vocab and espanol_vocab.strip().isdigit():
            h = glos_por_numero.get(espanol_vocab.strip())
            if h:
                return h['espanol'], 'número', [h]
        return None, None, []

    log = []
    stats = Counter()
    lecciones_out = {i: {'id': i, 'nombre': n, 'intros': intros.get(i, []),
                         'palabras': []} for i, n in LECCIONES}
    usados_glosario = set()  # id() de entradas de glosario ya aplicadas
    cambios = []

    # --- 1) vocabulario base + override del glosario ---
    # El vocabulario trae "T'uchaari  Imeecheeri" como una sola entrada (dos palabras
    # juntas); el glosario las lista por separado, así que se divide en dos.
    palabras_expandidas = []
    for e in palabras_vocab:
        if key1(e['purepecha']) == key1("T'uchaari  Imeecheeri"):
            for parte in ["T'uchaari", 'Imeecheeri']:
                palabras_expandidas.append(dict(e, purepecha=parte))
            stats['entrada_dividida'] += 1
        else:
            palabras_expandidas.append(e)

    for e in palabras_expandidas:
        lec_id = LECCION_POR_NOMBRE[e['leccion']]
        esp = e['espanol']
        # correcciones explícitas de números grandes
        ck = key1(e['purepecha'])
        if ck in CORRECCIONES_NUMEROS:
            esp_corr, audio_corr = CORRECCIONES_NUMEROS[ck]
            if esp != esp_corr:
                cambios.append(f"{e['purepecha']}: '{esp}' -> '{esp_corr}' (corrección glosario 200/300/400)")
            esp = esp_corr
            if not e.get('audio'):
                e = dict(e, audio=audio_corr)
            stats['correccion_numero'] += 1
            # marcar como usada la entrada del glosario con ese número
            for h in glos:
                if h['espanol'].strip() == esp_corr and 'frase de encabezado' not in (h.get('nota') or ''):
                    usados_glosario.add(id(h))
        else:
            glosa, nivel, hits = buscar_glosa(e['purepecha'], lec_id, esp)
            for h in hits:
                usados_glosario.add(id(h))
            if glosa and glosa != esp:
                cambios.append(f"{e['purepecha']}: '{esp}' -> '{glosa}' [{nivel}]")
                esp = glosa
                stats['override_glosario'] += 1
            elif glosa:
                stats['coincide_glosario'] += 1
            else:
                stats['sin_glosa_glosario'] += 1

        # posesivos: audio por mapeo semántico (mi/tu/de_el/nuestro/de_ustedes/de_ellos)
        if not e.get('audio') and ck in POSESIYO_AUDIO:
            e = dict(e, audio=POSESIYO_AUDIO[ck])
            stats['posesivo_audio_mapeado'] += 1

        # resolver audio e imagen
        audio_path = resolver_audio(e.get('audio'), e.get('escena'))
        img_path = resolver_imagen(e.get('imagen'), e.get('escena'))
        if e.get('audio') and not audio_path:
            log.append(f"AUDIO NO ENCONTRADO: {e['purepecha']} -> {e['audio']}")
            stats['audio_no_encontrado'] += 1
        if e.get('imagen') and not img_path:
            log.append(f"IMAGEN NO ENCONTRADA: {e['purepecha']} -> {e['imagen']}")
            stats['imagen_no_encontrada'] += 1
        if not e.get('audio'):
            stats['palabra_sin_audio'] += 1
        if not e.get('imagen'):
            stats['palabra_sin_imagen'] += 1

        lecciones_out[lec_id]['palabras'].append({
            'purepecha': e['purepecha'],
            'espanol': esp,
            'audio': ('audio/' + audio_path.parent.name + '/' + audio_path.name) if audio_path else None,
            'imagen': ('imagenes/' + img_path.parent.name + '/' + img_path.name) if img_path else None,
            '_audio_src': audio_path,
            '_img_src': img_path,
            '_origen': 'vocab',
        })

    # --- 2) formas solo del glosario (no headers, no usadas) ---
    solo_glosario = []
    for e in glos:
        if 'frase de encabezado' in (e.get('nota') or ''):
            continue
        if id(e) in usados_glosario:
            continue
        # ¿coincide con alguna palabra del vocabulario aunque no se haya marcado?
        # (dobles glosas: misma palabra ya incluida con glosa combinada;
        #  se compara sin espacios para cazar variantes tipo "Ép' u" / "Ép'u")
        ya = any(key3(w['purepecha']) == key3(e['purepecha'])
                 for lec in lecciones_out.values() for w in lec['palabras'])
        if ya:
            stats['glosario_duplicado_ya_incluido'] += 1
            continue
        solo_glosario.append(e)

    for e in solo_glosario:
        lec_id = leccion_de_tema(e.get('tema')) or 2
        audio_rel, img_rel, audio_path, img_path = None, None, None, None
        # presentaciones p2: ligar por nombre a los personajes (audio + imagen)
        nombre = None
        if e.get('fuente', '').startswith('ui_p2_img_glosario'):
            m = re.search(r'(Josefina|Francisco|Carolina|Ántonio|Antonio|Guadalupe|Juan|Matías|Sofía|Margarita|Andrés)',
                          e['purepecha'])
            if m:
                nombre = m.group(1)
        if nombre and norm_nombre(nombre) in personajes:
            pj = personajes[norm_nombre(nombre)]
            audio_path = resolver_audio(pj['audio'], 'p2')
            img_path = resolver_imagen(pj['imagen'], 'p2')
            stats['p2_ligado_por_nombre'] += 1
            if not audio_path:
                log.append(f"P2 AUDIO NO ENCONTRADO: {e['purepecha']} -> {pj['audio']}")
        lecciones_out[lec_id]['palabras'].append({
            'purepecha': e['purepecha'],
            'espanol': e['espanol'],
            'audio': ('audio/' + audio_path.parent.name + '/' + audio_path.name) if audio_path else None,
            'imagen': ('imagenes/' + img_path.parent.name + '/' + img_path.name) if img_path else None,
            '_audio_src': audio_path,
            '_img_src': img_path,
            '_origen': 'glosario',
        })
        stats['solo_glosario_agregado'] += 1

    # --- 2b) fusionar casi-duplicados dentro de cada lección ---
    # (variantes de ortografía del mismo par palabra<->español: "Wichu"/"Wíchu",
    #  "Sikuapu"/"Sïkwapu", "Kwími"/"Kwíni", "Ireta" x2, etc.)
    # Regla: claves idénticas siempre se fusionan; variantes (distancia <= 2 o
    # subcadena) solo se fusionan contra una entrada del vocabulario, para no
    # borrar formas verbales distintas que el glosario lista por separado
    # (p. ej. Arhikurhini vs Arhikwarhini).
    fusionados = []
    for lec_id, lec in lecciones_out.items():
        merged = []
        for w in lec['palabras']:
            k_w, e_w = key3(w['purepecha']), norm_es(w['espanol'])
            dup = None
            for m in merged:
                k_m, e_m = key3(m['purepecha']), norm_es(m['espanol'])
                if k_w == k_m:
                    dup = m
                    break
                if e_w == e_m and len(k_w) >= 4 and len(k_m) >= 4 and (
                        m.get('_origen') == 'vocab' or w.get('_origen') == 'vocab'):
                    if k_w in k_m or k_m in k_w or levenshtein(k_w, k_m) <= 2:
                        dup = m
                        break
            if dup:
                if norm_es(w['espanol']) != norm_es(dup['espanol']):
                    if w['espanol'] in dup['espanol'] or dup['espanol'] in w['espanol']:
                        dup['espanol'] = max(dup['espanol'], w['espanol'], key=len)
                    else:
                        dup['espanol'] = dup['espanol'] + ' / ' + w['espanol']
                if not dup['audio'] and w['audio']:
                    dup['audio'], dup['_audio_src'] = w['audio'], w['_audio_src']
                if not dup['imagen'] and w['imagen']:
                    dup['imagen'], dup['_img_src'] = w['imagen'], w['_img_src']
                fusionados.append(f"{w['purepecha']} -> {dup['purepecha']} (L{lec_id})")
                stats['fusionado_duplicado'] += 1
            else:
                merged.append(w)
        lec['palabras'] = merged

    # --- 3) armar contenido.json limpio + copiar assets ---
    if STAGE.exists():
        shutil.rmtree(STAGE)
    AUDIO_DST.mkdir(parents=True)
    IMG_DST.mkdir(parents=True)

    total_palabras = 0
    total_audios = set()
    total_imgs = set()
    redim = 0
    img_bytes_orig = 0
    img_bytes_new = 0
    contenido = {
        'app': 'Aprende Purépecha',
        'version': '1.0.0',
        'fuente': "Contenido de 'Vamos a aprender Purépecha' v1.0 (Manuvo / Laboratorio de Ciudadanía Digital). Solo para aprendizaje personal, no publicar.",
        'lecciones': [],
    }
    for i, _n in LECCIONES:
        lec = lecciones_out[i]
        pals = []
        for w in lec['palabras']:
            total_palabras += 1
            a, im = w.pop('_audio_src'), w.pop('_img_src')
            w.pop('_origen', None)
            if a:
                dest = AUDIO_DST / a.parent.name / a.name
                dest.parent.mkdir(parents=True, exist_ok=True)
                if not dest.exists():
                    shutil.copy2(a, dest)
                total_audios.add(str(dest.relative_to(AUDIO_DST)))
            if im:
                dest = IMG_DST / im.parent.name / im.name
                dest.parent.mkdir(parents=True, exist_ok=True)
                if not dest.exists():
                    img_bytes_orig += im.stat().st_size
                    with Image.open(im) as pic:
                        if pic.width > MAX_IMG_W:
                            ratio = MAX_IMG_W / pic.width
                            pic = pic.resize((MAX_IMG_W, int(pic.height * ratio)), Image.LANCZOS)
                            pic.save(dest, optimize=True)
                            redim += 1
                        else:
                            shutil.copy2(im, dest)
                    img_bytes_new += dest.stat().st_size
                total_imgs.add(str(dest.relative_to(IMG_DST)))
            pals.append(w)
        contenido['lecciones'].append({
            'id': lec['id'], 'nombre': lec['nombre'],
            'intros': lec['intros'], 'palabras': pals,
        })

    with open(STAGE / 'contenido.json', 'w', encoding='utf-8') as f:
        json.dump(contenido, f, ensure_ascii=False, indent=1)

    # --- 4) zip ---
    zip_path = OUT / 'contenido.zip'
    if zip_path.exists():
        zip_path.unlink()
    with zipfile.ZipFile(zip_path, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        z.write(STAGE / 'contenido.json', 'contenido.json')
        for p in sorted(AUDIO_DST.rglob('*')):
            if p.is_file():
                z.write(p, str(p.relative_to(STAGE)))
        for p in sorted(IMG_DST.rglob('*')):
            if p.is_file():
                z.write(p, str(p.relative_to(STAGE)))

    # stats finales (sobre el contenido ya fusionado, no solo el vocabulario)
    stats['palabra_sin_audio'] = sum(
        1 for lec in contenido['lecciones'] for w in lec['palabras'] if not w['audio'])
    stats['palabra_sin_imagen'] = sum(
        1 for lec in contenido['lecciones'] for w in lec['palabras'] if not w['imagen'])

    # --- reporte ---
    print('=== FUSIÓN COMPLETA ===')
    print(f'palabras totales: {total_palabras}')
    for i, _n in LECCIONES:
        lec = contenido['lecciones'][i - 1]
        n_a = sum(1 for w in lec['palabras'] if w['audio'])
        n_i = sum(1 for w in lec['palabras'] if w['imagen'])
        print(f"  L{i} {lec['nombre']}: {len(lec['palabras'])} palabras, {n_a} con audio, {n_i} con imagen")
    print(f'audios únicos copiados: {len(total_audios)}')
    print(f'imágenes únicas copiadas: {len(total_imgs)} (redimensionadas a max {MAX_IMG_W}px: {redim})')
    print(f'imágenes: {img_bytes_orig/1e6:.1f} MB -> {img_bytes_new/1e6:.1f} MB')
    print(f"zip: {zip_path} = {zip_path.stat().st_size/1e6:.2f} MB")
    print()
    print('--- stats ---')
    for k, v in sorted(stats.items()):
        print(f'  {k}: {v}')
    print()
    print(f'--- cambios de glosa del glosario ({len(cambios)}) ---')
    for c in cambios:
        print('  ' + c)
    print()
    print(f'--- problemas ({len(log)}) ---')
    for line in log:
        print('  ' + line)
    print()
    print(f'--- frases de encabezado conservadas como intros: '
          f'{sum(len(l["intros"]) for l in contenido["lecciones"])} ---')
    for lec in contenido['lecciones']:
        for it in lec['intros']:
            print(f"  L{lec['id']}: {it['purepecha']} -> {it['espanol']}")
    print()
    print('--- fusionados por casi-duplicado ---')
    for f in fusionados:
        print('  ' + f)
    print()
    print(f'--- solo-glosario agregados: {stats["solo_glosario_agregado"]} ---')
    for i, _n in LECCIONES:
        lec = contenido['lecciones'][i - 1]
        extras = [w for w in lec['palabras']
                  if w['purepecha'] not in {e2['purepecha'] for e2 in palabras_vocab}]
        if extras:
            print(f'  L{i} {lec["nombre"]} ({len(extras)}): ' +
                  ', '.join(w['purepecha'] for w in extras))
    print()
    print('--- palabras SIN audio ---')
    for lec in contenido['lecciones']:
        for w in lec['palabras']:
            if not w['audio']:
                print(f"  L{lec['id']} {w['purepecha']} -> {w['espanol']}")
    print()
    print('--- palabras SIN imagen ---')
    n_si = sum(1 for lec in contenido['lecciones'] for w in lec['palabras'] if not w['imagen'])
    print(f'  total sin imagen: {n_si} (la app mostrará solo texto en esas tarjetas)')
    print()
    print('--- audios del OBB sin usar en el paquete ---')
    usados_audio = set()
    for lec in contenido['lecciones']:
        for w in lec['palabras']:
            if w['audio']:
                usados_audio.add(w['audio'].rsplit('/', 1)[-1])
    sin_usar = sorted(set(audio_idx) - usados_audio)
    print(f'  {len(sin_usar)} archivos MP3 sin usar de {len(audio_idx)} en el OBB')
    for f in sin_usar:
        print('  ' + f)
    # guardar log
    with open(STAGE / 'MERGE_LOG.md', 'w', encoding='utf-8') as f:
        f.write('# Log de fusión de contenido\n\n')
        f.write(f'Palabras totales: {total_palabras}\n\n')
        f.write(f'Audios únicos: {len(total_audios)} | Imágenes únicas: {len(total_imgs)} '
                f'(redimensionadas: {redim}) | ZIP: {zip_path.stat().st_size/1e6:.2f} MB\n\n')
        f.write('## Stats\n\n')
        for k, v in sorted(stats.items()):
            f.write(f'- {k}: {v}\n')
        f.write('\n## Cambios de glosa\n\n')
        for c in cambios:
            f.write(f'- {c}\n')
        f.write('\n## Fusionados por casi-duplicado\n\n')
        for fu in fusionados:
            f.write(f'- {fu}\n')
        f.write('\n## Problemas\n\n')
        for line in log:
            f.write(f'- {line}\n')


if __name__ == '__main__':
    main()
