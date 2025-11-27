part of 'users_cubit.dart';

@immutable
sealed class UsersState {}

final class UsersInitial extends UsersState {}

final class UsersStateLoading extends UsersState {}

final class UsersStateReady extends UsersState {
  final List<AppUser> users;

  UsersStateReady(this.users);
}

final class UsersStateError extends UsersState {
  final error;
  UsersStateError(this.error);
}