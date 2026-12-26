import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/pages/auth/login/login_state.dart';
import 'package:vakinha_app/repository/auth/authrepository_repository.dart';

class LoginController extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginController(this._authRepository) : super(const LoginState.initial());

  Future<void> login(String email, String password) async {
    try {
      emit(state.copyWith(status: LoginStateStatus.login));
      final authModel = await _authRepository.login(email, password);
      const storage = FlutterSecureStorage();
      await storage.write(key: 'accessToken', value: authModel.accessToken);
      await storage.write(
          key: 'refreshToken', value: authModel.refreshToken);
      emit(state.copyWith(status: LoginStateStatus.success));
    } on UnauthorizedExceptions catch (e, s) {
      emit(
        state.copyWith(
            status: LoginStateStatus.loginError,
            errorMessage: 'Login ou senha Inválidos'),
      );
      log('Login ou senha Inválidos', error: e, stackTrace: s);
    } catch (e, s) {
      emit(state.copyWith(
          status: LoginStateStatus.error,
          errorMessage: 'Erro ao realizar login'));
      log('Erro ao realizar login', error: e, stackTrace: s);
    }
  }
}
