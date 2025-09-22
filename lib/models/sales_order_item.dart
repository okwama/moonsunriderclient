import 'package:json_annotation/json_annotation.dart';
import 'product.dart';

part 'sales_order_item.g.dart';

// Helper function to parse double from dynamic (string or num)
double _doubleFromJson(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

@JsonSerializable()
class SalesOrderItem {
  final int id;
  @JsonKey(name: 'sales_order_id')
  final int? salesOrderId;
  @JsonKey(name: 'product_id')
  final int? productId;
  final int? quantity;
  @JsonKey(name: 'unit_price', fromJson: _doubleFromJson)
  final double unitPrice;
  @JsonKey(name: 'tax_amount', fromJson: _doubleFromJson)
  final double? taxAmount;
  @JsonKey(name: 'total_price', fromJson: _doubleFromJson)
  final double totalPrice;
  @JsonKey(name: 'tax_type')
  final String? taxType;
  @JsonKey(name: 'net_price', fromJson: _doubleFromJson)
  final double? netPrice;
  @JsonKey(name: 'shipped_quantity')
  final int shippedQuantity;

  // Flattened fields from server response
  @JsonKey(name: 'product_name')
  final String? productName;
  final Product? product;

  SalesOrderItem({
    required this.id,
    this.salesOrderId,
    this.productId,
    this.quantity,
    required this.unitPrice,
    this.taxAmount,
    required this.totalPrice,
    this.taxType,
    this.netPrice,
    required this.shippedQuantity,
    this.productName,
    this.product,
  });

  factory SalesOrderItem.fromJson(Map<String, dynamic> json) =>
      _$SalesOrderItemFromJson(json);
  Map<String, dynamic> toJson() => _$SalesOrderItemToJson(this);

  SalesOrderItem copyWith({
    int? id,
    int? salesOrderId,
    int? productId,
    int? quantity,
    double? unitPrice,
    double? taxAmount,
    double? totalPrice,
    String? taxType,
    double? netPrice,
    int? shippedQuantity,
    String? productName,
    Product? product,
  }) {
    return SalesOrderItem(
      id: id ?? this.id,
      salesOrderId: salesOrderId ?? this.salesOrderId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      taxAmount: taxAmount ?? this.taxAmount,
      totalPrice: totalPrice ?? this.totalPrice,
      taxType: taxType ?? this.taxType,
      netPrice: netPrice ?? this.netPrice,
      shippedQuantity: shippedQuantity ?? this.shippedQuantity,
      productName: productName ?? this.productName,
      product: product ?? this.product,
    );
  }

  @override
  String toString() {
    return 'SalesOrderItem(id: $id, productId: $productId, quantity: $quantity, totalPrice: $totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SalesOrderItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
