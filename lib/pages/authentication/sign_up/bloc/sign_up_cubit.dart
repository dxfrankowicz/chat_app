import 'package:bloc/bloc.dart';
import 'package:chat_app/components/animated_loading_button.dart';
import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/services/firebase_auth_service.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

part 'sign_up_state.dart';

class SignUpCubit extends Cubit<RegisterState> {
  SignUpCubit() : super(RegisterInitial());

  Future<void> signUp({required String email, required String password, required String username}) async {
    try {
      emit(RegisterStateLoading());
      await AuthService.signUp(email: email, password: password, username: username);
      emit(RegisterSuccess());
    } catch (e) {
      emit(RegisterFailure(e.toString()));
    }
  }
}
