import 'package:flutter/widgets.dart';

/// Default colours of [CalendarWeek].
///
/// The values are identical to the Material palette entries used by earlier
/// versions, so the default appearance is unchanged, but they are declared
/// here so the package does not depend on `package:flutter/material.dart`
/// or `package:material_ui`.
abstract final class DefaultColors {
  /// Same value as Material `Colors.blue`.
  static const Color blue = Color(0xFF2196F3);

  /// Same value as Material `Colors.orange`.
  static const Color orange = Color(0xFFFF9800);

  /// Same value as Material `Colors.orangeAccent`.
  static const Color orangeAccent = Color(0xFFFFAB40);

  /// Same value as Material `Colors.red`.
  static const Color red = Color(0xFFF44336);

  /// Same value as Material `Colors.black12`.
  static const Color black12 = Color(0x1F000000);

  /// Same value as Material `Colors.white`.
  static const Color white = Color(0xFFFFFFFF);

  /// Same value as Material `Colors.transparent`.
  static const Color transparent = Color(0x00000000);
}
