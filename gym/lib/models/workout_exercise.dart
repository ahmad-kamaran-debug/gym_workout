import 'package:flutter/material.dart';

class WorkoutExercise {
  final String name;
  final String bodyPart;
  final String description;
  final String equipment;
  final int price;
  final ImageProvider image;
  final String? videoUrl;
  final int sets;
  final int reps;

  const WorkoutExercise({
    required this.name,
    required this.bodyPart,
    required this.description,
    required this.equipment,
    required this.price,
    required this.image,
    this.videoUrl,
    required this.sets,
    required this.reps,
  });

  IconData get icon => Icons.fitness_center;

  int setsFor(String level) => switch (level) {
    'Beginner' => sets > 2 ? sets - 1 : sets,
    'Advanced' => sets + 1,
    _ => sets,
  };

  int repsFor(String level) => switch (level) {
    'Beginner' => reps > 7 ? reps - 2 : reps,
    'Advanced' => reps + 2,
    _ => reps,
  };
 
  int priceFor(String level) => switch (level) {
    'Beginner' => price > 2 ? price - 2 : price,
    'Advanced' => price + 4,
    _ => price,
  };

  WorkoutExercise forLevel(String level) => WorkoutExercise(
    name: name,
    bodyPart: bodyPart,
    description: description,
    equipment: equipment,
    image: image,
    videoUrl: videoUrl,
    sets: setsFor(level),
    reps: repsFor(level),
    price: priceFor(level),
  );
}

class BodyPart {
  final String name;
  final String imagePath;
  final IconData icon;

  const BodyPart(this.name, this.imagePath, this.icon);
}
