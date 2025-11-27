import 'package:chat_app/di/di_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import 'firestore_user_service.dart';

class AuthService {
  static final _firebaseAuth = FirebaseAuth.instance;

  static Future<AppUser?> signUp({required String email, required String password, required String username}) async {
    try {
      final UserCredential credential =
          await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
      if (credential.user != null) {
        AppUser appUser = AppUser(uid: credential.user!.uid, email: credential.user!.email!, username: username);
        getIt<FirestoreUserService>().addOrSetUser(appUser);
        return AppUser(email: credential.user!.email!, uid: credential.user!.uid, username: username);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<AppUser?> signIn({required String email, required String password}) async {
    try {
      final UserCredential credential =
          await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      if (credential.user != null) {
        return (await getIt<FirestoreUserService>().getUserByUid(credential.user!.uid)).data();
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> signOut() {
    return _firebaseAuth.signOut();
  }

  static Stream<User?> userStream = _firebaseAuth.authStateChanges();
}
