import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';

abstract class AIRepository {
  Future<Either<Failure, String>> extractTextFromImage(String imagePath);
  Future<Either<Failure, String>> summarizeText(String text);
  Future<Either<Failure, List<String>>> generateTags(String content);
  Future<Either<Failure, String>> translateText(
    String text,
    String targetLanguage,
  );
  Future<Either<Failure, Map<String, dynamic>>> autoAnalyzeImage(
    String imagePath,
  );
  Future<Either<Failure, Map<String, dynamic>>> autoAnalyzeContent(
    String content,
  );
}
