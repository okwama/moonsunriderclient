import 'package:json_annotation/json_annotation.dart';
import 'rider.dart';
import 'client.dart';
import 'sales_order_item.dart';

part 'sales_order.g.dart';

// Helper function to parse double from dynamic (string or num)
double _doubleFromJson(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

enum OrderStatus {
  draft,
  confirmed,
  shipped,
  delivered,
  cancelled,
  inPayment,
  paid,
}

@JsonSerializable()
class SalesOrder {
  final int id;
  @JsonKey(name: 'so_number')
  final String? soNumber;
  @JsonKey(name: 'client_id')
  final int? clientId;
  @JsonKey(name: 'order_date')
  final DateTime? orderDate;
  @JsonKey(name: 'expected_delivery_date')
  final DateTime? expectedDeliveryDate;
  @JsonKey(fromJson: _doubleFromJson)
  final double? subtotal;
  @JsonKey(name: 'tax_amount', fromJson: _doubleFromJson)
  final double? taxAmount;
  @JsonKey(name: 'total_amount', fromJson: _doubleFromJson)
  final double? totalAmount;
  @JsonKey(name: 'net_price', fromJson: _doubleFromJson)
  final double? netPrice;
  final String? notes;
  @JsonKey(name: 'created_by')
  final int? createdBy;
  final int? salesrep;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  @JsonKey(name: 'rider_id')
  final int? riderId;
  @JsonKey(name: 'assigned_at')
  final DateTime? assignedAt;
  @JsonKey(name: 'recepients_name')
  final String? recepientsName;
  @JsonKey(name: 'recepients_contact')
  final String? recepientsContact;
  @JsonKey(name: 'dispatched_by')
  final int? dispatchedBy;
  final String? status;
  @JsonKey(name: 'my_status')
  final int? myStatus;
  @JsonKey(name: 'delivered_at')
  final DateTime? deliveredAt;
  @JsonKey(name: 'received_by')
  final int? receivedBy;
  @JsonKey(name: 'delivery_image')
  final String? deliveryImage;
  @JsonKey(name: 'returned_at')
  final DateTime? returnedAt;
  final Rider? rider;
  final Client? client;
  final List<SalesOrderItem>? items;

  // Flattened fields from server response
  @JsonKey(name: 'client_name')
  final String? clientName;
  @JsonKey(name: 'client_contact')
  final String? clientContact;
  @JsonKey(name: 'client_address')
  final String? clientAddress;

  SalesOrder({
    required this.id,
    this.soNumber,
    this.clientId,
    this.orderDate,
    this.expectedDeliveryDate,
    this.subtotal,
    this.taxAmount,
    this.totalAmount,
    this.netPrice,
    this.notes,
    this.createdBy,
    this.salesrep,
    this.createdAt,
    this.updatedAt,
    this.riderId,
    this.assignedAt,
    this.recepientsName,
    this.recepientsContact,
    this.dispatchedBy,
    this.status,
    this.myStatus,
    this.deliveredAt,
    this.receivedBy,
    this.deliveryImage,
    this.returnedAt,
    this.rider,
    this.client,
    this.items,
    this.clientName,
    this.clientContact,
    this.clientAddress,
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) =>
      _$SalesOrderFromJson(json);
  Map<String, dynamic> toJson() => _$SalesOrderToJson(this);

  OrderStatus get orderStatus {
    switch (status?.toLowerCase()) {
      case 'draft':
        return OrderStatus.draft;
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      case 'in payment':
        return OrderStatus.inPayment;
      case 'paid':
        return OrderStatus.paid;
      default:
        return OrderStatus.draft;
    }
  }

  bool get isAssigned => riderId != null;
  bool get isDelivered => status?.toLowerCase() == 'delivered';
  bool get isCancelled => status?.toLowerCase() == 'cancelled';
  bool get canStartDelivery => status?.toLowerCase() == 'confirmed';
  bool get canCompleteDelivery => status?.toLowerCase() == 'shipped';

  SalesOrder copyWith({
    int? id,
    String? soNumber,
    int? clientId,
    DateTime? orderDate,
    DateTime? expectedDeliveryDate,
    double? subtotal,
    double? taxAmount,
    double? totalAmount,
    double? netPrice,
    String? notes,
    int? createdBy,
    int? salesrep,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? riderId,
    DateTime? assignedAt,
    String? recepientsName,
    String? recepientsContact,
    int? dispatchedBy,
    String? status,
    int? myStatus,
    DateTime? deliveredAt,
    int? receivedBy,
    String? deliveryImage,
    DateTime? returnedAt,
    Rider? rider,
    Client? client,
    List<SalesOrderItem>? items,
    String? clientName,
    String? clientContact,
    String? clientAddress,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      soNumber: soNumber ?? this.soNumber,
      clientId: clientId ?? this.clientId,
      orderDate: orderDate ?? this.orderDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      netPrice: netPrice ?? this.netPrice,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      salesrep: salesrep ?? this.salesrep,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      riderId: riderId ?? this.riderId,
      assignedAt: assignedAt ?? this.assignedAt,
      recepientsName: recepientsName ?? this.recepientsName,
      recepientsContact: recepientsContact ?? this.recepientsContact,
      dispatchedBy: dispatchedBy ?? this.dispatchedBy,
      status: status ?? this.status,
      myStatus: myStatus ?? this.myStatus,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      receivedBy: receivedBy ?? this.receivedBy,
      deliveryImage: deliveryImage ?? this.deliveryImage,
      returnedAt: returnedAt ?? this.returnedAt,
      rider: rider ?? this.rider,
      client: client ?? this.client,
      items: items ?? this.items,
      clientName: clientName ?? this.clientName,
      clientContact: clientContact ?? this.clientContact,
      clientAddress: clientAddress ?? this.clientAddress,
    );
  }

  @override
  String toString() {
    return 'SalesOrder(id: $id, soNumber: $soNumber, status: $status, totalAmount: $totalAmount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SalesOrder && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
