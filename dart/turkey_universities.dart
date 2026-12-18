// Capsule v6.0 — Kampüs Kapsülleri: Türkiye'deki 208 yükseköğretim kurumu,
// çoklu kampüs geofence koordinatları ve kurumsal kimlik renk paletleri.
// 13 pilot üniversite teması + Gebze Teknik Üniversitesi (GTÜ) özel entegrasyonu.
import 'dart:math' as math;

import 'campus_boundaries.dart';

// Pure Dart — zero Flutter dependency required.

enum UniversityType { devlet, vakif, vakifMyo }

class UniversityCampus {
  const UniversityCampus({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  /// Tek kampüslü üniversitelerde boş; çok kampüslülerde örn. 'Ayazağa', 'Taşkışla', 'Davutpaşa'.
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;
}

class TurkishUniversity {
  const TurkishUniversity({
    required this.id,
    required this.name,
    required this.city,
    required this.type,
    required this.brandColorHex,
    required this.campuses,
    this.shortName = '',
    this.pilotThemeKey,
  });

  final String id;
  final String name;
  final String shortName;
  final String city;
  final UniversityType type;
  final String brandColorHex;
  final String? pilotThemeKey;
  final List<UniversityCampus> campuses;

  bool get isMultiCampus => campuses.length > 1;

  /// ARGB integer value for Flutter Color(brandColorValue) or custom renderers.
  int get brandColorValue {
    final String s = brandColorHex.replaceFirst('#', '');
    return int.tryParse('FF$s', radix: 16) ?? 0xFFDC17FF;
  }

  /// v6.3: 13 pilot üniversite için özgün şeffaf SVG ikon yolu.
  String? get iconAsset => universityIconAssetForId(id);
}

const Map<String, String> kPilotUniversityIconAssets = <String, String>{
  'ankara': 'icons/white/svg/ankara_icon_white.svg',
  'bilkent': 'icons/white/svg/bilkent_icon_white.svg',
  'boun': 'icons/white/svg/boun_icon_white.svg',
  'gsu': 'icons/white/svg/gsu_icon_white.svg',
  'gtu': 'icons/white/svg/gtu_icon_white.svg',
  'hacettepe': 'icons/white/svg/hacettepe_icon_white.svg',
  'istanbul': 'icons/white/svg/iu_icon_white.svg',
  'istinye_universitesi': 'icons/white/svg/isu_icon_white.svg',
  'itu': 'icons/white/svg/itu_icon_white.svg',
  'iyte': 'icons/white/svg/iyte_icon_white.svg',
  'koc': 'icons/white/svg/koc_icon_white.svg',
  'odtu': 'icons/white/svg/odtu_icon_white.svg',
  'sabanci': 'icons/white/svg/sabanci_icon_white.svg',
  'ytu': 'icons/white/svg/ytu_icon_white.svg',
};

String? universityIconAssetForId(String? id) =>
    id == null ? null : kPilotUniversityIconAssets[id];

String? universityIconAssetForThemeKey(String themeKey) => switch (themeKey) {
  'uni_ankara' => kPilotUniversityIconAssets['ankara'],
  'uni_bilkent' => kPilotUniversityIconAssets['bilkent'],
  'uni_boun' => kPilotUniversityIconAssets['boun'],
  'uni_gsu' => kPilotUniversityIconAssets['gsu'],
  'uni_gtu' => kPilotUniversityIconAssets['gtu'],
  'uni_hacettepe' => kPilotUniversityIconAssets['hacettepe'],
  'uni_istanbul' => kPilotUniversityIconAssets['istanbul'],
  'uni_isu' => kPilotUniversityIconAssets['istinye_universitesi'],
  'uni_itu' => kPilotUniversityIconAssets['itu'],
  'uni_iyte' => kPilotUniversityIconAssets['iyte'],
  'uni_koc' => kPilotUniversityIconAssets['koc'],
  'uni_odtu' => kPilotUniversityIconAssets['odtu'],
  'uni_sabanci' => kPilotUniversityIconAssets['sabanci'],
  'uni_ytu' => kPilotUniversityIconAssets['ytu'],
  _ => null,
};

class CampusHit {
  const CampusHit({
    required this.university,
    required this.campus,
    required this.distanceMeters,
  });

  final TurkishUniversity university;
  final UniversityCampus campus;
  final double distanceMeters;

  /// Kapsül yer adı:
  ///  * Tek kampüs → 'Gebze Teknik Üniversitesi', 'Selçuk Üniversitesi', 'İzmir Yüksek Teknoloji Enstitüsü'
  ///  * Çok kampüs → 'İstanbul Teknik Üniversitesi - Ayazağa', 'Yıldız Teknik Üniversitesi - Davutpaşa'
  String get placeLabel => (university.isMultiCampus && campus.name.isNotEmpty)
      ? '${university.name} - ${campus.name}'
      : university.name;

  /// Harita üzerindeki neon-glassmorphic canlı kampüs göstergesi metni.
  String liveBannerText({required bool isTr}) {
    final bool hasSub = university.isMultiCampus && campus.name.isNotEmpty;
    if (isTr) {
      return hasSub
          ? 'Şu an ${university.name} ${campus.name} kampüsünün içindesiniz'
          : 'Şu an ${university.name} kampüsünün içindesiniz';
    }
    return hasSub
        ? 'You are inside ${university.name} (${campus.name} campus)'
        : 'You are inside ${university.name} campus';
  }
}

const int kTurkishUniversityCount = 208;

/// GTÜ (Gebze Teknik Üniversitesi) özel kampüs vurguları (Çayırova Yerleşkesi).
const List<String> kGtuCampusLandmarks = <String>[
  'Çayırova Yerleşkesi',
  'Kelebek Göleti',
  'Tarihi Çayırova Köşkü',
  'Kongre ve Kültür Merkezi',
  'Marmaray Fatih Kapısı',
];

const List<TurkishUniversity> kTurkishUniversities = <TurkishUniversity>[
  TurkishUniversity(
    id: 'abdullah_gul_universitesi',
    name: 'Abdullah Gül Üniversitesi',
    shortName: 'AGÜ',
    city: 'Kayseri',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.7376,
        longitude: 35.4754,
        radiusMeters: 700,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'acibadem_universitesi',
    name: 'Acıbadem Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#00529B',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.97833,
        longitude: 29.11028,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'adana_alparslan_turkes_bilim_ve_teknoloji_universitesi',
    name: 'Adana Alparslan Türkeş Bilim ve Teknoloji Üniversitesi',
    city: 'Adana',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.03919,
        longitude: 35.38508,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'adiyaman_universitesi',
    name: 'Adıyaman Üniversitesi',
    city: 'Adıyaman',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.74389,
        longitude: 38.23167,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'afyonkarahisar_saglik_bilimleri_universitesi',
    name: 'Afyonkarahisar Sağlık Bilimleri Üniversitesi',
    city: 'Afyonkarahisar',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.78491,
        longitude: 30.46595,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'afyon_kocatepe_universitesi',
    name: 'Afyon Kocatepe Üniversitesi',
    city: 'Afyonkarahisar',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.83233,
        longitude: 30.52908,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'agri_ibrahim_cecen_universitesi',
    name: 'Ağrı İbrahim Çeçen Üniversitesi',
    city: 'Ağrı',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.71987,
        longitude: 42.99131,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'akdeniz_universitesi',
    name: 'Akdeniz Üniversitesi',
    city: 'Antalya',
    type: UniversityType.devlet,
    brandColorHex: '#F26522',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.8979,
        longitude: 30.6512,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'aksaray_universitesi',
    name: 'Aksaray Üniversitesi',
    city: 'Aksaray',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.33135,
        longitude: 33.9924,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'alanya_alaaddin_keykubat_universitesi',
    name: 'Alanya Alaaddin Keykubat Üniversitesi',
    city: 'Antalya',
    type: UniversityType.devlet,
    brandColorHex: '#F97316',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.52522,
        longitude: 32.08234,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'alanya_universitesi',
    name: 'Alanya Üniversitesi',
    city: 'Antalya',
    type: UniversityType.vakif,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.54808,
        longitude: 32.03213,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'altinbas_universitesi',
    name: 'Altınbaş Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#1B365D',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.05694,
        longitude: 28.82028,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'amasya_universitesi',
    name: 'Amasya Üniversitesi',
    city: 'Amasya',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.65452,
        longitude: 35.80578,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'anadolu_universitesi',
    name: 'Anadolu Üniversitesi',
    city: 'Eskişehir',
    type: UniversityType.devlet,
    brandColorHex: '#D92638',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.7916,
        longitude: 30.5015,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara_bilim_universitesi',
    name: 'Ankara Bilim Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#003B71',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.95231,
        longitude: 32.7719,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara_haci_bayram_veli_universitesi',
    name: 'Ankara Hacı Bayram Veli Üniversitesi',
    shortName: 'AHBVÜ',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Beşevler',
        latitude: 39.9347,
        longitude: 32.8206,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Gölbaşı',
        latitude: 39.776,
        longitude: 32.8124,
        radiusMeters: 550,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara_medipol_universitesi',
    name: 'Ankara Medipol Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.93266,
        longitude: 32.84625,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara_muzik_ve_guzel_sanatlar_universitesi',
    name: 'Ankara Müzik ve Güzel Sanatlar Üniversitesi',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#7C3AED',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.85706,
        longitude: 32.84585,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara_sosyal_bilimler_universitesi',
    name: 'Ankara Sosyal Bilimler Üniversitesi',
    shortName: 'ASBÜ',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.94339,
        longitude: 32.85577,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara',
    name: 'Ankara Üniversitesi',
    shortName: 'AÜ',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#1A2D80',
    pilotThemeKey: 'uni_ankara',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Tandoğan',
        latitude: 39.9355,
        longitude: 32.8339,
        radiusMeters: 520,
      ),
      UniversityCampus(
        name: 'Cebeci',
        latitude: 39.927,
        longitude: 32.8744,
        radiusMeters: 420,
      ),
      UniversityCampus(
        name: 'Dışkapı',
        latitude: 39.9612,
        longitude: 32.8647,
        radiusMeters: 520,
      ),
      UniversityCampus(
        name: 'Gölbaşı',
        latitude: 39.7824,
        longitude: 32.817,
        radiusMeters: 950,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ankara_yildirim_beyazit_universitesi',
    name: 'Ankara Yıldırım Beyazıt Üniversitesi',
    shortName: 'AYBÜ',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Esenboğa',
        latitude: 40.1597,
        longitude: 32.9873,
        radiusMeters: 1100,
      ),
      UniversityCampus(
        name: 'Etlik',
        latitude: 39.9698,
        longitude: 32.8232,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'antalya_belek_universitesi',
    name: 'Antalya Belek Üniversitesi',
    city: 'Antalya',
    type: UniversityType.vakif,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.8565,
        longitude: 31.0344,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'antalya_bilim_universitesi',
    name: 'Antalya Bilim Üniversitesi',
    city: 'Antalya',
    type: UniversityType.vakif,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.05256,
        longitude: 30.62515,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ardahan_universitesi',
    name: 'Ardahan Üniversitesi',
    city: 'Ardahan',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.13077,
        longitude: 42.78652,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'artvin_coruh_universitesi',
    name: 'Artvin Çoruh Üniversitesi',
    city: 'Artvin',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.18525,
        longitude: 41.83365,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'atasehir_adiguzel_meslek_yuksekokulu',
    name: 'Ataşehir Adıgüzel Meslek Yüksekokulu',
    city: 'İstanbul',
    type: UniversityType.vakifMyo,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9854,
        longitude: 29.1157,
        radiusMeters: 280,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ataturk_universitesi',
    name: 'Atatürk Üniversitesi',
    city: 'Erzurum',
    type: UniversityType.devlet,
    brandColorHex: '#003B71',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8998,
        longitude: 41.2452,
        radiusMeters: 1500,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'atilim_universitesi',
    name: 'Atılım Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#2563EB',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8141,
        longitude: 32.7244,
        radiusMeters: 750,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'avrasya_universitesi',
    name: 'Avrasya Üniversitesi',
    city: 'Trabzon',
    type: UniversityType.vakif,
    brandColorHex: '#F97316',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9924,
        longitude: 39.7684,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'aydin_adnan_menderes_universitesi',
    name: 'Aydın Adnan Menderes Üniversitesi',
    city: 'Aydın',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.8547,
        longitude: 27.8547,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bahcesehir_universitesi',
    name: 'Bahçeşehir Üniversitesi',
    shortName: 'BAU',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003366',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Beşiktaş Güney',
        latitude: 41.0422,
        longitude: 29.0091,
        radiusMeters: 260,
      ),
      UniversityCampus(
        name: 'Beşiktaş Kuzey',
        latitude: 41.0468,
        longitude: 29.0069,
        radiusMeters: 220,
      ),
      UniversityCampus(
        name: 'Göztepe',
        latitude: 40.9852,
        longitude: 29.0628,
        radiusMeters: 300,
      ),
      UniversityCampus(
        name: 'Galata',
        latitude: 41.0235,
        longitude: 28.9724,
        radiusMeters: 220,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'balikesir_universitesi',
    name: 'Balıkesir Üniversitesi',
    city: 'Balıkesir',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.54908,
        longitude: 28.00012,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bandirma_onyedi_eylul_universitesi',
    name: 'Bandırma Onyedi Eylül Üniversitesi',
    city: 'Balıkesir',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.3374,
        longitude: 27.936,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bartin_universitesi',
    name: 'Bartın Üniversitesi',
    city: 'Bartın',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.60005,
        longitude: 32.34586,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'baskent_universitesi',
    name: 'Başkent Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8884,
        longitude: 32.654,
        radiusMeters: 950,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'batman_universitesi',
    name: 'Batman Üniversitesi',
    city: 'Batman',
    type: UniversityType.devlet,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.472,
        longitude: 41.0353,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bayburt_universitesi',
    name: 'Bayburt Üniversitesi',
    city: 'Bayburt',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.25014,
        longitude: 40.23072,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'beykoz_universitesi',
    name: 'Beykoz Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.09573,
        longitude: 29.09155,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bezmialem_vakif_universitesi',
    name: 'Bezmialem Vakıf Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#008C95',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.01833,
        longitude: 28.93611,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bilecik_seyh_edebali_universitesi',
    name: 'Bilecik Şeyh Edebali Üniversitesi',
    city: 'Bilecik',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.1893,
        longitude: 29.9691,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bingol_universitesi',
    name: 'Bingöl Üniversitesi',
    city: 'Bingöl',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.90087,
        longitude: 40.4855,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'biruni_universitesi',
    name: 'Biruni Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.01789,
        longitude: 28.91643,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bitlis_eren_universitesi',
    name: 'Bitlis Eren Üniversitesi',
    city: 'Bitlis',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.47894,
        longitude: 42.16355,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'boun',
    name: 'Boğaziçi Üniversitesi',
    shortName: 'BOUN',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#005596',
    pilotThemeKey: 'uni_boun',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Güney',
        latitude: 41.0837,
        longitude: 29.0512,
        radiusMeters: 420,
      ),
      UniversityCampus(
        name: 'Kuzey',
        latitude: 41.0868,
        longitude: 29.0445,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Hisar',
        latitude: 41.0875,
        longitude: 29.0545,
        radiusMeters: 300,
      ),
      UniversityCampus(
        name: 'Uçaksavar',
        latitude: 41.0846,
        longitude: 29.0398,
        radiusMeters: 260,
      ),
      UniversityCampus(
        name: 'Anadolu Hisarı',
        latitude: 41.0825,
        longitude: 29.0706,
        radiusMeters: 420,
      ),
      UniversityCampus(
        name: 'Kilyos',
        latitude: 41.2485,
        longitude: 29.0218,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bolu_abant_izzet_baysal_universitesi',
    name: 'Bolu Abant İzzet Baysal Üniversitesi',
    shortName: 'BAİBÜ',
    city: 'Bolu',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.7142,
        longitude: 31.5128,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'burdur_mehmet_akif_ersoy_universitesi',
    name: 'Burdur Mehmet Akif Ersoy Üniversitesi',
    city: 'Burdur',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.68463,
        longitude: 30.3372,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bursa_teknik_universitesi',
    name: 'Bursa Teknik Üniversitesi',
    shortName: 'BTÜ',
    city: 'Bursa',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Mimar Sinan',
        latitude: 40.1846,
        longitude: 29.1286,
        radiusMeters: 550,
      ),
      UniversityCampus(
        name: 'Yıldırım',
        latitude: 40.1869,
        longitude: 29.0938,
        radiusMeters: 420,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bursa_uludag_universitesi',
    name: 'Bursa Uludağ Üniversitesi',
    shortName: 'BUÜ',
    city: 'Bursa',
    type: UniversityType.devlet,
    brandColorHex: '#005596',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.2256,
        longitude: 28.8742,
        radiusMeters: 1600,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'cag_universitesi',
    name: 'Çağ Üniversitesi',
    city: 'Mersin',
    type: UniversityType.vakif,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.977,
        longitude: 35.076,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'canakkale_onsekiz_mart_universitesi',
    name: 'Çanakkale Onsekiz Mart Üniversitesi',
    shortName: 'ÇOMÜ',
    city: 'Çanakkale',
    type: UniversityType.devlet,
    brandColorHex: '#0055A5',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.1112,
        longitude: 26.4184,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'cankaya_universitesi',
    name: 'Çankaya Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#003366',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Merkez',
        latitude: 39.819,
        longitude: 32.5632,
        radiusMeters: 950,
      ),
      UniversityCampus(
        name: 'Balgat',
        latitude: 39.9041,
        longitude: 32.817,
        radiusMeters: 280,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'cankiri_karatekin_universitesi',
    name: 'Çankırı Karatekin Üniversitesi',
    city: 'Çankırı',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.62253,
        longitude: 33.61928,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'cukurova_universitesi',
    name: 'Çukurova Üniversitesi',
    city: 'Adana',
    type: UniversityType.devlet,
    brandColorHex: '#00529B',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.0587,
        longitude: 35.3552,
        radiusMeters: 1600,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'demiroglu_bilim_universitesi',
    name: 'Demiroğlu Bilim Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#7C3AED',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.06917,
        longitude: 29.01222,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'dicle_universitesi',
    name: 'Dicle Üniversitesi',
    city: 'Diyarbakır',
    type: UniversityType.devlet,
    brandColorHex: '#B45309',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.9163,
        longitude: 40.2738,
        radiusMeters: 1400,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'dogus_universitesi',
    name: 'Doğuş Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.00182,
        longitude: 29.17591,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'dokuz_eylul_universitesi',
    name: 'Dokuz Eylül Üniversitesi',
    shortName: 'DEÜ',
    city: 'İzmir',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Tınaztepe',
        latitude: 38.37,
        longitude: 27.2043,
        radiusMeters: 1200,
      ),
      UniversityCampus(
        name: 'Dokuzçeşmeler',
        latitude: 38.3879,
        longitude: 27.1753,
        radiusMeters: 450,
      ),
      UniversityCampus(
        name: 'İnciraltı',
        latitude: 38.3965,
        longitude: 27.0352,
        radiusMeters: 550,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'duzce_universitesi',
    name: 'Düzce Üniversitesi',
    city: 'Düzce',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9044,
        longitude: 31.1809,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ege_universitesi',
    name: 'Ege Üniversitesi',
    shortName: 'EÜ',
    city: 'İzmir',
    type: UniversityType.devlet,
    brandColorHex: '#005BAA',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.4586,
        longitude: 27.2286,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'erciyes_universitesi',
    name: 'Erciyes Üniversitesi',
    city: 'Kayseri',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.7073,
        longitude: 35.5318,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'erzincan_binali_yildirim_universitesi',
    name: 'Erzincan Binali Yıldırım Üniversitesi',
    city: 'Erzincan',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8056,
        longitude: 39.37724,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'erzurum_teknik_universitesi',
    name: 'Erzurum Teknik Üniversitesi',
    city: 'Erzurum',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.915,
        longitude: 41.276,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'eskisehir_osmangazi_universitesi',
    name: 'Eskişehir Osmangazi Üniversitesi',
    shortName: 'ESOGÜ',
    city: 'Eskişehir',
    type: UniversityType.devlet,
    brandColorHex: '#00529B',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.7495,
        longitude: 30.4748,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'eskisehir_teknik_universitesi',
    name: 'Eskişehir Teknik Üniversitesi',
    shortName: 'ESTÜ',
    city: 'Eskişehir',
    type: UniversityType.devlet,
    brandColorHex: '#C8102E',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8147,
        longitude: 30.5318,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'fatih_sultan_mehmet_universitesi',
    name: 'Fatih Sultan Mehmet Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0162,
        longitude: 28.95312,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'fenerbahce_universitesi',
    name: 'Fenerbahçe Üniversitesi',
    shortName: 'FBÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#002D72',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9927,
        longitude: 29.1032,
        radiusMeters: 350,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'firat_universitesi',
    name: 'Fırat Üniversitesi',
    city: 'Elazığ',
    type: UniversityType.devlet,
    brandColorHex: '#B91C1C',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.6797,
        longitude: 39.193,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'gsu',
    name: 'Galatasaray Üniversitesi',
    shortName: 'GSÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#A90432',
    pilotThemeKey: 'uni_gsu',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0459,
        longitude: 29.0207,
        radiusMeters: 320,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'gaziantep_islam_bilim_ve_teknoloji_universitesi',
    name: 'Gaziantep İslam Bilim ve Teknoloji Üniversitesi',
    city: 'Gaziantep',
    type: UniversityType.devlet,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.979,
        longitude: 37.3,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'gaziantep_universitesi',
    name: 'Gaziantep Üniversitesi',
    shortName: 'GAÜN',
    city: 'Gaziantep',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.0372,
        longitude: 37.3136,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'gazi_universitesi',
    name: 'Gazi Üniversitesi',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#003B71',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Merkez',
        latitude: 39.939,
        longitude: 32.8225,
        radiusMeters: 650,
      ),
      UniversityCampus(
        name: 'Gölbaşı',
        latitude: 39.7765,
        longitude: 32.811,
        radiusMeters: 750,
      ),
      UniversityCampus(
        name: 'Maltepe',
        latitude: 39.9278,
        longitude: 32.8458,
        radiusMeters: 320,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'gtu',
    name: 'Gebze Teknik Üniversitesi',
    shortName: 'GTÜ',
    city: 'Kocaeli',
    type: UniversityType.devlet,
    brandColorHex: '#123A82',
    pilotThemeKey: 'uni_gtu',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.8087,
        longitude: 29.3563,
        radiusMeters: 1150,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'giresun_universitesi',
    name: 'Giresun Üniversitesi',
    city: 'Giresun',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.91403,
        longitude: 38.32342,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'gumushane_universitesi',
    name: 'Gümüşhane Üniversitesi',
    city: 'Gümüşhane',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.43803,
        longitude: 39.517,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'hacettepe',
    name: 'Hacettepe Üniversitesi',
    shortName: 'HÜ',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#C8102E',
    pilotThemeKey: 'uni_hacettepe',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Beytepe',
        latitude: 39.8696,
        longitude: 32.7351,
        radiusMeters: 1450,
      ),
      UniversityCampus(
        name: 'Sıhhiye',
        latitude: 39.9325,
        longitude: 32.862,
        radiusMeters: 480,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'hakkari_universitesi',
    name: 'Hakkari Üniversitesi',
    city: 'Hakkâri',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.56097,
        longitude: 43.72308,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'halic_universitesi',
    name: 'Haliç Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0897,
        longitude: 28.9478,
        radiusMeters: 500,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'harran_universitesi',
    name: 'Harran Üniversitesi',
    city: 'Şanlıurfa',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.1715,
        longitude: 39.0007,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'hasan_kalyoncu_universitesi',
    name: 'Hasan Kalyoncu Üniversitesi',
    city: 'Gaziantep',
    type: UniversityType.vakif,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.00731,
        longitude: 37.43614,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'hatay_mustafa_kemal_universitesi',
    name: 'Hatay Mustafa Kemal Üniversitesi',
    city: 'Hatay',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.3358,
        longitude: 36.19899,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'hitit_universitesi',
    name: 'Hitit Üniversitesi',
    city: 'Çorum',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.57067,
        longitude: 34.981,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'igdir_universitesi',
    name: 'Iğdır Üniversitesi',
    city: 'Iğdır',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.81503,
        longitude: 44.07689,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'isparta_uygulamali_bilimler_universitesi',
    name: 'Isparta Uygulamalı Bilimler Üniversitesi',
    city: 'Isparta',
    type: UniversityType.devlet,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.77911,
        longitude: 30.54689,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'isik_universitesi',
    name: 'Işık Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003876',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Şile',
        latitude: 41.1704,
        longitude: 29.5644,
        radiusMeters: 850,
      ),
      UniversityCampus(
        name: 'Maslak',
        latitude: 41.1144,
        longitude: 29.0206,
        radiusMeters: 280,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ibn_haldun_universitesi',
    name: 'İbn Haldun Üniversitesi',
    shortName: 'İHÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.1167,
        longitude: 28.7798,
        radiusMeters: 700,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'bilkent',
    name: 'İhsan Doğramacı Bilkent Üniversitesi',
    shortName: 'Bilkent',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#00338D',
    pilotThemeKey: 'uni_bilkent',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Merkez',
        latitude: 39.8682,
        longitude: 32.7489,
        radiusMeters: 1050,
      ),
      UniversityCampus(
        name: 'Doğu',
        latitude: 39.874,
        longitude: 32.7652,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'inonu_universitesi',
    name: 'İnönü Üniversitesi',
    city: 'Malatya',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.3315,
        longitude: 38.4398,
        radiusMeters: 1200,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'iskenderun_teknik_universitesi',
    name: 'İskenderun Teknik Üniversitesi',
    city: 'Hatay',
    type: UniversityType.devlet,
    brandColorHex: '#F97316',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.57791,
        longitude: 36.15138,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_arel_universitesi',
    name: 'İstanbul Arel Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Tepekent',
        latitude: 41.0558,
        longitude: 28.5326,
        radiusMeters: 650,
      ),
      UniversityCampus(
        name: 'Sefaköy',
        latitude: 41.0029,
        longitude: 28.795,
        radiusMeters: 260,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_atlas_universitesi',
    name: 'İstanbul Atlas Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#F97316',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.09824,
        longitude: 28.97793,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_aydin_universitesi',
    name: 'İstanbul Aydın Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003876',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9922,
        longitude: 28.7977,
        radiusMeters: 500,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_beykent_universitesi',
    name: 'İstanbul Beykent Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003366',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Ayazağa-Maslak',
        latitude: 41.1095,
        longitude: 29.0054,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Hadımköy',
        latitude: 41.063,
        longitude: 28.6279,
        radiusMeters: 550,
      ),
      UniversityCampus(
        name: 'Beylikdüzü',
        latitude: 41.0067,
        longitude: 28.6408,
        radiusMeters: 320,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_bilgi_universitesi',
    name: 'İstanbul Bilgi Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#E30613',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Santralistanbul',
        latitude: 41.0663,
        longitude: 28.9465,
        radiusMeters: 480,
      ),
      UniversityCampus(
        name: 'Dolapdere',
        latitude: 41.0394,
        longitude: 28.9776,
        radiusMeters: 260,
      ),
      UniversityCampus(
        name: 'Kuştepe',
        latitude: 41.0686,
        longitude: 28.9936,
        radiusMeters: 260,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_esenyurt_universitesi',
    name: 'İstanbul Esenyurt Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#F97316',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.02039,
        longitude: 28.68715,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_galata_universitesi',
    name: 'İstanbul Galata Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0281,
        longitude: 28.9722,
        radiusMeters: 260,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_gedik_universitesi',
    name: 'İstanbul Gedik Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Kartal',
        latitude: 40.9035,
        longitude: 29.2165,
        radiusMeters: 420,
      ),
      UniversityCampus(
        name: 'Pendik',
        latitude: 40.8819,
        longitude: 29.2775,
        radiusMeters: 420,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_gelisim_universitesi',
    name: 'İstanbul Gelişim Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.99819,
        longitude: 28.69881,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_kent_universitesi',
    name: 'İstanbul Kent Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#7C3AED',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.03358,
        longitude: 28.98431,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_kultur_universitesi',
    name: 'İstanbul Kültür Üniversitesi',
    shortName: 'İKÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#9E1B32',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Ataköy',
        latitude: 40.9912,
        longitude: 28.8321,
        radiusMeters: 350,
      ),
      UniversityCampus(
        name: 'Bakırköy İncirli',
        latitude: 40.9949,
        longitude: 28.8732,
        radiusMeters: 240,
      ),
      UniversityCampus(
        name: 'Şirinevler',
        latitude: 40.9935,
        longitude: 28.847,
        radiusMeters: 240,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_medeniyet_universitesi',
    name: 'İstanbul Medeniyet Üniversitesi',
    shortName: 'İMÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Güney',
        latitude: 40.9939,
        longitude: 29.0694,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Kuzey',
        latitude: 40.9986,
        longitude: 29.0668,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_medipol_universitesi',
    name: 'İstanbul Medipol Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003B71',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Kavacık Güney',
        latitude: 41.089,
        longitude: 29.0892,
        radiusMeters: 420,
      ),
      UniversityCampus(
        name: 'Kavacık Kuzey',
        latitude: 41.0926,
        longitude: 29.0929,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Haliç',
        latitude: 41.0209,
        longitude: 28.9585,
        radiusMeters: 260,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_nisantasi_universitesi',
    name: 'İstanbul Nişantaşı Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#A6192E',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.11943,
        longitude: 29.00905,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_okan_universitesi',
    name: 'İstanbul Okan Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Tuzla',
        latitude: 40.9502,
        longitude: 29.3935,
        radiusMeters: 850,
      ),
      UniversityCampus(
        name: 'Kadıköy',
        latitude: 40.9904,
        longitude: 29.0294,
        radiusMeters: 220,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_rumeli_universitesi',
    name: 'İstanbul Rumeli Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#7C3AED',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.07867,
        longitude: 28.27013,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_sabahattin_zaim_universitesi',
    name: 'İstanbul Sabahattin Zaim Üniversitesi',
    shortName: 'İZÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#B91C1C',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0289,
        longitude: 28.7867,
        radiusMeters: 700,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_saglik_ve_sosyal_bilimler_meslek_yuksekokulu',
    name: 'İstanbul Sağlık ve Sosyal Bilimler Meslek Yüksekokulu',
    city: 'İstanbul',
    type: UniversityType.vakifMyo,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0315,
        longitude: 28.969,
        radiusMeters: 260,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_saglik_ve_teknoloji_universitesi',
    name: 'İstanbul Sağlık ve Teknoloji Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.05648,
        longitude: 28.95155,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_sisli_meslek_yuksekokulu',
    name: 'İstanbul Şişli Meslek Yüksekokulu',
    city: 'İstanbul',
    type: UniversityType.vakifMyo,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.1112,
        longitude: 29.0209,
        radiusMeters: 320,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'itu',
    name: 'İstanbul Teknik Üniversitesi',
    shortName: 'İTÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#002855',
    pilotThemeKey: 'uni_itu',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Ayazağa',
        latitude: 41.1055,
        longitude: 29.0253,
        radiusMeters: 1250,
      ),
      UniversityCampus(
        name: 'Taşkışla',
        latitude: 41.0414,
        longitude: 28.9903,
        radiusMeters: 260,
      ),
      UniversityCampus(
        name: 'Gümüşsuyu',
        latitude: 41.0369,
        longitude: 28.9896,
        radiusMeters: 220,
      ),
      UniversityCampus(
        name: 'Maçka',
        latitude: 41.0457,
        longitude: 28.9942,
        radiusMeters: 260,
      ),
      UniversityCampus(
        name: 'Tuzla',
        latitude: 40.8154,
        longitude: 29.3025,
        radiusMeters: 550,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_ticaret_universitesi',
    name: 'İstanbul Ticaret Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#2563EB',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0575,
        longitude: 28.9478,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_topkapi_universitesi',
    name: 'İstanbul Topkapı Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.01492,
        longitude: 28.90501,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul',
    name: 'İstanbul Üniversitesi',
    shortName: 'İÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#006838',
    pilotThemeKey: 'uni_istanbul',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Beyazıt',
        latitude: 41.0124,
        longitude: 28.9639,
        radiusMeters: 450,
      ),
      UniversityCampus(
        name: 'Çapa',
        latitude: 41.018,
        longitude: 28.9344,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Laleli',
        latitude: 41.0108,
        longitude: 28.9554,
        radiusMeters: 280,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_universitesi_cerrahpasa',
    name: 'İstanbul Üniversitesi-Cerrahpaşa',
    shortName: 'İÜC',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Avcılar',
        latitude: 40.9906,
        longitude: 28.7244,
        radiusMeters: 950,
      ),
      UniversityCampus(
        name: 'Cerrahpaşa',
        latitude: 41.0046,
        longitude: 28.9403,
        radiusMeters: 360,
      ),
      UniversityCampus(
        name: 'Büyükçekmece',
        latitude: 41.0309,
        longitude: 28.5906,
        radiusMeters: 750,
      ),
      UniversityCampus(
        name: 'Bahçeköy',
        latitude: 41.174,
        longitude: 28.9949,
        radiusMeters: 550,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_yeni_yuzyil_universitesi',
    name: 'İstanbul Yeni Yüzyıl Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.01626,
        longitude: 28.90691,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istanbul_29_mayis_universitesi',
    name: 'İstanbul 29 Mayıs Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0389,
        longitude: 29.1128,
        radiusMeters: 450,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'istinye_universitesi',
    name: 'İstinye Üniversitesi',
    shortName: 'İSÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    pilotThemeKey: 'uni_isu',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Topkapı',
        latitude: 41.01492,
        longitude: 28.90501,
        radiusMeters: 380,
      ),
      UniversityCampus(
        name: 'Vadi',
        latitude: 41.1066,
        longitude: 28.9889,
        radiusMeters: 420,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'izmir_bakircay_universitesi',
    name: 'İzmir Bakırçay Üniversitesi',
    city: 'İzmir',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.58178,
        longitude: 26.96411,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'izmir_demokrasi_universitesi',
    name: 'İzmir Demokrasi Üniversitesi',
    city: 'İzmir',
    type: UniversityType.devlet,
    brandColorHex: '#2563EB',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.39357,
        longitude: 27.07377,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'izmir_ekonomi_universitesi',
    name: 'İzmir Ekonomi Üniversitesi',
    shortName: 'İEÜ',
    city: 'İzmir',
    type: UniversityType.vakif,
    brandColorHex: '#F37021',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.3887,
        longitude: 27.0445,
        radiusMeters: 450,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'izmir_kavram_meslek_yuksekokulu',
    name: 'İzmir Kavram Meslek Yüksekokulu',
    city: 'İzmir',
    type: UniversityType.vakifMyo,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.42323,
        longitude: 27.15145,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'izmir_katip_celebi_universitesi',
    name: 'İzmir Kâtip Çelebi Üniversitesi',
    city: 'İzmir',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.51542,
        longitude: 27.03103,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'izmir_tinaztepe_universitesi',
    name: 'İzmir Tınaztepe Üniversitesi',
    city: 'İzmir',
    type: UniversityType.vakif,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.40751,
        longitude: 27.19546,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'iyte',
    name: 'İzmir Yüksek Teknoloji Enstitüsü',
    shortName: 'İYTE',
    city: 'İzmir',
    type: UniversityType.devlet,
    brandColorHex: '#9E1B32',
    pilotThemeKey: 'uni_iyte',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.3192,
        longitude: 26.6401,
        radiusMeters: 1400,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'jandarma_ve_sahil_guvenlik_akademisi',
    name: 'Jandarma ve Sahil Güvenlik Akademisi',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.83617,
        longitude: 32.76099,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kadir_has_universitesi',
    name: 'Kadir Has Üniversitesi',
    shortName: 'KHAS',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003B71',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0243,
        longitude: 28.9587,
        radiusMeters: 350,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kafkas_universitesi',
    name: 'Kafkas Üniversitesi',
    city: 'Kars',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.5845,
        longitude: 43.07156,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kahramanmaras_istiklal_universitesi',
    name: 'Kahramanmaraş İstiklal Üniversitesi',
    city: 'Kahramanmaraş',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.5734,
        longitude: 36.9337,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kahramanmaras_sutcu_imam_universitesi',
    name: 'Kahramanmaraş Sütçü İmam Üniversitesi',
    shortName: 'KSÜ',
    city: 'Kahramanmaraş',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.58855,
        longitude: 36.81891,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kapadokya_universitesi',
    name: 'Kapadokya Üniversitesi',
    city: 'Nevşehir',
    type: UniversityType.vakif,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.90625,
        longitude: 29.28762,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'karabuk_universitesi',
    name: 'Karabük Üniversitesi',
    city: 'Karabük',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.21344,
        longitude: 32.65361,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'karadeniz_teknik_universitesi',
    name: 'Karadeniz Teknik Üniversitesi',
    shortName: 'KTÜ',
    city: 'Trabzon',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9964,
        longitude: 39.7722,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'karamanoglu_mehmetbey_universitesi',
    name: 'Karamanoğlu Mehmetbey Üniversitesi',
    shortName: 'KMÜ',
    city: 'Karaman',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.1775,
        longitude: 33.2559,
        radiusMeters: 900,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kastamonu_universitesi',
    name: 'Kastamonu Üniversitesi',
    city: 'Kastamonu',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.42417,
        longitude: 33.77056,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kayseri_universitesi',
    name: 'Kayseri Üniversitesi',
    city: 'Kayseri',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.71301,
        longitude: 35.55376,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kirikkale_universitesi',
    name: 'Kırıkkale Üniversitesi',
    city: 'Kırıkkale',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.87354,
        longitude: 33.45195,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kirklareli_universitesi',
    name: 'Kırklareli Üniversitesi',
    city: 'Kırklareli',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.7205,
        longitude: 27.19299,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kirsehir_ahi_evran_universitesi',
    name: 'Kırşehir Ahi Evran Üniversitesi',
    city: 'Kırşehir',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.1427,
        longitude: 34.1204,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kilis_7_aralik_universitesi',
    name: 'Kilis 7 Aralık Üniversitesi',
    city: 'Kilis',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.73174,
        longitude: 37.10278,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kocaeli_saglik_ve_teknoloji_universitesi',
    name: 'Kocaeli Sağlık ve Teknoloji Üniversitesi',
    city: 'Kocaeli',
    type: UniversityType.vakif,
    brandColorHex: '#2563EB',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.69944,
        longitude: 29.88389,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kocaeli_universitesi',
    name: 'Kocaeli Üniversitesi',
    shortName: 'KOÜ',
    city: 'Kocaeli',
    type: UniversityType.devlet,
    brandColorHex: '#007A3D',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.8224,
        longitude: 29.9217,
        radiusMeters: 1200,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'koc',
    name: 'Koç Üniversitesi',
    shortName: 'KÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#D52B1E',
    pilotThemeKey: 'uni_koc',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Rumelifeneri',
        latitude: 41.2054,
        longitude: 29.0738,
        radiusMeters: 950,
      ),
      UniversityCampus(
        name: 'Batı',
        latitude: 41.2089,
        longitude: 29.0604,
        radiusMeters: 450,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'konya_gida_ve_tarim_universitesi',
    name: 'Konya Gıda ve Tarım Üniversitesi',
    city: 'Konya',
    type: UniversityType.vakif,
    brandColorHex: '#E11D48',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.87463,
        longitude: 32.47396,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'konya_teknik_universitesi',
    name: 'Konya Teknik Üniversitesi',
    city: 'Konya',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.02685,
        longitude: 32.50986,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kto_karatay_universitesi',
    name: 'KTO Karatay Üniversitesi',
    city: 'Konya',
    type: UniversityType.vakif,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.8643,
        longitude: 32.5369,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kutahya_dumlupinar_universitesi',
    name: 'Kütahya Dumlupınar Üniversitesi',
    city: 'Kütahya',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.48003,
        longitude: 29.89921,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'kutahya_saglik_bilimleri_universitesi',
    name: 'Kütahya Sağlık Bilimleri Üniversitesi',
    city: 'Kütahya',
    type: UniversityType.devlet,
    brandColorHex: '#7C3AED',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.48768,
        longitude: 29.88576,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'lokman_hekim_universitesi',
    name: 'Lokman Hekim Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.91122,
        longitude: 32.78746,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'malatya_turgut_ozal_universitesi',
    name: 'Malatya Turgut Özal Üniversitesi',
    city: 'Malatya',
    type: UniversityType.devlet,
    brandColorHex: '#F97316',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.46503,
        longitude: 38.35472,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'maltepe_universitesi',
    name: 'Maltepe Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9554,
        longitude: 29.1886,
        radiusMeters: 800,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'manisa_celal_bayar_universitesi',
    name: 'Manisa Celal Bayar Üniversitesi',
    city: 'Manisa',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.67751,
        longitude: 27.30792,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mardin_artuklu_universitesi',
    name: 'Mardin Artuklu Üniversitesi',
    city: 'Mardin',
    type: UniversityType.devlet,
    brandColorHex: '#B45309',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.33516,
        longitude: 40.70663,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'marmara_universitesi',
    name: 'Marmara Üniversitesi',
    shortName: 'MÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#00529B',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Göztepe',
        latitude: 40.9866,
        longitude: 29.0537,
        radiusMeters: 520,
      ),
      UniversityCampus(
        name: 'Recep Tayyip Erdoğan Külliyesi',
        latitude: 40.957,
        longitude: 29.152,
        radiusMeters: 1100,
      ),
      UniversityCampus(
        name: 'Bağlarbaşı',
        latitude: 41.0226,
        longitude: 29.0357,
        radiusMeters: 320,
      ),
      UniversityCampus(
        name: 'Anadolu Hisarı',
        latitude: 41.0825,
        longitude: 29.0706,
        radiusMeters: 420,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mef_universitesi',
    name: 'MEF Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#003B71',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.1088,
        longitude: 29.011,
        radiusMeters: 320,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mersin_universitesi',
    name: 'Mersin Üniversitesi',
    city: 'Mersin',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.7873,
        longitude: 34.5256,
        radiusMeters: 1200,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'milli_savunma_universitesi',
    name: 'Milli Savunma Üniversitesi',
    shortName: 'MSÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.101,
        longitude: 29.0135,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mimar_sinan_guzel_sanatlar_universitesi',
    name: 'Mimar Sinan Güzel Sanatlar Üniversitesi',
    shortName: 'MSGSÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#A6192E',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Fındıklı',
        latitude: 41.0303,
        longitude: 28.9888,
        radiusMeters: 240,
      ),
      UniversityCampus(
        name: 'Bomonti',
        latitude: 41.0588,
        longitude: 28.9794,
        radiusMeters: 280,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mudanya_universitesi',
    name: 'Mudanya Üniversitesi',
    city: 'Bursa',
    type: UniversityType.vakif,
    brandColorHex: '#2563EB',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.30043,
        longitude: 28.94763,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mugla_sitki_kocman_universitesi',
    name: 'Muğla Sıtkı Koçman Üniversitesi',
    city: 'Muğla',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.1684,
        longitude: 28.3746,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'munzur_universitesi',
    name: 'Munzur Üniversitesi',
    city: 'Tunceli',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.04485,
        longitude: 39.51229,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'mus_alparslan_universitesi',
    name: 'Muş Alparslan Üniversitesi',
    city: 'Muş',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.77169,
        longitude: 41.42439,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'necmettin_erbakan_universitesi',
    name: 'Necmettin Erbakan Üniversitesi',
    city: 'Konya',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.87977,
        longitude: 32.48518,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'nevsehir_haci_bektas_veli_universitesi',
    name: 'Nevşehir Hacı Bektaş Veli Üniversitesi',
    city: 'Nevşehir',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.6782,
        longitude: 34.73699,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'nigde_omer_halisdemir_universitesi',
    name: 'Niğde Ömer Halisdemir Üniversitesi',
    city: 'Niğde',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.94129,
        longitude: 34.62442,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'nuh_naci_yazgan_universitesi',
    name: 'Nuh Naci Yazgan Üniversitesi',
    shortName: 'NNY',
    city: 'Kayseri',
    type: UniversityType.vakif,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.795,
        longitude: 35.4241,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ondokuz_mayis_universitesi',
    name: 'Ondokuz Mayıs Üniversitesi',
    shortName: 'OMÜ',
    city: 'Samsun',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.3665,
        longitude: 36.1856,
        radiusMeters: 1400,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ordu_universitesi',
    name: 'Ordu Üniversitesi',
    city: 'Ordu',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.97633,
        longitude: 37.96975,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'odtu',
    name: 'Orta Doğu Teknik Üniversitesi',
    shortName: 'ODTÜ',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#E31837',
    pilotThemeKey: 'uni_odtu',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8914,
        longitude: 32.7847,
        radiusMeters: 1900,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'osmaniye_korkut_ata_universitesi',
    name: 'Osmaniye Korkut Ata Üniversitesi',
    city: 'Osmaniye',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.04098,
        longitude: 36.2208,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ostim_teknik_universitesi',
    name: 'Ostim Teknik Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#C8102E',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.97264,
        longitude: 32.74542,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ozyegin_universitesi',
    name: 'Özyeğin Üniversitesi',
    shortName: 'OzÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#A6192E',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0315,
        longitude: 29.2588,
        radiusMeters: 750,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'pamukkale_universitesi',
    name: 'Pamukkale Üniversitesi',
    city: 'Denizli',
    type: UniversityType.devlet,
    brandColorHex: '#2563EB',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.7408,
        longitude: 29.1016,
        radiusMeters: 1200,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'piri_reis_universitesi',
    name: 'Piri Reis Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.82611,
        longitude: 29.32222,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'polis_akademisi',
    name: 'Polis Akademisi',
    city: 'Ankara',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.99004,
        longitude: 33.17179,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'recep_tayyip_erdogan_universitesi',
    name: 'Recep Tayyip Erdoğan Üniversitesi',
    city: 'Rize',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.03825,
        longitude: 40.49378,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sabanci',
    name: 'Sabancı Üniversitesi',
    shortName: 'SÜ',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#002776',
    pilotThemeKey: 'uni_sabanci',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.8926,
        longitude: 29.3787,
        radiusMeters: 950,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'saglik_bilimleri_universitesi',
    name: 'Sağlık Bilimleri Üniversitesi',
    shortName: 'SBÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.00403,
        longitude: 29.01986,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sakarya_uygulamali_bilimler_universitesi',
    name: 'Sakarya Uygulamalı Bilimler Üniversitesi',
    city: 'Sakarya',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.73967,
        longitude: 30.33286,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sakarya_universitesi',
    name: 'Sakarya Üniversitesi',
    shortName: 'SAÜ',
    city: 'Sakarya',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.742,
        longitude: 30.3327,
        radiusMeters: 1100,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'samsun_universitesi',
    name: 'Samsun Üniversitesi',
    city: 'Samsun',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.51492,
        longitude: 36.10972,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sanko_universitesi',
    name: 'Sanko Üniversitesi',
    city: 'Gaziantep',
    type: UniversityType.vakif,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.07243,
        longitude: 37.36783,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'selcuk_universitesi',
    name: 'Selçuk Üniversitesi',
    shortName: 'SÜ',
    city: 'Konya',
    type: UniversityType.devlet,
    brandColorHex: '#0072BC',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.0218,
        longitude: 32.5106,
        radiusMeters: 1500,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'siirt_universitesi',
    name: 'Siirt Üniversitesi',
    city: 'Siirt',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.93611,
        longitude: 41.94036,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sinop_universitesi',
    name: 'Sinop Üniversitesi',
    city: 'Sinop',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 42.00802,
        longitude: 35.0904,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sivas_bilim_ve_teknoloji_universitesi',
    name: 'Sivas Bilim ve Teknoloji Üniversitesi',
    city: 'Sivas',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.72581,
        longitude: 36.98903,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sivas_cumhuriyet_universitesi',
    name: 'Sivas Cumhuriyet Üniversitesi',
    city: 'Sivas',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.7082,
        longitude: 37.0228,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'suleyman_demirel_universitesi',
    name: 'Süleyman Demirel Üniversitesi',
    shortName: 'SDÜ',
    city: 'Isparta',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.8294,
        longitude: 30.5262,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'sirnak_universitesi',
    name: 'Şırnak Üniversitesi',
    city: 'Şırnak',
    type: UniversityType.devlet,
    brandColorHex: '#0D9488',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 37.50257,
        longitude: 42.42654,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'tarsus_universitesi',
    name: 'Tarsus Üniversitesi',
    city: 'Mersin',
    type: UniversityType.devlet,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.95493,
        longitude: 34.8494,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ted_universitesi',
    name: 'TED Üniversitesi',
    shortName: 'TEDÜ',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#003366',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.9235,
        longitude: 32.8617,
        radiusMeters: 320,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'tekirdag_namik_kemal_universitesi',
    name: 'Tekirdağ Namık Kemal Üniversitesi',
    city: 'Tekirdağ',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9935,
        longitude: 27.58347,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'tobb_ekonomi_ve_teknoloji_universitesi',
    name: 'TOBB Ekonomi ve Teknoloji Üniversitesi',
    shortName: 'TOBB ETÜ',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#003A70',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.9219,
        longitude: 32.7995,
        radiusMeters: 550,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'tokat_gaziosmanpasa_universitesi',
    name: 'Tokat Gaziosmanpaşa Üniversitesi',
    city: 'Tokat',
    type: UniversityType.devlet,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.3281,
        longitude: 36.4806,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'toros_universitesi',
    name: 'Toros Üniversitesi',
    city: 'Mersin',
    type: UniversityType.vakif,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 36.79186,
        longitude: 34.59517,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'trabzon_universitesi',
    name: 'Trabzon Üniversitesi',
    city: 'Trabzon',
    type: UniversityType.devlet,
    brandColorHex: '#B91C1C',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.0103,
        longitude: 39.6098,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'trakya_universitesi',
    name: 'Trakya Üniversitesi',
    city: 'Edirne',
    type: UniversityType.devlet,
    brandColorHex: '#004B87',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.6442,
        longitude: 26.6156,
        radiusMeters: 1200,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'turk_hava_kurumu_universitesi',
    name: 'Türk Hava Kurumu Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.94593,
        longitude: 32.68974,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'turk_alman_universitesi',
    name: 'Türk-Alman Üniversitesi',
    shortName: 'TAÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#006B8F',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.1066,
        longitude: 29.1049,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ufuk_universitesi',
    name: 'Ufuk Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#16A34A',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.8268,
        longitude: 32.72977,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'usak_universitesi',
    name: 'Uşak Üniversitesi',
    city: 'Uşak',
    type: UniversityType.devlet,
    brandColorHex: '#DC2626',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.67436,
        longitude: 29.33072,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'uskudar_universitesi',
    name: 'Üsküdar Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#009CA6',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Merkez',
        latitude: 41.0229,
        longitude: 29.0398,
        radiusMeters: 280,
      ),
      UniversityCampus(
        name: 'Çarşı',
        latitude: 41.0241,
        longitude: 29.0175,
        radiusMeters: 260,
      ),
      UniversityCampus(
        name: 'NP Sağlık',
        latitude: 41.0282,
        longitude: 29.1157,
        radiusMeters: 360,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'van_yuzuncu_yil_universitesi',
    name: 'Van Yüzüncü Yıl Üniversitesi',
    city: 'Van',
    type: UniversityType.devlet,
    brandColorHex: '#0284C7',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.5701,
        longitude: 43.2874,
        radiusMeters: 1300,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'yalova_universitesi',
    name: 'Yalova Üniversitesi',
    city: 'Yalova',
    type: UniversityType.devlet,
    brandColorHex: '#0EA5E9',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.65267,
        longitude: 29.21967,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'yasar_universitesi',
    name: 'Yaşar Üniversitesi',
    city: 'İzmir',
    type: UniversityType.vakif,
    brandColorHex: '#005DAA',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 38.4547,
        longitude: 27.2025,
        radiusMeters: 420,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'yeditepe_universitesi',
    name: 'Yeditepe Üniversitesi',
    city: 'İstanbul',
    type: UniversityType.vakif,
    brandColorHex: '#0055A5',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 40.9718,
        longitude: 29.1522,
        radiusMeters: 850,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'ytu',
    name: 'Yıldız Teknik Üniversitesi',
    shortName: 'YTÜ',
    city: 'İstanbul',
    type: UniversityType.devlet,
    brandColorHex: '#1B2A6B',
    pilotThemeKey: 'uni_ytu',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: 'Davutpaşa',
        latitude: 41.0255,
        longitude: 28.8894,
        radiusMeters: 1100,
      ),
      UniversityCampus(
        name: 'Yıldız',
        latitude: 41.0518,
        longitude: 29.0102,
        radiusMeters: 420,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'yozgat_bozok_universitesi',
    name: 'Yozgat Bozok Üniversitesi',
    city: 'Yozgat',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.7749,
        longitude: 34.7979,
        radiusMeters: 650,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'yuksek_ihtisas_universitesi',
    name: 'Yüksek İhtisas Üniversitesi',
    city: 'Ankara',
    type: UniversityType.vakif,
    brandColorHex: '#D97706',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 39.97932,
        longitude: 32.6545,
        radiusMeters: 380,
      ),
    ],
  ),
  TurkishUniversity(
    id: 'zonguldak_bulent_ecevit_universitesi',
    name: 'Zonguldak Bülent Ecevit Üniversitesi',
    shortName: 'BEÜN',
    city: 'Zonguldak',
    type: UniversityType.devlet,
    brandColorHex: '#1D63B8',
    campuses: <UniversityCampus>[
      UniversityCampus(
        name: '',
        latitude: 41.45139,
        longitude: 31.76222,
        radiusMeters: 650,
      ),
    ],
  ),
];

