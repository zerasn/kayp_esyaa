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
        scaffoldBackgroundColor: const Color(0xFFF7F3FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F3FB),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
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

const Color kayipRengi = Color(0xFFFF5C7A);
const Color bulunduRengi = Color(0xFF16B8A6);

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

// Kategori kartlarında ve fotoğrafsız ilanlarda görünen renk geçişleri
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
          child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c),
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
        borderRadius: BorderRadius.circular(14),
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

class DurumEtiketi extends StatelessWidget {
  final Ilan ilan;

  const DurumEtiketi({super.key, required this.ilan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: durumRengi(ilan),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        durumYazisi(ilan),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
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

// Kategori seçme kartı
class KategoriKarti extends StatefulWidget {
  final String ad;
  final IconData ikon;
  final List<Color> renkler;
  final int adet;
  final bool secili;
  final VoidCallback onTap;

  const KategoriKarti({
    super.key,
    required this.ad,
    required this.ikon,
    required this.renkler,
    required this.adet,
    required this.secili,
    required this.onTap,
  });

  @override
  State<KategoriKarti> createState() => _KategoriKartiState();
}

class _KategoriKartiState extends State<KategoriKarti> {
  bool _ust = false;

  @override
  Widget build(BuildContext context) {
    final secili = widget.secili;
    final vurgu = _ust || secili;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _ust = true),
      onExit: (_) => setState(() => _ust = false),
      child: AnimatedScale(
        scale: _ust ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 104,
          decoration: BoxDecoration(
            color: secili ? morRengi : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: morRengi.withAlpha(vurgu ? 70 : 24),
                blurRadius: vurgu ? 20 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: widget.renkler,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Icon(widget.ikon, color: Colors.white, size: 24),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.ad,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: secili ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.adet} ilan',
                      style: TextStyle(
                        fontSize: 11,
                        color: secili ? Colors.white70 : Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            void degistir(VoidCallback islem) {
              setState(islem);
              setSheet(() {});
            }

            Widget baslik(String yazi) => Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(
                    yazi,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );

            Widget secenekler(
              List<String> liste,
              String? secili,
              ValueChanged<String?> sec,
            ) {
              return Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('Hepsi'),
                    selected: secili == null,
                    onSelected: (_) => sec(null),
                  ),
                  for (final oge in liste)
                    ChoiceChip(
                      label: Text(oge),
                      selected: secili == oge,
                      onSelected: (_) => sec(oge),
                    ),
                ],
              );
            }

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
                      baslik('Renk'),
                      secenekler(
                        renkler,
                        _renkFiltre,
                        (v) => degistir(() => _renkFiltre = v),
                      ),
                      baslik('Yer'),
                      secenekler(
                        yerler,
                        _yerFiltre,
                        (v) => degistir(() => _yerFiltre = v),
                      ),
                      baslik('Tarih'),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Hepsi'),
                            selected: _tarihGun == 0,
                            onSelected: (_) => degistir(() => _tarihGun = 0),
                          ),
                          ChoiceChip(
                            label: const Text('Son 7 gün'),
                            selected: _tarihGun == 7,
                            onSelected: (_) => degistir(() => _tarihGun = 7),
                          ),
                          ChoiceChip(
                            label: const Text('Son 30 gün'),
                            selected: _tarihGun == 30,
                            onSelected: (_) => degistir(() => _tarihGun = 30),
                          ),
                        ],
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

