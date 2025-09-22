import 'package:json_annotation/json_annotation.dart';

part 'delivery_models.g.dart';

@JsonSerializable()
class UpdateOrderStatusRequest {
  final String status;
  final String? notes;

  UpdateOrderStatusRequest({
    required this.status,
    this.notes,
  });

  factory UpdateOrderStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateOrderStatusRequestFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateOrderStatusRequestToJson(this);
}

@JsonSerializable()
class CompleteDeliveryRequest {
  @JsonKey(name: 'delivery_image')
  final String? deliveryImage;
  @JsonKey(name: 'recepients_name')
  final String? recepientsName;
  @JsonKey(name: 'recepients_contact')
  final String? recepientsContact;
  @JsonKey(name: 'received_by')
  final int? receivedBy;
  final String? notes;

  CompleteDeliveryRequest({
    this.deliveryImage,
    this.recepientsName,
    this.recepientsContact,
    this.receivedBy,
    this.notes,
  });

  factory CompleteDeliveryRequest.fromJson(Map<String, dynamic> json) =>
      _$CompleteDeliveryRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CompleteDeliveryRequestToJson(this);
}

@JsonSerializable()
class DeliveryHistoryResponse {
  final int id;
  final String soNumber;
  final String clientName;
  final String clientAddress;
  final DateTime deliveredAt;
  final double totalAmount;
  final String status;

  DeliveryHistoryResponse({
    required this.id,
    required this.soNumber,
    required this.clientName,
    required this.clientAddress,
    required this.deliveredAt,
    required this.totalAmount,
    required this.status,
  });

  factory DeliveryHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$DeliveryHistoryResponseFromJson(json);
  Map<String, dynamic> toJson() => _$DeliveryHistoryResponseToJson(this);
}

@JsonSerializable()
class DeliveryLocation {
  final double latitude;
  final double longitude;
  final String? address;
  final DateTime timestamp;

  DeliveryLocation({
    required this.latitude,
    required this.longitude,
    this.address,
    required this.timestamp,
  });

  factory DeliveryLocation.fromJson(Map<String, dynamic> json) =>
      _$DeliveryLocationFromJson(json);
  Map<String, dynamic> toJson() => _$DeliveryLocationToJson(this);
}

@JsonSerializable()
class DeliveryProgress {
  final int orderId;
  final String status;
  final DeliveryLocation? currentLocation;
  final DateTime? estimatedArrival;
  final String? notes;

  DeliveryProgress({
    required this.orderId,
    required this.status,
    this.currentLocation,
    this.estimatedArrival,
    this.notes,
  });

  factory DeliveryProgress.fromJson(Map<String, dynamic> json) =>
      _$DeliveryProgressFromJson(json);
  Map<String, dynamic> toJson() => _$DeliveryProgressToJson(this);
}
