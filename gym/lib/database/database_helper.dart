import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

const _exerciseImagePaths = <String, String>{
  'Abs|Ab Crunch Machine': 'assets/images/bodyPart/Abs/Ab-Crunch Machine.jpeg',
  'Abs|Cable Crunch': 'assets/images/bodyPart/Abs/Cable Crunch.jpeg',
  'Abs|Captain’s Chair Leg Raise':
      'assets/images/bodyPart/Abs/Captain\'s Chair Leg Raise.jpeg',
  'Arms|Cable Triceps Pushdown':
      'assets/images/bodyPart/Arms/Cable Triceps Pushdown.jpeg',
  'Arms|Dumbbell Bicep Curl':
      'assets/images/bodyPart/Arms/Dumbbell Bicep Curl.jpeg',
  'Arms|EZ-Bar Curl': 'assets/images/bodyPart/Arms/EZ-Bar Curl.jpeg',
  'Arms|Hammer Curl': 'assets/images/bodyPart/Arms/Hammer Curl.jpeg',
  'Back|Barbell Deadlift': 'assets/images/bodyPart/Back/Barbell Deadlift.jpeg',
  'Back|Lat Pulldown': 'assets/images/bodyPart/Back/Lat Pulldown.jpeg',
  'Back|Seated Cable Row': 'assets/images/bodyPart/Back/Seated Cable Row.jpeg',
  'Back|T-Bar Row': 'assets/images/bodyPart/Back/T-Bar Row.jpeg',
  'Chest|Bench Press': 'assets/images/bodyPart/Chest/Bench press.jpg',
  'Chest|Incline Dumbbell Press':
      'assets/images/bodyPart/Chest/Incline Dumbbell.jpg',
  'Chest|Chest Dips': 'assets/images/bodyPart/Chest/Chest Dips.jpg',
  'Chest|Cable Chest Fly': 'assets/images/bodyPart/Chest/Cable Chest Fly.jpg',
  'Chest|Chest Press Machine':
      'assets/images/bodyPart/Chest/Chest Press Mach.jpg',
  'Forearms|Reverse Wrist Curl':
      'assets/images/bodyPart/Forearms/Reverse Wrist Curl.jpeg',
  'Forearms|Wrist Curls': 'assets/images/bodyPart/Forearms/Wrist Curls.jpeg',
  'Full Body|Barbell Deadlift':
      'assets/images/bodyPart/Full Body/Barbell Deadlift.jpg',
  'Full Body|Kettlebell Swing':
      'assets/images/bodyPart/Full Body/Kettlebell Swing.jpg',
  'Full Body|Sled Push': 'assets/images/bodyPart/Full Body/Sled Push.jpg',
  'Legs|Barbell Back Squat':
      'assets/images/bodyPart/Leg/Barbell Back Squat.jpeg',
  'Legs|Leg Press Machine': 'assets/images/bodyPart/Leg/Leg Pess Machine.jpeg',
  'Legs|Leg Extension Machine':
      'assets/images/bodyPart/Leg/Leg Extension Machine.jpeg',
  'Legs|Seated Leg Curl': 'assets/images/bodyPart/Leg/Seated Leg Curl.jpeg',
  'Legs|Calf Raise Machine':
      'assets/images/bodyPart/Leg/Calf Raise Machine.jpeg',
  'Shoulders|Lateral Raises':
      'assets/images/bodyPart/Shoulders/Lateral Raises.jpg',
  'Shoulders|Reverse Pec Deck':
      'assets/images/bodyPart/Shoulders/Reverse Pec Deck.jpg',
  'Shoulders|Shoulder Press':
      'assets/images/bodyPart/Shoulders/Shoulder Press.jpg',
};

