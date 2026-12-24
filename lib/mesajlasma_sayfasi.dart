import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'main.dart' show aylar, morRengi, yumusakGecis;

const Color _cizgi = Color(0xFFE6DDF0);
const Color _bekliyor = Color(0xFFE8A33D);
const Color _tamam = Color(0xFF16B8A6);

SupabaseClient get _db => Supabase.instance.client;

String _zamanYaz(Object? iso) {
  final t = DateTime.tryParse('${iso ?? ''}')?.toLocal();
  if (t == null) return '';
  final s = t.hour.toString().padLeft(2, '0');
  final d = t.minute.toString().padLeft(2, '0');
  return '${t.day} ${aylar[t.month - 1]} $s:$d';
}

Future<void> _hataPenceresi(BuildContext context, String baslik, Object hata) {
  final metin = '$hata';
  final ipucu = (metin.contains('permission denied') ||
          metin.contains('does not exist') ||
          metin.contains('42501') ||
          metin.contains('42P01'))
      ? '\n\nBu, mesajlaşma için gereken SQL adımının çalıştırılmadığını gösterebilir.'
      : '';
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(baslik),
      content: SelectableText('$metin$ipucu'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}

String _durumMetni(Map<String, dynamic> k, bool sahipMi) {
  final durum = k['durum'] as String;
  if (durum == 'onaylandi') {
    if (k['sahip_onayladi'] == true && k['talep_onayladi'] == true) {
      return 'Teslim edildi';
    }
    return 'Yazışma açık';
  }
  if (durum == 'reddedildi') return 'Onaylanmadı';
  return sahipMi ? 'Onayını bekliyor' : 'Onay bekleniyor';
}

Color _durumRengi(Map<String, dynamic> k) {
  final durum = k['durum'] as String;
  if (durum == 'onaylandi') return _tamam;
  if (durum == 'reddedildi') return Colors.grey;
  return _bekliyor;
}

Widget _panel({required Widget child, Color? renk}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: renk ?? Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _cizgi),
    ),
    child: child,
  );
}

// ---------------------------------------------------------------
// Üst başlıkta görünen mesaj simgesi (onay bekleyen talep sayısı)
// ---------------------------------------------------------------

class MesajButonu extends StatefulWidget {
  const MesajButonu({super.key});

  @override
  State<MesajButonu> createState() => _MesajButonuState();
}

class _MesajButonuState extends State<MesajButonu> {
  int _bekleyen = 0;
  Timer? _zamanlayici;
  StreamSubscription<AuthState>? _abonelik;

  @override
  void initState() {
    super.initState();
    _abonelik = _db.auth.onAuthStateChange.listen((_) {
      if (!mounted) return;
      setState(() {});
      _say();
    });
    _zamanlayici = Timer.periodic(const Duration(seconds: 30), (_) => _say());
    _say();
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    _abonelik?.cancel();
    super.dispose();
  }

  Future<void> _say() async {
    final ben = _db.auth.currentUser;
    if (ben == null) {
      if (mounted && _bekleyen != 0) setState(() => _bekleyen = 0);
      return;
    }
    try {
      final veri = await _db
          .from('konusmalar')
          .select('id')
          .eq('sahip_id', ben.id)
          .eq('durum', 'beklemede');
      if (!mounted) return;
      setState(() => _bekleyen = veri.length);
    } catch (_) {
      // Tablo henüz yoksa sayaç 0 kalır
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_db.auth.currentUser == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Mesajlarım',
      onPressed: () async {
        await Navigator.push<void>(
          context,
          yumusakGecis<void>(const MesajlarimSayfasi()),
        );
        _say();
      },
      icon: Badge(
        isLabelVisible: _bekleyen > 0,
        label: Text('$_bekleyen'),
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),
    );
  }
}

// ---------------------------------------------------------------
// "Bu eşya benim" / "Bu eşyayı buldum" talep sayfası
// ---------------------------------------------------------------

class TalepSayfasi extends StatefulWidget {
  final String ilanId;
  final String ilanBasligi;
  final bool kayipMi;
  final String dogrulamaSorusu;
  final String sahipId;

  const TalepSayfasi({
    super.key,
    required this.ilanId,
    required this.ilanBasligi,
    required this.kayipMi,
    required this.dogrulamaSorusu,
    required this.sahipId,
  });

  @override
  State<TalepSayfasi> createState() => _TalepSayfasiState();
}

