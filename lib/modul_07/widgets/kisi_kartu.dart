import 'package:flutter/material.dart';

/// Kisi responsif: satu kolom di bawah 600 dp, dua kolom mulai 600 dp.
/// Lebar yang dipakai adalah lebar tersedia (setelah padding dari induk).
class KisiKartu extends StatelessWidget {
  static const double ambangDuaKolom = 600;

  final List<Widget> children;
  const KisiKartu({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints batas) {
        final int kolom = batas.maxWidth >= ambangDuaKolom ? 2 : 1;
        return GridView.builder(
          itemCount: children.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: kolom,
            mainAxisExtent: 96,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (BuildContext context, int i) => children[i],
        );
      },
    );
  }
}