const _bodyPartImagePaths = <String, String>{
  'Abs': 'assets/images/bodyPart/Abs/Cable Crunch.jpeg',
  'Arms': 'assets/images/bodyPart/Arms/Arms.jpg',
  'Back': 'assets/images/bodyPart/Back/Back.jpg',
  'Chest': 'assets/images/bodyPart/Chest/Chest.png',
  'Forearms': 'assets/images/bodyPart/Forearms/Forearms.jpg',
  'Full Body': 'assets/images/bodyPart/Full Body/Full Body.jpg',
  'Legs': 'assets/images/bodyPart/Leg/Legs.jpg',
  'Shoulders': 'assets/images/bodyPart/Shoulders/Shoulders.jpg',
};

class DatabaseHelper {
  // 1. Singleton
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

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
        equipment TEXT,
        image_path TEXT,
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

    // Add equipment and image paths for existing databases.
    final exerciseColumns = await db.rawQuery('PRAGMA table_info(exercises)');
    if (!exerciseColumns.any((column) => column['name'] == 'equipment')) {
      await db.execute('ALTER TABLE exercises ADD COLUMN equipment TEXT');
    }
    if (!exerciseColumns.any((column) => column['name'] == 'image_path')) {
      await db.execute('ALTER TABLE exercises ADD COLUMN image_path TEXT');
    }

    // Insert Initial Data
    await _insertBodyParts(db);

    await _insertExercises(db);

    await _insertExerciseSteps(db);

