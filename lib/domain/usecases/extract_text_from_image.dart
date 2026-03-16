import 'package:dartz/dartz.dart';
import '../repositories/ai_repository.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';

class ExtractTextFromImage implements UseCase<String, ImagePathParams> {
  final AIRepository repository;

  ExtractTextFromImage(this.repository);

  @override
  Future<Either<Failure, String>> call(ImagePathParams params) async {
    return await repository.extractTextFromImage(params.imagePath);
  }
}

class ImagePathParams {
  final String imagePath;

  ImagePathParams({required this.imagePath});
}
