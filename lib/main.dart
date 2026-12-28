import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'giris_sayfasi.dart';
import 'harita_sayfasi.dart';
import 'profil_sayfasi.dart';
import 'mesajlasma_sayfasi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://lgolnwtzcrededlhhged.supabase.co',
    publishableKey: 'sb_publishable_lYm3nYdbFo1O9yk7yg7vCA_e4Oq7Dyw',
  );
  runApp(const KayipEsyaApp());
}

class KayipEsyaApp extends StatelessWidget {
  const KayipEsyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MAKÜ Kayıp Eşya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: morRengi),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const AnaSayfa(),
    );
  }
}

// Sayfalar arasında yumuşak geçiş (solma + hafif kayma)
Route<T> yumusakGecis<T>(Widget sayfa) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animasyon, ikinci) => sayfa,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animasyon, ikinci, child) {
      final egri = CurvedAnimation(
        parent: animasyon,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: egri,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(egri),
          child: child,
        ),
      );
    },
  );
}

// Giriş yapılmamışsa giriş ekranını açar. Giriş yapıldıysa true döner.
Future<bool> girisGerekli(BuildContext context) async {
  if (Supabase.instance.client.auth.currentSession != null) return true;
  final sonuc = await Navigator.push<bool>(
    context,
    yumusakGecis<bool>(const GirisSayfasi()),
  );
  return sonuc == true;
}

// ---------------------------------------------------------------
// RENKLER VE VERİLER
// ---------------------------------------------------------------

// DİKKAT: Bu mor yaklaşık bir renktir. MAKÜ'nün resmi renk kodunu
// (Görsel Kimlik Kılavuzu'ndan) bulunca sadece bu üç satırı değiştir.
const Color morRengi = Color(0xFF5B2A86);
const Color morKoyu = Color(0xFF3B1A5C);
const Color morAcik = Color(0xFF8E5CC9);

const Color kayipRengi = Color(0xFFE5486A);
const Color bulunduRengi = Color(0xFF0E9F8E);
const Color cizgiRengi = Color(0xFFE8E2EF);

const List<String> kategoriler = [
  'Telefon',
  'Cüzdan',
  'Anahtar',
  'Çanta',
  'Giyim',
  'Kitap',
  'Diğer',
];

const Map<String, IconData> kategoriIkonlari = {
  'Telefon': Icons.smartphone,
  'Cüzdan': Icons.account_balance_wallet,
  'Anahtar': Icons.vpn_key,
  'Çanta': Icons.backpack,
  'Giyim': Icons.checkroom,
  'Kitap': Icons.menu_book,
  'Diğer': Icons.category,
};

// Fotoğrafı olmayan ilanlarda kategoriye göre görünen renk geçişleri
const Map<String, List<Color>> kategoriRenkleri = {
  'Telefon': [morRengi, morAcik],
  'Cüzdan': [Color(0xFFFF8A65), Color(0xFFFF5C7A)],
  'Anahtar': [Color(0xFFFFB74D), Color(0xFFFF8A65)],
  'Çanta': [Color(0xFF16B8A6), Color(0xFF3B9BD6)],
  'Giyim': [Color(0xFFAB47BC), Color(0xFF7E57C2)],
  'Kitap': [Color(0xFF3B82F6), Color(0xFF7C9CF8)],
  'Diğer': [Color(0xFF8E9AAF), morAcik],
};

const List<String> renkler = [
  'Siyah',
  'Beyaz',
  'Gri',
  'Mavi',
  'Kırmızı',
  'Yeşil',
  'Sarı',
  'Kahverengi',
  'Diğer',
];

// Kampüs yerlerini harita adımında birlikte netleştireceğiz
const List<String> yerler = [
  'Kütüphane',
  'Kantin',
  'A Blok',
  'B Blok',
  'Fakülte binası',
  'Derslik',
  'Yurt',
  'Spor salonu',
  'Otopark',
  'Diğer',
];

const List<String> aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

String tarihYaz(DateTime t) => '${t.day} ${aylar[t.month - 1]}';

class Ilan {
  final String? id;
  final String? userId;
  final String baslik;
  final String kategori;
  final String renk;
  final String yer;
  final String aciklama;
  final String dogrulamaSorusu;
  final DateTime tarih;
  final bool kayipMi; // true: kayıp, false: bulundu
  final String? fotoUrl;
  final double? enlem;
  final double? boylam;
  bool teslimEdildi;

