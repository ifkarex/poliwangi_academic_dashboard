/// Galat dari server (status 4xx/5xx). Dibedakan dari galat jaringan
/// (mis. `ClientException`) agar layar bisa memberi pesan yang tepat.
class GalatHttp implements Exception {
  final int status;
  final String pesan;
  const GalatHttp(this.status, this.pesan);

  @override
  String toString() => 'GalatHttp($status): $pesan';
}
