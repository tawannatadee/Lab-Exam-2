import 'package:dartz/dartz.dart';
import '../entities/journal.dart';
import '../../core/error/failures.dart';

abstract class JournalRepository {
  Future<Either<Failure, List<Journal>>> getAllJournals();
  Future<Either<Failure, Journal>> getJournalById(String id);
  Future<Either<Failure, Journal>> createJournal(Journal journal);
  Future<Either<Failure, Journal>> updateJournal(Journal journal);
  Future<Either<Failure, void>> deleteJournal(String id);
  Future<Either<Failure, List<Journal>>> searchJournals(String query);
  Future<Either<Failure, List<Journal>>> getJournalsByTag(String tag);
  Future<Either<Failure, void>> syncJournals();
}
