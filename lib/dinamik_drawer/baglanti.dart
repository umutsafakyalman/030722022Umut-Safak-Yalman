import 'package:flutter/material.dart';

/// Drawer menusunde gosterilecek tek bir baglantiyi temsil eder.
///
/// Hocanin orijinal Baglanti sinifina ek olarak; her menu ogesinin
/// kendine ait bir ikonu ve rengi olmasini istedim. Boylece menu
/// gorsel olarak da ayirt edilebilir hale geliyor.
class Baglanti {
  final String ad;
  final String yol;
  final IconData ikon;
  final Color renk;

  Baglanti({
    required this.ad,
    required this.yol,
    this.ikon = Icons.link_rounded,
    this.renk = Colors.indigo,
  });

  Baglanti kopyalaIle({
    String? ad,
    String? yol,
    IconData? ikon,
    Color? renk,
  }) {
    return Baglanti(
      ad: ad ?? this.ad,
      yol: yol ?? this.yol,
      ikon: ikon ?? this.ikon,
      renk: renk ?? this.renk,
    );
  }
}
