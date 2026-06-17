import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = 'http://localhost:8000';

class ApiService {
  static Future<List<String>> getCollections() async {
    final response = await http.get(Uri.parse('$baseUrl/collections'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<String>();
    }
    throw Exception('Failed to load collections');
  }

  static Future<List<Map<String, dynamic>>> getFlashcards(String collection) async {
    final response = await http.get(Uri.parse('$baseUrl/collections/$collection'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load flashcards');
  }

  static Future<void> deleteFlashcard(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/delete/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete flashcard');
    }
  }

  static Future<void> generateFlashcards(String collection, String filePath) async {
    final uri = Uri.parse('$baseUrl/generate-flashcards/?collection=$collection');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', filePath));
    final response = await request.send();
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to generate flashcards');
    }
  }
}