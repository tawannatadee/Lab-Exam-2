import 'package:dartz/dartz.dart';
import '../entities/journal.dart';
import '../repositories/journal_repository.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';

class GetAllJournals implements UseCase<List<Journal>, NoParams> {
  final JournalRepository repository;

  GetAllJournals(this.repository);

  @override
  Future<Either<Failure, List<Journal>>> call(NoParams params) async {
    return await repository.getAllJournals();
  }
}
