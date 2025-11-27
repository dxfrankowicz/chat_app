import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/services/firestore_chat_service.dart';
import 'package:chat_app/services/firestore_user_service.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerSingleton<FirestoreUserService>(FirestoreUserService());
  getIt.registerSingleton<FirestoreChatService>(FirestoreChatService());
  getIt.registerSingleton<SharedPrefProvider>(SharedPrefProvider());
  getIt.registerLazySingleton<AppUserRepository>(() => AppUserRepository(getIt<SharedPrefProvider>()));
  return await getIt.allReady();
}