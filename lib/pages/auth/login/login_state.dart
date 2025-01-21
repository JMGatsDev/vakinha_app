import 'package:equatable/equatable.dart';
import 'package:match/match.dart';

part 'login_state.g.dart';
@match
enum LoginStateStatus { initial, login, success, error, loginError }

 class LoginState extends Equatable {
  final LoginStateStatus status;
  final String? errorMessage;

  const LoginState({required this.errorMessage, required this.status});

  const LoginState.initial()
      : status = LoginStateStatus.initial,
        errorMessage = null;

  @override
  List<Object?> get props => [status];

  LoginState copyWith({
    LoginStateStatus? status,
    String? errorMessage,
  }) {
    return LoginState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
