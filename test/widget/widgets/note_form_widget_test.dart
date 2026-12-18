import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practical_work_12_part_2/widgets/note_form_widget.dart';

void main() {
  Widget createTestWidget({
    String title = '',
    String body = '',
    required void Function(String, String) onSave,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: NoteFormWidget(
            initialTitle: title,
            initialBody: body,
            onSave: onSave,
          ),
        ),
      ),
    );
  }

  group('NoteFormWidget tests', () {
    testWidgets('Save button is disabled when fields are empty',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(onSave: (_, __) {}),
      );

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('saveNoteButton')),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('Empty title displays validation error', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          body: 'Це достатньо довгий текст',
          onSave: (_, __) {},
        ),
      );

      final form = tester.state<FormState>(
        find.byType(Form),
      );

      form.validate();
      await tester.pump();

      expect(find.text('Введіть назву нотатки'), findsOneWidget);
    });

    testWidgets('Body shorter than 10 characters displays error',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          title: 'Моя нотатка',
          body: 'Коротко',
          onSave: (_, __) {},
        ),
      );

      final form = tester.state<FormState>(
        find.byType(Form),
      );

      form.validate();
      await tester.pump();

      expect(
        find.text('Текст має містити мінімум 10 символів'),
        findsOneWidget,
      );
    });

    testWidgets('Character counter updates when typing', (tester) async {
      await tester.pumpWidget(
        createTestWidget(onSave: (_, __) {}),
      );

      await tester.enterText(
        find.byKey(const Key('noteBodyField')),
        'Привіт, це тест!',
      );
      await tester.pump();

      expect(find.text('16/500'), findsOneWidget);
    });

    testWidgets('Valid data enables button and saves note', (tester) async {
      String? savedTitle;
      String? savedBody;

      await tester.pumpWidget(
        createTestWidget(
          onSave: (title, body) {
            savedTitle = title;
            savedBody = body;
          },
        ),
      );

      await tester.enterText(
        find.byKey(const Key('noteTitleField')),
        'Моя нотатка',
      );
      await tester.enterText(
        find.byKey(const Key('noteBodyField')),
        'Це текст моєї першої нотатки',
      );
      await tester.pump();

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('saveNoteButton')),
      );

      expect(button.onPressed, isNotNull);

      await tester.ensureVisible(find.byKey(const Key('saveNoteButton')));
      await tester.tap(find.byKey(const Key('saveNoteButton')));
      await tester.pump();

      expect(savedTitle, 'Моя нотатка');
      expect(savedBody, 'Це текст моєї першої нотатки');
    });
  });
}

