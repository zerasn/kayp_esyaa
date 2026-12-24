import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

// Harita ilk açıldığında bu noktada durur. Şimdilik yaklaşık Burdur şehir
// merkezi. Kampüsün koordinatlarını bulunca burayı güncelleyeceğiz.
const LatLng kampusMerkezi = LatLng(37.7203, 30.2908);
const double kampusZoom = 14;

const Color _mor = Color(0xFF6C4DF6);

TileLayer _zeminKatmani() {
  return TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'maku_kayip_esya',
  );
}

Widget _kaynakYazisi() {
  return const RichAttributionWidget(
    attributions: [TextSourceAttribution('OpenStreetMap contributors')],
  );
}

Widget _igne(Color renk) {
  return Icon(
    Icons.location_on,
    color: renk,
    size: 44,
    shadows: const [Shadow(blurRadius: 6, color: Colors.black38)],
  );
}

Marker _isaret(
  LatLng konum,
  Color renk, {
  VoidCallback? onTap,
  String? ipucu,
}) {
  Widget igne = _igne(renk);
  if (ipucu != null) igne = Tooltip(message: ipucu, child: igne);
  return Marker(
    point: konum,
    width: 44,
    height: 44,
    alignment: Alignment.topCenter,
    child: GestureDetector(onTap: onTap, child: igne),
  );
}

// ---------------------------------------------------------------
// Tam ekran harita: konum seçmek veya bir konumu görmek için
// ---------------------------------------------------------------

class HaritaSecici extends StatefulWidget {
  final LatLng? baslangic;
  final bool sadeceGoster;

  const HaritaSecici({super.key, this.baslangic, this.sadeceGoster = false});

  @override
  State<HaritaSecici> createState() => _HaritaSeciciState();
}

class _HaritaSeciciState extends State<HaritaSecici> {
  LatLng? _secilen;

  @override
  void initState() {
    super.initState();
    _secilen = widget.baslangic;
  }

