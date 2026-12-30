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
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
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
const Color koyuYazi = Color(0xFF222222);
const Color griYazi = Color(0xFF717171);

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
  'Cüzdan': Icons.account_balance_wallet_outlined,
  'Anahtar': Icons.vpn_key_outlined,
  'Çanta': Icons.backpack_outlined,
  'Giyim': Icons.checkroom_outlined,
  'Kitap': Icons.menu_book_outlined,
  'Diğer': Icons.category_outlined,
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

// İlan formundaki renk daireleri
const Map<String, Color> renkKodlari = {
  'Siyah': Color(0xFF222222),
  'Beyaz': Color(0xFFFFFFFF),
  'Gri': Color(0xFF9E9E9E),
  'Mavi': Color(0xFF2F6FED),
  'Kırmızı': Color(0xFFE53935),
  'Yeşil': Color(0xFF2E9E5B),
  'Sarı': Color(0xFFF9C80E),
  'Kahverengi': Color(0xFF7B4A2D),
};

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

  const Ortala({super.key, required this.child, this.genislik = 1180});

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

// Kategori sırasındaki simgeli sekme (Airbnb tarzı)
class KategoriSekmesi extends StatefulWidget {
  final String ad;
  final IconData ikon;
  final bool secili;
  final VoidCallback onTap;

  const KategoriSekmesi({
    super.key,
    required this.ad,
    required this.ikon,
    required this.secili,
    required this.onTap,
  });

  @override
  State<KategoriSekmesi> createState() => _KategoriSekmesiState();
}

class _KategoriSekmesiState extends State<KategoriSekmesi> {
  bool _ust = false;

