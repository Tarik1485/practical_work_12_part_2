import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../widgets/note_card.dart';
import '../widgets/note_form_widget.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNoteForm({Note? note}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteFormScreen(note: note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesProvider>().notes;
    final filteredNotes = notes.where((note) {
      final query = _searchQuery.toLowerCase();
      return note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої нотатки'),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${notes.length}',
                key: const Key('notesCount'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              key: const Key('notesSearchField'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Пошук нотаток...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onChanged: (value) =>
                  setState(() => _searchQuery = value),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const EmptyState()
                : filteredNotes.isEmpty
                    ? const Center(child: Text('Нічого не знайдено'))
                    : ListView.builder(
                        key: const Key('notesList'),
                        itemCount: filteredNotes.length,
                        itemBuilder: (context, index) {
                          final note = filteredNotes[index];
                          return NoteCard(
                            note: note,
                            onEdit: () => _openNoteForm(note: note),
                            onDelete: () => context
                                .read<NotesProvider>()
                                .deleteNote(note.id),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('addNoteFab'),
        onPressed: () => _openNoteForm(),
        tooltip: 'Додати нотатку',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('emptyState'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.note_alt_outlined,
              size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          const Text(
            'Поки що немає нотаток',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text('Натисніть +, щоб створити першу нотатку'),
        ],
      ),
    );
  }
}

class NoteFormScreen extends StatelessWidget {
  final Note? note;

  const NoteFormScreen({super.key, this.note});

  @override
  Widget build(BuildContext context) {
    final isEditing = note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редагувати нотатку' : 'Нова нотатка'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: NoteFormWidget(
          initialTitle: note?.title ?? '',
          initialBody: note?.body ?? '',
          saveButtonText:
              isEditing ? 'Зберегти зміни' : 'Зберегти нотатку',
          onSave: (title, body) {
            final provider = context.read<NotesProvider>();
            if (note == null) {
              provider.addNote(title, body);
            } else {
              provider.updateNote(note!.id, title, body);
            }
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
