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

/**
 * Verilen koordinat Türkiye'deki 208 üniversitenin (260 kampüs) birinin içindeyse döner.
 * Çevrimdışı, <0.1 ms, sıfır dış API.
 */
export function detectTurkishCampus(latitude, longitude, { preferredUniversityId } = {}) {
  if (latitude < 35.4 || latitude > 42.6 || longitude < 25.4 || longitude > 45.2) {
    return null;
  }
  let preferredBest = null;
  let best = null;
  for (const u of universities) {
    for (const cp of u.campuses) {
      if (Math.abs(cp.latitude - latitude) > 0.03 || Math.abs(cp.longitude - longitude) > 0.035) {
        continue;
      }
      const dist = haversineMeters(latitude, longitude, cp.latitude, cp.longitude);
      if (dist <= cp.radiusMeters) {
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
      }
    }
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
