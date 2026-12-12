// Logika inti TemanSet: operasi himpunan untuk rekomendasi teman.
// Dipisah dari tampilan supaya mudah dijelaskan di laporan Matematika Diskrit.
//
// Rumus kesamaan (Jaccard):  kesamaan = |A ∩ B| / |A ∪ B| × 100%

import 'dart:convert';

const List<String> presetMinat = [
  'Coding', 'Musik', 'Game', 'Desain', 'Fotografi', 'Olahraga',
  'Membaca', 'Traveling', 'Film', 'Memasak', 'Basket', 'Anime',
];

// Data contoh. Andi dan Budi sama dengan contoh A dan B di soal.
final Map<String, Set<String>> dataAwal = {
  'Andi': {'Coding', 'Musik', 'Game', 'Desain'},
  'Budi': {'Coding', 'Game', 'Fotografi'},
  'Citra': {'Musik', 'Desain', 'Fotografi', 'Traveling'},
  'Dewi': {'Membaca', 'Film', 'Memasak'},
  'Eko': {'Game', 'Basket', 'Olahraga', 'Anime'},
  'Farah': {'Coding', 'Desain', 'Anime', 'Game'},
  'Gilang': {'Musik', 'Film', 'Traveling'},
};

/// Rapikan teks minat: '  cOding ' -> 'Coding'.
/// Supaya 'coding' dan 'Coding' dianggap elemen yang sama.
String normalisasi(String teks) {
  final kata = teks.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
  return kata
      .map((k) => k[0].toUpperCase() + k.substring(1).toLowerCase())
      .join(' ');
}

class Kecocokan {
  final Set<String> irisan; // A ∩ B : minat yang sama
  final Set<String> gabungan; // A ∪ B : semua minat tanpa duplikasi
  final double persen;
  const Kecocokan(this.irisan, this.gabungan, this.persen);
}

Kecocokan hitungKesamaan(Set<String> a, Set<String> b) {
  final irisan = a.intersection(b);
  final gabungan = a.union(b);
  final persen =
      gabungan.isEmpty ? 0.0 : irisan.length / gabungan.length * 100;
  return Kecocokan(irisan, gabungan, persen);
}

class Rekomendasi {
  final String nama;
  final Set<String> minat;
  final Kecocokan hasil;
  const Rekomendasi(this.nama, this.minat, this.hasil);
}

/// Daftar teman untuk [nama], urut dari kesamaan tertinggi.
/// Jika persen sama: minat sama lebih banyak dulu, lalu urut abjad.
List<Rekomendasi> rekomendasi(String nama, Map<String, Set<String>> data) {
  final milik = data[nama] ?? <String>{};
  final daftar = <Rekomendasi>[];
  data.forEach((lain, minat) {
    if (lain == nama) return;
    daftar.add(Rekomendasi(lain, minat, hitungKesamaan(milik, minat)));
  });
  daftar.sort((x, y) {
    final p = y.hasil.persen.compareTo(x.hasil.persen);
    if (p != 0) return p;
    final i = y.hasil.irisan.length.compareTo(x.hasil.irisan.length);
    if (i != 0) return i;
    return x.nama.toLowerCase().compareTo(y.nama.toLowerCase());
  });
  return daftar;
}

/// {'Game','Coding'} -> '{Coding, Game}' ; himpunan kosong -> '{ }'
String formatHimpunan(Set<String> s) {
  if (s.isEmpty) return '{ }';
  final urut = s.toList()..sort();
  return '{${urut.join(', ')}}';
}

/// 40.0 -> '40' ; 33.333 -> '33.3'
String formatPersen(double p) {
  final t = p.toStringAsFixed(1);
  return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
}

String enkode(Map<String, Set<String>> data) => jsonEncode(
    data.map((k, v) => MapEntry(k, (v.toList()..sort()))));

Map<String, Set<String>> dekode(String teks) {
  final mentah = jsonDecode(teks) as Map<String, dynamic>;
  return mentah.map((k, v) => MapEntry(
      k, (v as List).map((e) => normalisasi(e.toString())).toSet()));
}
