import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_service.dart';
import 'tts_service.dart';
import 'database_service.dart';
import 'ad_service.dart';

final sl = GetIt.instance;

Future<void> initInjection() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => DatabaseService());
  sl.registerLazySingleton(() => StorageService(sl(), sl()));
  sl.registerLazySingleton(() => TtsService());
  sl.registerLazySingleton(() => AdService());
}

