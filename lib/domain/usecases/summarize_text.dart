import 'package:dartz/dartz.dart';
import '../repositories/ai_repository.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';

class SummarizeText implements UseCase<String, TextParams> {
  final AIRepository repository;

  SummarizeText(this.repository);

  @override
  Future<Either<Failure, String>> call(TextParams params) async {
    return await repository.summarizeText(params.text);
  }
}

class TextParams {
  final String text;

  TextParams({required this.text});
}
