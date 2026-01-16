import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/note.dart';
import '../providers/note_provider.dart';

class EditNoteScreen extends ConsumerStatefulWidget {
  final Note note; // Menerima data catatan yang mau diedit
  EditNoteScreen({required this.note});

  @override
  _EditNoteScreenState createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends ConsumerState<EditNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Isi formulir dengan data lama saat halaman dibuka
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
  }

  Future<void> _updateNote() async {
    setState(() => _isLoading = true);

    final url = Uri.parse("http://10.0.2.2/notepad_api/edit_note.php");

    try {
      final response = await http.post(
        url,
        body: {
          "id": widget.note.id,
          "title": _titleController.text,
          "content": _contentController.text,
        },
      );

      if (response.statusCode == 200) {
        ref.refresh(notesProvider); // Refresh data di dashboard
        Navigator.pop(context); // Kembali ke dashboard
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Catatan diperbarui!")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal mengupdate")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Catatan"),
        backgroundColor: Colors.blue[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: "Judul",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _contentController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: "Isi Catatan",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                ),
                onPressed: _isLoading ? null : _updateNote,
                child: Text(
                  "Simpan Perubahan",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
