import 'package:json_annotation/json_annotation.dart';

part 'client.g.dart';

@JsonSerializable()
class Client {
  final int id;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final double? balance;
  final String? email;
  @JsonKey(name: 'region_id')
  final int regionId;
  final String region;
  @JsonKey(name: 'route_id')
  final int? routeId;
  @JsonKey(name: 'route_name')
  final String? routeName;
  @JsonKey(name: 'route_id_update')
  final int? routeIdUpdate;
  @JsonKey(name: 'route_name_update')
  final String? routeNameUpdate;
  final String contact;
  @JsonKey(name: 'tax_pin')
  final String? taxPin;
  final String? location;
  final int status;
  @JsonKey(name: 'client_type')
  final int? clientType;
  @JsonKey(name: 'outlet_account')
  final int? outletAccount;
  @JsonKey(name: 'countryId')
  final int countryId;
  @JsonKey(name: 'added_by')
  final int? addedBy;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  Client({
    required this.id,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.balance,
    this.email,
    required this.regionId,
    required this.region,
    this.routeId,
    this.routeName,
    this.routeIdUpdate,
    this.routeNameUpdate,
    required this.contact,
    this.taxPin,
    this.location,
    required this.status,
    this.clientType,
    this.outletAccount,
    required this.countryId,
    this.addedBy,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);
  Map<String, dynamic> toJson() => _$ClientToJson(this);

  Client copyWith({
    int? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    double? balance,
    String? email,
    int? regionId,
    String? region,
    int? routeId,
    String? routeName,
    int? routeIdUpdate,
    String? routeNameUpdate,
    String? contact,
    String? taxPin,
    String? location,
    int? status,
    int? clientType,
    int? outletAccount,
    int? countryId,
    int? addedBy,
    DateTime? createdAt,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      balance: balance ?? this.balance,
      email: email ?? this.email,
      regionId: regionId ?? this.regionId,
      region: region ?? this.region,
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
      routeIdUpdate: routeIdUpdate ?? this.routeIdUpdate,
      routeNameUpdate: routeNameUpdate ?? this.routeNameUpdate,
      contact: contact ?? this.contact,
      taxPin: taxPin ?? this.taxPin,
      location: location ?? this.location,
      status: status ?? this.status,
      clientType: clientType ?? this.clientType,
      outletAccount: outletAccount ?? this.outletAccount,
      countryId: countryId ?? this.countryId,
      addedBy: addedBy ?? this.addedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Client(id: $id, name: $name, contact: $contact, region: $region)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Client && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
