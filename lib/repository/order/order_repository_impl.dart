import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:vakinha_app/core/exceptions/repository_exception.dart';
import 'package:vakinha_app/core/exceptions/unauthorized_exceptions.dart';
import 'package:vakinha_app/core/rest_client/custom_dio.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/order_model.dart';
import 'package:vakinha_app/models/payment_type.dart';

import 'order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final CustomDio dio;

  OrderRepositoryImpl({required this.dio});

  @override
  Future<void> saveOrder(List<OrderProductDto> products, String address,
      PaymentType payment) async {
    try {
      await dio.auth().post('/orders', data: {
        // A API troca pelo id do usuário do token.
        'user_id': '#userAuthRef',
        'address': address,
        'payment': payment.name,
        // shortcut: data e preço vêm do aparelho porque a API local só armazena;
        // com um backend real, ele deve definir os dois.
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'products': products
            .map((p) => {
                  'id': p.productModel.id,
                  'amount': p.amount,
                  'price': p.productModel.price,
                })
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

  @override
  Future<List<OrderModel>> findMyOrders() async {
    try {
      final me = await dio.auth().get('/me');
      final userId = '${me.data['id']}';
      final result =
          await dio.auth().get('/orders', queryParameters: {'user_id': userId});
      return [
        for (final order in (result.data as List).reversed)
          // O filtro da API é por "contém": o id 1 também traz os do 10.
          if ('${order['user_id']}' == userId) OrderModel.fromMap(order),
      ];
    } on DioException catch (e, s) {
      log('Erro ao buscar pedidos', error: e, stackTrace: s);
      if (e.response?.statusCode == 403) {
        throw UnauthorizedExceptions(message: 'Sessão expirada');
      }
      throw RepositoryException(message: 'Erro ao buscar pedidos');
    }
  }
}
