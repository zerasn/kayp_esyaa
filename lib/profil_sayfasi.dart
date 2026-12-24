import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'giris_sayfasi.dart' show authHataMetni;
import 'main.dart' show MakuLogo, aylar, morRengi, yumusakGecis;
import 'mesajlasma_sayfasi.dart';

const List<String> kullaniciTurleri = [
  'Öğrenci',
  'Akademik personel',
  'İdari personel',
  'Diğer',
];

const List<String> siniflar = [
  'Hazırlık',
  '1',
  '2',
  '3',
  '4',
  'Lisansüstü',
];

const Color _cizgi = Color(0xFFE6DDF0);

class ProfilSayfasi extends StatefulWidget {
  const ProfilSayfasi({super.key});

  @override
  State<ProfilSayfasi> createState() => _ProfilSayfasiState();
}

class _ProfilSayfasiState extends State<ProfilSayfasi> {
  final _ad = TextEditingController();
  final _bolum = TextEditingController();
  String _tur = '';
  String _sinif = '';
  List<Map<String, dynamic>> _ilanlarim = [];
  int _bekleyenTalep = 0;
  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  User? get _kullanici => Supabase.instance.client.auth.currentUser;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  @override
  void dispose() {
    _ad.dispose();
    _bolum.dispose();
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

  Future<void> _yukle() async {
    final k = _kullanici;
    if (k != null) {
      try {
        final satir = await Supabase.instance.client
            .from('profiller')
            .select()
            .eq('id', k.id)
            .maybeSingle();
        if (satir != null) {
          _ad.text = (satir['ad'] ?? '') as String;
          _bolum.text = (satir['bolum'] ?? '') as String;
          _tur = (satir['tur'] ?? '') as String;
          _sinif = (satir['sinif'] ?? '') as String;
        }
      } catch (_) {
        // Profil yoksa veya okunamazsa boş form gösterilir
      }
      await _ilanlariYukle();
      await _talepleriSay();
    }
    if (!mounted) return;
    setState(() => _yukleniyor = false);
  }

  Future<void> _ilanlariYukle() async {
    final k = _kullanici;
    if (k == null) return;
    try {
      final veri = await Supabase.instance.client
          .from('ilanlar')
          .select('id, baslik, kayip_mi, teslim_edildi')
          .eq('user_id', k.id)
          .order('olusturma', ascending: false);
      final liste = <Map<String, dynamic>>[
        for (final s in veri) Map<String, dynamic>.from(s),
      ];
      if (!mounted) return;
      setState(() => _ilanlarim = liste);
    } catch (_) {
      // İlanlar okunamazsa liste boş kalır
    }
  }

  Future<void> _talepleriSay() async {
    final k = _kullanici;
    if (k == null) return;
    try {
      final veri = await Supabase.instance.client
          .from('konusmalar')
          .select('id')
          .eq('sahip_id', k.id)
          .eq('durum', 'beklemede');
      if (!mounted) return;
      setState(() => _bekleyenTalep = veri.length);
    } catch (_) {
      // Tablo yoksa sayaç 0 kalır
    }
  }

  Future<void> _kaydet() async {
    final k = _kullanici;
    if (k == null) return;
    setState(() => _kaydediliyor = true);
    try {
      await Supabase.instance.client.from('profiller').upsert(
        {
          'id': k.id,
          'ad': _ad.text.trim(),
          'bolum': _bolum.text.trim(),
          'tur': _tur,
          'sinif': _sinif,
          'guncelleme': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'id',
      );
      if (mounted) _mesaj('Profilin kaydedildi');
    } catch (e) {
      if (mounted) await _hataGoster('Profil kaydedilemedi', e);
    }
    if (mounted) setState(() => _kaydediliyor = false);
  }

  Future<void> _teslimEdildiYap(String id) async {
    try {
      final sonuc = await Supabase.instance.client
          .from('ilanlar')
          .update({'teslim_edildi': true})
          .eq('id', id)
          .select();
      if (sonuc.isEmpty) throw 'İlan güncellenemedi.';
      await _ilanlariYukle();
      if (mounted) _mesaj('İlan "teslim edildi" olarak işaretlendi');
    } catch (e) {
      if (mounted) await _hataGoster('İşlem yapılamadı', e);
    }
  }

  Future<void> _ilanSil(String id) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İlanı sil'),
        content: const Text('Bu ilan kalıcı olarak silinecek. Emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (onay != true) return;
    try {
      final sonuc = await Supabase.instance.client
          .from('ilanlar')
          .delete()
          .eq('id', id)
          .select();
      if (sonuc.isEmpty) throw 'İlan silinemedi.';
      await _ilanlariYukle();
      if (mounted) _mesaj('İlan silindi');
    } catch (e) {
      if (mounted) await _hataGoster('İlan silinemedi', e);
    }
  }

  Future<void> _sifreDegistir() async {
    final kontrol = TextEditingController();
    final yeni = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Şifreni değiştir'),
        content: TextField(
          controller: kontrol,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Yeni şifre (en az 6 karakter)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, kontrol.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (yeni == null) return;
    if (yeni.length < 6) {
      if (mounted) _mesaj('Şifre en az 6 karakter olmalı');
      return;
    }
    try {
      await Supabase.instance.client.auth
          .updateUser(UserAttributes(password: yeni));
      if (mounted) _mesaj('Şifren güncellendi');
    } on AuthException catch (e) {
      if (mounted) await _hataGoster('Şifre değiştirilemedi', authHataMetni(e));
    } catch (e) {
      if (mounted) await _hataGoster('Şifre değiştirilemedi', e);
    }
  }

  Future<void> _cikis() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.pop(context);
  }

  // ---- Görünüm parçaları ----

  String _sinifYazisi() {
    if (_sinif.isEmpty) return '';
    if (_sinif == 'Hazırlık' || _sinif == 'Lisansüstü') return _sinif;
    return '$_sinif. sınıf';
  }

  String _uyelikTarihi() {
    final t = DateTime.tryParse('${_kullanici?.createdAt ?? ''}')?.toLocal();
    if (t == null) return '-';
    return '${aylar[t.month - 1]} ${t.year}';
  }

  Widget _bolumEtiketi(String yazi) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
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

  Widget _kutu(List<Widget> satirlar) {
    final cocuklar = <Widget>[];
    for (var i = 0; i < satirlar.length; i++) {
      if (i > 0) cocuklar.add(const Divider(height: 1, color: _cizgi));
      cocuklar.add(satirlar[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cizgi),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: cocuklar),
    );
  }

  Widget _alan(Widget alan) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: alan,
    );
  }

