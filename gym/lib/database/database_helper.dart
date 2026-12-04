
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Get Database
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Initialize Database
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'gym_workout.db');

    return await openDatabase(
      path,
      version: 4,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        await _ensureDatabaseTables(db);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        await _ensureDatabaseTables(db);
      },

      onOpen: (db) async {
        await _ensureDatabaseTables(db);
      },
    );
  }

  // Ensure All Tables Exist
  Future<void> _ensureDatabaseTables(Database db) async {
    // 1. Body Parts Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS body_parts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        image TEXT
      )
    ''');

    // Check Image Column
    await _ensureBodyPartsImageColumn(db);

    // 2. Exercises Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        body_part_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        sets INTEGER,
        reps INTEGER,
        duration INTEGER,
        icon_code_point INTEGER,
        icon_font_family TEXT,
        icon_font_package TEXT,
        FOREIGN KEY (body_part_id)
          REFERENCES body_parts(id)
          ON DELETE CASCADE
      )
    ''');

    // 3. Exercise Steps Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS exercise_steps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        step_number INTEGER NOT NULL,
        FOREIGN KEY (exercise_id)
          REFERENCES exercises(id)
          ON DELETE CASCADE
      )
    ''');

    // 4. Workout Plan Items Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS workout_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL UNIQUE,
        created_at TEXT,
        FOREIGN KEY (exercise_id)
          REFERENCES exercises(id)
          ON DELETE CASCADE
      )
    ''');

    // Insert Initial Data
    await _insertInitialBodyParts(db);
    await _insertInitialExercises(db);
    await _insertInitialExerciseSteps(db);
  }

  // Ensure Image Column Exists
  Future<void> _ensureBodyPartsImageColumn(
    DatabaseExecutor db,
  ) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info(body_parts)',
    );

    final hasImageColumn = columns.any(
      (column) => column['name'] == 'image',
    );

    if (!hasImageColumn && columns.isNotEmpty) {
      await db.execute(
        'ALTER TABLE body_parts ADD COLUMN image TEXT',
      );
    }
  }

  // Insert Initial Body Parts
  Future<void> _insertInitialBodyParts(
    DatabaseExecutor db,
  ) async {
    final bodyParts = [
      {'name': 'Abs', 'image': null},
      {'name': 'Chest', 'image': null},
      {'name': 'Arms', 'image': null},
      {'name': 'Forearms', 'image': null},
      {'name': 'Shoulders', 'image': null},
      {'name': 'Back', 'image': null},
      {'name': 'Legs', 'image': null},
      {'name': 'Full Body', 'image': null},
    ];

    for (final part in bodyParts) {
      await db.insert(
        'body_parts',
        part,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // Insert Initial Exercises
  Future<void> _insertInitialExercises(
    DatabaseExecutor db,
  ) async {
    final exercises = [
      {
        'bodyPart': 'Chest',
        'name': 'Push Ups',
        'description': 'A basic exercise for chest muscles.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Chest',
        'name': 'Bench Press',
        'description': 'An exercise for building chest strength.',
        'sets': 3,
        'reps': 10,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Chest',
        'name': 'Chest Dips',
        'description': 'An exercise that targets chest muscles.',
        'sets': 3,
        'reps': 10,
        'duration': 0,
        'icon': Icons.sports_gymnastics,
      },
      {
        'bodyPart': 'Back',
        'name': 'Pull Ups',
        'description': 'An exercise for the back muscles.',
        'sets': 3,
        'reps': 8,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Back',
        'name': 'Lat Pulldown',
        'description': 'An exercise for the lat muscles.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Back',
        'name': 'Seated Cable Row',
        'description': 'An exercise for back strength.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Abs',
        'name': 'Crunches',
        'description': 'An abdominal exercise.',
        'sets': 3,
        'reps': 15,
        'duration': 0,
        'icon': Icons.sports_gymnastics,
      },
      {
        'bodyPart': 'Abs',
        'name': 'Plank',
        'description': 'An exercise for core strength.',
        'sets': 3,
        'reps': 0,
        'duration': 30,
        'icon': Icons.timer,
      },
      {
        'bodyPart': 'Abs',
        'name': 'Leg Raises',
        'description': 'An exercise targeting lower abs.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.sports_gymnastics,
      },
      {
        'bodyPart': 'Arms',
        'name': 'Dumbbell Bicep Curl',
        'description': 'An exercise for biceps.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Arms',
        'name': 'Bench Tricep Dip',
        'description': 'An exercise for triceps.',
        'sets': 3,
        'reps': 10,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Arms',
        'name': 'Hammer Curl',
        'description': 'An exercise for arm muscles.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Shoulders',
        'name': 'Shoulder Press',
        'description': 'An exercise for shoulder muscles.',
        'sets': 3,
        'reps': 10,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Shoulders',
        'name': 'Lateral Raises',
        'description': 'An exercise for side shoulders.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Forearms',
        'name': 'Wrist Curls',
        'description': 'An exercise for forearms.',
        'sets': 3,
        'reps': 15,
        'duration': 0,
        'icon': Icons.fitness_center,
      },
      {
        'bodyPart': 'Legs',
        'name': 'Squats',
        'description': 'An exercise for leg muscles.',
        'sets': 3,
        'reps': 15,
        'duration': 0,
        'icon': Icons.directions_run,
      },
      {
        'bodyPart': 'Legs',
        'name': 'Lunges',
        'description': 'An exercise for legs.',
        'sets': 3,
        'reps': 12,
        'duration': 0,
        'icon': Icons.directions_run,
      },
      {
        'bodyPart': 'Full Body',
        'name': 'Burpees',
        'description': 'A full body exercise.',
        'sets': 3,
        'reps': 10,
        'duration': 0,
        'icon': Icons.sports_gymnastics,
      },
      {
        'bodyPart': 'Full Body',
        'name': 'Jumping Jacks',
        'description': 'A full body cardio exercise.',
        'sets': 3,
        'reps': 20,
        'duration': 0,
        'icon': Icons.directions_run,
      },
    ];

    for (final exercise in exercises) {
      final bodyPart = await db.query(
        'body_parts',
        where: 'name = ?',
        whereArgs: [exercise['bodyPart']],
        limit: 1,
      );

      if (bodyPart.isEmpty) continue;

      final bodyPartId = bodyPart.first['id'] as int;
      final icon = exercise['icon'] as IconData;

      final existing = await db.query(
        'exercises',
        where: 'name = ? AND body_part_id = ?',
        whereArgs: [
          exercise['name'],
          bodyPartId,
        ],
        limit: 1,
      );

      if (existing.isNotEmpty) continue;

      await db.insert('exercises', {
        'body_part_id': bodyPartId,
        'name': exercise['name'],
        'description': exercise['description'],
        'sets': exercise['sets'],
        'reps': exercise['reps'],
        'duration': exercise['duration'],
        'icon_code_point': icon.codePoint,
        'icon_font_family': icon.fontFamily,
        'icon_font_package': icon.fontPackage,
      });
    }
  }

  // Insert Initial Exercise Steps
  Future<void> _insertInitialExerciseSteps(
    DatabaseExecutor db,
  ) async {
    final exercise = await db.query(
      'exercises',
      where: 'name = ?',
      whereArgs: ['Push Ups'],
      limit: 1,
    );

    if (exercise.isEmpty) return;

    final exerciseId = exercise.first['id'] as int;

    final existingSteps = await db.query(
      'exercise_steps',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      limit: 1,
    );

    if (existingSteps.isNotEmpty) return;

    final steps = [
      {
        'exercise_id': exerciseId,
        'title': 'Start Position',
        'description':
            'Place your hands on the floor, shoulder-width apart. Keep your body straight.',
        'step_number': 1,
      },
      {
        'exercise_id': exerciseId,
        'title': 'Lower Your Body',
        'description':
            'Bend your elbows and slowly lower your chest toward the floor.',
        'step_number': 2,
      },
      {
        'exercise_id': exerciseId,
        'title': 'Push Up',
        'description':
            'Push your body upward until your arms are straight again.',
        'step_number': 3,
      },
    ];

    final batch = db.batch();

    for (final step in steps) {
      batch.insert('exercise_steps', step);
    }

    await batch.commit(noResult: true);
  }

  // Insert One Body Part
  Future<int> insertBodyPart(
    Map<String, dynamic> bodyPart,
  ) async {
    final db = await database;

    return await db.insert(
      'body_parts',
      bodyPart,
    );
  }

  // Get All Body Parts
  Future<List<Map<String, dynamic>>> getBodyParts() async {
    final db = await database;

    return await db.query('body_parts');
  }

  // Get Body Part By Name
  Future<Map<String, dynamic>?> getBodyPartByName(
    String name,
  ) async {
    final db = await database;

    final result = await db.query(
      'body_parts',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // Insert One Exercise
  Future<int> insertExercise(
    Map<String, dynamic> exercise,
  ) async {
    final db = await database;

    return await db.insert(
      'exercises',
      exercise,
    );
  }

  // Get All Exercises
  Future<List<Map<String, dynamic>>> getAllExercises() async {
    final db = await database;

    return await db.query('exercises');
  }

  // Get Exercises By Body Part
  Future<List<Map<String, dynamic>>> getExercisesByBodyPart(
    String bodyPartName,
  ) async {
    final db = await database;

    return await db.rawQuery('''
      SELECT exercises.*
      FROM exercises
      INNER JOIN body_parts
        ON exercises.body_part_id = body_parts.id
      WHERE body_parts.name = ?
    ''', [bodyPartName]);
  }

  // Insert One Exercise Step
  Future<int> insertExerciseStep(
    Map<String, dynamic> step,
  ) async {
    final db = await database;

    return await db.insert(
      'exercise_steps',
      step,
    );
  }

  // Get Exercise Steps
  Future<List<Map<String, dynamic>>> getExerciseSteps(
    int exerciseId,
  ) async {
    final db = await database;

    return await db.query(
      'exercise_steps',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'step_number ASC',
    );
  }

  // Add Exercise To Workout Plan
  Future<int> addToWorkoutPlan(int exerciseId) async {
    final db = await database;

    return await db.insert(
      'workout_plan_items',
      {
        'exercise_id': exerciseId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Get Workout Plan
  Future<List<Map<String, dynamic>>> getWorkoutPlan() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT
        exercises.*,
        body_parts.name AS body_part_name,
        workout_plan_items.id AS plan_item_id,
        workout_plan_items.created_at
      FROM workout_plan_items
      INNER JOIN exercises
        ON workout_plan_items.exercise_id = exercises.id
      INNER JOIN body_parts
        ON exercises.body_part_id = body_parts.id
      ORDER BY workout_plan_items.id DESC
    ''');
  }

  // Remove Exercise From Workout Plan
  Future<int> removeFromWorkoutPlan(int exerciseId) async {
    final db = await database;

    return await db.delete(
      'workout_plan_items',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
    );
  }

  // Clear Workout Plan
  Future<int> clearWorkoutPlan() async {
    final db = await database;

    return await db.delete('workout_plan_items');
  }
}
