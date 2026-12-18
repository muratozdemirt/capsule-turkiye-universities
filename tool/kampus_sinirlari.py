"""Kampüs sınırlarını OpenStreetMap'ten (amenity=university) uygulamanın kampüs listesine eşler.

Kullanım:
  1) Overpass'tan Türkiye üniversite alanlarını indir (out geom):
     [out:json][timeout:300];area["ISO3166-1"="TR"][admin_level=2]->.a;
     (way["amenity"="university"](area.a);relation["amenity"="university"](area.a););out geom tags;
  2) python tool/kampus_sinirlari.py <overpass.json> data/campus_boundaries.json

Eşleştirme: kampüs merkezini içeren ya da 3 km içindeki, adı üniversite adıyla eşleşen alanlar.
Ad eşleşmesi yoksa yalnızca merkezi içeren ADSIZ alan alınır. Bulunamazsa kampüs eski
merkez + yarıçap yöntemiyle kalır. Çokgenler ~4 m toleransla sadeleştirilir.
Veri: © OpenStreetMap katkıcıları, ODbL.
"""
import json, math, re, sys

DART = 'dart/turkey_universities.dart'

def fold(s):
    s = s.replace('İ','i').replace('I','ı').lower()
    for a,b in (('ı','i'),('ğ','g'),('ü','u'),('ş','s'),('ö','o'),('ç','c'),('â','a'),('î','i'),('û','u')):
        s = s.replace(a,b)
    return re.sub(r'[^a-z0-9 ]',' ',s)

STOP = set('universitesi university universite yerleskesi kampusu kampus campus the of and ve'.split())
def tokens(s):
    return [t for t in fold(s).split() if len(t) > 2 and t not in STOP]

def parse_unis(path):
    src = open(path, encoding='utf-8').read()
    unis = []
    for m in re.finditer(r"TurkishUniversity\(\s*id:\s*'([^']+)',\s*name:\s*'([^']+)'(.*?)\n  \),", src, re.S):
        uid, name, body = m.group(1), m.group(2), m.group(3)
        camps = []
        for c in re.finditer(r"UniversityCampus\(\s*name:\s*'([^']*)',\s*latitude:\s*([-\d.]+),\s*longitude:\s*([-\d.]+),\s*radiusMeters:\s*([\d.]+)", body):
            camps.append((c.group(1), float(c.group(2)), float(c.group(3)), float(c.group(4))))
        unis.append((uid, name, camps))
    return unis

def meters(a, b):
    lat = math.radians((a[0]+b[0])/2)
    return math.hypot((a[0]-b[0])*111320, (a[1]-b[1])*111320*math.cos(lat))

def pip(pt, ring):
    y, x = pt; inside = False
    n = len(ring)
    for i in range(n):
        y1,x1 = ring[i]; y2,x2 = ring[(i+1)%n]
        if (y1 > y) != (y2 > y):
            xi = x1 + (y - y1) * (x2 - x1) / (y2 - y1)
            if xi > x: inside = not inside
    return inside

def stitch(ways):
    rings, segs = [], [list(w) for w in ways if len(w) >= 2]
    while segs:
        cur = segs.pop(0)
        changed = True
        while cur[0] != cur[-1] and changed:
            changed = False
            for i,s in enumerate(segs):
                if s[0] == cur[-1]: cur += s[1:]
                elif s[-1] == cur[-1]: cur += s[::-1][1:]
                elif s[-1] == cur[0]: cur = s[:-1] + cur
                elif s[0] == cur[0]: cur = s[::-1][:-1] + cur
                else: continue
                segs.pop(i); changed = True; break
        if len(cur) >= 4 and cur[0] == cur[-1]: rings.append(cur[:-1])
    return rings

def dp(pts, tol):
    if len(pts) < 3: return pts
    lat0 = math.radians(pts[0][0]); k = math.cos(lat0)
    P = [((p[1])*111320*k, p[0]*111320) for p in pts]
    keep = [False]*len(pts); keep[0] = keep[-1] = True
    stack = [(0, len(pts)-1)]
    while stack:
        a,b = stack.pop()
        ax,ay = P[a]; bx,by = P[b]; dx,dy = bx-ax, by-ay; L = math.hypot(dx,dy) or 1e-9
        best, bi = -1, -1
        for i in range(a+1, b):
            d = abs(dy*(P[i][0]-ax) - dx*(P[i][1]-ay)) / L
            if d > best: best, bi = d, i
        if best > tol:
            keep[bi] = True; stack += [(a,bi),(bi,b)]
    return [p for p,k2 in zip(pts,keep) if k2]

def simplify_ring(r):
    # Kapalı halkada uçlar aynı nokta olduğu için halka en uzak noktadan ikiye bölünür.
    far = max(range(len(r)), key=lambda i: meters(r[0], r[i]))
    out = dp(r[:far + 1], 4.0)[:-1] + dp(r[far:] + [r[0]], 4.0)[:-1]
    return [[round(p[0],5), round(p[1],5)] for p in out] if len(out) >= 3 else None