  @override
  Widget build(BuildContext context) {
    final secilen = _secilen;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sadeceGoster ? 'Konum' : 'Konumu işaretle'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: secilen ?? kampusMerkezi,
              initialZoom: secilen != null ? 17 : kampusZoom,
              interactionOptions: InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: widget.sadeceGoster
                  ? null
                  : (tapPosition, nokta) => setState(() => _secilen = nokta),
            ),
            children: [
              _zeminKatmani(),
              if (secilen != null)
                MarkerLayer(markers: [_isaret(secilen, _mor)]),
              _kaynakYazisi(),
            ],
          ),
          if (!widget.sadeceGoster)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Eşyanın kaybolduğu veya bulunduğu yere dokun. '
                    'İstediğin kadar yakınlaştırabilirsin.',
                  ),
                ),
              ),
            ),
          if (!widget.sadeceGoster)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: SafeArea(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            secilen == null
                                ? 'Henüz konum seçilmedi'
                                : 'Seçilen konum:\n'
                                    '${secilen.latitude.toStringAsFixed(5)}, '
                                    '${secilen.longitude.toStringAsFixed(5)}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: secilen == null
                              ? null
                              : () => Navigator.pop(context, secilen),
                          child: const Text('Bu konumu seç'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// İlan formundaki "Haritada işaretle" alanı
// ---------------------------------------------------------------

class KonumSecimAlani extends StatelessWidget {
  final LatLng? konum;
  final ValueChanged<LatLng?> onChanged;

  const KonumSecimAlani({
    super.key,
    required this.konum,
    required this.onChanged,
  });

  Future<void> _sec(BuildContext context) async {
    final sonuc = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (_) => HaritaSecici(baslangic: konum)),
    );
    if (sonuc != null) onChanged(sonuc);
  }

  @override
  Widget build(BuildContext context) {
    final k = konum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (k != null) ...[
          MiniHarita(konum: k, yukseklik: 170, onTap: () => _sec(context)),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => _sec(context),
              icon: const Icon(Icons.map_outlined),
              label: Text(k == null ? 'Haritada işaretle' : 'Konumu değiştir'),
            ),
            if (k != null)
              TextButton.icon(
                onPressed: () => onChanged(null),
                icon: const Icon(Icons.close),
                label: const Text('Konumu kaldır'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Eşyanın kaybolduğu veya bulunduğu yeri işaretlersen ilanı bulmak kolaylaşır.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------
// Küçük, dokunulunca büyüyen harita önizlemesi
// ---------------------------------------------------------------

class MiniHarita extends StatelessWidget {
  final LatLng konum;
  final double yukseklik;
  final VoidCallback? onTap;

  const MiniHarita({
    super.key,
    required this.konum,
    this.yukseklik = 200,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: yukseklik,
        child: Stack(
          children: [
            IgnorePointer(
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: konum,
                  initialZoom: 17,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  _zeminKatmani(),
                  MarkerLayer(markers: [_isaret(konum, _mor)]),
                  _kaynakYazisi(),
                ],
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Ana sayfadaki "Harita" görünümü: bütün ilanlar pinlerle
// ---------------------------------------------------------------

class HaritaNoktasi {
  final LatLng konum;
  final Color renk;
  final String baslik;
  final VoidCallback onTap;

  const HaritaNoktasi({
    required this.konum,
    required this.renk,
    required this.baslik,
    required this.onTap,
  });
}

class TumIlanlarHaritasi extends StatefulWidget {
  final List<HaritaNoktasi> noktalar;
  final double yukseklik;

  const TumIlanlarHaritasi({
    super.key,
    required this.noktalar,
    this.yukseklik = 480,
  });

  @override
  State<TumIlanlarHaritasi> createState() => _TumIlanlarHaritasiState();
}

class _TumIlanlarHaritasiState extends State<TumIlanlarHaritasi> {
  final MapController _kontrol = MapController();

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  void _yakinlastir(double fark) {
    final kamera = _kontrol.camera;
    _kontrol.move(kamera.center, kamera.zoom + fark);
  }

  @override
  Widget build(BuildContext context) {
    final noktalar = widget.noktalar;
    final konumlar = <LatLng>[for (final n in noktalar) n.konum];
    final farkli = konumlar.toSet().length > 1;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: widget.yukseklik,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _kontrol,
              options: MapOptions(
                initialCenter:
                    konumlar.isNotEmpty ? konumlar.first : kampusMerkezi,
                initialZoom: konumlar.isNotEmpty ? 16 : kampusZoom,
                initialCameraFit: farkli
                    ? CameraFit.coordinates(
                        coordinates: konumlar,
                        padding: const EdgeInsets.all(56),
                        maxZoom: 17,
                      )
                    : null,
                // Fare tekerleği kapalı: sayfayı kaydırırken harita zoom yapmasın
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.drag |
                      InteractiveFlag.pinchZoom |
                      InteractiveFlag.pinchMove |
                      InteractiveFlag.doubleTapZoom |
                      InteractiveFlag.flingAnimation,
                ),
              ),
              children: [
                _zeminKatmani(),
                MarkerLayer(
                  markers: [
                    for (final n in noktalar)
                      _isaret(n.konum, n.renk, onTap: n.onTap, ipucu: n.baslik),
                  ],
                ),
                _kaynakYazisi(),
              ],
            ),
            Positioned(
              right: 10,
              bottom: 30,
              child: Column(
                children: [
                  IconButton.filled(
                    tooltip: 'Yakınlaştır',
                    onPressed: () => _yakinlastir(1),
                    icon: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 6),
                  IconButton.filled(
                    tooltip: 'Uzaklaştır',
                    onPressed: () => _yakinlastir(-1),
                    icon: const Icon(Icons.remove),
                  ),
                ],
              ),
            ),
            if (noktalar.isEmpty)
              const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Konumu işaretlenmiş ilan yok.'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}