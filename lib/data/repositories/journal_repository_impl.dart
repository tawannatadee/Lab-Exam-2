import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/journal.dart';
import '../../domain/repositories/journal_repository.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../datasources/local/journal_local_datasource.dart';
import '../models/journal_model.dart';

class JournalRepositoryImpl implements JournalRepository {
  final JournalLocalDataSource localDataSource;

  JournalRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Journal>>> getAllJournals() async {
    try {
      final journals = await localDataSource.getAllJournals();
      return Right(journals.map((model) => model.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Journal>> getJournalById(String id) async {
    try {
      final journal = await localDataSource.getJournalById(id);
      return Right(journal.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Journal>> createJournal(Journal journal) async {
    try {
      debugPrint(
        'Repository: Creating journal with tags: ${journal.tags}',
      ); // Debug logging
      final journalModel = JournalModel.fromEntity(journal);
      final createdJournal = await localDataSource.createJournal(journalModel);
      debugPrint(
        'Repository: Created journal with tags: ${createdJournal.tags}',
      ); // Debug logging
      return Right(createdJournal.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Journal>> updateJournal(Journal journal) async {
    try {
      debugPrint(
        'Repository: Updating journal with tags: ${journal.tags}',
      ); // Debug logging
      final journalModel = JournalModel.fromEntity(journal);
      final updatedJournal = await localDataSource.updateJournal(journalModel);
      debugPrint(
        'Repository: Updated journal with tags: ${updatedJournal.tags}',
      ); // Debug logging
      return Right(updatedJournal.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteJournal(String id) async {
    try {
      await localDataSource.deleteJournal(id);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Journal>>> searchJournals(String query) async {
    try {
      final journals = await localDataSource.searchJournals(query);
      return Right(journals.map((model) => model.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Journal>>> getJournalsByTag(String tag) async {
    try {
      final journals = await localDataSource.getJournalsByTag(tag);
      return Right(journals.map((model) => model.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> syncJournals() async {
    try {
      // For offline-first app, sync is a no-op or could implement
      // background sync when online
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
