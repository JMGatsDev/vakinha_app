// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_state.dart';

// **************************************************************************
// MatchExtensionGenerator
// **************************************************************************

extension OrderStatusMatch on OrderStatus {
  T match<T>(
      {required T Function() initial,
      required T Function() sending,
      required T Function() success,
      required T Function() unauthorized,
      required T Function() error}) {
    final v = this;
    if (v == OrderStatus.initial) {
      return initial();
    }

    if (v == OrderStatus.sending) {
      return sending();
    }

    if (v == OrderStatus.success) {
      return success();
    }

    if (v == OrderStatus.unauthorized) {
      return unauthorized();
    }

    if (v == OrderStatus.error) {
      return error();
    }

    throw Exception('OrderStatus.match failed, found no match for: $this');
  }

  T matchAny<T>(
      {required T Function() any,
      T Function()? initial,
      T Function()? sending,
      T Function()? success,
      T Function()? unauthorized,
      T Function()? error}) {
    final v = this;
    if (v == OrderStatus.initial && initial != null) {
      return initial();
    }

    if (v == OrderStatus.sending && sending != null) {
      return sending();
    }

    if (v == OrderStatus.success && success != null) {
      return success();
    }

    if (v == OrderStatus.unauthorized && unauthorized != null) {
      return unauthorized();
    }

    if (v == OrderStatus.error && error != null) {
      return error();
    }

    return any();
  }
}
