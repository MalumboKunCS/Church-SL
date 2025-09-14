import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class NoteDialog extends StatefulWidget {
  final String? initialText;
  final Function(String noteText)? onSave;

  const NoteDialog({
    super.key,
    this.initialText,
    this.onSave,
  });

  @override
  State<NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<NoteDialog> {
  final _textController = TextEditingController();
  final _verseController = TextEditingController();
  String _selectedColor = 'yellow';
  bool _isColorPickerVisible = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _textController.text = widget.initialText!;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _verseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Note'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Note Text
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: 'Note *',
                hintText: 'Enter your note...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              maxLength: 500,
            ),
            const SizedBox(height: 16),

            // Verse Reference
            TextField(
              controller: _verseController,
              decoration: const InputDecoration(
                labelText: 'Verse Reference (Optional)',
                hintText: 'e.g., John 3:16',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Highlight Color
            Row(
              children: [
                const Text('Highlight Color: '),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isColorPickerVisible = !_isColorPickerVisible;
                    });
                  },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _getColorFromName(_selectedColor),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(_selectedColor),
              ],
            ),

            // Color Picker
            if (_isColorPickerVisible) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text('Choose a color:'),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: [
                        'yellow',
                        'green',
                        'blue',
                        'pink',
                        'orange',
                        'purple',
                      ].map((color) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColor = color;
                              _isColorPickerVisible = false;
                            });
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _getColorFromName(color),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _selectedColor == color
                                    ? Colors.black
                                    : Colors.grey,
                                width: _selectedColor == color ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _textController.text.trim().isEmpty
              ? null
              : () {
                  widget.onSave?.call(_textController.text.trim());
                  Navigator.pop(context);
                },
          child: const Text('Save'),
        ),
      ],
    );
  }

  Color _getColorFromName(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'yellow':
        return Colors.yellow;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'pink':
        return Colors.pink;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      default:
        return Colors.yellow;
    }
  }
}
