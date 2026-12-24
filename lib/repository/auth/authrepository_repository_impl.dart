import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';
import 'package:vakinha_app/models/auth_model.dart';

import '../../core/exceptions/unauthorized_exceptions.dart';
import 'authrepository_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final CustomDio dio;

  AuthRepositoryImpl({required this.dio});

  @override
  Future<AuthModel> login(String email, String password) async {
    try {
      final result = await dio.unauth().post('/auth', data: {
        'email': email,
        'password': password,
      });
      return AuthModel.fromMap(result.data);
    } on DioException catch (e, s) {
      if (e.response?.statusCode == 403) {
        log('Permissão negada', error: e, stackTrace: s);
        throw UnauthorizedExceptions(message: 'Erro ao realizar login');
      }
      log('Erro ao realizar login', error: e, stackTrace: s);
      throw RepositoryException(message: 'Erro ao realizar login');
    }
  }

  @override
  Future<void> register(String name, String email, String password) async {
    try {
      await dio.unauth().post('/users', data: {
        'name': name,
        'email': email,
        'password': password,
      });
    } on DioException catch (e, s) {
      log('Erro ao registrar usuario', error: e, stackTrace: s);
      throw RepositoryException(message: 'Erro ao registrar usuario');
    }
  }
}