final Map<String, TurkishUniversity> _kUniById = <String, TurkishUniversity>{
  for (final TurkishUniversity u in kTurkishUniversities) u.id: u,
};

TurkishUniversity? universityById(String? id) =>
    (id == null || id.isEmpty) ? null : _kUniById[id];

String _foldTr(String raw) {
  final StringBuffer sb = StringBuffer();
  for (final int r in raw.runes) {
    final String ch = String.fromCharCode(r);
    sb.write(switch (ch) {
      'İ' || 'I' || 'ı' => 'i',
      'Ş' || 'ş' => 's',
      'Ğ' || 'ğ' => 'g',
      'Ü' || 'ü' => 'u',
      'Ö' || 'ö' => 'o',
      'Ç' || 'ç' => 'c',
      'Â' || 'â' => 'a',
      'Î' || 'î' => 'i',
      'Û' || 'û' => 'u',
      _ => ch.toLowerCase(),
    });
  }
  return sb.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// 208 üniversite arasında Türkçe karakter duyarsız, ad/kısaltma/şehir/kampüs araması.
List<TurkishUniversity> searchTurkishUniversities(String query) {
  final String q = _foldTr(query);
  if (q.isEmpty) return kTurkishUniversities;
  final List<TurkishUniversity> exactShort = <TurkishUniversity>[];
  final List<TurkishUniversity> prefix = <TurkishUniversity>[];
  final List<TurkishUniversity> rest = <TurkishUniversity>[];
  for (final TurkishUniversity u in kTurkishUniversities) {
    final String n = _foldTr(u.name);
    final String s = _foldTr(u.shortName);
    final String c = _foldTr(u.city);
    if (s.isNotEmpty && s == q) {
      exactShort.add(u);
    } else if (n.startsWith(q) || (s.isNotEmpty && s.startsWith(q))) {
      prefix.add(u);
    } else if (n.contains(q) ||
        c.contains(q) ||
        u.campuses.any((UniversityCampus cp) => _foldTr(cp.name).contains(q))) {
      rest.add(u);
    }
  }
  return <TurkishUniversity>[...exactShort, ...prefix, ...rest];
}

double _haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  const double r = 6371000.0;
  final double dLat = (lat2 - lat1) * math.pi / 180.0;
  final double dLng = (lng2 - lng1) * math.pi / 180.0;
  final double a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180.0) *
          math.cos(lat2 * math.pi / 180.0) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// v7.1.3: kampüs anahtarı (`id#sıra`) → üniversite + kampüs.
