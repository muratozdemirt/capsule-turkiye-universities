// v7.1.3: kampüs tespiti gerçek kampüs sınırıyla (İsmail'in önerisi).
//
// Capsule v7.1.3 — kampüs sınırları.
//
// Önceden her kampüs tek bir merkez + yarıçap (ör. 500 m) idi; kampüsler daire olmadığı
// için kenardaki öğrenci dışarıda, kampüs dışındaki kişi içeride sayılabiliyordu (Acıbadem).
// Artık OpenStreetMap'teki kampüs alanları (assets/data/campus_boundaries.json,
// © OpenStreetMap katkıcıları, ODbL; üretim: tool/kampus_sinirlari.py) kullanılır.
// Saf Dart: Flutter bağımlılığı yok.
//
// Algoritma (her konum sorgusunda):
//  1. Izgara: Türkiye ~2 km'lik hücrelere bölünür; konumun hücresinde kutusu olan kampüsler
//     tek bir sözlük okumasıyla gelir (bütün kampüsler tek tek dolaşılmaz). Hücre boşsa iş biter.
//  2. Kutu: adayın minLat/maxLat/minLng/maxLng kutusu 4 karşılaştırmayla kontrol edilir;
//     dışındaysa çokgene hiç girilmez.
//  3. Dilim + binary search: çokgenin köşe enlemleri önceden sıralanmış, aralarındaki her
//     yatay dilim için o dilimi kesen kenarlar ayrılmıştır. Konumun enlemi binary search ile
//     doğru dilime yerleştirilir (O(log n)); yalnız o dilimin birkaç kenarıyla ışın testi
//     yapılır (sağa doğru kesişme sayısı tekse içeride). 500 kenarlı bir kampüste 500 yerine
//     ~10 karşılaştırma.
//  4. Sınırı bulunamayan kampüsler eski merkez + yarıçap yöntemiyle, yine ızgaradan gelir.

import 'dart:convert';
import 'dart:math' as math;

import 'dart:typed_data';

/// Tek bir kampüs alanı (bir ya da daha çok halka; iç halkalar delik).
class CampusShape {
  CampusShape._({
    required this.key,
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
    required this.cutLats,
    required this.slabEdges,
    required this.rings,
  });

  /// `üniversite_id#kampüs_sırası`
  final String key;
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  /// Sıralı, tekrarsız köşe enlemleri (dilim sınırları).
  final Float64List cutLats;

  /// Dilim i (cutLats[i] .. cutLats[i+1]) için o dilimi kesen kenarlar:
  /// art arda (lat1, lng1, lat2, lng2).
  final List<Float64List> slabEdges;

  /// Haritada sınır çizimi için halkalar (lat, lng çiftleri).
  final List<List<(double, double)>> rings;

  factory CampusShape.fromRings(
    String key,
    List<List<(double, double)>> rings,
  ) {
    double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
    final List<double> lats = <double>[];
    final List<(double, double, double, double)> edges =
        <(double, double, double, double)>[];
    for (final List<(double, double)> r in rings) {
      for (int i = 0; i < r.length; i++) {
        final (double, double) a = r[i];
        final (double, double) b = r[(i + 1) % r.length];
        minLat = math.min(minLat, a.$1);
        maxLat = math.max(maxLat, a.$1);
        minLng = math.min(minLng, a.$2);
        maxLng = math.max(maxLng, a.$2);
        lats.add(a.$1);
        // Yatay kenar ışın testine katılmaz.
        if (a.$1 != b.$1) edges.add((a.$1, a.$2, b.$1, b.$2));
      }
    }
    lats.sort();
    final List<double> cuts = <double>[];
    for (final double y in lats) {
      if (cuts.isEmpty || cuts.last != y) cuts.add(y);
    }
    final List<Float64List> slabs = <Float64List>[];
    for (int s = 0; s + 1 < cuts.length; s++) {
      final double mid = (cuts[s] + cuts[s + 1]) / 2;
      final List<double> buf = <double>[];
      for (final (double, double, double, double) e in edges) {
        if ((e.$1 > mid) != (e.$3 > mid)) {
          buf
            ..add(e.$1)
            ..add(e.$2)
            ..add(e.$3)
            ..add(e.$4);
        }
      }
      slabs.add(Float64List.fromList(buf));
    }
    return CampusShape._(
      key: key,
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
      cutLats: Float64List.fromList(cuts),
      slabEdges: slabs,
      rings: rings,
    );
  }

