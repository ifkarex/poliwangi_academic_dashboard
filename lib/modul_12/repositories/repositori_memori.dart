import '../../modul_06/models/tugas.dart';
import '../models/rekaman_tugas.dart';
import 'repositori_tugas.dart';

/// Tanpa Service: data hanya di memori. ID baru = ID terbesar + 1.
class RepositoriMemori implements RepositoriTugas {
  final List<RekamanTugas> _data;

  RepositoriMemori([List<RekamanTugas>? awal])
      : _data = List<RekamanTugas>.of(awal ?? dataAwalRekaman());

  @override
  Future<List<RekamanTugas>> baca() async => List<RekamanTugas>.of(_data);

  @override
  Future<void> tambah(Tugas tugas) async {
    _data.add(RekamanTugas(idBerikutnya(_data), tugas));
  }

  @override
  Future<void> ubah(RekamanTugas rekaman) async {
    final int i = _data.indexWhere((RekamanTugas r) => r.id == rekaman.id);
    if (i >= 0) _data[i] = rekaman;
  }

  @override
  Future<void> hapus(int id) async {
    _data.removeWhere((RekamanTugas r) => r.id == id);
  }
}

List<RekamanTugas> dataAwalRekaman() {
  final List<Tugas> awal = tugasAwal();
  return <RekamanTugas>[
    for (int i = 0; i < awal.length; i++) RekamanTugas(i + 1, awal[i]),
  ];
}

int idBerikutnya(List<RekamanTugas> data) {
  int terbesar = 0;
  for (final RekamanTugas r in data) {
    if (r.id > terbesar) terbesar = r.id;
  }
  return terbesar + 1;
}
