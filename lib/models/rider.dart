import 'package:json_annotation/json_annotation.dart';

part 'rider.g.dart';

@JsonSerializable()
class Rider {
  final int id;
  final String name;
  final String contact;
  @JsonKey(name: 'id_number')
  final String idNumber;
  @JsonKey(name: 'company_id')
  final int companyId;
  final String company;
  final int? status;
  final String? password;
  @JsonKey(name: 'device_id')
  final String? deviceId;
  @JsonKey(name: 'device_name')
  final String? deviceName;
  @JsonKey(name: 'device_status')
  final String? deviceStatus;
  final String? token;

  Rider({
    required this.id,
    required this.name,
    required this.contact,
    required this.idNumber,
    required this.companyId,
    required this.company,
    this.status,
    this.password,
    this.deviceId,
    this.deviceName,
    this.deviceStatus,
    this.token,
  });

  factory Rider.fromJson(Map<String, dynamic> json) => _$RiderFromJson(json);
  Map<String, dynamic> toJson() => _$RiderToJson(this);

  Rider copyWith({
    int? id,
    String? name,
    String? contact,
    String? idNumber,
    int? companyId,
    String? company,
    int? status,
    String? password,
    String? deviceId,
    String? deviceName,
    String? deviceStatus,
    String? token,
  }) {
    return Rider(
      id: id ?? this.id,
      name: name ?? this.name,
      contact: contact ?? this.contact,
      idNumber: idNumber ?? this.idNumber,
      companyId: companyId ?? this.companyId,
      company: company ?? this.company,
      status: status ?? this.status,
      password: password ?? this.password,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      deviceStatus: deviceStatus ?? this.deviceStatus,
      token: token ?? this.token,
    );
  }

  @override
  String toString() {
    return 'Rider(id: $id, name: $name, contact: $contact, company: $company)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Rider && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
