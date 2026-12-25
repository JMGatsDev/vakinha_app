import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';

import 'order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final CustomDio dio;

  OrderRepositoryImpl({required this.dio});

  @override
  Future<void> saveOrder(List<OrderProductDto> products, String address) async {
    try {
      await dio.auth().post('/orders', data: {
        // A API troca pelo id do usuário do token.
        'user_id': '#userAuthRef',
        'address': address,
        'products': products
            .map((p) => {'id': p.productModel.id, 'amount': p.amount})
            .toList(),
      });
    } on DioException catch (e, s) {
      log('Erro ao enviar pedido', error: e, stackTrace: s);
      if (e.response?.statusCode == 403) {
        throw UnauthorizedExceptions(message: 'Sessão expirada');
      }
      throw RepositoryException(message: 'Erro ao enviar pedido');
    }
  }
}
