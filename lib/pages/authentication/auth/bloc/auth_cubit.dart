import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/models/app_user.dart';
import 'package:chat_app/services/firebase_auth_service.dart';
import 'package:chat_app/services/firestore_user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  late final StreamSubscription<User?> _authSub;

  AuthCubit() : super(AuthStateInitial()) {
    _authSub = AuthService.userStream.listen(_handleAuth);
  }

  Future<void> _handleAuth(User? firebaseUser) async {
    if (firebaseUser == null) {
      await getIt<AppUserRepository>().logout();
      emit(AuthStateInitial());
      return;
    }

    emit(AuthLoading());

    final cached = await getIt<AppUserRepository>().getUser();
    if (cached != null && cached.uid == firebaseUser.uid) {
      emit(AuthAuthenticated(cached));
      return;
    }

    final snap = await getIt<FirestoreUserService>().getUserByUid(firebaseUser.uid);
    final appUser = snap.data();

    if (appUser == null) {
      emit(AuthFailure("Brak danych użytkownika w Firestore"));
      return;
    }

    await getIt<AppUserRepository>().setUser(appUser);

    emit(AuthAuthenticated(appUser));
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      emit(AuthLoading());
      await AuthService.signIn(email: email, password: password);
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> signOut() async {
    try {
      emit(AuthLoading());
      await AuthService.signOut();
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }
}
