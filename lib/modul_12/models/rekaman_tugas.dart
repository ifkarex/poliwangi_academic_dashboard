import '../../modul_06/models/tugas.dart';

/// `Tugas` yang dibungkus ID, supaya tugas bisa dicari, diubah, dan dihapus
/// berdasarkan identitas (bukan posisi di daftar).
class RekamanTugas {
  final int id;
  final Tugas tugas;
  const RekamanTugas(this.id, this.tugas);

  RekamanTugas denganTugas(Tugas baru) => RekamanTugas(id, baru);

  Map<String, Object?> keJson() => <String, Object?>{
        'id': id,
        ...tugas.keJson(),
      };

  factory RekamanTugas.dariJson(Map<String, Object?> json) => RekamanTugas(
        json['id'] as int,
        Tugas.dariJson(json),
      );
}
