// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_order_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesOrderItem _$SalesOrderItemFromJson(Map<String, dynamic> json) =>
    SalesOrderItem(
      id: (json['id'] as num).toInt(),
      salesOrderId: (json['sales_order_id'] as num?)?.toInt(),
      productId: (json['product_id'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      unitPrice: _doubleFromJson(json['unit_price']),
      taxAmount: _doubleFromJson(json['tax_amount']),
      totalPrice: _doubleFromJson(json['total_price']),
      taxType: json['tax_type'] as String?,
      netPrice: _doubleFromJson(json['net_price']),
      shippedQuantity: (json['shipped_quantity'] as num).toInt(),
      productName: json['product_name'] as String?,
      product: json['product'] == null
          ? null
          : Product.fromJson(json['product'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SalesOrderItemToJson(SalesOrderItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sales_order_id': instance.salesOrderId,
      'product_id': instance.productId,
      'quantity': instance.quantity,
      'unit_price': instance.unitPrice,
      'tax_amount': instance.taxAmount,
      'total_price': instance.totalPrice,
      'tax_type': instance.taxType,
      'net_price': instance.netPrice,
      'shipped_quantity': instance.shippedQuantity,
      'product_name': instance.productName,
      'product': instance.product,
    };
