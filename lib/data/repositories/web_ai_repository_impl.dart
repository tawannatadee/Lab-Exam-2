import 'package:dartz/dartz.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../core/error/failures.dart';

class WebAIRepositoryImpl implements AIRepository {
  @override
  Future<Either<Failure, String>> extractTextFromImage(String imagePath) async {
    // For web, return mock text extraction
    try {
      await Future.delayed(const Duration(seconds: 1));
      return const Right('Mock extracted text from image');
    } catch (e) {
      return Left(MLKitFailure('Text extraction not available on web: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> summarizeText(String text) async {
    // For web, return mock summary
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (text.length > 50) {
        return Right('${text.substring(0, 47)}...');
      }
      return Right(text);
    } catch (e) {
      return Left(ServerFailure('Text summarization not available on web: $e'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> generateTags(String content) async {
    // For web, return mock tags
    try {
      await Future.delayed(const Duration(seconds: 1));
      final words = content.toLowerCase().split(' ');
      final tags = words
          .where((word) => word.length > 3)
          .take(5)
          .map((word) => word.replaceAll(RegExp(r'[^\w]'), ''))
          .where((tag) => tag.isNotEmpty)
          .toList();

      if (tags.isEmpty) {
        return const Right(['flutter', 'journal', 'app']);
      }

      return Right(tags);
    } catch (e) {
      return Left(ServerFailure('Tag generation not available on web: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> translateText(
    String text,
    String targetLanguage,
  ) async {
    // For web, return mock translation
    try {
      await Future.delayed(const Duration(seconds: 1));
      return Right('[Mock Translation to $targetLanguage] $text');
    } catch (e) {
      return Left(ServerFailure('Translation not available on web: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> autoAnalyzeImage(
    String imagePath,
  ) async {
    // For web, return mock analysis
    try {
      await Future.delayed(const Duration(seconds: 2));
      return const Right({
        'extractedText': 'Mock extracted text from image for web',
        'summary': 'This is a mock summary for web platform',
        'tags': ['web', 'mock', 'journal', 'ai'],
        'category': 'other',
        'title': 'Mock Web Analysis',
      });
    } catch (e) {
      return Left(ServerFailure('Auto analysis not available on web: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> autoAnalyzeContent(
    String content,
  ) async {
    // For web, return mock analysis
    try {
      await Future.delayed(const Duration(seconds: 1));
      return Right({
        'summary': content.length > 50
            ? '${content.substring(0, 47)}...'
            : content,
        'tags': content
            .toLowerCase()
            .split(' ')
            .where((w) => w.length > 3)
            .take(5)
            .toList(),
        'category': 'other',
        'title': content.split(' ').take(5).join(' '),
      });
    } catch (e) {
      return Left(ServerFailure('Auto analysis not available on web: $e'));
    }
  }
}