    await _insertWorkoutLevels(db);
  }

  // 5. Insert Body Parts
  Future<void> _insertBodyParts(Database db) async {
    final bodyParts = [
      {'name': 'Abs', 'image': _bodyPartImagePaths['Abs']},
      {'name': 'Chest', 'image': _bodyPartImagePaths['Chest']},
      {'name': 'Arms', 'image': _bodyPartImagePaths['Arms']},
      {'name': 'Forearms', 'image': _bodyPartImagePaths['Forearms']},
      {'name': 'Shoulders', 'image': _bodyPartImagePaths['Shoulders']},
      {'name': 'Back', 'image': _bodyPartImagePaths['Back']},
      {'name': 'Legs', 'image': _bodyPartImagePaths['Legs']},
      {'name': 'Full Body', 'image': _bodyPartImagePaths['Full Body']},
    ];

    for (final part in bodyParts) {
      final existing = await db.query(
        'body_parts',
        columns: ['id'],
        where: 'name = ?',
        whereArgs: [part['name']],
        limit: 1,
      );
      if (existing.isEmpty) {
        await db.insert('body_parts', part);
      } else {
        await db.update(
          'body_parts',
          {'image': part['image']},
          where: 'id = ?',
          whereArgs: [existing.first['id']],
        );
      }
    }
  }

  // 6. Insert Exercises
  Future<void> _insertExercises(Database db) async {
    // Clear the gym marker, then mark only equipment-based exercises below.
    await db.update('exercises', {'equipment': null});

    final exercises = [
      // Chest
      {
        'body_part': 'Chest',
        'name': 'Bench Press',
        'description': 'Barbell bench press for chest strength.',
        'equipment': 'Barbell and bench',
      },
      {
        'body_part': 'Chest',
        'name': 'Incline Dumbbell Press',
        'description': 'Dumbbell press focused on the upper chest.',
        'equipment': 'Incline bench and dumbbells',
      },
      {
        'body_part': 'Chest',
        'name': 'Chest Dips',
        'description': 'Chest and triceps exercise on a dip station.',
        'equipment': 'Dip station',
      },
      {
        'body_part': 'Chest',
        'name': 'Cable Chest Fly',
        'description': 'Cable fly to train and isolate the chest.',
        'equipment': 'Cable machine',
      },
      {
        'body_part': 'Chest',
        'name': 'Chest Press Machine',
        'description': 'Machine press for controlled chest training.',
        'equipment': 'Chest press machine',
      },

      // Back
      {
        'body_part': 'Back',
        'name': 'Lat Pulldown',
        'description': 'Cable pulldown for the upper back and lats.',
        'equipment': 'Lat pulldown machine',
      },
      {
        'body_part': 'Back',
        'name': 'Seated Cable Row',
        'description': 'Seated cable row for the middle back.',
        'equipment': 'Cable row machine',
      },
      {
        'body_part': 'Back',
        'name': 'Barbell Deadlift',
        'description': 'Barbell lift for the back and posterior chain.',
        'equipment': 'Barbell and plates',
      },
      {
        'body_part': 'Back',
        'name': 'T-Bar Row',
        'description': 'Weighted row for the middle and upper back.',
        'equipment': 'T-bar row machine',
      },

      // Abs
      {
        'body_part': 'Abs',
        'name': 'Cable Crunch',
        'description': 'Weighted cable crunch for the abdominal muscles.',
        'equipment': 'Cable machine and rope attachment',
      },
      {
        'body_part': 'Abs',
        'name': 'Ab Crunch Machine',
        'description': 'Machine crunch with adjustable resistance.',
        'equipment': 'Ab crunch machine',
      },
      {
        'body_part': 'Abs',
        'name': 'Captain’s Chair Leg Raise',
        'description': 'Leg raise using a supported gym station.',
        'equipment': 'Captain’s chair station',
      },

      // Arms
      {
        'body_part': 'Arms',
        'name': 'Dumbbell Bicep Curl',
        'description': 'Dumbbell curls for the biceps.',
        'equipment': 'Dumbbells',
      },
      {
        'body_part': 'Arms',
        'name': 'Hammer Curl',
        'description': 'Neutral-grip dumbbell curl for arms and forearms.',
        'equipment': 'Dumbbells',
      },
      {
        'body_part': 'Arms',
        'name': 'Cable Triceps Pushdown',
        'description': 'Cable pushdown to train the triceps.',
        'equipment': 'Cable machine and bar attachment',
      },
      {
        'body_part': 'Arms',
        'name': 'EZ-Bar Curl',
        'description': 'EZ-bar curl for focused biceps training.',
        'equipment': 'EZ curl bar and plates',
      },

      // Shoulders
      {
        'body_part': 'Shoulders',
        'name': 'Shoulder Press',
        'description': 'Seated press for shoulder strength.',
        'equipment': 'Shoulder press machine or dumbbells',
      },
      {
        'body_part': 'Shoulders',
        'name': 'Lateral Raises',
        'description': 'Dumbbell raises for the side deltoids.',
        'equipment': 'Dumbbells',
      },
      {
        'body_part': 'Shoulders',
        'name': 'Reverse Pec Deck',
        'description': 'Machine fly for the rear deltoids.',
        'equipment': 'Reverse pec deck machine',
      },

      // Forearms
      {
        'body_part': 'Forearms',
        'name': 'Wrist Curls',
        'description': 'Weighted wrist curls for the forearms.',
        'equipment': 'Barbell or dumbbells',
      },
      {
        'body_part': 'Forearms',
        'name': 'Reverse Wrist Curl',
        'description': 'Reverse weighted wrist curl for the forearms.',
        'equipment': 'Barbell or dumbbells',
      },

      // Legs
      {
        'body_part': 'Legs',
        'name': 'Barbell Back Squat',
        'description': 'Barbell squat for the legs and glutes.',
        'equipment': 'Squat rack, barbell and plates',
      },
      {
        'body_part': 'Legs',
        'name': 'Leg Press Machine',
        'description': 'Machine press for the quadriceps and glutes.',
        'equipment': 'Leg press machine',
      },
      {
        'body_part': 'Legs',
        'name': 'Leg Extension Machine',
        'description': 'Machine exercise for the quadriceps.',
        'equipment': 'Leg extension machine',
      },
      {
        'body_part': 'Legs',
        'name': 'Seated Leg Curl',
        'description': 'Machine curl for the hamstrings.',
        'equipment': 'Seated leg curl machine',
      },
      {
        'body_part': 'Legs',
        'name': 'Calf Raise Machine',
        'description': 'Weighted calf raise using a gym machine.',
        'equipment': 'Calf raise machine',
      },

      // Full Body
      {
        'body_part': 'Full Body',
        'name': 'Barbell Deadlift',
        'description': 'Barbell lift for full-body strength.',
        'equipment': 'Barbell and plates',
      },
      {
        'body_part': 'Full Body',
        'name': 'Sled Push',
        'description': 'Full-body conditioning with a weighted sled.',
        'equipment': 'Weighted sled',
      },
      {
        'body_part': 'Full Body',
        'name': 'Kettlebell Swing',
        'description': 'Hip-drive exercise with a kettlebell.',
        'equipment': 'Kettlebell',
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

      final bodyPartId = bodyPart.first['id'] as int;
      final exerciseName = exercise['name'] as String;
      final existing = await db.query(
        'exercises',
        columns: ['id'],
        where: 'body_part_id = ? AND name = ?',
        whereArgs: [bodyPartId, exerciseName],
        limit: 1,
      );
      final values = {
        'body_part_id': bodyPartId,
        'name': exerciseName,
        'description': exercise['description'],
        'sets': 3,
        'reps': 10,
        'duration': 0,
        'equipment': exercise['equipment'],
        'image_path':
            _exerciseImagePaths['${exercise['body_part']}|$exerciseName'],
      };

      if (existing.isEmpty) {
        await db.insert('exercises', values);
      } else {
        await db.update(
          'exercises',
          values,
          where: 'id = ?',
          whereArgs: [existing.first['id']],
        );
      }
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
        'description': 'Push your body upward until your arms are straight.',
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
        await db.insert('exercise_steps', {'exercise_id': exerciseId, ...step});
      }
    }
  }

  // 8. Insert Workout Levels
  Future<void> _insertWorkoutLevels(Database db) async {
    final exercises = await db.query('exercises');

    final batch = db.batch();

    for (final exercise in exercises) {
      final exerciseId = exercise['id'] as int;

      batch.insert('workout_levels', {
        'exercise_id': exerciseId,
        'level': 'Beginner',
        'sets': 2,
        'reps': 8,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      batch.insert('workout_levels', {
        'exercise_id': exerciseId,
        'level': 'Intermediate',
        'sets': 3,
        'reps': 12,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      batch.insert('workout_levels', {
        'exercise_id': exerciseId,
        'level': 'Advanced',
        'sets': 4,
        'reps': 15,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    await batch.commit(noResult: true);
  }

  // 9. Get All Body Parts
  Future<List<Map<String, dynamic>>> getBodyParts() async {
    final db = await database;

    return await db.query('body_parts');
  }

  // 10. Get Body Part By Name
  Future<Map<String, dynamic>?> getBodyPartByName(String name) async {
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
  Future<int> insertBodyPart(Map<String, dynamic> data) async {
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

    return await db.query(
      'exercises',
      where: "equipment IS NOT NULL AND TRIM(equipment) <> ''",
      orderBy: 'id',
    );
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
      AND exercises.equipment IS NOT NULL
      AND TRIM(exercises.equipment) <> ''
      ORDER BY exercises.id
      ''',
      [bodyPartName],
    );
  }

  // 14. Insert Exercise
  Future<int> insertExercise(Map<String, dynamic> data) async {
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
  Future<int> insertExerciseStep(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert('exercise_steps', data);
  }

  // 17. Get Exercise Steps
  Future<List<Map<String, dynamic>>> getExerciseSteps(int exerciseId) async {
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

    return await db.rawInsert(
      '''
      INSERT INTO workout_plan_items (exercise_id)
      SELECT id
      FROM exercises
      WHERE id = ?
      AND equipment IS NOT NULL
      AND TRIM(equipment) <> ''
    ''',
      [exerciseId],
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

      WHERE exercises.equipment IS NOT NULL
      AND TRIM(exercises.equipment) <> ''

      ORDER BY workout_plan_items.id DESC
    ''');
  }

  // 22. Remove an exercise from the workout plan
  Future<int> removeExerciseFromWorkoutPlan(int exerciseId) async {
    final db = await database;

    return await db.delete(
      'workout_plan_items',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
    );
  }

  // 23. Clear Workout Plan
  Future<int> clearWorkoutPlan() async {
    final db = await database;

    return await db.delete('workout_plan_items');
  }
}
