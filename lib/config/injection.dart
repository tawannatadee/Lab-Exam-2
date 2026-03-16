import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../services/database_service.dart';
import '../services/cache_service.dart';
import '../services/ai_service.dart';
import '../data/datasources/local/journal_local_datasource.dart';
import '../data/repositories/journal_repository_impl.dart';
import '../data/repositories/web_journal_repository_impl.dart';
import '../data/repositories/web_ai_repository_impl.dart';
import '../data/repositories/ai_repository_impl.dart';
import '../domain/repositories/journal_repository.dart';
import '../domain/repositories/ai_repository.dart';
import '../domain/usecases/get_all_journals.dart';
import '../domain/usecases/create_journal.dart';
import '../domain/usecases/extract_text_from_image.dart';
import '../domain/usecases/summarize_text.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  await dotenv.load(fileName: ".env");

  getIt.registerLazySingleton(() => Dio());

  // Only register database service for non-web platforms
  if (!kIsWeb) {
    getIt.registerLazySingleton<DatabaseService>(() => DatabaseService());
  }

  getIt.registerLazySingleton<CacheService>(() => CacheService());

  // Only register AI service for platforms that support it
  if (!kIsWeb) {
    getIt.registerLazySingleton<AIService>(() => AIService(getIt<Dio>()));
  }

  // Only register local data source for non-web platforms
  if (!kIsWeb) {
    getIt.registerLazySingleton<JournalLocalDataSource>(
      () => JournalLocalDataSourceImpl(getIt<DatabaseService>()),
    );
  }

  // Register repositories
  if (!kIsWeb) {
    getIt.registerLazySingleton<JournalRepository>(
      () => JournalRepositoryImpl(
        localDataSource: getIt<JournalLocalDataSource>(),
      ),
    );
  } else {
    // For web, use web repository with mock data
    getIt.registerLazySingleton<JournalRepository>(
      () => WebJournalRepositoryImpl(),
    );
  }

  if (!kIsWeb) {
    getIt.registerLazySingleton<AIRepository>(
      () => AIRepositoryImpl(
        aiService: getIt<AIService>(),
        cacheService: getIt<CacheService>(),
      ),
    );
  } else {
    // For web, create a mock AI repository
    getIt.registerLazySingleton<AIRepository>(() => WebAIRepositoryImpl());
  }

  // Use cases
  getIt.registerLazySingleton<GetAllJournals>(
    () => GetAllJournals(getIt<JournalRepository>()),
  );

  getIt.registerLazySingleton<CreateJournal>(
    () => CreateJournal(getIt<JournalRepository>()),
  );

  getIt.registerLazySingleton<ExtractTextFromImage>(
    () => ExtractTextFromImage(getIt<AIRepository>()),
  );

  getIt.registerLazySingleton<SummarizeText>(
    () => SummarizeText(getIt<AIRepository>()),
  );
}

Future<void> initializeServices() async {
  if (!kIsWeb) {
    await getIt<CacheService>().init();
    await getIt<DatabaseService>().database;
  } else {
    await getIt<CacheService>().init();
  }
}
