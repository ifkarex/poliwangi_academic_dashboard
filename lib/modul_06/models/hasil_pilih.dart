/// Hasil satu kali pemilihan lampiran. Dipakai di `switch` tanpa `default`
/// agar kompilator menandai keadaan yang terlewat.
sealed class HasilPilih {
  const HasilPilih();
}

class Berhasil extends HasilPilih {
  final String lampiran;
  const Berhasil(this.lampiran);
}

class Dibatalkan extends HasilPilih {
  const Dibatalkan();
}

class DitolakSementara extends HasilPilih {
  const DitolakSementara();
}

class DitolakPermanen extends HasilPilih {
  const DitolakPermanen();
}

class LayananMati extends HasilPilih {
  const LayananMati();
}

class Gagal extends HasilPilih {
  final String pesan;
  const Gagal(this.pesan);
}

/// Pintu ke perangkat. Layar hanya mengenal antarmuka ini, sehingga di uji
/// bisa diganti `PerangkatTiruan`.
abstract interface class PerangkatLampiran {
  Future<HasilPilih> pilihFoto();
  Future<HasilPilih> pilihBerkas();
  Future<HasilPilih> pilihLokasi();
  Future<void> bukaPengaturan();
}
