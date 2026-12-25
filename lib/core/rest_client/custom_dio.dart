import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../config/env/env.dart';
import 'auth_interceptor.dart';

class CustomDio extends DioForNative {
  late final _authInterceptor = AuthInterceptor(this);

  CustomDio()
      : super(
          BaseOptions(
            baseUrl: Env.i['backend_base_url'] ?? '',
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 6),
          ),
        ) {
    if (kDebugMode) {
      // Sem corpo nem headers: eles carregam senha e tokens.
      interceptors.add(
        LogInterceptor(requestHeader: false, responseHeader: false),
      );
    }
  }

  CustomDio auth() {
    if (!interceptors.contains(_authInterceptor)) {
      interceptors.add(_authInterceptor);
    }
    return this;
  }

  CustomDio unauth() {
    interceptors.remove(_authInterceptor);
    return this;
  }
}
