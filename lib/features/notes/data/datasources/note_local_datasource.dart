import 'package:hive/hive.dart';

import '../models/note_model.dart';

abstract class NoteLocalDataSource {
  List<NoteModel> getNotes();
  Future<void> addNote(NoteModel note);
  Future<void> updateNote(NoteModel note);
  Future<void> deleteNote(String id);
}

class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  static const String _key = 'notes';

  final Box notesBox;

  const NoteLocalDataSourceImpl(this.notesBox);

  @override
  List<NoteModel> getNotes() {
    final raw = notesBox.get(_key) as List<dynamic>?;
    if (raw == null) return [];
    final list = raw.map((e) => NoteModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<void> _persist(List<NoteModel> notes) => notesBox.put(_key, notes.map((n) => n.toJson()).toList());

  @override
  Future<void> addNote(NoteModel note) async {
    final current = getNotes()..add(note);
    await _persist(current);
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    final current = getNotes()..removeWhere((n) => n.id == note.id);
    current.add(note);
    await _persist(current);
  }

  @override
  Future<void> deleteNote(String id) async {
    final current = getNotes()..removeWhere((n) => n.id == id);
    await _persist(current);
  }
}
