import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:practical_work_12_part_2/main.dart' as app;
import 'package:practical_work_12_part_2/widgets/note_card.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Complete note flow: create, edit and delete',
    (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 1. Початковий порожній список.
      expect(find.byKey(const Key('emptyState')), findsOneWidget);

      // 2. Відкриваємо форму створення.
      await tester.tap(find.byKey(const Key('addNoteFab')));
      await tester.pumpAndSettle();

      // 3. Заповнюємо форму.
      await tester.enterText(
        find.byKey(const Key('noteTitleField')),
        'Перша нотатка',
      );
      await tester.enterText(
        find.byKey(const Key('noteBodyField')),
        'Це текст першої нотатки для integration тестування.',
      );
      await tester.pumpAndSettle();

      // 4. Зберігаємо нотатку.
      await tester.tap(find.byKey(const Key('saveNoteButton')));
      await tester.pumpAndSettle();

      expect(find.text('Перша нотатка'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      // 5. Отримуємо ID створеної нотатки.
      final cardFinder = find.byType(NoteCard);
      expect(cardFinder, findsOneWidget);

      final card = tester.widget<NoteCard>(cardFinder);
      final noteId = card.note.id;

      // 6. Відкриваємо редагування.
      await tester.tap(
        find.byKey(Key('editNote_$noteId')),
      );
      await tester.pumpAndSettle();

      // 7. Змінюємо назву та текст.
      await tester.enterText(
        find.byKey(const Key('noteTitleField')),
        'Відредагована нотатка',
      );
      await tester.enterText(
        find.byKey(const Key('noteBodyField')),
        'Оновлений текст нотатки після редагування.',
      );
      await tester.pumpAndSettle();

      // 8. Зберігаємо зміни.
      await tester.tap(find.byKey(const Key('saveNoteButton')));
      await tester.pumpAndSettle();

      expect(find.text('Відредагована нотатка'), findsOneWidget);
      expect(find.text('Перша нотатка'), findsNothing);
      expect(find.text('1'), findsOneWidget);

      // 9. Видаляємо нотатку свайпом.
      await tester.drag(
        find.byType(Dismissible),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();

      // 10. Підтверджуємо видалення.
      expect(find.text('Видалити нотатку?'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('confirmDeleteButton')),
      );
      await tester.pumpAndSettle();

      // 11. Перевіряємо порожній список.
      expect(find.byKey(const Key('emptyState')), findsOneWidget);
      expect(find.text('Відредагована нотатка'), findsNothing);
      expect(find.text('0'), findsOneWidget);
    },
  );
}
