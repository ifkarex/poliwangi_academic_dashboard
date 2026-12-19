import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tugas_dto.dart';
import 'galat_http.dart';

/// Pembungkus HTTP. Tidak mengenal `Tugas`, hanya DTO.
class ServiceTugasApi {
  final http.Client _klien;
  final Uri _dasar;

  /// Token sesi (modul 14). Bila diisi, dikirim sebagai `Bearer`.
  String? token;

  /// Dipanggil saat server menjawab 401 pada permintaan bertoken (modul 14).
  void Function()? sesiDitolak;

  ServiceTugasApi(this._klien, {Uri? dasar})
      : _dasar = dasar ?? Uri.parse('https://api.latihan.test');

  Map<String, String> get _header => <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) =>
      _dasar.replace(path: path, queryParameters: query);

  String _pesan(http.Response r) {
    try {
      final Object? isi = jsonDecode(utf8.decode(r.bodyBytes));
      if (isi is Map<String, Object?>) {
        return isi['pesan'] as String? ?? 'Permintaan gagal (${r.statusCode}).';
      }
    } catch (_) {
      // Badan bukan JSON: pakai pesan umum.
    }
    return 'Permintaan gagal (${r.statusCode}).';
  }

  http.Response _periksa(http.Response r, {bool hookSesi = true}) {
    if (r.statusCode == 401 && hookSesi) sesiDitolak?.call();
    if (r.statusCode >= 400) throw GalatHttp(r.statusCode, _pesan(r));
    return r;
  }

  Object? _json(http.Response r) => jsonDecode(utf8.decode(r.bodyBytes));

  Future<List<TugasDto>> semua() async {
    final http.Response r =
        _periksa(await _klien.get(_uri('/tugas'), headers: _header));
    return <TugasDto>[
      for (final Object? e in _json(r) as List<Object?>)
        TugasDto.dariJson(e as Map<String, Object?>),
    ];
  }

  Future<HalamanDto> halaman(int halaman, int batas) async {
    final http.Response r = _periksa(
      await _klien.get(
        _uri('/tugas', <String, String>{
          'halaman': '$halaman',
          'batas': '$batas',
        }),
        headers: _header,
      ),
    );
    return HalamanDto.dariJson(_json(r) as Map<String, Object?>);
  }

  Future<TugasDto> tambah(TugasDto dto) async {
    final http.Response r = _periksa(
      await _klien.post(
        _uri('/tugas'),
        headers: _header,
        body: jsonEncode(dto.keJson()),
      ),
    );
    return TugasDto.dariJson(_json(r) as Map<String, Object?>);
  }

  Future<TugasDto> ubah(TugasDto dto) async {
    final http.Response r = _periksa(
      await _klien.put(
        _uri('/tugas/${dto.id}'),
        headers: _header,
        body: jsonEncode(dto.keJson()),
      ),
    );
    return TugasDto.dariJson(_json(r) as Map<String, Object?>);
  }

  /// 204 tanpa isi: tidak ada JSON yang diurai.
  Future<void> hapus(int id) async {
    _periksa(await _klien.delete(_uri('/tugas/$id'), headers: _header));
  }

  /// Masuk dengan akun latihan; mengembalikan token. 401 di sini berarti
  /// sandi salah, bukan sesi berakhir, jadi `sesiDitolak` tidak dipanggil.
  Future<String> masuk(String nama, String sandi) async {
    final http.Response r = _periksa(
      await _klien.post(
        _uri('/masuk'),
        headers: <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(<String, String>{'nama': nama, 'sandi': sandi}),
      ),
      hookSesi: false,
    );
    final Map<String, Object?> isi = _json(r) as Map<String, Object?>;
    return isi['token'] as String;
  }
}
