import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';
import 'package:vakinha_app/repository/auth/authrepository_repository.dart';
import 'package:vakinha_app/repository/auth/authrepository_repository_impl.dart';

class ApplicationBindings extends StatelessWidget {
  final Widget child;

  const ApplicationBindings({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(
          create: (context) => CustomDio(),
        ),
        Provider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            dio: context.read(),
          ),
        ),
      ],
      child: child,
    );
  }
}
