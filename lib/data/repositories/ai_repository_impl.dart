import 'package:dartz/dartz.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../services/ai_service.dart';
import '../../services/cache_service.dart';

class AIRepositoryImpl implements AIRepository {
  final AIService aiService;
  final CacheService cacheService;

  AIRepositoryImpl({required this.aiService, required this.cacheService});

  @override
  Future<Either<Failure, String>> extractTextFromImage(String imagePath) async {
    try {
      // Check cache first
      final cacheKey = 'text_extraction_$imagePath';
      final cached = await cacheService.getCachedResponse<String>(cacheKey);
      if (cached != null) {
        return Right(cached);
      }

      final extractedText = await aiService.extractTextFromImage(imagePath);

      // Cache the result for 1 hour
      await cacheService.cacheResponse(
        key: cacheKey,
        data: extractedText,
        expiry: const Duration(hours: 1),
      );

      return Right(extractedText);
    } on MLKitException catch (e) {
      return Left(MLKitFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> summarizeText(String text) async {
    try {
      // Check cache first
      final cacheKey = 'summary_${text.hashCode}';
      final cached = await cacheService.getCachedResponse<String>(cacheKey);
      if (cached != null) {
        return Right(cached);
      }

      // Try Gemini first, fallback to OpenAI
      String summary;
      try {
        summary = await aiService.summarizeTextWithGemini(text);
      } catch (e) {
        summary = await aiService.summarizeTextWithOpenAI(text);
      }

      // Cache the result for 24 hours
      await cacheService.cacheResponse(
        key: cacheKey,
        data: summary,
        expiry: const Duration(hours: 24),
      );

      return Right(summary);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> generateTags(String content) async {
    try {
      // Check cache first
      final cacheKey = 'tags_${content.hashCode}';
      final cached = await cacheService.getCachedResponse<List<String>>(
        cacheKey,
      );
      if (cached != null) {
        return Right(cached);
      }

      final tags = await aiService.generateTags(content);

      // Cache the result for 24 hours
      await cacheService.cacheResponse(
        key: cacheKey,
        data: tags,
        expiry: const Duration(hours: 24),
      );

      return Right(tags);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> translateText(
    String text,
    String targetLanguage,
  ) async {
    try {
      // Check cache first
      final cacheKey = 'translation_${text.hashCode}_$targetLanguage';
      final cached = await cacheService.getCachedResponse<String>(cacheKey);
      if (cached != null) {
        return Right(cached);
      }

      // This would require translation API integration
      // For now, return original text as placeholder
      await cacheService.cacheResponse(
        key: cacheKey,
        data: text,
        expiry: const Duration(hours: 24),
      );

      return Right(text);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> autoAnalyzeImage(
    String imagePath,
  ) async {
    try {
      final analysis = await aiService.autoAnalyzeImage(imagePath);
      return Right(analysis);
    } on MLKitException catch (e) {
      return Left(MLKitFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> autoAnalyzeContent(
    String content,
  ) async {
    try {
      final analysis = await aiService.autoAnalyzeContent(content);
      return Right(analysis);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