  /// Kutu kontrolü: 4 karşılaştırma.
  bool boxContains(double lat, double lng) =>
      lat >= minLat && lat <= maxLat && lng >= minLng && lng <= maxLng;

  /// Nokta çokgenin içinde mi? Kutu → dilim (binary search) → ışın testi.
  bool contains(double lat, double lng) {
    if (!boxContains(lat, lng)) return false;
    final Float64List cuts = cutLats;
    // cuts[i] <= lat < cuts[i+1] olan i: binary search.
    int lo = 0;
    int hi = cuts.length - 1;
    if (lat < cuts[lo] || lat >= cuts[hi]) return false;
    while (hi - lo > 1) {
      final int m = (lo + hi) >> 1;
      if (cuts[m] <= lat) {
        lo = m;
      } else {
        hi = m;
      }
    }
    final Float64List e = slabEdges[lo];
    bool inside = false;
    for (int i = 0; i < e.length; i += 4) {
      final double y1 = e[i], x1 = e[i + 1], y2 = e[i + 2], x2 = e[i + 3];
      if ((y1 > lat) != (y2 > lat)) {
        final double x = x1 + (lat - y1) * (x2 - x1) / (y2 - y1);
        if (x > lng) inside = !inside;
      }
    }
    return inside;
  }
}

/// Izgara hücresi anahtarı (~2 km).
const double kCampusCellDeg = 0.02;
int campusCellKey(double lat, double lng) =>
    ((lat / kCampusCellDeg).floor() + 20000) * 100000 +
    ((lng / kCampusCellDeg).floor() + 20000);

/// Kutuyu kapsayan hücreler.
Iterable<int> campusCellsForBox(
  double minLat,
  double maxLat,
  double minLng,
  double maxLng,
) sync* {
  final int y0 = (minLat / kCampusCellDeg).floor();
  final int y1 = (maxLat / kCampusCellDeg).floor();
  final int x0 = (minLng / kCampusCellDeg).floor();
  final int x1 = (maxLng / kCampusCellDeg).floor();
  for (int y = y0; y <= y1; y++) {
    for (int x = x0; x <= x1; x++) {
      yield (y + 20000) * 100000 + (x + 20000);
    }
  }
}

/// Bir kez yüklenen kampüs sınırları dizini.
class CampusBoundaries {
  CampusBoundaries._();
  static final CampusBoundaries instance = CampusBoundaries._();

  final Map<String, CampusShape> _byKey = <String, CampusShape>{};
  final Map<int, List<CampusShape>> _grid = <int, List<CampusShape>>{};

  bool get isLoaded => _byKey.isNotEmpty;

  /// Bu kampüsün gerçek sınırı var mı?
  bool hasShape(String universityId, int campusIndex) =>
      _byKey.containsKey('$universityId#$campusIndex');

  CampusShape? shapeOf(String universityId, int campusIndex) =>
      _byKey['$universityId#$campusIndex'];

  Iterable<CampusShape> get shapes => _byKey.values;

  /// Konumun hücresindeki aday alanlar (çoğu yerde boş liste).
  List<CampusShape> candidatesAt(double lat, double lng) =>
      _grid[campusCellKey(lat, lng)] ?? const <CampusShape>[];

  /// `data/campus_boundaries.json` içeriğini yükler (dosyayı okumak uygulamaya kalır:
  /// Flutter'da `rootBundle.loadString`, saf Dart'ta `File(...).readAsStringSync()`).
  void loadFromJson(String raw) {
    final Object? data = jsonDecode(raw);
    if (data is! Map) return;
    final Object? campuses = data['campuses'];
    if (campuses is! Map) return;
    _byKey.clear();
    _grid.clear();
    campuses.forEach((Object? k, Object? v) {
      if (k is! String || v is! List) return;
      final List<List<(double, double)>> rings = <List<(double, double)>>[];
      for (final Object? r in v) {
        if (r is! List) continue;
        final List<(double, double)> ring = <(double, double)>[
          for (final Object? p in r)
            if (p is List && p.length >= 2)
              ((p[0] as num).toDouble(), (p[1] as num).toDouble()),
        ];
        if (ring.length >= 3) rings.add(ring);
      }
      if (rings.isEmpty) return;
      final CampusShape s = CampusShape.fromRings(k, rings);
      _byKey[k] = s;
      for (final int cell in campusCellsForBox(
        s.minLat,
        s.maxLat,
        s.minLng,
        s.maxLng,
      )) {
        (_grid[cell] ??= <CampusShape>[]).add(s);
      }
    });
  }
}
