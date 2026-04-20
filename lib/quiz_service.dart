import 'dart:convert';
import 'package:http/http.dart' as http;

class QuizService {
  static const String apiKey = "qa_sk_3621e2d83d546832cb0ed69596b9cf5fec771992";

  static Future<List<dynamic>> fetchQuestions() async {
    final url = Uri.parse(
        "https://quizapi.io/api/v1/questions?limit=10&category=Programming&difficulty=EASY&type=MULTIPLE_CHOICE");

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $apiKey",
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is List) {
        return decoded;
      } else if (decoded['data'] != null) {
        return decoded['data'];
      } else {
        throw Exception("Invalid API response format");
      }
    } else {
      throw Exception("Failed to load questions");
    }
  }
}