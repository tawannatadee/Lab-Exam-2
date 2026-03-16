import 'package:equatable/equatable.dart';
import '../../../domain/entities/journal.dart';

abstract class JournalState extends Equatable {
  const JournalState();

  @override
  List<Object?> get props => [];
}

class JournalInitial extends JournalState {
  const JournalInitial();
}

class JournalLoading extends JournalState {
  const JournalLoading();
}

class JournalsLoaded extends JournalState {
  final List<Journal> journals;

  const JournalsLoaded(this.journals);

  @override
  List<Object?> get props => [journals];
}

class JournalLoaded extends JournalState {
  final Journal journal;

  const JournalLoaded(this.journal);

  @override
  List<Object?> get props => [journal];
}

class JournalCreated extends JournalState {
  final Journal journal;

  const JournalCreated(this.journal);

  @override
  List<Object?> get props => [journal];
}

class JournalUpdated extends JournalState {
  final Journal journal;

  const JournalUpdated(this.journal);

  @override
  List<Object?> get props => [journal];
}

class JournalDeleted extends JournalState {
  const JournalDeleted();
}

class JournalsSearched extends JournalState {
  final List<Journal> journals;

  const JournalsSearched(this.journals);

  @override
  List<Object?> get props => [journals];
}

class TextExtracted extends JournalState {
  final String extractedText;

  const TextExtracted(this.extractedText);

  @override
  List<Object?> get props => [extractedText];
}

class TextSummarized extends JournalState {
  final String summary;

  const TextSummarized(this.summary);

  @override
  List<Object?> get props => [summary];
}

class TagsGenerated extends JournalState {
  final List<String> tags;

  const TagsGenerated(this.tags);

  @override
  List<Object?> get props => [tags];
}

class ImageAutoAnalyzed extends JournalState {
  final String extractedText;
  final String summary;
  final List<String> tags;
  final String category;
  final String suggestedTitle;

  const ImageAutoAnalyzed({
    required this.extractedText,
    required this.summary,
    required this.tags,
    required this.category,
    required this.suggestedTitle,
  });

  @override
  List<Object?> get props => [
    extractedText,
    summary,
    tags,
    category,
    suggestedTitle,
  ];
}

class ContentAutoAnalyzed extends JournalState {
  final String summary;
  final List<String> tags;
  final String category;
  final String suggestedTitle;

  const ContentAutoAnalyzed({
    required this.summary,
    required this.tags,
    required this.category,
    required this.suggestedTitle,
  });

  @override
  List<Object?> get props => [summary, tags, category, suggestedTitle];
}

class JournalError extends JournalState {
  final String message;

  const JournalError(this.message);

  @override
  List<Object?> get props => [message];
}
