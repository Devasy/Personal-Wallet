import 'package:flutter/material.dart';

/// Represents a "for whom" option entity in the database
/// Can be predefined or custom
class ForWhomEntity {
  final String id;
  final String name;
  final int? colorValue; // Stored as int, converted to Color
  final bool isCustom;
  final bool isPredefined;
  final bool isActive;
  final DateTime createdAt;

  const ForWhomEntity({
    required this.id,
    required this.name,
    this.colorValue,
    required this.isCustom,
    required this.isPredefined,
    this.isActive = true,
    required this.createdAt,
  });

  Color? get color => colorValue != null ? Color(colorValue!) : null;

  ForWhomEntity copyWith({
    String? id,
    String? name,
    int? colorValue,
    bool? isCustom,
    bool? isPredefined,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ForWhomEntity(
      id: id ?? this.id,
      name: name ?? this.name,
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
      'color_value': colorValue,
      'is_custom': isCustom ? 1 : 0,
      'is_predefined': isPredefined ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ForWhomEntity.fromMap(Map<String, dynamic> map) {
    return ForWhomEntity(
      id: map['id'],
      name: map['name'],
      colorValue: map['color_value'],
      isCustom: map['is_custom'] == 1,
      isPredefined: map['is_predefined'] == 1,
      isActive: map['is_active'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
    );
  }

  @override
  String toString() {
    return 'ForWhomEntity(id: $id, name: $name, isCustom: $isCustom)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ForWhomEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
