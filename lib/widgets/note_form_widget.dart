import 'package:flutter/material.dart';

class NoteFormWidget extends StatefulWidget {
  final String initialTitle;
  final String initialBody;
  final String saveButtonText;
  final void Function(String title, String body) onSave;

  const NoteFormWidget({
    super.key,
    this.initialTitle = '',
    this.initialBody = '',
    this.saveButtonText = 'Зберегти нотатку',
    required this.onSave,
  });

  @override
  State<NoteFormWidget> createState() => _NoteFormWidgetState();
}

class _NoteFormWidgetState extends State<NoteFormWidget> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(
    debugLabel: 'noteForm',
  );

  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  bool get _isValid =>
      _titleController.text.trim().isNotEmpty &&
      _bodyController.text.trim().length >= 10;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _bodyController = TextEditingController(text: widget.initialBody);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('noteTitleField'),
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Назва нотатки',
              hintText: 'Введіть назву',
              prefixIcon: Icon(Icons.title),
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.next,
            validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Введіть назву нотатки'
                    : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('noteBodyField'),
            controller: _bodyController,
            minLines: 4,
            maxLines: 6,
            maxLength: 500,
            buildCounter: (
              context, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => null,
            decoration: const InputDecoration(
              labelText: 'Текст нотатки',
              hintText: 'Напишіть щонайменше 10 символів...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.trim().length < 10
                    ? 'Текст має містити мінімум 10 символів'
                    : null,
            onChanged: (_) => setState(() {}),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_bodyController.text.length}/500',
              key: const Key('bodyCharacterCounter'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('saveNoteButton'),
            onPressed: _isValid
                ? () {
                    if (_formKey.currentState!.validate()) {
                      widget.onSave(
                        _titleController.text.trim(),
                        _bodyController.text.trim(),
                      );
                    }
                  }
                : null,
            icon: const Icon(Icons.save),
            label: Text(widget.saveButtonText),
          ),
        ],
      ),
    );
  }
}
