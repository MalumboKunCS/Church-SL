import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/lesson.dart';
import '../../data/repositories/lessons_repository.dart';

// Events
abstract class LessonsEvent {}

class LessonsLoadRequested extends LessonsEvent {}

class LessonsRefreshRequested extends LessonsEvent {}

class LessonDownloadRequested extends LessonsEvent {
  final String lessonId;

  LessonDownloadRequested({required this.lessonId});
}

class LessonDeleteRequested extends LessonsEvent {
  final String lessonId;

  LessonDeleteRequested({required this.lessonId});
}

class LessonsFilterRequested extends LessonsEvent {
  final String? book;
  final String? topic;
  final DateTime? startDate;
  final DateTime? endDate;

  LessonsFilterRequested({
    this.book,
    this.topic,
    this.startDate,
    this.endDate,
  });
}

// States
abstract class LessonsState {}

class LessonsInitial extends LessonsState {}

class LessonsLoading extends LessonsState {}

class LessonsLoaded extends LessonsState {
  final List<Lesson> lessons;
  final List<Lesson> filteredLessons;
  final String? selectedBook;
  final String? selectedTopic;
  final DateTime? selectedStartDate;
  final DateTime? selectedEndDate;

  LessonsLoaded({
    required this.lessons,
    required this.filteredLessons,
    this.selectedBook,
    this.selectedTopic,
    this.selectedStartDate,
    this.selectedEndDate,
  });
}

class LessonsError extends LessonsState {
  final String message;

  LessonsError({required this.message});
}

// Bloc
class LessonsBloc extends Bloc<LessonsEvent, LessonsState> {
  final LessonsRepository _lessonsRepository;

  LessonsBloc({LessonsRepository? lessonsRepository})
      : _lessonsRepository = lessonsRepository ?? LessonsRepository(),
        super(LessonsInitial()) {
    on<LessonsLoadRequested>(_onLessonsLoadRequested);
    on<LessonsRefreshRequested>(_onLessonsRefreshRequested);
    on<LessonDownloadRequested>(_onLessonDownloadRequested);
    on<LessonDeleteRequested>(_onLessonDeleteRequested);
    on<LessonsFilterRequested>(_onLessonsFilterRequested);
  }

  Future<void> _onLessonsLoadRequested(
    LessonsLoadRequested event,
    Emitter<LessonsState> emit,
  ) async {
    emit(LessonsLoading());
    try {
      final lessons = await _lessonsRepository.getLessons();
      emit(LessonsLoaded(
        lessons: lessons,
        filteredLessons: lessons,
      ));
    } catch (e) {
      emit(LessonsError(message: e.toString()));
    }
  }

  Future<void> _onLessonsRefreshRequested(
    LessonsRefreshRequested event,
    Emitter<LessonsState> emit,
  ) async {
    try {
      final lessons = await _lessonsRepository.getLessons();
      if (state is LessonsLoaded) {
        final currentState = state as LessonsLoaded;
        emit(LessonsLoaded(
          lessons: lessons,
          filteredLessons: _applyFilters(
            lessons,
            currentState.selectedBook,
            currentState.selectedTopic,
            currentState.selectedStartDate,
            currentState.selectedEndDate,
          ),
          selectedBook: currentState.selectedBook,
          selectedTopic: currentState.selectedTopic,
          selectedStartDate: currentState.selectedStartDate,
          selectedEndDate: currentState.selectedEndDate,
        ));
      } else {
        emit(LessonsLoaded(
          lessons: lessons,
          filteredLessons: lessons,
        ));
      }
    } catch (e) {
      emit(LessonsError(message: e.toString()));
    }
  }

  Future<void> _onLessonDownloadRequested(
    LessonDownloadRequested event,
    Emitter<LessonsState> emit,
  ) async {
    try {
      await _lessonsRepository.downloadLesson(event.lessonId);
      add(LessonsRefreshRequested());
    } catch (e) {
      emit(LessonsError(message: e.toString()));
    }
  }

  Future<void> _onLessonDeleteRequested(
    LessonDeleteRequested event,
    Emitter<LessonsState> emit,
  ) async {
    try {
      await _lessonsRepository.deleteDownloadedLesson(event.lessonId);
      add(LessonsRefreshRequested());
    } catch (e) {
      emit(LessonsError(message: e.toString()));
    }
  }

  Future<void> _onLessonsFilterRequested(
    LessonsFilterRequested event,
    Emitter<LessonsState> emit,
  ) async {
    if (state is LessonsLoaded) {
      final currentState = state as LessonsLoaded;
      final filteredLessons = _applyFilters(
        currentState.lessons,
        event.book,
        event.topic,
        event.startDate,
        event.endDate,
      );

      emit(LessonsLoaded(
        lessons: currentState.lessons,
        filteredLessons: filteredLessons,
        selectedBook: event.book,
        selectedTopic: event.topic,
        selectedStartDate: event.startDate,
        selectedEndDate: event.endDate,
      ));
    }
  }

  List<Lesson> _applyFilters(
    List<Lesson> lessons,
    String? book,
    String? topic,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    return lessons.where((lesson) {
      if (book != null && lesson.book != book) return false;
      if (topic != null && lesson.topic != topic) return false;
      if (startDate != null && lesson.date.isBefore(startDate)) return false;
      if (endDate != null && lesson.date.isAfter(endDate)) return false;
      return true;
    }).toList();
  }
}
