import 'package:get_it/get_it.dart';

// Data layer
import 'data/services/tensorflow_integration_service.dart';
import 'data/services/enhanced_detection_service.dart';
import 'data/services/sentence_storage_service.dart';
import 'data/services/word_completion_service.dart';
import 'data/repositories/sign_translation_repository_impl.dart';

// Domain layer
import 'domain/repositories/sign_translation_repository.dart';
import 'domain/usecases/process_sign_detection.dart';
import 'domain/usecases/build_sentence.dart';
import 'domain/usecases/complete_word.dart';

// Presentation layer
import 'presentation/bloc/translator_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  // Services
  sl.registerLazySingleton<TensorFlowIntegrationService>(
    () => TensorFlowIntegrationService(),
  );
  
  sl.registerLazySingleton<EnhancedDetectionService>(
    () => EnhancedDetectionService(),
  );
  
  sl.registerLazySingleton<SentenceStorageService>(
    () => SentenceStorageService(),
  );
  
  sl.registerLazySingleton<WordCompletionService>(
    () => WordCompletionService(),
  );

  // Repository
  sl.registerLazySingleton<SignTranslationRepository>(
    () => SignTranslationRepositoryImpl(
      detectionService: sl(),
      storageService: sl(),
      wordCompletionService: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => ProcessSignDetection(sl()));
  sl.registerLazySingleton(() => BuildSentence(sl()));
  sl.registerLazySingleton(() => CompleteWord(sl()));

  // BLoC
  sl.registerFactory(
    () => TranslatorBloc(
      processSignDetection: sl(),
      buildSentence: sl(),
      completeWord: sl(),
    ),
  );
} 