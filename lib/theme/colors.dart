import 'package:flutter/material.dart';

/// Bloom's brand ramps. The rose ramp is the identity; the accents are
/// reserved for state, never decoration.
class BloomColors {
  static const rose50 = Color(0xFFFAEDF1);
  static const rose100 = Color(0xFFF6E4EA);
  static const rose200 = Color(0xFFE8C3CF);
  static const rose300 = Color(0xFFD99AAE);
  static const rose400 = Color(0xFFC4748B);
  static const rose500 = Color(0xFFA34363);
  static const rose600 = Color(0xFF943A59);
  static const rose700 = Color(0xFF80334D);

  static const ink = Color(0xFF393642);
  static const inkLight = Color(0xFF575561);
  static const muted = Color(0xFF706C78);
  static const surface = Color(0xFFF9F8FA);
  static const surfaceAlt = Color(0xFFF2F0F4);
  static const divider = Color(0xFFEAE7EC);

  static const lavender = Color(0xFF69588D);
  static const sage = Color(0xFF317461);
  static const peach = Color(0xFFE89B7B);
  static const sky = Color(0xFF7BB8D9);

  static const periodRed = Color(0xFFA34363);
  static const fertileGreen = Color(0xFF317461);
  static const predictedOrange = Color(0xFFE89B7B);
}

/// Semantic roles resolved for the active brightness.
///
/// Every screen reads state colors from here rather than from raw hex, so
/// period, fertile and predicted stay legible in both schemes.
class BloomPalette {
  const BloomPalette({
    required this.ink,
    required this.inkLight,
    required this.muted,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHigh,
    required this.divider,
    required this.outline,
    required this.period,
    required this.periodContainer,
    required this.fertile,
    required this.fertileContainer,
    required this.predicted,
    required this.predictedContainer,
    required this.notes,
    required this.notesContainer,
    required this.onAccent,
    required this.glow,
  });

  final Color ink;
  final Color inkLight;
  final Color muted;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHigh;
  final Color divider;
  final Color outline;

  final Color period;
  final Color periodContainer;
  final Color fertile;
  final Color fertileContainer;
  final Color predicted;
  final Color predictedContainer;
  final Color notes;
  final Color notesContainer;

  /// Foreground that sits on a saturated fill (period, fertile, predicted).
  final Color onAccent;

  /// The single soft light Bloom's dial is allowed to cast.
  final Color glow;

  static const light = BloomPalette(
    ink: BloomColors.ink,
    inkLight: BloomColors.inkLight,
    muted: BloomColors.muted,
    surface: Colors.white,
    surfaceAlt: BloomColors.surface,
    surfaceHigh: BloomColors.surfaceAlt,
    divider: BloomColors.divider,
    outline: Color(0xFFC9C8D6),
    period: BloomColors.periodRed,
    periodContainer: Color(0xFFFBEFF2),
    fertile: BloomColors.fertileGreen,
    fertileContainer: Color(0xFFEAF5F0),
    predicted: Color(0xFF96572D),
    predictedContainer: Color(0xFFFCF2E9),
    notes: BloomColors.lavender,
    notesContainer: Color(0xFFF2EFF9),
    onAccent: Colors.white,
    glow: Color(0x33A34363),
  );

  static const dark = BloomPalette(
    ink: Color(0xFFF1F0F6),
    inkLight: Color(0xFFC9C8D8),
    muted: Color(0xFF9493A8),
    surface: Color(0xFF1A1A23),
    surfaceAlt: Color(0xFF14141B),
    surfaceHigh: Color(0xFF23232E),
    divider: Color(0xFF2E2E3A),
    outline: Color(0xFF6B6A7D),
    period: Color(0xFFE88BA2),
    periodContainer: Color(0xFF3A1A25),
    fertile: Color(0xFF8FD3AA),
    fertileContainer: Color(0xFF17301F),
    predicted: Color(0xFFF0AE86),
    predictedContainer: Color(0xFF352116),
    notes: Color(0xFFBCB0E4),
    notesContainer: Color(0xFF272238),
    onAccent: Color(0xFF22101A),
    glow: Color(0x3DA34363),
  );

  static BloomPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
