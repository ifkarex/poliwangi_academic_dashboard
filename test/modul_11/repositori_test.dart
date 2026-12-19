import 'package:flutter_test/flutter_test.dart';
import 'package:poliwangi_academic_dashboard/modul_06/models/tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_09/services/simulasi_tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_10/state/daftar_tugas_notifier.dart';
import 'package:poliwangi_academic_dashboard/modul_11/repositories/repositori_memori.dart';
import 'package:poliwangi_academic_dashboard/modul_11/repositories/repositori_tugas.dart';
import 'package:poliwangi_academic_dashboard/modul_11/services/service_tugas.dart';

class ServicePalsu implements ServiceTugas {
  @override
  Future<List<BarisMentah>> ambilMentah(Skenario skenario) async {
    return <BarisMentah>[
      <String, Object?>{'judul': 'Uji pemetaan', 'selesai': true},
      <String, Object?>{'judul': 'Tanpa kunci selesai'},
    ];
  }
}

class RepositoriPalsu implements RepositoriTugas {
  Skenario? skenarioTerakhir;

  @override
  Future<List<Tugas>> ambil(Skenario skenario) async {
    skenarioTerakhir = skenario;
    switch (skenario) {
      case Skenario.berhasil:
        return <Tugas>[const Tugas('Satu'), const Tugas('Dua')];
      case Skenario.kosong:
        return <Tugas>[];
      case Skenario.gagal:
        throw StateError('gagal');
    }
  }
}

void main() {
  test('RepositoriMemori memetakan judul dan selesai ke Tugas', () async {
    final List<Tugas> hasil =
        await RepositoriMemori(ServicePalsu()).ambil(Skenario.berhasil);

    expect(hasil.length, 2);
    expect(hasil[0].judul, 'Uji pemetaan');
    expect(hasil[0].selesai, isTrue);
    // Kunci `selesai` tidak ada -> nilai bawaan false.
    expect(hasil[1].selesai, isFalse);
  });

  test('ServiceFixture: tiga skenario', () async {
    const RepositoriMemori repo = RepositoriMemori(ServiceFixture());

    final List<Tugas> isi = await repo.ambil(Skenario.berhasil);
    expect(isi.map((Tugas t) => t.judul), <String>['Tugas dari fixture']);

    expect(await repo.ambil(Skenario.kosong), isEmpty);
    await expectLater(repo.ambil(Skenario.gagal), throwsStateError);
  });

  test('ViewModel memakai RepositoriPalsu untuk ketiga skenario', () async {
    final RepositoriPalsu repo = RepositoriPalsu();
    final DaftarTugasNotifier vm = DaftarTugasNotifier(pemuat: repo.ambil);

    await vm.muat(Skenario.berhasil);
    expect(repo.skenarioTerakhir, Skenario.berhasil);
    expect(vm.daftar.length, 2);
    expect(vm.gagal, isFalse);

    await vm.muat(Skenario.kosong);
    expect(vm.daftar, isEmpty);

    await vm.muat(Skenario.gagal);
    expect(vm.gagal, isTrue);
    expect(vm.memuat, isFalse);
  });
}
