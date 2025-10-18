import 'package:flutter/material.dart';

/// Represents a category entity in the database
/// Can be predefined or custom
class CategoryEntity {
  final String id;
  final String name;
  final String? parentCategory;
  final String iconName;
  final int? colorValue; // Stored as int, converted to Color
  final bool isCustom;
  final bool isPredefined;
  final bool isActive;
  final DateTime createdAt;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.parentCategory,
    required this.iconName,
    this.colorValue,
    required this.isCustom,
    required this.isPredefined,
    this.isActive = true,
    required this.createdAt,
  });

  Color? get color => colorValue != null ? Color(colorValue!) : null;

  CategoryEntity copyWith({
    String? id,
    String? name,
    String? parentCategory,
    String? iconName,
    int? colorValue,
    bool? isCustom,
    bool? isPredefined,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      parentCategory: parentCategory ?? this.parentCategory,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isCustom: isCustom ?? this.isCustom,
      isPredefined: isPredefined ?? this.isPredefined,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'parent_category': parentCategory,
      'icon_name': iconName,
      'color_value': colorValue,
      'is_custom': isCustom ? 1 : 0,
      'is_predefined': isPredefined ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory CategoryEntity.fromMap(Map<String, dynamic> map) {
    return CategoryEntity(
      id: map['id'],
      name: map['name'],
      parentCategory: map['parent_category'],
      iconName: map['icon_name'],
      colorValue: map['color_value'],
      isCustom: map['is_custom'] == 1,
      isPredefined: map['is_predefined'] == 1,
      isActive: map['is_active'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
    );
  }

  @override
  String toString() {
    return 'CategoryEntity(id: $id, name: $name, isCustom: $isCustom)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
