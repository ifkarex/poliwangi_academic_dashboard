/// Aliran progres sinkronisasi: enam nilai, 0.0 sampai 1.0.
/// Dengan `gagal: true`, aliran putus setelah tiga nilai.
Stream<double> sinkronSimulasi({
  bool gagal = false,
  Duration jeda = const Duration(milliseconds: 400),
}) async* {
  for (int i = 0; i <= 5; i++) {
    await Future<void>.delayed(jeda);
    if (gagal && i == 3) {
      throw StateError('Aliran terputus');
    }
    yield i / 5;
  }
}
