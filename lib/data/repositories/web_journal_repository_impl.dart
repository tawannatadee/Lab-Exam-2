import 'package:dartz/dartz.dart';
import '../../domain/entities/journal.dart';
import '../../domain/repositories/journal_repository.dart';
import '../../core/error/failures.dart';

class WebJournalRepositoryImpl implements JournalRepository {
  final List<Journal> _mockJournals = [];

  @override
  Future<Either<Failure, List<Journal>>> getAllJournals() async {
    try {
      // Return mock data for web
      return Right(_mockJournals);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get journals: $e'));
    }
  }

  @override
  Future<Either<Failure, Journal>> getJournalById(String id) async {
    try {
      final journal = _mockJournals.firstWhere((j) => j.id == id);
      return Right(journal);
    } catch (e) {
      return Left(DatabaseFailure('Journal not found: $e'));
    }
  }

  @override
  Future<Either<Failure, Journal>> createJournal(Journal journal) async {
    try {
      _mockJournals.add(journal);
      return Right(journal);
    } catch (e) {
      return Left(DatabaseFailure('Failed to create journal: $e'));
    }
  }

  @override
  Future<Either<Failure, Journal>> updateJournal(Journal journal) async {
    try {
      final index = _mockJournals.indexWhere((j) => j.id == journal.id);
      if (index != -1) {
        _mockJournals[index] = journal;
        return Right(journal);
      }
      return Left(DatabaseFailure('Journal not found'));
    } catch (e) {
      return Left(DatabaseFailure('Failed to update journal: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteJournal(String id) async {
    try {
      _mockJournals.removeWhere((j) => j.id == id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete journal: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Journal>>> searchJournals(String query) async {
    try {
      final filteredJournals = _mockJournals
          .where(
            (journal) =>
                journal.title.toLowerCase().contains(query.toLowerCase()) ||
                journal.content.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      return Right(filteredJournals);
    } catch (e) {
      return Left(DatabaseFailure('Failed to search journals: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Journal>>> getJournalsByTag(String tag) async {
    try {
      final filteredJournals = _mockJournals
          .where((journal) => journal.tags.contains(tag))
          .toList();
      return Right(filteredJournals);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get journals by tag: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> syncJournals() async {
    // For web, sync is a no-op
    return const Right(null);
  }
}