  Ilan({
    this.id,
    this.userId,
    required this.baslik,
    required this.kategori,
    required this.renk,
    required this.yer,
    required this.aciklama,
    required this.tarih,
    required this.kayipMi,
    this.dogrulamaSorusu = '',
    this.fotoUrl,
    this.enlem,
    this.boylam,
    this.teslimEdildi = false,
  });

  // Veritabanından gelen satırı Ilan'a çevirir
  factory Ilan.fromMap(Map<String, dynamic> m) {
    return Ilan(
      id: m['id'] as String?,
      userId: m['user_id'] as String?,
      baslik: m['baslik'] as String,
      kategori: m['kategori'] as String,
      renk: m['renk'] as String,
      yer: m['yer'] as String,
      aciklama: (m['aciklama'] ?? '') as String,
      dogrulamaSorusu: (m['dogrulama_sorusu'] ?? '') as String,
      tarih: DateTime.parse(m['tarih'] as String),
      kayipMi: m['kayip_mi'] as bool,
      fotoUrl: m['foto_url'] as String?,
      enlem: (m['enlem'] as num?)?.toDouble(),
      boylam: (m['boylam'] as num?)?.toDouble(),
      teslimEdildi: (m['teslim_edildi'] ?? false) as bool,
    );
  }

  // Ilan'ı veritabanına yazılacak hale çevirir
  Map<String, dynamic> toMap() {
    return {
      'baslik': baslik,
      'kategori': kategori,
      'renk': renk,
      'yer': yer,
      'aciklama': aciklama,
      'dogrulama_sorusu': dogrulamaSorusu,
      'tarih': tarih.toIso8601String().substring(0, 10),
      'kayip_mi': kayipMi,
      'foto_url': fotoUrl,
      'enlem': enlem,
      'boylam': boylam,
      'teslim_edildi': teslimEdildi,
    };
  }
}

Color durumRengi(Ilan ilan) {
  if (ilan.teslimEdildi) return Colors.grey;
  return ilan.kayipMi ? kayipRengi : bulunduRengi;
}

String durumYazisi(Ilan ilan) {
  if (ilan.teslimEdildi) return 'Teslim edildi';
  return ilan.kayipMi ? 'Kayıp' : 'Bulundu';
}

// ---------------------------------------------------------------
// ORTAK PARÇALAR
// ---------------------------------------------------------------

// İçeriği ortalar ve sitede çok genişlemesini engeller
class Ortala extends StatelessWidget {
  final Widget child;
  final double genislik;

  const Ortala({super.key, required this.child, this.genislik = 1100});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: genislik),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: child,
        ),
      ),
    );
  }
}

// Ekranda belirirken yumuşakça solarak yukarı kayar
class Belirme extends StatelessWidget {
  final Widget child;
  final int sira;

  const Belirme({super.key, required this.child, this.sira = 0});

  @override
  Widget build(BuildContext context) {
    final k = sira > 8 ? 8 : sira;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + k * 80),
      curve: Curves.easeOutCubic,
      builder: (context, v, c) {
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: c),
        );
      },
      child: child,
    );
  }
}

// MAKÜ logosu. assets/logo.png varsa onu, yoksa yazılı rozeti gösterir.
class MakuLogo extends StatelessWidget {
  final double yukseklik;

  const MakuLogo({super.key, this.yukseklik = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Image.asset(
        'assets/logo.png',
        height: yukseklik,
        errorBuilder: (context, hata, iz) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Text(
            'MAKÜ',
            style: TextStyle(
              color: morRengi,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

// Bölüm başlığı: küçük, büyük harfli, gri
Widget bolumEtiketi(String yazi) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      yazi.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: Colors.black54,
      ),
    ),
  );
}

// Kutu yerine yazı: seçili olanın altı mor çizgili sekme satırı
class SekmeSatiri extends StatelessWidget {
  final List<String> etiketler;
  final int secili;
  final ValueChanged<int> onChanged;
  final bool kaydir;

  const SekmeSatiri({
    super.key,
    required this.etiketler,
    required this.secili,
    required this.onChanged,
    this.kaydir = false,
  });

  Widget _oge(int i) {
    final aktif = i == secili;
    return InkWell(
      onTap: () => onChanged(i),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: aktif ? morRengi : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          etiketler[i],
          style: TextStyle(
            fontSize: 14,
            fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
            color: aktif ? morRengi : Colors.black54,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kaydir) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < etiketler.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 22),
                child: _oge(i),
              ),
          ],
        ),
      );
    }
    return Wrap(
      spacing: 22,
      runSpacing: 4,
      children: [for (var i = 0; i < etiketler.length; i++) _oge(i)],
    );
  }
}

