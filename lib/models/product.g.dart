// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Product _$ProductFromJson(Map<String, dynamic> json) => Product(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      categoryId: (json['category_id'] as num).toInt(),
      category: json['category'] as String,
      unitCost: (json['unit_cost'] as num).toDouble(),
      description: json['description'] as String?,
      currentStock: (json['currentStock'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      clientId: (json['clientId'] as num?)?.toInt(),
      image: json['image'] as String?,
      unitCostNgn: (json['unit_cost_ngn'] as num?)?.toDouble(),
      unitCostTzs: (json['unit_cost_tzs'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ProductToJson(Product instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category_id': instance.categoryId,
      'category': instance.category,
      'unit_cost': instance.unitCost,
      'description': instance.description,
      'currentStock': instance.currentStock,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'clientId': instance.clientId,
      'image': instance.image,
      'unit_cost_ngn': instance.unitCostNgn,
      'unit_cost_tzs': instance.unitCostTzs,
    };
