import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/note.dart';
import '../../../../core/models/highlight.dart';
import '../../data/repositories/notes_repository.dart';

// Events
abstract class NotesEvent {}

class NotesLoadRequested extends NotesEvent {}

class NoteAddRequested extends NotesEvent {
  final String lessonId;
  final String content;
  final String? verseReference;
  final int? startOffset;
  final int? endOffset;

  NoteAddRequested({
    required this.lessonId,
    required this.content,
    this.verseReference,
    this.startOffset,
    this.endOffset,
  });
}

class NoteUpdateRequested extends NotesEvent {
  final String noteId;
  final String content;

  NoteUpdateRequested({
    required this.noteId,
    required this.content,
  });
}

class NoteDeleteRequested extends NotesEvent {
  final String noteId;

  NoteDeleteRequested({required this.noteId});
}

class HighlightAddRequested extends NotesEvent {
  final String lessonId;
  final String text;
  final int startOffset;
  final int endOffset;
  final String color;
  final String? verseReference;

  HighlightAddRequested({
    required this.lessonId,
    required this.text,
    required this.startOffset,
    required this.endOffset,
    required this.color,
    this.verseReference,
  });
}

class HighlightUpdateRequested extends NotesEvent {
  final String highlightId;
  final String color;

  HighlightUpdateRequested({
    required this.highlightId,
    required this.color,
  });
}

class HighlightDeleteRequested extends NotesEvent {
  final String highlightId;

  HighlightDeleteRequested({required this.highlightId});
}

class NotesSyncRequested extends NotesEvent {}

class NotesExportRequested extends NotesEvent {
  final String format; // 'pdf' or 'text'
  
  NotesExportRequested({required this.format});
}

// States
abstract class NotesState {}

class NotesInitial extends NotesState {}

class NotesLoading extends NotesState {}

class NotesLoaded extends NotesState {
  final List<Note> notes;
  final List<Highlight> highlights;
  final bool isSyncing;

  NotesLoaded({
    required this.notes,
    required this.highlights,
    this.isSyncing = false,
  });
}

class NotesError extends NotesState {
  final String message;

  NotesError({required this.message});
}

class NotesExporting extends NotesState {}

class NotesExported extends NotesState {
  final String filePath;

  NotesExported({required this.filePath});
}

// Bloc
class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NotesRepository _notesRepository;

  NotesBloc({NotesRepository? notesRepository})
      : _notesRepository = notesRepository ?? NotesRepository(),
        super(NotesInitial()) {
    on<NotesLoadRequested>(_onNotesLoadRequested);
    on<NoteAddRequested>(_onNoteAddRequested);
    on<NoteUpdateRequested>(_onNoteUpdateRequested);
    on<NoteDeleteRequested>(_onNoteDeleteRequested);
    on<HighlightAddRequested>(_onHighlightAddRequested);
    on<HighlightUpdateRequested>(_onHighlightUpdateRequested);
    on<HighlightDeleteRequested>(_onHighlightDeleteRequested);
    on<NotesSyncRequested>(_onNotesSyncRequested);
    on<NotesExportRequested>(_onNotesExportRequested);
  }

  Future<void> _onNotesLoadRequested(
    NotesLoadRequested event,
    Emitter<NotesState> emit,
  ) async {
    emit(NotesLoading());
    try {
      final notes = await _notesRepository.getNotes();
      final highlights = await _notesRepository.getHighlights();
      emit(NotesLoaded(notes: notes, highlights: highlights));
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onNoteAddRequested(
    NoteAddRequested event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.addNote(
        event.lessonId,
        event.content,
        verseReference: event.verseReference,
        startOffset: event.startOffset,
        endOffset: event.endOffset,
      );
      add(NotesLoadRequested());
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onNoteUpdateRequested(
    NoteUpdateRequested event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.updateNote(event.noteId, event.content);
      add(NotesLoadRequested());
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onNoteDeleteRequested(
    NoteDeleteRequested event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.deleteNote(event.noteId);
      add(NotesLoadRequested());
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onHighlightAddRequested(
    HighlightAddRequested event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.addHighlight(
        event.lessonId,
        event.text,
        event.startOffset,
        event.endOffset,
        event.color,
        verseReference: event.verseReference,
      );
      add(NotesLoadRequested());
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onHighlightUpdateRequested(
    HighlightUpdateRequested event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.updateHighlight(event.highlightId, event.color);
      add(NotesLoadRequested());
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onHighlightDeleteRequested(
    HighlightDeleteRequested event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.deleteHighlight(event.highlightId);
      add(NotesLoadRequested());
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  Future<void> _onNotesSyncRequested(
    NotesSyncRequested event,
    Emitter<NotesState> emit,
  ) async {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      emit(NotesLoaded(
        notes: currentState.notes,
        highlights: currentState.highlights,
        isSyncing: true,
      ));

      try {
        await _notesRepository.syncNotes();
        await _notesRepository.syncHighlights();
        add(NotesLoadRequested());
      } catch (e) {
        emit(NotesError(message: e.toString()));
      }
    }
  }

  Future<void> _onNotesExportRequested(
    NotesExportRequested event,
    Emitter<NotesState> emit,
  ) async {
    emit(NotesExporting());
    try {
      final filePath = await _notesRepository.exportNotes(event.format);
      emit(NotesExported(filePath: filePath));
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }
}
