import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../bloc/lessons_bloc.dart';
import '../../../notes/presentation/bloc/notes_bloc.dart';
import '../../../../core/models/lesson.dart';
import '../../../../core/models/highlight.dart';
import '../../../../core/models/note.dart';
import 'widgets/highlightable_text.dart';
import 'widgets/note_dialog.dart';

class LessonDetailPage extends StatefulWidget {
  final String lessonId;

  const LessonDetailPage({super.key, required this.lessonId});

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  Lesson? _lesson;
  final List<Highlight> _highlights = [];
  final List<Note> _notes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    try {
      // Load lesson from repository
      final lessonsBloc = context.read<LessonsBloc>();
      final state = lessonsBloc.state;
      
      if (state is LessonsLoaded) {
        final lesson = state.lessons.firstWhere(
          (l) => l.id == widget.lessonId,
          orElse: () => throw Exception('Lesson not found'),
        );
        
        setState(() {
          _lesson = lesson;
          _isLoading = false;
        });
        
        // Load highlights and notes for this lesson
        _loadHighlightsAndNotes();
      } else {
        setState(() {
          _error = 'Lessons not loaded';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadHighlightsAndNotes() async {
    // This would load highlights and notes from the notes bloc
    // For now, we'll use empty lists
    setState(() {
      _highlights.clear();
      _notes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Loading...'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Error loading lesson',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _loadLesson();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_lesson == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Lesson Not Found'),
        ),
        body: const Center(
          child: Text('Lesson not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _lesson!.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareLesson,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _downloadLesson,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'font_size',
                child: ListTile(
                  leading: Icon(Icons.text_fields),
                  title: Text('Font Size'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'export_notes',
                child: ListTile(
                  leading: Icon(Icons.file_download),
                  title: Text('Export Notes'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lesson Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _lesson!.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    if (_lesson!.author.isNotEmpty)
                      Text(
                        'By ${_lesson!.author}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(_lesson!.date),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    if (_lesson!.book != null || _lesson!.topic != null) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (_lesson!.book != null)
                            Chip(
                              label: Text(_lesson!.book!),
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            ),
                          if (_lesson!.topic != null)
                            Chip(
                              label: Text(_lesson!.topic!),
                              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                            ),
                        ],
                      ),
                    ],
                    if (_lesson!.scriptureReferences.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Scripture References:',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _lesson!.scriptureReferences.join(', '),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lesson Content
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: HighlightableText(
                  text: _lesson!.content,
                  highlights: _highlights,
                  onTextSelected: _onTextSelected,
                  onHighlightTapped: _onHighlightTapped,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNotesDialog,
        child: const Icon(Icons.note_add),
        tooltip: 'Add Note',
      ),
    );
  }

  void _onTextSelected(String selectedText, int startOffset, int endOffset) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selected Text'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              selectedText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            const Text('What would you like to do?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              _addHighlight(selectedText, startOffset, endOffset);
            },
            child: const Text('Highlight'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addNote(selectedText, startOffset, endOffset);
            },
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _onHighlightTapped(Highlight highlight) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Highlight'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              highlight.text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Color: ${highlight.color}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (highlight.verseReference != null) ...[
              const SizedBox(height: 8),
              Text(
                'Verse: ${highlight.verseReference}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeHighlight(highlight);
            },
            child: const Text('Remove'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _addHighlight(String text, int startOffset, int endOffset) {
    // This would add a highlight through the notes bloc
    // For now, we'll just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Highlight added'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _addNote(String text, int startOffset, int endOffset) {
    showDialog(
      context: context,
      builder: (context) => NoteDialog(
        initialText: text,
        onSave: (noteText) {
          // This would save the note through the notes bloc
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Note added'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _removeHighlight(Highlight highlight) {
    // This would remove the highlight through the notes bloc
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Highlight removed'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showNotesDialog() {
    showDialog(
      context: context,
      builder: (context) => NoteDialog(
        onSave: (noteText) {
          // This would save the note through the notes bloc
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Note added'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _shareLesson() {
    Share.share(
      '${_lesson!.title}\n\n${_lesson!.content}',
      subject: _lesson!.title,
    );
  }

  void _downloadLesson() {
    context.read<LessonsBloc>().add(
      LessonDownloadRequested(lessonId: _lesson!.id),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lesson downloaded'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'font_size':
        _showFontSizeDialog();
        break;
      case 'export_notes':
        _exportNotes();
        break;
    }
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Font Size'),
        content: const Text('Font size adjustment coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _exportNotes() {
    // This would export notes as PDF
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export notes feature coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
