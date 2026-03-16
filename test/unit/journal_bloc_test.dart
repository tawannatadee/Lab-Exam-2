import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_application_1/presentation/bloc/journal/journal_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/journal/journal_event.dart';
import 'package:flutter_application_1/presentation/bloc/journal/journal_state.dart';
import 'package:flutter_application_1/domain/entities/journal.dart';
import 'package:flutter_application_1/domain/repositories/journal_repository.dart';
import 'package:flutter_application_1/domain/repositories/ai_repository.dart';
import 'package:flutter_application_1/core/error/failures.dart';

class MockJournalRepository extends Mock implements JournalRepository {}

class MockAIRepository extends Mock implements AIRepository {}

void main() {
  group('JournalBloc Tests', () {
    late JournalBloc journalBloc;
    late MockJournalRepository mockJournalRepository;
    late MockAIRepository mockAIRepository;

    setUp(() {
      mockJournalRepository = MockJournalRepository();
      mockAIRepository = MockAIRepository();
      journalBloc = JournalBloc(
        journalRepository: mockJournalRepository,
        aiRepository: mockAIRepository,
      );
    });

    tearDown(() {
      journalBloc.close();
    });

    test('initial state is JournalInitial', () {
      expect(journalBloc.state, equals(const JournalInitial()));
    });

    group('LoadAllJournals', () {
      final journals = [
        Journal(
          id: '1',
          title: 'Test Journal 1',
          content: 'Test content 1',
          summary: 'Test summary 1',
          imagePath: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        Journal(
          id: '2',
          title: 'Test Journal 2',
          content: 'Test content 2',
          summary: 'Test summary 2',
          imagePath: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, JournalsLoaded] when LoadAllJournals succeeds',
        build: () {
          when(
            () => mockJournalRepository.getAllJournals(),
          ).thenAnswer((_) async => Right(journals));
          return journalBloc;
        },
        act: (bloc) => bloc.add(const LoadAllJournals()),
        expect: () => [const JournalLoading(), JournalsLoaded(journals)],
      );

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, JournalError] when LoadAllJournals fails',
        build: () {
          when(() => mockJournalRepository.getAllJournals()).thenAnswer(
            (_) async => const Left(DatabaseFailure('Failed to load journals')),
          );
          return journalBloc;
        },
        act: (bloc) => bloc.add(const LoadAllJournals()),
        expect: () => [
          const JournalLoading(),
          const JournalError('Failed to load journals'),
        ],
      );
    });

    group('CreateJournal', () {
      final journal = Journal(
        id: '1',
        title: 'New Journal',
        content: 'New content',
        summary: 'New summary',
        imagePath: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, JournalCreated] when CreateJournal succeeds',
        build: () {
          when(
            () => mockJournalRepository.createJournal(any()),
          ).thenAnswer((_) async => Right(journal));
          return journalBloc;
        },
        act: (bloc) => bloc.add(CreateJournal(journal)),
        expect: () => [const JournalLoading(), JournalCreated(journal)],
      );

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, JournalError] when CreateJournal fails',
        build: () {
          when(() => mockJournalRepository.createJournal(any())).thenAnswer(
            (_) async =>
                const Left(DatabaseFailure('Failed to create journal')),
          );
          return journalBloc;
        },
        act: (bloc) => bloc.add(CreateJournal(journal)),
        expect: () => [
          const JournalLoading(),
          const JournalError('Failed to create journal'),
        ],
      );
    });

    group('ExtractTextFromImage', () {
      const imagePath = '/path/to/image.jpg';
      const extractedText = 'Extracted text from image';

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, TextExtracted] when ExtractTextFromImage succeeds',
        build: () {
          when(
            () => mockAIRepository.extractTextFromImage(any()),
          ).thenAnswer((_) async => const Right(extractedText));
          return journalBloc;
        },
        act: (bloc) => bloc.add(const ExtractTextFromImage(imagePath)),
        expect: () => [
          const JournalLoading(),
          const TextExtracted(extractedText),
        ],
      );

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, JournalError] when ExtractTextFromImage fails',
        build: () {
          when(() => mockAIRepository.extractTextFromImage(any())).thenAnswer(
            (_) async => const Left(MLKitFailure('Failed to extract text')),
          );
          return journalBloc;
        },
        act: (bloc) => bloc.add(const ExtractTextFromImage(imagePath)),
        expect: () => [
          const JournalLoading(),
          const JournalError('Failed to extract text'),
        ],
      );
    });

    group('SummarizeText', () {
      const text = 'Long text to summarize';
      const summary = 'Text summary';

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, TextSummarized] when SummarizeText succeeds',
        build: () {
          when(
            () => mockAIRepository.summarizeText(any()),
          ).thenAnswer((_) async => const Right(summary));
          return journalBloc;
        },
        act: (bloc) => bloc.add(const SummarizeText(text)),
        expect: () => [const JournalLoading(), const TextSummarized(summary)],
      );

      blocTest<JournalBloc, JournalState>(
        'emits [JournalLoading, JournalError] when SummarizeText fails',
        build: () {
          when(() => mockAIRepository.summarizeText(any())).thenAnswer(
            (_) async => const Left(ServerFailure('Failed to summarize text')),
          );
          return journalBloc;
        },
        act: (bloc) => bloc.add(const SummarizeText(text)),
        expect: () => [
          const JournalLoading(),
          const JournalError('Failed to summarize text'),
        ],
      );
    });
  });
}
