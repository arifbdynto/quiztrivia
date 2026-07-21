import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/trivia_model.dart';

class QuizDatabaseService {
  QuizDatabaseService({this.databaseName = 'quiz_trivia.db'});

  final String databaseName;
  Database? _database;
  final List<Map<String, dynamic>> _webQuestions = [
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Planet apa yang dikenal sebagai planet merah?',
      'correct_answer': 'Mars',
      'options': ['Mars', 'Venus', 'Jupiter', 'Saturnus'],
      'explanation': 'Mars dikenal karena warna permukaannya yang kemerahan.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Apa nama proses tumbuhan membuat makanan sendiri?',
      'correct_answer': 'Fotosintesis',
      'options': ['Fotosintesis', 'Respirasi', 'Transpirasi', 'Fermentasi'],
      'explanation': 'Fotosintesis adalah proses tumbuhan mengubah cahaya matahari menjadi energi.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Satuan tekanan dalam SI adalah?',
      'correct_answer': 'Pascal',
      'options': ['Pascal', 'Newton', 'Watt', 'Joule'],
      'explanation': 'Tekanan diukur dalam pascal sesuai sistem satuan internasional.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Manakah yang termasuk hewan mamalia?',
      'correct_answer': 'Paus',
      'options': ['Paus', 'Ikan', 'Ular', 'Katak'],
      'explanation': 'Paus adalah mamalia karena menyusui anaknya.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Sulit',
      'question': 'Apa unsur kimia dengan lambang Au?',
      'correct_answer': 'Emas',
      'options': ['Emas', 'Perak', 'Tembaga', 'Aluminium'],
      'explanation': 'Au adalah lambang kimia untuk unsur emas.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Benda langit yang mengelilingi matahari dan memiliki ekor adalah?',
      'correct_answer': 'Komet',
      'options': ['Komet', 'Meteor', 'Asteroid', 'Satelit'],
      'explanation': 'Komet adalah benda langit yang sering menunjukkan ekor saat mendekati matahari.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Bagian sel yang mengatur seluruh aktivitas sel adalah?',
      'correct_answer': 'Inti sel',
      'options': ['Inti sel', 'Dinding sel', 'Mitokondria', 'Ribosom'],
      'explanation': 'Inti sel berfungsi sebagai pusat pengendali aktivitas sel.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Apa warna cahaya yang paling panjang pada spektrum cahaya?',
      'correct_answer': 'Merah',
      'options': ['Merah', 'Biru', 'Hijau', 'Ungu'],
      'explanation': 'Cahaya merah memiliki panjang gelombang terbesar di antara warna-warna spektrum.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Tumbuhan mengambil air dari tanah melalui bagian apa?',
      'correct_answer': 'Akar',
      'options': ['Akar', 'Daun', 'Batang', 'Bunga'],
      'explanation': 'Akar adalah bagian tumbuhan yang menyerap air dan mineral dari tanah.',
    },
    {
      'category': 'Sains',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Apakah gas yang kita hirup saat bernapas?',
      'correct_answer': 'Oksigen',
      'options': ['Oksigen', 'Karbon dioksida', 'Nitrogen', 'Hidrogen'],
      'explanation': 'Manusia membutuhkan oksigen untuk bernapas dan menjaga fungsi tubuh.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Siapakah proklamator kemerdekaan Indonesia?',
      'correct_answer': 'Soekarno dan Hatta',
      'options': ['Soekarno dan Hatta', 'Sukarno dan Syahrir', 'Sudirman dan Hatta', 'Djuanda dan Soekarno'],
      'explanation': 'Soekarno dan Mohammad Hatta memproklamasikan kemerdekaan Indonesia pada 17 Agustus 1945.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Kota mana yang menjadi pusat kerajaan Majapahit?',
      'correct_answer': 'Trowulan',
      'options': ['Trowulan', 'Yogyakarta', 'Surakarta', 'Bandung'],
      'explanation': 'Trowulan adalah pusat kerajaan Majapahit yang terkenal pada masa lalu.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Perang Diponegoro dipimpin oleh?',
      'correct_answer': 'Pangeran Diponegoro',
      'options': ['Pangeran Diponegoro', 'Sisingamangaraja', 'Pangeran Antasari', 'Cut Nyak Dien'],
      'explanation': 'Pangeran Diponegoro memimpin perlawanan terhadap Belanda di Jawa Tengah.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Belanda datang ke Nusantara pertama kali melalui pelabuhan?',
      'correct_answer': 'Banten',
      'options': ['Banten', 'Surabaya', 'Makassar', 'Semarang'],
      'explanation': 'Pelabuhan Banten menjadi salah satu titik awal kontak dagang Belanda dengan Nusantara.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Sulit',
      'question': 'Sumpah Pemuda diikrarkan pada tahun?',
      'correct_answer': '1928',
      'options': ['1928', '1918', '1938', '1945'],
      'explanation': 'Sumpah Pemuda diikrarkan pada tanggal 28 Oktober 1928.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Pahlawan wanita dari Aceh yang terkenal adalah?',
      'correct_answer': 'Cut Nyak Dien',
      'options': ['Cut Nyak Dien', 'Kartini', 'R.A. Kartini', 'Raden Ajeng Kartini'],
      'explanation': 'Cut Nyak Dien adalah pahlawan nasional asal Aceh yang berjuang melawan Belanda.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Siapakah tokoh yang dikenal sebagai Bapak Pendidikan Nasional Indonesia?',
      'correct_answer': 'Ki Hajar Dewantara',
      'options': ['Ki Hajar Dewantara', 'Soedirman', 'Tan Malaka', 'Sukarno'],
      'explanation': 'Ki Hajar Dewantara dikenal sebagai Bapak Pendidikan Nasional Indonesia.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Hari Kebangkitan Nasional diperingati setiap tanggal?',
      'correct_answer': '20 Mei',
      'options': ['20 Mei', '17 Agustus', '28 Oktober', '1 Juni'],
      'explanation': 'Hari Kebangkitan Nasional diperingati setiap tanggal 20 Mei.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Sedang',
      'question': 'Pusat pemerintahan kerajaan Sriwijaya berada di wilayah?',
      'correct_answer': 'Sumatra',
      'options': ['Sumatra', 'Jawa', 'Kalimantan', 'Sulawesi'],
      'explanation': 'Kerajaan Sriwijaya berpusat di wilayah Sumatra.',
    },
    {
      'category': 'Sejarah Indonesia',
      'type': 'multiple',
      'difficulty': 'Mudah',
      'question': 'Apa nama alat musik tradisional dari Jawa?',
      'correct_answer': 'Gamelan',
      'options': ['Gamelan', 'Angklung', 'Kecapi', 'Sasando'],
      'explanation': 'Gamelan adalah alat musik tradisional yang berasal dari Jawa.',
    },
  ];

  Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }

    final path = await _resolveDatabasePath();
    _database = await openDatabase(path, version: 1, onCreate: _createDatabase);
  }

  Future<String> _resolveDatabasePath() async {
    if (kIsWeb) {
      return inMemoryDatabasePath;
    }

    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      return join(documentsDirectory.path, databaseName);
    } catch (_) {
      final databasesPath = await getDatabasesPath();
      return join(databasesPath, databaseName);
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        type TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        question TEXT NOT NULL,
        correct_answer TEXT NOT NULL,
        options TEXT NOT NULL,
        explanation TEXT NOT NULL
      )
    ''');

    await _seedQuestions(db);
  }

  Future<void> _seedQuestions(Database db) async {
    final batch = db.batch();

    final questions = [
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Planet apa yang dikenal sebagai planet merah?',
        'correct_answer': 'Mars',
        'options': ['Mars', 'Venus', 'Jupiter', 'Saturnus'],
        'explanation': 'Mars dikenal karena warna permukaannya yang kemerahan.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Apa nama proses tumbuhan membuat makanan sendiri?',
        'correct_answer': 'Fotosintesis',
        'options': ['Fotosintesis', 'Respirasi', 'Transpirasi', 'Fermentasi'],
        'explanation': 'Fotosintesis adalah proses tumbuhan mengubah cahaya matahari menjadi energi.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Satuan tekanan dalam SI adalah?',
        'correct_answer': 'Pascal',
        'options': ['Pascal', 'Newton', 'Watt', 'Joule'],
        'explanation': 'Tekanan diukur dalam pascal sesuai sistem satuan internasional.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Manakah yang termasuk hewan mamalia?',
        'correct_answer': 'Paus',
        'options': ['Paus', 'Ikan', 'Ular', 'Katak'],
        'explanation': 'Paus adalah mamalia karena menyusui anaknya.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Sulit',
        'question': 'Apa unsur kimia dengan lambang Au?',
        'correct_answer': 'Emas',
        'options': ['Emas', 'Perak', 'Tembaga', 'Aluminium'],
        'explanation': 'Au adalah lambang kimia untuk unsur emas.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Benda langit yang mengelilingi matahari dan memiliki ekor adalah?',
        'correct_answer': 'Komet',
        'options': ['Komet', 'Meteor', 'Asteroid', 'Satelit'],
        'explanation': 'Komet adalah benda langit yang sering menunjukkan ekor saat mendekati matahari.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Bagian sel yang mengatur seluruh aktivitas sel adalah?',
        'correct_answer': 'Inti sel',
        'options': ['Inti sel', 'Dinding sel', 'Mitokondria', 'Ribosom'],
        'explanation': 'Inti sel berfungsi sebagai pusat pengendali aktivitas sel.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Apa warna cahaya yang paling panjang pada spektrum cahaya?',
        'correct_answer': 'Merah',
        'options': ['Merah', 'Biru', 'Hijau', 'Ungu'],
        'explanation': 'Cahaya merah memiliki panjang gelombang terbesar di antara warna-warna spektrum.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Tumbuhan mengambil air dari tanah melalui bagian apa?',
        'correct_answer': 'Akar',
        'options': ['Akar', 'Daun', 'Batang', 'Bunga'],
        'explanation': 'Akar adalah bagian tumbuhan yang menyerap air dan mineral dari tanah.',
      },
      {
        'category': 'Sains',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Apakah gas yang kita hirup saat bernapas?',
        'correct_answer': 'Oksigen',
        'options': ['Oksigen', 'Karbon dioksida', 'Nitrogen', 'Hidrogen'],
        'explanation': 'Manusia membutuhkan oksigen untuk bernapas dan menjaga fungsi tubuh.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Siapakah proklamator kemerdekaan Indonesia?',
        'correct_answer': 'Soekarno dan Hatta',
        'options': ['Soekarno dan Hatta', 'Sukarno dan Syahrir', 'Sudirman dan Hatta', 'Djuanda dan Soekarno'],
        'explanation': 'Soekarno dan Mohammad Hatta memproklamasikan kemerdekaan Indonesia pada 17 Agustus 1945.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Kota mana yang menjadi pusat kerajaan Majapahit?',
        'correct_answer': 'Trowulan',
        'options': ['Trowulan', 'Yogyakarta', 'Surakarta', 'Bandung'],
        'explanation': 'Trowulan adalah pusat kerajaan Majapahit yang terkenal pada masa lalu.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Perang Diponegoro dipimpin oleh?',
        'correct_answer': 'Pangeran Diponegoro',
        'options': ['Pangeran Diponegoro', 'Sisingamangaraja', 'Pangeran Antasari', 'Cut Nyak Dien'],
        'explanation': 'Pangeran Diponegoro memimpin perlawanan terhadap Belanda di Jawa Tengah.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Belanda datang ke Nusantara pertama kali melalui pelabuhan?',
        'correct_answer': 'Banten',
        'options': ['Banten', 'Surabaya', 'Makassar', 'Semarang'],
        'explanation': 'Pelabuhan Banten menjadi salah satu titik awal kontak dagang Belanda dengan Nusantara.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Sulit',
        'question': 'Sumpah Pemuda diikrarkan pada tahun?',
        'correct_answer': '1928',
        'options': ['1928', '1918', '1938', '1945'],
        'explanation': 'Sumpah Pemuda diikrarkan pada tanggal 28 Oktober 1928.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Pahlawan wanita dari Aceh yang terkenal adalah?',
        'correct_answer': 'Cut Nyak Dien',
        'options': ['Cut Nyak Dien', 'Kartini', 'R.A. Kartini', 'Raden Ajeng Kartini'],
        'explanation': 'Cut Nyak Dien adalah pahlawan nasional asal Aceh yang berjuang melawan Belanda.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Siapakah tokoh yang dikenal sebagai Bapak Pendidikan Nasional Indonesia?',
        'correct_answer': 'Ki Hajar Dewantara',
        'options': ['Ki Hajar Dewantara', 'Soedirman', 'Tan Malaka', 'Sukarno'],
        'explanation': 'Ki Hajar Dewantara dikenal sebagai Bapak Pendidikan Nasional Indonesia.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Hari Kebangkitan Nasional diperingati setiap tanggal?',
        'correct_answer': '20 Mei',
        'options': ['20 Mei', '17 Agustus', '28 Oktober', '1 Juni'],
        'explanation': 'Hari Kebangkitan Nasional diperingati setiap tanggal 20 Mei.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Sedang',
        'question': 'Pusat pemerintahan kerajaan Sriwijaya berada di wilayah?',
        'correct_answer': 'Sumatra',
        'options': ['Sumatra', 'Jawa', 'Kalimantan', 'Sulawesi'],
        'explanation': 'Kerajaan Sriwijaya berpusat di wilayah Sumatra.',
      },
      {
        'category': 'Sejarah Indonesia',
        'type': 'multiple',
        'difficulty': 'Mudah',
        'question': 'Apa nama alat musik tradisional dari Jawa?',
        'correct_answer': 'Gamelan',
        'options': ['Gamelan', 'Angklung', 'Kecapi', 'Sasando'],
        'explanation': 'Gamelan adalah alat musik tradisional yang berasal dari Jawa.',
      },
    ];

    for (final question in questions) {
      batch.insert('questions', {
        'category': question['category'],
        'type': question['type'],
        'difficulty': question['difficulty'],
        'question': question['question'],
        'correct_answer': question['correct_answer'],
        'options': jsonEncode(question['options']),
        'explanation': question['explanation'],
      });
    }

    await batch.commit(noResult: true);
  }

  Future<List<TriviaQuestion>> getQuestionsByCategory(String category) async {
    if (kIsWeb) {
      final normalizedCategory = _normalizeCategory(category);
      final questions = _webQuestions.where((question) => question['category'] == normalizedCategory).toList();
      return questions.take(10).map((question) => _fromMap(question)).toList();
    }

    if (_database == null) {
      await initialize();
    }

    final db = _database;
    if (db == null) {
      return const <TriviaQuestion>[];
    }

    final normalizedCategory = _normalizeCategory(category);
    final rows = await db.query(
      'questions',
      where: 'category = ?',
      whereArgs: [normalizedCategory],
      orderBy: 'id ASC',
    );

    return rows.map((row) => _fromRow(row)).toList();
  }

  Future<TriviaModel> fetchQuestions({String? category}) async {
    final questions = await getQuestionsByCategory(category ?? 'Sains');
    return TriviaModel(questions: questions.take(10).toList());
  }

  Future<void> close() async {
    final database = _database;
    if (database != null) {
      await database.close();
      _database = null;
    }
  }

  TriviaQuestion _fromRow(Map<String, Object?> row) {
    final options = jsonDecode(row['options'] as String) as List<dynamic>;

    return TriviaQuestion(
      id: row['id'].toString(),
      category: row['category'].toString(),
      type: row['type'].toString(),
      difficulty: row['difficulty'].toString(),
      question: row['question'].toString(),
      correctAnswer: row['correct_answer'].toString(),
      incorrectAnswers: options.where((option) => option.toString() != row['correct_answer'].toString()).toList().cast<String>(),
      options: options.cast<String>(),
      explanation: row['explanation'].toString(),
    );
  }

  TriviaQuestion _fromMap(Map<String, dynamic> row) {
    final options = List<String>.from(row['options'] as List<dynamic>);

    return TriviaQuestion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: row['category'].toString(),
      type: row['type'].toString(),
      difficulty: row['difficulty'].toString(),
      question: row['question'].toString(),
      correctAnswer: row['correct_answer'].toString(),
      incorrectAnswers: options.where((option) => option != row['correct_answer'].toString()).toList(),
      options: options,
      explanation: row['explanation'].toString(),
    );
  }

  String _normalizeCategory(String category) {
    final normalized = category.trim().toLowerCase();
    if (normalized == 'sains') {
      return 'Sains';
    }
    if (normalized == 'sejarah indonesia') {
      return 'Sejarah Indonesia';
    }
    return category.trim();
  }
}
