import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practical_work_12_part_2/models/note.dart';
import 'package:practical_work_12_part_2/widgets/note_card.dart';

void main() {
  final testNote = Note(
    id: 'test-1',
    title: 'Тестова нотатка',
    body: 'Це довгий текст нотатки, який повинен бути скорочений до п’ятдесяти символів для попереднього перегляду.',
    createdAt: DateTime(2026, 12, 18),
    updatedAt: DateTime(2026, 12, 18),
  );

  Widget createTestWidget({
    VoidCallback? onEdit,
    VoidCallback? onDelete,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: NoteCard(
          note: testNote,
          onEdit: onEdit ?? () {},
          onDelete: onDelete ?? () {},
        ),
      ),
    );
  }

  group('NoteCard tests', () {
    testWidgets('Displays note title', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Тестова нотатка'), findsOneWidget);
      expect(find.byKey(const Key('noteTitle_test-1')), findsOneWidget);
    });

    testWidgets('Displays preview limited to 50 characters',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      final expectedPreview =
          '${testNote.body.substring(0, 50)}...';

      expect(find.text(expectedPreview), findsOneWidget);
    });

    testWidgets('Displays formatted update date', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('18.12.2026'), findsOneWidget);
    });

    testWidgets('Long press opens edit and delete options',
        (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.longPress(
        find.byKey(const Key('noteCard_test-1')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Редагувати'), findsOneWidget);
      expect(find.text('Видалити'), findsOneWidget);
    });

    testWidgets('Selecting edit option calls onEdit', (tester) async {
      var editCalled = false;

      await tester.pumpWidget(
        createTestWidget(
          onEdit: () => editCalled = true,
        ),
      );

      await tester.longPress(
        find.byKey(const Key('noteCard_test-1')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Редагувати'));
      await tester.pumpAndSettle();

      expect(editCalled, isTrue);
    });

    testWidgets('Swipe right requires confirmation before deletion',
        (tester) async {
      var deleteCalled = false;

      await tester.pumpWidget(
        createTestWidget(
          onDelete: () => deleteCalled = true,
        ),
      );

      await tester.drag(
        find.byType(Dismissible),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Видалити нотатку?'), findsOneWidget);
      expect(deleteCalled, isFalse);

      await tester.tap(
        find.byKey(const Key('confirmDeleteButton')),
      );
      await tester.pumpAndSettle();

      expect(deleteCalled, isTrue);
    });
  });
}
