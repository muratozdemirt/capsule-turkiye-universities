# Capsule — Türkiye Üniversiteleri Geo & İkon Seti (`capsule-turkiye-universities`)

> **Built for Capsule — Musical Memories** 🎧  
> Yakında yayınlanacak konum tabanlı müzik anı uygulamamız **Capsule**'ün *"Kampüs Kapsülleri"* özelliği için derleyip doğruladığımız Türkiye üniversiteleri veri seti ve vektör ikon paketi — geliştirici ve öğrenci topluluğuna **MIT lisansı** ile açık kaynak!

---

## İçerik

| Bileşen | Kapsam |
| :--- | :--- |
| **`data/universities.json`** | **208** yükseköğretim kurumu (Devlet, Vakıf, Vakıf MYO), **260** çoklu kampüs koordinatı, geofence yarıçapı (metre), kısa ad ve resmi kurumsal marka rengi (`HEX`). |
| **`dart/turkey_universities.dart`** | Flutter & saf Dart projeleri için sıfır bağımlılıklı model, Türkçe karakter duyarsız arama ve `<0.1 ms` çevrimdışı Haversine `detectTurkishCampus(lat, lng)` fonksiyonu. |
| **`data/campus_boundaries.json`** | **175** kampüsün gerçek sınır çokgeni (OpenStreetMap `amenity=university`, ~4 m sadeleştirilmiş). Sınırı olmayan kampüsler merkez + yarıçapla çalışır. **Lisans: ODbL** (bkz. aşağı). |
| **`js/index.mjs`** | Node.js / ESM projeleri için sıfır bağımlılıklı `detectTurkishCampus` ve `searchTurkishUniversities` yardımcıları. |
| **`icons/`** | **14 pilot üniversite** için **56 şeffaf ikon dosyası**: Beyaz & Siyah × **SVG** ve **PNG** (`icons/white/svg`, `icons/white/png`, `icons/black/svg`, `icons/black/png`). |

---

## 14 Minimalist Kampüs İkonu (Beyaz & Siyah · SVG & PNG)

Her üniversite için 4 hazır varyant bulunur:
- `icons/white/svg/<kod>_icon_white.svg` · `icons/white/png/<kod>_icon_white.png` *(koyu tema için)*
- `icons/black/svg/<kod>_icon_black.svg` · `icons/black/png/<kod>_icon_black.png` *(aydınlık tema / baskı için)*

| Üniversite | Kısaltma | İkon Kodu |
| :--- | :--- | :--- |
| Ankara Üniversitesi | AÜ | `ankara` |
| İhsan Doğramacı Bilkent Üniversitesi | Bilkent | `bilkent` |
| Boğaziçi Üniversitesi | BOÜN | `boun` |
| Galatasaray Üniversitesi | GSÜ | `gsu` |
| Gebze Teknik Üniversitesi | GTÜ | `gtu` |
| Hacettepe Üniversitesi | HÜ | `hacettepe` |
| İstanbul Üniversitesi | İÜ | `iu` |
| İstinye Üniversitesi | İSÜ | `isu` |
| İstanbul Teknik Üniversitesi | İTÜ | `itu` |
| İzmir Yüksek Teknoloji Enstitüsü | İYTE | `iyte` |
| Koç Üniversitesi | KU | `koc` |
| Orta Doğu Teknik Üniversitesi | ODTÜ | `odtu` |
| Sabancı Üniversitesi | SÜ | `sabanci` |
| Yıldız Teknik Üniversitesi | YTÜ | `ytu` |

---

## Hızlı Kullanım

### JavaScript / Node.js (ESM)
```js
import { detectTurkishCampus, searchTurkishUniversities } from './js/index.mjs';

const hit = detectTurkishCampus(40.8122, 29.3608);
console.log(hit?.placeLabel, hit?.university.brandColorHex);
// → "Gebze Teknik Üniversitesi" "#003B73"

console.log(searchTurkishUniversities('itu').map((u) => u.name));
// → ["İstanbul Teknik Üniversitesi", ...]
```

### Dart / Flutter
```dart
import 'dart/turkey_universities.dart';

final CampusHit? hit = detectTurkishCampus(40.8122, 29.3608);
if (hit != null) {
  print('${hit.placeLabel} (${hit.distanceMeters.round()} m)');
}
```

### Python
```python
import json

with open("data/universities.json", encoding="utf-8") as f:
    data = json.load(f)

print(f"{data['universityCount']} üniversite, {data['campusCount']} kampüs")
```

---

## Kampüs Sınırları (v2)

`detectTurkishCampus` artık önce **gerçek kampüs sınırına** bakar; sınırı olmayan kampüslerde eski merkez + yarıçap kullanılır. Daire kampüsün biçimine uymadığı için kampüs dışındaki konumlar içeride sayılabiliyordu; çokgen bunu düzeltir.

Her sorguda:
1. **Izgara:** ~2 km'lik hücre; yalnızca o hücredeki kampüsler gelir (bütün kampüsler tek tek dolaşılmaz).
2. **Kutu:** `minLat/maxLat/minLng/maxLng` ile 4 karşılaştırma; dışındaysa çokgene girilmez.
3. **Dilim + binary search:** köşe enlemleri sıralı; konumun dilimi `O(log n)` bulunur, yalnız o dilimi kesen birkaç kenarla ışın testi yapılır.

İstanbul çevresinde 100 bin rastgele sorgu ~130 ms (sorgu başına ~1 µs).

```dart
import 'dart:io';
import 'dart/campus_boundaries.dart';
import 'dart/turkey_universities.dart';

// Flutter'da: rootBundle.loadString('.../campus_boundaries.json')
CampusBoundaries.instance.loadFromJson(
  File('data/campus_boundaries.json').readAsStringSync(),
);
final CampusHit? hit = detectTurkishCampus(40.9784, 29.1100);
```

JS sürümü (`js/index.mjs`) sınır dosyasını kendisi yükler. Sınırları yeniden üretmek için: `tool/kampus_sinirlari.py` (Overpass sorgusu dosyanın başında).

**Lisans notu:** `data/campus_boundaries.json` OpenStreetMap verisinden türetilmiştir: © OpenStreetMap katkıcıları, [ODbL 1.0](https://opendatacommons.org/licenses/odbl/). Bu dosya ODbL kapsamındadır; depodaki diğer dosyalar MIT.

## Katkıda Bulun!
Kendi üniversitenin kampüs koordinatını/yarıçapını güncellemek, yeni bir yerleşke eklemek ya da kendi okulunun minimalist vektör ikonunu sete kazandırmak için [CONTRIBUTING.md](CONTRIBUTING.md) rehberine göz atıp PR açabilirsin.

## Lisans
Bu veri seti ve kod **MIT Lisansı** altında sunulmaktadır. Kurumsal isimler ve sembolik esinlenmeler ilgili üniversitelerin kendi haklarına tabidir; ikonlar bu proje için özgün olarak çizilmiştir.
