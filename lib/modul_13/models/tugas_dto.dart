import '../../modul_06/models/tugas.dart';
import '../../modul_12/models/rekaman_tugas.dart';

/// Bentuk tugas di jaringan (JSON). Dipisah dari `Tugas` agar perubahan
/// format server tidak merambat ke layar.
class TugasDto {
  final int? id;
  final String judul;
  final bool selesai;
  final String? lampiran;

  const TugasDto({
    this.id,
    required this.judul,
    this.selesai = false,
    this.lampiran,
  });

  factory TugasDto.dariTugas(Tugas t, {int? id}) => TugasDto(
        id: id,
        judul: t.judul,
        selesai: t.selesai,
        lampiran: t.lampiran,
      );

  factory TugasDto.dariJson(Map<String, Object?> json) => TugasDto(
        id: json['id'] as int?,
        judul: json['judul'] as String? ?? '',
        selesai: json['selesai'] as bool? ?? false,
        lampiran: json['lampiran'] as String?,
      );

  Map<String, Object?> keJson() => <String, Object?>{
        if (id != null) 'id': id,
        'judul': judul,
        'selesai': selesai,
        'lampiran': lampiran,
      };

  RekamanTugas keRekaman() => RekamanTugas(
        id ?? 0,
        Tugas(judul, selesai: selesai, lampiran: lampiran),
      );
}

/// Satu halaman hasil `GET /tugas?halaman=N&batas=M`.
class HalamanDto {
  final List<TugasDto> isi;
  final int halaman;
  final int batas;
  final int total;

  /// Terisi bila halaman ini berasal dari cache (data lama), bukan server.
  final DateTime? dariCache;

  const HalamanDto({
    required this.isi,
    required this.halaman,
    required this.batas,
    required this.total,
    this.dariCache,
  });

  bool get adaLagi => halaman * batas < total;

  factory HalamanDto.dariJson(Map<String, Object?> json, {DateTime? dariCache}) {
    final List<Object?> mentah = json['isi'] as List<Object?>? ?? <Object?>[];
    return HalamanDto(
      isi: <TugasDto>[
        for (final Object? e in mentah)
          TugasDto.dariJson(e as Map<String, Object?>),
      ],
      halaman: json['halaman'] as int? ?? 1,
      batas: json['batas'] as int? ?? mentah.length,
      total: json['total'] as int? ?? mentah.length,
      dariCache: dariCache,
    );
  }

  Map<String, Object?> keJson() => <String, Object?>{
        'isi': <Map<String, Object?>>[for (final TugasDto t in isi) t.keJson()],
        'halaman': halaman,
        'batas': batas,
        'total': total,
      };
}
