import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logika_himpunan.dart';

// ======================= TEMA =======================
const Color kPrimer = Color(0xFFF2506E);
const Color kPrimerSoft = Color(0xFFFFE3E8);
const Color kTinta = Color(0xFF2A1B2E);
const Color kRedup = Color(0xFF9A8A93);
const Color kLembar = Color(0xFFFBF5F7);
const Color kHijau = Color(0xFF2FA77A);
const Color kHijauSoft = Color(0xFFE3F7EE);
const Color kAmber = Color(0xFFE0802F);
const Color kAmberSoft = Color(0xFFFFEBD9);

const LinearGradient kGradLatar = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFF9A593), Color(0xFFF65C7A)],
);
const LinearGradient kGradTombol = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF8FA3), Color(0xFFF2506E)],
);

const List<List<Color>> kAvatar = [
  [Color(0xFFFFE3E8), Color(0xFFF2506E)],
  [Color(0xFFE3F7EE), Color(0xFF2FA77A)],
  [Color(0xFFFFEBD9), Color(0xFFE0802F)],
  [Color(0xFFE2ECFF), Color(0xFF3A6FD8)],
  [Color(0xFFEFE3FF), Color(0xFF7A4FD6)],
];

/// [warna teks, warna latar] sesuai tinggi rendahnya persen kesamaan.
List<Color> warnaPersen(double p) {
  if (p >= 60) return [kHijau, kHijauSoft];
  if (p >= 30) return [kPrimer, kPrimerSoft];
  return [kAmber, kAmberSoft];
}

// Arah pandangan maskot (-1..1), diperbarui dari sentuhan / kursor.
final ValueNotifier<Offset> pandangan = ValueNotifier(Offset.zero);
DateTime? terakhirSentuh;

// ======================= STATE =======================
class AppState extends ChangeNotifier {
  static const String _kunci = 'data_mahasiswa';
  Map<String, Set<String>> data = {};
  String user = '';

  Future<void> muat() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final teks = prefs.getString(_kunci);
      if (teks != null) {
        final d = dekode(teks);
        if (d.isNotEmpty) data = d;
      }
    } catch (_) {}
    if (data.isEmpty) {
      data = {for (final e in dataAwal.entries) e.key: {...e.value}};
    }
    user = (data.keys.toList()..sort()).first;
  }

  Future<void> _simpan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kunci, enkode(data));
    } catch (_) {}
  }

  void ganti(String nama) {
    user = nama;
    notifyListeners();
  }

  /// Mengembalikan pesan kesalahan, atau null jika berhasil.
  String? tambah(String namaMentah, Set<String> minat) {
    final nama = namaMentah.trim().split(RegExp(r'\s+')).join(' ');
    if (nama.isEmpty) return 'Nama belum diisi.';
    if (data.keys.any((n) => n.toLowerCase() == nama.toLowerCase())) {
      return 'Nama $nama sudah ada. Gunakan nama lain.';
    }
    if (minat.isEmpty) return 'Pilih minimal satu minat.';
    data[nama] = {...minat};
    user = nama;
    _simpan();
    notifyListeners();
    return null;
  }
}

// ======================= MAIN =======================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.muat();
  runApp(TemanSetApp(state: state));
}

class TemanSetApp extends StatelessWidget {
  final AppState state;
  const TemanSetApp({super.key, required this.state});

  void _arahkan(BuildContext context, Offset p) {
    final size = MediaQuery.of(context).size;
    if (size.width == 0 || size.height == 0) return;
    pandangan.value = Offset(
      ((p.dx / size.width) - 0.5) * 2,
      ((p.dy / size.height) - 0.5) * 2,
    );
    terakhirSentuh = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TemanSet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimer),
        scaffoldBackgroundColor: kLembar,
      ),
      builder: (context, child) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) => _arahkan(context, e.position),
        onPointerMove: (e) => _arahkan(context, e.position),
        onPointerHover: (e) => _arahkan(context, e.position),
        child: child,
      ),
      home: Shell(state: state),
    );
  }
}

