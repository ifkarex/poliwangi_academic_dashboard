/// Model tugas yang dipakai bersama oleh modul 06 sampai 15.
class Tugas {
  final String judul;
  final bool selesai;
  final String? lampiran;

  const Tugas(this.judul, {this.selesai = false, this.lampiran});

  /// Mengembalikan salinan dengan status dibalik. Objek asli tidak berubah.
  Tugas ubahStatus() =>
      Tugas(judul, selesai: !selesai, lampiran: lampiran);

  Tugas denganLampiran(String? lampiranBaru) =>
      Tugas(judul, selesai: selesai, lampiran: lampiranBaru);

  Map<String, Object?> keJson() => <String, Object?>{
        'judul': judul,
        'selesai': selesai,
        'lampiran': lampiran,
      };

  factory Tugas.dariJson(Map<String, Object?> json) => Tugas(
        json['judul'] as String? ?? 'Tanpa judul',
        selesai: json['selesai'] is bool ? json['selesai'] as bool : false,
        lampiran: json['lampiran'] as String?,
      );
}

/// Validasi judul: spasi di tepi dibuang dulu, lalu panjangnya diperiksa.
/// Mengembalikan pesan galat, atau `null` jika judul sah.
String? galatJudul(String? masukan) {
  final String bersih = (masukan ?? '').trim();
  if (bersih.length < 4) return 'Judul minimal 4 karakter.';
  return null;
}

/// Data awal yang dipakai berbagai modul.
List<Tugas> tugasAwal() => <Tugas>[
      const Tugas('Baca materi Dart'),
      const Tugas('Rancang layar daftar'),
    ];
