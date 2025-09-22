import 'package:json_annotation/json_annotation.dart';

part 'product.g.dart';

@JsonSerializable()
class Product {
  final int id;
  final String name;
  @JsonKey(name: 'category_id')
  final int categoryId;
  final String category;
  @JsonKey(name: 'unit_cost')
  final double unitCost;
  final String? description;
  @JsonKey(name: 'currentStock')
  final int? currentStock;
  @JsonKey(name: 'createdAt')
  final DateTime createdAt;
  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;
  @JsonKey(name: 'clientId')
  final int? clientId;
  final String? image;
  @JsonKey(name: 'unit_cost_ngn')
  final double? unitCostNgn;
  @JsonKey(name: 'unit_cost_tzs')
  final double? unitCostTzs;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.category,
    required this.unitCost,
    this.description,
    this.currentStock,
    required this.createdAt,
    required this.updatedAt,
    this.clientId,
    this.image,
    this.unitCostNgn,
    this.unitCostTzs,
  });

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
  Map<String, dynamic> toJson() => _$ProductToJson(this);

  Product copyWith({
    int? id,
    String? name,
    int? categoryId,
    String? category,
    double? unitCost,
    String? description,
    int? currentStock,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? clientId,
    String? image,
    double? unitCostNgn,
    double? unitCostTzs,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      unitCost: unitCost ?? this.unitCost,
      description: description ?? this.description,
      currentStock: currentStock ?? this.currentStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      clientId: clientId ?? this.clientId,
      image: image ?? this.image,
      unitCostNgn: unitCostNgn ?? this.unitCostNgn,
      unitCostTzs: unitCostTzs ?? this.unitCostTzs,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, category: $category, unitCost: $unitCost)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
