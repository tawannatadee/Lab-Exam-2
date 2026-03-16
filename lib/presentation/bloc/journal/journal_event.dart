import 'package:equatable/equatable.dart';
import '../../../domain/entities/journal.dart';

abstract class JournalEvent extends Equatable {
  const JournalEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllJournals extends JournalEvent {
  const LoadAllJournals();
}

class LoadJournalById extends JournalEvent {
  final String id;

  const LoadJournalById(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateJournal extends JournalEvent {
  final Journal journal;

  const CreateJournal(this.journal);

  @override
  List<Object?> get props => [journal];
}

class UpdateJournal extends JournalEvent {
  final Journal journal;

  const UpdateJournal(this.journal);

  @override
  List<Object?> get props => [journal];
}

class DeleteJournal extends JournalEvent {
  final String id;

  const DeleteJournal(this.id);

  @override
  List<Object?> get props => [id];
}

class SearchJournals extends JournalEvent {
  final String query;

  const SearchJournals(this.query);

  @override
  List<Object?> get props => [query];
}

class GetJournalsByTag extends JournalEvent {
  final String tag;

  const GetJournalsByTag(this.tag);

  @override
  List<Object?> get props => [tag];
}

class ExtractTextFromImage extends JournalEvent {
  final String imagePath;

  const ExtractTextFromImage(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}

class SummarizeText extends JournalEvent {
  final String text;

  const SummarizeText(this.text);

  @override
  List<Object?> get props => [text];
}

class GenerateTags extends JournalEvent {
  final String content;

  const GenerateTags(this.content);

  @override
  List<Object?> get props => [content];
}

class AutoAnalyzeImage extends JournalEvent {
  final String imagePath;

  const AutoAnalyzeImage(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}

class AutoAnalyzeContent extends JournalEvent {
  final String content;

  const AutoAnalyzeContent(this.content);

  @override
  List<Object?> get props => [content];
}
