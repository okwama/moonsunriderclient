// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rider.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Rider _$RiderFromJson(Map<String, dynamic> json) => Rider(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      contact: json['contact'] as String,
      idNumber: json['id_number'] as String,
      companyId: (json['company_id'] as num).toInt(),
      company: json['company'] as String,
      status: (json['status'] as num?)?.toInt(),
      password: json['password'] as String?,
      deviceId: json['device_id'] as String?,
      deviceName: json['device_name'] as String?,
      deviceStatus: json['device_status'] as String?,
      token: json['token'] as String?,
    );

Map<String, dynamic> _$RiderToJson(Rider instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'contact': instance.contact,
      'id_number': instance.idNumber,
      'company_id': instance.companyId,
      'company': instance.company,
      'status': instance.status,
      'password': instance.password,
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'device_status': instance.deviceStatus,
      'token': instance.token,
    };