  @override
  Widget build(BuildContext context) {
    final aktif = widget.secili;
    final renk = aktif ? morRengi : (_ust ? koyuYazi : griYazi);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _ust = true),
      onExit: (_) => setState(() => _ust = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: aktif
                    ? morRengi
                    : (_ust ? const Color(0xFFDDDDDD) : Colors.transparent),
                width: 2,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.ikon, size: 26, color: renk),
              const SizedBox(height: 6),
              Text(
                widget.ad,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
                  color: renk,
                ),
              ),
            ],
          ),
        ),
      ),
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
      setState(() {}); // giriş/çıkışta profil düğmesini yenile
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
                              'Filtreler',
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

  // ---- Üst çubuk parçaları ----

  Widget _aramaKutusu() {
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 18, right: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFDDDDDD)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => _arama = v.trim()),
              textAlignVertical: TextAlignVertical.center,
              decoration: const InputDecoration(
                hintText: 'Eşya, renk veya yer ara',
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: morRengi,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _profilDugmesi(bool dar) {
    final girisVar = Supabase.instance.client.auth.currentSession != null;
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () {
        if (girisVar) {
          Navigator.push<void>(
            context,
            yumusakGecis<void>(const ProfilSayfasi()),
          );
        } else {
          girisGerekli(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFFDDDDDD)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu, size: 18, color: koyuYazi),
            const SizedBox(width: 8),
            Icon(
              girisVar ? Icons.account_circle : Icons.account_circle_outlined,
              size: 30,
              color: girisVar ? morRengi : griYazi,
            ),
            if (!girisVar && !dar)
              const Padding(
                padding: EdgeInsets.only(left: 6, right: 8),
                child: Text(
                  'Giriş yap',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: koyuYazi,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  AppBar _ustCubuk(bool dar) {
    return AppBar(
      toolbarHeight: 72,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 20,
      title: Row(
        children: [
          const MakuLogo(yukseklik: 28),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'Kayıp Eşya',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: morRengi,
                fontSize: dar ? 17 : 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (!dar)
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _aramaKutusu(),
                ),
              ),
            ),
        ],
      ),
      actions: [
        const MesajButonu(renk: koyuYazi),
        const SizedBox(width: 4),
        _profilDugmesi(dar),
        const SizedBox(width: 16),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: cizgiRengi),
      ),
    );
  }

  // ---- Başlık alanı (Etsy tarzı) ----

  // Eğik duran üç fotoğraf. İlan yoksa kategori görselleri gösterilir.
  Widget _kolaj(List<Ilan> son, {double olcek = 1}) {
    const acilar = <double>[-0.07, 0.05, -0.03];
    const konumlar = <Offset>[Offset(0, 40), Offset(110, 0), Offset(215, 60)];
    const yedekKategoriler = <String>['Telefon', 'Cüzdan', 'Anahtar'];

    Widget kart(int i) {
      final gercek = i < son.length;
      Widget icerik;
      if (gercek) {
        icerik = IlanGorseli(ilan: son[i], ikonBoyutu: 40 * olcek);
      } else {
        final k = yedekKategoriler[i];
        final renkler = kategoriRenkleri[k] ?? kategoriRenkleri['Diğer']!;
        icerik = Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: renkler,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Icon(
              kategoriIkonlari[k] ?? Icons.category_outlined,
              size: 44 * olcek,
              color: Colors.white70,
            ),
          ),
        );
      }

      return Positioned(
        left: konumlar[i].dx * olcek,
        top: konumlar[i].dy * olcek,
        child: Transform.rotate(
          angle: acilar[i],
          child: GestureDetector(
            onTap: gercek ? () => _detayAc(son[i]) : null,
            child: Container(
              width: 140 * olcek,
              height: 190 * olcek,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: icerik,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 360 * olcek,
      height: 280 * olcek,
      child: Stack(
        children: [for (var i = 0; i < 3; i++) kart(i)],
      ),
    );
  }

  Widget _banner(bool dar, List<Ilan> son) {
    final aktif = _ilanlar.where((i) => !i.teslimEdildi).length;
    final teslim = _ilanlar.where((i) => i.teslimEdildi).length;

    return Container(
      width: double.infinity,
      color: const Color(0xFFF4EEFA),
      child: Ortala(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: dar ? 28 : 48),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mobilde kolajı başlığın üstüne al; metin ve arama
                    // alanından kopuk biçimde en altta kalmasın.
                    if (dar) ...[
                      Center(child: _kolaj(son, olcek: 0.72)),
                      const SizedBox(height: 18),
                    ],
                    Belirme(
                      child: Text(
                        "MAKÜ'de kaybolan eşyalar\nsahiplerine ulaşsın.",
                        style: TextStyle(
                          fontSize: dar ? 30 : 44,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                          color: morKoyu,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Belirme(
                      sira: 1,
                      child: Text(
                        'MAKÜ kampüsünde kaybolan ve bulunan eşyalar için ilan sitesi. '
                        'Kaybettiysen ilan ver, bulduysan paylaş.',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: Color(0xFF5A4B6B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (dar) ...[
                      _aramaKutusu(),
                      const SizedBox(height: 16),
                    ],
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: morRengi,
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
                            foregroundColor: morRengi,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: morRengi, width: 1.5),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                          onPressed: () => _ilanVer(false),
                          icon: const Icon(Icons.back_hand_outlined),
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
                    const SizedBox(height: 16),
                    Text(
                      '$aktif aktif ilan  ·  $teslim teslim edildi',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A4B6B),
                      ),
                    ),
                  ],
                ),
              ),
              if (!dar)
                Expanded(flex: 4, child: Center(child: _kolaj(son))),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Liste bölümü ----

  // Sadece ikon: filtre seçiliyse üstünde sayı rozeti çıkar
  Widget _filtreDugmesi() {
    final aktif = _filtreSayisi > 0;
    return Tooltip(
      message: 'Filtreler',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _filtrePaneliAc,
        child: Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: aktif ? koyuYazi : const Color(0xFFDDDDDD),
              width: aktif ? 1.5 : 1,
            ),
          ),
          child: Badge(
            isLabelVisible: aktif,
            label: Text('$_filtreSayisi'),
            child: const Icon(Icons.tune, color: koyuYazi),
          ),
        ),
      ),
    );
  }

  Widget _kategoriSatiri() {
    final ogeler = <Widget>[
      KategoriSekmesi(
        ad: 'Tümü',
        ikon: Icons.apps,
        secili: _kategori == null,
        onTap: () => setState(() => _kategori = null),
      ),
      for (final k in kategoriler)
        KategoriSekmesi(
          ad: k,
          ikon: kategoriIkonlari[k] ?? Icons.category_outlined,
          secili: _kategori == k,
          onTap: () => setState(() => _kategori = _kategori == k ? null : k),
        ),
    ];

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final o in ogeler)
                  Padding(padding: const EdgeInsets.only(right: 22), child: o),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        _filtreDugmesi(),
      ],
    );
  }

  // Liste / Harita geçişi: sayfanın içinde, başlığın sağında
  Widget _gorunumSecici() {
    Widget oge(String yazi, IconData ikon, bool harita) {
      final aktif = _haritada == harita;
      return InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => setState(() => _haritada = harita),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: aktif ? koyuYazi : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 16, color: aktif ? Colors.white : koyuYazi),
              const SizedBox(width: 6),
              Text(
                yazi,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: aktif ? Colors.white : koyuYazi,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFDDDDDD)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          oge('Liste', Icons.grid_view, false),
          oge('Harita', Icons.map_outlined, true),
        ],
      ),
    );
  }

  Widget _durumPili(String yazi, int deger) {
    final aktif = _sekme == deger;
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => setState(() => _sekme = deger),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: aktif ? morRengi : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: aktif ? morRengi : const Color(0xFFDDDDDD),
          ),
        ),
        child: Text(
          yazi,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: aktif ? Colors.white : koyuYazi,
          ),
        ),
      ),
    );
  }

  // Çerçevesiz, fotoğraf ağırlıklı ilan ızgarası
  Widget _ilanIzgarasi(List<Ilan> liste) {
    return LayoutBuilder(
      builder: (context, kisit) {
        const bosluk = 20.0;
        final sutun = (kisit.maxWidth / 250).floor().clamp(2, 5);
        final genislik = (kisit.maxWidth - bosluk * (sutun - 1)) / sutun;
        return Wrap(
          spacing: bosluk,
          runSpacing: 28,
          children: [
            for (var i = 0; i < liste.length; i++)
              SizedBox(
                width: genislik,
                child: Belirme(
                  key: ValueKey(liste[i].id ?? i),
                  sira: i,
                  child: IlanKarti(
                    ilan: liste[i],
                    onTap: () => _detayAc(liste[i]),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _altBilgi() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 32),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F7F7),
        border: Border(top: BorderSide(color: cizgiRengi)),
      ),
      child: const Ortala(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MAKÜ Kayıp Eşya',
              style: TextStyle(fontWeight: FontWeight.w800, color: koyuYazi),
            ),
            SizedBox(height: 6),
            Text(
              'MAKÜ kampüsünde kaybolan ve bulunan eşyaların ilan sitesi.',
              style: TextStyle(fontSize: 13, color: griYazi),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dar = MediaQuery.of(context).size.width < 800;
    final liste = _filtreli;
    final noktalar = _noktalar(liste);
    final son = _ilanlar.where((i) => !i.teslimEdildi).take(3).toList();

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
      icerik = KeyedSubtree(
        key: const ValueKey('liste'),
        child: _ilanIzgarasi(liste),
      );
    }

    return Scaffold(
      appBar: _ustCubuk(dar),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _banner(dar, son),
          Ortala(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _kategoriSatiri(),
                  const Divider(height: 1, color: cizgiRengi),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Son ilanlar',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: koyuYazi,
                          ),
                        ),
                      ),
                      _gorunumSecici(),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _durumPili('Tümü', 0),
                      _durumPili('Kayıp', 1),
                      _durumPili('Bulundu', 2),
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          '${liste.length} ilan',
                          style: const TextStyle(
                            fontSize: 14,
                            color: griYazi,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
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
                ],
              ),
            ),
          ),
          _altBilgi(),
        ],
      ),
    );
  }
}

