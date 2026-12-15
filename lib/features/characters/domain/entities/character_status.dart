import 'package:material_ui/material_ui.dart';

enum CharacterStatus {
  alive,
  dead,
  unknown;

  String get displayedName {
    return switch (this) {
      alive => 'Alive',
      dead => 'Dead',
      unknown => 'Unknown',
    };
  }

  Color get displayedColor {
    return switch (this) {
      alive => Colors.green,
      dead => Colors.red,
      unknown => Colors.grey,
    };
  }

  factory CharacterStatus.fromCode(String code) {
    return switch (code.trim().toLowerCase()) {
      'alive' => alive,
      'dead' => dead,
      _ => unknown,
    };
  }
}
