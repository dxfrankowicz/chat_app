import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/models/app_user.dart';
import 'package:chat_app/services/firestore_user_service.dart';
import 'package:meta/meta.dart';

part 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  Timer? _debounce;
  List<AppUser> _list = [];

  UsersCubit() : super(UsersInitial()) {
    getUsers();
  }

  void searchUsers(String query) {
    if (query.isEmpty) {
      emit(UsersStateReady(_list));
      return;
    }

    if (_list.isEmpty) {
      emit(UsersStateReady(const []));
      return;
    }

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () async {
      emit(UsersStateReady(_list.where((x) => x.username.toLowerCase().contains(query)).toList()));
    });
  }

  Future<void> getUsers() async {
    try {
      emit(UsersStateLoading());
      final users = await getIt<FirestoreUserService>().getAllUsers();
      final listOfUsers = users.docs.map((u) => u.data()).toList();
      emit(UsersStateReady(listOfUsers));
      _list = List.from(listOfUsers);
    } catch (e) {
      emit(UsersStateError(e));
    }
  }
}
