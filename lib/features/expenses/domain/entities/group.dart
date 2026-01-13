import 'package:equatable/equatable.dart';

/// Group Entity - Container for shared expenses
class Group extends Equatable {
  final String id; // UUID
  final String name;
  final String description;
  final List<String> members; // User IDs
  final String createdBy;
  final String currency;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Group({
    required this.id,
    required this.name,
    required this.description,
    required this.members,
    required this.createdBy,
    required this.currency,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        members,
        createdBy,
        currency,
        isActive,
        createdAt,
        updatedAt,
      ];

  Group copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? members,
    String? createdBy,
    String? currency,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      members: members ?? this.members,
      createdBy: createdBy ?? this.createdBy,
      currency: currency ?? this.currency,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