  Widget _istatistik(String deger, String etiket) {
    return Expanded(
      child: Column(
        children: [
          Text(
            deger,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            etiket,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _uyelikKarti() {
    final ad = _ad.text.trim();
    final eposta = _kullanici?.email ?? '';
    final ozet = <String>[
      if (_tur.isNotEmpty) _tur,
      if (_bolum.text.trim().isNotEmpty) _bolum.text.trim(),
      if (_tur == 'Öğrenci' && _sinif.isNotEmpty) _sinifYazisi(),
    ].join(' · ');
    final bas = ad.isNotEmpty
        ? ad[0].toUpperCase()
        : (eposta.isNotEmpty ? eposta[0].toUpperCase() : '?');
    final teslim = _ilanlarim.where((i) => i['teslim_edildi'] == true).length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cizgi),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: morRengi,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: const Row(
              children: [
                MakuLogo(yukseklik: 18),
                Spacer(),
                Text(
                  'ÜYELİK KARTI',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: morRengi.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: morRengi.withAlpha(60)),
                  ),
                  child: Text(
                    bas,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: morRengi,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ad.isEmpty ? 'Adını ekle' : ad,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: ad.isEmpty ? Colors.black38 : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ozet.isEmpty
                            ? 'Bilgilerini aşağıdan tamamlayabilirsin'
                            : ozet,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        eposta,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _cizgi),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                _istatistik('${_ilanlarim.length}', 'İlan'),
                _istatistik('$teslim', 'Teslim edilen'),
                _istatistik(_uyelikTarihi(), 'Üyelik'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ilanSatiri(Map<String, dynamic> ilan) {
    final kayipMi = ilan['kayip_mi'] == true;
    final teslim = ilan['teslim_edildi'] == true;
    final id = ilan['id'] as String;
    return ListTile(
      title: Text(
        '${ilan['baslik']}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${kayipMi ? 'Kayıp ilanı' : 'Bulunan eşya'} · '
        '${teslim ? 'teslim edildi' : 'yayında'}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (secim) {
          if (secim == 'teslim') _teslimEdildiYap(id);
          if (secim == 'sil') _ilanSil(id);
        },
        itemBuilder: (_) => [
          if (!teslim)
            const PopupMenuItem(
              value: 'teslim',
              child: Text('Teslim edildi olarak işaretle'),
            ),
          const PopupMenuItem(value: 'sil', child: Text('Sil')),
        ],
      ),
    );
  }

  Widget _tikSatiri({
    required IconData ikon,
    required String yazi,
    required VoidCallback onTap,
    Widget? sag,
    Color? renk,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(ikon, size: 20, color: renk ?? Colors.black54),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                yazi,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: renk ?? Colors.black87,
                ),
              ),
            ),
            if (sag != null) sag,
            if (renk == null)
              const Icon(Icons.chevron_right, color: Colors.black38),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profilim')),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                  children: [
                    _uyelikKarti(),
                    _bolumEtiketi('Bilgilerim'),
                    _kutu([
                      _alan(
                        TextField(
                          controller: _ad,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Ad Soyad',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      _alan(
                        DropdownButtonFormField<String>(
                          value: _tur.isEmpty ? null : _tur,
                          decoration: const InputDecoration(
                            labelText: 'Ben bir',
                            border: InputBorder.none,
                          ),
                          items: [
                            for (final t in kullaniciTurleri)
                              DropdownMenuItem(value: t, child: Text(t)),
                          ],
                          onChanged: (v) => setState(() => _tur = v ?? ''),
                        ),
                      ),
                      _alan(
                        TextField(
                          controller: _bolum,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Bölüm / Fakülte',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (_tur == 'Öğrenci')
                        _alan(
                          DropdownButtonFormField<String>(
                            value: _sinif.isEmpty ? null : _sinif,
                            decoration: const InputDecoration(
                              labelText: 'Sınıf',
                              border: InputBorder.none,
                            ),
                            items: [
                              for (final s in siniflar)
                                DropdownMenuItem(value: s, child: Text(s)),
                            ],
                            onChanged: (v) => setState(() => _sinif = v ?? ''),
                          ),
                        ),
                    ]),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(4, 8, 4, 12),
                      child: Text(
                        'Adın, türün, bölümün ve sınıfın diğer kullanıcılara görünebilir. '
                        'E-postan ve telefon numaran görünmez.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                    FilledButton(
                      onPressed: _kaydediliyor ? null : _kaydet,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          _kaydediliyor ? 'Kaydediliyor...' : 'Değişiklikleri kaydet',
                        ),
                      ),
                    ),
                    _bolumEtiketi('Mesajlar'),
                    _kutu([
                      _tikSatiri(
                        ikon: Icons.chat_bubble_outline,
                        yazi: 'Mesajlarım',
                        sag: _bekleyenTalep > 0
                            ? Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: morRengi,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$_bekleyenTalep yeni',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () async {
                          await Navigator.push<void>(
                            context,
                            yumusakGecis<void>(const MesajlarimSayfasi()),
                          );
                          _talepleriSay();
                        },
                      ),
                    ]),
                    _bolumEtiketi('İlanlarım (${_ilanlarim.length})'),
                    _ilanlarim.isEmpty
                        ? _kutu([
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'Henüz ilan vermedin.',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          ])
                        : _kutu([for (final i in _ilanlarim) _ilanSatiri(i)]),
                    _bolumEtiketi('Hesap'),
                    _kutu([
                      _tikSatiri(
                        ikon: Icons.lock_outline,
                        yazi: 'Şifremi değiştir',
                        onTap: _sifreDegistir,
                      ),
                      _tikSatiri(
                        ikon: Icons.logout,
                        yazi: 'Çıkış yap',
                        renk: const Color(0xFFB3261E),
                        onTap: _cikis,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
    );
  }
}