def main(src, dst):
    data = json.load(open(src, encoding='utf-8'))
    polys = []
    for el in data['elements']:
        tags = el.get('tags', {})
        nm = ' '.join(filter(None,[tags.get('name',''), tags.get('name:tr',''), tags.get('name:en',''), tags.get('operator',''), tags.get('short_name','')]))
        if el['type'] == 'way':
            g = [(p['lat'], p['lon']) for p in el.get('geometry', [])]
            groups = [[g[:-1]]] if len(g) >= 4 and g[0] == g[-1] else []
        else:
            # Çok kampüslü tek ilişki (ör. İTÜ: Ayazağa + Maçka + Tuzla ...): her dış halka
            # ayrı alan olur; iç halkalar (delikler) içinde bulundukları dış halkaya eklenir.
            outer = stitch([[(p['lat'],p['lon']) for p in m.get('geometry',[])] for m in el.get('members',[]) if m.get('type')=='way' and m.get('role') in ('outer','')])
            inner = stitch([[(p['lat'],p['lon']) for p in m.get('geometry',[])] for m in el.get('members',[]) if m.get('type')=='way' and m.get('role')=='inner'])
            groups = [[o] + [h for h in inner if pip(h[0], o)] for o in outer]
        for gi, rings in enumerate(groups):
            ys = [p[0] for p in rings[0]]; xs = [p[1] for p in rings[0]]
            area = (max(ys)-min(ys))*111320 * (max(xs)-min(xs))*111320*math.cos(math.radians(ys[0]))
            if area < 200 or area > 4e7: continue
            polys.append({'id': f"{el['type']}/{el['id']}#{gi}", 'name': nm, 'tok': set(tokens(nm)), 'rings': rings,
                          'c': (sum(ys)/len(ys), sum(xs)/len(xs))})
    unis = parse_unis(DART)
    # Her alan, adı en uzun eşleşen üniversiteye aittir ("İstanbul Teknik" alanı
    # "İstanbul Üniversitesi"ne verilmez).
    utoks = {uid: set(tokens(n)) for uid, n, _ in unis}
    for p in polys:
        best_uid, best_n = None, 0
        for uid, ut in utoks.items():
            if ut and ut <= p['tok'] and len(ut) > best_n:
                best_uid, best_n = uid, len(ut)
        p['owner'] = best_uid
    out, report, claimed = {}, [], {}
    for uid, uname, camps in unis:
        utok = set(tokens(uname))
        for ci,(cname, lat, lng, rad) in enumerate(camps):
            ctok = set(tokens(cname))
            center = (lat, lng)
            def contains(p): return any(pip(center, r) for r in p['rings'][:1]) or any(pip(center, r) for r in p['rings'])
            def name_score(p):
                if not utok: return 0
                hit = len(utok & p['tok']) / len(utok)
                return hit + (0.3 if ctok and ctok & p['tok'] else 0)
            cands = []
            for p in polys:
                d = meters(center, p['c'])
                if d > 3000: continue
                s = name_score(p); inn = contains(p)
                if p['owner'] == uid:
                    # Çok kampüslü üniversitede merkez alanın dışındaysa kampüs adı da tutmalı
                    # (Üsküdar "Çarşı" kampüsü "Güney Kampüsü" alanına bağlanmasın).
                    if not inn and len(camps) > 1 and not (ctok & p['tok']) and d > 400:
                        continue
                    cands.append((0 if inn else 1, -s, d, p))
                elif inn and not p['tok']: cands.append((2, 0, d, p))
            if not cands:
                report.append(f'YOK  {uid}#{ci} {uname} {cname}'); continue
            cands.sort(key=lambda t: (t[0], t[1], t[2]))
            best = cands[0][3]
            chosen = [best]
            # Aynı kampüsün parçaları: aynı adlı ve seçilene 1,2 km'den yakın diğer alanlar.
            # Çok kampüslü üniversitede parça birleştirilmez (komşu kampüs yutulmasın).
            for t in (cands[1:] if len(camps) == 1 else []):
                p = t[3]
                if t[0] <= 1 and t[3]['owner'] == uid and meters(p['c'], best['c']) < 1200: chosen.append(p)
            rings = []
            for p in chosen:
                for r in p['rings']:
                    s = simplify_ring(list(r))
                    if s: rings.append(s)
            if not rings:
                report.append(f'YOK  {uid}#{ci} {uname} {cname}'); continue
            moved = meters(center, best['c'])
            # Bir alan tek kampüse verilir: daha yakın kampüs alır, diğeri yedek yönteme düşer.
            prev = claimed.get(best['id'])
            if prev is not None and prev[1] <= moved:
                report.append(f'YOK  {uid}#{ci} {uname} {cname} (alan {prev[0]} kampusunde)'); continue
            if prev is not None:
                out.pop(prev[0], None)
            claimed[best['id']] = (f'{uid}#{ci}', moved)
            out[f'{uid}#{ci}'] = rings
            report.append(f"OK   {uid}#{ci} {uname} {cname} -> {best['id']} '{best['name'][:50]}' parca={len(chosen)} merkez_fark={moved:.0f}m {'(merkez disarida)' if cands[0][0] else ''}")
    json.dump({'source': '© OpenStreetMap katkıcıları (ODbL)', 'campuses': out}, open(dst,'w',encoding='utf-8'), ensure_ascii=False, separators=(',',':'))
    print('\n'.join(report))
    print(f'eslesen={len(out)} toplam={len(report)}')

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
