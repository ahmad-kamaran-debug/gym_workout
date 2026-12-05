import 'package:flutter/material.dart';

class WorkoutExercise {
  final int? id;

  final String name;
  final String bodyPart;
  final String description;

  final int sets;
  final int reps;
  final int duration;
  final String? imagePath;

  final int iconCodePoint;
  final String iconFontFamily;
  final String? iconFontPackage;

  const WorkoutExercise({
    this.id,
    required this.name,
    this.bodyPart = '',
    required this.description,
    this.sets = 0,
    this.reps = 0,
    this.duration = 0,
    this.imagePath,
    this.iconCodePoint = 0xe3af,
    this.iconFontFamily = 'MaterialIcons',
    this.iconFontPackage,
  });

  // Convert SQLite row to WorkoutExercise
  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    return WorkoutExercise(
      id: map['id'] as int?,
      name: map['name']?.toString() ?? '',
      bodyPart:
          map['body_part_name']?.toString() ??
          map['bodyPart']?.toString() ??
          '',
      description: map['description']?.toString() ?? '',
      sets: (map['sets'] as num?)?.toInt() ?? 0,
      reps: (map['reps'] as num?)?.toInt() ?? 0,
      duration: (map['duration'] as num?)?.toInt() ?? 0,
      imagePath: map['image_path']?.toString(),
      iconCodePoint:
          (map['icon_code_point'] as num?)?.toInt() ??
          Icons.fitness_center.codePoint,
      iconFontFamily: map['icon_font_family']?.toString() ?? 'MaterialIcons',
      iconFontPackage: map['icon_font_package']?.toString(),
    );
  }

  // Get IconData
  IconData get icon {
    return IconData(
      // ignore: non_const_argument_for_const_parameter
      iconCodePoint,
      // ignore: non_const_argument_for_const_parameter
      fontFamily: iconFontFamily,
      // ignore: non_const_argument_for_const_parameter
      fontPackage: iconFontPackage,
    );
  }
}
