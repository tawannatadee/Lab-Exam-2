import 'package:dartz/dartz.dart';
import '../entities/journal.dart';
import '../repositories/journal_repository.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';

class CreateJournal implements UseCase<Journal, JournalParams> {
  final JournalRepository repository;

  CreateJournal(this.repository);

  @override
  Future<Either<Failure, Journal>> call(JournalParams params) async {
    return await repository.createJournal(params.journal);
  }
}

class JournalParams {
  final Journal journal;

  JournalParams({required this.journal});
}
