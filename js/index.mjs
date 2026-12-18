import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const dataset = JSON.parse(
  readFileSync(join(__dirname, '..', 'data', 'universities.json'), 'utf8'),
);

export const universities = dataset.universities;

const TR_MAP = {
  'İ': 'i', 'I': 'i', 'ı': 'i', 'Ş': 's', 'ş': 's', 'Ğ': 'g', 'ğ': 'g',
  'Ü': 'u', 'ü': 'u', 'Ö': 'o', 'ö': 'o', 'Ç': 'c', 'ç': 'c',
  'Â': 'a', 'â': 'a', 'Î': 'i', 'î': 'i', 'Û': 'u', 'û': 'u',
};

export function foldTr(input = '') {
  return [...String(input)]
    .map((ch) => TR_MAP[ch] ?? ch.toLowerCase())
    .join('')
    .replace(/\s+/g, ' ')
    .trim();
}

export function haversineMeters(lat1, lng1, lat2, lng2) {
  const R = 6371000;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLng = ((lng2 - lng1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

// ---- Kampüs sınırları (OpenStreetMap, ODbL) --------------------------------
// Izgara (~2 km hücre) → kutu (4 karşılaştırma) → dilim binary search → ışın testi.
// Sınırı olmayan kampüsler merkez + yarıçap ile, yine ızgaradan.
const CELL = 0.02;
const cellKey = (lat, lng) =>
  (Math.floor(lat / CELL) + 20000) * 100000 + (Math.floor(lng / CELL) + 20000);
function* cellsForBox(minLat, maxLat, minLng, maxLng) {
  for (let y = Math.floor(minLat / CELL); y <= Math.floor(maxLat / CELL); y++) {
    for (let x = Math.floor(minLng / CELL); x <= Math.floor(maxLng / CELL); x++) {
      yield (y + 20000) * 100000 + (x + 20000);
    }
  }
}

function buildShape(key, rings) {
  let minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
  const lats = [];
  const edges = [];
  for (const r of rings) {
    for (let i = 0; i < r.length; i++) {
      const a = r[i];
      const b = r[(i + 1) % r.length];
      minLat = Math.min(minLat, a[0]); maxLat = Math.max(maxLat, a[0]);
      minLng = Math.min(minLng, a[1]); maxLng = Math.max(maxLng, a[1]);
      lats.push(a[0]);
      if (a[0] !== b[0]) edges.push([a[0], a[1], b[0], b[1]]);
    }
  }
  lats.sort((x, y) => x - y);
  const cuts = lats.filter((y, i) => i === 0 || y !== lats[i - 1]);
  const slabs = [];
  for (let s = 0; s + 1 < cuts.length; s++) {
    const mid = (cuts[s] + cuts[s + 1]) / 2;
    slabs.push(edges.filter((e) => (e[0] > mid) !== (e[2] > mid)));
  }
  return { key, minLat, maxLat, minLng, maxLng, cuts, slabs };
}

function shapeContains(s, lat, lng) {
  if (lat < s.minLat || lat > s.maxLat || lng < s.minLng || lng > s.maxLng) return false;
  const c = s.cuts;
  let lo = 0;
  let hi = c.length - 1;
  if (lat < c[lo] || lat >= c[hi]) return false;
  while (hi - lo > 1) {
    const m = (lo + hi) >> 1;
    if (c[m] <= lat) lo = m; else hi = m;
  }
  let inside = false;
  for (const [y1, x1, y2, x2] of s.slabs[lo]) {
    if ((y1 > lat) !== (y2 > lat)) {
      const x = x1 + ((lat - y1) * (x2 - x1)) / (y2 - y1);
      if (x > lng) inside = !inside;
    }
  }
  return inside;
}

const campusByKey = new Map();
for (const u of universities) {
  u.campuses.forEach((cp, i) => campusByKey.set(`${u.id}#${i}`, [u, cp]));
}

const shapeGrid = new Map();
const shapeKeys = new Set();
try {
  const raw = JSON.parse(
    readFileSync(join(__dirname, '..', 'data', 'campus_boundaries.json'), 'utf8'),
  );
  for (const [key, rings] of Object.entries(raw.campuses ?? {})) {
    if (!campusByKey.has(key) || !rings.length) continue;
    const s = buildShape(key, rings);
    shapeKeys.add(key);
    for (const cell of cellsForBox(s.minLat, s.maxLat, s.minLng, s.maxLng)) {
      if (!shapeGrid.has(cell)) shapeGrid.set(cell, []);
      shapeGrid.get(cell).push(s);
    }
  }
} catch {
  // Sınır dosyası yoksa yalnızca merkez + yarıçap kullanılır.
}

const radiusGrid = new Map();
for (const [key, [u, cp]] of campusByKey) {
  if (shapeKeys.has(key)) continue;
  const dLat = cp.radiusMeters / 111320;
  const dLng = cp.radiusMeters / (111320 * Math.abs(Math.cos((cp.latitude * Math.PI) / 180)));
  for (const cell of cellsForBox(cp.latitude - dLat, cp.latitude + dLat, cp.longitude - dLng, cp.longitude + dLng)) {
    if (!radiusGrid.has(cell)) radiusGrid.set(cell, []);
    radiusGrid.get(cell).push([u, cp]);
  }
}

/** Bu kampüsün gerçek (çokgen) sınırı var mı? */
export function hasCampusBoundary(universityId, campusIndex) {
  return shapeKeys.has(`${universityId}#${campusIndex}`);
}

/**
 * Verilen koordinat Türkiye'deki 208 üniversitenin (260 kampüs) birinin içindeyse döner.
 * Önce gerçek kampüs sınırı (OpenStreetMap çokgeni), sınırı olmayan kampüslerde merkez +
 * yarıçap. Çevrimdışı, sıfır dış API; bütün kampüsler tek tek dolaşılmaz (ızgara dizini).
 */
export function detectTurkishCampus(latitude, longitude, { preferredUniversityId } = {}) {
  if (latitude < 35.4 || latitude > 42.6 || longitude < 25.4 || longitude > 45.2) {
    return null;
  }
  let preferredBest = null;
  let best = null;
  const consider = (u, cp, dist) => {
    const hit = {
      university: u,
      campus: cp,
      distanceMeters: Math.round(dist),
      placeLabel: u.campuses.length > 1 && cp.name ? `${u.name} - ${cp.name}` : u.name,
    };
    if (preferredUniversityId && u.id === preferredUniversityId) {
      if (!preferredBest || dist < preferredBest.distanceMeters) preferredBest = hit;
    }
    if (!best || dist < best.distanceMeters) best = hit;
  };
  const cell = cellKey(latitude, longitude);
  for (const s of shapeGrid.get(cell) ?? []) {
    if (!shapeContains(s, latitude, longitude)) continue;
    const [u, cp] = campusByKey.get(s.key);
    consider(u, cp, haversineMeters(latitude, longitude, cp.latitude, cp.longitude));
  }
  if (best) return preferredBest ?? best;
  for (const [u, cp] of radiusGrid.get(cell) ?? []) {
    const dist = haversineMeters(latitude, longitude, cp.latitude, cp.longitude);
    if (dist <= cp.radiusMeters) consider(u, cp, dist);
  }
  return preferredBest ?? best;
}

/**
 * 208 üniversite arasında Türkçe karakter duyarsız arama (ad, kısaltma, şehir, kampüs).
 */
export function searchTurkishUniversities(query) {
  const q = foldTr(query);
  if (!q) return universities;
  const exactShort = [];
  const prefix = [];
  const rest = [];
  for (const u of universities) {
    const n = foldTr(u.name);
    const s = foldTr(u.shortName);
    const c = foldTr(u.city);
    if (s && s === q) exactShort.push(u);
    else if (n.startsWith(q) || (s && s.startsWith(q))) prefix.push(u);
    else if (n.includes(q) || c.includes(q) || u.campuses.some((cp) => foldTr(cp.name).includes(q))) {
      rest.push(u);
    }
  }
  return [...exactShort, ...prefix, ...rest];
}
