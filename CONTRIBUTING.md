# Katkıda Bulunma Rehberi (Contributing)

Kendi üniversitenin kampüs sınırını güncellemek, eksik bir yerleşkeyi eklemek veya okulunun minimalist vektör ikonunu sete kazandırmak için Pull Request (PR) açabilirsin!

## 1. Kampüs Koordinatı / Yarıçap Düzeltme
`data/universities.json` içindeki ilgili üniversitenin `campuses` dizisini güncelle:
```json
{
  "name": "Çayırova",
  "latitude": 40.8122,
  "longitude": 29.3608,
  "radiusMeters": 950
}
```
> Koordinatları Google Maps / OpenStreetMap üzerinden kampüsün geometrik merkezine göre doğrulamanı rica ederiz.

## 2. Yeni Üniversite SVG İkonu Ekleme
- Dosya adı: `icons/<universite_kisa_ad>_icon_white.svg`
- Boyut: `viewBox="0 0 512 512"` (kare oran, şeffaf arka plan, tek renk `#FFFFFF` dolgu)
- Minimalist, 16px–64px arasında net okunabilir silüet tasarım.
- `data/universities.json` içinde ilgili üniversitenin `"icon"` alanına `"icons/<dosya>.svg"` yolunu ekle.

Katkıların için teşekkürler! 🎧
