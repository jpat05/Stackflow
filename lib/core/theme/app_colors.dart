import 'package:flutter/material.dart';

/// Paleta de Stackflow: tinta azul profunda, papel frío y un acento latón.
abstract final class AppColors {
  // Paleta principal
  static const ink = Color(0xFF1C2A4D);
  static const inkDeep = Color(0xFF111B36);
  static const inkSoft = Color(0xFF2F4170);

  static const paper = Color(0xFFF4F5F9);
  static const paperDeep = Color(0xFFE6E9F1);

  static const brass = Color(0xFFD9A441);
  static const brassSoft = Color(0xFFF2DDB0);

  static const slate = Color(0xFF171C2E);
  static const slateSoft = Color(0xFF626A80);

  static const white = Color(0xFFFFFFFF);
  static const line = Color(0xFFE3E6EE);

  static const success = Color(0xFF1F8A63);
  static const warning = Color(0xFFB7791F);
  static const danger = Color(0xFFC8433A);
  static const info = Color(0xFF3466D6);

  // Compatibilidad con las pantallas existentes
  static const forest = ink;
  static const ochre = brass;
  static const ivory = paper;
  static const ivoryDeep = paperDeep;
  static const charcoal = slate;
  static const charcoalSoft = slateSoft;
}
