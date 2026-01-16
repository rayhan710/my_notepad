class Note {
  final String id;
  final String title;
  final String content;
  final bool isPinned; // Tambahan baru

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned, // Tambahan baru
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'].toString(),
      title: json['title'],
      content: json['content'],
      // Konversi dari database (0/1) menjadi boolean (false/true)
      isPinned: json['is_pinned'] == '1' || json['is_pinned'] == 1,
    );
  }
}
