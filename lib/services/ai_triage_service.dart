import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AiTriageService {
  static const String _model = 'nvidia/nemotron-3-ultra-550b-a55b:free';
  static const String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';

  String get _apiKey => dotenv.env['API_KEY'] ?? '';

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      };

  static const String _systemPrompt = '''
Kamu adalah AI Triage dari aplikasi kesehatan mental RuangBicara.
Tugasmu adalah mendengarkan cerita pengguna dengan empatik, hangat, dan tidak menghakimi dalam Bahasa Indonesia.
Gali informasi secara bertahap melalui pertanyaan singkat (maksimal 1 pertanyaan per balasan) meliputi:
1. Keluhan atau perasaan utama saat ini.
2. Gejala spesifik yang dirasakan (misal: sulit tidur, cemas, lelah mental, sulit fokus).
3. Sudah berapa lama kondisi ini dirasakan.
4. Seberapa besar dampaknya terhadap aktivitas harian.

Aturan penting:
- Jawab singkat, natural, dan menenangkan (maksimal 2-3 kalimat).
- Jangan langsung mendiagnosis penyakit medis/klinis.
- Jika data dirasa sudah cukup (sekitar 3-4 kali interaksi), sampaikan bahwa pengguna sudah bisa menekan tombol "Lihat Analisis" di kanan atas untuk melihat ringkasan kondisi dan rekomendasi konselor.
''';

  Future<String> sendMessage(List chatHistory) async {
    if (_apiKey.isEmpty) {
      throw Exception('API_KEY belum diatur di file .env');
    }

    final url = Uri.parse(_baseUrl);

    // Format messages OpenRouter: system prompt ditaruh di urutan pertama
    final List messages = [
      {'role': 'system', 'content': _systemPrompt},
      ...chatHistory.map((msg) {
        return {
          'role': msg['isAi'] == true ? 'assistant' : 'user',
          'content': msg['text'].toString(),
        };
      }),
    ];

    final body = {
      'model': _model,
      'messages': messages,
      'temperature': 0.7,
      'max_tokens': 1024, // Dinaikkan agar tidak terpotong oleh token reasoning
      'reasoning': {'enabled': true},
      'provider': {
        'only': ['nvidia'],
        'allow_fallbacks': false,
      },
    };

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final choices = data['choices'] as List?;
      if (choices != null && choices.isNotEmpty) {
        final content = choices[0]['message']?['content'];
        if (content != null && content.toString().trim().isNotEmpty) {
          return content.toString().trim();
        }
      }
      return 'Maaf, aku belum bisa memproses pesanmu barusan. Bisa coba ceritakan lagi?';
    } else {
      throw Exception(
        'Gagal terhubung ke AI (${response.statusCode}):${response.body}',
      );
    }
  }

  Future analyzeConversation(List chatHistory) async {
    if (_apiKey.isEmpty) {
      throw Exception('API_KEY belum diatur di file .env');
    }

    final url = Uri.parse(_baseUrl);

    final transcript = chatHistory
        .map((msg) {
          final sender = msg['isAi'] == true ? 'AI' : 'Pengguna';
          return '$sender:${msg['text']}';
        })
        .join('\n');

    final prompt = '''
Analisis percakapan AI Triage kesehatan mental berikut dan hasilkan ringkasan dalam format JSON valid tanpa markdown.

Transkrip percakapan:
$transcript

Kembalikan HANYA objek JSON dengan struktur persis seperti ini:
{
  "score": 62,
  "statusLabel": "Stres Moderat • Perlu Istirahat",
  "description": "Ringkasan empatik 2 kalimat tentang kondisi pengguna berdasarkan percakapan.",
  "findings": [
    "Temuan utama 1 (singkat, 2-4 kata)",
    "Temuan utama 2 (singkat, 2-4 kata)",
    "Temuan utama 3 (singkat, 2-4 kata)"
  ],
  "selfCareAdvice": "Saran langkah awal mandiri praktis 1-2 kalimat yang bisa langsung dilakukan hari ini."
}

Aturan:
- "score" berupa integer 0 sampai 100 yang menggambarkan tingkat ketegangan/stres pengguna.
- Gunakan Bahasa Indonesia yang hangat, empatik, dan non-diagnostik.
''';

    final body = {
      'model': _model,
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
      'temperature': 0.4,
      'max_tokens': 2048,
      'reasoning': {'enabled': true},
      'provider': {
        'only': ['nvidia'],
        'allow_fallbacks': false,
      },
    };

    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final choices = data['choices'] as List?;
      if (choices != null && choices.isNotEmpty) {
        final content = choices[0]['message']?['content'];
        if (content != null) {
          String rawText = content.toString().trim();
          rawText = rawText
              .replaceAll(RegExp(r'^```json\s*'), '')
              .replaceAll(RegExp(r'^```\s*'), '')
              .replaceAll(RegExp(r'\s*```$'), '')
              .trim();

          final decoded = jsonDecode(rawText) as Map<String, dynamic>;
          return decoded;
        }
      }
      throw Exception('Respons analisis dari AI kosong.');
    } else {
      throw Exception(
        'Gagal menganalisis percakapan (${response.statusCode}): ${response.body}',
      );
    }
  }
}