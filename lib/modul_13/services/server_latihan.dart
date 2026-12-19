import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Server latihan DI DALAM aplikasi (`MockClient`). Tidak ada jaringan atau
/// TLS sungguhan. Perilakunya meniru REST API sederhana:
///
/// - `GET /tugas`                      -> 200 daftar lengkap
/// - `GET /tugas?halaman=N&batas=M`    -> 200 `{isi, halaman, batas, total}`;
///                                        400 bila halaman < 1 atau batas di luar 1-50
/// - `POST /tugas`                     -> 201 tugas baru
/// - `PUT /tugas/{id}`                 -> 200 tugas diubah
/// - `DELETE /tugas/{id}`              -> 204 tanpa isi
/// - `POST /masuk`                     -> 200 `{token}` untuk mahasiswa/latihan, selain itu 401
///
/// Dengan `butuhToken: true`, semua `/tugas` menjawab 401 tanpa token sah.
class ServerLatihan {
  final bool butuhToken;
  final List<Map<String, Object?>> _data;
  int _idBerikut;
  int? _gangguan;
  String? _tokenAktif;
  int _nomorToken = 0;

  /// Jumlah permintaan yang sudah diterima (berguna untuk uji).
  int jumlahPermintaan = 0;

  ServerLatihan({int jumlah = 12, this.butuhToken = false})
      : _data = <Map<String, Object?>>[
          for (int i = 1; i <= jumlah; i++)
            <String, Object?>{
              'id': i,
              'judul': 'Tugas nomor $i',
              'selesai': false,
              'lampiran': null,
            },
        ],
        _idBerikut = jumlah + 1;

  late final MockClient klien = MockClient(_tangani);

  /// Permintaan BERIKUTNYA dijawab dengan status ini (satu kali saja).
  void gangguBerikut([int status = 503]) => _gangguan = status;

  /// Membuat token yang sedang berlaku tidak sah: permintaan berikutnya 401.
  void akhiriSesiServer() => _tokenAktif = null;

  int get jumlahTugas => _data.length;

  http.Response _jawab(Object? isi, int status) => http.Response(
        jsonEncode(isi),
        status,
        headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
      );

  Map<String, Object?>? _cari(int id) {
    for (final Map<String, Object?> t in _data) {
      if (t['id'] == id) return t;
    }
    return null;
  }

  Future<http.Response> _tangani(http.Request req) async {
    jumlahPermintaan++;
    final String path = req.url.path;

    final int? gangguan = _gangguan;
    if (gangguan != null) {
      _gangguan = null;
      return _jawab(<String, Object?>{'pesan': 'Layanan tidak tersedia.'}, gangguan);
    }

    if (req.method == 'POST' && path == '/masuk') {
      final Map<String, Object?> badan =
          jsonDecode(req.body) as Map<String, Object?>;
      if (badan['nama'] == 'mahasiswa' && badan['sandi'] == 'latihan') {
        _nomorToken++;
        _tokenAktif = 'token-latihan-$_nomorToken';
        return _jawab(<String, Object?>{'token': _tokenAktif}, 200);
      }
      return _jawab(<String, Object?>{'pesan': 'Login gagal.'}, 401);
    }

    if (butuhToken) {
      final String? header = req.headers['Authorization'];
      if (_tokenAktif == null || header != 'Bearer $_tokenAktif') {
        return _jawab(<String, Object?>{'pesan': 'Sesi tidak sah.'}, 401);
      }
    }

    if (path == '/tugas') {
      if (req.method == 'GET') return _daftar(req.url.queryParameters);
      if (req.method == 'POST') return _buat(req.body);
    }

    final RegExpMatch? cocok = RegExp(r'^/tugas/(\d+)$').firstMatch(path);
    if (cocok != null) {
      final int id = int.parse(cocok.group(1)!);
      if (req.method == 'PUT') return _ubah(id, req.body);
      if (req.method == 'DELETE') return _hapus(id);
    }

    return _jawab(<String, Object?>{'pesan': 'Tidak ditemukan.'}, 404);
  }

  http.Response _daftar(Map<String, String> q) {
    if (!q.containsKey('halaman') && !q.containsKey('batas')) {
      return _jawab(_data, 200);
    }
    final int? halaman = int.tryParse(q['halaman'] ?? '1');
    final int? batas = int.tryParse(q['batas'] ?? '5');
    if (halaman == null || batas == null || halaman < 1 || batas < 1 || batas > 50) {
      return _jawab(<String, Object?>{'pesan': 'Parameter halaman atau batas tidak sah.'}, 400);
    }
    final int awal = (halaman - 1) * batas;
    final List<Map<String, Object?>> isi = awal >= _data.length
        ? <Map<String, Object?>>[]
        : _data.sublist(awal, math.min(awal + batas, _data.length));
    return _jawab(<String, Object?>{
      'isi': isi,
      'halaman': halaman,
      'batas': batas,
      'total': _data.length,
    }, 200);
  }

  http.Response _buat(String badan) {
    final Map<String, Object?> isi = jsonDecode(badan) as Map<String, Object?>;
    final String judul = (isi['judul'] as String? ?? '').trim();
    if (judul.isEmpty) {
      return _jawab(<String, Object?>{'pesan': 'Judul wajib diisi.'}, 400);
    }
    final Map<String, Object?> baru = <String, Object?>{
      'id': _idBerikut++,
      'judul': judul,
      'selesai': isi['selesai'] as bool? ?? false,
      'lampiran': isi['lampiran'],
    };
    _data.add(baru);
    return _jawab(baru, 201);
  }

  http.Response _ubah(int id, String badan) {
    final Map<String, Object?>? ada = _cari(id);
    if (ada == null) {
      return _jawab(<String, Object?>{'pesan': 'Tugas tidak ditemukan.'}, 404);
    }
    final Map<String, Object?> isi = jsonDecode(badan) as Map<String, Object?>;
    ada['judul'] = isi['judul'] as String? ?? ada['judul'];
    ada['selesai'] = isi['selesai'] as bool? ?? ada['selesai'];
    ada['lampiran'] = isi['lampiran'];
    return _jawab(ada, 200);
  }

  http.Response _hapus(int id) {
    final Map<String, Object?>? ada = _cari(id);
    if (ada == null) {
      return _jawab(<String, Object?>{'pesan': 'Tugas tidak ditemukan.'}, 404);
    }
    _data.remove(ada);
    return http.Response('', 204);
  }
}
