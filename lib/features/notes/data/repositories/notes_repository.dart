import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:convert';
import 'dart:io';
import 'package:uuid/uuid.dart';

import '../../../../core/models/note.dart';
import '../../../../core/models/highlight.dart';
import '../../../../core/config/supabase_config.dart';

class NotesRepository {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  Future<List<Note>> getNotes() async {
    try {
      // First try to get from Supabase
      final response = await _supabase
          .from(SupabaseConfig.notesTable)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Note.fromJson(json))
          .toList();
    } catch (e) {
      // If Supabase fails, try to get from local storage
      return await _getCachedNotes();
    }
  }

  Future<List<Highlight>> getHighlights() async {
    try {
      // First try to get from Supabase
      final response = await _supabase
          .from(SupabaseConfig.highlightsTable)
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Highlight.fromJson(json))
          .toList();
    } catch (e) {
      // If Supabase fails, try to get from local storage
      return await _getCachedHighlights();
    }
  }

  Future<void> addNote(
    String lessonId,
    String content, {
    String? verseReference,
    int? startOffset,
    int? endOffset,
  }) async {
    try {
      final note = Note(
        id: _uuid.v4(),
        userId: _getCurrentUserId(),
        lessonId: lessonId,
        content: content,
        verseReference: verseReference,
        startOffset: startOffset,
        endOffset: endOffset,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to Supabase
      await _supabase
          .from(SupabaseConfig.notesTable)
          .insert(note.toJson());

      // Also save locally for offline access
      await _cacheNote(note);
    } catch (e) {
      // If Supabase fails, save locally only
      final note = Note(
        id: _uuid.v4(),
        userId: _getCurrentUserId(),
        lessonId: lessonId,
        content: content,
        verseReference: verseReference,
        startOffset: startOffset,
        endOffset: endOffset,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isSynced: false,
      );

      await _cacheNote(note);
    }
  }

  Future<void> updateNote(String noteId, String content) async {
    try {
      // Update in Supabase
      await _supabase
          .from(SupabaseConfig.notesTable)
          .update({
            'content': content,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', noteId);

      // Update local cache
      await _updateCachedNote(noteId, content);
    } catch (e) {
      // If Supabase fails, update locally only
      await _updateCachedNote(noteId, content);
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      // Delete from Supabase
      await _supabase
          .from(SupabaseConfig.notesTable)
          .delete()
          .eq('id', noteId);

      // Delete from local cache
      await _deleteCachedNote(noteId);
    } catch (e) {
      // If Supabase fails, delete locally only
      await _deleteCachedNote(noteId);
    }
  }

  Future<void> addHighlight(
    String lessonId,
    String text,
    int startOffset,
    int endOffset,
    String color, {
    String? verseReference,
  }) async {
    try {
      final highlight = Highlight(
        id: _uuid.v4(),
        userId: _getCurrentUserId(),
        lessonId: lessonId,
        text: text,
        startOffset: startOffset,
        endOffset: endOffset,
        color: color,
        verseReference: verseReference,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save to Supabase
      await _supabase
          .from(SupabaseConfig.highlightsTable)
          .insert(highlight.toJson());

      // Also save locally for offline access
      await _cacheHighlight(highlight);
    } catch (e) {
      // If Supabase fails, save locally only
      final highlight = Highlight(
        id: _uuid.v4(),
        userId: _getCurrentUserId(),
        lessonId: lessonId,
        text: text,
        startOffset: startOffset,
        endOffset: endOffset,
        color: color,
        verseReference: verseReference,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isSynced: false,
      );

      await _cacheHighlight(highlight);
    }
  }

  Future<void> updateHighlight(String highlightId, String color) async {
    try {
      // Update in Supabase
      await _supabase
          .from(SupabaseConfig.highlightsTable)
          .update({
            'color': color,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', highlightId);

      // Update local cache
      await _updateCachedHighlight(highlightId, color);
    } catch (e) {
      // If Supabase fails, update locally only
      await _updateCachedHighlight(highlightId, color);
    }
  }

  Future<void> deleteHighlight(String highlightId) async {
    try {
      // Delete from Supabase
      await _supabase
          .from(SupabaseConfig.highlightsTable)
          .delete()
          .eq('id', highlightId);

      // Delete from local cache
      await _deleteCachedHighlight(highlightId);
    } catch (e) {
      // If Supabase fails, delete locally only
      await _deleteCachedHighlight(highlightId);
    }
  }

  Future<void> syncNotes() async {
    try {
      // Get unsynced notes from local storage
      final localNotes = await _getCachedNotes();
      final unsyncedNotes = localNotes.where((note) => !note.isSynced).toList();

      // Upload to Supabase
      for (final note in unsyncedNotes) {
        await _supabase
            .from(SupabaseConfig.notesTable)
            .insert(note.toJson());

        // Mark as synced
        await _markNoteAsSynced(note.id);
      }
    } catch (e) {
      // Handle sync error
      throw Exception('Failed to sync notes: ${e.toString()}');
    }
  }

  Future<void> syncHighlights() async {
    try {
      // Get unsynced highlights from local storage
      final localHighlights = await _getCachedHighlights();
      final unsyncedHighlights = localHighlights.where((highlight) => !highlight.isSynced).toList();

      // Upload to Supabase
      for (final highlight in unsyncedHighlights) {
        await _supabase
            .from(SupabaseConfig.highlightsTable)
            .insert(highlight.toJson());

        // Mark as synced
        await _markHighlightAsSynced(highlight.id);
      }
    } catch (e) {
      // Handle sync error
      throw Exception('Failed to sync highlights: ${e.toString()}');
    }
  }

  Future<String> exportNotes(String format) async {
    try {
      final notes = await getNotes();
      final highlights = await getHighlights();

      if (format == 'pdf') {
        return await _exportToPdf(notes, highlights);
      } else {
        return await _exportToText(notes, highlights);
      }
    } catch (e) {
      throw Exception('Failed to export notes: ${e.toString()}');
    }
  }

  String _getCurrentUserId() {
    // Get current user ID from Supabase auth or return anonymous ID
    final session = _supabase.auth.currentSession;
    return session?.user.id ?? 'anonymous';
  }

  Future<List<Note>> _getCachedNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getStringList('cached_notes') ?? [];
      return notesJson.map((json) => Note.fromJson(jsonDecode(json))).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Highlight>> _getCachedHighlights() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final highlightsJson = prefs.getStringList('cached_highlights') ?? [];
      return highlightsJson.map((json) => Highlight.fromJson(jsonDecode(json))).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _cacheNote(Note note) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedNotes = await _getCachedNotes();
      cachedNotes.add(note);
      
      final notesJson = cachedNotes.map((note) => jsonEncode(note.toJson())).toList();
      await prefs.setStringList('cached_notes', notesJson);
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _cacheHighlight(Highlight highlight) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedHighlights = await _getCachedHighlights();
      cachedHighlights.add(highlight);
      
      final highlightsJson = cachedHighlights.map((highlight) => jsonEncode(highlight.toJson())).toList();
      await prefs.setStringList('cached_highlights', highlightsJson);
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _updateCachedNote(String noteId, String content) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedNotes = await _getCachedNotes();
      final noteIndex = cachedNotes.indexWhere((note) => note.id == noteId);
      
      if (noteIndex != -1) {
        cachedNotes[noteIndex] = cachedNotes[noteIndex].copyWith(
          content: content,
          updatedAt: DateTime.now(),
        );
        
        final notesJson = cachedNotes.map((note) => jsonEncode(note.toJson())).toList();
        await prefs.setStringList('cached_notes', notesJson);
      }
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _updateCachedHighlight(String highlightId, String color) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedHighlights = await _getCachedHighlights();
      final highlightIndex = cachedHighlights.indexWhere((highlight) => highlight.id == highlightId);
      
      if (highlightIndex != -1) {
        cachedHighlights[highlightIndex] = cachedHighlights[highlightIndex].copyWith(
          color: color,
          updatedAt: DateTime.now(),
        );
        
        final highlightsJson = cachedHighlights.map((highlight) => jsonEncode(highlight.toJson())).toList();
        await prefs.setStringList('cached_highlights', highlightsJson);
      }
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _deleteCachedNote(String noteId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedNotes = await _getCachedNotes();
      cachedNotes.removeWhere((note) => note.id == noteId);
      
      final notesJson = cachedNotes.map((note) => jsonEncode(note.toJson())).toList();
      await prefs.setStringList('cached_notes', notesJson);
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _deleteCachedHighlight(String highlightId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedHighlights = await _getCachedHighlights();
      cachedHighlights.removeWhere((highlight) => highlight.id == highlightId);
      
      final highlightsJson = cachedHighlights.map((highlight) => jsonEncode(highlight.toJson())).toList();
      await prefs.setStringList('cached_highlights', highlightsJson);
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _markNoteAsSynced(String noteId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedNotes = await _getCachedNotes();
      final noteIndex = cachedNotes.indexWhere((note) => note.id == noteId);
      
      if (noteIndex != -1) {
        cachedNotes[noteIndex] = cachedNotes[noteIndex].copyWith(isSynced: true);
        
        final notesJson = cachedNotes.map((note) => jsonEncode(note.toJson())).toList();
        await prefs.setStringList('cached_notes', notesJson);
      }
    } catch (e) {
      // Handle cache error
    }
  }

  Future<void> _markHighlightAsSynced(String highlightId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedHighlights = await _getCachedHighlights();
      final highlightIndex = cachedHighlights.indexWhere((highlight) => highlight.id == highlightId);
      
      if (highlightIndex != -1) {
        cachedHighlights[highlightIndex] = cachedHighlights[highlightIndex].copyWith(isSynced: true);
        
        final highlightsJson = cachedHighlights.map((highlight) => jsonEncode(highlight.toJson())).toList();
        await prefs.setStringList('cached_highlights', highlightsJson);
      }
    } catch (e) {
      // Handle cache error
    }
  }

  Future<String> _exportToPdf(List<Note> notes, List<Highlight> highlights) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'My Sabbath School Notes',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 20),
            
            // Notes section
            pw.Text(
              'Notes',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            
            ...notes.map((note) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (note.verseReference != null)
                    pw.Text(
                      'Verse: ${note.verseReference}',
                      style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                    ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    note.content,
                    style: pw.TextStyle(fontSize: 14),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Created: ${note.createdAt.toString().split(' ')[0]}',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                  ),
                ],
              ),
            )).toList(),
            
            pw.SizedBox(height: 20),
            
            // Highlights section
            pw.Text(
              'Highlights',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            
            ...highlights.map((highlight) => pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (highlight.verseReference != null)
                    pw.Text(
                      'Verse: ${highlight.verseReference}',
                      style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600),
                    ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    highlight.text,
                    style: pw.TextStyle(fontSize: 14),
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Color: ${highlight.color} | Created: ${highlight.createdAt.toString().split(' ')[0]}',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                  ),
                ],
              ),
            )).toList(),
          ];
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/sabbath_school_notes.pdf');
    await file.writeAsBytes(await pdf.save());

    return file.path;
  }

  Future<String> _exportToText(List<Note> notes, List<Highlight> highlights) async {
    final buffer = StringBuffer();
    
    buffer.writeln('My Sabbath School Notes');
    buffer.writeln('=' * 50);
    buffer.writeln();
    
    // Notes section
    buffer.writeln('NOTES');
    buffer.writeln('-' * 20);
    buffer.writeln();
    
    for (final note in notes) {
      if (note.verseReference != null) {
        buffer.writeln('Verse: ${note.verseReference}');
      }
      buffer.writeln(note.content);
      buffer.writeln('Created: ${note.createdAt.toString().split(' ')[0]}');
      buffer.writeln();
    }
    
    // Highlights section
    buffer.writeln('HIGHLIGHTS');
    buffer.writeln('-' * 20);
    buffer.writeln();
    
    for (final highlight in highlights) {
      if (highlight.verseReference != null) {
        buffer.writeln('Verse: ${highlight.verseReference}');
      }
      buffer.writeln(highlight.text);
      buffer.writeln('Color: ${highlight.color} | Created: ${highlight.createdAt.toString().split(' ')[0]}');
      buffer.writeln();
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/sabbath_school_notes.txt');
    await file.writeAsString(buffer.toString());

    return file.path;
  }
}
