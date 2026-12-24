import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Supabase'in İngilizce hata mesajlarını Türkçeleştirir
String authHataMetni(AuthException e) {
  final m = e.message.toLowerCase();
  if (m.contains('invalid login credentials')) {
    return 'E-posta veya şifre hatalı.';
  }
  if (m.contains('already registered') ||
      m.contains('already been registered')) {
    return 'Bu e-posta ile zaten bir hesap var. Giriş yapmayı dene.';
  }
  if (m.contains('email not confirmed')) {
    return 'E-postanı henüz onaylamadın. Mailine gelen linke tıkla.';
  }
  if (m.contains('rate limit') || m.contains('too many')) {
    return 'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.';
  }
  if (m.contains('at least')) {
    return 'Şifre en az 6 karakter olmalı.';
  }
  return e.message;
}

// Giriş başarılı olursa sayfa kapanır ve "true" döner.
class GirisSayfasi extends StatefulWidget {
  const GirisSayfasi({super.key});

  @override
  State<GirisSayfasi> createState() => _GirisSayfasiState();
}

class _GirisSayfasiState extends State<GirisSayfasi> {
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  bool _kayitModu = false;
  bool _yukleniyor = false;
  bool _kapandi = false;
  String? _hata;
  String? _bilgi;
  StreamSubscription<AuthState>? _abonelik;

  @override
  void initState() {
    super.initState();
    // Oturum açılır açılmaz sayfayı kapat
    _abonelik = Supabase.instance.client.auth.onAuthStateChange.listen((veri) {
      if (veri.session != null) _basarili();
    });
  }

  @override
  void dispose() {
    _abonelik?.cancel();
    _eposta.dispose();
    _sifre.dispose();
    super.dispose();
  }

  void _basarili() {
    if (_kapandi || !mounted) return;
    _kapandi = true;
    Navigator.pop(context, true);
  }

  Future<void> _gonder() async {
    final eposta = _eposta.text.trim();
    final sifre = _sifre.text;

    if (eposta.isEmpty || sifre.length < 6) {
      setState(() {
        _hata = 'E-postanı yaz ve en az 6 karakterli bir şifre gir.';
        _bilgi = null;
      });
      return;
    }

    setState(() {
      _yukleniyor = true;
      _hata = null;
      _bilgi = null;
    });

    final auth = Supabase.instance.client.auth;
    try {
      if (_kayitModu) {
        final sonuc = await auth.signUp(email: eposta, password: sifre);
        if (sonuc.session == null) {
          // Oturum açılmadıysa giriş yapmayı dene
          try {
            await auth.signInWithPassword(email: eposta, password: sifre);
          } on AuthException {
            if (mounted) {
              setState(() => _bilgi =
                  'Kayıt oluşturuldu. E-postana gelen onay linkine tıkla, sonra giriş yap.');
            }
          }
        }
      } else {
        await auth.signInWithPassword(email: eposta, password: sifre);
      }
      if (auth.currentSession != null) _basarili();
    } on AuthException catch (e) {
      if (mounted) setState(() => _hata = authHataMetni(e));
    } catch (_) {
      if (mounted) {
        setState(() => _hata = 'Bir sorun oluştu. İnternet bağlantını kontrol et.');
      }
    }
    if (mounted) setState(() => _yukleniyor = false);
  }

  Future<void> _sifremiUnuttum() async {
    final eposta = _eposta.text.trim();
    if (eposta.isEmpty) {
      setState(() {
        _hata = 'Önce yukarıya e-postanı yaz, sonra "Şifremi unuttum"a bas.';
        _bilgi = null;
      });
      return;
    }
    setState(() {
      _yukleniyor = true;
      _hata = null;
      _bilgi = null;
    });
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        eposta,
        redirectTo: kIsWeb ? Uri.base.origin : null,
      );
      if (mounted) {
        setState(() => _bilgi =
            'Şifre yenileme bağlantısı e-postana gönderildi. Gelen kutunu ve gereksiz klasörünü kontrol et.');
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _hata = authHataMetni(e));
    } catch (_) {
      if (mounted) {
        setState(() => _hata = 'Bir sorun oluştu. İnternet bağlantını kontrol et.');
      }
    }
    if (mounted) setState(() => _yukleniyor = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.travel_explore,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  _kayitModu ? 'Hesap oluştur' : 'Giriş yap',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'İlan vermek ve ilan sahipleriyle iletişim kurmak için giriş yapman gerekiyor.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _eposta,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _sifre,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Şifre (en az 6 karakter)',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onSubmitted: (_) => _gonder(),
                ),
                if (!_kayitModu)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _yukleniyor ? null : _sifremiUnuttum,
                      child: const Text('Şifremi unuttum'),
                    ),
                  ),
                if (_hata != null) ...[
                  const SizedBox(height: 8),
                  Text(_hata!, style: const TextStyle(color: Colors.red)),
                ],
                if (_bilgi != null) ...[
                  const SizedBox(height: 8),
                  Text(_bilgi!, style: const TextStyle(color: Colors.green)),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _yukleniyor ? null : _gonder,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: _yukleniyor
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _kayitModu ? 'Kayıt ol' : 'Giriş yap',
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _kayitModu = !_kayitModu;
                    _hata = null;
                    _bilgi = null;
                  }),
                  child: Text(
                    _kayitModu
                        ? 'Zaten hesabın var mı? Giriş yap'
                        : 'Hesabın yok mu? Kayıt ol',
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

// Şifre yenileme linkine tıklayınca açılan sayfa
class YeniSifreSayfasi extends StatefulWidget {
  const YeniSifreSayfasi({super.key});

  @override
  State<YeniSifreSayfasi> createState() => _YeniSifreSayfasiState();
}

class _YeniSifreSayfasiState extends State<YeniSifreSayfasi> {
  final _sifre = TextEditingController();
  final _tekrar = TextEditingController();
  bool _yukleniyor = false;
  String? _hata;

  @override
  void dispose() {
    _sifre.dispose();
    _tekrar.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (_sifre.text.length < 6) {
      setState(() => _hata = 'Şifre en az 6 karakter olmalı.');
      return;
    }
    if (_sifre.text != _tekrar.text) {
      setState(() => _hata = 'İki şifre birbiriyle aynı değil.');
      return;
    }
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });
    try {
      await Supabase.instance.client.auth
          .updateUser(UserAttributes(password: _sifre.text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şifren güncellendi')),
      );
      Navigator.pop(context);
      return;
    } on AuthException catch (e) {
      if (mounted) setState(() => _hata = authHataMetni(e));
    } catch (_) {
      if (mounted) setState(() => _hata = 'Bir sorun oluştu. Tekrar dene.');
    }
    if (mounted) setState(() => _yukleniyor = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni şifre belirle')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _sifre,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Yeni şifre',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tekrar,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Yeni şifre (tekrar)',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onSubmitted: (_) => _kaydet(),
                ),
                if (_hata != null) ...[
                  const SizedBox(height: 12),
                  Text(_hata!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _yukleniyor ? null : _kaydet,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Şifreyi kaydet'),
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