import 'package:flutter/foundation.dart';
import '../models/note.dart';

class NotesProvider extends ChangeNotifier {
  final List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote(String title, String body) {
    final now = DateTime.now();
    _notes.insert(
      0,
      Note(
        id: now.microsecondsSinceEpoch.toString(),
        title: title.trim(),
        body: body.trim(),
        createdAt: now,
        updatedAt: now,
      ),
    );
    notifyListeners();
  }

  void updateNote(String id, String title, String body) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;

    _notes[index] = _notes[index].copyWith(
      title: title.trim(),
      body: body.trim(),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }
}