class _TalepSayfasiState extends State<TalepSayfasi> {
  final _metin = TextEditingController();
  bool _yukleniyor = true;
  bool _gonderiliyor = false;
  String? _mevcutKonusmaId;

  User? get _ben => _db.auth.currentUser;

  @override
  void initState() {
    super.initState();
    _kontrol();
  }

  @override
  void dispose() {
    _metin.dispose();
    super.dispose();
  }

  // Bu ilan için daha önce talep açılmış mı?
  Future<void> _kontrol() async {
    final ben = _ben;
    if (ben != null) {
      try {
        final satir = await _db
            .from('konusmalar')
            .select('id')
            .eq('ilan_id', widget.ilanId)
            .eq('talep_id', ben.id)
            .maybeSingle();
        if (satir != null) _mevcutKonusmaId = satir['id'] as String;
      } catch (_) {
        // Okunamazsa yeni talep formu gösterilir
      }
    }
    if (!mounted) return;
    setState(() => _yukleniyor = false);
  }

  Future<void> _gonder() async {
    final metin = _metin.text.trim();
    if (metin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir şeyler yaz')),
      );
      return;
    }
    setState(() => _gonderiliyor = true);
    try {
      final satir = await _db
          .from('konusmalar')
          .insert({
            'ilan_id': widget.ilanId,
            'sahip_id': widget.sahipId,
            'ilk_mesaj': metin,
          })
          .select('id')
          .single();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        yumusakGecis<void>(KonusmaSayfasi(konusmaId: satir['id'] as String)),
      );
      return;
    } catch (e) {
      if (mounted) await _hataPenceresi(context, 'Talep gönderilemedi', e);
    }
    if (mounted) setState(() => _gonderiliyor = false);
  }

  @override
  Widget build(BuildContext context) {
    final kendiIlani = _ben != null && _ben!.id == widget.sahipId;
    final bulundu = !widget.kayipMi;
    final soruVar = bulundu && widget.dogrulamaSorusu.trim().isNotEmpty;

    Widget icerik;
    if (_yukleniyor) {
      icerik = const Center(child: CircularProgressIndicator());
    } else if (kendiIlani) {
      icerik = const Text('Bu senin kendi ilanın.');
    } else if (_mevcutKonusmaId != null) {
      icerik = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bu ilan için zaten bir talebin var.',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              yumusakGecis<void>(KonusmaSayfasi(konusmaId: _mevcutKonusmaId!)),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Konuşmayı aç'),
            ),
          ),
        ],
      );
    } else {
      icerik = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bulundu ? 'Bu eşya senin mi?' : 'Bu eşyayı buldun mu?',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(widget.ilanBasligi, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          if (soruVar)
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'İlanı veren kişinin sorusu',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.dogrulamaSorusu,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          TextField(
            controller: _metin,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: soruVar
                  ? 'Cevabın'
                  : (bulundu
                      ? 'Eşyayı tarif et (renk, marka, içindekiler...)'
                      : 'Ne bulduğunu ve nerede bulduğunu anlat'),
              alignLabelWithHint: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bulundu
                ? 'Cevabın sadece ilan sahibine gider. Doğru bulursa onaylar ve yazışma açılır.'
                : 'Yazdıkların sadece ilan sahibine gider. İlan sahibi onaylarsa yazışma açılır.',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          const Text(
            'Telefon numaran ve e-postan paylaşılmaz.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _gonderiliyor ? null : _gonder,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(_gonderiliyor ? 'Gönderiliyor...' : 'Talebi gönder'),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Talep')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [icerik],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Mesajlarım: gelen talepler ve gönderdiklerim
// ---------------------------------------------------------------

class MesajlarimSayfasi extends StatefulWidget {
  const MesajlarimSayfasi({super.key});

  @override
  State<MesajlarimSayfasi> createState() => _MesajlarimSayfasiState();
}

class _MesajlarimSayfasiState extends State<MesajlarimSayfasi> {
  List<Map<String, dynamic>> _gelen = [];
  List<Map<String, dynamic>> _giden = [];
  final Map<String, Map<String, dynamic>> _ilanlar = {};
  final Map<String, String> _adlar = {};
  bool _yukleniyor = true;
  String? _hata;
  Timer? _zamanlayici;

  @override
  void initState() {
    super.initState();
    _yukle();
    _zamanlayici = Timer.periodic(const Duration(seconds: 20), (_) => _yukle());
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  Future<void> _yukle() async {
    final ben = _db.auth.currentUser;
    if (ben == null) return;
    try {
      final veri = await _db
          .from('konusmalar')
          .select()
          .or('sahip_id.eq.${ben.id},talep_id.eq.${ben.id}')
          .order('guncelleme', ascending: false);
      final liste = <Map<String, dynamic>>[
        for (final s in veri) Map<String, dynamic>.from(s),
      ];
      final ilanIdleri = <String>{
        for (final k in liste) k['ilan_id'] as String,
      }.toList();
      final kisiIdleri = <String>{
        for (final k in liste)
          (k['sahip_id'] == ben.id ? k['talep_id'] : k['sahip_id']) as String,
      }.toList();

      if (ilanIdleri.isNotEmpty) {
        final iv = await _db
            .from('ilanlar')
            .select('id, baslik, kayip_mi')
            .inFilter('id', ilanIdleri);
        for (final s in iv) {
          _ilanlar[s['id'] as String] = Map<String, dynamic>.from(s);
        }
      }
      if (kisiIdleri.isNotEmpty) {
        final pv = await _db
            .from('profiller')
            .select('id, ad')
            .inFilter('id', kisiIdleri);
        for (final s in pv) {
          final ad = ('${s['ad'] ?? ''}').trim();
          _adlar[s['id'] as String] = ad.isEmpty ? 'Kullanıcı' : ad;
        }
      }

      if (!mounted) return;
      setState(() {
        _gelen = [
          for (final k in liste)
            if (k['sahip_id'] == ben.id) k,
        ];
        _giden = [
          for (final k in liste)
            if (k['talep_id'] == ben.id) k,
        ];
        _yukleniyor = false;
        _hata = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _yukleniyor = false;
        _hata = '$e';
      });
    }
  }

  Widget _satir(Map<String, dynamic> k, bool sahipMi) {
    final ilan = _ilanlar[k['ilan_id']];
    final digerId = (sahipMi ? k['talep_id'] : k['sahip_id']) as String;
    final ad = _adlar[digerId] ?? 'Kullanıcı';
    final baslik = ilan == null ? 'İlan' : '${ilan['baslik']}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await Navigator.push<void>(
              context,
              yumusakGecis<void>(KonusmaSayfasi(konusmaId: k['id'] as String)),
            );
            _yukle();
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _cizgi),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _durumRengi(k),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baslik,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$ad • ${_durumMetni(k, sahipMi)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _zamanYaz(k['guncelleme']),
                  style: const TextStyle(fontSize: 11, color: Colors.black38),
                ),
                const Icon(Icons.chevron_right, color: Colors.black38),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _liste(List<Map<String, dynamic>> liste, bool sahipMi, String bos) {
    if (_yukleniyor) return const Center(child: CircularProgressIndicator());
    if (_hata != null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _panel(
            renk: const Color(0xFFFFEBEE),
            child: SelectableText(
              'Mesajlar yüklenemedi:\n$_hata',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          TextButton(onPressed: _yukle, child: const Text('Tekrar dene')),
        ],
      );
    }
    if (liste.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            bos,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [for (final k in liste) _satir(k, sahipMi)],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bekleyen = _gelen.where((k) => k['durum'] == 'beklemede').length;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mesajlarım'),
          bottom: TabBar(
            tabs: [
              Tab(
                text: bekleyen > 0
                    ? 'Gelen talepler ($bekleyen yeni)'
                    : 'Gelen talepler',
              ),
              const Tab(text: 'Gönderdiklerim'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _liste(
              _gelen,
              true,
              'Henüz ilanlarına gelen bir talep yok.\nBiri "Bu eşya benim" veya "Bu eşyayı buldum" dediğinde burada görünür.',
            ),
            _liste(
              _giden,
              false,
              'Henüz bir talep göndermedin.\nBir ilanı açıp "Bu eşya benim" ya da "Bu eşyayı buldum"a basabilirsin.',
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Konuşma sayfası: talep onayı, yazışma ve teslim onayı
// ---------------------------------------------------------------

class KonusmaSayfasi extends StatefulWidget {
  final String konusmaId;

  const KonusmaSayfasi({super.key, required this.konusmaId});

  @override
  State<KonusmaSayfasi> createState() => _KonusmaSayfasiState();
}

class _KonusmaSayfasiState extends State<KonusmaSayfasi> {
  Map<String, dynamic>? _k;
  Map<String, dynamic>? _ilan;
  String _digerAd = '';
  List<Map<String, dynamic>> _mesajlar = [];
  bool _yukleniyor = true;
  bool _islemde = false;
  String? _hata;
  Timer? _zamanlayici;
  final _yazi = TextEditingController();

  String get _benId => _db.auth.currentUser?.id ?? '';
  bool get _sahipMi => _k != null && _k!['sahip_id'] == _benId;
  String get _durum => (_k?['durum'] ?? 'beklemede') as String;

  @override
  void initState() {
    super.initState();
    _yukle();
    _zamanlayici = Timer.periodic(const Duration(seconds: 5), (_) => _yukle());
  }

  @override
  void dispose() {
    _zamanlayici?.cancel();
    _yazi.dispose();
    super.dispose();
  }

  Future<void> _yukle() async {
    try {
      final k = await _db
          .from('konusmalar')
          .select()
          .eq('id', widget.konusmaId)
          .single();
      final ilan = _ilan ??
          await _db
              .from('ilanlar')
              .select('id, baslik, kayip_mi, dogrulama_sorusu')
              .eq('id', k['ilan_id'] as String)
              .single();

      var ad = _digerAd;
      if (ad.isEmpty) {
        final digerId = (k['sahip_id'] == _benId ? k['talep_id'] : k['sahip_id'])
            as String;
        final p = await _db
            .from('profiller')
            .select('ad')
            .eq('id', digerId)
            .maybeSingle();
        final a = ('${p?['ad'] ?? ''}').trim();
        ad = a.isEmpty ? 'Kullanıcı' : a;
      }

      var mesajlar = _mesajlar;
      if (k['durum'] == 'onaylandi') {
        final veri = await _db
            .from('mesajlar')
            .select()
            .eq('konusma_id', widget.konusmaId)
            .order('olusturma', ascending: true);
        mesajlar = [for (final m in veri) Map<String, dynamic>.from(m)];
      }

      if (!mounted) return;
      setState(() {
        _k = Map<String, dynamic>.from(k);
        _ilan = Map<String, dynamic>.from(ilan);
        _digerAd = ad;
        _mesajlar = mesajlar;
        _yukleniyor = false;
        _hata = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _yukleniyor = false;
        _hata = '$e';
      });
    }
  }

  Future<void> _guncelle(Map<String, dynamic> alanlar, String basari) async {
    setState(() => _islemde = true);
    try {
      final sonuc = await _db
          .from('konusmalar')
          .update(alanlar)
          .eq('id', widget.konusmaId)
          .select();
      if (sonuc.isEmpty) throw 'Güncelleme yapılamadı.';
      await _yukle();
      if (mounted && basari.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(basari)),
        );
      }
    } catch (e) {
      if (mounted) await _hataPenceresi(context, 'İşlem yapılamadı', e);
    }
    if (mounted) setState(() => _islemde = false);
  }

  Future<void> _reddet() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Talebi onaylama'),
        content: const Text(
          'Cevap sana doğru gelmediyse onaylamayabilirsin. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Onaylama'),
          ),
        ],
      ),
    );
    if (onay == true) await _guncelle({'durum': 'reddedildi'}, '');
  }

  Future<void> _mesajGonder() async {
    final metin = _yazi.text.trim();
    if (metin.isEmpty) return;
    _yazi.clear();
    try {
      await _db.from('mesajlar').insert({
        'konusma_id': widget.konusmaId,
        'metin': metin,
      });
      await _yukle();
    } catch (e) {
      _yazi.text = metin;
      if (mounted) await _hataPenceresi(context, 'Mesaj gönderilemedi', e);
    }
  }

  Widget _balon(Map<String, dynamic> m) {
    final benim = m['gonderen_id'] == _benId;
    return Align(
      alignment: benim ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: benim ? morRengi : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: benim ? null : Border.all(color: _cizgi),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${m['metin']}',
              style: TextStyle(color: benim ? Colors.white : Colors.black87),
            ),
            const SizedBox(height: 2),
            Text(
              _zamanYaz(m['olusturma']),
              style: TextStyle(
                fontSize: 10,
                color: benim ? Colors.white70 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Onay bekleyen / reddedilen talepler için ekran
  Widget _talepDurumu(Map<String, dynamic> k, Map<String, dynamic> ilan) {
    final kayipMi = ilan['kayip_mi'] == true;
    final soru = '${ilan['dogrulama_sorusu'] ?? ''}'.trim();
    final ilkMesaj = '${k['ilk_mesaj']}';

    if (_durum == 'reddedildi') {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _panel(
            child: Text(
              _sahipMi
                  ? 'Bu talebi onaylamadın.'
                  : 'İlan sahibi talebini onaylamadı.',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
    }

    if (_sahipMi) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kayipMi
                      ? '$_digerAd bu eşyayı bulduğunu söylüyor'
                      : '$_digerAd eşyanın kendisine ait olduğunu söylüyor',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!kayipMi && soru.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Senin sorun',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(soru),
                ],
                const SizedBox(height: 12),
                Text(
                  kayipMi ? 'Anlattığı' : 'Cevabı',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  ilkMesaj,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Cevap sana doğru geliyorsa onayla, yazışma açılsın. '
              'Doğru gelmiyorsa onaylama.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          FilledButton(
            onPressed: _islemde
                ? null
                : () => _guncelle(
                      {'durum': 'onaylandi'},
                      'Talep onaylandı, yazışabilirsiniz',
                    ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Onayla ve yazışmayı başlat'),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _islemde ? null : _reddet,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Onaylama'),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Talebin ilan sahibine iletildi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Cevabını onaylarsa yazışma burada açılır. '
                'Bu sayfaya daha sonra "Mesajlarım"dan da gelebilirsin.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              const Text(
                'Senin yazdığın',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 2),
              Text(ilkMesaj),
            ],
          ),
        ),
      ],
    );
  }

  // Teslim onayı bölümü
  Widget _teslimBolumu(Map<String, dynamic> k, Map<String, dynamic> ilan) {
    final kayipMi = ilan['kayip_mi'] == true;
    final benOnay = (_sahipMi ? k['sahip_onayladi'] : k['talep_onayladi']) == true;
    final digerOnay =
        (_sahipMi ? k['talep_onayladi'] : k['sahip_onayladi']) == true;
    final teslimAlan = kayipMi == _sahipMi;
    final etiket = teslimAlan ? 'Eşyamı teslim aldım' : 'Eşyayı teslim ettim';

    if (benOnay && digerOnay) {
      return const Row(
        children: [
          Icon(Icons.check_circle, color: _tamam, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'İkiniz de onayladınız. İlan "teslim edildi" olarak kaydedildi.',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            benOnay
                ? 'Onayın alındı. Karşı tarafın onayı bekleniyor.'
                : (digerOnay
                    ? '$_digerAd teslimi onayladı. Sıra sende.'
                    : 'Eşya elden ele geçince ikiniz de onaylayın.'),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
        const SizedBox(width: 8),
        if (!benOnay)
          FilledButton.tonal(
            onPressed: _islemde
                ? null
                : () => _guncelle(
                      {_sahipMi ? 'sahip_onayladi' : 'talep_onayladi': true},
                      'Onayın kaydedildi',
                    ),
            child: Text(etiket),
          ),
      ],
    );
  }

  Widget _yazisma(Map<String, dynamic> k, Map<String, dynamic> ilan) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.black45),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Buluşmayı kampüste kalabalık bir yerde yapın '
                        '(güvenlik noktası, danışma gibi). Kişisel bilgilerini '
                        'paylaşmadan önce iki kez düşün.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20, color: _cizgi),
                _teslimBolumu(k, ilan),
              ],
            ),
          ),
        ),
        Expanded(
          child: _mesajlar.isEmpty
              ? const Center(
                  child: Text(
                    'Henüz mesaj yok. İlk mesajı sen yaz.',
                    style: TextStyle(color: Colors.black45),
                  ),
                )
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _mesajlar.length,
                  itemBuilder: (context, i) =>
                      _balon(_mesajlar[_mesajlar.length - 1 - i]),
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _yazi,
                    maxLength: 1000,
                    maxLines: null,
                    onSubmitted: (_) => _mesajGonder(),
                    decoration: InputDecoration(
                      hintText: 'Mesajını yaz...',
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: _cizgi),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Gönder',
                  onPressed: _mesajGonder,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = _k;
    final ilan = _ilan;

    if (_yukleniyor) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (k == null || ilan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SelectableText('Konuşma açılamadı:\n${_hata ?? ''}'),
              TextButton(onPressed: _yukle, child: const Text('Tekrar dene')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              '${ilan['baslik']}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              '$_digerAd ile',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _durum == 'onaylandi' ? _yazisma(k, ilan) : _talepDurumu(k, ilan),
        ),
      ),
    );
  }
}