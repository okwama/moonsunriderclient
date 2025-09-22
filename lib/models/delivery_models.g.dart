// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateOrderStatusRequest _$UpdateOrderStatusRequestFromJson(
        Map<String, dynamic> json) =>
    UpdateOrderStatusRequest(
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$UpdateOrderStatusRequestToJson(
        UpdateOrderStatusRequest instance) =>
    <String, dynamic>{
      'status': instance.status,
      'notes': instance.notes,
    };

CompleteDeliveryRequest _$CompleteDeliveryRequestFromJson(
        Map<String, dynamic> json) =>
    CompleteDeliveryRequest(
      deliveryImage: json['delivery_image'] as String?,
      recepientsName: json['recepients_name'] as String?,
      recepientsContact: json['recepients_contact'] as String?,
      receivedBy: (json['received_by'] as num?)?.toInt(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$CompleteDeliveryRequestToJson(
        CompleteDeliveryRequest instance) =>
    <String, dynamic>{
      'delivery_image': instance.deliveryImage,
      'recepients_name': instance.recepientsName,
      'recepients_contact': instance.recepientsContact,
      'received_by': instance.receivedBy,
      'notes': instance.notes,
    };

DeliveryHistoryResponse _$DeliveryHistoryResponseFromJson(
        Map<String, dynamic> json) =>
    DeliveryHistoryResponse(
      id: (json['id'] as num).toInt(),
      soNumber: json['soNumber'] as String,
      clientName: json['clientName'] as String,
      clientAddress: json['clientAddress'] as String,
      deliveredAt: DateTime.parse(json['deliveredAt'] as String),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$DeliveryHistoryResponseToJson(
        DeliveryHistoryResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'soNumber': instance.soNumber,
      'clientName': instance.clientName,
      'clientAddress': instance.clientAddress,
      'deliveredAt': instance.deliveredAt.toIso8601String(),
      'totalAmount': instance.totalAmount,
      'status': instance.status,
    };

DeliveryLocation _$DeliveryLocationFromJson(Map<String, dynamic> json) =>
    DeliveryLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$DeliveryLocationToJson(DeliveryLocation instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
      'timestamp': instance.timestamp.toIso8601String(),
    };

DeliveryProgress _$DeliveryProgressFromJson(Map<String, dynamic> json) =>
    DeliveryProgress(
      orderId: (json['orderId'] as num).toInt(),
      status: json['status'] as String,
      currentLocation: json['currentLocation'] == null
          ? null
          : DeliveryLocation.fromJson(
              json['currentLocation'] as Map<String, dynamic>),
      estimatedArrival: json['estimatedArrival'] == null
          ? null
          : DateTime.parse(json['estimatedArrival'] as String),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$DeliveryProgressToJson(DeliveryProgress instance) =>
    <String, dynamic>{
      'orderId': instance.orderId,
      'status': instance.status,
      'currentLocation': instance.currentLocation,
      'estimatedArrival': instance.estimatedArrival?.toIso8601String(),
      'notes': instance.notes,
    };
