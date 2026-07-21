import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/trivia_model.dart';

class QuizService {
  QuizService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<TriviaModel> fetchQuestions({String? category}) async {
    final selectedCategory = category ?? 'Sains';
    final prompt = buildPrompt(kategori: selectedCategory, jumlahSoal: 10);

    final uri = Uri.parse('https://opentdb.com/api.php?amount=10&type=multiple');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data quiz dari API');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded['response_code'] != 0) {
      throw Exception('API mengembalikan response_code bukan 0');
    }

    final model = TriviaModel.fromJson(decoded);
    final selected = selectedCategory.toLowerCase();
    final categoryLabel = selected == 'sains' ? 'Sains' : 'Sejarah Indonesia';
    final questions = model.questions.map((question) {
      return TriviaQuestion(
        id: question.id,
        category: categoryLabel,
        type: question.type,
        difficulty: question.difficulty,
        question: question.question,
        correctAnswer: question.correctAnswer,
        incorrectAnswers: question.incorrectAnswers,
        options: question.options,
        explanation: question.explanation,
      );
    }).toList();

    return TriviaModel(questions: questions.take(10).toList());
  }

  String buildPrompt({required String kategori, required int jumlahSoal}) {
    final normalizedCategory = kategori.toLowerCase() == 'sains'
        ? 'Pengetahuan Umum Sains (Astronomi, Biologi, Fisika, Kimia)'
        : 'Pengetahuan Umum Sejarah Indonesia (Era Kerajaan, Kolonialisme, Kemerdekaan, Tokoh Nasional)';

    return '''
Bertindaklah sebagai "Content Creator Quiz Trivia" profesional. Tugas Anda adalah membuat kumpulan soal pilihan ganda berdasarkan kategori yang diminta.

**KATEGORI**
$normalizedCategory

**ATURAN GENERASI**
- Bahasa: Indonesia yang baku namun mudah dimengerti.
- Jumlah Soal: $jumlahSoal soal.
- Tingkat Kesulitan: Variatif (Mudah, Sedang, Sulit).
- Struktur Jawaban: Harus ada 4 pilihan (A, B, C, D) dengan hanya 1 jawaban benar.
- Hindari jawaban "Semua di atas benar" atau "Tidak ada yang benar".
- Berikan penjelasan singkat mengapa jawaban tersebut benar.

**FORMAT OUTPUT (Wajib JSON Murni)**
Pastikan output hanya berupa JSON array tanpa teks pembuka atau penutup markdown agar bisa langsung di-parse oleh aplikasi Flutter/Dart.

**STRUKTUR DATA**
[
  {
    "id": "string_unik",
    "kategori": "Sains" atau "Sejarah Indonesia",
    "pertanyaan": "Teks pertanyaan di sini?",
    "pilihan": ["Opsi A", "Opsi B", "Opsi C", "Opsi D"],
    "jawaban_benar": "Teks yang sama persis dengan salah satu di array pilihan",
    "penjelasan": "Penjelasan singkat terkait fakta tersebut.",
    "kesulitan": "Mudah/Sedang/Sulit"
  }
]
''';
  }

  String sanitizeJsonResponse(String rawResponse) {
    final start = rawResponse.indexOf('[');
    final end = rawResponse.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      return rawResponse.substring(start, end + 1).trim();
    }
    return rawResponse.trim();
  }

  Future<TriviaModel> parseAiResponse(String rawResponse) async {
    final sanitized = sanitizeJsonResponse(rawResponse);
    final decoded = jsonDecode(sanitized);
    return TriviaModel.fromJson(decoded);
  }
}
