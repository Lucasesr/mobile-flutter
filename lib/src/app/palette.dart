import 'dart:convert';

import 'package:flutter/material.dart';

/// Paleta vinda de assets/palettes.json (cópia de packages/tokens/palettes.json).
class DemoPalette {
  const DemoPalette({
    required this.id,
    required this.isDark,
    required this.colors,
  });

  final String id;
  final bool isDark;
  final Map<String, Color> colors;

  Color c(String key) => colors[key]!;

  static DemoPalette parseOne(Map<String, Object?> json) {
    final raw = json['colors']! as Map<String, Object?>;
    return DemoPalette(
      id: json['id']! as String,
      isDark: json['mode'] == 'dark',
      colors: {
        for (final e in raw.entries) e.key: _hex(e.value! as String),
      },
    );
  }

  static Color _hex(String value) {
    final digits = value.replaceFirst('#', '');
    return Color(int.parse('FF$digits', radix: 16));
  }
}

class PaletteSet {
  const PaletteSet(this.defaultId, this.palettes);

  factory PaletteSet.fromJsonString(String source) {
    final json = jsonDecode(source) as Map<String, Object?>;
    return PaletteSet(
      json['default']! as String,
      [
        for (final p in json['palettes']! as List<Object?>)
          DemoPalette.parseOne(p! as Map<String, Object?>),
      ],
    );
  }

  final String defaultId;
  final List<DemoPalette> palettes;

  /// Ids desconhecidos caem no padrão, como no bootstrap.js.
  DemoPalette resolve(String? id) {
    for (final p in palettes) {
      if (p.id == id) return p;
    }
    return palettes.firstWhere((p) => p.id == defaultId);
  }
}