final Map<String, (TurkishUniversity, UniversityCampus)> _campusByKey =
    <String, (TurkishUniversity, UniversityCampus)>{
      for (final TurkishUniversity u in kTurkishUniversities)
        for (int i = 0; i < u.campuses.length; i++)
          '${u.id}#$i': (u, u.campuses[i]),
    };

/// v7.1.3: sınırı olmayan kampüsler için (merkez + yarıçap) ızgara dizini.
/// Sınırlar yüklenince bir kez yeniden kurulur.
Map<int, List<(TurkishUniversity, UniversityCampus)>>? _radiusGrid;
bool _radiusGridWithShapes = false;

Map<int, List<(TurkishUniversity, UniversityCampus)>> _radiusIndex() {
  final CampusBoundaries b = CampusBoundaries.instance;
  if (_radiusGrid != null && _radiusGridWithShapes == b.isLoaded) {
    return _radiusGrid!;
  }
  final Map<int, List<(TurkishUniversity, UniversityCampus)>> grid =
      <int, List<(TurkishUniversity, UniversityCampus)>>{};
  for (final TurkishUniversity u in kTurkishUniversities) {
    for (int i = 0; i < u.campuses.length; i++) {
      if (b.hasShape(u.id, i)) continue;
      final UniversityCampus cp = u.campuses[i];
      final double dLat = cp.radiusMeters / 111320.0;
      final double dLng =
          cp.radiusMeters /
          (111320.0 * math.cos(cp.latitude * math.pi / 180.0).abs());
      for (final int cell in campusCellsForBox(
        cp.latitude - dLat,
        cp.latitude + dLat,
        cp.longitude - dLng,
        cp.longitude + dLng,
      )) {
        (grid[cell] ??= <(TurkishUniversity, UniversityCampus)>[]).add((u, cp));
      }
    }
  }
  _radiusGridWithShapes = b.isLoaded;
  return _radiusGrid = grid;
}