// ======================= KOMPONEN UMUM =======================
class Kartu extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Kartu({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x14B0325A), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

class Pil extends StatelessWidget {
  final String label;
  final Color fg;
  final Color bg;
  final VoidCallback? onTap;
  const Pil({super.key, required this.label, required this.fg, required this.bg, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
      ),
    );
  }
}

class Lembar extends StatelessWidget {
  final Widget child;
  const Lembar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: kLembar,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
        child: child,
      ),
    );
  }
}

class TombolPil extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const TombolPil({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 62,
        padding: const EdgeInsets.only(left: 28, right: 8),
        decoration: BoxDecoration(
          gradient: kGradTombol,
          borderRadius: BorderRadius.circular(31),
          boxShadow: const [
            BoxShadow(color: Color(0x55F2506E), blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: Text(label,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_forward_rounded, color: kPrimer),
            ),
          ],
        ),
      ),
    );
  }
}

class BatangProgres extends StatelessWidget {
  final double persen;
  final Color latar;
  const BatangProgres({super.key, required this.persen, required this.latar});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 8,
        color: latar,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: (persen / 100).clamp(0.0, 1.0),
            child: Container(
              height: 8,
              decoration: const BoxDecoration(gradient: kGradTombol),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================= MASKOT =======================
class Maskot extends StatefulWidget {
  final double ukuran;
  const Maskot({super.key, this.ukuran = 200});

  @override
  State<Maskot> createState() => _MaskotState();
}

class _MaskotState extends State<Maskot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  Offset _mata = Offset.zero;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_ctl, pandangan]),
      builder: (context, _) {
        final t = _ctl.value * 6; // detik, berulang tiap 6 detik
        final baru = terakhirSentuh != null &&
            DateTime.now().difference(terakhirSentuh!).inSeconds < 4;
        final target = baru
            ? pandangan.value
            : Offset(math.sin(t * 2 * math.pi / 6) * 0.8,
                math.cos(t * 2 * math.pi / 3) * 0.4);
        _mata = Offset.lerp(_mata, target, 0.15)!;
        return CustomPaint(
          size: Size.square(widget.ukuran),
          painter: _MaskotPainter(t: t, mata: _mata),
        );
      },
    );
  }
}

class _MaskotPainter extends CustomPainter {
  final double t;
  final Offset mata;
  _MaskotPainter({required this.t, required this.mata});

  double _kedip() {
    for (final c in const [2.5, 5.0]) {
      final d = (t - c).abs();
      if (d < 0.12) return 1 - d / 0.12;
    }
    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bob = math.sin(t * 2 * math.pi / 3) * s * 0.02;
    canvas.translate(0, bob);
    final c = Offset(s / 2, s * 0.54);
    final r = s * 0.38;

    // bayangan
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, c.dy + r * 1.08), width: r * 1.4, height: r * 0.22),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
    );

    // telinga
    final telinga = Paint()..color = const Color(0xFFE63F5F);
    for (final sisi in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(c.dx + sisi * r * 0.40, c.dy - r * 0.85)
        ..lineTo(c.dx + sisi * r * 0.98, c.dy - r * 1.12)
        ..lineTo(c.dx + sisi * r * 0.95, c.dy - r * 0.30)
        ..close();
      canvas.drawPath(p, telinga);
    }

    // badan
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFFF9BAD), Color(0xFFF2506E)],
        ).createShader(rect),
    );

    // bulu
    final acak = math.Random(7);
    final bulu = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.012;
    for (int i = 0; i < 130; i++) {
      final sudut = acak.nextDouble() * 2 * math.pi;
      final jarak = r * (0.55 + 0.5 * acak.nextDouble());
      final arah = Offset(math.cos(sudut), math.sin(sudut));
      final awal = c + arah * jarak;
      bulu.color = i.isEven ? const Color(0xAAFFC2CD) : const Color(0x88D63A58);
      canvas.drawLine(awal, awal + arah * r * 0.13, bulu);
    }

    // mata
    final er = r * 0.34;
    final tinggi = 1 - 0.92 * _kedip();
    for (final sisi in const [-1.0, 1.0]) {
      final pusat = Offset(c.dx + sisi * r * 0.40, c.dy - r * 0.10);
      final oval = Rect.fromCenter(center: pusat, width: er * 2, height: er * 2 * tinggi);
      canvas.drawOval(oval, Paint()..color = Colors.white);
      canvas.save();
      canvas.clipPath(Path()..addOval(oval));
      final pp = pusat + Offset(mata.dx * er * 0.42, mata.dy * er * 0.42);
      canvas.drawCircle(pp, er * 0.56, Paint()..color = const Color(0xFF1C1020));
      canvas.drawCircle(pp + Offset(-er * 0.18, -er * 0.2), er * 0.15,
          Paint()..color = Colors.white);
      canvas.restore();
    }

    // hidung
    final hidung = Offset(c.dx, c.dy + r * 0.28);
    canvas.drawOval(
      Rect.fromCenter(center: hidung, width: r * 0.26, height: r * 0.18),
      Paint()..color = const Color(0xFFFF7E94),
    );
  }

  @override
  bool shouldRepaint(covariant _MaskotPainter old) => old.t != t || old.mata != mata;
}