// Durumu renkli nokta ve yazıyla gösterir
class DurumNoktasi extends StatelessWidget {
  final Ilan ilan;
  final double boyut;

  const DurumNoktasi({super.key, required this.ilan, this.boyut = 13});

  @override
  Widget build(BuildContext context) {
    final renk = durumRengi(ilan);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          durumYazisi(ilan),
          style: TextStyle(
            fontSize: boyut,
            fontWeight: FontWeight.w700,
            color: renk,
          ),
        ),
      ],
    );
  }
}

// Fotoğraf varsa onu, yoksa kategoriye göre renkli bir görsel gösterir
class IlanGorseli extends StatelessWidget {
  final Ilan ilan;
  final double ikonBoyutu;

  const IlanGorseli({super.key, required this.ilan, this.ikonBoyutu = 56});

  @override
  Widget build(BuildContext context) {
    final renkler =
        kategoriRenkleri[ilan.kategori] ?? kategoriRenkleri['Diğer']!;
    final yedek = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: renkler,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          kategoriIkonlari[ilan.kategori] ?? Icons.category,
          size: ikonBoyutu,
          color: Colors.white70,
        ),
      ),
    );

    final foto = ilan.fotoUrl;
    if (foto == null || foto.isEmpty) return yedek;
    return Image.network(
      foto,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, hata, iz) => yedek,
    );
  }
}

