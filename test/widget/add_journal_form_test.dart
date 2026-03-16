import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/presentation/pages/add_journal/add_journal_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/journal/journal_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/journal/journal_state.dart';
import 'package:flutter_application_1/presentation/bloc/journal/journal_event.dart';

class MockJournalBloc extends MockBloc<JournalEvent, JournalState>
    implements JournalBloc {}

void main() {
  group('Add Journal Form Tests', () {
    late MockJournalBloc mockJournalBloc;

    setUp(() {
      mockJournalBloc = MockJournalBloc();
      when(() => mockJournalBloc.state).thenReturn(const JournalInitial());
      when(
        () => mockJournalBloc.stream,
      ).thenAnswer((_) => Stream.value(const JournalInitial()));
    });

    tearDown(() {
      mockJournalBloc.close();
    });

    testWidgets('AddJournalPage displays form fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      expect(
        find.byType(TextFormField),
        findsNWidgets(4),
      ); // title, content, summary, tags
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Content'), findsOneWidget);
      expect(find.text('Summary (Optional)'), findsOneWidget);
      expect(find.text('Tags (Optional)'), findsOneWidget);
      expect(find.text('Save Journal'), findsOneWidget);
    });

    testWidgets('Form validation works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      // Try to save without filling required fields
      await tester.tap(find.text('Save Journal'));
      await tester.pump();

      // Should show validation errors
      expect(find.text('Please enter a title'), findsOneWidget);
      expect(find.text('Please enter content'), findsOneWidget);
    });

    testWidgets('Title field validates minimum length', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      // Enter title that's too short
      await tester.enterText(find.byKey(const Key('title_field')), 'ab');
      await tester.tap(find.text('Save Journal'));
      await tester.pump();

      expect(find.text('Title must be at least 3 characters'), findsOneWidget);
    });

    testWidgets('Content field validates maximum length', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      // Enter content that's too long
      final longContent = 'a' * 5001;
      await tester.enterText(
        find.byKey(const Key('content_field')),
        longContent,
      );
      await tester.tap(find.text('Save Journal'));
      await tester.pump();

      expect(
        find.text('Content must not exceed 5000 characters'),
        findsOneWidget,
      );
    });

    testWidgets('Valid form submission triggers CreateJournal event', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      // Fill in valid form data
      await tester.enterText(
        find.byKey(const Key('title_field')),
        'Test Journal',
      );
      await tester.enterText(
        find.byKey(const Key('content_field')),
        'Test content',
      );
      await tester.enterText(
        find.byKey(const Key('summary_field')),
        'Test summary',
      );
      await tester.enterText(
        find.byKey(const Key('tags_field')),
        'test, journal',
      );

      // Save the form
      await tester.tap(find.text('Save Journal'));
      await tester.pump();

      // Verify CreateJournal event was called
      verify(() => mockJournalBloc.add(any<CreateJournal>())).called(1);
    });

    testWidgets('Image picker button is present', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      expect(find.text('Choose Image'), findsOneWidget);
    });

    testWidgets('AI buttons are present', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<JournalBloc>.value(
            value: mockJournalBloc,
            child: const AddJournalPage(),
          ),
        ),
      );

      expect(find.text('Summarize with AI'), findsOneWidget);
      expect(find.text('Generate Tags'), findsOneWidget);
    });
  });
}
