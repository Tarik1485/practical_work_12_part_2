import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:practical_work_12_part_2/models/note.dart';
import 'package:practical_work_12_part_2/providers/notes_provider.dart';
import 'package:practical_work_12_part_2/screens/note_list_screen.dart';

Widget createTestApp(NotesProvider provider) {
  return ChangeNotifierProvider<NotesProvider>.value(
    value: provider,
    child: const MaterialApp(
      home: NoteListScreen(),
    ),
  );
}

void main() {
  group('NoteListScreen tests', () {
    testWidgets('Displays empty state when there are no notes',
        (tester) async {
      final provider = NotesProvider();

      await tester.pumpWidget(createTestApp(provider));

      expect(find.byKey(const Key('emptyState')), findsOneWidget);
      expect(find.text('Поки що немає нотаток'), findsOneWidget);
      expect(find.byKey(const Key('notesList')), findsNothing);
    });

    testWidgets('Displays add button and note counter', (tester) async {
      final provider = NotesProvider();

      await tester.pumpWidget(createTestApp(provider));

      expect(find.byKey(const Key('addNoteFab')), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byKey(const Key('notesCount')), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('Displays notes added through Provider', (tester) async {
      final provider = NotesProvider();
      provider.addNote(
        'Перша нотатка',
        'Текст першої нотатки для перевірки списку.',
      );
      provider.addNote(
        'Друга нотатка',
        'Текст другої нотатки для перевірки списку.',
      );

      await tester.pumpWidget(createTestApp(provider));

      expect(find.byKey(const Key('notesList')), findsOneWidget);
      expect(find.text('Перша нотатка'), findsOneWidget);
      expect(find.text('Друга нотатка'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(2));
    });

    testWidgets('Search filters notes by title', (tester) async {
      final provider = NotesProvider();
      provider.addNote(
        'Навчання Flutter',
        'Вивчення мобільної розробки.',
      );
      provider.addNote(
        'Покупки',
        'Купити продукти в магазині.',
      );

      await tester.pumpWidget(createTestApp(provider));

      await tester.enterText(
        find.byKey(const Key('notesSearchField')),
        'Flutter',
      );
      await tester.pumpAndSettle();

      expect(find.text('Навчання Flutter'), findsOneWidget);
      expect(find.text('Покупки'), findsNothing);
    });

    testWidgets('Add button opens new note form', (tester) async {
      final provider = NotesProvider();

      await tester.pumpWidget(createTestApp(provider));

      await tester.tap(find.byKey(const Key('addNoteFab')));
      await tester.pumpAndSettle();

      expect(find.text('Нова нотатка'), findsOneWidget);
      expect(find.byKey(const Key('noteTitleField')), findsOneWidget);
      expect(find.byKey(const Key('noteBodyField')), findsOneWidget);
    });
  });
}