// ======================= SHELL + NAVIGASI =======================
class Shell extends StatefulWidget {
  final AppState state;
  const Shell({super.key, required this.state});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  Widget _item(int i, IconData ikon) {
    final aktif = _tab == i;
    return GestureDetector(
      onTap: () => setState(() => _tab = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: aktif ? kGradTombol : null,
        ),
        child: Icon(ikon, color: aktif ? Colors.white : kRedup),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _tab,
            children: [
              BerandaPage(state: widget.state),
              TambahPage(state: widget.state, onSelesai: () => setState(() => _tab = 0)),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bawah + 16,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: const [
                    BoxShadow(color: Color(0x29B0325A), blurRadius: 24, offset: Offset(0, 8)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _item(0, Icons.home_rounded),
                    const SizedBox(width: 8),
                    _item(1, Icons.person_add_alt_1_rounded),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================= BERANDA =======================
class BerandaPage extends StatelessWidget {
  final AppState state;
  const BerandaPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final minat = state.data[state.user] ?? <String>{};
        final daftar = rekomendasi(state.user, state.data);
        final nama = state.data.keys.toList()..sort();
        return Container(
          decoration: const BoxDecoration(gradient: kGradLatar),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(
                  height: 290,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Maskot(ukuran: 230),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0x33FFFFFF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('${daftar.length} teman',
                              style: const TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      Positioned(
                        right: 20,
                        top: 8,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFFFE9A8),
                          child: Text(state.user.isEmpty ? '?' : state.user[0].toUpperCase(),
                              style: const TextStyle(
                                  color: kTinta, fontWeight: FontWeight.w800)),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 14,
                        child: Text('Halo, ${state.user}!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                height: 1.0)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Lembar(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 130),
                      children: [
                        const Text('Masuk sebagai',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kTinta)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: nama.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final aktif = nama[i] == state.user;
                              return Pil(
                                label: nama[i],
                                fg: aktif ? Colors.white : kTinta,
                                bg: aktif ? kPrimer : Colors.white,
                                onTap: () => state.ganti(nama[i]),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        Kartu(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text('Minatmu',
                                        style: TextStyle(
                                            fontSize: 16, fontWeight: FontWeight.w800, color: kTinta)),
                                  ),
                                  Text('${minat.length} minat',
                                      style: const TextStyle(color: kRedup, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: (minat.toList()..sort())
                                    .map((m) => Pil(label: m, fg: kPrimer, bg: kPrimerSoft))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        Row(
                          children: const [
                            Expanded(
                              child: Text('Rekomendasi teman',
                                  style: TextStyle(
                                      fontSize: 17, fontWeight: FontWeight.w800, color: kTinta)),
                            ),
                            Text('kesamaan tertinggi dulu',
                                style: TextStyle(color: kRedup, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (daftar.isEmpty)
                          const Text('Belum ada teman lain. Tambahkan lewat menu bawah.',
                              style: TextStyle(color: kRedup)),
                        for (final h in daftar) ...[
                          KartuTeman(
                            h: h,
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => DetailPage(
                                  user: state.user, target: h.nama, data: state.data),
                            )),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class KartuTeman extends StatelessWidget {
  final Rekomendasi h;
  final VoidCallback onTap;
  const KartuTeman({super.key, required this.h, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final w = warnaPersen(h.hasil.persen);
    final av = kAvatar[h.nama.codeUnits.fold<int>(0, (a, b) => a + b) % kAvatar.length];
    final sama = h.hasil.irisan.isEmpty
        ? 'Belum ada minat yang sama'
        : 'Sama: ${(h.hasil.irisan.toList()..sort()).join(', ')}';
    return GestureDetector(
      onTap: onTap,
      child: Kartu(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: av[0],
              child: Text(h.nama[0].toUpperCase(),
                  style: TextStyle(color: av[1], fontWeight: FontWeight.w900, fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(h.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800, color: kTinta)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: w[1], borderRadius: BorderRadius.circular(14)),
                        child: Text('${formatPersen(h.hasil.persen)}%',
                            style: TextStyle(
                                color: w[0], fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(sama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kRedup, fontSize: 12)),
                  const SizedBox(height: 10),
                  BatangProgres(persen: h.hasil.persen, latar: const Color(0xFFF3E6EA)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= DETAIL =======================
class DetailPage extends StatelessWidget {
  final String user;
  final String target;
  final Map<String, Set<String>> data;
  const DetailPage({super.key, required this.user, required this.target, required this.data});

  Widget _stat(IconData ikon, Color warna, Color latar, String nilai, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x14B0325A), blurRadius: 16, offset: Offset(0, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(10)),
              child: Icon(ikon, size: 18, color: warna),
            ),
            const SizedBox(height: 10),
            Text(nilai,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: kTinta)),
            Text(label, style: const TextStyle(fontSize: 11, color: kRedup)),
          ],
        ),
      ),
    );
  }

  Widget _blok(String judul, String simbol, Set<String> himpunan, Color fg, Color bg) {
    final urut = himpunan.toList()..sort();
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(judul,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w800, color: kTinta)),
              ),
              Text(simbol,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800, color: kRedup)),
            ],
          ),
          const SizedBox(height: 12),
          if (urut.isEmpty)
            const Text('∅  (himpunan kosong)', style: TextStyle(color: kRedup))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: urut.map((m) => Pil(label: m, fg: fg, bg: bg)).toList(),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = data[user] ?? <String>{};
    final b = data[target] ?? <String>{};
    final k = hitungKesamaan(a, b);
    final w = warnaPersen(k.persen);
    final p = formatPersen(k.persen);
    final bawah = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: kGradLatar),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 250,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Maskot(ukuran: 190),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          top: 8,
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                  color: Color(0x33FFFFFF), shape: BoxShape.circle),
                              child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 10,
                          child: Text('$user & $target',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Lembar(
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(20, 22, 20, 110 + bawah),
                        children: [
                          Row(
                            children: [
                              _stat(Icons.favorite_rounded, kHijau, kHijauSoft,
                                  '${k.irisan.length}', 'Minat sama'),
                              const SizedBox(width: 10),
                              _stat(Icons.layers_rounded, kAmber, kAmberSoft,
                                  '${k.gabungan.length}', 'Minat gabungan'),
                              const SizedBox(width: 10),
                              _stat(Icons.percent_rounded, kPrimer, kPrimerSoft, '$p%',
                                  'Kesamaan'),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text('Operasi himpunan',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w800, color: kTinta)),
                          const SizedBox(height: 12),
                          _blok('Minat $user', 'A', a, kPrimer, kPrimerSoft),
                          const SizedBox(height: 12),
                          _blok('Minat $target', 'B', b, kAmber, kAmberSoft),
                          const SizedBox(height: 12),
                          _blok('Irisan: minat yang sama', 'A ∩ B', k.irisan, kHijau, kHijauSoft),
                          const SizedBox(height: 12),
                          _blok('Gabungan: semua minat', 'A ∪ B', k.gabungan, kTinta,
                              const Color(0xFFF3E6EA)),
                          const SizedBox(height: 12),
                          Kartu(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Perhitungan',
                                    style: TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w800, color: kTinta)),
                                const SizedBox(height: 10),
                                const Text('kesamaan = |A ∩ B| ÷ |A ∪ B| × 100%',
                                    style: TextStyle(color: kRedup, fontSize: 13)),
                                const SizedBox(height: 8),
                                Text('= ${k.irisan.length} ÷ ${k.gabungan.length} × 100% = $p%',
                                    style: TextStyle(
                                        color: w[0], fontSize: 18, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: bawah + 16,
                child: TombolPil(label: 'Kembali', onTap: () => Navigator.of(context).pop()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================= TAMBAH MAHASISWA =======================
class TambahPage extends StatefulWidget {
  final AppState state;
  final VoidCallback onSelesai;
  const TambahPage({super.key, required this.state, required this.onSelesai});

  @override
  State<TambahPage> createState() => _TambahPageState();
}

class _TambahPageState extends State<TambahPage> {
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _minat = TextEditingController();
  final Set<String> _pilih = {};
  String _pesan = '';

  @override
  void dispose() {
    _nama.dispose();
    _minat.dispose();
    super.dispose();
  }

  InputDecoration _hiasan(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFFFF0F3),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      );

  void _tambahMinat() {
    final m = normalisasi(_minat.text);
    if (m.isEmpty) return;
    setState(() {
      _pilih.add(m);
      _minat.clear();
      _pesan = '';
    });
  }

  void _simpan() {
    final err = widget.state.tambah(_nama.text, _pilih);
    if (err != null) {
      setState(() => _pesan = err);
      return;
    }
    setState(() {
      _pilih.clear();
      _nama.clear();
      _minat.clear();
      _pesan = '';
    });
    FocusScope.of(context).unfocus();
    widget.onSelesai();
  }

  @override
  Widget build(BuildContext context) {
    final semua = <String>{...presetMinat, ..._pilih};
    for (final m in widget.state.data.values) {
      semua.addAll(m);
    }
    final urut = [
      ...presetMinat.where(semua.contains),
      ...(semua.difference(presetMinat.toSet()).toList()..sort()),
    ];

    return Container(
      decoration: const BoxDecoration(gradient: kGradLatar),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Maskot(ukuran: 140),
                    ),
                  ),
                  const Positioned(
                    left: 20,
                    right: 20,
                    bottom: 12,
                    child: Text('Tambah teman',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            height: 1.0)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Lembar(
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 130),
                  children: [
                    Kartu(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nama',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w800, color: kTinta)),
                          const SizedBox(height: 10),
                          TextField(controller: _nama, decoration: _hiasan('Contoh: Rina')),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const Expanded(
                                child: Text('Pilih minat',
                                    style: TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w800, color: kTinta)),
                              ),
                              Text('${_pilih.length} dipilih',
                                  style: const TextStyle(color: kRedup, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: urut.map((m) {
                              final aktif = _pilih.contains(m);
                              return Pil(
                                label: m,
                                fg: aktif ? Colors.white : kTinta,
                                bg: aktif ? kPrimer : const Color(0xFFF3E6EA),
                                onTap: () => setState(() {
                                  aktif ? _pilih.remove(m) : _pilih.add(m);
                                  _pesan = '';
                                }),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          const Text('Minat lain',
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w800, color: kTinta)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _minat,
                                  decoration: _hiasan('Contoh: Badminton'),
                                  onSubmitted: (_) => _tambahMinat(),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Pil(
                                label: 'Tambah',
                                fg: kPrimer,
                                bg: kPrimerSoft,
                                onTap: _tambahMinat,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (_pesan.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(_pesan,
                          style: const TextStyle(
                              color: Color(0xFFD6455D), fontWeight: FontWeight.w700)),
                    ],
                    const SizedBox(height: 20),
                    TombolPil(label: 'Simpan mahasiswa', onTap: _simpan),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
