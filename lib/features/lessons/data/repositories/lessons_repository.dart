import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../../../core/models/lesson.dart';
import '../../../../core/config/supabase_config.dart';

class LessonsRepository {
  final SupabaseClient _supabase = Supabase.instance.client;
  final SharedPreferences _prefs = SharedPreferences.getInstance() as SharedPreferences;

  Future<List<Lesson>> getLessons() async {
    try {
      // First try to get from Supabase
      final response = await _supabase
          .from(SupabaseConfig.lessonsTable)
          .select()
          .order('date', ascending: false);

      final lessons = (response as List)
          .map((json) => Lesson.fromJson(json))
          .toList();

      // Cache lessons locally
      await _cacheLessons(lessons);

      return lessons;
    } catch (e) {
      // If Supabase fails, try to get from cache
      return await _getCachedLessons();
    }
  }

  Future<Lesson?> getLessonById(String lessonId) async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.lessonsTable)
          .select()
          .eq('id', lessonId)
          .single();

      return Lesson.fromJson(response);
    } catch (e) {
      // Try to get from cache
      final cachedLessons = await _getCachedLessons();
      try {
        return cachedLessons.firstWhere((lesson) => lesson.id == lessonId);
      } catch (e) {
        return null;
      }
    }
  }

  Future<void> downloadLesson(String lessonId) async {
    try {
      final lesson = await getLessonById(lessonId);
      if (lesson == null) throw Exception('Lesson not found');

      // Mark as downloaded in local storage
      final downloadedLessons = await _getDownloadedLessonIds();
      if (!downloadedLessons.contains(lessonId)) {
        downloadedLessons.add(lessonId);
        await _prefs.setStringList('downloaded_lessons', downloadedLessons);
      }

      // Store lesson content locally for offline access
      await _storeLessonOffline(lesson);
    } catch (e) {
      throw Exception('Failed to download lesson: ${e.toString()}');
    }
  }

  Future<void> deleteDownloadedLesson(String lessonId) async {
    try {
      // Remove from downloaded list
      final downloadedLessons = await _getDownloadedLessonIds();
      downloadedLessons.remove(lessonId);
      await _prefs.setStringList('downloaded_lessons', downloadedLessons);

      // Remove from local storage
      await _prefs.remove('lesson_$lessonId');
    } catch (e) {
      throw Exception('Failed to delete lesson: ${e.toString()}');
    }
  }

  Future<List<Lesson>> getDownloadedLessons() async {
    try {
      final downloadedIds = await _getDownloadedLessonIds();
      final lessons = <Lesson>[];

      for (final id in downloadedIds) {
        final lessonData = _prefs.getString('lesson_$id');
        if (lessonData != null) {
          final lessonJson = jsonDecode(lessonData);
          lessons.add(Lesson.fromJson(lessonJson));
        }
      }

      return lessons;
    } catch (e) {
      return [];
    }
  }

  Future<bool> isLessonDownloaded(String lessonId) async {
    final downloadedLessons = await _getDownloadedLessonIds();
    return downloadedLessons.contains(lessonId);
  }

  Future<List<String>> getBooks() async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.lessonsTable)
          .select('book')
          .not('book', 'is', null);

      final books = (response as List)
          .map((json) => json['book'] as String)
          .toSet()
          .toList();

      books.sort();
      return books;
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> getTopics() async {
    try {
      final response = await _supabase
          .from(SupabaseConfig.lessonsTable)
          .select('topic')
          .not('topic', 'is', null);

      final topics = (response as List)
          .map((json) => json['topic'] as String)
          .toSet()
          .toList();

      topics.sort();
      return topics;
    } catch (e) {
      return [];
    }
  }

  Future<void> _cacheLessons(List<Lesson> lessons) async {
    try {
      final lessonsJson = lessons.map((lesson) => lesson.toJson()).toList();
      await _prefs.setString('cached_lessons', jsonEncode(lessonsJson));
    } catch (e) {
      // Ignore caching errors
    }
  }

  Future<List<Lesson>> _getCachedLessons() async {
    try {
      final cachedData = _prefs.getString('cached_lessons');
      if (cachedData != null) {
        final lessonsJson = jsonDecode(cachedData) as List;
        return lessonsJson.map((json) => Lesson.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<String>> _getDownloadedLessonIds() async {
    try {
      return _prefs.getStringList('downloaded_lessons') ?? [];
    } catch (e) {
      return [];
    }
  }

  Future<void> _storeLessonOffline(Lesson lesson) async {
    try {
      await _prefs.setString('lesson_${lesson.id}', jsonEncode(lesson.toJson()));
    } catch (e) {
      // Ignore storage errors
    }
  }
}
