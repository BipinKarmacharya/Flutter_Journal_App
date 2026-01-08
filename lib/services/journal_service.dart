import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:journal_app/models/journal_entry.dart';

class JournalService {
  static const String baseUrl = 'http://192.168.31.142:8080/journal';
  static const Duration timeout = Duration(seconds: 10);

  // Fetch all journal entries
  Future<List<JournalEntry>> getAllEntries() async {
    try {
      final response = await http.get(Uri.parse(baseUrl)).timeout(timeout);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList =
            jsonDecode(response.body) as List<dynamic>;
        return jsonList
            .map((json) => JournalEntry.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load entries: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching entries: $e');
    }
  }

  // Fetch a single journal entry by ID
  Future<JournalEntry> getEntryById(int id) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/id/$id')).timeout(timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return JournalEntry.fromJson(json);
      } else {
        throw Exception('Failed to load entry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching entry: $e');
    }
  }

  // Create a new journal entry (send only title & content)
  Future<JournalEntry> createEntry(String title, String content) async {
    try {
      final response = await http
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'title': title, 'content': content}),
          )
          .timeout(timeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return JournalEntry.fromJson(json);
      } else {
        throw Exception('Failed to create entry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating entry: $e');
    }
  }

  // Update an existing journal entry
  Future<JournalEntry> updateEntry(
    int id,
    String title,
    String content,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/id/$id'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'title': title,
              'content': content,
            }),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return JournalEntry.fromJson(json);
      } else {
        throw Exception('Failed to update entry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating entry: $e');
    }
  }

  // Delete a journal entry
  Future<void> deleteEntry(int id) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/id/$id')).timeout(timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete entry: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting entry: $e');
    }
  }
}