// ---------------------------------------------------------------
// ANA SAYFA
// ---------------------------------------------------------------

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  List<Ilan> _ilanlar = [];
  bool _yukleniyor = true;
  String? _yukleHatasi;
  StreamSubscription<AuthState>? _authAbonelik;

  String _arama = '';
  String? _kategori; // null: hepsi
  int _sekme = 0; // 0: tümü, 1: kayıp, 2: bulundu
  bool _haritada = false; // false: liste, true: harita

  // Filtre paneli
  String? _renkFiltre;
  String? _yerFiltre;
  int _tarihGun = 0; // 0: hepsi, 7: son 7 gün, 30: son 30 gün
  bool _teslimGizle = false;

  int get _filtreSayisi =>
      (_renkFiltre != null ? 1 : 0) +
      (_yerFiltre != null ? 1 : 0) +
      (_tarihGun != 0 ? 1 : 0) +
      (_teslimGizle ? 1 : 0);

  @override
  void initState() {
    super.initState();
    _authAbonelik = Supabase.instance.client.auth.onAuthStateChange.listen((veri) {
      if (!mounted) return;
      setState(() {}); // giriş/çıkışta başlıktaki butonu yenile
      // Şifre yenileme linkinden gelindiyse yeni şifre sayfasını aç
      if (veri.event == AuthChangeEvent.passwordRecovery) {
        Navigator.push<void>(
          context,
          yumusakGecis<void>(const YeniSifreSayfasi()),
        );
      }
    });
    _yukle();
  }

  @override
  void dispose() {
    _authAbonelik?.cancel();
    super.dispose();
  }

  void _mesaj(String yazi) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(yazi)));
  }

  Future<void> _hataGoster(String baslik, Object hata) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(baslik),
        content: SelectableText('$hata'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  // İlanları Supabase'den çeker. sessiz: true ise yükleniyor simgesi gösterilmez.
  Future<void> _yukle({bool sessiz = false}) async {
    setState(() {
      if (!sessiz) _yukleniyor = true;
      _yukleHatasi = null;
    });
    try {
      final veri = await Supabase.instance.client
          .from('ilanlar')
          .select()
          .order('olusturma', ascending: false);
      final liste = <Ilan>[];
      for (final satir in veri) {
        liste.add(Ilan.fromMap(Map<String, dynamic>.from(satir)));
      }
      if (!mounted) return;
      setState(() {
        _ilanlar = liste;
        _yukleniyor = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _yukleniyor = false;
        _yukleHatasi = '$e';
      });
    }
  }

  List<Ilan> get _filtreli {
    return _ilanlar.where((ilan) {
      if (_sekme == 1 && !ilan.kayipMi) return false;
      if (_sekme == 2 && ilan.kayipMi) return false;
      if (_kategori != null && ilan.kategori != _kategori) return false;
      if (_renkFiltre != null && ilan.renk != _renkFiltre) return false;
      if (_yerFiltre != null && ilan.yer != _yerFiltre) return false;
      if (_tarihGun > 0 &&
          DateTime.now().difference(ilan.tarih).inDays > _tarihGun) {
        return false;
      }
      if (_teslimGizle && ilan.teslimEdildi) return false;
      if (_arama.isNotEmpty) {
        final aranan = _arama.toLowerCase();
        final metin =
            '${ilan.baslik} ${ilan.aciklama} ${ilan.renk} ${ilan.yer}'
                .toLowerCase();
        if (!metin.contains(aranan)) return false;
      }
      return true;
    }).toList();
  }

  // Bir kategorideki teslim edilmemiş ilan sayısı (null: hepsi)
  int _kategoriAdedi(String? kategori) {
    return _ilanlar
        .where((i) =>
            !i.teslimEdildi && (kategori == null || i.kategori == kategori))
        .length;
  }

  // Konumu işaretlenmiş ilanları harita noktalarına çevirir
  List<HaritaNoktasi> _noktalar(List<Ilan> liste) {
    final sonuc = <HaritaNoktasi>[];
    for (final ilan in liste) {
      final enlem = ilan.enlem;
      final boylam = ilan.boylam;
      if (enlem == null || boylam == null) continue;
      sonuc.add(
        HaritaNoktasi(
          konum: LatLng(enlem, boylam),
          renk: durumRengi(ilan),
          baslik: ilan.baslik,
          onTap: () => _detayAc(ilan),
        ),
      );
    }
    return sonuc;
  }

  Future<void> _ilanVer(bool kayipMi) async {
    // İlan vermek için giriş gerekir
    final girisVar = await girisGerekli(context);
    if (!girisVar || !mounted) return;

    final yeni = await Navigator.push<Ilan>(
      context,
      yumusakGecis<Ilan>(IlanOlusturSayfasi(kayipMi: kayipMi)),
    );
    if (!mounted || yeni == null) return;
    try {
      await Supabase.instance.client.from('ilanlar').insert(yeni.toMap());
      await _yukle();
      if (!mounted) return;
      _mesaj('İlanın yayınlandı');
    } catch (e) {
      if (!mounted) return;
      await _hataGoster('İlan kaydedilemedi', e);
    }
  }

  Future<void> _detayAc(Ilan ilan) async {
    await Navigator.push<void>(
      context,
      yumusakGecis<void>(IlanDetaySayfasi(ilan: ilan)),
    );
    if (!mounted) return;
    _yukle(sessiz: true); // durum değiştiyse listeyi sessizce yenile
  }

  // Renk, yer, tarih filtrelerinin olduğu alt panel
  void _filtrePaneliAc() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            void degistir(VoidCallback islem) {
              setState(islem);
              setSheet(() {});
            }

            Widget secenekler(
              List<String> liste,
              String? secili,
              ValueChanged<String?> sec,
            ) {
              return SekmeSatiri(
                etiketler: ['Hepsi', ...liste],
                secili: secili == null ? 0 : liste.indexOf(secili) + 1,
                onChanged: (i) => sec(i == 0 ? null : liste[i - 1]),
              );
            }

            const tarihGunleri = [0, 7, 30];

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Filtrele',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => degistir(() {
                              _renkFiltre = null;
                              _yerFiltre = null;
                              _tarihGun = 0;
                              _teslimGizle = false;
                            }),
                            child: const Text('Temizle'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      bolumEtiketi('Renk'),
                      secenekler(
                        renkler,
                        _renkFiltre,
                        (v) => degistir(() => _renkFiltre = v),
                      ),
                      const SizedBox(height: 16),
                      bolumEtiketi('Yer'),
                      secenekler(
                        yerler,
                        _yerFiltre,
                        (v) => degistir(() => _yerFiltre = v),
                      ),
                      const SizedBox(height: 16),
                      bolumEtiketi('Tarih'),
                      SekmeSatiri(
                        etiketler: const ['Hepsi', 'Son 7 gün', 'Son 30 gün'],
                        secili: tarihGunleri.indexOf(_tarihGun),
                        onChanged: (i) =>
                            degistir(() => _tarihGun = tarihGunleri[i]),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Teslim edilenleri gizle'),
                        value: _teslimGizle,
                        onChanged: (v) => degistir(() => _teslimGizle = v),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Text('${_filtreli.length} ilanı göster'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _profilButonu() {
    final girisVar = Supabase.instance.client.auth.currentSession != null;
    if (!girisVar) {
      return TextButton.icon(
        onPressed: () => girisGerekli(context),
        icon: const Icon(Icons.login, color: Colors.white),
        label: const Text(
          'Giriş yap',
          style: TextStyle(color: Colors.white),
        ),
      );
    }
    return IconButton(
      tooltip: 'Profilim',
      icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
      onPressed: () => Navigator.push<void>(
        context,
        yumusakGecis<void>(const ProfilSayfasi()),
      ),
    );
  }

  Widget _daire(double boyut, int alfa) {
    return IgnorePointer(
      child: Container(
        width: boyut,
        height: boyut,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(alfa),
        ),
      ),
    );
  }

  Widget _baslikBolumu() {
    final dar = MediaQuery.of(context).size.width < 600;
    final aktif = _ilanlar.where((i) => !i.teslimEdildi).length;
    final teslim = _ilanlar.where((i) => i.teslimEdildi).length;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [morKoyu, morRengi, morAcik],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -70, right: -50, child: _daire(240, 28)),
          Positioned(top: 130, right: 90, child: _daire(90, 20)),
          Positioned(bottom: -90, left: -60, child: _daire(230, 18)),
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              bottom: 36,
            ),
            child: Ortala(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const MakuLogo(),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Kayıp Eşya',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Yenile',
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        onPressed: _yukle,
                      ),
                      const MesajButonu(),
                      _profilButonu(),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Belirme(
                    child: Text(
                      "MAKÜ'de kaybolan eşyalar\nsahiplerine ulaşsın.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: dar ? 30 : 42,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Belirme(
                    sira: 1,
                    child: Text('MAKÜ kampüsünde kaybolan ve bulunan eşyalar için ilan sitesi.'
                      ,
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Belirme(
                    sira: 2,
                    child: Text(
                      '$aktif aktif ilan  ·  $teslim teslim edildi',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _arama = v.trim()),
                            decoration: InputDecoration(
                              hintText: 'Eşya, renk veya yer ara...',
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: const Icon(Icons.search),
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 16,
                            ),
                          ),
                          onPressed: _filtrePaneliAc,
                          icon: const Icon(Icons.tune),
                          label: Text(
                            _filtreSayisi > 0
                                ? 'Filtrele ($_filtreSayisi)'
                                : 'Filtrele',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: morRengi,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                        ),
                        onPressed: () => _ilanVer(true),
                        icon: const Icon(Icons.search_off),
                        label: const Text(
                          'Kaybettim',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                        ),
                        onPressed: () => _ilanVer(false),
                        icon: const Icon(Icons.back_hand),
                        label: const Text(
                          'Buldum',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final liste = _filtreli;
    final noktalar = _noktalar(liste);

    final kategoriEtiketleri = [
      'Tümü (${_kategoriAdedi(null)})',
      for (final k in kategoriler) '$k (${_kategoriAdedi(k)})',
    ];
    final kategoriSecili =
        _kategori == null ? 0 : kategoriler.indexOf(_kategori!) + 1;

    Widget icerik;
    if (_yukleniyor) {
      icerik = const Padding(
        key: ValueKey('yukleniyor'),
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (liste.isEmpty) {
      icerik = const Padding(
        key: ValueKey('bos'),
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: Text(
            'Bu aramaya uygun ilan yok',
            style: TextStyle(color: Colors.black45, fontSize: 16),
          ),
        ),
      );
    } else if (_haritada) {
      icerik = Column(
        key: const ValueKey('harita'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TumIlanlarHaritasi(noktalar: noktalar),
          const SizedBox(height: 8),
          Text(
            '${noktalar.length} ilanın konumu işaretli. '
            'Pinlere dokunarak ilanı açabilirsin.',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      );
    } else {
      icerik = GridView.builder(
        key: const ValueKey('liste'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 560,
          mainAxisExtent: 113,
          crossAxisSpacing: 40,
          mainAxisSpacing: 0,
        ),
        itemCount: liste.length,
        itemBuilder: (context, i) => Belirme(
          key: ValueKey(liste[i].id ?? i),
          sira: i,
          child: IlanSatiri(ilan: liste[i], onTap: () => _detayAc(liste[i])),
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _baslikBolumu(),
          Ortala(
            child: Padding(
              padding: const EdgeInsets.only(top: 28, bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bolumEtiketi('Kategori'),
                  SekmeSatiri(
                    kaydir: true,
                    etiketler: kategoriEtiketleri,
                    secili: kategoriSecili,
                    onChanged: (i) => setState(
                      () => _kategori = i == 0 ? null : kategoriler[i - 1],
                    ),
                  ),
                  const Divider(height: 1, color: cizgiRengi),
                  const SizedBox(height: 22),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SekmeSatiri(
                          etiketler: const ['Tümü', 'Kayıp', 'Bulundu'],
                          secili: _sekme,
                          onChanged: (i) => setState(() => _sekme = i),
                        ),
                      ),
                      const SizedBox(width: 16),
                      SekmeSatiri(
                        etiketler: const ['Liste', 'Harita'],
                        secili: _haritada ? 1 : 0,
                        onChanged: (i) => setState(() => _haritada = i == 1),
                      ),
                    ],
                  ),
                  const Divider(height: 1, color: cizgiRengi),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      '${liste.length} ilan',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  if (_yukleHatasi != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      color: const Color(0xFFFFEBEE),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'İlanlar yüklenemedi',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(
                            _yukleHatasi!,
                            style: const TextStyle(fontSize: 12),
                          ),
                          TextButton(
                            onPressed: _yukle,
                            child: const Text('Tekrar dene'),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, if (current != null) current],
                      ),
                      child: icerik,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Center(
                    child: Text(
                      'Bu site bir ders projesidir ve resmî bir üniversite hizmeti değildir.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black45, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Çerçevesiz ilan satırı: küçük fotoğraf, bilgiler, altta ince çizgi
class IlanSatiri extends StatefulWidget {
  final Ilan ilan;
  final VoidCallback onTap;

  const IlanSatiri({super.key, required this.ilan, required this.onTap});

  @override
  State<IlanSatiri> createState() => _IlanSatiriState();
}

class _IlanSatiriState extends State<IlanSatiri> {
  bool _ust = false;

  @override
  Widget build(BuildContext context) {
    final ilan = widget.ilan;
    Widget gorsel = IlanGorseli(ilan: ilan, ikonBoyutu: 32);
    if (ilan.id != null) {
      gorsel = Hero(tag: 'gorsel-${ilan.id}', child: gorsel);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _ust = true),
      onExit: (_) => setState(() => _ust = false),
      child: InkWell(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: _ust ? const Color(0xFFF8F4FC) : Colors.transparent,
            border: const Border(bottom: BorderSide(color: cizgiRengi)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(width: 88, height: 88, child: gorsel),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DurumNoktasi(ilan: ilan, boyut: 12),
                    const SizedBox(height: 4),
                    Text(
                      ilan.baslik,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${ilan.yer} · ${tarihYaz(ilan.tarih)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      '${ilan.kategori} · ${ilan.renk}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black26),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// İLAN OLUŞTURMA SAYFASI
// ---------------------------------------------------------------

class IlanOlusturSayfasi extends StatefulWidget {
  final bool kayipMi;

  const IlanOlusturSayfasi({super.key, required this.kayipMi});

  @override
  State<IlanOlusturSayfasi> createState() => _IlanOlusturSayfasiState();
}

class _IlanOlusturSayfasiState extends State<IlanOlusturSayfasi> {
  final _formKey = GlobalKey<FormState>();
  final _baslikKontrol = TextEditingController();
  final _aciklamaKontrol = TextEditingController();
  final _soruKontrol = TextEditingController();

  late bool _kayipMi;
  String _kategori = kategoriler.first;
  String _renk = renkler.first;
  String _yer = yerler.first;
  DateTime _tarih = DateTime.now();
  LatLng? _konum;

  XFile? _foto;
  Uint8List? _fotoBytes;
  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    _kayipMi = widget.kayipMi;
  }

  @override
  void dispose() {
    _baslikKontrol.dispose();
    _aciklamaKontrol.dispose();
    _soruKontrol.dispose();
    super.dispose();
  }

  void _mesaj(String yazi) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(yazi)));
  }

  Future<void> _tarihSec() async {
    final secilen = await showDatePicker(
      context: context,
      initialDate: _tarih,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (secilen != null) {
      setState(() => _tarih = secilen);
    }
  }

  // Galeriden veya kameradan fotoğraf seçer
  Future<void> _fotoSec(ImageSource kaynak) async {
    try {
      final secilen = await ImagePicker().pickImage(
        source: kaynak,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (secilen == null) return;
      final bytes = await secilen.readAsBytes();
      if (!mounted) return;
      setState(() {
        _foto = secilen;
        _fotoBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      _mesaj('Fotoğraf seçilemedi: $e');
    }
  }

  // Fotoğrafı Supabase Storage'a yükler ve adresini döndürür
  Future<String> _fotoYukle() async {
    final kullanici = Supabase.instance.client.auth.currentUser;
    if (kullanici == null) throw 'Giriş yapılmamış';

    final ad = (_foto?.name ?? '').toLowerCase();
    final uzanti =
        ad.endsWith('.png') ? 'png' : (ad.endsWith('.webp') ? 'webp' : 'jpg');
    final tur = uzanti == 'jpg' ? 'image/jpeg' : 'image/$uzanti';
    final yol =
        '${kullanici.id}/${DateTime.now().millisecondsSinceEpoch}.$uzanti';

    final depo = Supabase.instance.client.storage.from('ilan-fotograflari');
    await depo.uploadBinary(
      yol,
      _fotoBytes!,
      fileOptions: FileOptions(contentType: tur),
    );
    return depo.getPublicUrl(yol);
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _kaydediliyor = true);

    String? fotoUrl;
    try {
      if (_fotoBytes != null) {
        fotoUrl = await _fotoYukle();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      _mesaj('Fotoğraf yüklenemedi: $e');
      return;
    }

    if (!mounted) return;
    Navigator.pop(
      context,
      Ilan(
        baslik: _baslikKontrol.text.trim(),
        kategori: _kategori,
        renk: _renk,
        yer: _yer,
        aciklama: _aciklamaKontrol.text.trim(),
        dogrulamaSorusu: _kayipMi ? '' : _soruKontrol.text.trim(),
        tarih: _tarih,
        kayipMi: _kayipMi,
        fotoUrl: fotoUrl,
        enlem: _konum?.latitude,
        boylam: _konum?.longitude,
      ),
    );
  }

  Widget _bolum(String yazi) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 4),
      child: bolumEtiketi(yazi),
    );
  }

  Widget _secenekler(
    List<String> liste,
    String secili,
    ValueChanged<String> degisti,
  ) {
    return SekmeSatiri(
      etiketler: liste,
      secili: liste.indexOf(secili),
      onChanged: (i) => degisti(liste[i]),
    );
  }

  Widget _fotoBolumu() {
    final bytes = _fotoBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bytes != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Image.memory(
                  bytes,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton.filled(
                    tooltip: 'Fotoğrafı kaldır',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                    onPressed: () => setState(() {
                      _foto = null;
                      _fotoBytes = null;
                    }),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => _fotoSec(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(bytes == null ? 'Galeriden seç' : 'Başka seç'),
            ),
            OutlinedButton.icon(
              onPressed: () => _fotoSec(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Fotoğraf çek'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Kimlik, kart numarası veya kişilerin yüzü görünmesin. '
          'En fazla 5 MB.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_kayipMi ? 'Kayıp eşya ilanı' : 'Bulunan eşya ilanı'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                SekmeSatiri(
                  etiketler: const ['Kaybettim', 'Buldum'],
                  secili: _kayipMi ? 0 : 1,
                  onChanged: (i) => setState(() => _kayipMi = i == 0),
                ),
                const Divider(height: 1, color: cizgiRengi),
                _bolum('Eşya adı'),
                TextFormField(
                  controller: _baslikKontrol,
                  decoration: const InputDecoration(
                    hintText: 'Örn: Siyah cüzdan',
                    filled: false,
                    border: UnderlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Lütfen eşyanın adını yaz';
                    }
                    return null;
                  },
                ),
                _bolum('Kategori'),
                _secenekler(
                  kategoriler,
                  _kategori,
                  (v) => setState(() => _kategori = v),
                ),
                _bolum('Renk'),
                _secenekler(renkler, _renk, (v) => setState(() => _renk = v)),
                _bolum(_kayipMi ? 'Nerede kaybettin?' : 'Nerede buldun?'),
                _secenekler(yerler, _yer, (v) => setState(() => _yer = v)),
                _bolum('Haritada konum (isteğe bağlı)'),
                KonumSecimAlani(
                  konum: _konum,
                  onChanged: (v) => setState(() => _konum = v),
                ),
                _bolum('Tarih'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _tarihSec,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(tarihYaz(_tarih)),
                  ),
                ),
                _bolum('Açıklama'),
                TextFormField(
                  controller: _aciklamaKontrol,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'Ayırt edici özellikler: marka, çizik, çıkartma...',
                    filled: false,
                    border: UnderlineInputBorder(),
                  ),
                ),
                if (!_kayipMi) ...[
                  _bolum('Sahibini doğrulama sorusu'),
                  TextFormField(
                    controller: _soruKontrol,
                    decoration: const InputDecoration(
                      hintText: 'Örn: Cüzdanın içindeki kart hangi bankanın?',
                      helperText: 'Cevabı sadece gerçek sahibi bilmeli.',
                      filled: false,
                      border: UnderlineInputBorder(),
                    ),
                  ),
                ],
                _bolum('Fotoğraf'),
                _fotoBolumu(),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: _kaydediliyor ? null : _kaydet,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      _kaydediliyor ? 'Yükleniyor...' : 'İlanı yayınla',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// İLAN DETAY SAYFASI
// ---------------------------------------------------------------

class IlanDetaySayfasi extends StatefulWidget {
  final Ilan ilan;

  const IlanDetaySayfasi({super.key, required this.ilan});

  @override
  State<IlanDetaySayfasi> createState() => _IlanDetaySayfasiState();
}

class _IlanDetaySayfasiState extends State<IlanDetaySayfasi> {
  // Çerçevesiz bilgi satırı: solda başlık, sağda değer, altta ince çizgi
  Widget _bilgiSatiri(String baslik, String deger) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: cizgiRengi)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              baslik,
              style: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              deger,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _teslimEdildiYap() async {
    final ilan = widget.ilan;
    if (ilan.id == null) return;
    try {
      await Supabase.instance.client
          .from('ilanlar')
          .update({'teslim_edildi': true}).eq('id', ilan.id!);
      if (!mounted) return;
      setState(() => ilan.teslimEdildi = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('İlan "teslim edildi" olarak işaretlendi'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('İşlem yapılamadı: $e')),
      );
    }
  }

  Future<void> _iletisimeGec() async {
    final ilan = widget.ilan;
    final ilanId = ilan.id;
    final sahipId = ilan.userId;
    if (ilanId == null || sahipId == null) return;

    // Mesajlaşmak için giriş gerekir
    final girisVar = await girisGerekli(context);
    if (!girisVar || !mounted) return;

    await Navigator.push<void>(
      context,
      yumusakGecis<void>(
        TalepSayfasi(
          ilanId: ilanId,
          ilanBasligi: ilan.baslik,
          kayipMi: ilan.kayipMi,
          dogrulamaSorusu: ilan.dogrulamaSorusu,
          sahipId: sahipId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ilan = widget.ilan;
    final benimIlanim = ilan.userId != null &&
        ilan.userId == Supabase.instance.client.auth.currentUser?.id;
    final enlem = ilan.enlem;
    final boylam = ilan.boylam;
    final konum =
        (enlem != null && boylam != null) ? LatLng(enlem, boylam) : null;

    Widget gorsel = IlanGorseli(ilan: ilan, ikonBoyutu: 88);
    if (ilan.id != null) {
      gorsel = Hero(tag: 'gorsel-${ilan.id}', child: gorsel);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('İlan detayı')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(height: 280, child: gorsel),
              ),
              const SizedBox(height: 18),
              DurumNoktasi(ilan: ilan),
              const SizedBox(height: 6),
              Text(
                ilan.baslik,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: cizgiRengi),
              _bilgiSatiri('Kategori', ilan.kategori),
              _bilgiSatiri('Renk', ilan.renk),
              _bilgiSatiri('Yer', ilan.yer),
              _bilgiSatiri('Tarih', tarihYaz(ilan.tarih)),
              if (ilan.aciklama.isNotEmpty) ...[
                const SizedBox(height: 22),
                bolumEtiketi('Açıklama'),
                Text(
                  ilan.aciklama,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ],
              if (konum != null) ...[
                const SizedBox(height: 22),
                bolumEtiketi('Konum'),
                MiniHarita(
                  konum: konum,
                  yukseklik: 200,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          HaritaSecici(baslangic: konum, sadeceGoster: true),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Büyütmek için haritaya dokun.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
              if (!ilan.kayipMi && ilan.dogrulamaSorusu.isNotEmpty) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 4, 0, 4),
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: morRengi, width: 3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sahibini doğrulama sorusu',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ilan.dogrulamaSorusu,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Cevabı "Bu eşya benim" diyerek ilan sahibine gönderebilirsin.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              if (!benimIlanim)
                FilledButton(
                  onPressed: ilan.teslimEdildi ? null : _iletisimeGec,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      ilan.kayipMi ? 'Bu eşyayı buldum' : 'Bu eşya benim',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              if (benimIlanim) ...[
                const Text(
                  'Bu senin ilanın.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: ilan.teslimEdildi ? null : _teslimEdildiYap,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Teslim edildi olarak işaretle'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}