// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesOrder _$SalesOrderFromJson(Map<String, dynamic> json) => SalesOrder(
      id: (json['id'] as num).toInt(),
      soNumber: json['so_number'] as String?,
      clientId: (json['client_id'] as num?)?.toInt(),
      orderDate: json['order_date'] == null
          ? null
          : DateTime.parse(json['order_date'] as String),
      expectedDeliveryDate: json['expected_delivery_date'] == null
          ? null
          : DateTime.parse(json['expected_delivery_date'] as String),
      subtotal: _doubleFromJson(json['subtotal']),
      taxAmount: _doubleFromJson(json['tax_amount']),
      totalAmount: _doubleFromJson(json['total_amount']),
      netPrice: _doubleFromJson(json['net_price']),
      notes: json['notes'] as String?,
      createdBy: (json['created_by'] as num?)?.toInt(),
      salesrep: (json['salesrep'] as num?)?.toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      riderId: (json['rider_id'] as num?)?.toInt(),
      assignedAt: json['assigned_at'] == null
          ? null
          : DateTime.parse(json['assigned_at'] as String),
      recepientsName: json['recepients_name'] as String?,
      recepientsContact: json['recepients_contact'] as String?,
      dispatchedBy: (json['dispatched_by'] as num?)?.toInt(),
      status: json['status'] as String?,
      myStatus: (json['my_status'] as num?)?.toInt(),
      deliveredAt: json['delivered_at'] == null
          ? null
          : DateTime.parse(json['delivered_at'] as String),
      receivedBy: (json['received_by'] as num?)?.toInt(),
      deliveryImage: json['delivery_image'] as String?,
      returnedAt: json['returned_at'] == null
          ? null
          : DateTime.parse(json['returned_at'] as String),
      rider: json['rider'] == null
          ? null
          : Rider.fromJson(json['rider'] as Map<String, dynamic>),
      client: json['client'] == null
          ? null
          : Client.fromJson(json['client'] as Map<String, dynamic>),
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => SalesOrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      clientName: json['client_name'] as String?,
      clientContact: json['client_contact'] as String?,
      clientAddress: json['client_address'] as String?,
    );

Map<String, dynamic> _$SalesOrderToJson(SalesOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'so_number': instance.soNumber,
      'client_id': instance.clientId,
      'order_date': instance.orderDate?.toIso8601String(),
      'expected_delivery_date':
          instance.expectedDeliveryDate?.toIso8601String(),
      'subtotal': instance.subtotal,
      'tax_amount': instance.taxAmount,
      'total_amount': instance.totalAmount,
      'net_price': instance.netPrice,
      'notes': instance.notes,
      'created_by': instance.createdBy,
      'salesrep': instance.salesrep,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'rider_id': instance.riderId,
      'assigned_at': instance.assignedAt?.toIso8601String(),
      'recepients_name': instance.recepientsName,
      'recepients_contact': instance.recepientsContact,
      'dispatched_by': instance.dispatchedBy,
      'status': instance.status,
      'my_status': instance.myStatus,
      'delivered_at': instance.deliveredAt?.toIso8601String(),
      'received_by': instance.receivedBy,
      'delivery_image': instance.deliveryImage,
      'returned_at': instance.returnedAt?.toIso8601String(),
      'rider': instance.rider,
      'client': instance.client,
      'items': instance.items,
      'client_name': instance.clientName,
      'client_contact': instance.clientContact,
      'client_address': instance.clientAddress,
    };
