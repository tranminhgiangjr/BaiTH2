import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class StorageService {
  final SharedPreferences prefs;
  static const _kNotesKey = 'smart_notes_v1';
  static const _kThemeKey = 'smart_note_theme_v1';

  StorageService({required this.prefs});

  Future<List<Note>> loadNotes() async {
    final raw = prefs.getString(_kNotesKey);
    if (raw == null || raw.isEmpty) return <Note>[];
    try {
      return Note.listFromJson(raw);
    } catch (_) {
      return <Note>[];
    }
  }

  ThemeMode getSavedThemeMode() {
    final raw = prefs.getString(_kThemeKey);
    if (raw == null) return ThemeMode.light;
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setSavedThemeMode(ThemeMode mode) async {
    final raw = mode == ThemeMode.dark
        ? 'dark'
        : mode == ThemeMode.system
        ? 'system'
        : 'light';
    await prefs.setString(_kThemeKey, raw);
  }

  Future<void> saveNotes(List<Note> notes) async {
    final raw = Note.listToJson(notes);
    await prefs.setString(_kNotesKey, raw);
  }

  Future<void> addOrUpdateNote(Note note) async {
    final notes = await loadNotes();
    final idx = notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      notes[idx] = note;
    } else {
      notes.insert(0, note);
    }
    await saveNotes(notes);
  }

  Future<void> deleteNoteById(String id) async {
    final notes = await loadNotes();
    notes.removeWhere((n) => n.id == id);
    await saveNotes(notes);
  }
}
