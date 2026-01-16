class CurriculumData {
  // --- YKS (TYT) ---
  static const Map<String, List<String>> tyt = {
    'Türkçe': [
      'Sözcükte Anlam',
      'Cümlede Anlam',
      'Paragraf',
      'Anlatım Biçimleri',
      'Sözel Mantık',
      'Dil Bilgisi',
    ],
    'Matematik': [
      'Temel Kavramlar',
      'Sayı Basamakları',
      'Bölme ve Bölünebilme',
      'EBOB – EKOK',
      'Rasyonel Sayılar',
      'Üslü Sayılar',
      'Köklü Sayılar',
      'Denklemler',
      'Oran – Orantı',
      'Yüzde',
      'Problemler (Sayı, Yaş, İşçi, Hareket)',
      'Grafikler',
      'Kümeler',
      'Mantık',
    ],
    'Geometri': [
      'Açılar',
      'Üçgenler',
      'Dörtgenler',
      'Çokgenler',
      'Çember ve Daire',
      'Analitik Geometri',
    ],
    'Fizik': [
      'Fizik Bilimi',
      'Madde ve Özellikleri',
      'Hareket ve Kuvvet',
      'Enerji',
      'Isı ve Sıcaklık',
      'Elektrik',
      'Optik',
    ],
    'Kimya': [
      'Kimya Bilimi',
      'Atom ve Periyodik Sistem',
      'Kimyasal Türler',
      'Maddenin Halleri',
      'Karışımlar',
      'Kimyasal Tepkimeler',
      'Asit – Baz – Tuz',
    ],
    'Biyoloji': [
      'Canlıların Ortak Özellikleri',
      'Hücre',
      'Canlıların Sınıflandırılması',
      'Ekosistem',
      'Kalıtım',
    ],
    'Tarih': [
      'Tarih Bilimi',
      'İlk Çağ Uygarlıkları',
      'İslamiyet Öncesi Türk Tarihi',
      'İslam Tarihi',
      'Osmanlı Tarihi',
      'Kurtuluş Savaşı',
    ],
    'Coğrafya': [
      'Coğrafya Bilimi',
      'Türkiye Fiziki Coğrafyası',
      'İklim',
      'Harita Bilgisi',
      'Nüfus',
    ],
    'Felsefe': ['Felsefe', 'Bilgi', 'Ahlak', 'Din'],
    'Din Kültürü': ['İnanınç', 'İbadet', 'Ahlak', 'Hz. Muhammed', 'Kur’an'],
  };

  // --- YKS (YDT) ---
  static const Map<String, List<String>> ydt = {
    'Kelime Bilgisi': ['Kelime Çalışması'],
    'Dil Bilgisi': ['Tenses', 'Modals', 'Passive', 'Conjunctions'],
    'Çeviri': ['İngilizce - Türkçe Çeviri', 'Türkçe - İngilizce Çeviri'],
    'Paragraf': ['Paragraf Okuma ve Anlama'],
    'Diyalog': ['Diyalog Tamamlama'],
    'Anlam Bütünlüğü': ['Anlam Akışını Bozan Cümle'],
  };

  // --- AYT (Sayısal) ---
  static const Map<String, List<String>> aytSayisal = {
    'Matematik': [
      'Fonksiyonlar',
      'Polinomlar',
      'Denklemler',
      'Permütasyon – Kombinasyon',
      'Olasılık',
      'Logaritma',
      'Trigonometri',
      'Diziler',
      'Limit',
      'Türev',
      'İntegral',
    ],
    'Geometri': [
      'Üçgenler',
      'Dörtgenler',
      'Çember ve Daire',
      'Katı Cisimler',
      'Analitik Geometri',
    ],
    'Fizik': [
      'Vektörler',
      'Kuvvet ve Hareket',
      'Elektrik ve Manyetizma',
      'Dalgalar',
      'Modern Fizik',
    ],
    'Kimya': [
      'Kimyasal Hesaplamalar',
      'Gazlar',
      'Çözeltiler',
      'Tepkime Hızı',
      'Kimyasal Denge',
      'Elektrokimya',
      'Organik Kimya',
    ],
    'Biyoloji': [
      'Hücre Bölünmeleri',
      'Kalıtım',
      'Protein Sentezi',
      'Fotosentez ve Solunum',
      'Bitki Biyolojisi',
      'İnsan Fizyolojisi',
      'Evrim',
    ],
  };

  // --- AYT (Eşit Ağırlık) ---
  static const Map<String, List<String>> aytEsitAgirlik = {
    'Matematik': [
      'Fonksiyonlar',
      'Polinomlar',
      'Olasılık',
      'Trigonometri',
      'Limit',
      'Türev',
      'İntegral',
    ],
    'Türk Dili ve Edebiyatı': [
      'Anlam Bilgisi',
      'Şiir',
      'Roman',
      'Hikâye',
      'Tiyatro',
      'Edebî Akımlar',
      'Cumhuriyet Dönemi',
    ],
    'Tarih – 1': ['Osmanlı Tarihi', 'İnkılap Tarihi', 'Çağdaş Türk Tarihi'],
    'Coğrafya – 1': ['Türkiye Coğrafyası', 'Ekonomi', 'Ulaşım'],
  };

  // --- AYT (Sözel) ---
  static const Map<String, List<String>> aytSozel = {
    'Türk Dili ve Edebiyatı': [
      'Şiir',
      'Roman',
      'Hikâye',
      'Tiyatro',
      'Edebî Akımlar',
    ],
    'Tarih – 1 & 2': [
      'Türk Tarihi',
      'Osmanlı Tarihi',
      'İnkılap',
      'Dünya Tarihi',
    ],
    'Coğrafya – 1 & 2': ['Türkiye Coğrafyası', 'Dünya Coğrafyası'],
    'Felsefe Grubu': ['Psikoloji', 'Sosyoloji', 'Mantık'],
    'Din Kültürü': ['İslam Düşüncesi', 'Güncel Dini Konular'],
  };

  // --- KPSS (Lisans - Genel Yetenek) ---
  static const Map<String, List<String>> kpssLisansGy = {
    'Türkçe': [
      'Sözcükte Anlam',
      'Cümlede Anlam',
      'Paragraf',
      'Dil Bilgisi',
      'Anlatım Bozuklukları',
      'Yazım Kuralları',
      'Noktalama İşaretleri',
      'Sözel Mantık',
    ],
    'Matematik': [
      'Temel Matematik',
      'Sayılar',
      'Problemler',
      'Oran – Yüzde',
      'Grafik – Tablo',
      'Mantık',
    ],
  };

  // --- KPSS (Lisans - Genel Kültür) ---
  static const Map<String, List<String>> kpssLisansGk = {
    'Tarih': [
      'İslamiyet Öncesi Türk Tarihi',
      'Türk-İslam Devletleri',
      'Osmanlı Devleti',
      'Kurtuluş Savaşı',
      'Atatürk İlke ve İnkılapları',
      'Türkiye Cumhuriyeti',
      'Çağdaş Dünya Tarihi',
    ],
    'Coğrafya': [
      'Türkiye Fiziki Coğrafyası',
      'Türkiye Beşeri Coğrafyası',
      'Türkiye Ekonomik Coğrafyası',
      'Türkiye’nin Kaynakları',
    ],
    'Vatandaşlık': [
      'Anayasa',
      'Yasama',
      'Yürütme',
      'Yargı',
      'İdarenin Bütünlüğü',
    ],
    'Güncel Bilgiler': ['Türkiye Gündemi', 'Uluslararası Gelişmeler'],
  };

  // --- KPSS (Ön Lisans - Genel Yetenek) ---
  static const Map<String, List<String>> kpssOnLisansGy = {
    'Türkçe': [
      'Sözcükte Anlam',
      'Cümlede Anlam',
      'Paragraf',
      'Anlatım Bozuklukları',
      'Yazım Kuralları',
      'Noktalama İşaretleri',
      'Sözel Mantık',
    ],
    'Matematik': [
      'Temel İşlemler',
      'Sayılar',
      'Problemler',
      'Oran – Yüzde',
      'Grafik – Tablo',
      'Mantık',
    ],
  };

  // --- KPSS (Ön Lisans - Genel Kültür) ---
  static const Map<String, List<String>> kpssOnLisansGk = {
    'Tarih': [
      'İslamiyet Öncesi Türkler',
      'Türk-İslam Devletleri',
      'Osmanlı Devleti',
      'Kurtuluş Savaşı',
      'Atatürk İlke ve İnkılapları',
    ],
    'Coğrafya': [
      'Türkiye Fiziki Coğrafyası',
      'Türkiye Beşeri Coğrafyası',
      'Türkiye Ekonomik Coğrafyası',
      'Harita Bilgisi',
    ],
    'Vatandaşlık': [
      'Anayasa',
      'Temel Hak ve Özgürlükler',
      'Yasama',
      'Yürütme',
      'Yargı',
    ],
    'Güncel Bilgiler': ['Türkiye Gündemi', 'Dünya Gündemi'],
  };

  // --- LGS (Standard 1st and 2nd Sessions) ---
  static const Map<String, List<String>> lgsSession1 = {
    'Türkçe': [
      'Sözcükte Anlam',
      'Cümlede Anlam',
      'Paragraf',
      'Yazım ve Noktalama',
      'Dil Bilgisi',
    ],
    'İnkılap Tarihi': [
      'Bir Kahraman Doğuyor',
      'Milli Uyanış',
      'Ya İstiklal Ya Ölüm',
      'Atatürkçülük',
    ],
    'Din Kültürü': [
      'Kader İnancı',
      'Zekat ve Sadaka',
      'Din ve Hayat',
      'Hz. Muhammed',
      'Kur’an-ı Kerim',
    ],
    'Yabancı Dil (İngilizce)': [
      'Friendship',
      'Teen Life',
      'In the Kitchen',
      'On the Phone',
      'The Internet',
      'Adventures',
      'Tourism',
      'Chores',
      'Science',
      'Natural Forces',
    ],
  };

  static const Map<String, List<String>> lgsSession2 = {
    'Matematik': [
      'Çarpanlar ve Katlar',
      'Üslü İfadeler',
      'Kareköklü İfadeler',
      'Veri Analizi',
      'Basit Olayların Olma Olasılığı',
      'Cebirsel İfadeler',
      'Doğrusal Denklemler',
      'Eşitsizlikler',
      'Üçgenler',
      'Eşlik ve Benzerlik',
      'Dönüşüm Geometrisi',
      'Geometrik Cisimler',
    ],
    'Fen Bilimleri': [
      'Mevsimler ve İklim',
      'DNA ve Genetik Kod',
      'Basınç',
      'Madde ve Endüstri',
      'Basit Makineler',
      'Enerji Dönüşümleri',
      'Elektrik Yükleri',
    ],
  };

  // Helper method for startup logic
  static Map<String, List<String>> getBySessionTitle(String title) {
    switch (title) {
      case 'Sözel Bölüm (1. Oturum)':
        return lgsSession1;
      case 'Sayısal Bölüm (2. Oturum)':
        return lgsSession2;
      case 'TYT':
        return tyt;
      case 'YDT':
        return ydt;
      case 'AYT Sayısal':
        return aytSayisal;
      case 'AYT Eşit Ağırlık':
        return aytEsitAgirlik;
      case 'AYT Sözel':
        return aytSozel;
      case 'KPSS LİSANS - Genel Yetenek':
        return kpssLisansGy;
      case 'KPSS LİSANS - Genel Kültür':
        return kpssLisansGk;
      case 'KPSS ÖN LİSANS - Genel Yetenek':
        return kpssOnLisansGy;
      case 'KPSS ÖN LİSANS - Genel Kültür':
        return kpssOnLisansGk;
      default:
        // Default to empty if not found, or maybe just return empty map
        return {};
    }
  }
}
