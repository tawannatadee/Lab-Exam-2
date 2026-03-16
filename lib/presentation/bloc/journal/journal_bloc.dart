import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/journal_repository.dart';
import '../../../domain/repositories/ai_repository.dart';
import 'journal_event.dart';
import 'journal_state.dart';
import 'package:flutter/foundation.dart';

class JournalBloc extends Bloc<JournalEvent, JournalState> {
  final JournalRepository journalRepository;
  final AIRepository aiRepository;

  JournalBloc({required this.journalRepository, required this.aiRepository})
    : super(const JournalInitial()) {
    on<LoadAllJournals>(_onLoadAllJournals);
    on<LoadJournalById>(_onLoadJournalById);
    on<CreateJournal>(_onCreateJournal);
    on<UpdateJournal>(_onUpdateJournal);
    on<DeleteJournal>(_onDeleteJournal);
    on<SearchJournals>(_onSearchJournals);
    on<GetJournalsByTag>(_onGetJournalsByTag);
    on<ExtractTextFromImage>(_onExtractTextFromImage);
    on<SummarizeText>(_onSummarizeText);
    on<GenerateTags>(_onGenerateTags);
    on<AutoAnalyzeImage>(_onAutoAnalyzeImage);
    on<AutoAnalyzeContent>(_onAutoAnalyzeContent);
  }

  Future<void> _onLoadAllJournals(
    LoadAllJournals event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.getAllJournals();

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (journals) => emit(JournalsLoaded(journals)),
    );
  }

  Future<void> _onLoadJournalById(
    LoadJournalById event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.getJournalById(event.id);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (journal) => emit(JournalLoaded(journal)),
    );
  }

  Future<void> _onCreateJournal(
    CreateJournal event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.createJournal(event.journal);

    result.fold((failure) => emit(JournalError(failure.message)), (journal) {
      debugPrint('Journal created with tags: ${journal.tags}'); // Debug logging
      emit(JournalCreated(journal));
    });
  }

  Future<void> _onUpdateJournal(
    UpdateJournal event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.updateJournal(event.journal);

    result.fold((failure) => emit(JournalError(failure.message)), (journal) {
      debugPrint('Journal updated with tags: ${journal.tags}'); // Debug logging
      emit(JournalUpdated(journal));
    });
  }

  Future<void> _onDeleteJournal(
    DeleteJournal event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.deleteJournal(event.id);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (_) => emit(const JournalDeleted()),
    );
  }

  Future<void> _onSearchJournals(
    SearchJournals event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.searchJournals(event.query);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (journals) => emit(JournalsSearched(journals)),
    );
  }

  Future<void> _onGetJournalsByTag(
    GetJournalsByTag event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await journalRepository.getJournalsByTag(event.tag);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (journals) => emit(JournalsSearched(journals)),
    );
  }

  Future<void> _onExtractTextFromImage(
    ExtractTextFromImage event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await aiRepository.extractTextFromImage(event.imagePath);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (extractedText) => emit(TextExtracted(extractedText)),
    );
  }

  Future<void> _onSummarizeText(
    SummarizeText event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await aiRepository.summarizeText(event.text);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (summary) => emit(TextSummarized(summary)),
    );
  }

  Future<void> _onGenerateTags(
    GenerateTags event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await aiRepository.generateTags(event.content);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (tags) => emit(TagsGenerated(tags)),
    );
  }

  Future<void> _onAutoAnalyzeImage(
    AutoAnalyzeImage event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await aiRepository.autoAnalyzeImage(event.imagePath);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (analysis) => emit(
        ImageAutoAnalyzed(
          extractedText: analysis['extractedText'] ?? '',
          summary: analysis['summary'] ?? '',
          tags: List<String>.from(analysis['tags'] ?? []),
          category: analysis['category'] ?? 'other',
          suggestedTitle: analysis['title'] ?? '',
        ),
      ),
    );
  }

  Future<void> _onAutoAnalyzeContent(
    AutoAnalyzeContent event,
    Emitter<JournalState> emit,
  ) async {
    emit(const JournalLoading());
    final result = await aiRepository.autoAnalyzeContent(event.content);

    result.fold(
      (failure) => emit(JournalError(failure.message)),
      (analysis) => emit(
        ContentAutoAnalyzed(
          summary: analysis['summary'] ?? '',
          tags: List<String>.from(analysis['tags'] ?? []),
          category: analysis['category'] ?? 'other',
          suggestedTitle: analysis['title'] ?? '',
        ),
      ),
    );
  }
}
