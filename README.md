# Capsule — Türkiye Üniversiteleri Geo & İkon Seti (`capsule-turkiye-universities`)

> **Built for Capsule — Musical Memories** 🎧  
> Yakında yayınlanacak konum tabanlı müzik anı uygulamamız **Capsule**'ün *"Kampüs Kapsülleri"* özelliği için derleyip doğruladığımız Türkiye üniversiteleri veri seti ve vektör ikon paketi — geliştirici ve öğrenci topluluğuna **MIT lisansı** ile açık kaynak!

---

## İçerik

| Bileşen | Kapsam |
| :--- | :--- |
| **`data/universities.json`** | **208** yükseköğretim kurumu (Devlet, Vakıf, Vakıf MYO), **260** çoklu kampüs koordinatı, geofence yarıçapı (metre), kısa ad ve resmi kurumsal marka rengi (`HEX`). |
| **`dart/turkey_universities.dart`** | Flutter & saf Dart projeleri için sıfır bağımlılıklı model, Türkçe karakter duyarsız arama ve `<0.1 ms` çevrimdışı Haversine `detectTurkishCampus(lat, lng)` fonksiyonu. |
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

## Katkıda Bulun!
Kendi üniversitenin kampüs koordinatını/yarıçapını güncellemek, yeni bir yerleşke eklemek ya da kendi okulunun minimalist vektör ikonunu sete kazandırmak için [CONTRIBUTING.md](CONTRIBUTING.md) rehberine göz atıp PR açabilirsin.

## Lisans
Bu veri seti ve kod **MIT Lisansı** altında sunulmaktadır. Kurumsal isimler ve sembolik esinlenmeler ilgili üniversitelerin kendi haklarına tabidir; ikonlar bu proje için özgün olarak çizilmiştir.
