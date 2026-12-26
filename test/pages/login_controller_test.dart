import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/models/auth_model.dart';
import 'package:vakinha_app/pages/auth/login/login_controller.dart';
import 'package:vakinha_app/pages/auth/login/login_state.dart';
import 'package:vakinha_app/repository/auth/authrepository_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository([this.error]);

  final Exception? error;

  @override
  Future<AuthModel> login(String email, String password) async {
    if (error != null) throw error!;
    return AuthModel(accessToken: 'access', refreshToken: 'refresh');
  }

  @override
  Future<void> register(String name, String email, String password) async {}
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('login com sucesso salva os tokens', () async {
    final controller = LoginController(_FakeAuthRepository());

    await controller.login('a@a.com', '123456');

    const storage = FlutterSecureStorage();
    expect(controller.state.status, LoginStateStatus.success);
    expect(await storage.read(key: 'accessToken'), 'access');
    expect(await storage.read(key: 'refreshToken'), 'refresh');
  });

  test('credenciais inválidas geram loginError e não salvam token', () async {
    final controller = LoginController(
        _FakeAuthRepository(UnauthorizedExceptions(message: 'negado')));

    await controller.login('a@a.com', 'errada');

    const storage = FlutterSecureStorage();
    expect(controller.state.status, LoginStateStatus.loginError);
    expect(await storage.containsKey(key: 'accessToken'), isFalse);
  });

  test('falha da API gera error', () async {
    final controller = LoginController(
        _FakeAuthRepository(RepositoryException(message: 'falhou')));

    await controller.login('a@a.com', '123456');

    expect(controller.state.status, LoginStateStatus.error);
  });
}
