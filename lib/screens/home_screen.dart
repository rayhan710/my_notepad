import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/note_provider.dart';
import '../providers/theme_provider.dart'; // Import Provider Tema
import 'add_note_screen.dart';
import 'edit_note_screen.dart';
import 'login_screen.dart';

class HomeScreen extends ConsumerWidget {
  // Fungsi Pin
  Future<void> _togglePin(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final url = Uri.parse("http://10.0.2.2/notepad_api/toggle_pin.php");
    try {
      final response = await http.post(url, body: {"id": id});
      if (response.statusCode == 200) {
        ref.refresh(notesProvider);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memproses pin")));
    }
  }

  // Fungsi Hapus
  Future<void> _deleteNote(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final url = Uri.parse("http://10.0.2.2/notepad_api/delete_note.php");
    try {
      await http.post(url, body: {"id": id});
      ref.refresh(notesProvider);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Catatan dihapus")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menghapus")));
    }
  }

  // Fungsi Logout
  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);

    // Cek apakah sedang Mode Gelap atau Terang
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final themeModeState = ref.watch(themeProvider); // Untuk ikon toggle

    return Scaffold(
      appBar: AppBar(
        title: Text("Catatan Saya"),
        actions: [
          // TOMBOL GANTI TEMA (Matahari / Bulan)
          IconButton(
            icon: Icon(
              themeModeState == ThemeMode.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme();
            },
            tooltip: "Ganti Tema",
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _logout(context),
            tooltip: "Keluar",
          ),
        ],
      ),
      body: notesAsync.when(
        data: (notes) => notes.isEmpty
            ? Center(child: Text("Belum ada catatan"))
            : ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];

                  // LOGIKA WARNA KARTU (Agar bagus di Gelap & Terang)
                  Color cardColor;
                  if (note.isPinned) {
                    // Jika dipin: Kuning muda (Terang) / Emas Gelap (Gelap)
                    cardColor = isDarkMode
                        ? Color(0xFF463C05)
                        : Colors.yellow[50]!;
                  } else {
                    // Jika biasa: Putih (Terang) / Abu Gelap (Gelap)
                    cardColor = isDarkMode ? Colors.grey[800]! : Colors.white;
                  }

                  Color textColor = isDarkMode ? Colors.white : Colors.black;
                  Color subTextColor = isDarkMode
                      ? Colors.grey[400]!
                      : Colors.grey[800]!;

                  return Card(
                        elevation: note.isPinned ? 4 : 1,
                        color: cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: note.isPinned
                              ? BorderSide(color: Colors.blue, width: 1.5)
                              : BorderSide.none,
                        ),
                        margin: EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditNoteScreen(note: note),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          if (note.isPinned)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                right: 8.0,
                                              ),
                                              child:
                                                  Icon(
                                                    Icons.push_pin,
                                                    size: 18,
                                                    color: Colors.blue,
                                                  ).animate().scale().rotate(
                                                    begin: -0.5,
                                                    end: 0,
                                                  ),
                                            ),
                                          Expanded(
                                            child: Text(
                                              note.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: isDarkMode
                                                    ? Colors.blue[200]
                                                    : Colors.blue[900],
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      constraints: BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon:
                                          Icon(
                                                note.isPinned
                                                    ? Icons.push_pin
                                                    : Icons.push_pin_outlined,
                                                color: note.isPinned
                                                    ? Colors.blue
                                                    : Colors.grey,
                                              )
                                              .animate(
                                                target: note.isPinned ? 1 : 0,
                                              )
                                              .shake(
                                                hz: 4,
                                                curve: Curves.easeInOutCubic,
                                              )
                                              .scale(
                                                begin: Offset(1, 1),
                                                end: Offset(1.2, 1.2),
                                              ),

                                      onPressed: () =>
                                          _togglePin(context, ref, note.id),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  note.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: subTextColor),
                                ),
                                SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    InkWell(
                                      onTap: () =>
                                          _deleteNote(context, ref, note.id),
                                      child: Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: Colors.red[300],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideX(begin: 0.2, end: 0);
                },
              ),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddNoteScreen()),
          );
        },
      ),
    );
  }
}
