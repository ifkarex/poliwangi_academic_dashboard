import 'package:image_picker/image_picker.dart';

import '../models/hasil_pilih.dart';

/// Memilih foto dari galeri. Penutupan pemilih (hasil `null`) bukan galat.
class PemilihFoto {
  final ImagePicker _picker;
  PemilihFoto([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  Future<HasilPilih> pilih() async {
    try {
      final XFile? berkas = await _picker.pickImage(source: ImageSource.gallery);
      if (berkas == null) return const Dibatalkan();
      return Berhasil('Foto ${berkas.name}');
    } catch (e) {
      return Gagal('$e');
    }
  }
}
