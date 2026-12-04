
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // 1. Singleton
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  // 2. Database
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // 3. Initialize Database
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, 'gym_workout.db');

    return await openDatabase(
      path,
      version: 5,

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

  // 4. Create All Tables
  Future<void> _ensureDatabaseTables(Database db) async {

    // Body Parts Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS body_parts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        image TEXT
      )
    ''');

    // Exercises Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        body_part_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        sets INTEGER DEFAULT 3,
        reps INTEGER DEFAULT 10,
        duration INTEGER DEFAULT 0,
        icon_code_point INTEGER,
        icon_font_family TEXT,
        icon_font_package TEXT,

        FOREIGN KEY (body_part_id)
        REFERENCES body_parts(id)
        ON DELETE CASCADE
      )
    ''');

    // Exercise Steps Table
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

    // Workout Plan Items Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS workout_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,

        FOREIGN KEY (exercise_id)
        REFERENCES exercises(id)
        ON DELETE CASCADE
      )
    ''');

    // Workout Levels Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS workout_levels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL,
        level TEXT NOT NULL,
        sets INTEGER NOT NULL,
        reps INTEGER NOT NULL,

        UNIQUE(exercise_id, level),

        FOREIGN KEY (exercise_id)
        REFERENCES exercises(id)
        ON DELETE CASCADE
      )
    ''');

    // Enable Foreign Keys
    await db.execute('PRAGMA foreign_keys = ON');

    // Insert Initial Data
    await _insertBodyParts(db);

    await _insertExercises(db);

    await _insertExerciseSteps(db);

    await _insertWorkoutLevels(db);
  }

  // 5. Insert Body Parts
  Future<void> _insertBodyParts(Database db) async {
    final bodyParts = [
      {'name': 'Abs', 'image': 'assets/images/abs.png'},
      {'name': 'Chest', 'image': 'assets/images/chest.png'},
      {'name': 'Arms', 'image': 'assets/images/arms.png'},
      {'name': 'Forearms', 'image': 'assets/images/forearms.png'},
      {'name': 'Shoulders', 'image': 'assets/images/shoulders.png'},
      {'name': 'Back', 'image': 'assets/images/back.png'},
      {'name': 'Legs', 'image': 'assets/images/legs.png'},
      {'name': 'Full Body', 'image': 'assets/images/full_body.png'},
    ];

    for (final part in bodyParts) {
      await db.insert(
        'body_parts',
        part,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // 6. Insert Exercises
  Future<void> _insertExercises(Database db) async {

    final exercises = [
      // Chest
      {
        'body_part': 'Chest',
        'name': 'Push Ups',
        'description': 'A basic exercise for chest muscles.',
        'sets': 3,
        'reps': 10,
      },
      {
        'body_part': 'Chest',
        'name': 'Bench Press',
        'description': 'Builds chest strength using a barbell.',
        'sets': 3,
        'reps': 10,
      },
      {
        'body_part': 'Chest',
        'name': 'Chest Dips',
        'description': 'An exercise for chest and triceps.',
        'sets': 3,
        'reps': 10,
      },

      // Back
      {
        'body_part': 'Back',
        'name': 'Pull Ups',
        'description': 'An exercise for back muscles.',
        'sets': 3,
        'reps': 8,
      },
      {
        'body_part': 'Back',
        'name': 'Lat Pulldown',
        'description': 'Strengthens the back muscles.',
        'sets': 3,
        'reps': 10,
      },
      {
        'body_part': 'Back',
        'name': 'Seated Cable Row',
        'description': 'Builds middle back strength.',
        'sets': 3,
        'reps': 10,
      },

      // Abs
      {
        'body_part': 'Abs',
        'name': 'Crunches',
        'description': 'An exercise for abdominal muscles.',
        'sets': 3,
        'reps': 15,
      },
      {
        'body_part': 'Abs',
        'name': 'Plank',
        'description': 'Strengthens the core muscles.',
        'sets': 3,
        'reps': 1,
        'duration': 30,
      },
      {
        'body_part': 'Abs',
        'name': 'Leg Raises',
        'description': 'Targets the lower abdominal muscles.',
        'sets': 3,
        'reps': 12,
      },

      // Arms
      {
        'body_part': 'Arms',
        'name': 'Dumbbell Bicep Curl',
        'description': 'Builds biceps strength.',
        'sets': 3,
        'reps': 12,
      },
      {
        'body_part': 'Arms',
        'name': 'Bench Tricep Dip',
        'description': 'Targets the triceps muscles.',
        'sets': 3,
        'reps': 10,
      },
      {
        'body_part': 'Arms',
        'name': 'Hammer Curl',
        'description': 'Strengthens biceps and forearms.',
        'sets': 3,
        'reps': 12,
      },

      // Shoulders
      {
        'body_part': 'Shoulders',
        'name': 'Shoulder Press',
        'description': 'Builds shoulder strength.',
        'sets': 3,
        'reps': 10,
      },
      {
        'body_part': 'Shoulders',
        'name': 'Lateral Raises',
        'description': 'Targets the side shoulder muscles.',
        'sets': 3,
        'reps': 12,
      },

      // Forearms
      {
        'body_part': 'Forearms',
        'name': 'Wrist Curls',
        'description': 'Strengthens the forearm muscles.',
        'sets': 3,
        'reps': 15,
      },

      // Legs
      {
        'body_part': 'Legs',
        'name': 'Squats',
        'description': 'Strengthens legs and glutes.',
        'sets': 3,
        'reps': 12,
      },
      {
        'body_part': 'Legs',
        'name': 'Lunges',
        'description': 'Targets the legs and glutes.',
        'sets': 3,
        'reps': 10,
      },

      // Full Body
      {
        'body_part': 'Full Body',
        'name': 'Burpees',
        'description': 'A full body exercise.',
        'sets': 3,
        'reps': 10,
      },
      {
        'body_part': 'Full Body',
        'name': 'Jumping Jacks',
        'description': 'A full body cardio exercise.',
        'sets': 3,
        'reps': 20,
      },
    ];

    for (final exercise in exercises) {
      final bodyPart = await db.query(
        'body_parts',
        columns: ['id'],
        where: 'name = ?',
        whereArgs: [exercise['body_part']],
        limit: 1,
      );

      if (bodyPart.isEmpty) continue;

      await db.insert(
        'exercises',
        {
          'body_part_id': bodyPart.first['id'],
          'name': exercise['name'],
          'description': exercise['description'],
          'sets': exercise['sets'],
          'reps': exercise['reps'],
          'duration': exercise['duration'] ?? 0,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // 7. Insert Exercise Steps
  Future<void> _insertExerciseSteps(Database db) async {
    final pushUps = await db.query(
      'exercises',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: ['Push Ups'],
      limit: 1,
    );

    if (pushUps.isEmpty) return;

    final exerciseId = pushUps.first['id'] as int;

    final steps = [
      {
        'title': 'Starting Position',
        'description':
            'Place your hands on the floor and keep your body straight.',
        'step_number': 1,
      },
      {
        'title': 'Lower Your Body',
        'description':
            'Bend your elbows and slowly lower your chest toward the floor.',
        'step_number': 2,
      },
      {
        'title': 'Push Up',
        'description':
            'Push your body upward until your arms are straight.',
        'step_number': 3,
      },
    ];

    for (final step in steps) {
      final existing = await db.query(
        'exercise_steps',
        where: 'exercise_id = ? AND step_number = ?',
        whereArgs: [exerciseId, step['step_number']],
        limit: 1,
      );

      if (existing.isEmpty) {
        await db.insert(
          'exercise_steps',
          {
            'exercise_id': exerciseId,
            ...step,
          },
        );
      }
    }
  }

  // 8. Insert Workout Levels
  Future<void> _insertWorkoutLevels(Database db) async {
    final exercises = await db.query('exercises');

    final batch = db.batch();

    for (final exercise in exercises) {
      final exerciseId = exercise['id'] as int;

      batch.insert(
        'workout_levels',
        {
          'exercise_id': exerciseId,
          'level': 'Beginner',
          'sets': 2,
          'reps': 8,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      batch.insert(
        'workout_levels',
        {
          'exercise_id': exerciseId,
          'level': 'Intermediate',
          'sets': 3,
          'reps': 12,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      batch.insert(
        'workout_levels',
        {
          'exercise_id': exerciseId,
          'level': 'Advanced',
          'sets': 4,
          'reps': 15,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  // 9. Get All Body Parts
  Future<List<Map<String, dynamic>>> getBodyParts() async {
    final db = await database;

    return await db.query('body_parts');
  }

  // 10. Get Body Part By Name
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

  // 11. Insert Body Part
  Future<int> insertBodyPart(
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.insert(
      'body_parts',
      data,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // 12. Get All Exercises
  Future<List<Map<String, dynamic>>> getAllExercises() async {
    final db = await database;

    return await db.query('exercises');
  }

  // 13. Get Exercises By Body Part
  Future<List<Map<String, dynamic>>> getExercisesByBodyPart(
    String bodyPartName,
  ) async {
    final db = await database;

    return await db.rawQuery(
      '''
      SELECT exercises.*
      FROM exercises
      INNER JOIN body_parts
      ON exercises.body_part_id = body_parts.id
      WHERE body_parts.name = ?
      ORDER BY exercises.id
      ''',
      [bodyPartName],
    );
  }

  // 14. Insert Exercise
  Future<int> insertExercise(
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.insert(
      'exercises',
      data,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // 15. Get Exercise By Name And Body Part
  Future<Map<String, dynamic>?> getExerciseByName(
    String name,
    int bodyPartId,
  ) async {
    final db = await database;

    final result = await db.query(
      'exercises',
      where: 'name = ? AND body_part_id = ?',
      whereArgs: [name, bodyPartId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // 16. Insert Exercise Step
  Future<int> insertExerciseStep(
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.insert(
      'exercise_steps',
      data,
    );
  }

  // 17. Get Exercise Steps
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

  // 18. Get Workout Level
  Future<Map<String, dynamic>?> getExerciseLevel(
    int exerciseId,
    String level,
  ) async {
    final db = await database;

    final result = await db.query(
      'workout_levels',
      where: 'exercise_id = ? AND level = ?',
      whereArgs: [exerciseId, level],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // 19. Get All Levels For One Exercise
  Future<List<Map<String, dynamic>>> getAllExerciseLevels(
    int exerciseId,
  ) async {
    final db = await database;

    return await db.query(
      'workout_levels',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'id ASC',
    );
  }

  // 20. Add Exercise To Workout Plan
  Future<int> addToWorkoutPlan(int exerciseId) async {
    final db = await database;

    return await db.insert(
      'workout_plan_items',
      {
        'exercise_id': exerciseId,
      },
    );
  }

  // 21. Get Workout Plan
  Future<List<Map<String, dynamic>>> getWorkoutPlan() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT
        workout_plan_items.id AS plan_item_id,
        workout_plan_items.created_at,
        exercises.*,
        body_parts.name AS body_part_name

      FROM workout_plan_items

      INNER JOIN exercises
      ON workout_plan_items.exercise_id = exercises.id

      INNER JOIN body_parts
      ON exercises.body_part_id = body_parts.id

      ORDER BY workout_plan_items.id DESC
    ''');
  }

  // 22. Remove Exercise From Workout Plan
  Future<int> removeFromWorkoutPlan(int planItemId) async {
    final db = await database;

    return await db.delete(
      'workout_plan_items',
      where: 'id = ?',
      whereArgs: [planItemId],
    );
  }

  // 23. Clear Workout Plan
  Future<int> clearWorkoutPlan() async {
    final db = await database;

    return await db.delete('workout_plan_items');
  }
}