/// Verilen konum Türkiye'deki 208 üniversitenin herhangi bir kampüsünün içindeyse döner.
///
/// v7.1.3: önce gerçek kampüs sınırı (OpenStreetMap çokgeni), bulunamayan kampüslerde eski
/// merkez + yarıçap. İkisi de ızgara dizininden gelir; bütün kampüsler tek tek dolaşılmaz
/// (ayrıntı: campus_boundaries.dart).
///
/// [preferredUniversityId]: Ortak/çakışan kampüslerde (örn. Boğaziçi ve Marmara'nın
/// paylaştığı Anadolu Hisarı Kampüsü) kullanıcının kendi okulu eşleşiyorsa önceliklidir;
/// başka bir üniversitenin öğrencisiyse eşit mesafede varsayılan olarak listede önde
/// olan Boğaziçi (BOUN) seçilir.
CampusHit? detectTurkishCampus(
  double latitude,
  double longitude, {
  String? preferredUniversityId,
}) {
  // Türkiye sınır kutusu hızlı elemesi (yurt dışında 0.001 ms'de döner).
  if (latitude < 35.4 ||
      latitude > 42.6 ||
      longitude < 25.4 ||
      longitude > 45.2) {
    return null;
  }
  final String? pref = preferredUniversityId?.trim();
  CampusHit? preferredBest;
  CampusHit? best;
  void consider(TurkishUniversity u, UniversityCampus cp, double dist) {
    final CampusHit hit = CampusHit(
      university: u,
      campus: cp,
      distanceMeters: dist,
    );
    if (pref != null && pref.isNotEmpty && u.id == pref) {
      if (preferredBest == null || dist < preferredBest!.distanceMeters) {
        preferredBest = hit;
      }
    }
    if (best == null || dist < best!.distanceMeters) best = hit;
  }

  // 1) Gerçek sınır: hücredeki adaylar → kutu → dilim (binary search) → ışın testi.
  final CampusBoundaries boundaries = CampusBoundaries.instance;
  if (boundaries.isLoaded) {
    for (final CampusShape shape in boundaries.candidatesAt(
      latitude,
      longitude,
    )) {
      if (!shape.contains(latitude, longitude)) continue;
      final (TurkishUniversity, UniversityCampus)? ref =
          _campusByKey[shape.key];
      if (ref == null) continue;
      consider(
        ref.$1,
        ref.$2,
        _haversineMeters(
          latitude,
          longitude,
          ref.$2.latitude,
          ref.$2.longitude,
        ),
      );
    }
    if (best != null) return preferredBest ?? best;
  }

  // 2) Sınırı olmayan kampüsler: merkez + yarıçap (yine yalnız bu hücredekiler).
  final List<(TurkishUniversity, UniversityCampus)> near =
      _radiusIndex()[campusCellKey(latitude, longitude)] ??
      const <(TurkishUniversity, UniversityCampus)>[];
  for (final (TurkishUniversity, UniversityCampus) e in near) {
    final UniversityCampus cp = e.$2;
    final double dist = _haversineMeters(
      latitude,
      longitude,
      cp.latitude,
      cp.longitude,
    );
    if (dist <= cp.radiusMeters) consider(e.$1, cp, dist);
  }
  return preferredBest ?? best;
}
