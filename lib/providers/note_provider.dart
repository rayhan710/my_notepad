import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/note.dart';

const String baseUrl = "http://10.0.2.2/notepad_api";

final notesProvider = FutureProvider.autoDispose<List<Note>>((ref) async {
  final response = await http.get(Uri.parse("$baseUrl/get_notes.php"));

  if (response.statusCode == 200) {
    final List data = json.decode(response.body);
    return data.map((e) => Note.fromJson(e)).toList();
  } else {
    throw Exception('Gagal memuat data');
  }
});