  Widget _rozet(IconData ikon, String yazi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(36),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            yazi,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -70, right: -50, child: _daire(240, 30)),
          Positioned(top: 130, right: 90, child: _daire(90, 22)),
          Positioned(bottom: -90, left: -60, child: _daire(230, 20)),
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              bottom: 40,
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
                    child: Text(
                      'Mehmet Akif Ersoy Üniversitesi öğrencileri ve personeli için kayıp eşya ilan platformu.',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Belirme(
                    sira: 2,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _rozet(Icons.inventory_2_outlined, '$aktif aktif ilan'),
                        _rozet(
                          Icons.check_circle_outline,
                          '$teslim teslim edildi',
                        ),
                      ],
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
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white24,
                            foregroundColor: Colors.white,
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
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white24,
                          foregroundColor: Colors.white,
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

  // Yatay kaydırılan kategori kartları
  Widget _kategoriSatiri() {
    final kartlar = <Widget>[
      KategoriKarti(
        ad: 'Tümü',
        ikon: Icons.apps,
        renkler: const [morRengi, morAcik],
        adet: _kategoriAdedi(null),
        secili: _kategori == null,
        onTap: () => setState(() => _kategori = null),
      ),
      for (final k in kategoriler)
        KategoriKarti(
          ad: k,
          ikon: kategoriIkonlari[k] ?? Icons.category,
          renkler: kategoriRenkleri[k] ?? kategoriRenkleri['Diğer']!,
          adet: _kategoriAdedi(k),
          secili: _kategori == k,
          onTap: () => setState(() => _kategori = _kategori == k ? null : k),
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 22),
      child: Row(
        children: [
          for (var i = 0; i < kartlar.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Belirme(sira: i, child: kartlar[i]),
            ),
        ],
      ),
    );
  }

  Widget _durumSecimi(String yazi, int deger) {
    return ChoiceChip(
      label: Text(yazi),
      selected: _sekme == deger,
      onSelected: (_) => setState(() => _sekme = deger),
    );
  }

  @override
  Widget build(BuildContext context) {
    final liste = _filtreli;
    final noktalar = _noktalar(liste);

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
          child: Column(
            children: [
              Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'Bu aramaya uygun ilan yok',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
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
          maxCrossAxisExtent: 270,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: liste.length,
        itemBuilder: (context, i) => Belirme(
          key: ValueKey(liste[i].id ?? i),
          sira: i,
          child: IlanKarti(ilan: liste[i], onTap: () => _detayAc(liste[i])),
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
                  const Text(
                    'Kategoriye göre keşfet',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  _kategoriSatiri(),
                  Row(
                    children: [
                      const Text(
                        'Son ilanlar',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: morRengi.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${liste.length}',
                          style: const TextStyle(
                            color: morRengi,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.grid_view),
                        label: Text('Liste'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.map_outlined),
                        label: Text('Harita'),
                      ),
                    ],
                    selected: {_haritada},
                    onSelectionChanged: (s) =>
                        setState(() => _haritada = s.first),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _durumSecimi('Tümü', 0),
                      _durumSecimi('Kayıp', 1),
                      _durumSecimi('Bulundu', 2),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_yukleHatasi != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(14),
                      ),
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
                      'MAKÜ öğrencileri ve personeli için hazırlanmıştır.',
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

// Fare üstüne gelince büyüyen ve gölgesi artan ilan kartı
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
    Widget gorsel = IlanGorseli(ilan: ilan);
    if (ilan.id != null) {
      gorsel = Hero(tag: 'gorsel-${ilan.id}', child: gorsel);
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _ust = true),
      onExit: (_) => setState(() => _ust = false),
      child: AnimatedScale(
        scale: _ust ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: morRengi.withAlpha(_ust ? 80 : 28),
                blurRadius: _ust ? 28 : 18,
                offset: Offset(0, _ust ? 14 : 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRect(
                          child: AnimatedScale(
                            scale: _ust ? 1.07 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                            child: gorsel,
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: DurumEtiketi(ilan: ilan),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ilan.baslik,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 14,
                              color: Colors.black45,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                ilan.yer,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tarihYaz(ilan.tarih),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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

  Widget _bolumBasligi(String yazi) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        yazi,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _secenekler(
    List<String> liste,
    String secili,
    ValueChanged<String> degisti,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final oge in liste)
          ChoiceChip(
            label: Text(oge),
            selected: secili == oge,
            onSelected: (_) => degisti(oge),
          ),
      ],
    );
  }

  Widget _fotoBolumu() {
    final bytes = _fotoBytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bytes != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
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
              padding: const EdgeInsets.all(16),
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: true, label: Text('Kaybettim')),
                      ButtonSegment(value: false, label: Text('Buldum')),
                    ],
                    selected: {_kayipMi},
                    onSelectionChanged: (s) =>
                        setState(() => _kayipMi = s.first),
                  ),
                ),
                _bolumBasligi('Eşya adı'),
                TextFormField(
                  controller: _baslikKontrol,
                  decoration: const InputDecoration(
                    hintText: 'Örn: Siyah cüzdan',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Lütfen eşyanın adını yaz';
                    }
                    return null;
                  },
                ),
                _bolumBasligi('Kategori'),
                _secenekler(
                  kategoriler,
                  _kategori,
                  (v) => setState(() => _kategori = v),
                ),
                _bolumBasligi('Renk'),
                _secenekler(renkler, _renk, (v) => setState(() => _renk = v)),
                _bolumBasligi(
                  _kayipMi ? 'Nerede kaybettin?' : 'Nerede buldun?',
                ),
                _secenekler(yerler, _yer, (v) => setState(() => _yer = v)),
                _bolumBasligi('Haritada konum (isteğe bağlı)'),
                KonumSecimAlani(
                  konum: _konum,
                  onChanged: (v) => setState(() => _konum = v),
                ),
                _bolumBasligi('Tarih'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _tarihSec,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(tarihYaz(_tarih)),
                  ),
                ),
                _bolumBasligi('Açıklama'),
                TextFormField(
                  controller: _aciklamaKontrol,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'Ayırt edici özellikler: marka, çizik, çıkartma...',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                if (!_kayipMi) ...[
                  _bolumBasligi('Sahibini doğrulama sorusu'),
                  TextFormField(
                    controller: _soruKontrol,
                    decoration: const InputDecoration(
                      hintText: 'Örn: Cüzdanın içindeki kart hangi bankanın?',
                      helperText: 'Cevabı sadece gerçek sahibi bilmeli.',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
                _bolumBasligi('Fotoğraf'),
                _fotoBolumu(),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _kaydediliyor ? null : _kaydet,
                  icon: _kaydediliyor
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      _kaydediliyor ? 'Yükleniyor...' : 'İlanı yayınla',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
  Widget _bilgiSatiri(IconData ikon, String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(ikon, color: morRengi),
          const SizedBox(width: 12),
          Text('$baslik: ', style: const TextStyle(color: Colors.black54)),
          Expanded(
            child: Text(
              deger,
              style: const TextStyle(fontWeight: FontWeight.w600),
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
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 260,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      gorsel,
                      Positioned(
                        top: 14,
                        left: 14,
                        child: DurumEtiketi(ilan: ilan),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ilan.baslik,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _bilgiSatiri(Icons.category, 'Kategori', ilan.kategori),
                      _bilgiSatiri(Icons.palette, 'Renk', ilan.renk),
                      _bilgiSatiri(Icons.place, 'Yer', ilan.yer),
                      _bilgiSatiri(
                        Icons.calendar_today,
                        'Tarih',
                        tarihYaz(ilan.tarih),
                      ),
                    ],
                  ),
                ),
              ),
              if (konum != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Konum',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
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
              if (ilan.aciklama.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Açıklama',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(ilan.aciklama, style: const TextStyle(fontSize: 15)),
              ],
              if (!ilan.kayipMi && ilan.dogrulamaSorusu.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sahibini doğrulama sorusu',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(ilan.dogrulamaSorusu),
                        const SizedBox(height: 6),
                        const Text(
                          'Cevabı ilan sahibine mesajla ilet.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (!benimIlanim)
                FilledButton.icon(
                  onPressed: ilan.teslimEdildi ? null : _iletisimeGec,
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('İlan sahibiyle iletişime geç'),
                  ),
                ),
              if (benimIlanim) ...[
                const Text(
                  'Bu senin ilanın.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: ilan.teslimEdildi ? null : _teslimEdildiYap,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Padding(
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