// Airbnb tarzı ilan: büyük yuvarlak fotoğraf, altında çerçevesiz yazı
class IlanKarti extends StatefulWidget {
  final Ilan ilan;
  final VoidCallback onTap;

  const IlanKarti({super.key, required this.ilan, required this.onTap});

  @override
  State<IlanKarti> createState() => _IlanKartiState();
}

class _IlanKartiState extends State<IlanKarti> {
  bool _ust = false;

  @override
  Widget build(BuildContext context) {
    final ilan = widget.ilan;
    Widget gorsel = IlanGorseli(ilan: ilan, ikonBoyutu: 40);
    if (ilan.id != null) {
      gorsel = Hero(tag: 'gorsel-${ilan.id}', child: gorsel);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _ust = true),
      onExit: (_) => setState(() => _ust = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 20 / 19,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _ust ? 1.06 : 1.0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      child: gorsel,
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(color: Color(0x22000000), blurRadius: 6),
                          ],
                        ),
                        child: DurumNoktasi(ilan: ilan, boyut: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              ilan.baslik,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: koyuYazi,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${ilan.yer} · ${tarihYaz(ilan.tarih)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: griYazi),
            ),
            Text(
              '${ilan.kategori} · ${ilan.renk}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.black38),
            ),
          ],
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
    if (!_formKey.currentState!.validate()) {
      _mesaj('Eşyanın adını yazmalısın');
      return;
    }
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

  // ---- Form parçaları ----

  // Numaralı adım başlığı
  Widget _adim(int no, String baslik, {String? alt}) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: morRengi,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$no',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: koyuYazi,
                  ),
                ),
                if (alt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      alt,
                      style: const TextStyle(fontSize: 13, color: griYazi),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _etiket(String yazi) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        yazi,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: koyuYazi,
        ),
      ),
    );
  }

  InputDecoration _alanSuslemesi(
    String etiket, {
    String? ipucu,
    String? yardim,
  }) {
    return InputDecoration(
      labelText: etiket,
      hintText: ipucu,
      helperText: yardim,
      alignLabelWithHint: true,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: morRengi, width: 2),
      ),
    );
  }

  // Kaybettim / Buldum seçim kutusu
  Widget _durumKutusu({
    required bool kayip,
    required IconData ikon,
    required String baslik,
    required String alt,
  }) {
    final secili = _kayipMi == kayip;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _kayipMi = kayip),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: secili ? const Color(0xFFF4EEFA) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: secili ? morRengi : const Color(0xFFDDDDDD),
              width: secili ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, color: secili ? morRengi : koyuYazi, size: 26),
              const SizedBox(height: 10),
              Text(
                baslik,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: koyuYazi,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                alt,
                style: const TextStyle(fontSize: 12, color: griYazi),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Yuvarlak seçim düğmesi (kategori, yer)
  Widget _pil(
    String yazi,
    bool secili,
    VoidCallback onTap, {
    IconData? ikon,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: secili ? const Color(0xFFF4EEFA) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: secili ? morRengi : const Color(0xFFDDDDDD),
            width: secili ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[
              Icon(ikon, size: 17, color: secili ? morRengi : griYazi),
              const SizedBox(width: 6),
            ],
            Text(
              yazi,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: secili ? morRengi : koyuYazi,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Renk dairesi
  Widget _renkDairesi(String ad) {
    final secili = _renk == ad;
    final kod = renkKodlari[ad];
    final acikRenk = ad == 'Beyaz' || ad == 'Sarı' || kod == null;

    Widget? ic;
    if (secili) {
      ic = Icon(Icons.check, size: 18, color: acikRenk ? koyuYazi : Colors.white);
    } else if (kod == null) {
      ic = const Icon(Icons.more_horiz, size: 18, color: griYazi);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _renk = ad),
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: secili ? morRengi : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: kod ?? const Color(0xFFEDEDED),
                  border: Border.all(color: const Color(0xFFDDDDDD)),
                ),
                child: ic,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ad,
              style: TextStyle(
                fontSize: 12,
                color: secili ? morRengi : griYazi,
                fontWeight: secili ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fotoAlani() {
    final bytes = _fotoBytes;
    if (bytes == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF7FD),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD9CCE8), width: 1.5),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.add_photo_alternate_outlined,
              size: 44,
              color: morRengi,
            ),
            const SizedBox(height: 8),
            const Text(
              'Eşyanın fotoğrafını ekle',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Fotoğraflı ilanlar daha kolay bulunur.',
              style: TextStyle(fontSize: 13, color: griYazi),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _fotoSec(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeriden seç'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _fotoSec(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Fotoğraf çek'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Image.memory(
                bytes,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filled(
                  tooltip: 'Fotoğrafı kaldır',
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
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
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => _fotoSec(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Başka seç'),
            ),
            OutlinedButton.icon(
              onPressed: () => _fotoSec(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Fotoğraf çek'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tarihAlani() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _tarihSec,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDDDDD)),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 20, color: koyuYazi),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${tarihYaz(_tarih)} ${_tarih.year}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Text(
              'Değiştir',
              style: TextStyle(
                color: morRengi,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İlan oluştur')),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: cizgiRengi)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: morRengi),
                  onPressed: _kaydediliyor ? null : _kaydet,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      _kaydediliyor ? 'Yükleniyor...' : 'İlanı yayınla',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                const Text(
                  'Ne oldu?',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
               Row(
  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _durumKutusu(
                      kayip: true,
                      ikon: Icons.search_off,
                      baslik: 'Eşyamı kaybettim',
                      alt: 'Bulan kişi bana ulaşsın',
                    ),
                    const SizedBox(width: 12),
                    _durumKutusu(
                      kayip: false,
                      ikon: Icons.back_hand_outlined,
                      baslik: 'Bir eşya buldum',
                      alt: 'Sahibine ulaştırmak istiyorum',
                    ),
                  ],
                ),
                _adim(1, 'Fotoğraf', alt: 'İsteğe bağlı ama önerilir'),
                _fotoAlani(),
                const SizedBox(height: 8),
                const Text(
                  'Kimlik, kart numarası veya kişilerin yüzü görünmesin. En fazla 5 MB.',
                  style: TextStyle(fontSize: 12, color: griYazi),
                ),
                _adim(2, 'Eşya bilgileri'),
                TextFormField(
                  controller: _baslikKontrol,
                  decoration: _alanSuslemesi(
                    'Eşyanın adı',
                    ipucu: 'Örn: Siyah cüzdan',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Lütfen eşyanın adını yaz';
                    }
                    return null;
                  },
                ),
                _etiket('Kategori'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final k in kategoriler)
                      _pil(
                        k,
                        _kategori == k,
                        () => setState(() => _kategori = k),
                        ikon: kategoriIkonlari[k],
                      ),
                  ],
                ),
                _etiket('Renk'),
                Wrap(
                  spacing: 2,
                  runSpacing: 8,
                  children: [for (final r in renkler) _renkDairesi(r)],
                ),
                _adim(
                  3,
                  _kayipMi
                      ? 'Nerede ve ne zaman kaybettin?'
                      : 'Nerede ve ne zaman buldun?',
                ),
                _etiket('Yer'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final y in yerler)
                      _pil(y, _yer == y, () => setState(() => _yer = y)),
                  ],
                ),
                _etiket('Tarih'),
                _tarihAlani(),
                _etiket('Haritada konum (isteğe bağlı)'),
                KonumSecimAlani(
                  konum: _konum,
                  onChanged: (v) => setState(() => _konum = v),
                ),
                _adim(4, 'Detaylar'),
                TextFormField(
                  controller: _aciklamaKontrol,
                  maxLines: 4,
                  decoration: _alanSuslemesi(
                    'Açıklama',
                    ipucu: 'Ayırt edici özellikler: marka, çizik, çıkartma...',
                  ),
                ),
                if (!_kayipMi) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 0, 4),
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: morRengi, width: 3),
                      ),
                    ),
                    child: const Text(
                      'Sahibini doğrulamak için bir soru sor. Cevabı sadece gerçek sahibi bilmeli. '
                      'Cevap sana özel gelir, ilanda görünmez.',
                      style: TextStyle(fontSize: 13, color: griYazi, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _soruKontrol,
                    decoration: _alanSuslemesi(
                      'Doğrulama sorusu',
                      ipucu: 'Örn: Cüzdanın içindeki kart hangi bankanın?',
                    ),
                  ),
                ],
                const SizedBox(height: 12),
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
              style: const TextStyle(color: griYazi, fontSize: 14),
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

  // Airbnb'deki rezervasyon kartı gibi: işlem düğmesi bu kartta
  Widget _islemKarti(Ilan ilan, bool benimIlanim) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDDDDD)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ilan.kayipMi ? 'Bu eşyayı gördün mü?' : 'Bu eşya senin mi?',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            ilan.kayipMi
                ? 'Eşyayı bulduysan ilan sahibine haber ver.'
                : 'Sahibi olduğunu doğrulayarak ilan sahibine ulaş.',
            style: const TextStyle(fontSize: 14, color: griYazi),
          ),
          const SizedBox(height: 16),
          if (!benimIlanim)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: ilan.teslimEdildi ? null : _iletisimeGec,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    ilan.kayipMi ? 'Bu eşyayı buldum' : 'Bu eşya benim',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          if (benimIlanim) ...[
            const Text(
              'Bu senin ilanın.',
              style: TextStyle(color: griYazi),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: ilan.teslimEdildi ? null : _teslimEdildiYap,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Teslim edildi olarak işaretle'),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Telefon numaran ve e-postan paylaşılmaz.',
            style: TextStyle(fontSize: 12, color: griYazi),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ilan = widget.ilan;
    final genis = MediaQuery.of(context).size.width >= 900;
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

    final sol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(height: genis ? 380 : 280, child: gorsel),
        ),
        const SizedBox(height: 18),
        DurumNoktasi(ilan: ilan),
        const SizedBox(height: 6),
        Text(
          ilan.baslik,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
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
              ],
            ),
          ),
        ],
      ],
    );

    final islem = _islemKarti(ilan, benimIlanim);

    return Scaffold(
      appBar: AppBar(title: const Text('İlan detayı')),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: genis ? 1080 : 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              if (genis)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: sol),
                    const SizedBox(width: 40),
                    SizedBox(width: 340, child: islem),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sol,
                    const SizedBox(height: 24),
                    islem,
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}